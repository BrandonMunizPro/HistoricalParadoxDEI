# Coverage guard and native instancer backend

Checkpoint: 16 November 2026. M0C.2b guard implementation and M0C.2c native
instancer backend are verified substeps. Parent campaign integration remains open.

## Coverage

`terrain_coverage_guard.gd` conservatively divides the geographic work rectangle
at every published region edge. Every resulting ownership cell must belong to
native terrain. This detects gaps narrower than the surface sampling interval.
It then probes rotated footprint grids or route corridors, including centerlines,
at a declared metre spacing. Queries reject unavailable data, required-land mask
failures and publication changes during sampling. Footprints/routes have bounded
sample budgets (65,536) and ownership-cell budgets (16,384).

Building foundations use the full native footprint and its sampled minimum height;
the legacy path preserves existing behavior. Native farm updates guard the whole
conservative plot, including field rotations, yard, threshing area and fences.
An unsafe plot hides as a unit; this does not trim or redesign fields.

Limits: rectangle coverage is deliberately conservative around rotated footprints
and curved geographic edges. Surface masks/data holes are tested only at the
declared sampling interval. This does not prove arbitrary sub-grid holes, visual
seam continuity, unloaded-region streaming, street integration or historical land
use. The route guard is available but not connected to every existing street/path
consumer. Before native campaign cutover, add revision/readiness-safe foundation
caching and profile the dense queries; native foundation probes currently repeat.

Evidence: `godot-prototype/evidence/terrain3d/m0c-coverage.json` (**24 checks**),
and updated `m0c-placement.json` (**36 GPU checks**). Building chains (**1,689**)
and grain farms (**78**) also passed after the guard integration.

## Native instancer adapter

`terrain3d_foliage_adapter.gd` accepts an existing ready Terrain3D node, the shared
authority and that node's provider ID. It does not attach itself to the campaign,
change its renderer or save any files.

Register dedicated empty, enabled mesh slots with unique asset IDs. The adapter
leases slots using weak references on the terrain node. Painted/populated slots
and slots held by another adapter cannot be claimed. Implicit asset root offsets
must be zero; explicit offsets may be declared per instance.

Replace an owner batch with records containing stable `id`, `asset_id`, geographic
`lon`/`lat`, optional metre-scale `Vector3 scale`, radians `yaw`, `height_offset_m`
and `Color color`. IDs must be unique across owner batches. Roots must query ready
land on the designated provider, using the authority's current coordinate frame
and height. Input failures preserve previous placements. The total owned instance
budget is 65,536. Remove an owner batch or explicitly `release` an adapter to clear
only its dedicated mesh slots.

Refresh re-samples retained geographic anchors after terrain edits. The adapter
detects external changes to transforms/colors in its dedicated slots and refuses
to overwrite them. It deliberately excludes Terrain3D's renderer dirty flag from
that content fingerprint. A conflict needs explicit resolution, not silent erasure.

Terrain3D 1.1 uses RenderingServer RIDs internally for these mesh instances;
scene-tree MultiMeshInstance3D node searches are not a valid upload check.
This was verified against the installed version's
[tagged native source](https://github.com/TokisanGames/Terrain3D/blob/v1.1.0-stable/src/terrain_3d_instancer.cpp).
The GPU test checks the native asset's actual rendered instance count.

Evidence: `godot-prototype/evidence/terrain3d/m0c-native-foliage.json`, **29 checks
passed**. Disposable generated cards isolate backend behavior from art. Tests cover
stable-ID replacement, negative region coordinates, terrain edits, independent
owners/adapters, painted-instance preservation, release, external conflicts,
native rendering counts and released terrain. These cards are not campaign art.

Limits: queued native renderer updates are not the campaign's atomic renderer/state
cutover transaction. The adapter requires prepared assets; it does not convert old
kilometre meshes, their custom instance shader data or materials. Full field/biome
rules must validate placement before supplying root records. Automatic source edit
subscription, durable owner-batch persistence, streamed batch loading, final LODs,
memory/frame budgets and campaign attachment remain open. No campaign foliage has
been replaced by this backend yet.

## Re-run

Use the known Godot 4.7.2 console binary, repository working directory and
`--path godot-prototype`. Script arguments:

```text
--headless --script res://tools/terrain-coverage-validate.gd
--script res://tools/terrain-placement-validate.gd
--script res://tools/terrain3d-foliage-validate.gd
```

The latter two require desktop/GPU access. Add local `--log-file` paths under
`.runtime/terrain3d` and `-- --building-test-no-save`. Native foliage validation
changes only loaded region data in memory; it does not save it or rewrite the
source asset resource.
