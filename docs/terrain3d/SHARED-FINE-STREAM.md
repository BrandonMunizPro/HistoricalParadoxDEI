# Shared native fine terrain

The continuous campaign now has a host-owned fine Terrain3D node independent of
the coarse regional/scenery scene. It selects at most a 2 by 2 window of the
accepted native source regions. A small worker selects immutable CPU image
references; native region publication and GPU map updates run on the main thread.
This does not move the expensive GPU publication onto a worker.

The original native region dimensions are intentional. Terrain3D's 32 by 32
region-index range cannot address the existing regional coordinates if the
rasters are split into 256-vertex regions without rebasing the entire frame.
The runtime must use `change_region_size`; assigning the editor property alone
leaves an empty runtime node at its default size.

Fine source height/control images are unchanged. Deleted native region records
have their maps cleared before retirement. Immutable CPU source images remain
for the current regional source, and the source scene initially loads its full
fine terrain before adoption, so this is not a peak RAM reduction claim or a
completed direct-from-disk streaming pipeline.

Parent and fine shaders use a published resident-tile mask and the accepted
ownership rectangle. The parent draws where a fine tile is absent; original
whole-patch cutouts are disabled. The distant native overview continues to fill
outside the actual coarse region mask. The original campaign renderer remains
hidden and its camera non-current.

Scenery keeps the last complete visible MultiMesh buffer while its heights are
realigned to the private native visual authority. An additional terrain change
restarts unfinished sampling. Publication changes only height; material and
culling conversion are not repeated. Native tree substitution waits for complete
realignment and uses existing scenery proxies in the meantime. Source scenery
cell identities, horizontal attributes and original manifests remain intact.

Regional detail changes keep the Terrain3D material/assets containers alive and
copy source settings into them. Replacing a live container invalidated render
material handles in this plugin build; removing and reattaching the node crashed
the plugin. Both failed approaches were removed. Source templates remain separate
from the live containers. Etna deliberately has no fine-ocean material; its native
parent continues to own water, as in the accepted regional source.

The plugin's detached material duplication loses live custom uniform values.
The adapter therefore captures source shader parameters before freeing the
source Terrain3D and explicitly restores them after shared-node initialization.
CPU raster checks alone missed the resulting missing-ground bug; final evidence
also checks live source uniforms and actual GPU fine-ground contribution with
both native oceans disabled, then inspects the restored ground/water image.

Final RTX 3060 / D3D12 verification passed: 58 live raster/GPU/regional/detail
checks, 20,036 deterministic scenery-buffer/lifecycle checks, 118 orbit/mode/core
travel checks and 14 actual launcher/window/close checks. All four final logs
contain no engine/script errors. The actual launcher uses `--view=pellaro`;
its native loading cover released after 40.087 seconds with no visible pending
scenery. Final ground/water screenshots were inspected.

Evidence is bound by
`godot-prototype/evidence/terrain3d/shared-fine-stream-v1/receipt.json`: 8,121 inputs,
21 evidence files, 8,112 prior inputs unchanged and only three permitted prior
controller/scenery/test inputs changed. Verify with
`node godot-prototype/tools/terrain3d-shared-fine-receipt.mjs --verify`.
Earlier prototype reports are retained but are not the accepted evidence.

The Strait window uses four of six native regions: 16,777,216 fine map texels
versus 25,165,824 for its full source. This does not imply every dataset shrinks:
the Taormina source itself has four regions. Final native map publications took
25-425 ms, with Strait updates taking 273-425 ms. Interior fine/coarse height
differences reached 292.78 m; those samples are not boundary seam measurements.
Coarse regional/scenery replacement, actual boundary height/coast/water joins,
publication stalls and gameplay picking/building contacts remain. This is not
public region activation or completion of the whole migration.

The only map launchers remain `Open-Italy-Sicily.cmd` (reference) and
`Open-Continuous-Campaign.cmd` (native). No new launcher or rebuilt terrain dataset
is introduced by this stage.
