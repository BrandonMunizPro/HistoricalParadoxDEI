# Adriatic native landscape — 8 December

The Adriatic view extends the accepted Sicily native Terrain3D ground and demo
ocean pipeline to Ancona/Conero. Open `Open-Adriatic-Terrain3D.cmd`, its fullscreen
launcher, or the Adriatic entry in the campaign menu/settings. This is a private
visual consumer; no region or gameplay state is published.

Frame `[15.7,42.7]` uses identity Terrain3D transforms and metres. The parent
`italy-adriatic-parent-v2` has 24 native 100 m regions: the original active
409.6 km square plus a 204.8 km sourced western guard. The guard extends terrain
coverage without adding settlement records. Original rollout-scoped Balkan
triangle relief and its 1.5 presentation factor are baked into native geometry.

The Conero fine coast, `adriatic-conero-v1`, has four 2048-vertex regions at 8 m
interpolation over 32.768 km square. Its 13 original closed GSHHG rings and original
Copernicus GLO-30 source samples retain the accepted native rocky/sandy shore
grading. The interpolated grid does not create measured 8 m source detail.
The actual plugin ocean retains the demo material pipeline and reduced wave
amplitude/inshore foam over the bound sandy-shore field. Parent ocean handles
regional views. Conero's opening bookmark is selected from actual raised original
rocky shore geometry and oriented using the original coast normal.

All 30 original settlement records, coordinates, statuses and notices are
preserved. The view carries 1,142 supported houses, 30 source rivers, original
habitat/scenery and bounded real Terrain3D tree instances from original anchors.
No out-of-area Catana city is constructed. There is one shared private native
surface authority for all original detail clients.

Four original inland-water records retain their exact source XZ vertices and
68 original triangles: source-lake-119-0, source-lake-120-0, source-lake-126-0 and
source-lake-129-0. Their original regional water levels are respectively 2, 512,
104 and 2 m. Native 25 m beds and 150 m bank grading are authored presentation,
not surveyed bathymetry. The shared authority returns the visible original water
level and exposes the native ground level separately. Original inland-water
materials remain; derived private plugin sea shaders exclude those exact lake
polygons, retaining all original plugin shore parameters.

Runtime `italy-adriatic-presentation-v1` binds 143 inputs with LF-normalized text
and raw binary hashes. Accepted Sicily, central, southern and northern runtime
manifests and original water assets remain unchanged. Completed evidence is kept
under `godot-prototype/evidence/terrain3d/native-adriatic/`.

Parent cold verification: 6,468 comparisons, maximum 0.00000000000011 m.
Fine coast cold verification: 4,356 comparisons, maximum 0.000028348 m, zero
source fallbacks. Independent source verification: 3,074 actual native vertices
against original scoped triangle relief, maximum 0.001074626 m; all four original
water topologies, XZ anchors and levels match exactly.

GPU review-1 passed 202 checks: 4,735 independent original closed-coast queries,
zero mismatches; all four lakes/11 water contacts with zero level error or exposed
bed; 149 scenery contacts with zero height error; 1,369 fine-parent comparisons
with zero difference. Actual original Conero and native views are captured at the
same geographic bookmark, range, yaw, pitch and FOV. Original reference SHA-256:
`c5217e43ad32fe9fc3df69813761037d2fea25bb47b586cd460ed041b4596e6f`.
Conero, Ancona, Salona, an original inland water and the regional overview have
actual GPU captures. Native tree promotion and retained sandy-shore bindings pass.
Adriatic and northern-regression native-window checks each passed 26 checks,
including real OS minimize/maximize/fullscreen and producer shutdown. Final
GPU/window/source/cold runs exited 0; no final script, shader or renderer errors.
Existing raw-image/export warnings remain. Receipt binds 277 inputs and verifies
all 43 bookmarked original water files unchanged.

Western Greece parent `greece_west-v1` is preparation only: 16 native regions,
100 m grid, 4,356 cold comparisons, maximum 0.000120796 m. Its original-detail
viewer and fine coast are not implemented. Next concrete action: source a bounded
fine-coast patch around original Patrae, preserving original closed shore rings,
then build its native original-detail view and run GPU/authority comparison.

Remaining campaign cutover gates include other fine shores, inland/river bank
contacts, original building-session/gameplay parity and regional zoom-edge
coverage. Greece follows the Adriatic integration, then Anatolia. Greek parent
data preparation alone does not establish a finished viewer or live region.
