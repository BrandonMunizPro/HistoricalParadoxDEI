$ErrorActionPreference = 'Stop'
$referenceProject = [IO.Path]::GetFullPath((Join-Path $PSScriptRoot '..'))
$referenceArchivePath = [IO.Path]::GetFullPath((Join-Path $referenceProject '../.runtime/terrain3d/Terrain3D_v1.1.0-stable.zip'))
$referenceDestination = [IO.Path]::GetFullPath((Join-Path $referenceProject 'demo'))
if (Test-Path -LiteralPath $referenceDestination) { throw 'A demo directory exists; inspect it before installing reference content.' }
if ((Get-FileHash -LiteralPath $referenceArchivePath -Algorithm SHA256).Hash -ne '51B78BC758F5759CBC8EAAAB14E5CF4E8661717E265FDD760F5ABF945F15B243') { throw 'Unexpected reference archive hash.' }
Add-Type -AssemblyName System.IO.Compression.FileSystem
$referenceArchive = [IO.Compression.ZipFile]::OpenRead($referenceArchivePath)
$referenceFiles = @()
try {
    foreach ($referenceEntry in $referenceArchive.Entries) {
        if (-not $referenceEntry.FullName.StartsWith('demo/')) { continue }
        if ($referenceEntry.FullName.EndsWith('/')) { continue }
        $referenceTarget = [IO.Path]::GetFullPath((Join-Path $referenceProject $referenceEntry.FullName))
        if (-not $referenceTarget.StartsWith($referenceDestination + [IO.Path]::DirectorySeparatorChar, [StringComparison]::OrdinalIgnoreCase)) { throw 'Reference path escapes the demo directory.' }
        New-Item -ItemType Directory -Force -Path ([IO.Path]::GetDirectoryName($referenceTarget)) | Out-Null
        [IO.Compression.ZipFileExtensions]::ExtractToFile($referenceEntry, $referenceTarget, $false)
        $referenceFiles += @{ path = $referenceEntry.FullName; sha256 = (Get-FileHash -LiteralPath $referenceTarget -Algorithm SHA256).Hash.ToLowerInvariant() }
    }
} finally { $referenceArchive.Dispose() }
@{ source = 'https://github.com/TokisanGames/Terrain3D/releases/tag/v1.1.0-stable'; role = 'Upstream visual reference; fictional demo landscape, not campaign geography'; files = $referenceFiles } | ConvertTo-Json -Depth 5 | Set-Content -LiteralPath (Join-Path $referenceDestination 'installation-manifest.json') -Encoding UTF8
Write-Output "TERRAIN3D_REFERENCE_INSTALLED files=$($referenceFiles.Count)"
