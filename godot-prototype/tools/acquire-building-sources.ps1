$ErrorActionPreference = 'Stop'
$destination = Join-Path $PSScriptRoot '../assets/settlement-buildings/source'
New-Item -ItemType Directory -Path $destination -Force | Out-Null
$existingManifest = Join-Path $destination 'manifest.json'
$revision = if (Test-Path -LiteralPath $existingManifest) { (Get-Content -LiteralPath $existingManifest -Raw | ConvertFrom-Json).revision } else { (Invoke-RestMethod 'https://api.github.com/repos/0ad/0ad/commits/master').sha }
$base = "https://raw.githubusercontent.com/0ad/0ad/$revision/binaries/data/mods/public/art/"
$records = [System.Collections.Generic.List[object]]::new()
function Acquire-Source([string]$relative) {
    $target = Join-Path $destination $relative
    New-Item -ItemType Directory -Path (Split-Path $target) -Force | Out-Null
    if (-not (Test-Path -LiteralPath $target)) { Invoke-WebRequest -UseBasicParsing -Uri ($base + $relative) -OutFile $target }
    $records.Add(@{path=$relative; source=($base+$relative); sha256=(Get-FileHash -LiteralPath $target -Algorithm SHA256).Hash.ToLower()})
}
Acquire-Source 'LICENSE.txt'
foreach ($name in @('farmstead','blacksmith','temple','storehouse','dock','corral','market','civic_centre')) {
    $relative = "actors/structures/romans/$name.xml"
    Acquire-Source $relative
    [xml]$actor = Get-Content -LiteralPath (Join-Path $destination $relative)
    foreach ($mesh in $actor.SelectNodes('//mesh')) { Acquire-Source ('meshes/'+$mesh.InnerText) }
    foreach ($texture in $actor.SelectNodes('//texture')) {
        $file = 'textures/skins/'+$texture.file
        if (-not $records.Exists([Predicate[object]]{param($record) $record.path -eq $file})) { Acquire-Source $file }
    }
}
@{revision=$revision; author='Wildfire Games and 0 A.D. contributors'; license='CC-BY-SA-3.0'; files=$records} | ConvertTo-Json -Depth 8 | Set-Content -LiteralPath (Join-Path $destination 'manifest.json') -Encoding UTF8
Write-Output "BUILDING_SOURCES_ACQUIRED revision=$revision files=$($records.Count)"
