# Sardinia regional coverage

18 December coverage-first continuation: add Sardinia to the existing native
continuous campaign, retaining the original map as a separate reference.

The new `sardinia-v1` parent covers a 409.6 km square in the established metre
frame at [9,40.3]. Sixteen saved Terrain3D regions contain a 4096 by 4096 grid at
100 m spacing. Heights are regridded from the existing world/regional height
sources with the original Italy land mask. This is interpolated regional terrain,
not newly measured 100 m data or a fine shoreline pass. Source rasters were not
modified. The saved height range is -80 to 2889.556 m, including presentation
height scaling inherited from the original source pipeline.

Cold native reload passed **4,356 samples**, maximum error **0.00009982586243 m**,
exit 0. The staged build and final manifest are retained. Restricted headless
startup emitted the known Windows certificate-store error; this did not fail the
sample assertions.

Final actual campaign RTX 3060 / D3D12 run passes **97 checks**, exit 0:
`godot-prototype/evidence/terrain3d/sardinia-coverage/2026-12-18T15-10-24/validation.json`.
It checks complete records, original lake vertices/levels/triangle counts, full
river features, six poses, native ground pixel contribution, queried/native height
agreement, close/far water policy and Sardinia/South/cached-Sardinia travel with
persistent native owners. Inspected Caralis/interior/overview captures show ground,
original scenery and sea; coarse shore steps remain visible. Final GPU process
has no engine/script or exit resource errors; source-image export warnings remain.
This is regional coverage evidence, not a fine-coast or full feature-parity claim.

The new internal scene uses existing native materials, original scenery and
settlement layouts. The source frame contains Caralis, Nora, Sulci, Tharros and
Aleria, with full original records and statuses retained. The geographic route
intentionally covers Sardinia and adjacent islands only: four Sardinian records
gain regional coverage; Aleria remains basic-only until Corsica is connected.
Ten complete original river features are selected using the existing frame
predicate. Three original lake records retain their original triangle topology,
projected vertices and regional/per-vertex water levels. No lake bed was invented.
Lake visibility/contact parity remains uncertified, as do fine shores and joins.

`detail-additions-v2.json` adds the route after existing catalog entries. The
original completed catalog remains unchanged; failed v1 additions/presentation
are retained but not selected. The v2 presentation binds complete original river
features, whose source dictionaries do not expose a top-level ID. The first
validation candidate wrongly assumed such an ID and also read report fields
after shutdown freed their owner. These fixture errors were corrected; the first
candidate is not accepted evidence.

The existing coarse/fine owners, native camera/world, two-entry scenery cache and
close/far water policy are reused. No new launcher, menu route, campaign-state
identity or published gameplay region was created. Existing terrain, scenes,
runtime manifests and completed evidence were retained.

Routing audit after this addition passes **1,659 assertions**, exit 0, at
`godot-prototype/evidence/terrain3d/coverage-audit/2026-12-18T15-12-02/validation.json`.
Basic-only presentation records decrease from 210 to 206. This counts geographic
routes; it does not establish full fine terrain or gameplay contacts.

Fresh `godot-prototype/evidence/terrain3d/sardinia-coverage-v1/receipt.json` binds
183 inputs and two passing reports, including original source/presentation data,
all 16 native regions, controllers, captures and retained cold/GPU/routing logs.
Generation and immediate verification exit 0. Recheck with
`node godot-prototype/tools/terrain3d-sardinia-receipt.mjs --verify`.

Next region: Corsica, using its original sources/feature records and a new
versioned native parent. Fine coast cleanup, the South fine/coarse boundary
witness, picking/building contacts, lake contact certification and loading stalls
remain open migration work.
