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

function Assert-SrAssembly([string]$Path, [switch]$Standalone, [switch]$LegacyRelease) {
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
        if ($name -ceq 'SqueakyRatkin.Managed') {
            # A native launcher must not carry the host, its SDK or settings persistence.
            foreach ($handle in $md.AssemblyReferences) {
                $dependency = $md.GetString($md.GetAssemblyReference($handle).Name)
                if ($dependency -match '^(UniversalSqueaker|SqueakyRatkin)') { throw "Managed launcher references $dependency." }
            }
            $members = foreach ($handle in $md.MemberReferences) { $md.GetString($md.GetMemberReference($handle).Name) }
            $types = foreach ($handle in $md.TypeReferences) { $md.GetString($md.GetTypeReference($handle).Name) }
            if ('Dialog_ModSettings' -cnotin $types -or 'get_ModHandles' -cnotin $members -or
                'GetSettings' -cin $members -or 'WriteSettings' -cin $members -or 'ModSettings' -cin $types) {
                throw 'Expected a settings launcher without its own settings store.'
            }
        }
        if ($name -eq 'UniversalSqueaker.Bootstrap' -and ($assembly.Version -ne [version]'1.0.0.0' -or
            (Get-FileHash -LiteralPath $Path).Hash -ne '6e88a1ca259543d422b9767e4d39cd3e71b09d803410996ff6d4fbd5ba8fe4bc')) {
            throw 'Expected the frozen Bootstrap 1.0.0.0 binary.'
        }
        $hasResolver = $false
        $flavor = $null
        foreach ($handle in $md.TypeDefinitions) {
            $definition = $md.GetTypeDefinition($handle)
            $type = $md.GetString($definition.Name)
            if ($type -cin 'EmbeddedDocument', 'EmbeddedSettings', 'UsAtomicConfigFile', 'UsConfigFormat') {
                throw "Retired SDK type in $name : $type"
            }
            if ($Standalone -and $type -ceq 'UsClient' -and $md.GetString($definition.Namespace) -ceq 'UniversalSqueaker.Sdk') {
                foreach ($methodHandle in $definition.GetMethods()) {
                    $method = $md.GetMethodDefinition($methodHandle)
                    if ($md.GetString($method.Name) -cne 'Resolve') { continue }
                    if (!($method.ImplAttributes -band [Reflection.MethodImplAttributes]::NoInlining)) {
                        throw 'UsClient.Resolve must be marked NoInlining.'
                    }
                    $hasResolver = $true
                }
            }
            if ($LegacyRelease -and $type -ceq 'SqueakyRatkinMod' -and $md.GetString($definition.Namespace) -ceq 'SqueakyRatkin') {
                foreach ($fieldHandle in $definition.GetFields()) {
                    $field = $md.GetFieldDefinition($fieldHandle)
                    if ($md.GetString($field.Name) -cne 'BuildFlavor') { continue }
                    $constant = $md.GetConstant($field.GetDefaultValue())
                    $flavor = [Text.Encoding]::Unicode.GetString($md.GetBlobBytes($constant.Value))
                }
            }
        }
        if ($Standalone -and !$hasResolver) { throw 'Missing UniversalSqueaker.Sdk.UsClient.Resolve.' }
        if ($LegacyRelease -and $flavor -cne 'github') { throw 'RimWorld 1.6 requires the GitHub build flavor for release.' }
    }
    finally {
        if ($null -ne $pe) { $pe.Dispose() }
        $stream.Dispose()
    }
}

function Assert-SrCarriers([string]$Root) {
    foreach ($folder in '1.7/Assemblies', '1.7/UsKernel') {
        $path = Join-Path $Root $folder
        if ((Test-Path -LiteralPath $path) -and (Get-ChildItem -LiteralPath $path -Recurse -File -Force)) {
            throw "Retired payload under $folder."
        }
    }
}

function Assert-SrStandalone([string]$Root, [string]$ProjectRoot = $Root, [switch]$Release) {
    Assert-SrCarriers $Root
    & (Join-Path $PSScriptRoot 'verify-voicepack-xml-abi.ps1') -ProjectRoot $ProjectRoot -PayloadRoot $Root
    $hostRoot = Join-Path $Root '1.7/Standalone'
    $bootstrap = Join-Path $hostRoot 'Assemblies/UniversalSqueaker.Bootstrap.dll'
    $image = Join-Path $hostRoot 'UsFramework/UniversalSqueaker.Framework.dll'
    $text = Get-Content -LiteralPath (Join-Path $hostRoot 'UsFramework/Manifest.xml') -Raw
    $manifest = [xml]$text
    $requirement = $manifest.SelectSingleNode('/UsFramework[count(*)=2]/Requirement[
        @packageId="coahuilite.squeakyratkin" and @target="RimWorld17" and @protocol="1" and
        @min="0.8.7" and @maxExclusive="1.0.0" and count(@*)=5 and not(node())]')
    $candidate = $manifest.SelectSingleNode('/UsFramework/Candidate[@target="RimWorld17" and @protocol="1" and @version="0.8.8"]')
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

    Assert-SrAssembly (Join-Path $Root '1.6/Assemblies/SqueakyRatkin.dll') -LegacyRelease:$Release
    Assert-SrAssembly (Join-Path $Root '1.7/Managed/Assemblies/SqueakyRatkin.Managed.dll')
    Assert-SrAssembly (Join-Path $hostRoot 'Assemblies/SqueakyRatkin.dll') -Standalone
    Assert-SrAssembly $bootstrap
    Assert-SrAssembly $image
    Write-Host "[standalone] Verified UsClient.Resolve NoInlining, frozen Bootstrap 1.0.0.0 and Framework $($candidate.version)."
}
