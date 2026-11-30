# Incremental campaign actor updates

19 November 2026. M0C.3c is a component milestone. M0C.3 and the campaign
migration remain in progress; no region has switched to native rendering.

## Implemented

The staged viewport now exposes three distinct operations:

- `refresh_camera()` synchronizes camera/viewport projection without rebuilding
  actors or inspecting instance buffers. Failed camera sync restores viewport size.
- `refresh_shader_uniforms()` follows reviewed shader values, including foliage
  wind and camera-distance parameters, without querying scene topology or reading
  static instance buffers. It preserves adapted shaders, meshes and materials.
  This operation deliberately does **not** certify geometry freshness for picking.
- `refresh()` first plans an incremental actor/material property transaction. It
  validates source roots, topology, actor identities, materials, geometry resources,
  frame and instance buffers, then updates existing nodes/materials without cloning
  meshes or MultiMeshes. Geometry/hierarchy changes use the existing replacement
  snapshot path. Unsupported updates preserve previous rendering and block stale
  input. Replacement remains synchronous and unbudgeted.

Property plans include position/basis, visibility and draw ranges, labels, per-node
scenery reveal, standard material values and shader parameters. Material distance
properties retain the kilometre-to-metre conversion. Cleared per-instance uniforms
reset native overrides. Plans reject replay, different owners, changed frames and
source edits made after preparation. Source node renames require fresh actor IDs.

Material property-layout reflection is cached; values remain freshly sampled.
Shader changes invalidate the layout and require the existing hash-reviewed
adaptation. Next-pass materials are watched independently, so shader animation
cannot hide a stale standard material farther down the chain.

Source MultiMesh buffers are checked explicitly, including in-place instance edits
whose resource notifications are insufficient. A transform edit requests geometry
replacement. Animation-only updates can continue drawing the retained snapshot,
but stale geometry remains unavailable for picking until reconciled.

`world.native_campaign_actor_sources()` selects required marker, vegetation,
settlement-population, settlement-pipeline and building-display roots, plus optional
city/research roots. `use_source_selector()` lets the compositor evaluate this
census at refresh time. Enabling/disabling a group triggers reconciliation; absent
required groups or a lost selector preserve the previous snapshot and reject input.
These entry points are explicit and are not enabled during normal startup.

## Verification

- `terrain-actor-updates-validate.gd`: **41 GPU checks passed**. Includes retained
  node/mesh/MultiMesh/material identities, current property values, unit conversion,
  stale/replayed packet rejection, instance edits, material-chain changes, shader
  review boundaries, source renames and stale frames.
- `terrain-viewport-validate.gd`: **65 GPU checks passed**. Includes camera-only and
  shader-only refresh, incremental property refresh, original UI input, dynamic
  group addition/removal/failure/recovery, manifest rejection and authority rollback.
- Existing campaign UI regression: **83 GPU checks passed**, 35 sites and 687
  research entries retained. This remains an existing-renderer regression.
- Migration gates: **48 checks passed**. Real pilot preflight remains valid and
  ineligible. No planning manifest or user development save was promoted or changed.

Retained evidence: `m0c-actor-updates.json`, `m0c-viewport.json`,
`campaign-actor-audit.json`, `migration-preflight.json` under
`godot-prototype/evidence/terrain3d`, and the existing campaign UI evidence.
GPU checks use the RTX 3060 Laptop GPU with Vulkan Forward+.

## Performance scope and continuation

Later 19 November: opt-in cooperative preparation, validation, retirement and
automatic ticks are now implemented. See
[CAMPAIGN-UPDATE-SCHEDULER.md](CAMPAIGN-UPDATE-SCHEDULER.md). Full notification wiring
and frame-budget acceptance remain open; the observations below describe the
earlier synchronous/incremental component baseline.

The actual Roma audit includes 396 actors and 33,010 instances. It records initial
snapshot preparation, no-op property reconciliation, a 30-material camera-distance
update and the shader-only update path. Measurements are single diagnostic runs,
not a frame-time or release acceptance result. Refer to the current evidence JSON
for final timings and source hashes.

Final 19 November run: initial snapshot **202.779 ms**; full no-op reconciliation
**60.895 ms**; 30-material full reconciliation **60.705 ms**; shader-only update of
those 30 materials **0.787 ms**. All incremental cases retained the actor root and
cloned zero meshes/instance buffers. The expensive structural scan remains open.

Full reconciliation still scans every declared node/resource and reads source
instance buffers; it must not run every frame. Shader-only and camera-only entry
points avoid that geometry scan. A production update driver must schedule structural
checks, consume explicit dirty-region notifications and budget snapshot preparation,
validation and retirement. There is no automatic driver yet. Completing these
components does not close the streaming/performance milestone.

Next: bounded structural reconciliation/dirty-region notifications, then coherent
campaign origin/frame and native terrain/contact staging. Complete terrain/water/
political layers, neighboring coverage, save/rollback and full parity evidence
before any live region publication. Deferred Roman art remains after migration.
