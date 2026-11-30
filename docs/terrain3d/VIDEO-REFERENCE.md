# Terrain3D video comparison and RTX 3060 check

Reference supplied by the user:
[GameFromScratch video, 4:27](https://www.youtube.com/watch?v=kD6GCH1odnk&t=267s).
I inspected the public preview frames around 4:25–4:30. They show a steep mountain
landscape with winding water channels and strong rock/grass material separation.
This differs substantially from the gently rolling, sparse Roma import.

The original preview established height-data import and camera operation. It
did not recreate the video's terrain shapes, cliffs, water features, materials
or scene composition. Installing a renderer does not add those automatically.
The Roma height source is filtered modern DEM data with gentle relief; it is
not appropriate to invent the video's mountains at that location.

## Inspect the actual reference rendering

Restart the game and open **Settings → Open Terrain3D reference demo**.
WASD/arrows pan, right drag orbits, and the wheel zooms. Return or close the
window to resume the campaign. The background campaign's updates and 3D rendering
are suspended while the preview is open, then restored.

![Actual RTX 3060 reference render](../../godot-prototype/evidence/terrain3d/reference.png)

The scene uses the official Terrain3D 1.1.0 release's bundled landscape,
material configuration, texture assets and ocean. It demonstrates the same
plugin on the user's GPU; it is not claimed to be the exact imported mountain
map at 4:27 or the full campaign implementation. The upstream demo is retained
unchanged under `godot-prototype/demo`; our camera wrapper is
`terrain3d_reference.tscn`.

## Measured hardware result

The native test identified **NVIDIA GeForce RTX 3060 Laptop GPU**, using Vulkan
Forward+, 1280×720, 4× MSAA, VSync disabled. After 90 warmup frames, 180 fixed-view
frame intervals were sampled. The reference scene measured approximately
**80 FPS** (about 12–13ms per frame), with roughly ten million rendered triangles
including the upstream tessellated terrain/ocean. The exact timings, draw calls,
resolution and sampled video allocation are in
[reference-profile.json](../../godot-prototype/evidence/terrain3d/reference-profile.json).

This is a short standalone fixed-view measurement, not a final campaign FPS
guarantee or a result at 1080p/4K. It is evidence that the poor appearance of the
first Roma preview was not caused by the GPU refusing to render richer terrain.
Scene content, materials, source detail and configuration explain that visual gap.

## Changes to Roma

The geographic preview now uses the upstream ground/cliff material setup,
with consistent texture-array formats and the existing soil material. Its
geographic heights and original source bytes remain unchanged. Background noise
terrain is disabled to avoid inventing land beyond the imported region.

![Roma using the reference ground treatment](../../godot-prototype/evidence/terrain3d/roma-comparison.png)

The missing river/coastal rendering, vegetation, district integration and broader
map conversion remain separate work. The preview does not yet reach the video's
environment quality simply by borrowing its ground materials.

## Provenance and validation

The source release is
[Terrain3D 1.1.0-stable](https://github.com/TokisanGames/Terrain3D/releases/tag/v1.1.0-stable).
The archive's pinned SHA256 and per-file reference hashes are recorded in
`demo/installation-manifest.json`. `tools/install-terrain3d-reference.ps1`
validates extraction paths and refuses to overwrite an existing demo directory.
Terrain3D's MIT license is retained in its addon directory. Demo textures are
AmbientCG CC0 assets; links and licensing remain in
`demo/assets/textures/asset_licenses.txt`.

`tools/terrain3d-reference-profile.gd` reproduces the measured views.
`tools/terrain3d-validate.gd` verifies geographic heights, texture-array formats,
camera controls, and repeated opening/closing of both campaign preview windows.
