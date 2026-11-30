# Native surface contact sampling correction

25 November 2026. The combined nine-region guard diagnostic exposed raw native
pixel heights being used for contact queries. At a fractional point near an
internal boundary, the raw query differed from interpolated reference data by
**1.54023233418005 m**. This was a sampling API mistake, not corrupt imported
height maps: all **2,304** checked saved vertices matched exactly.

The official [1.1.0 source](https://github.com/TokisanGames/Terrain3D/blob/v1.1.0-stable/src/terrain_3d_data.cpp)
provides `get_surface_height()` for interpolation and control-hole handling.
Its normal sampler uses that surface query too. Native provider now calls it
and rejects unavailable/nonfinite requested normals. Existing tiny grid snapping
remains; the native surface API itself snaps positions within 1 cm of vertices.
Boundary interpolation probes use 2 cm offsets to test outside that snap radius.

Dedicated analytic-plane GPU fixture passed **25 checks**: fractional and negative
region-boundary queries, exact independently calculated heights/normals, actual
control-hole rejection/recovery, missing neighbor rejection and shared preview
revision invalidation on hole edits. Maximum analytic error **0.000003051944077 m**.
`terrain3d_map_view.gd` now invalidates its sampling authority on control-map as
well as height-map changes. This does not implement production atomic terrain
editing/publication; that remains a separate integration gate.

GPU regressions passed after the height API correction: shared foundation
**1,277**, placement **36**, native foliage **29**, actual campaign private-origin/
authored environment/native-crop audit **74**. Final runs after the additional
control-map hook passed: preview **20**, viewport **74**, actual campaign **74**.
The later nine-region guard campaign stage passed **75**. Logs use
`.runtime/terrain3d/surface-final-*.log` and `guard-bundle-campaign-stage.log`.

Evidence `m0c-native-surface-sampling.json`; log
`.runtime/terrain3d/native-surface-control-regression.log`. Existing unsaved-default
asset warning remains. Earlier contact diagnostics based on raw pixel queries
are historical and do not certify the corrected fractional surface contract.
