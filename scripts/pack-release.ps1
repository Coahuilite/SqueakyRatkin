param(
    [string]$ProjectRoot = (Split-Path -Parent $PSScriptRoot),
    [string]$Version,
    [switch]$NoRestore
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot 'package-files.ps1')

$root = [IO.Path]::GetFullPath($ProjectRoot)
$base = Get-SrVersion $root
if (!$PSBoundParameters.ContainsKey('Version')) { $Version = "v$base" }
if (!$Version.StartsWith('v')) { throw 'Expected a v-prefixed release version.' }
$label = $Version.Substring(1)
Assert-SrVersionLabel $label $base
$commit = Get-SrReleaseCommit $root

& (Join-Path $PSScriptRoot 'prepare-us-framework.ps1') -ProjectRoot $root
$build = @('-c', 'Release', '-p:DebugType=None', '-p:DebugSymbols=false', '-p:IncludeSourceRevisionInInformationalVersion=false')
if ($NoRestore) { $build += '--no-restore' }
dotnet build (Join-Path $root 'Source/SqueakyRatkin/SqueakyRatkin.csproj') @build -p:SqueakyBuildFlavor=GitHub
if ($LASTEXITCODE -ne 0) { throw 'RimWorld 1.6 release build failed.' }
dotnet build (Join-Path $root 'Source/SqueakyRatkin.1.7/SqueakyRatkin.csproj') @build "-p:InformationalVersion=$Version+$commit"
if ($LASTEXITCODE -ne 0) { throw 'RimWorld 1.7 release build failed.' }

& (Join-Path $PSScriptRoot 'stage-package.ps1') -ProjectRoot $root -StageDir (Join-Path $root 'dist/release/SqueakyRatkin') `
    -VersionLabel $label -BuildFlavor release -CommitLabel $commit -CreateZip
