# Foliage work-region lifecycle

17 November 2026. `terrain3d_foliage_regions.gd` manages a dedicated, prepared,
initially empty native foliage adapter. Work regions are geographic rendering
chunks, not political regions or authorization to publish a terrain cutover.

## Staging, loading and unloading

`stage_region(id, bounds, revision, owners)` validates geographic bounds, root
containment, unique owners/instance IDs and bounded saved-state shape without
changing native draw data. `activate_region(id)` prepares the complete loaded
selection and commits only after adapter validation succeeds. Failed activation
preserves the catalog, loaded selection and previous native instances.

Changed committed content needs a newer revision. An explicit staged owner
transfer may reference a future releasing region, but activation rechecks the
actual committed catalog: the releasing version must commit first. Other active
owners and painted/unowned native mesh slots are preserved.

`unload_region(id)` removes only that region's draw batches and retains its
geographic data in the catalog. `reload_region(id)` reconstructs the same region
from retained anchors, re-sampling current terrain. Catalogs are limited to 256
work regions and the shared state limits of 1,024 owners / 65,536 instances.

## Recovery

The manager saves the complete committed catalog, including unloaded regions,
and a separate active-region selection. Staged, uncommitted content is not saved.
A cold restore validates the complete catalog and source/asset bindings before
uploading only the active subset. Unloaded entries can be reloaded afterward.
Invalid saved claims, revisions, owner assignments or native placements preserve
the previous live state. File writes use the shared staged replacement helper.

`close(path)` optionally saves first, then releases only the adapter's dedicated
slots and disconnects following. Failed save/release does not silently discard
the manager. The caller must unload/close foliage before evicting its native
terrain data/provider; this module does not load or evict Terrain3D height regions.

The manager follows authority edits through its adapter. `tick()` retries pending
refresh when readiness returns. External mutation of its dedicated adapter's
logical batches is treated as a conflict rather than being overwritten.

## Verification

**46 GPU checks passed** in `tools/terrain3d-foliage-regions-validate.gd`, covering
staging without rendering, independent regions, unload/reload, rollback on failed
activation, staged owner transfer ordering, region/owner identity validation,
disk save, fresh-adapter cold restore, active/unloaded selection and shutdown.
Unowned painted instances survive the complete sequence. Conflict, future unloaded
coverage and failed save-before-close paths also preserve existing state.

Evidence: `godot-prototype/evidence/terrain3d/m0c-foliage-regions.json`. Run Godot
with desktop/GPU access, `--path godot-prototype`,
`--script res://tools/terrain3d-foliage-regions-validate.gd`, a local log path,
and `-- --building-test-no-save`.

Limits: this is foliage batch lifecycle, not terrain-data streaming, camera-driven
region selection, whole-campaign save integration, frame-budget acceptance or
an atomic campaign renderer switch. Normal campaign terrain is still legacy.
