$ErrorActionPreference = 'Stop'
$terrainProject = [IO.Path]::GetFullPath((Join-Path $PSScriptRoot '..'))
$terrainArchivePath = [IO.Path]::GetFullPath((Join-Path $terrainProject '../.runtime/terrain3d/Terrain3D_v1.1.0-stable.zip'))
$terrainDestination = [IO.Path]::GetFullPath((Join-Path $terrainProject 'addons/terrain_3d'))
if (Test-Path -LiteralPath $terrainDestination) { throw 'Terrain3D already exists; inspect it before upgrading.' }
if (-not (Test-Path -LiteralPath $terrainArchivePath)) {
    New-Item -ItemType Directory -Force -Path ([IO.Path]::GetDirectoryName($terrainArchivePath)) | Out-Null
    Invoke-WebRequest -Uri 'https://github.com/TokisanGames/Terrain3D/releases/download/v1.1.0-stable/Terrain3D_v1.1.0-stable.zip' -OutFile $terrainArchivePath
}
$terrainHash = (Get-FileHash -LiteralPath $terrainArchivePath -Algorithm SHA256).Hash
if ($terrainHash -ne '51B78BC758F5759CBC8EAAAB14E5CF4E8661717E265FDD760F5ABF945F15B243') { throw 'Terrain3D archive differs from the pinned downloaded release.' }
Add-Type -AssemblyName System.IO.Compression.FileSystem
$terrainArchive = [IO.Compression.ZipFile]::OpenRead($terrainArchivePath)
$terrainFiles = @()
try {
    foreach ($terrainEntry in $terrainArchive.Entries) {
        if (-not $terrainEntry.FullName.StartsWith('addons/terrain_3d/')) { continue }
        if ($terrainEntry.FullName.EndsWith('/')) { continue }
        $terrainTarget = [IO.Path]::GetFullPath((Join-Path $terrainProject $terrainEntry.FullName))
        if (-not $terrainTarget.StartsWith($terrainDestination + [IO.Path]::DirectorySeparatorChar, [StringComparison]::OrdinalIgnoreCase)) { throw 'Archive path escapes the addon directory.' }
        New-Item -ItemType Directory -Force -Path ([IO.Path]::GetDirectoryName($terrainTarget)) | Out-Null
        [IO.Compression.ZipFileExtensions]::ExtractToFile($terrainEntry, $terrainTarget, $false)
        $terrainFiles += @{ path = $terrainEntry.FullName; sha256 = (Get-FileHash -LiteralPath $terrainTarget -Algorithm SHA256).Hash.ToLowerInvariant() }
    }
} finally { $terrainArchive.Dispose() }
@{ version = '1.1.0'; license = 'MIT'; source = 'https://github.com/TokisanGames/Terrain3D/releases/tag/v1.1.0-stable'; archiveSha256 = $terrainHash.ToLowerInvariant(); files = $terrainFiles } | ConvertTo-Json -Depth 5 | Set-Content -LiteralPath (Join-Path $terrainDestination 'installation-manifest.json') -Encoding UTF8
Write-Output "TERRAIN3D_INSTALLED files=$($terrainFiles.Count) version=1.1.0"
