param(
    [string]$ProjectRoot = (Split-Path -Parent $PSScriptRoot),
    [Parameter(Mandatory = $true)][string]$StageDir,
    [string]$VersionLabel,
    [string]$BuildFlavor = 'unknown',
    [string]$CommitLabel = 'unknown',
    [switch]$CreateZip
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"
. (Join-Path $PSScriptRoot 'standalone-payload.ps1')

function Resolve-NormalizedPath([string]$Path) { [System.IO.Path]::GetFullPath($Path) }
function Get-RelativePath([string]$Root, [string]$Path) { $Path.Substring($Root.Length).TrimStart('\', '/').Replace('\', '/') }
function Assert-FormalExampleAudio([string]$AudioRoot, [string]$Role) {
    $actions = @('Attack','Call','Death','Draft','Eat','Equip','Joy','MentalBreak','Move','Select','Sleep','Social','Undraft','Work','Wounded')
    if (-not (Test-Path -LiteralPath $AudioRoot -PathType Container)) { throw "$Role formal audio root is missing: $AudioRoot" }
    $files = @(Get-ChildItem -LiteralPath $AudioRoot -Recurse -File)
    if (@($files | Where-Object { $_.Extension -ne '.ogg' }).Count -ne 0) { throw "$Role formal audio root contains a non-OGG file." }
    # OGG counts (total and per action) are reference values, not hard limits; they may change in future releases.
    # Only structural/safety invariants are enforced here: a non-empty audio set, known action directories, and
    # unique audio keys.
    if ($files.Count -eq 0) { throw "$Role formal audio root contains no OGG files." }
    $foundActions = @($files | ForEach-Object { (Get-RelativePath $AudioRoot $_.FullName).Split('/')[0] } | Sort-Object -Unique)
    $unknownActions = @($foundActions | Where-Object { $actions -notcontains $_ })
    if ($unknownActions.Count -ne 0) { throw "$Role contains audio under unknown action director(ies): $($unknownActions -join ', '). Allowed actions: $($actions -join ', ')." }
    $keys = @{}; foreach ($file in $files) { $relative = Get-RelativePath $AudioRoot $file.FullName; $key = (([IO.Path]::GetDirectoryName($relative).Replace('\', '/') + '/' + [IO.Path]::GetFileNameWithoutExtension($relative)).TrimStart('/')); if ($keys.ContainsKey($key)) { throw "$Role has multiple extensions for audio key: $key" }; $keys[$key] = $file }
    return $keys
}

function Assert-ExampleAudioMirrors([string]$SourceRoot, [string]$BuiltInRoot) {
    $sourceRootFull = [IO.Path]::GetFullPath($SourceRoot).TrimEnd('\', '/')
    $builtInRootFull = [IO.Path]::GetFullPath($BuiltInRoot).TrimEnd('\', '/')
    if ($sourceRootFull -eq $builtInRootFull -or $sourceRootFull.StartsWith($builtInRootFull + '\', [StringComparison]::OrdinalIgnoreCase) -or $builtInRootFull.StartsWith($sourceRootFull + '\', [StringComparison]::OrdinalIgnoreCase)) { throw 'Source and built-in audio roots must be distinct and neither may be an ancestor of the other.' }
    $sourceKeys = Assert-FormalExampleAudio $SourceRoot 'Source'
    $builtInKeys = Assert-FormalExampleAudio $BuiltInRoot 'Built-in mirror'
    if (@(Compare-Object $sourceKeys.Keys $builtInKeys.Keys).Count -ne 0) { throw 'Source and built-in audio keys differ.' }
    foreach ($key in $sourceKeys.Keys) {
        if ((Get-FileHash -LiteralPath $sourceKeys[$key].FullName -Algorithm SHA256).Hash -ne (Get-FileHash -LiteralPath $builtInKeys[$key].FullName -Algorithm SHA256).Hash) { throw "Source/built-in SHA256 mismatch: $key" }
    }
}

$root = Resolve-NormalizedPath $ProjectRoot
$stageDir = Resolve-NormalizedPath $StageDir
$distRoot = [IO.Path]::GetFullPath((Join-Path $root 'dist')).TrimEnd('\', '/')
if (-not $stageDir.StartsWith($distRoot + [IO.Path]::DirectorySeparatorChar, [StringComparison]::OrdinalIgnoreCase)) {
    throw 'StageDir must be a child of the project dist directory.'
}
$stageAncestor = $stageDir
while ($stageAncestor.Length -ge $distRoot.Length) {
    if ((Test-Path -LiteralPath $stageAncestor) -and
        ((Get-Item -LiteralPath $stageAncestor -Force).Attributes -band [IO.FileAttributes]::ReparsePoint)) {
        throw 'Staging through a junction or symbolic link is not permitted.'
    }
    $stageAncestor = Split-Path -Parent $stageAncestor
}
$aboutSource = Join-Path $root 'About'
$loadFoldersSource = Join-Path $root 'LoadFolders.xml'
$extrasSource = Join-Path $root 'Extras\SqueakyRatkinExampleVoices'
$templateAudio = Join-Path $extrasSource '1.6\Race\Sounds\coahuilite.squeakyratkin.examplevoices\SR_ExampleTemplate_Race'
$audioSources = [ordered]@{ '1.6' = $templateAudio; '1.7' = Join-Path $root 'Audio\1.7' }
$audioPath = 'Sounds\coahuilite.squeakyratkin\SR_OfficialExample_Race'
$audioTargets = @{ '1.6' = '1.6'; '1.7' = '1.7/Content' }
$files17 = @(
    '1.7/Standalone/Assemblies/SqueakyRatkin.dll', '1.7/Standalone/Assemblies/UniversalSqueaker.Bootstrap.dll',
    '1.7/Standalone/UsFramework/UniversalSqueaker.Framework.dll', '1.7/Standalone/UsFramework/Manifest.xml',
    '1.7/Standalone/UsFramework/LICENSE',
    '1.7/Standalone/Languages/ChineseSimplified/Keyed/SqueakyRatkin.xml',
    '1.7/Standalone/Languages/English/Keyed/SqueakyRatkin.xml',
    '1.7/UniversalSqueaker-NOTICE.txt', '1.7/AUDIO_RIGHTS.txt', '1.7/Content/Defs/RatkinVoice.xml'
)

if ($BuildFlavor -in @('steam', 'github')) {
    $formalStatus = @(& git -C $root status --porcelain --untracked-files=normal 2>$null)
    if ($LASTEXITCODE -ne 0 -or $formalStatus.Count -gt 0) { throw 'Formal packaging requires a clean Git working tree.' }
}

# Version discipline (all channels): the staged About.xml must carry the same product version as
# the package label derived from the csproj. Fail before staging so no half-built package exists.
if (-not [string]::IsNullOrWhiteSpace($VersionLabel)) {
    [xml]$aboutXml = Get-Content -LiteralPath (Join-Path $aboutSource 'About.xml') -Raw
    $modVersionNode = $aboutXml.SelectSingleNode('/ModMetaData/modVersion')
    if ($null -eq $modVersionNode -or [string]::IsNullOrWhiteSpace($modVersionNode.InnerText)) {
        throw "About.xml is missing <modVersion>; product version source must stay in sync."
    }
    # Prerelease labels (0.3.2-pre1) carry the base product version in About/csproj; the label keeps the suffix.
    $labelBase = ($VersionLabel -replace '-.*$', '')
    if ($modVersionNode.InnerText.Trim() -ne $labelBase) {
        throw "About.xml <modVersion> ($($modVersionNode.InnerText.Trim())) does not match package base version ($labelBase) from label ($VersionLabel). Update About.xml or the csproj <Version>."
    }
}
foreach ($file in @('1.6/Assemblies/SqueakyRatkin.dll') + $files17) {
    if (-not (Test-Path -LiteralPath (Join-Path $root $file) -PathType Leaf)) { throw "Missing package input: $file. Build both game versions before staging." }
}
if (-not (Test-Path -LiteralPath $extrasSource -PathType Container)) { throw "Missing Template extras package: $extrasSource" }
Assert-SrStandalone $root $BuildFlavor (Join-Path $root 'Source/SqueakyRatkin.1.7/SqueakyRatkin.csproj')
foreach ($folder in '1.6', '1.7', '1.7/Content', '1.7/Standalone') {
    if (Test-Path -LiteralPath (Join-Path $root $folder $audioPath)) { throw "Unexpected built-in audio source in $folder. Maintain recordings in the version-specific audio source." }
}
foreach ($gameVersion in $audioSources.Keys) {
    Assert-FormalExampleAudio $audioSources[$gameVersion] "RimWorld $gameVersion" | Out-Null
}
if (Test-Path -LiteralPath $stageDir) { Remove-Item -LiteralPath $stageDir -Recurse -Force }
$null = New-Item -ItemType Directory -Path $stageDir -Force
Copy-Item -LiteralPath $aboutSource -Destination (Join-Path $stageDir 'About') -Recurse -Force
Copy-Item -LiteralPath $loadFoldersSource -Destination (Join-Path $stageDir 'LoadFolders.xml') -Force
$null = New-Item -ItemType Directory -Path (Join-Path $stageDir 'Extras') -Force
Copy-Item -LiteralPath $extrasSource -Destination (Join-Path $stageDir 'Extras\SqueakyRatkinExampleVoices') -Recurse -Force

$stagedTemplate = Join-Path $stageDir (Get-RelativePath $root $templateAudio)
# Old 1.7 builds can leave an entire incompatible loader behind. Only ship the selected payload.
Copy-Item -LiteralPath (Join-Path $root '1.6') -Destination (Join-Path $stageDir '1.6') -Recurse -Force -Exclude '.gitignore'
foreach ($file in $files17) {
    $destination = Join-Path $stageDir $file
    $null = New-Item -ItemType Directory -Path (Split-Path -Parent $destination) -Force
    Copy-Item -LiteralPath (Join-Path $root $file) -Destination $destination
}
foreach ($gameVersion in $audioSources.Keys) {
    $stageBuiltInAudio = Join-Path $stageDir $audioTargets[$gameVersion] $audioPath
    $null = New-Item -ItemType Directory -Path (Split-Path -Parent $stageBuiltInAudio) -Force
    Copy-Item -LiteralPath $audioSources[$gameVersion] -Destination $stageBuiltInAudio -Recurse -Force
    $reference = if ($gameVersion -eq '1.6') { $stagedTemplate } else { $audioSources[$gameVersion] }
    Assert-ExampleAudioMirrors $reference $stageBuiltInAudio
}

$publishedFileId = Join-Path $stageDir 'About\PublishedFileId.txt'
if (Test-Path -LiteralPath $publishedFileId) { Remove-Item -LiteralPath $publishedFileId -Force }
Get-ChildItem -LiteralPath $stageDir -Recurse -File -Filter *.pdb | Remove-Item -Force
Get-ChildItem -LiteralPath $stageDir -Recurse -File -Filter *.gitkeep | Remove-Item -Force
# Navigation docs (codemap.md) are repository tooling, not distribution content.
Get-ChildItem -LiteralPath $stageDir -Recurse -File -Filter 'codemap.md' | Remove-Item -Force
# Package identity label: lets anyone verify how fresh a distributed package is without
# inspecting the DLL. Written after all exclusion steps so it is never filtered out.
if (-not [string]::IsNullOrWhiteSpace($VersionLabel)) {
    $labelContent = "SqueakyRatkin $VersionLabel`r`nbuild=$BuildFlavor`r`ncommit=$CommitLabel`r`n"
    [System.IO.File]::WriteAllText((Join-Path $stageDir 'version.txt'), $labelContent)
}
$fileCount = (Get-ChildItem -LiteralPath $stageDir -Recurse -File | Measure-Object).Count
Write-Host "[stage-package] Staged $fileCount files to $stageDir; 1.6 and 1.7 OGG mirrors validated."

if ($CreateZip) {
    $zipPath = Join-Path (Split-Path -Parent $stageDir) "SqueakyRatkin-$BuildFlavor-v$VersionLabel-$CommitLabel.zip"
    if (Test-Path -LiteralPath $zipPath -PathType Leaf) { Remove-Item -LiteralPath $zipPath -Force }
    Compress-Archive -Path (Join-Path $stageDir '*') -DestinationPath $zipPath
    Write-Host "[stage-package] Created zip $zipPath"
}
