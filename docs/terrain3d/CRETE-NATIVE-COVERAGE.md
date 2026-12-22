# Crete regional coverage

18 December coverage-first continuation after Malta. Crete uses its original
Mediterranean-islands source, not an Italy-only height approximation. The new
source adapter retains the original 128/degree near and 32/degree far triangle
grids, regional land/coverage masks, 1.5 presentation scale and .08-degree edge
morph from the original `eastern_surface.gd` / frontier rules. Original rasters
and rendering/source implementations remain unchanged.

Independent execution of the original unchanged sampling routines passes
**17,021 checks**, including **5,608 regional land checks**, with maximum height
difference **0.00000000000091 m**. Evidence:
`godot-prototype/evidence/terrain3d/crete-source/2026-12-18T16-54-23/validation.json`.
The comparison includes degree boundaries and coverage weights. This verifies
source semantics; it does not certify shoreline shape or gameplay contacts.

The new `crete-v1` parent uses [25,35.2], 4096 by 4096 nodes at 100 m spacing,
and 16 saved native regions. This interpolates the existing source data; it is
not newly measured 100 m relief. Cold native reload passes **4,356 checks**,
maximum error **0.00009942500583 m**, exit 0. The source height range, including
underwater source samples, is retained rather than clamped to invent dry land.
Restricted headless checks emit the known Windows certificate-store startup
error; assertions pass.

The full frame contains 11 original records. The deliberately Crete-only route
adds nine existing research records: Knossos, Gortyn, Kydonia, Itanos, Phaistos,
Lyttos, Hierapytna, Praisos and Eleutherna. Their complete IDs, coordinates and
statuses remain unchanged. Melos and Knidos are neighboring frame context,
not newly added Cretan settlements. The original hydrology predicate selects no
river or lake records in this frame; no missing-source features were invented.
Original seeded layouts and scenery are presented through the shared native
terrain authority used by this private visual campaign.

`detail-crete-v1.json` adds the route after prior catalogs. Bounds are 23.3–26.6 E,
34.7–35.85 N, inside the actual parent sample extent. The original completed
catalogs/manifests remain unchanged. Native coarse/fine owners, camera/world,
regional cache, distance-aware water and two launchers remain the existing ones.

Routing audit passes **1,689 checks**, exit 0:
`godot-prototype/evidence/terrain3d/coverage-audit/2026-12-18T16-55-20/validation.json`.
Basic-only presentation records decrease **204 -> 195**. This counts routed
regional coverage, not complete fine terrain or historical/functional promotion.

Actual RTX 3060 / D3D12 campaign: **91 checks passed**, exit 0:
`godot-prototype/evidence/terrain3d/crete-coverage/2026-12-18T16-56-30/validation.json`.
The test covers all nine canonical research-record poses plus mountains/overview,
native/query agreement, native vertices against the original source rule, native
ground GPU pixel contribution, near/far water, arbitrary pitch/yaw and Crete ->
Aegean -> cached Crete travel with persistent native owners and hidden original
renderer. Inspected overview/Knossos captures show ground, original scenery/layout
and ocean. The interior probe is 3056.5425 m with the original 1.5 presentation.
Itanos and Hierapytna canonical anchors remain regional source water (-80 m),
so no successful dry-contact or complete native settlement placement is claimed
for them. Their coordinates/statuses were not altered to hide this limitation.
Fine coastal source/closure/contact work remains open. Source coast and degree
morph steps remain visible. No engine/script or exit resource errors in final
GPU process output; existing source-image export warnings remain.

Fresh `godot-prototype/evidence/terrain3d/crete-coverage-v1/receipt.json` binds
**204 inputs and three passing reports**, including original source semantic proof,
native regions, source/feature data, runtime/test code, captures and retained
source/cold/GPU/routing logs. Generation and immediate verification exit 0.
Recheck: `node godot-prototype/tools/terrain3d-crete-receipt.mjs --verify`.
Earlier completed manifests and historical receipts remain unchanged.

Fine
coasts, source-limited shore contacts, regional seams, gameplay picking/building
contacts and full migration certification remain open. Existing South boundary
and loading/performance blockers remain. Next geography: audit remaining northern
Greece/Macedonia/Thrace/Thasos source and identity gaps, then fill the next bounded
original Balkan/island-source window and prove travel to the accepted regions.
