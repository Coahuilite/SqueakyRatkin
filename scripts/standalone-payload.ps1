# Read the Bootstrap's channel without loading a mod assembly into PowerShell.
function Get-SrBootstrapChannel([string]$Path) {
    $stream = [IO.File]::OpenRead($Path)
    try {
        $pe = [Reflection.PortableExecutable.PEReader]::new($stream)
        $md = [Reflection.Metadata.PEReaderExtensions]::GetMetadataReader($pe)
        foreach ($handle in $md.GetAssemblyDefinition().GetCustomAttributes()) {
            $attribute = $md.GetCustomAttribute($handle)
            if ($attribute.Constructor.Kind -ne 'MemberReference') { continue }
            $type = $md.GetMemberReference([Reflection.Metadata.MemberReferenceHandle]$attribute.Constructor).Parent
            if ($type.Kind -ne 'TypeReference' -or
                $md.GetString($md.GetTypeReference([Reflection.Metadata.TypeReferenceHandle]$type).Name) -cne 'AssemblyMetadataAttribute') { continue }
            $reader = $md.GetBlobReader($attribute.Value)
            if ($reader.ReadUInt16() -eq 1 -and $reader.ReadSerializedString() -ceq 'US.TrustChannel') {
                return $reader.ReadSerializedString()
            }
        }
        throw 'Missing US.TrustChannel on the Bootstrap assembly.'
    }
    finally {
        if ($null -ne $pe) { $pe.Dispose() }
        $stream.Dispose()
    }
}

function Assert-SrStandalone([string]$Root, [string]$Flavor, [string]$Project) {
    $folders = [xml](Get-Content -LiteralPath (Join-Path $Root 'LoadFolders.xml') -Raw)
    $mounts = $folders.SelectSingleNode('/loadFolders/v1.7[count(li)=3]')
    if (!$mounts -or !$mounts.SelectSingleNode('li[.="1.7/Content" and not(@*)]') -or
        !$mounts.SelectSingleNode('li[.="1.7/Standalone" and count(@*)=1 and @IfModNotActive="coahuilite.universalsqueaker"]') -or
        !$mounts.SelectSingleNode('li[.="/" and not(@*)]')) {
        throw 'RimWorld 1.7 must always load SR content and mount the standalone host only without official US.'
    }
    $hostRoot = Join-Path $Root '1.7/Standalone'
    $bootstrap = Join-Path $hostRoot 'Assemblies/UniversalSqueaker.Bootstrap.dll'
    $image = Join-Path $hostRoot 'UsFramework/UniversalSqueaker.Framework.dll'
    $manifest = [xml](Get-Content -LiteralPath (Join-Path $hostRoot 'UsFramework/Manifest.xml') -Raw)
    $requirement = $manifest.SelectSingleNode('/UsFramework[count(*)=2]/Requirement[@packageId="coahuilite.squeakyratkin" and @target="RimWorld17" and @protocol="1"]')
    $candidate = $manifest.SelectSingleNode('/UsFramework/Candidate[@target="RimWorld17" and @protocol="1" and @signature and @keyId]')
    if (!$requirement -or !$candidate -or [version]$candidate.version -lt [version]$requirement.min -or
        [version]$candidate.version -ge [version]$requirement.maxExclusive -or
        (Get-FileHash -LiteralPath $image -Algorithm SHA256).Hash -ne $candidate.sha256) {
        throw 'Missing or incompatible SR requirement, candidate or Framework image.'
    }
    $channel = Get-SrBootstrapChannel $bootstrap
    if ($channel -cnotin 'development', 'release' -or
        ($Flavor -ne 'dev' -and ($channel -cne 'release' -or $env:SR_US_DEV_ZIP))) {
        throw "Cannot stage $Flavor with a $channel US Bootstrap. Use a release-signed US delivery."
    }
    # Use the same trusted delivery as the build. A matching image digest alone cannot
    # detect a swapped Bootstrap or a candidate signed for another trust channel.
    $properties = dotnet msbuild $Project -getProperty:FrameworkZip,FrameworkHash | ConvertFrom-Json
    if ($LASTEXITCODE -ne 0) { throw 'Failed to resolve the US delivery.' }
    $zip = [IO.Path]::GetFullPath($properties.Properties.FrameworkZip, (Split-Path -Parent $Project))
    if ((Get-FileHash -LiteralPath $zip).Hash -ne $properties.Properties.FrameworkHash) {
        throw 'US archive SHA256 does not match the selected delivery.'
    }
    $archive = [IO.Compression.ZipFile]::OpenRead($zip)
    try {
        $prefix = 'UniversalSqueaker.Framework'
        $files = @{
            '1.7/Assemblies/UniversalSqueaker.Bootstrap.dll' = $bootstrap
            '1.7/UsFramework/UniversalSqueaker.Framework.dll' = $image
            'LICENSE' = Join-Path $hostRoot 'UsFramework/LICENSE'
        }
        foreach ($file in $files.Keys) {
            $stream = $archive.GetEntry("$prefix/$file").Open()
            try { $hash = (Get-FileHash -InputStream $stream).Hash }
            finally { $stream.Dispose() }
            if ((Get-FileHash -LiteralPath $files[$file]).Hash -ne $hash) { throw "Unexpected US file: $file" }
        }
        $original = [xml]::new()
        $stream = $archive.GetEntry("$prefix/1.7/UsFramework/Manifest.xml").Open()
        try { $original.Load($stream) }
        finally { $stream.Dispose() }
        if ($original.SelectSingleNode('/UsFramework[count(*)=1]/Candidate').OuterXml -cne $candidate.OuterXml) {
            throw 'The signed US candidate differs from the selected delivery.'
        }
    }
    finally { $archive.Dispose() }
    Write-Host "[standalone] Framework $($candidate.version), Bootstrap $channel"
}
