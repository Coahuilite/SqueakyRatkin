param(
    [string]$Archive,
    [string]$ProjectRoot = (Split-Path -Parent $PSScriptRoot)
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot 'standalone-payload.ps1')

$source = Get-SrFrameworkSource $ProjectRoot
if ((Test-Path -LiteralPath $source.Path -PathType Leaf) -and
    (Get-FileHash -LiteralPath $source.Path -Algorithm SHA256).Hash -eq $source.Sha256) {
    Write-Host '[framework] Verified cached archive.'
    return
}

$null = New-Item -ItemType Directory -Force -Path (Split-Path -Parent $source.Path)
$pending = "$($source.Path).$([guid]::NewGuid().ToString('N')).tmp"
try {
    if ($Archive) {
        if (!(Test-Path -LiteralPath $Archive -PathType Leaf)) { throw 'Expected a local US framework ZIP file.' }
        Copy-Item -LiteralPath $Archive -Destination $pending
    }
    else {
        Invoke-WebRequest -Uri $source.Url -OutFile $pending
    }
    if ((Get-FileHash -LiteralPath $pending -Algorithm SHA256).Hash -ne $source.Sha256) {
        throw 'US framework archive SHA-256 mismatch.'
    }
    [IO.File]::Move($pending, $source.Path, $true)
    Write-Host "[framework] Cached verified archive ($($source.Sha256))."
}
finally {
    if (Test-Path -LiteralPath $pending -PathType Leaf) { Remove-Item -LiteralPath $pending }
}
