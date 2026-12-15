# Southern Hispania native water and Sexi detail - 11 December 2026

Native raw-water rendering and supported boundary-query fallback now have actual
Terrain3D GPU evidence. Sexi's unchanged original coordinate has source-supported
fine ground and a rendered original-layout proof. These are components and
isolated evidence harnesses, not a completed southern Hispania viewer or campaign
publication. Read [HISPANIA-SOUTH-SOURCE-WATER-AUDIT.md](HISPANIA-SOUTH-SOURCE-WATER-AUDIT.md)
for the preceding source/eligibility and original-renderer proof.

## Native water conversion

The new native water component renders the original 182 triangles from 184 raw
vertices, including the island hole, at the original two lake levels. Positions
are converted directly to native metre coordinates. Separate UV2 attributes
retain the original float32 legacy XZ anchors for the historical shader; their
interpolation feeds the original reservoir masks. All 546 expanded triangle
vertices, source order, native positions, levels, legacy shader anchors and UVs
are checked. Reversing the vertex-unit conversion restores the original shader
body exactly. Original fragment masks, shading source and raw records stay
unchanged; no bed grading or reservoir resurrection is performed.

The existing CPU candidate remains the fast interior path. A new bounded,
asynchronous GPU fallback rasterizes the original raw triangles with the same
historical masks for supported guarded queries. Native ground height participates
in the depth decision. Pending queries, missing ground and capacity limits remain
unavailable. The service uses batches of up to 256, a bounded pending queue/cache
and explicit cache invalidation. It is not registered as a campaign provider.

The first all-guard candidate is retained as **failed**: six apparent wet answers
disagreed with actual native pixels. Each was within 0.052 m of an original raw
shore. Those are representationally ambiguous, not grounds to move the original
geometry or force wet/dry classification. A separate early bootstrap failure
lacked explicit parent-policy initialization; its log is retained, and the
constructor was corrected before producing the failed comparison record.

Policy-v3 retains an explicit raw-shore uncertainty bound: one original legacy
float32 coordinate ULP, converted to metres, plus one native float32 coordinate
ULP. It is below 0.15 m in the tested region. This replaces the earlier blanket
two-metre query guard only where the GPU fallback has supporting evidence. It
does not alter rendered geometry, fragment masks or original water levels.

Native review-2 passes **7,873 checks**:

- Of the original 7,098 queries, 6,552 are ready after readback. GPU fallback
  resolves 219 old guards: five water and 214 ground, in one bounded batch.
- Another 546 exact raw-shore probes remain explicitly unavailable inside the
  original/native float32 uncertainty. They are not relabeled dry or wet.
- Seventy-six stratified actual native Terrain3D/water pixel checks match query
  results, with zero differences and thirteen actual water pixels.
- Pending queries are unavailable until readback; missing ground is rejected;
  bounded cache/queue and explicit revision invalidation are checked.

The pixel audit renders actual cold native ground and original raw water with
identity metre transforms. Ground diagnostic color changes do not change its
vertex geometry. Water diagnostic colors preserve original mask/depth behavior.
The failed all-boundaries proof remains under `native-water-review-1/`; successful
proof and contact images are under `native-water-review-2/`.

## Source-supported Sexi coast and layout

The bounded Sexi fine area starts at [49152,163840] in the [-4.8,38.2] frame. It
has four native 2048-node regions at 8 m spacing, one original closed GSHHG coast
ring and original GLO-30 source samples. Source fallback and lake-bed grading
counts are zero. The fine geometry is interpolation at the original presentation
scale with accepted Sicily shore/parent transition grading, not measured 8 m
relief or surveyed ancient bathymetry.

Separate cold load passes **4,356 samples**, maximum error
**0.000121178186 m**. The unchanged Sexi coordinate [-3.69,36.73] now samples as
fine land at **14.753197670 m**; the coarse parent had interpolated **-2.544518948 m**.
No canonical coordinate, ID, name or approval status is moved or promoted.

The isolated original-layout review passes **102 checks**. It executes the
original seeded layout and footprint filters, then the already accepted native
contact conversion. Fifteen houses are supported and thirty footprints are
rejected by the existing filters. Actual houses have 75 native footprint probes,
maximum base error 0.000003814697 m and minimum foundation support 0.799999237 m.
The complete original record remains attached to the actual layout.

Fine coverage has 4,735 samples/zero original-mask mismatches. Independent
Godot habitat verification has 2,547 samples/max blend difference 0.001916322
(<1/255), plus six original-source authored coast controls/max difference
2.24393957e-8. The close audit view activates only the fine plugin ocean. Its
actual source coast/layout image was visually inspected. This harness renders
Sexi for evidence; it does not implement all eleven regional records, scenery,
menus or gameplay.

## Sealed preservation and next action

`native-water-sexi-receipt-v1.json` seals **1,593 inputs and 20 evidence files**.
All **1,516 prior inputs and 47 prior evidence files** remain unchanged, including
UI, attributes, native geometry and the 43 bookmarked original water files.
Completed versioned source/data manifests, validation records and receipts are
not rewritten. New native component files use normalized UTF-8/LF bindings.

Successful final native-water, geometry, Sexi build/cold/layout/habitat processes
exit 0 without script, shader or renderer errors. Bootstrap and failed native
comparison logs remain separately identified. Read-only verification:

```powershell
node godot-prototype/tools/terrain3d-western-africa-native-water-sexi-receipt.mjs --verify
```

Next, integrate the proven water component and Sexi fine terrain into a private
full eleven-record southern Hispania presentation. Before registration, add a
renderer-capability guard, cooperative pending-query cancellation/drain on close,
source revision handling and explicit unavailable behavior for the remaining
float32 shoreline uncertainty. The current helper is not a complete production
water provider. Then verify actual regional ground/scenery/house/water contacts,
original comparisons, menu/window/fullscreen/return/reopen and original feature
preservation. Do not claim complete boundary, full water-area or campaign parity
from these isolated tests.

Work is local, uncommitted and unpushed. No region is campaign-live. Shared terrain
authority, original settlement identities and historical water exclusions remain
required. Shore/bank/harbor/material/zoom/building-session and full gameplay gates
remain; Roman art stays deferred.
