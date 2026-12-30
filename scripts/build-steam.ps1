param(
    [string]$ProjectRoot = (Split-Path -Parent $PSScriptRoot)
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

$root = [System.IO.Path]::GetFullPath($ProjectRoot)
$projectFile = Join-Path $root 'Source\SqueakyRatkin\SqueakyRatkin.csproj'
& (Join-Path $PSScriptRoot 'prepare-us-framework.ps1') -ProjectRoot $root

& dotnet build $projectFile -c Release -p:DebugType=None -p:DebugSymbols=false -p:SqueakyBuildFlavor=Steam
if ($LASTEXITCODE -ne 0) {
    throw "Steam flavor build failed."
}

& dotnet build (Join-Path $root 'Source\SqueakyRatkin.1.7\SqueakyRatkin.csproj') -c Release -p:DebugType=None -p:DebugSymbols=false
if ($LASTEXITCODE -ne 0) { throw 'RimWorld 1.7 build failed.' }

& (Join-Path $PSScriptRoot 'pack-steam.ps1') -ProjectRoot $root
if ($LASTEXITCODE -ne 0) {
    throw "pack-steam failed."
}
