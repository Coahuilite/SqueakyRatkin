param(
    [string]$ProjectRoot = (Split-Path -Parent $PSScriptRoot),
    [Parameter(Mandatory)][string]$StageDir,
    [Parameter(Mandatory)][string]$VersionLabel,
    [Parameter(Mandatory)][ValidateSet('dev', 'release')][string]$BuildFlavor,
    [Parameter(Mandatory)][string]$CommitLabel,
    [switch]$CreateZip
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot 'standalone-payload.ps1')
. (Join-Path $PSScriptRoot 'package-files.ps1')

$root = [IO.Path]::GetFullPath($ProjectRoot)
$stageDir = [IO.Path]::GetFullPath($StageDir)
$dist = Join-Path $root 'dist'
$output = Join-Path $dist $BuildFlavor
if ($stageDir -cne (Join-Path $output 'SqueakyRatkin')) { throw 'Unexpected stage directory.' }
foreach ($path in $dist, $output, $stageDir) {
    if ((Test-Path -LiteralPath $path) -and ((Get-Item -Force -LiteralPath $path).Attributes -band [IO.FileAttributes]::ReparsePoint)) {
        throw 'Staging through a junction or symbolic link is not permitted.'
    }
}
Assert-SrVersionLabel $VersionLabel (Get-SrVersion $root)
if ($CommitLabel -cnotmatch '^[0-9a-f]{7,40}(-dirty)?$') { throw 'Invalid commit label.' }
$release = $BuildFlavor -eq 'release'
if ($release -and $CommitLabel -cne (Get-SrReleaseCommit $root)) { throw 'Release commit mismatch.' }
Assert-SrStandalone $root $root -Release:$release

$files = @(Get-SrPackageFiles $root)
foreach ($file in $files) {
    if (!(Test-Path -LiteralPath (Join-Path $root $file) -PathType Leaf)) { throw "Missing package input: $file" }
}
if (Test-Path -LiteralPath $stageDir) { Remove-Item -LiteralPath $stageDir -Recurse -Force }
foreach ($file in $files) {
    $target = Join-Path $stageDir $file
    $null = [IO.Directory]::CreateDirectory((Split-Path -Parent $target))
    Copy-Item -LiteralPath (Join-Path $root $file) -Destination $target
}
$label = "SqueakyRatkin $VersionLabel`r`nbuild=$BuildFlavor`r`ncommit=$CommitLabel`r`n"
[IO.File]::WriteAllText((Join-Path $stageDir 'version.txt'), $label)
Write-Host "[stage-package] Staged $($files.Count + 1) files in dist/$BuildFlavor/SqueakyRatkin."

if ($CreateZip) {
    $name = if ($release) { "SqueakyRatkin-v$VersionLabel.zip" } else { "SqueakyRatkin-dev-v$VersionLabel-$CommitLabel.zip" }
    $zipPath = Join-Path $output $name
    if (Test-Path -LiteralPath $zipPath -PathType Leaf) { Remove-Item -LiteralPath $zipPath -Force }
    [IO.Compression.ZipFile]::CreateFromDirectory($stageDir, $zipPath, [IO.Compression.CompressionLevel]::Optimal, $release)
    Write-Host "[stage-package] $name SHA256=$((Get-FileHash -LiteralPath $zipPath).Hash)"
}
