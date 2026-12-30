function Get-SrFrameworkSource([string]$ProjectRoot) {
    $dir = [IO.Path]::GetFullPath((Join-Path $ProjectRoot 'Source/SqueakyRatkin.1.7'))
    $project = [xml](Get-Content -Raw -LiteralPath (Join-Path $dir 'SqueakyRatkin.csproj'))
    $properties = $project.Project.PropertyGroup
    [pscustomobject]@{
        Path = [IO.Path]::GetFullPath($properties.FrameworkZip, $dir)
        Sha256 = $properties.FrameworkHash
        Url = $properties.FrameworkUrl
    }
}

function Assert-SrAssembly([string]$Path) {
    $stream = [IO.File]::OpenRead($Path)
    try {
        $pe = [Reflection.PortableExecutable.PEReader]::new($stream)
        foreach ($entry in $pe.ReadDebugDirectory()) {
            if ($entry.Type -in 'CodeView', 'EmbeddedPortablePdb', 'PdbChecksum') {
                throw "Unexpected PDB data in $(Split-Path -Leaf $Path)."
            }
        }
        $md = [Reflection.Metadata.PEReaderExtensions]::GetMetadataReader($pe)
        $assembly = $md.GetAssemblyDefinition()
        $name = $md.GetString($assembly.Name)
        if ($name -cne [IO.Path]::GetFileNameWithoutExtension($Path)) { throw "Unexpected assembly: $name" }
        if ($name -eq 'UniversalSqueaker.Bootstrap' -and $assembly.Version -ne [version]'1.0.0.0') {
            throw 'Expected Bootstrap 1.0.0.0.'
        }
        foreach ($handle in $md.TypeDefinitions) {
            $type = $md.GetString($md.GetTypeDefinition($handle).Name)
            if ($type -cin 'EmbeddedDocument', 'EmbeddedSettings', 'UsAtomicConfigFile', 'UsConfigFormat') {
                throw "Retired SDK type in $name : $type"
            }
        }
    }
    finally {
        if ($null -ne $pe) { $pe.Dispose() }
        $stream.Dispose()
    }
}

function Assert-SrStandalone([string]$Root, [string]$ProjectRoot = $Root) {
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
    $text = Get-Content -LiteralPath (Join-Path $hostRoot 'UsFramework/Manifest.xml') -Raw
    $manifest = [xml]$text
    $requirement = $manifest.SelectSingleNode('/UsFramework[count(*)=2]/Requirement[
        @packageId="coahuilite.squeakyratkin" and @target="RimWorld17" and @protocol="1" and
        @min="0.8.7" and @maxExclusive="1.0.0" and count(@*)=5 and not(node())]')
    $candidate = $manifest.SelectSingleNode('/UsFramework/Candidate[@target="RimWorld17" and @protocol="1" and @version="0.8.7"]')
    if (!$requirement -or !$candidate -or (Get-FileHash -LiteralPath $image -Algorithm SHA256).Hash -ne $candidate.sha256) {
        throw 'Missing or incompatible SR requirement, candidate or Framework image.'
    }

    $source = Get-SrFrameworkSource $ProjectRoot
    if ((Get-FileHash -LiteralPath $source.Path -Algorithm SHA256).Hash -ne $source.Sha256) {
        throw 'US framework archive SHA-256 mismatch.'
    }
    $archive = [IO.Compression.ZipFile]::OpenRead($source.Path)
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
        $reader = [IO.StreamReader]::new($archive.GetEntry("$prefix/1.7/UsFramework/Manifest.xml").Open())
        try { $original = $reader.ReadToEnd() }
        finally { $reader.Dispose() }
        $pattern = '<Candidate\b[^>]+/>'
        $candidates = [regex]::Matches($text, $pattern)
        if ($candidates.Count -ne 1 -or $candidates[0].Value -cne [regex]::Match($original, $pattern).Value -or
            ([xml]$original).UsFramework.Candidate.OuterXml -cne $candidate.OuterXml) {
            throw 'US candidate differs from the release archive.'
        }
    }
    finally { $archive.Dispose() }

    Assert-SrAssembly (Join-Path $Root '1.6/Assemblies/SqueakyRatkin.dll')
    Assert-SrAssembly (Join-Path $hostRoot 'Assemblies/SqueakyRatkin.dll')
    Assert-SrAssembly $bootstrap
    Assert-SrAssembly $image
    Write-Host "[standalone] Verified Bootstrap 1.0.0.0 and Framework $($candidate.version)."
}
