# Staged campaign viewport and actor bridge

17 November 2026. M0C.3b component milestone; parent M0C remains in progress.
No region has been cut over. Ordinary game startup still renders the legacy map.

## Implemented boundary

`world.gd.create_native_campaign_viewport()` lazily creates a compositor using
the world's existing terrain authority, migration registry and campaign camera.
It does not activate or refresh itself during normal gameplay.

`terrain_campaign_viewport.gd` cold-loads a geographic native terrain scene into
an independent SubViewport, beneath the original campaign UI. The native texture
ignores mouse events and the native viewport disables GUI input. Publication
suppresses only source 3D rendering, preserving original game processing, menus,
callbacks and 2D labels. The camera bridge retains source screen coordinates.
Picking also respects the original UI's camera-blocking policy.

Public `publish()` must pass the real migration registry. Readiness checks require
the exact frame, immutable provider version, valid native data and an explicit
consumer-readiness callback. The private renderer commit/restore callbacks refuse
to run outside an authority transaction. Rollback restores the prior source
viewport state; closing active terrain requires rollback first. Emergency node
teardown restores source 3D via a stored weak viewport reference.

Native scene origin must already match the shared authority. The controller
deliberately does not silently rebase the campaign. The current normal campaign
origin differs from the Roma native dataset; coherent frame staging is still
required before normal campaign attachment.

## Preserved actors and materials

`terrain_campaign_actors.gd` prepares immutable snapshots of explicitly declared
source roots, with stable group/path IDs. Static meshes, MultiMeshes (including
colors/custom data) and Label3D retain their original local mesh units. A native
node's basis converts kilometres to metres once, and its origin uses the shared
coordinate frame. Gameplay scripts and UI are not duplicated. Source actors stay
in place, supporting rollback.

Unknown visual types, unsupported shaders, overlapping roots, skinned/blend-shape
meshes, fixed-size labels and budget overflows fail the candidate. Failed refresh
keeps the previous snapshot. Source topology, transforms, visibility properties,
surface overrides, materials and resource changes invalidate stale picking.

`terrain_campaign_materials.gd` clones materials and checks shader file/runtime
code against `data/terrain3d/actor-material-review.json`. The review currently has
13 shaders plus include hashes. Mesh-local UV/vertex expressions stay unchanged;
reviewed world-position expressions convert back to legacy geographic kilometres.
Tree impostor dimensions already inherit the scaled basis; their directly added
world-space wind instead needs metre amplitude and geographic phase conversion.
Screen-sized political markers receive the corresponding view-unit correction.
Standard material fade distances scale to metres; world-triplanar materials are
blocked pending review. Original shaders/materials remain unchanged. These inputs
are now included in migration-validator evidence fingerprints.

## Verification

- `tools/terrain-viewport-validate.gd`: **54 GPU checks passed**. Actual cold-loaded
  Roma terrain, mesh/instance/label snapshots, all 13 reviewed shader adaptations,
  rendered shader probes, tree-wind equivalence, UI input, stale snapshot guards,
  failed refresh retention, unsupported visual rejection and renderer rollback.
  Final desktop GPU log contains no script/shader/renderer errors.
- `tools/campaign-ui-validate.gd`: **83 GPU checks passed** after adding the lazy
  factory; existing renderer regression retains 35 sites and 687 research entries.
- `tools/terrain-migration-gates-validate.gd`: **48 checks passed** with the added
  runtime material inputs. Real pilot preflight is valid and **ineligible**.
- `tools/terrain-campaign-actor-audit.gd`: read-only actual Roma 1.5km view audit.
  Declared marker, city-environment, vegetation, settlement-population, settlement
  pipeline and building-display groups prepared **396 actors / 33,010 instances**.
  Disabled research-marker root is explicitly reported as absent. Evidence records
  source-current status, preparation time and adapter/review hashes. Audit success
  is group compatibility, not full native rendering or campaign parity.
  Final preparation measured **159.667 ms**, so rebuilding all actors each frame
  is unsuitable. This is a single run, not a campaign performance acceptance test.

Evidence under `godot-prototype/evidence/terrain3d`: `m0c-viewport.json`,
`native-viewport.png`, `campaign-actor-audit.json`, `migration-preflight.json`.
The screenshot uses diagnostic cubes, not replacement Roman art.

Positive viewport publication uses an isolated authority callback fixture. Public
publication of the actual pilot is explicitly rejected. The fixture does not
manufacture an eligible campaign manifest or satisfy live campaign feature gates.

## Remaining work and next action

19 November update: property/animation paths and dynamic group selection are now
implemented; see [CAMPAIGN-INCREMENTAL-UPDATES.md](CAMPAIGN-INCREMENTAL-UPDATES.md).
The full replacement and structural scanning budget remains open.

Full snapshot refresh rebuilds the candidate and is not suitable as an assumed
per-frame update strategy. Measure the real audit preparation cost and implement
incremental/budgeted updates before automatic camera/scenery following. Required
root selection must track newly enabled research and future streamed groups.

Next integrate coherent origin/frame staging with native terrain selection and
consumer contact plans. Then complete terrain materials, water/coast/harbor and
political layers, frustum/neighbor coverage, streaming, full feature/save recovery,
performance and visual evidence. Camera and actor component success alone cannot
approve a region. Keep the pilot blocked until its real manifest gates pass.

The deferred Roman asset art pass stays after migration; see
[DEFERRED-ROMAN-ART.md](DEFERRED-ROMAN-ART.md).
