param(
    [string]$ProjectRoot = (Split-Path -Parent $PSScriptRoot),
    [switch]$SkipVerify,
    [switch]$RequireReleaseMetadata,
    [switch]$NoRestore,
    [ValidateSet('dev', 'steam', 'github')][string]$StageFlavor
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"
. (Join-Path $PSScriptRoot 'standalone-payload.ps1')

$root = [System.IO.Path]::GetFullPath($ProjectRoot)
$projectFile = Join-Path $root 'Source\SqueakyRatkin.1.7\SqueakyRatkin.csproj'
$legacyProject = [xml](Get-Content -LiteralPath (Join-Path $root 'Source\SqueakyRatkin\SqueakyRatkin.csproj') -Raw)
$legacyVersion = $legacyProject.SelectSingleNode('/Project/PropertyGroup/Version').InnerText.Trim()
$aboutFile = Join-Path $root 'About\About.xml'
$versionedDir = Join-Path $root '1.7'
$assembliesDir = Join-Path $versionedDir 'Standalone/Assemblies'
$templateAudioRoot = Join-Path $root 'Extras\SqueakyRatkinExampleVoices\1.6\Race\Sounds\coahuilite.squeakyratkin.examplevoices\SR_ExampleTemplate_Race'
$audioPath = 'Sounds\coahuilite.squeakyratkin\SR_OfficialExample_Race'
$failures = New-Object 'System.Collections.Generic.List[string]'

function Assert-Check {
    param([string]$Name, [bool]$Condition, [string]$Detail = '')
    if ($Condition) {
        Write-Host "[ok] $Name"
    }
    else {
        Write-Host "[FAIL] $Name $Detail"
        $script:failures.Add($Name)
    }
}

function Write-Note([string]$Text) {
    Write-Host "[note] $Text"
}

function Assert-GitHubArchive([string]$Directory, [string]$Tag, [IO.FileInfo[]]$Files) {
    $path = Join-Path (Split-Path -Parent $Directory) "SqueakyRatkin-$Tag.zip"
    $zip = [IO.Compression.ZipFile]::OpenRead($path)
    try {
        if (@($zip.Entries | Where-Object Name).Count -ne $Files.Count) { throw 'Unexpected ZIP file count.' }
        foreach ($file in $Files) {
            $relative = [IO.Path]::GetRelativePath($Directory, $file.FullName).Replace('\', '/')
            $entry = $zip.GetEntry("SqueakyRatkin/$relative")
            if (!$entry) { throw "ZIP is missing $relative" }
            $stream = $entry.Open()
            try { $hash = (Get-FileHash -InputStream $stream -Algorithm SHA256).Hash }
            finally { $stream.Dispose() }
            if ($hash -ne (Get-FileHash -LiteralPath $file.FullName -Algorithm SHA256).Hash) {
                throw "ZIP differs from the staged file: $relative"
            }
        }
    }
    finally { $zip.Dispose() }
    Write-Host '[ok] GitHub ZIP matches staged files'
}

$projectXml = [xml](Get-Content -LiteralPath $projectFile -Raw)
$versionNode = $projectXml.SelectSingleNode('/Project/PropertyGroup/Version')
$version = if ($null -ne $versionNode) { $versionNode.InnerText.Trim() } else { '' }
Assert-Check 'csproj <Version> present' (-not [string]::IsNullOrWhiteSpace($version))

$aboutXml = [xml](Get-Content -LiteralPath $aboutFile -Raw)
$modVersionNode = $aboutXml.SelectSingleNode('/ModMetaData/modVersion')
$modVersion = if ($null -ne $modVersionNode) { $modVersionNode.InnerText.Trim() } else { '' }
Assert-Check 'About.xml <modVersion> present' (-not [string]::IsNullOrWhiteSpace($modVersion))
Assert-Check 'About.xml <modVersion> matches csproj <Version>' ($version -eq $modVersion) "($modVersion vs $version)"

$packageIdNode = $aboutXml.SelectSingleNode('/ModMetaData/packageId')
$packageId = if ($null -ne $packageIdNode) { $packageIdNode.InnerText.Trim() } else { '' }
Assert-Check 'packageId is coahuilite.squeakyratkin' ($packageId -eq 'coahuilite.squeakyratkin') "($packageId)"

Assert-Check 'LICENSE present at repo root and MPL-2.0' (
    (Test-Path -LiteralPath (Join-Path $root 'LICENSE') -PathType Leaf) -and
    ((Get-Content -LiteralPath (Join-Path $root 'LICENSE') -Raw) -match 'Mozilla Public License Version 2\.0')
)

if ($RequireReleaseMetadata) {
    Assert-Check 'release check selects a staged flavor' (-not [string]::IsNullOrWhiteSpace($StageFlavor))
    $descNode = $aboutXml.SelectSingleNode('/ModMetaData/description')
    $desc = if ($null -ne $descNode) { $descNode.InnerText.Trim() } else { '' }
    Assert-Check 'release description is not a placeholder' ($desc -notmatch 'Placeholder|TODO') "($desc)"
    Assert-Check 'release <Version> is a bare MAJOR.MINOR.PATCH' ($version -match '^[0-9]+\.[0-9]+\.[0-9]+$') "($version)"
}

$loadFoldersPath = Join-Path $root 'LoadFolders.xml'
Assert-Check 'LoadFolders.xml exists' (Test-Path -LiteralPath $loadFoldersPath -PathType Leaf)
$loadFoldersText = Get-Content -LiteralPath $loadFoldersPath -Raw
Assert-Check 'LoadFolders.xml has no IfModActive gate' ($loadFoldersText -notmatch 'IfModActive')

Assert-Check 'no About/PublishedFileId.txt' (-not (Test-Path -LiteralPath (Join-Path $root 'About\PublishedFileId.txt') -PathType Leaf))

foreach ($gameVersion in '1.6', '1.7') {
    $audioRoot = if ($gameVersion -eq '1.6') { $templateAudioRoot } else { Join-Path $root 'Audio\1.7' }
    Assert-Check "$gameVersion audio root exists" (Test-Path -LiteralPath $audioRoot -PathType Container)
    if (Test-Path -LiteralPath $audioRoot -PathType Container) {
        $files = @(Get-ChildItem -LiteralPath $audioRoot -Recurse -File)
        $nonOgg = @($files | Where-Object { $_.Extension -ne '.ogg' })
        Assert-Check "$gameVersion audio root is non-empty" ($files.Count -gt 0)
        Assert-Check "$gameVersion audio root is OGG-only" ($nonOgg.Count -eq 0) "(non-OGG: $($nonOgg.Count))"
        Write-Note "$gameVersion OGG clips: $($files.Count)"
    }
}
foreach ($folder in '1.6', '1.7', '1.7/Content', '1.7/Standalone') {
    Assert-Check "no maintained built-in Example source in $folder/Sounds" (-not (Test-Path -LiteralPath (Join-Path $root $folder $audioPath)))
}

$legacyDll = '1.6/Assemblies/SqueakyRatkin.dll'
$legacyPath = Join-Path $root $legacyDll
Assert-Check "1.6 DLL matches frozen version $legacyVersion" ((Test-Path -LiteralPath $legacyPath -PathType Leaf) -and
    (Get-Item -LiteralPath $legacyPath).VersionInfo.FileVersion -eq "$legacyVersion.0" -and
    (Get-Item -LiteralPath $legacyPath).VersionInfo.ProductVersion -like "*$legacyVersion*")
$dllPath = Join-Path $assembliesDir 'SqueakyRatkin.dll'
$dllPresent = Test-Path -LiteralPath $dllPath -PathType Leaf
Assert-Check 'SqueakyRatkin.dll exists (build before a release check)' $dllPresent
if ($dllPresent) {
    $versionInfo = (Get-Item -LiteralPath $dllPath).VersionInfo
    $expectedFileVersion = $version + '.0'
    Assert-Check "DLL FileVersion is $expectedFileVersion" ($versionInfo.FileVersion -eq $expectedFileVersion) "($($versionInfo.FileVersion))"
    Assert-Check 'DLL ProductVersion contains the product version' ($versionInfo.ProductVersion -like ('*' + $version + '*')) "($($versionInfo.ProductVersion))"
}

$stageCandidates = @(
    @{ Flavor = 'dev'; Path = Join-Path $root 'dist\dev\SqueakyRatkin' },
    @{ Flavor = 'steam'; Path = Join-Path $root 'dist\steam\SqueakyRatkin' },
    @{ Flavor = 'github'; Path = Join-Path $root 'dist\github\SqueakyRatkin' }
)
$stagedSnapshots = New-Object 'System.Collections.Generic.List[string]'
foreach ($candidate in $stageCandidates) {
    if ($StageFlavor -and $candidate.Flavor -ne $StageFlavor) { continue }
    $stagePath = $candidate.Path
    if (-not (Test-Path -LiteralPath $stagePath -PathType Container)) {
        if ($StageFlavor) { Assert-Check "[$StageFlavor] selected staged package exists" $false }
        continue
    }
    $flavor = $candidate.Flavor

    $stageAbout = Join-Path $stagePath 'About\About.xml'
    Assert-Check "[$flavor] staged About.xml present" (Test-Path -LiteralPath $stageAbout -PathType Leaf)
    $stageModVersion = ''
    if (Test-Path -LiteralPath $stageAbout -PathType Leaf) {
        $stageAboutXml = [xml](Get-Content -LiteralPath $stageAbout -Raw)
        $stageModVersionNode = $stageAboutXml.SelectSingleNode('/ModMetaData/modVersion')
        if ($null -ne $stageModVersionNode) { $stageModVersion = $stageModVersionNode.InnerText.Trim() }
    }

    $stageFiles = @(Get-ChildItem -LiteralPath $stagePath -Recurse -File -Force)
    $excludedHits = @($stageFiles | Where-Object { $_.Extension -eq '.pdb' -or $_.Name -in '.gitkeep','codemap.md','PublishedFileId.txt' })
    Assert-Check "[$flavor] no excluded files in package" ($excludedHits.Count -eq 0) "(hits: $($excludedHits.Count))"
    Assert-Check "[$flavor] expected DLL set" (@($stageFiles | Where-Object Extension -eq '.dll').Count -eq 4)

    $versionTxt = Join-Path $stagePath 'version.txt'
    Assert-Check "[$flavor] staged version.txt present" (Test-Path -LiteralPath $versionTxt -PathType Leaf)
    if (Test-Path -LiteralPath $versionTxt -PathType Leaf) {
        $lines = @(Get-Content -LiteralPath $versionTxt)
        $labelBase = if ($lines.Count -ge 1) { ($lines[0].Trim() -replace '^SqueakyRatkin ', '') -replace '-.*$', '' } else { '' }
        Assert-Check "[$flavor] version.txt line 1 base version is '$stageModVersion'" ($labelBase -eq $stageModVersion) "($($lines -join ' | '))"
        Assert-Check "[$flavor] version.txt line 2 is build=$flavor" ($lines.Count -ge 2 -and $lines[1].Trim() -eq ('build=' + $flavor)) ""
        Assert-Check "[$flavor] version.txt line 3 is commit=<sha>[-dirty]" ($lines.Count -ge 3 -and $lines[2].Trim() -match '^commit=[0-9a-f]{7,40}(-dirty)?$') ""
    }

    $stageFileCount = $stageFiles.Count
    Assert-Check "[$flavor] staged version matches current product" ($stageModVersion -eq $version) "($stageModVersion vs $version)"
    $legacyStagePath = Join-Path $stagePath $legacyDll
    Assert-Check "[$flavor] staged 1.6 DLL matches frozen version $legacyVersion" ((Test-Path -LiteralPath $legacyStagePath -PathType Leaf) -and
        (Get-Item -LiteralPath $legacyStagePath).VersionInfo.FileVersion -eq "$legacyVersion.0")
    Assert-SrStandalone $stagePath $root
    $stageDll = Join-Path $stagePath '1.7/Standalone/Assemblies/SqueakyRatkin.dll'
    Assert-Check "[$flavor] staged DLL exists" (Test-Path -LiteralPath $stageDll -PathType Leaf)
    if (Test-Path -LiteralPath $stageDll -PathType Leaf) {
        Assert-Check "[$flavor] staged DLL FileVersion matches staged About.xml" ((Get-Item -LiteralPath $stageDll).VersionInfo.FileVersion -eq ($stageModVersion + '.0'))
    }
    if ($StageFlavor) { $dllPath = $stageDll }
    if (($RequireReleaseMetadata -or $StageFlavor) -and (Test-Path -LiteralPath $versionTxt -PathType Leaf)) {
        $commitLine = if ($lines.Count -ge 3) { $lines[2].Trim() } else { '' }
        $stageCommit = $commitLine -replace '^commit=', ''
        $head = @(& git -C $root rev-parse HEAD 2>$null)
        Assert-Check "[$flavor] package comes from clean current commit" (
            $stageCommit -match '^[0-9a-f]{7,40}$' -and $head.Count -eq 1 -and ([string]$head[0]).StartsWith($stageCommit)
        )
        if ($RequireReleaseMetadata -and $flavor -in 'steam','github') {
            $product = (Get-Item -LiteralPath $stageDll).VersionInfo.ProductVersion
            $expected = if ($flavor -eq 'github') {
                $tag = $lines[0].Trim() -replace '^SqueakyRatkin ', 'v'
                if ($tag -cnotmatch '^v[0-9A-Za-z.-]+$') { throw 'Invalid staged GitHub version.' }
                Assert-GitHubArchive $stagePath $tag $stageFiles
                "$tag+$(git -C $root rev-parse --short=12 HEAD)"
            } else { "$version+$($head[0])" }
            Assert-Check "[$flavor] staged host identifies current build" ($product -ceq $expected) "($product vs $expected)"
        }
        $currentStatus = @(& git -C $root status --porcelain --untracked-files=normal 2>$null)
        Assert-Check "[$flavor] release working tree is clean" ($LASTEXITCODE -eq 0 -and $currentStatus.Count -eq 0)
    }

    $relativeStagePath = $stagePath.Substring($root.Length).TrimStart('\', '/').Replace('\', '/')
    $entries = 'path=' + $relativeStagePath + '; files=' + $stageFileCount + '; version=' + $stageModVersion
    $stagedSnapshots.Add($entries)
    Write-Note "[$flavor] staged package: $entries"
}

if (-not $SkipVerify) {
    Write-Host '[run] verify-local.ps1 ...'
    $verifyArgs = @{ ProjectRoot = $root }
    if ($NoRestore) { $verifyArgs['NoRestore'] = $true }
    & (Join-Path $PSScriptRoot 'verify-local.ps1') @verifyArgs
    if ($LASTEXITCODE -ne 0) {
        $failures.Add('verify-local.ps1')
    }
}

if ($failures.Count -gt 0) {
    Write-Host ''
    Write-Host "[pack-readiness] FAIL: $($failures.Count) check(s) failed:"
    foreach ($failure in $failures) { Write-Host "  - $failure" }
    exit 1
}

$infoValue = if ($dllPresent) { (Get-Item -LiteralPath $dllPath).VersionInfo.ProductVersion } else { '' }
$localHead = ''
try {
    $previous = $ErrorActionPreference
    $ErrorActionPreference = 'Continue'
    $headLines = @(& git -C $root rev-parse --short=12 HEAD 2>$null)
    if ($LASTEXITCODE -eq 0 -and $headLines.Count -gt 0) { $localHead = ([string]$headLines[0]).Trim() }
    $ErrorActionPreference = $previous
}
catch { }

Write-Host ''
Write-Host ('[claim] version=' + $version)
Write-Host ('[claim] packageId=' + $packageId)
Write-Host ('[claim] localHead=' + $(if ([string]::IsNullOrWhiteSpace($localHead)) { 'unknown' } else { $localHead }))
Write-Host ('[claim] legacy.version=' + $legacyVersion)
Write-Host ('[claim] dll.FileVersion=' + $(if ($dllPresent) { (Get-Item -LiteralPath $dllPath).VersionInfo.FileVersion } else { 'missing' }))
Write-Host ('[claim] dll.ProductVersion=' + $infoValue)
foreach ($snapshot in $stagedSnapshots) { Write-Host ('[claim] staged ' + $snapshot) }
Write-Host ''
if ($RequireReleaseMetadata -and $StageFlavor -eq 'dev') { Write-Host '[pack-readiness] development package checks passed. Not for release.' }
elseif ($RequireReleaseMetadata -and $StageFlavor) { Write-Host '[pack-readiness] all release checks passed.' }
else { Write-Host '[pack-readiness] inspection passed; publishing requires -RequireReleaseMetadata and -StageFlavor.' }
