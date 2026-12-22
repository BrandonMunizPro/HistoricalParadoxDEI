# Eastern Thrace and Bosporus regional coverage

21 December authorized coverage-first continuation after Macedonia/Thasos. The
new parent uses original scoped sources around eastern Thrace, Byzantium,
Chalcedon and the neighboring western Black Sea coast. No Balkan grid was
extrapolated past its 25 E source boundary.

The adapter retains original Mediterranean-island precedence, central-European
frontier coverage where active, then Anatolian placement/land rules, then existing
source-regridded context. It executes the existing Anatolian scope helper. Near/
far triangle grids, degree-edge morphs, original land/coverage masks and height
scaling remain. Original source files and implementations were not changed.

Independent source verification: **95,981 checks passed**, max height difference
**0.00000000000046 m**. In the sampled runtime window, original precedence selects
16,371 island-source and 7,524 Anatolian-source points. The central-European branch
is tested at 400 points outside the route; these are source handoff tests, not
additional terrain coverage. Report:
`godot-prototype/evidence/terrain3d/thrace-source/2026-12-21T12-15-17/validation.json`.
The first source candidate is retained but rejected: its assertion wrongly required
all three regional branches inside this window, despite original island coverage
taking precedence in the north. The assertion was corrected without changing the
production source behavior. Context remains an existing regrid, not proof of full
original-renderer parent/picking or shoreline parity.

`thrace-v1` uses frame [27.9,41.5], 4096 by 4096 nodes at 100 m spacing and 16 saved
native regions. These interpolate existing data, not newly measured 100 m relief.
Cold reload: **4,356 checks passed**, max error **0.00012183189392 m**, exit 0.
Stage/native/manifest records are retained. Restricted headless runs log the known
Windows certificate-store startup error; assertions pass.

The full parent frame preserves 25 complete original settlement records. The new
route adds ten existing research records: Byzantium, Chalcedon, Perinthos,
Bisanthe, Kypsela, Doriskos, Kabyle, Apollonia Pontica, Mesembria and Odessos.
All IDs, coordinates and statuses remain unchanged. Other frame records are
neighboring original context, not new game entities. The original source predicate
selects zero lake/river records here; no source-missing hydrology was invented.
Existing seeded layouts/scenery use the same private native terrain authority.

`detail-thrace-v1.json` adds the route after prior catalogs. Bounds are 26.05–30 E,
40.65–43.25 N, within the actual parent sample extent. Existing regional priorities,
native camera/world and coarse/fine ownership, the bounded regional cache, water
distance policy and the two original launchers remain. Older completed runtime
manifests/catalogs and historical receipts were not regenerated.

Routing audit: **1,759 checks passed**, exit 0:
`godot-prototype/evidence/terrain3d/coverage-audit/2026-12-21T12-17-29/validation.json`.
Basic-only presentation records decrease **189 -> 179**. This counts route
membership, not full fine-coast/dry-contact/settlement placement parity.

Actual RTX 3060 / D3D12 campaign: **108 checks passed**, exit 0:
`godot-prototype/evidence/terrain3d/thrace-coverage/2026-12-21T12-17-56/validation.json`.
Complete original IDs/coordinates/statuses, empty original hydrology, ten record
poses plus interior/strait/overview, source/native/query agreement, actual native
ground GPU contribution, water distance policy, arbitrary pitch/yaw and Thrace/
Macedonia/cached-Byzantium/western-Anatolia/cached-Chalcedon travel pass. Native
camera/coarse owner and bounded two-entry cache persist; original renderer stays
hidden. Final output has no engine/script or exit resource errors; source-image
export warnings remain.

Inspected Byzantium/Bosporus captures show native land, original layouts/scenery,
ocean and a visible coarse channel. The chosen point probe samples bank land
(73.8599 m), not a certified wet channel. Byzantium/Chalcedon sample native land
at 21.6336/25.6986 m. Mesembria's canonical anchor samples water (-53.7690 m), so
its route does not certify dry contact or complete settlement placement. No
canonical record was moved or approved to hide that limitation. A point capture
must not be called open-channel or arbitrary-strait-frustum certification.

Fresh `godot-prototype/evidence/terrain3d/thrace-coverage-v1/receipt.json` binds
**220 inputs and three passing reports**, with original sources, native regions,
runtime/test code, captures and retained source/cold/GPU/routing logs. Generation
and immediate verification exit 0. Recheck using
`node godot-prototype/tools/terrain3d-thrace-receipt.mjs --verify`.

Fine coasts, source-boundary steps, contacts, seams,
gameplay/picking and loading/performance gates remain open. Prior Thasos/Itanos/
Hierapytna shore anchors and the South boundary witness remain listed blockers.
Next nearby geographic work: audit the remaining western Illyrian connection,
using original Balkan/island sources, original water/feature records and unchanged
canonical records. Its source builder must not apply the generic Italy-mask
override west of 20 E in place of the active Balkan/island land policy.
