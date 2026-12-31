param(
    [string]$ProjectRoot = (Split-Path -Parent $PSScriptRoot),
    [switch]$SkipVerify,
    [switch]$RequireReleaseMetadata,
    [switch]$NoRestore,
    [ValidateSet('dev', 'release')][string]$StageFlavor
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot 'standalone-payload.ps1')
. (Join-Path $PSScriptRoot 'package-files.ps1')

function Assert-ReleaseArchive([string]$Directory, [string]$Tag, [IO.FileInfo[]]$Files) {
    $path = Join-Path (Split-Path -Parent $Directory) "SqueakyRatkin-$Tag.zip"
    $zip = [IO.Compression.ZipFile]::OpenRead($path)
    try {
        if ($zip.Entries.Count -ne $Files.Count) { throw 'Unexpected ZIP file count.' }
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
    Write-Host '[ok] Release ZIP matches staged files'
}

function Assert-BuildVersions([string]$Directory) {
    $legacy = (Get-Item -LiteralPath (Join-Path $Directory '1.6/Assemblies/SqueakyRatkin.dll')).VersionInfo
    $hostInfo = (Get-Item -LiteralPath (Join-Path $Directory '1.7/Standalone/Assemblies/SqueakyRatkin.dll')).VersionInfo
    $managed = (Get-Item -LiteralPath (Join-Path $Directory '1.7/Managed/Assemblies/SqueakyRatkin.Managed.dll')).VersionInfo
    if ($legacy.FileVersion -ne "$legacyVersion.0" -or $legacy.ProductVersion -notlike "*$legacyVersion*") {
        throw "Expected frozen RimWorld 1.6 version $legacyVersion."
    }
    if ($hostInfo.FileVersion -ne "$version.0" -or $hostInfo.ProductVersion -notlike "*$version*") {
        throw "Expected RimWorld 1.7 version $version."
    }
    if ($managed.FileVersion -cne $hostInfo.FileVersion -or $managed.ProductVersion -cne $hostInfo.ProductVersion) {
        throw 'Managed settings launcher and standalone versions differ.'
    }
    return $hostInfo.ProductVersion
}

$root = [IO.Path]::GetFullPath($ProjectRoot)
$release = $StageFlavor -eq 'release'
if ($RequireReleaseMetadata -and !$release) { throw 'Release checks require -StageFlavor release.' }
if (!$SkipVerify) {
    & (Join-Path $PSScriptRoot 'verify-local.ps1') -ProjectRoot $root -NoRestore:$NoRestore
    if ($LASTEXITCODE -ne 0) { throw 'Local verification failed.' }
}

$version = Get-SrVersion $root
$legacyProject = [xml](Get-Content -Raw -LiteralPath (Join-Path $root 'Source/SqueakyRatkin/SqueakyRatkin.csproj'))
$legacyVersion = $legacyProject.SelectSingleNode('/Project/PropertyGroup/Version').InnerText
$about = ([xml](Get-Content -Raw -LiteralPath (Join-Path $root 'About/About.xml'))).ModMetaData
if ($release -and (!$about.description.Trim() -or $about.description -match 'Placeholder|TODO')) { throw 'Incomplete release description.' }
if (Test-Path -LiteralPath (Join-Path $root 'About/PublishedFileId.txt')) { throw 'Workshop ID must stay outside the repository.' }
if ((Get-Content -Raw -LiteralPath (Join-Path $root 'LICENSE')) -notmatch 'Mozilla Public License Version 2\.0') { throw 'Missing MPL-2.0 license.' }
foreach ($file in 'Notices/AUDIO_RIGHTS.txt', 'Notices/UniversalSqueaker-NOTICE.txt') {
    if (!(Get-Content -Raw -LiteralPath (Join-Path $root $file)).Trim()) { throw "Empty $file" }
}
Assert-SrCarriers $root
if (!$StageFlavor) {
    if ($SkipVerify) { Assert-SrStandalone $root $root }
    $null = Assert-BuildVersions $root
    Write-Host '[pack-readiness] Repository inspection passed. Select a staged package for release checks.'
    return
}

$stage = Join-Path $root "dist/$StageFlavor/SqueakyRatkin"
Assert-SrStandalone $stage $root -Release:$release
$product = Assert-BuildVersions $stage
$files = @(Get-ChildItem -Force -Recurse -File -LiteralPath $stage)
$paths = @($files | ForEach-Object { [IO.Path]::GetRelativePath($stage, $_.FullName).Replace('\', '/') })
$expected = @(Get-SrPackageFiles $root)
if ((Compare-Object ($expected + 'version.txt') $paths -CaseSensitive) -or @($paths -like '*.dll').Count -ne 5) {
    throw 'Staged file list differs from the allowlist.'
}
foreach ($path in $expected) {
    if ($path -like '*/Assemblies/SqueakyRatkin.dll') { continue }
    if ((Get-FileHash -LiteralPath (Join-Path $stage $path)).Hash -ne (Get-FileHash -LiteralPath (Join-Path $root $path)).Hash) {
        throw "Package differs from input: $path"
    }
}
$lines = @(Get-Content -LiteralPath (Join-Path $stage 'version.txt'))
if ($lines.Count -ne 3 -or $lines[0] -cnotmatch '^SqueakyRatkin \S+$' -or $lines[1] -cne "build=$StageFlavor" -or
    $lines[2] -cnotmatch '^commit=[0-9a-f]{7,40}(-dirty)?$') { throw 'Invalid staged version.txt.' }
$label = $lines[0].Substring('SqueakyRatkin '.Length)
Assert-SrVersionLabel $label $version
if ($release) {
    $commit = Get-SrReleaseCommit $root
    if ($lines[2] -cne "commit=$commit" -or $product -cne "v$label+$commit") { throw 'Release identity differs from HEAD.' }
    Assert-ReleaseArchive $stage "v$label" $files
    Write-Host "[ok] Frozen 1.6 GitHub build, 1.7 host $product, LICENSE and Notices"
}
$bytes = ($files | Measure-Object Length -Sum).Sum
Write-Host "[claim] $($lines -join ' ') files=$($files.Count) bytes=$bytes"
Write-Host "[pack-readiness] $StageFlavor checks passed."
