param(
    [string]$ProjectRoot = (Split-Path -Parent $PSScriptRoot),
    [switch]$PackDev,
    [switch]$PackSteam,
    [switch]$NoRestore
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

$root = [System.IO.Path]::GetFullPath($ProjectRoot)
$projectFile = Join-Path $root 'Source\SqueakyRatkin\SqueakyRatkin.csproj'
$tempLog = Join-Path ([System.IO.Path]::GetTempPath()) ("sr-verify-" + [guid]::NewGuid().ToString('N') + '.log')
& (Join-Path $PSScriptRoot 'prepare-us-framework.ps1') -ProjectRoot $root
$restoreArgs = @()
if ($NoRestore) { $restoreArgs += '--no-restore' }
$buildExtraArgs = @('-p:DebugType=None', '-p:DebugSymbols=false') + $restoreArgs

function Invoke-Check {
    param([string]$Name, [string]$Retry, [scriptblock]$Action)

    Write-Host -NoNewline "[run] $Name ... "
    $previousEap = $ErrorActionPreference
    $ErrorActionPreference = 'Continue'
    try { & $Action *> $tempLog } finally { $ErrorActionPreference = $previousEap }
    $code = $LASTEXITCODE
    if ($code -ne 0) {
        Write-Host 'FAIL'
        Get-Content -LiteralPath $tempLog -Tail 12 | ForEach-Object { Write-Host "    $_" }
        Write-Host "  retry: $Retry"
        Remove-Item -LiteralPath $tempLog -Force -ErrorAction SilentlyContinue
        exit 1
    }
    Remove-Item -LiteralPath $tempLog -Force -ErrorAction SilentlyContinue
    Write-Host 'OK'
}

Invoke-Check 'KernelCharacterization (purity gate, extended asserts, corpora: 0.3.0 R6-corrected replay + historical correction delta + 0.3.1 17-action/egg)' `
    'dotnet run --project tools/KernelCharacterization -c Release' `
    { dotnet run --project (Join-Path $root 'tools\KernelCharacterization') -c Release @restoreArgs }

Invoke-Check 'SettingsFixtureGenerator (9 scenarios byte-stable)' `
    'dotnet run --project tools/SettingsFixtureGenerator -c Release' `
    { dotnet run --project (Join-Path $root 'tools\SettingsFixtureGenerator') -c Release @restoreArgs }

Invoke-Check 'SqueakLogCharacterization Release (v1 protocol)' `
    'dotnet run --project tools/SqueakLogCharacterization -c Release' `
    { dotnet run --project (Join-Path $root 'tools\SqueakLogCharacterization') -c Release @restoreArgs }

Invoke-Check 'SqueakLogCharacterization Dev (v1 protocol, SQUEAKY_DEV)' `
    'dotnet run --project tools/SqueakLogCharacterization -c Dev' `
    { dotnet run --project (Join-Path $root 'tools\SqueakLogCharacterization') -c Dev @restoreArgs }

Invoke-Check 'fixtures zero-delta (corpus + expected byte-stable vs committed)' `
    'git -C . diff --exit-code -- fixtures/' `
    { git -C $root diff --exit-code -- fixtures/ }

Invoke-Check 'RimWorld 1.6 Dev flavor build (warnings as errors)' `
    'dotnet build Source/SqueakyRatkin/SqueakyRatkin.csproj -c Release -p:TreatWarningsAsErrors=true -p:DebugType=None -p:DebugSymbols=false' `
    { dotnet build $projectFile -c Release -p:TreatWarningsAsErrors=true @buildExtraArgs }

Invoke-Check 'RimWorld 1.6 Steam flavor build (warnings as errors)' `
    'dotnet build Source/SqueakyRatkin/SqueakyRatkin.csproj -c Release -p:SqueakyBuildFlavor=Steam -p:TreatWarningsAsErrors=true -p:DebugType=None -p:DebugSymbols=false' `
    { dotnet build $projectFile -c Release -p:SqueakyBuildFlavor=Steam -p:TreatWarningsAsErrors=true @buildExtraArgs }

Invoke-Check 'RimWorld 1.6 Dev flavor rebuild (restore Assemblies to Dev state)' `
    'dotnet build Source/SqueakyRatkin/SqueakyRatkin.csproj -c Release -p:TreatWarningsAsErrors=true -p:DebugType=None -p:DebugSymbols=false' `
    { dotnet build $projectFile -c Release -p:TreatWarningsAsErrors=true @buildExtraArgs }

Invoke-Check 'ConfigCopyCharacterization (store lifecycle: missing/corrupt/stale rebuild, delta merge, reset overwrite)' `
    'dotnet run --project tools/ConfigCopyCharacterization -c Release' `
    { dotnet run --project (Join-Path $root 'tools\ConfigCopyCharacterization') -c Release @restoreArgs }

Invoke-Check 'VoicePack XML ABI consistency lock (samples x validator x author guide)' `
    'pwsh -NoProfile -File scripts/verify-voicepack-xml-abi.ps1' `
    { & (Join-Path $PSScriptRoot 'verify-voicepack-xml-abi.ps1') -ProjectRoot $root }

Invoke-Check 'VoicePack scaffold self-test (new-voicepack.ps1 generates valid minimal pack)' `
    'pwsh -NoProfile -File scripts/verify-voicepack-scaffold.ps1' `
    { & (Join-Path $PSScriptRoot 'verify-voicepack-scaffold.ps1') -ProjectRoot $root }

Invoke-Check 'Synthetic release-gate regression (privacy-audit fixtures)' `
    'pwsh -NoProfile -NonInteractive -File scripts/verify-release-gates.ps1' `
    { pwsh -NoProfile -NonInteractive -File (Join-Path $PSScriptRoot 'verify-release-gates.ps1') }

Invoke-Check 'RimWorld 1.7 embedded host build (warnings as errors)' `
    'dotnet build Source/SqueakyRatkin.1.7/SqueakyRatkin.csproj -c Release -p:TreatWarningsAsErrors=true -p:DebugType=None -p:DebugSymbols=false' `
    { dotnet build (Join-Path $root 'Source\SqueakyRatkin.1.7\SqueakyRatkin.csproj') -c Release -p:TreatWarningsAsErrors=true @buildExtraArgs }

. (Join-Path $PSScriptRoot 'standalone-payload.ps1')
Assert-SrStandalone $root $root
Write-Host '[verify] all checks passed.'

if ($PackDev) {
    Write-Host '[pack] dev package'
    & (Join-Path $PSScriptRoot 'pack-dev.ps1') -ProjectRoot $root
    if ($LASTEXITCODE -ne 0) { exit 1 }
}

if ($PackSteam) {
    Write-Host '[pack] steam package (Steam flavor build + clean-tree gate)'
    & (Join-Path $PSScriptRoot 'build-steam.ps1') -ProjectRoot $root
    if ($LASTEXITCODE -ne 0) { exit 1 }
    Write-Host '[pack] note: Assemblies are now Steam flavor. Run build-dev.ps1 before local dev work.'
}
