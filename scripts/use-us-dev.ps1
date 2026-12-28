param(
    [string]$Repository = 'https://github.com/Coahuilite/UniversalSqueaker.git'
)

# An explicit development-only alternative while the new SDK has no public release archive.
# Invoke from the same PowerShell session as the SR build. No upstream checkout is modified.
$ErrorActionPreference = 'Stop'
$PSNativeCommandUseErrorActionPreference = $true
$revision = '88497eb7fd013489b44ea0b0560ae3f5ee616a58'
$root = Split-Path -Parent $PSScriptRoot
$project = Join-Path $root 'Source/SqueakyRatkin.1.7/SqueakyRatkin.csproj'
$checkout = Join-Path $root 'dist/us-source-88497eb'
if (!(Test-Path -LiteralPath $checkout)) {
    # A failed fetch must not become the cached checkout on the next run.
    $pending = "$checkout-$([guid]::NewGuid().ToString('N'))"
    git init -q $pending
    try {
        git -C $pending fetch -q --no-tags --depth=1 -- $Repository $revision
        git -C $pending checkout -q --detach $revision
        if ((git -C $pending rev-parse HEAD) -ne $revision) { throw 'Unexpected US revision.' }
        Rename-Item -LiteralPath $pending -NewName (Split-Path -Leaf $checkout)
    }
    finally {
        if (Test-Path -LiteralPath $pending) {
            $dir = Get-Item -LiteralPath $pending -Force
            if ($dir.FullName -eq [IO.Path]::GetFullPath($pending) -and !$dir.LinkType) {
                Remove-Item -LiteralPath $dir.FullName -Recurse -Force
            }
        }
    }
}
if ((git -C $checkout rev-parse HEAD) -ne $revision -or (git -C $checkout status --porcelain)) {
    throw 'Use a clean, pinned Universal Squeaker development checkout.'
}
dotnet restore $project --nologo
$refs = (dotnet msbuild $project -getProperty:PkgKrafs_Rimworld_Ref).Trim()
$native = (Resolve-Path -LiteralPath (Join-Path $refs 'ref/net10.0')).Path
$output = Join-Path $checkout ('dist/sr-' + [guid]::NewGuid().ToString('N'))
Push-Location -LiteralPath $checkout
try {
    node scripts/pack-dev.mjs --output-root $output --rimworld17-dir $native --zip
}
finally { Pop-Location }
$zip = Join-Path $output 'UniversalSqueaker.Framework.zip'
$env:SR_US_DEV_SHA256 = (Get-FileHash -LiteralPath $zip -Algorithm SHA256).Hash
$env:SR_US_DEV_ZIP = $zip
Write-Host 'Using a locally signed US development build for this session. Do not publish it.'
