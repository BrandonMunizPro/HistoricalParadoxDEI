# Campaign camera projection and picking boundary

M0C.3a verified component, 17 November 2026. `terrain_campaign_camera.gd` prepares
and commits a metre-space camera from the existing kilometre-space campaign
camera. It does not attach a native viewport or switch any campaign region.

The bridge preserves perspective, orthogonal and frustum projection, FOV,
keep-aspect mode, cull mask, offsets and clip distances. Dimensional properties
convert from kilometres to metres. It never mutates the source camera.
Source and target viewports must have matching aspect ratios; differing pixel
resolutions are supported through explicit logical-coordinate mapping.

`prepare(source, target_viewport, candidate_frame)` snapshots camera/viewport state.
`commit(native, prepared, expected_frame)` rejects changed endpoints, stale source
poses, viewport changes and wrong frame transactions before changing the camera.
A prepared candidate-frame commit can run inside the shared authority's origin
publication callback. The eventual renderer coordinator must include terrain,
camera, actors and query providers in the complete transaction.

`sync` is a convenience for the current published frame. `legacy_ray` maps a
source-viewport screen point through the bound native camera and returns its ray
origin in legacy kilometres, with its direction preserved. Picking rejects stale
frames, moved/resized cameras and invalid points. The viewport coordinator still
needs to map the displayed viewport rectangle and honor all existing UI/modal
input blocking before calling this interface.

Scaled/nonfinite source cameras, invalid clip/projection values and unadapted
camera attributes are rejected. Physical/DOF attributes, render-environment parity,
native materials, labels/actors and window/viewport lifecycle remain separate
integration work. The current campaign camera has no attribute resource.

## Verification

**223 checks passed on Vulkan / RTX 3060 Laptop GPU**, covering all three
projection modes with both aspect policies, source-camera preservation, offsets,
marker screen coordinates, picking rays, resize/movement rejection, origin
transactions, released endpoints and a real cold-loaded Roma Terrain3D scene.
Maximum tested screen projection error: **0.038102 pixels**. This is component
projection evidence, not end-to-end campaign UI or feature parity acceptance.

Evidence: `godot-prototype/evidence/terrain3d/m0c-camera.json` and
`native-campaign-camera.png`. The fixture hides its large preview-only 3D Roma
annotation at close camera range; no campaign labels were changed.

Run with the known Godot console binary, repository working directory,
`--path godot-prototype`, `--script res://tools/terrain-camera-validate.gd`, a local
`--log-file`, and `-- --native --building-test-no-save` with GPU access.
Without `--native`, only the synthetic projection suite runs and replaces the same
report; do not describe that run as native rendering evidence.

Next: the gated normal-campaign viewport/actor/material facade, camera-driven
region selection and whole-state recovery. The normal game still renders legacy
terrain, and the pilot remains ineligible for cutover.
