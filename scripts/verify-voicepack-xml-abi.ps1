param(
    [string]$ProjectRoot = (Split-Path -Parent $PSScriptRoot),
    [string]$PayloadRoot = $ProjectRoot
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
$root = [IO.Path]::GetFullPath($ProjectRoot)
$payload = [IO.Path]::GetFullPath($PayloadRoot)

function Assert-True([bool]$Condition, [string]$Message) {
    if (-not $Condition) { throw $Message }
}

function Assert-SameItems([string[]]$Expected, [string[]]$Actual, [string]$Label) {
    $delta = Compare-Object $Expected $Actual -CaseSensitive
    if ($delta) { throw "$Label mismatch: $($delta.InputObject -join ', ')" }
}

$actionModelPath = Join-Path $root 'Source\SqueakyRatkin\SqueakActionModel.cs'
$actionModel = [System.IO.File]::ReadAllText($actionModelPath)
$actionMatches = [regex]::Matches($actionModel, 'new\(SqueakAction\.([A-Za-z0-9_]+),')
$actionKeys = @($actionMatches | ForEach-Object { $_.Groups[1].Value })
$expectedKeys = @('Call','Eat','Sleep','Wounded','Select','Move','Social','Joy','Death','Draft','Undraft','Attack','Work','Equip','MentalBreak','Crying','Giggling')
Assert-True ($actionKeys.Count -eq 17) "C# action-key parse expected 17 keys, got $($actionKeys.Count)."
Assert-True (($actionKeys -join ',') -ceq ($expectedKeys -join ',')) "C# SqueakActionDefinitions order drifted from the frozen 17-key ABI: $($actionKeys -join ',')"
$exampleKeys = @($actionKeys | Where-Object { $_ -ne 'Crying' -and $_ -ne 'Giggling' })

$packName = 'SR_OfficialExample_Race'
$clipRoot = "coahuilite.squeakyratkin/$packName"
$audioRoot = "Common/Sounds/$clipRoot"
$ageActions = 'Call','Select','Move','Social','Joy'
$numberedClips = @{
    Call=4; Eat=2; Sleep=3; Wounded=3; Select=3; Move=3; Social=3; Joy=3
    Death=2; Draft=3; Undraft=3; Attack=3; Work=3; Equip=2; MentalBreak=1
}
$leaves = @{
    Juvenile_Call='Call/Juvenile'; Juvenile_Select='Select/Juvenile'
    Juvenile_Move='Move/Juvenile'; Juvenile_Joy='Joy/Juvenile'; Joy_Egg='Joy/Egg'
}
$clips = @(
    'Call/Juvenile/Y03', 'Select/Juvenile/N01', 'Select/Juvenile/N05', 'Select/Juvenile/Y01'
    'Move/Juvenile/Y04', 'Joy/Juvenile/Y02', 'Joy/Egg/S04'
    'Wounded/N08', 'Wounded/N11', 'Wounded/S03', 'Wounded/S10'
    foreach ($action in $exampleKeys) {
        $leaves[$action] = if ($action -in $ageActions) { "$action/Adult" } else { $action }
        foreach ($i in 1..$numberedClips[$action]) {
            '{0}/{1}_{2:00}' -f $leaves[$action], $action.ToLowerInvariant(), $i
        }
    }
)

function Test-ClipInventory {
    $expected = @($clips | ForEach-Object { "$audioRoot/$_.ogg" })
    $other = Get-ChildItem -LiteralPath (Join-Path $payload 'Common/Sounds') -Recurse -File -Force |
        Where-Object Extension -cne '.ogg'
    Assert-True (!$other) 'Common/Sounds must contain only OGG recordings.'
    $actual = @(Get-ChildItem -LiteralPath $payload -Force |
        Where-Object { ($_.PSIsContainer -or $_.Extension -eq '.ogg') -and ($payload -ne $root -or $_.Name -notin '.git','dist') } |
        Get-ChildItem -Recurse -Force -File -Filter '*.ogg' |
        ForEach-Object { [IO.Path]::GetRelativePath($payload, $_.FullName).Replace('\','/') })
    Assert-True ($expected.Count -eq 52) 'The shipped OGG manifest must contain 52 files.'
    Assert-SameItems $expected $actual 'OGG inventory'

    $reuse = 'Attack/attack_02','Wounded/wounded_01'
    $reuseHash = 'cff43716331dcdbc4aebab6b586fc9a8d208bea12e709093bbba129fd34074bf'
    $seen = @{}
    foreach ($clip in $clips) {
        $bytes = [IO.File]::ReadAllBytes((Join-Path $payload "$audioRoot/$clip.ogg"))
        Assert-True ($bytes.Length -gt 58 -and [Text.Encoding]::ASCII.GetString($bytes,0,4) -ceq 'OggS' -and
            [Text.Encoding]::ASCII.GetString($bytes,29,6) -ceq 'vorbis') "Invalid Ogg Vorbis header: $clip.ogg"
        $hash = [Convert]::ToHexString([Security.Cryptography.SHA256]::HashData($bytes))
        if ($clip -cin $reuse) {
            Assert-True ($hash -eq $reuseHash) "Unexpected audio for registered reuse: $clip.ogg"
        } else {
            Assert-True ($hash -ne $reuseHash -and !$seen.ContainsKey($hash)) "Unregistered audio reuse: $clip.ogg"
            $seen[$hash] = $clip
        }
    }
}

function Test-SharedSounds {
    $xml = [xml](Get-Content -Raw -LiteralPath (Join-Path $payload 'Common/Defs/SoundDefs/SR_OfficialSounds.xml'))
    $sounds = $xml.SelectNodes('/Defs/SoundDef')
    Assert-True ($sounds.Count -eq 20) 'Expected 20 shared SoundDefs.'
    $counts = @{}
    foreach ($sound in $sounds) {
        $name = $sound.defName
        $leaf = $leaves[$name -creplace "^$($packName)_", '']
        Assert-True ($name.StartsWith("$($packName)_") -and $leaf) "Unknown SoundDef: $name"
        Assert-True ($sound.context -ceq 'MapOnly' -and !$sound.SelectSingleNode("sustain[.!='false']")) "Invalid playback context: $name"
        $subs = $sound.SelectNodes('subSounds/li')
        $grains = $sound.SelectNodes('subSounds/li/grains/li')
        Assert-True ($subs.Count -eq 1 -and !$sound.SelectSingleNode("subSounds/li/onCamera[.!='false']") -and
            $grains.Count -eq 1 -and $grains[0].Class -ceq 'AudioGrain_Folder' -and
            $grains[0].clipFolderPath -ceq "$clipRoot/$leaf") "$name must use one off-camera folder: $clipRoot/$leaf"
        $counts[$name] = @(Get-ChildItem -LiteralPath (Join-Path $payload "$audioRoot/$leaf") -File -Filter '*.ogg').Count
        Assert-True ($counts[$name] -gt 0) "Empty AudioGrain_Folder: $name"
    }
    return $counts
}

function Test-LegacyPack($Pack) {
    Assert-True ($Pack.LocalName -ceq 'SqueakyRatkin.SqueakVoicePackDef' -and $Pack.scope -ceq 'Race' -and
        $Pack.raceDefName -ceq 'Ratkin' -and $Pack.weight -eq '1') 'Invalid legacy Race pack.'
    Assert-True (!$Pack.SelectSingleNode('actions/li/ageTag | actions/li/IsEgg | fallbacks/li')) 'Unexpected legacy age, egg or fallback entry.'
    $actions = $Pack.SelectNodes('actions/li')
    Assert-SameItems $exampleKeys @($actions | ForEach-Object { $_.action }) 'Legacy action keys'
    foreach ($entry in $actions) {
        $refs = $entry.SelectNodes('sounds/li')
        Assert-True ($refs.Count -eq 1 -and $refs[0].InnerText -ceq "$($packName)_$($entry.action)") "Wrong legacy sound: $($entry.action)"
        $refs[0].InnerText
    }
}

function Test-UsPack($Pack) {
    Assert-True ($Pack.LocalName -ceq 'UniversalSqueaker.UsVoicePackDef' -and $Pack.declaration.subject -ceq 'Ratkin') 'Invalid US pack.'
    Assert-True ($Pack.label -ceq 'Squeaky Ratkin') 'Missing English pack name.'
    $sounds = $Pack.SelectNodes('declaration/sounds/*')
    Assert-SameItems @($exampleKeys | Where-Object { $_ -notin $ageActions }) @($sounds.LocalName) 'US all-age keys'
    foreach ($sound in $sounds) {
        Assert-True ($sound.InnerText -ceq "$($packName)_$($sound.LocalName)") "Wrong all-age sound: $($sound.LocalName)"
        $sound.InnerText
    }
    $entries = $Pack.declaration.entries
    Assert-True ($entries.SelectNodes('li').Count -eq 21) 'Expected 20 age entries and one adult Joy egg.'
    foreach ($action in $ageActions) {
        foreach ($age in 'Adult','Baby','Toddler','Child') {
            $key = "$age-$action".ToLowerInvariant()
            $entry = $entries.SelectSingleNode("li[key='$key' and action='us.core/$action' and age='$age' and not(egg) and not(weight)]")
            Assert-True ($null -ne $entry) "Missing or invalid US route: $key"
            $expected = if ($age -eq 'Adult') { "$($packName)_$action" }
                elseif ($action -eq 'Social') { "$($packName)_Juvenile_Joy","$($packName)_Juvenile_Call" }
                else { "$($packName)_Juvenile_$action" }
            $refs = $entry.SelectNodes('sound | sounds/li').InnerText
            Assert-SameItems @($expected) @($refs) $key
            $refs
        }
    }
    $egg = $entries.SelectSingleNode("li[key='adult-joy-egg' and action='us.core/Joy' and age='Adult' and egg='true' and weight='0.05']")
    Assert-True ($null -ne $egg -and !$egg.SelectSingleNode('sounds') -and $egg.sound -ceq "$($packName)_Joy_Egg") 'Invalid adult Joy egg.'
    $egg.sound
}

$coreFolders = @(
    'Pawn/Animal/Boomrat/Boomrat_Call', 'Pawn/Animal/Boomrat/Boomrat_Death',
    'Pawn/Animal/Eating/Rodent', 'Pawn/Animal/GuineaPig/Call', 'Pawn/Animal/GuineaPig/Death'
)
function Test-VoiceSettings {
    $languages = Join-Path $payload '1.7/Languages'
    $injected = [xml](Get-Content -Raw -LiteralPath (Join-Path $languages 'ChineseSimplified/DefInjected/UniversalSqueaker.UsVoicePackDef/RatkinVoice.xml'))
    $label = $injected.SelectSingleNode("/LanguageData/$packName.label").InnerText
    Assert-True ($label.Contains('鼠辈啁啾') -and $label.Contains('Squeaky Ratkin')) 'Expected both search terms in the Chinese pack label.'
    $keys = 'SR_Title','SR_EnableVoice','SR_ChangeFailed','SR_StandaloneOn','SR_StandaloneOff',
        'SR_OptionalHeading','SR_OptionalUs','SR_AfterInstall','SR_FindUs','SR_StandaloneSwitch',
        'SR_Managed','SR_OpenUs','SR_AssignHeading','SR_Assigned','SR_Search','SR_Assign','SR_AssignButton','SR_Unavailable','SR_Restore'
    foreach ($language in 'English','ChineseSimplified') {
        $strings = [xml](Get-Content -Raw -LiteralPath (Join-Path $languages "$language/Keyed/SqueakyRatkin.xml"))
        $translated = @($strings.SelectNodes('/LanguageData/*[normalize-space()]') | ForEach-Object { $_.LocalName })
        Assert-SameItems $keys $translated "$language settings"
        foreach ($step in 'SR_Search', 'SR_Assign') {
            Assert-True ($strings.LanguageData.$step.Contains('{0}')) "$language $step must identify the exact search term or action."
        }
    }
}
[xml]$load = Get-Content -Raw -LiteralPath (Join-Path $payload 'LoadFolders.xml')
function Test-View([string]$Version, [bool]$WithUs, [string]$ExpectedFolders) {
    $folders = foreach ($item in $load.SelectNodes("/loadFolders/v$Version/li")) {
        if ($item.Attributes.Count) {
            $managed = $item.InnerText -ceq '1.7/Managed'
            $attribute = if ($managed) { 'IfModActive' } else { 'IfModNotActive' }
            Assert-True (($managed -or $item.InnerText -ceq '1.7/Standalone') -and $item.Attributes.Count -eq 1 -and
                $item.GetAttribute($attribute) -ceq 'coahuilite.universalsqueaker') 'Unexpected mount condition.'
            if ($WithUs -ne $managed) { continue }
        }
        $item.InnerText
    }
    Assert-True (($folders -join ',') -ceq $ExpectedFolders) "Wrong mounts: expected $ExpectedFolders"
    $defs = @{}
    $sounds = @()
    foreach ($folder in $folders) {
        $dir = Join-Path $payload $folder 'Defs'
        if (!(Test-Path -LiteralPath $dir)) { continue }
        foreach ($file in Get-ChildItem -LiteralPath $dir -Recurse -Force -File -Filter '*.xml') {
            $xml = [xml](Get-Content -LiteralPath $file.FullName -Raw)
            foreach ($def in $xml.SelectNodes('/Defs/*')) {
                $name = $def.defName
                Assert-True (!$defs.ContainsKey($name)) "$ExpectedFolders duplicates defName $name"
                $defs[$name] = $def
                if ($def.LocalName -clike '*VoicePackDef') {
                    Assert-True ($name -ceq $packName -and $folder -ceq $Version) "Unexpected VoicePackDef: $folder/$name"
                }
                if ($def.LocalName -cne 'SoundDef') { continue }
                $sounds += $name
                if ($folder -eq '1.6') {
                    foreach ($grain in $def.SelectNodes(".//grains/li[@Class='AudioGrain_Folder']")) {
                        Assert-True ($grain.clipFolderPath -cin $coreFolders) "$name must use a known Core fallback folder."
                    }
                }
            }
        }
    }
    $pack = $defs[$packName]
    Assert-True ($null -ne $pack -and $pack.defName -ceq $packName) "Missing $packName in $ExpectedFolders"
    $expectedSounds = @($clipCounts.Keys)
    if ($Version -eq '1.6') {
        $expectedSounds += @($exampleKeys | ForEach-Object { "SR_$_" }) + 'SR_Call_Preview'
        $refs = Test-LegacyPack $pack
        $expectedCount = 45
    } else {
        $refs = Test-UsPack $pack
        $expectedCount = 52
    }
    Assert-SameItems $expectedSounds $sounds "$ExpectedFolders SoundDefs"
    $count = 0
    foreach ($ref in $refs | Sort-Object -Unique) {
        Assert-True ($ref -cin $sounds -and $clipCounts.ContainsKey($ref)) "Missing shared SoundDef: $ref"
        $count += $clipCounts[$ref]
    }
    Assert-True ($count -eq $expectedCount) "$ExpectedFolders reaches $count OGG files, expected $expectedCount."
    Write-Host "[OK] $ExpectedFolders mounted $($sounds.Count) SoundDefs, $count reachable OGG files."
}

Test-ClipInventory
$clipCounts = Test-SharedSounds
Test-View '1.6' $false '/,Common,1.6'
Test-View '1.7' $true  '/,Common,1.7/Managed,1.7'
Test-View '1.7' $false '/,Common,1.7/Standalone,1.7'
Test-VoiceSettings

$validatorPath = Join-Path $root 'Source\SqueakyRatkin\SqueakVoicePackModels.cs'
$validatorText = [System.IO.File]::ReadAllText($validatorPath)
$validatorMarkers = @(
    'defName must begin with SR_',
    'missing raceDefName',
    'unspecified scope',
    'Race scope must not specify targetDefName',
    'Xenotype scope requires targetDefName',
    'weight must be finite and greater than zero',
    'duplicate fallback action',
    'duplicate action',
    'has no sounds',
    'without SR_ prefix',
    'sustained SoundDef',
    'context other than MapOnly',
    'has no SubSounds',
    'onCamera SubSound',
    'SubSound without grains',
    'null grain'
)
foreach ($marker in $validatorMarkers) {
    Assert-True ($validatorText.Contains($marker)) "Validator source is missing rule marker: $marker"
}

$kernelPath = Join-Path $root 'Source\SqueakyRatkin\Kernel\SqueakPoolRegistry.cs'
$kernelText = [System.IO.File]::ReadAllText($kernelPath)
Assert-True ($kernelText.Contains('set.IsEgg && !ctx.AllowEggs')) 'Kernel egg gate marker missing: set.IsEgg && !ctx.AllowEggs'

$guidePath = Join-Path $root '.github\skills\squeaky-voicepack-authoring\SKILL.md'
$guideText = [System.IO.File]::ReadAllText($guidePath)
$guideMarkers = @(
    '公开稳定的作者 ABI',
    '字段只增不改',
    'append-only',
    'fail-closed',
    'raceDefName',
    'targetDefName',
    '<weight>',
    '<fallbacks>',
    '<ageTag>',
    '<IsEgg>true</IsEgg>',
    '<sustain>false</sustain>',
    '<context>MapOnly</context>',
    'onCamera',
    'SR_',
    'scripts/new-voicepack.ps1'
)
foreach ($marker in $guideMarkers) {
    Assert-True ($guideText.Contains($marker)) "Author guide/SKILL is missing ABI marker: $marker"
}
foreach ($key in $expectedKeys) {
    $token = '`' + $key + '`'
    Assert-True ($guideText.Contains($token)) "Author guide/SKILL is missing action key: $key"
}

Write-Host '[OK] 17 legacy action keys, validator and author guide consistent.'
