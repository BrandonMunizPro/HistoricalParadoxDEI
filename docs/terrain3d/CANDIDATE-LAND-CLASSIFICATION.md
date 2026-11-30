# Candidate land classification from existing campaign masks

25 November 2026. `terrain_candidate_land_mask.gd` captures an independent bounded
crop of the campaign's existing regional land image. It retains the exact policy
in base `world.gd.is_land`: 512 pixels per degree, nearest `roundi` sample, red > 0.5.
The source manifest supplies bounds; expected dimensions must match the grid.
Unknown source extent is rejected rather than clamped into known cells.

The snapshot fingerprints the original image file, policy script, cropped pixel
bytes, grid mapping and work bounds. Its image copy is independent of the live
source. `matches_source()` rechecks current source crop contents before handoff.
Queries outside captured work bounds remain `unknown`. This preserves the existing
roughly 200 m geographic classification resolution; 8 m terrain spacing does not
create new shoreline information. Native provider callbacks now preserve explicit
`land` / `water` / `unknown` strings. Boolean callbacks remain compatible;
unsupported callback values yield unknown.

`tools/terrain-land-mask-validate.gd` passed **23 headless checks**, including
**1,250 actual probes** over Roma and the Ostia coast. Both actual land and water
cells match campaign policy. Synthetic tests cover half-grid rounding, source
mutation/isolation, handoff revalidation, unknown bounds, invalid grids/provenance
and native callback compatibility. A new crop always replaces inherited crop
metadata, preventing stale bounds/fingerprints being copied into its provenance.
The Ostia probe set retained **374 land / 251 water / 0 unknown** results.
Evidence `m0c-land-mask.json`; log
`.runtime/terrain3d/land-mask.log`. GPU surface foundation regression **1,277 passed**.

Actual campaign private-origin/native-candidate audit passed **62 GPU checks**.
A source-bound **26 x 20 pixel** crop classified the saved Roma native fixture,
and the existing foundation planner produced a valid diagnostic contact with
**16 samples**, low **35.7238388061523 m**, high **36.4341850280762 m**. Unknown-land
queries remain tested separately and blocked. Original rendering, 35 anchor
heights, source authority state, private-stage discard and monotonic restoration
remain verified. Evidence `campaign-origin-audit.json`; log
`.runtime/terrain3d/classified-terrain-campaign-origin-audit.log`.

This does not accept full pilot coverage, water-surface heights, shoreline/harbor
geometry or all current farm/building contacts. Five pilot anchors still lack
native coverage. Production owner coverage is still unaccepted. Classified
candidate queries do not enable native startup or modify user saves.

Derived coastal clearance is separate from this base-raster snapshot. The Ostia
census found **26 differences / 2,601 probes**; the source-preserving composite
classifier is documented in [TIBER-COAST-CLASSIFICATION.md](TIBER-COAST-CLASSIFICATION.md).
The base mask alone is not complete shoreline placement policy.

## Private cold snapshot storage

The current mask fixture passes **32 headless checks**, including independent
PNG+JSON cold reload through `terrain_land_snapshot_store.gd`, current source-file/
policy/crop fingerprint checks, immutable destination refusal and corrupt-file
rejection. Writes stay under `.runtime/terrain3d`; versioned terrain directories
are rejected. Descriptors finalize by rename after image writing. Restored JSON
numeric grid fields are normalized after exact value validation. A valid retained
fixture directory is recorded separately from its corrupt negative-test directory
in `m0c-land-mask.json`. Scope is explicitly `source-raster-only`; the compiled
coastal index is not persisted by this base-mask store.

## Authored farm and district preparation

Expanded actual campaign audit passed **66 GPU checks** using copied authored
definitions and private geometry roots. `agriculture_1` uses Roma's existing slot-1
plot allocation and yaw: **3 fields, 1,272 m2, 1,066 crop clumps, 6 surface draws**.
`rome_temple_jupiter_1` retains its **3 district surface draws**. Crop-buffer heights
match classified native terrain with the existing crop offset. Source-mask crops
are revalidated as part of candidate source revision queries and before cleanup.
The live renderer/authority and settlement state are preserved. These are private
template preparations, not newly constructed campaign buildings or full contact
acceptance. Log `.runtime/terrain3d/classified-environments-gpu.log`.
