# Native foliage persistence and first preserved asset

17 November 2026. Verified backend substeps; normal campaign rendering remains
legacy. These checks do not authorize a region cutover or redesign Roman art.

## Geographic saved state

`terrain3d_foliage_state.gd` serializes ordinary JSON with a version, provider ID,
prepared surface-bundle SHA-256, prepared asset-slot mapping and owner batches.
Records preserve stable instance/asset IDs, longitude/latitude doubles, metre root
offsets, scale, yaw and tint. No local render transforms or executable Variants are
deserialized. Restoring re-samples current ground heights before changing native
instances. Unknown versions, mismatched bundles/assets, invalid records, duplicate
IDs, unavailable placement and budget failures leave previous batches intact.

Limits: 32MiB per state file, 1,024 owners, 65,536 instances. Asset indices parsed
from JSON are compared numerically because Godot parses JSON numbers as floats.
The save uses full-precision JSON to preserve geographic doubles.

`save_file` accepts `user://terrain3d/...` or workspace-local
`.runtime/terrain3d/...` paths. It stages and flushes a temporary file, then
replaces the destination through the filesystem rename operation. Failed
preparation preserves the existing file; paths to campaign source assets and
linked path components are rejected. This is not a guarantee against all OS or
storage failures during power loss. Save before releasing the adapter.

The codec does not write edited Terrain3D region files, persist the entire campaign
or alter the existing development save format. It requires the same prepared
bundle and asset mapping on restore; a later bundle migration needs an explicit
rebind procedure, not a silent asset substitution. Campaign save/UI integration
and whole-registry recovery remain M0C.3 work.

## Terrain edit refresh

`adapter.follow_surface_changes()` opts into shared-authority notifications. Work
is deferred until publication notification finishes, and same-frame edits coalesce.
A failed refresh keeps `pending_refresh` true without an endless deferred retry;
the owner calls `flush_surface_changes()` when readiness returns. `release()`
disconnects following after releasing its owned data. An owner must still provide
streaming/lifecycle control; this is not an automatic campaign attachment.

GPU verification: **38 checks passed**, including a fresh adapter restoring from
disk, exact ownership-state roundtrip, current terrain contact, invalid save
rejection, same-frame coalescing, renderer availability recovery, valid-file
preservation and clean disconnection. Evidence:
`godot-prototype/evidence/terrain3d/m0c-foliage-state.json`.

## Existing wheat converted to metres

`terrain3d_mesh_baker.gd` creates a new uniformly scaled triangle mesh and neutral
PackedScene; the original remains unchanged. Shader/material unit dependence must
be explicitly reviewed. It does not automatically port old canopy shaders, custom
instance data, blend shapes, imported LODs or arbitrary material effects.

The first derivative is `assets/terrain3d/foliage/grain-wheat.tscn`: the current
grain farm's wheat mesh, shader and texture, with vertices converted from kilometres
to metres. Height is 1.1m. This preserves existing crop art; it is not the deferred
AAA art pass. Provenance hashes and bounds are recorded in
`grain-wheat.manifest.json`. Regenerate only with
`tools/terrain3d-bake-wheat.gd` when its reviewed source changes.

GPU verification: **20 checks passed**, covering source/output hashes, untouched
source geometry, neutral transforms, shape/UV/winding/material/texture fidelity,
native mesh registration and actual upload of **81 wheat clumps**. Maximum vertex
conversion error was **0m**. Rendering capture:
`godot-prototype/evidence/terrain3d/native-wheat.png`; report:
`godot-prototype/evidence/terrain3d/m0c-native-wheat.json`.

The isolated crop patch is a rendering fixture, not an assertion of agricultural
land use at that position. It is not added to the normal game or any settled field.
Native trees, biome/plot batch ownership, final LOD/material budgets and normal
campaign attachment remain open.

## Re-run

Use Godot 4.7.2 from the repository root with `--path godot-prototype`, a local
`--log-file` under `.runtime/terrain3d`, and `-- --building-test-no-save`.

```text
--script res://tools/terrain3d-foliage-state-validate.gd
--script res://tools/terrain3d-wheat-validate.gd
```

Both suites require GPU access. Only regenerate the derivative when necessary:
`--headless --script res://tools/terrain3d-bake-wheat.gd`. The bake writes new
derivative resources; neither validation suite modifies original campaign assets.
