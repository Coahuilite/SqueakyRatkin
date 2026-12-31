function Get-SrPackageFiles([string]$Root) {
    'About/About.xml'
    'About/ModIcon.png'
    'About/Preview.png'
    'LICENSE'
    'LoadFolders.xml'
    'Notices/AUDIO_RIGHTS.txt'
    'Notices/UniversalSqueaker-NOTICE.txt'
    '1.6/Assemblies/SqueakyRatkin.dll'
    '1.6/Defs/MoteDefs/SR_Mote.xml'
    '1.6/Defs/SoundDefs/SqueakyRatkin_OfficialExample_Race.xml'
    '1.6/Defs/SoundDefs/SqueakyRatkin_SoundDefs.xml'
    '1.6/Patches/Ratkin_AddSqueakComp.xml'
    '1.7/Defs/RatkinVoice.xml'
    '1.7/Textures/UI/SqueakyRatkin/RottyPointing.png'
    '1.7/Managed/Assemblies/SqueakyRatkin.Managed.dll'
    '1.7/Languages/ChineseSimplified/DefInjected/UniversalSqueaker.UsVoicePackDef/RatkinVoice.xml'
    '1.7/Standalone/Assemblies/SqueakyRatkin.dll'
    '1.7/Standalone/Assemblies/UniversalSqueaker.Bootstrap.dll'
    '1.7/Standalone/UsFramework/UniversalSqueaker.Framework.dll'
    '1.7/Standalone/UsFramework/Manifest.xml'
    '1.7/Standalone/UsFramework/LICENSE'
    foreach ($language in 'ChineseSimplified', 'English') {
        "1.6/Languages/$language/Keyed/SqueakyRatkin.xml"
        "1.7/Languages/$language/Keyed/SqueakyRatkin.xml"
    }
    'Common/Defs/SoundDefs/SR_OfficialSounds.xml'
    $audio = Join-Path $Root 'Common/Sounds/coahuilite.squeakyratkin/SR_OfficialExample_Race'
    foreach ($file in Get-ChildItem -LiteralPath $audio -Recurse -Force -File -Filter '*.ogg') {
        [IO.Path]::GetRelativePath($Root, $file.FullName).Replace('\', '/')
    }
}

function Get-SrVersion([string]$Root) {
    $project = [xml](Get-Content -Raw -LiteralPath (Join-Path $Root 'Source/SqueakyRatkin.1.7/SqueakyRatkin.csproj'))
    $version = $project.SelectSingleNode('/Project/PropertyGroup/Version').InnerText
    $about = ([xml](Get-Content -Raw -LiteralPath (Join-Path $Root 'About/About.xml'))).ModMetaData
    if ($version -notmatch '^\d+\.\d+\.\d+$' -or $version -cne $about.modVersion -or $about.packageId -cne 'coahuilite.squeakyratkin') {
        throw 'Project version or About metadata mismatch.'
    }
    return $version
}

function Assert-SrVersionLabel([string]$Label, [string]$Version) {
    if (($Label -split '-', 2)[0] -cne $Version -or $Label.Contains('+') -or !($Label -as [semver])) {
        throw "Expected $Version with an optional SemVer prerelease suffix."
    }
}

function Get-SrReleaseCommit([string]$Root) {
    $status = git -C $Root status --porcelain --untracked-files=normal
    if ($LASTEXITCODE -ne 0 -or $status) { throw 'Release packaging requires a clean Git working tree.' }
    $commit = git -C $Root rev-parse --short=12 HEAD
    if ($LASTEXITCODE -ne 0 -or $commit -cnotmatch '^[0-9a-f]{12,40}$') { throw 'Cannot identify release commit.' }
    return $commit
}
