# Southern Italy native landscape — 8 December

The user's “go” continues the accepted region order after Sicily and central
Italy. This milestone opens the southern native rendering window and finishes
its first fine coast across the Strait, from Scilla through Rhegion to Pellaro,
including facing Sicily. It is a private original-presentation consumer. No
region is published live and no campaign state or settlement identity is forked.

Launch `Open-Southern-Italy-Terrain3D.cmd` or the fullscreen launcher, or choose
Southern Italy in the original campaign menu/settings. It has the same native
OS minimize/maximize, F11/button fullscreen, Escape restoration and cooperative
producer shutdown as the accepted Sicily view.

## Ground, coast and water

- Geographic frame `[16,39.2]`; every Terrain3D transform remains identity and
  one render unit remains one metre. Southern parent: 16 regions, 100 m spacing.
- Fine Strait: 32.768 x 49.152 km, six 2048-vertex native regions, 8 m grid.
  This interpolates original Copernicus GLO-30 samples; it does not create
  measured 8 m terrain. The two original point lattices join across 38N with
  zero disagreement on shared samples and zero fine-area source fallbacks.
- Original GSHHG closed rings include both Calabria and Sicily. The mask uses
  original run splitting, 18 m simplification, corner rounding and float32 global
  packing. Clipping closes rings 64 m outside the native window. Main coast
  grading follows accepted Sicily: actual native cliff/sand geometry, source
  relief, authored submerged grading and a 500 m parent transition at data edges.
- The original map has a dedicated local Pellaro beach. Its existing high-
  resolution signed coast/coverage and 100 m beach extent supersede the global
  rock proxy. Preserve that local shoreline and apply native sand grading and
  water response, with lateral/strip blending. Only 19,487 native vertices need
  this bounded correction. Scilla retains raised rocky shoreline geometry.
- The actual plugin ocean clipmap uses 8 m spacing near this coast. The same
  accepted demo shader retains full rocky-coast wave amplitude and reduces it
  over the sand response field. Regional zoom restores the parent ocean.
  Nominal sea level is zero; wave-crest contact is not certified.

## Original detail and identities

All 18 complete original settlement records remain, with the original IDs,
anchors, research/approval notices and selector entries. Original neutral layouts
give 762 supported houses across 17 settlements. The overlapping Catana coverage
retains its original generator and all 747 mesh instances. Scilla/Rhegion/Pellaro
camera bookmarks do not invent new settlement records.

Original scenery producers, assets, habitat/seed rules, hydrology (13 source
rivers) and ground ecology use the same native height authority. The accepted
bounded tree instancer promotes up to 256 nearby original anchors and restores
far woodland on zoom-out/travel/shutdown. Detailed river banks, harbors, remaining
fine shores and gameplay parity remain separate migration gates.

The shared regional renderer now exposes frame/source/detail hooks. Central
Italy retains its original frame, terrain and actor snapshots; its new runtime
binding is `italy-central-presentation-v4`. Sicily `detail-v6` is unchanged.
Southern runtime binding: `italy-south-presentation-v4`; native fine metadata:
`calabria-strait-v4`, referencing the unchanged v3 native geometry.

## Evidence and retained revisions

Native coast v2 cold verification: 6,468 samples, maximum 0.000060977 m error.
The explicit mainland run audit produced the identical 25,165,824-node mask as
the first derivation. V2 therefore reuses the staged V1 native grid byte-for-byte
and has a separate cold verification. It binds all original coast chunks. V1
source crops and staged data remain; no completed manifest was overwritten.

V3 adds the original dedicated Pellaro beach through the actual native data-edit
API. Cold verification: 7,251 samples, maximum 0.000003792 m. Original local
distance/coverage/config inputs are bound. Outside that strip the coast keeps the
original closed-ring definition. The v2 base and earlier presentation candidates
remain recorded.

V4 clarifies metadata only: byte-identical stage reuse describes the v2 base,
while the local Pellaro beach is a v3 geometry edit. Native directory, all six
geometry hashes and shore response are unchanged. A separate actual runtime
check passes five final binding/provenance checks.

Actual GPU views and original-map comparison:
`godot-prototype/evidence/terrain3d/native-south/`. Final review-2 passes 334 checks;
7,179 independent original closed-ring samples have zero mismatches. All 334
dedicated Pellaro shoreline comparisons match. Original scenery: 234 sampled
contacts, maximum error 0.000003815 m. Native beach view has 256 real tree
instances. Retained actual original Pellaro comparison SHA-256:
`7ca77983ae35ea9d2abd4684a9b9b9e1692d916454c9eaaa42fe8163be698bd7`.

Central/Sicily GPU regression passes 1,034 checks, retaining central city XZ
layouts exactly and the accepted Sicily tree lifecycle. Final native window
checks pass 26 each. Earlier southern review-1 passed; review-2 adds
the sea-facing Scilla camera and retains the unchanged actual original reference.

Implementation receipt binds 353 inputs and confirms all 43 bookmarked original
water files unchanged. Final cold/GPU/window logs have no script/shader/renderer
errors and processes exited 0. Existing original raw-image/export warnings remain.
Northern and Adriatic parents each pass 4,356 cold checks, with maximum errors
0.000166960 m and 0.000121243 m respectively; these are data-only preparation.

Next: northern and Adriatic original-detail presentation, followed by Greece,
Anatolia and the remaining original inventory. Northern/Adriatic parent builds
are preparation only, not completed viewers or live regions. Continue southern
remaining fine shores and bank/harbor contacts before eventual regional cutover.
