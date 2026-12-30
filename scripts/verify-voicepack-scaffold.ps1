param(
    [string]$ProjectRoot = (Split-Path -Parent $PSScriptRoot)
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

$root = [System.IO.Path]::GetFullPath($ProjectRoot)
$tempRoot = Join-Path ([System.IO.Path]::GetTempPath()) ('sr-scaffold-' + [guid]::NewGuid().ToString('N'))
try {
    $null = New-Item -ItemType Directory -Force -Path $tempRoot
    $LASTEXITCODE = 0
    & (Join-Path $root 'scripts/new-voicepack.ps1') `
        -PackageId 'com.example.srscaffoldtest' `
        -PackDefName 'SR_ScaffoldTest_Race' `
        -Actions 'Call,Select' `
        -OutDir $tempRoot
    if ($LASTEXITCODE -ne 0) { exit 1 }

    $modRoot = Join-Path $tempRoot 'SR_ScaffoldTest_Race'
    $load = [xml](Get-Content -LiteralPath (Join-Path $modRoot 'LoadFolders.xml') -Raw)
    $mount = $load.SelectSingleNode('/loadFolders/v1.6[count(li)=1]/li[not(@*)]')
    if (!$mount -or $mount.InnerText -cne '1.6/Race') { throw 'Invalid scaffold mount.' }
    $raceRoot = Join-Path $modRoot $mount.InnerText
    $xmlPath = Join-Path $raceRoot 'Defs/SoundDefs/SR_ScaffoldTest_Race.xml'
    if (-not (Test-Path -LiteralPath $xmlPath)) { throw 'scaffold XML was not generated.' }
    [xml]$xml = Get-Content -LiteralPath $xmlPath -Raw
    $pack = $xml.SelectSingleNode('/Defs[count(*)=3 and count(SoundDef)=2]/SqueakyRatkin.SqueakVoicePackDef')
    if (!$pack -or $pack.SelectNodes('actions/li').Count -ne 2) { throw 'Invalid scaffold definitions.' }
    foreach ($action in 'Call','Select') {
        $name = "SR_ScaffoldTest_Race_$action"
        $folder = "com.example.srscaffoldtest/SR_ScaffoldTest_Race/$action"
        if (!$pack.SelectSingleNode("actions/li[action='$action' and sounds/li='$name']") -or
            !$xml.SelectSingleNode("/Defs/SoundDef[defName='$name']/subSounds/li/grains/li[@Class='AudioGrain_Folder' and clipFolderPath='$folder']") -or
            !(Test-Path -LiteralPath (Join-Path $raceRoot "Sounds/$folder/PUT_AUDIO_HERE.txt") -PathType Leaf)) {
            throw "Broken scaffold sound route: $action"
        }
    }
    foreach ($required in @('About/About.xml', 'README.md')) {
        if (-not (Test-Path -LiteralPath (Join-Path $modRoot $required))) { throw "scaffold is missing $required." }
    }

    Write-Host '[OK] VoicePack scaffold self-test: minimal Race+Call,Select pack generated and parsed.'
}
finally {
    Remove-Item -LiteralPath $tempRoot -Recurse -Force -ErrorAction SilentlyContinue
}
