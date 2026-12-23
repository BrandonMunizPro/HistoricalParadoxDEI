# Etna native perimeter repair - 23 December 2026

Etna's rectangular exposed gap is repaired in the existing continuous native map.
The fix retains the full preblended source patch and keeps fine clipmap triangles
finite where they cross its boundary. Regional coastline, woodland, lighting and
material matching remain unfinished.

[Open before/after and camera-angle gallery](../../godot-prototype/evidence/terrain3d/etna-perimeter-repair-v1/comparison.html).
The first comparison uses the recorded original POC camera: 22 km distance,
8 degree pitch, 90 degree yaw, 42 degree FOV, D3D12 / RTX 3060 / 1600x900.

## Cause and runtime change

Two independent faults contributed:

1. The centred 2x2 streaming window could sit partly beyond Etna's 2x2 source.
   At the review pose it loaded only the eastern two tiles and cut through
   unblended interior relief, with a sampled 588.1494 m difference from the parent.
   Window selection now clamps to available source bounds. All four existing
   512-square, 25 m Etna tiles fit within the unchanged four-tile limit.
2. Keeping all tiles did not close the outer gap. The native shader invalidated
   vertices adjacent to missing data. Coarse clipmap triangles crossing the patch
   edge disappeared before the shared fragment mask could clip them. The new
   `campaign_fine_support.gd` samples the actual resident native parent's height
   array for these outside support vertices. Support is restricted to a band
   based on clipmap scale; farther vertices remain culled. Shared fine fragments
   still draw only inside the published mask and source rectangle.

The support sampler aliases the parent's existing GPU height-array RID and region
map using the public API already used by the installed Terrain3D particle adapter.
It creates no extra height texture. Bindings refresh after shader or regional
parent changes and are released before the parent arrays are retired. Existing
source holes remain respected. Frozen native resources, manifests, original
sources, source height/control bytes, ocean/LOD, IDs and saves are unchanged.

## Completed verification

| Check | Result | Evidence |
| --- | --- | --- |
| Source window selection | 31 checks pass; negative tile indices, Etna quadrants, single-tile sources and larger-source boundaries/interiors | [Headless report](../../godot-prototype/evidence/terrain3d/fine-window/2026-12-23T01-20-47/validation.json) |
| Actual Etna GPU acceptance | 206 checks pass; all four original height/control maps intact; zero sampled shared-authority error; maximum sampled outer fine/parent difference 1.0931396484375 m | [GPU report](../../godot-prototype/evidence/terrain3d/etna-perimeter/2026-12-23T01-20-13/validation.json) |
| GPU gap negative control | The old boundary-culling shader reproduces the gap with identical resident data and camera. Corrected shader fills 6,791 exposed pixels and introduces zero new exposed pixels. All 286 projected perimeter witnesses find native ground. | [Old shader](../../godot-prototype/evidence/terrain3d/etna-perimeter/2026-12-23T01-20-13/gpu-negative-control.png), [corrected shader](../../godot-prototype/evidence/terrain3d/etna-perimeter/2026-12-23T01-20-13/gpu-supported.png) |
| Perimeter and orbit | Four closer 14 km side poses and five 22 km pitch/yaw poses retain the same fine terrain, coarse terrain and camera; original renderer stays hidden | Gallery and GPU report above |
| Existing shared-fine travel regression | 58 checks pass across Strait -> Sicily -> Etna detail level -> Sicily fine detail. Zero source sample error, zero renderer switches, at least 7,156 visible source instances, four-tile maximum and six fine publications; persistent fine owner retained | [Regression report](../../godot-prototype/evidence/terrain3d/shared-fine-stream/2026-12-23T01-22-24/validation.json) |
| Source/evidence binding | 138 SHA-256 bindings and three passing acceptance reports | [Repair receipt](../../godot-prototype/evidence/terrain3d/etna-perimeter-repair-v1/receipt.json) |

Both final GPU processes exit 0, with no engine/script/shader/resource/RID-leak
errors in their saved logs. Existing source-image export warnings remain. The
headless process exits 0 with the known sandbox root-certificate-store startup
error; its 31 checks pass. Screenshot FPS values include transient preparation
and shader work and are not a performance benchmark.

Git-index verification also passes 1,318 source/evidence/catalog/native bindings,
15 active catalogs, 35 parent entries and three passing reports. Staged whitespace
checks pass; raw generated shader dumps retain their exact compiler whitespace.
No terrain data or asset changes are staged.

The red parent and green fine coverage tags are diagnostic materials only. MSAA
blends them to yellow at their shared edge; the check recognizes those mixtures
as covered terrain. The normal material is restored for all perimeter/orbit views.
Failed diagnostic runs are retained separately: the first neighbourhood probe
could not detect thin negative-control gaps, and a second colour classifier
mistook 12 yellow MSAA pixels for holes. Their failed reports are not acceptance.
No completed validation, source manifest or prior audit image was overwritten.

## Limits and next action

This closes the photographed Etna hole and verifies its sampled perimeter. It
does not certify all fine/coarse boundaries, complete gameplay contact or visual
parity across the map. The shared-fine regression records an interior fine/parent
difference of 292.780670166016 m elsewhere; that is an interior sample, not a
measurement of a boundary gap. Larger moving fine windows still need seam review.

Next restore the coarse regional shore's visual shape and sandy/rocky transition
from the existing source coast data. Start with the matched Thrace/Byzantium
headland pose, preserve native ocean and shared height/query ownership, and keep
its current before image. Follow with canopy/shadow readability and repeating
rock materials. Do not resume unrelated geographic expansion or treat this
single repair as whole-map visual completion.

Published repair/evidence commit: `0c81a05aed6ddffc050c95d03b7342823d82bded`, pushed
to `origin/main` and independently confirmed against the remote SHA. Workspace
clean and HEAD...origin/main 0/0 before this doc-only publication checkpoint.
