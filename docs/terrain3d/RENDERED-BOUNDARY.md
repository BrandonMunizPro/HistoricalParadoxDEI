# Roma rendered boundary measurements

30 November 2026. This work measures an outstanding physical seam; it does not
accept a region, contacts or publication. The material transition addresses
color response and does not reconcile geometry.

## Measurement and calibration

`terrain_rendered_boundary_probe.gd` captures native rendered vertex height,
geometric normals and base normals at 4,096 boundary pixel centers, one metre
apart around the 1024 m Roma ownership rectangle. It retains the original native
LOD camera and freezes terrain processing while a separate orthographic camera
captures each edge. Shader copies export the exact `v_vertex+displacement` that
feeds projection. RGB24 height encoding has a 0.122 mm step; normals use 12-bit
octahedral coordinates per axis. Camera, shader, debug flags, parameter dictionary,
visibility and viewport settings are restored after capture.

Source measurements use `terrain_legacy_triangle_probe.gd`: read-only source
ArrayMesh triangles, reviewed vertex reveal/parent-normal/lake-bed deformation,
and barycentric interpolation in the shared metre frame. Additional material
passes and source mesh LODs reject. This is **source triangle reconstruction,
not source GPU raster parity**. Earlier attempts to capture the synthetic source
raster remained blank and failed calibration; those logs/rasters are retained
under `.runtime/terrain3d/rendered-boundary-fixtures`. They are not seam evidence.

Final fixture **17 checks passed**, exit 0,
`.runtime/terrain3d/rendered-boundary-lod-calibration.log`, including native mesh
rebuilds at 128/256 and restoration. Independent plane comparison: maximum
height error **0.0001220703125 m**, geometric-normal error **0.0094447 degrees**,
base-normal error **0.0098536 degrees**. Three reveal values and a nonplanar
source diagonal distinguish the source triangles from bilinear interpolation.
An inverse-view roundtrip previously inflated derivative error; using the exact
world-space vertex output corrected that calibration issue. Terrain3D debug
overlays are disabled/restored because its material adds them after fragment
output; see [pinned material implementation](https://github.com/TokisanGames/Terrain3D/blob/v1.1.0-stable/src/terrain_3d_material.cpp).

## Actual campaign results

Full startup, original campaign camera, immutable nine-region guard and live
`legacy-ground/roma-local` material were used. First measurement run passed
**181 instrumentation/preservation checks**, exit 0,
`roma-rendered-boundary-campaign.log`. Its boundary tests fail the diagnostic
1 cm / 1 degree bounds. Successful measurement is not seam acceptance.

The final resolution experiment passed **184 instrumentation/preservation checks**,
exit 0, `roma-rendered-boundary-lod-sweep.log`. It measured default mesh size 48,
then 128 and 256 using the same height maps/source/camera, and restored size 48.
Captures and individual reports are immutable under
`.runtime/terrain3d/campaign-audits/run-1796072708-479348-161109659`.

| Native mesh size | Max native raster vs source triangles | p95 difference | Max native raster vs native surface API |
|---|---:|---:|---:|
| 48 (original, restored) | 1.148503 m | 0.275842 m | 0.981731 m |
| 128 (experiment only) | 0.405227 m | 0.094299 m | 0.267494 m |
| 256 (experiment only) | 0.256545 m | 0.061174 m | 0.0000763 m |

At size 256 the rendered/query disagreement is below calibration precision at
these sampled boundary positions. This does not establish whole-region contact
agreement or an acceptable performance budget. Source geometric-normal
difference still reaches **7.911957 degrees**, base-normal difference
**4.099364 degrees**. At default 48 geometric difference reaches **8.349812
degrees**. Shader normal maps are not measured by these base-normal results.

Terrain3D 1.1's surface API interpolates the four surrounding height samples;
rendered clipmap geometry can use coarser triangles. See the
[pinned surface sampler](https://github.com/TokisanGames/Terrain3D/blob/v1.1.0-stable/src/terrain_3d_data.cpp).
The controlled geometry experiment isolates a substantial LOD contribution.
It does not justify globally increasing mesh size without performance evidence.

## Source-grid cross-check

`tools/terrain-boundary-source-grid-validate.gd` cold-loads the same immutable
guard and reconstructs the original Roma mesh/height sampler without starting
the campaign. It reproduces the actual shader hash and source triangle census.
**6 checks passed**, exit 0, `boundary-source-grid.log`; evidence
`godot-prototype/evidence/terrain3d/m0c-boundary-source-grid.json`.

- **516 exact native boundary vertices:** maximum original source height
  difference **0.0000037758693 m** (under 4 micrometres).
- **4,096 fractional boundary positions:** native surface API vs original source
  maximum **0.2567740 m**, p95 **0.0610572 m**.
- Source triangle reconstruction vs original source sampler: maximum
  **0.00076353594 m**, also observed against the actual shared authority.

The imported vertex samples retain source heights. Between-vertex
resampling/interpolation remains a separate mismatch after finer geometry removes
most LOD error. Do not regenerate the completed guard to conceal these results.

## Private boundary surface prototype

`terrain_boundary_surface.gd` now prepares a private 128 m ring between inner
`Rect2(-384,-384,768,768)` and original outer `Rect2(-512,-512,1024,1024)`.
The outer edge includes intersections with original legacy triangle edges;
the inner edge includes every native 8 m vertex. Additional inner knots interpolate
those vertices directly, avoiding the native sampler's nearest-vertex snap.
Radial rows share corner subdivisions. Interior ring vertices blend native and
original source heights at the same location. Height and geometric/base-normal
queries use the actual mesh vertex/index buffers through `terrain_mesh_surface.gd`.
The three CPU ownership domains use complementary half-open bounds. No campaign
renderers or published campaign providers use the prototype.

`tools/terrain-boundary-surface-validate.gd` cold-loads original Roma and the same
immutable guard, then renders this ring in an isolated viewport with a neutral
measurement shader. Final **37 checks passed**, exit 0,
`.runtime/terrain3d/boundary-surface-gpu.log`; evidence
`godot-prototype/evidence/terrain3d/m0c-boundary-surface.json`. Captures:
`.runtime/terrain3d/boundary-surface-rasters/run-716072-6734911`.

| Check | Result |
|---|---:|
| Mesh | 14,064 vertices / 26,772 triangles |
| Paired inner/outer edge positions | 8,196, all covered |
| Outer edge height vs original source triangles | maximum 0.000003894 m |
| Inner edge height vs native 8 m edge interpolation | maximum 0.000007321 m |
| Edge base-normal difference | outer 0.000870 / inner 0.000580 degrees |
| All triangle centroid queries vs their planes | maximum 0.000015242 m |
| ArrayMesh vertex/index roundtrip | identical positions/topology |
| ArrayMesh compressed normal roundtrip | maximum 0.004718 degrees |
| GPU/query height, 28,161 samples | maximum 0.000714353 m; p95 0.000256287 m |
| GPU/query base normals | maximum 0.035246 degrees |
| GPU/query geometric normals, 11,356 samples | maximum 0.033033 degrees |
| Missing raster samples | 0 |
| Clear native-interior raster positions | 36,864 |

Geometric derivative comparisons require the whole GPU 2x2 fragment quad to lie
inside one triangle. These results compare the ring's own geometry with its
queries; they do not prove matching geometric slopes across either outside edge.
The native inner edge targets the data grid, not the actual default clipmap LOD.
Source measurements remain reviewed triangle reconstruction, not source GPU parity.

Only a newly allocated private authority/contact context receives this provider.
The existing footprint and building contact planner correctly reject its unknown
land classification. Explicit water surface remains unavailable. Dependency
revision/frame/source vertex deformation, source transform/additional passes,
and mesh invalidation reject queries. Cleanup preserves original source and
retained authority. This establishes private integration and rejection behavior,
not accepted real building footprints or contact presentation.

## Private three-renderer staging

`terrain_boundary_ownership.gd` adds one shared GLSL ownership predicate for
legacy exterior (0), ring (1), and native interior (2). Legacy and ring use their
actual post-vertex MODEL_MATRIX position in metres for clipping. Their material
coordinates retain the source kilometre convention. This avoids subtracting a
distant kilometre origin merely to decide fragment ownership.

`terrain_boundary_stage.gd` prepares a detached legacy exterior clone and an
identity ring node. The ring replaces only the source vertex function: height,
parent normal and lake deformation are already baked into the ring geometry.
The entire reviewed fragment shader remains byte-identical after removing the
new ownership discard. Its masks, natural/political response and road/crop art
remain present. Material uniforms/resources propagate to both private nodes and
matching native uniforms. The caller still prepares any native skin/material
transition before staging; this component does not invent that setup.

Commit checks retained native override/enabled state, full parameter dictionary
and effective shader code before changing anything. Explicit close, stale
dependencies and per-frame node-transform invalidation hide/remove private nodes
and restore the retained native state. Source material/mesh and the published
campaign authority are never modified. This stage is not connected to startup.

Final cold fixture **55 checks passed**, exit 0,
`.runtime/terrain3d/boundary-stage-gpu.log`. The same JSON evidence now includes
synthetic clipping results: **22,057 positions**, **66,171 domain comparisons**,
**0 gaps / 0 overlaps / 0 off-edge CPU/GPU mismatches**. Per-position counts,
rather than aggregate draw totals, establish one GPU owner per sampled point.
There are **920 exact mathematical edge classification disagreements** with CPU
ownership. GPU varying interpolation at the boundary can round either way;
those disagreements remain explicitly reported. No epsilon shifts or changes to
original heights hide them. The three synthetic planes share geometry; matching
coverage across actual separately tessellated source/ring/native meshes remains
an open acceptance test. Cold committed source materials compile/render without
logged errors, but use default bindings rather than the live campaign textures.

New captures: `.runtime/terrain3d/boundary-surface-rasters/run-168932-6498403`.
The earlier 37-check geometry results remain reproduced. Neither source GPU
parity nor a successful full-startup material/seam/contact comparison is claimed.

## Full-startup composition and inner-edge result

The optional campaign audit flag `--boundary-surface` now runs only with the
full coast startup and rendered-boundary/material-transition preflight. It uses
the actual frozen Roma source mesh and material at camera distance **1.5 km**,
the immutable nine-region guard, original camera and campaign lighting. A fresh
source-compatible native skin transitions over 128 m inside the new inner
rectangle. Existing reviewed compatibility actors supply the legacy exterior;
the stage's duplicate Roma clone is hidden. Coast, hydrology and other actors
remain present for the composition image. No startup/publication code uses it.

The diagnostic probe now supports the reviewed 768 m inner rectangle and an
explicit triangle comparison callback. Native raster measurement temporarily
hides actors/ring/coast and removes only diagnostic ownership clipping, retains
the native LOD camera, then restores everything. Independent analytic fixture
**18 checks passed**, exit 0, `rendered-boundary-inner-calibration.log`, including
the new 3,072-position path and callback against an independent analytic plane.
The inner calibration record is under
`.runtime/terrain3d/rendered-boundary-fixtures/run-241488-3908057/inner-edge`.

Full campaign audit **189 instrumentation/preservation checks passed**, exit 0,
`.runtime/terrain3d/boundary-composition-campaign.log`. Measurement completion is
not seam acceptance. Original mesh size **48** was retained throughout.

| Native GPU vs prepared ring inner edge | Result |
|---|---:|
| Available edge samples | 3,072 / 3,072 |
| Height maximum | 0.733405590 m |
| Height p95 | 0.274707079 m |
| Geometric-normal maximum | 5.889539 degrees |
| Base-normal maximum | 0.030174 degrees |
| Native GPU vs data surface API maximum | 0.733406067 m |

The worst height sample is west edge `(-384,-176.5)` metres: ring height
**29.420891285 m**, native GPU **30.154296875 m**, native API **29.420890808 m**.
The ring follows the data edge; default native rendered LOD does not. Both
diagnostic height/geometric-normal seam bounds fail. The composed capture also
shows a pale line east of Roma. **1 December correction:** inspection of the
paired original `source.png` confirms the same line there, so this line is not
evidence of a newly introduced seam. Visual acceptance still remains open.

Immutable run:
`.runtime/terrain3d/campaign-audits/run-1796075833-217320-149091380`.
Files: `boundary-composed.png`, `boundary-composition.json`, and
`boundary-inner-default/rendered-boundary.json` plus three raster modes per edge.
The full audit report is `godot-prototype/evidence/terrain3d/campaign-origin-audit.json`.
Native original skin/override/enabled state/full parameters and source authority
restore before audit continuation. Final actor/coast/hydrology/origin and 35 site
height preservation checks pass. No script/shader/renderer errors occurred;
existing image-import/export-readiness warnings remain. No saves or immutable
terrain assets were changed.

## Corrected inner LOD and geometry-cost experiment

1 December. `--boundary-surface-lod-sweep` changes only private native mesh size
at the frozen original campaign camera, retaining the same ring/source/materials.
It measures default 48, then 128/256, captures each composition, and restores 48,
the original process mode/camera, height data, shader state and source authority.
Final corrected run **201 instrumentation/preservation checks passed**, exit 0,
`.runtime/terrain3d/boundary-inner-lod-corrected.log`. No script/shader/renderer
errors; existing image-import warnings remain. All 35 site heights stay unchanged.

| Mesh size | Maximum inner height difference | Height p95 | Maximum geometric-normal difference | Submitted primitives | Draw calls / objects |
|---|---:|---:|---:|---:|---:|
| 48, original/restored | 0.733405590 m | 0.274707079 m | 5.889539 degrees | 1,399,428 | 170 / 186 |
| 128, experiment | 0.192184942 m | 0.022184372 m | 6.330550 degrees | 1,660,308 | 166 / 174 |
| 256, experiment | 0.000075472 m | 0.000059843 m | 4.673522 degrees | 2,113,916 | 162 / 167 |

Each row has **3,072 / 3,072** edge samples. Maximum base-normal difference is
**0.030174 degrees** at each size. Mesh 256 satisfies the diagnostic height bound
at this camera, but geometric-normal differences still exceed the diagnostic
one-degree bound. No full seam, contact, normal continuity or visual acceptance
is implied. Native grid-edge derivative discontinuities and measurement quads
need isolating before attributing all remaining difference to the ring.

Primitive counts are from the complete private composition, including legacy
actors, coast and ring: size 128 increases submitted primitives **18.64%**, size
256 **51.06%**. Lower draw-call/object counts reflect different clipmap geometry
submission, not a claim of improved performance. The five forced-draw wall-time
samples per row include other viewports, shader/driver work and synchronization;
they are diagnostic observations, not isolated GPU time or a production FPS test.
No larger production mesh setting has been adopted.

Immutable corrected run:
`.runtime/terrain3d/campaign-audits/run-1796146721-679088-159808686`.
`boundary-composition.json` records baseline costs, both `innerLodExperiments`,
complete measurements and restoration. `boundary-inner-mesh-128/256` retain
each `composed.png`, raster reports and three raster modes per edge. Full audit:
`godot-prototype/evidence/terrain3d/campaign-origin-audit.json`.

The initial `boundary-inner-lod-campaign.log` attempt had a counter API error and
null cost records despite a passed flag. Local reflection confirmed this Godot
build requires `get_render_info(RenderInfoType, RenderInfo)`. Corrected calls
now also assert nonzero primitive/draw-call counts. The initial run is retained
as history but superseded for cost evidence.

## Native/ring normal attribution and off-grid contact cross-check

1 December. `tools/terrain-boundary-normal-validate.gd` reads the immutable
actual size-256 campaign height/geometric-normal rasters from the corrected run
and cold-loads its unchanged native guard plus original Roma mesh. No geometry
or material is modified. It fits both possible diagonals per 8 m native cell
using off-grid raster **heights only**, then independently checks the fitted
planes against GPU derivative normals. Exact grid lines are excluded from
fitting; derivative comparisons require all four pixels of a GPU 2x2 quad to
belong to one fitted cell/triangle and avoid exact grid lines.

Final **15 checks passed**, exit 0, `.runtime/terrain3d/boundary-normal-audit.log`.
Evidence: `godot-prototype/evidence/terrain3d/m0c-boundary-normals.json`, including
all eight input raster hashes and exact worst ring-triangle vertices. The input
directory is the corrected run's `boundary-inner-mesh-256`; existing captures
and terrain assets remain untouched.

| Independent normal attribution check | Result |
|---|---:|
| Native cells fitted by raster height | 764 |
| Height-ambiguous cells | 327 |
| Unambiguous diagonal counts, b-c / a-d | 0 / 437 |
| Maximum per-cell height fit error | 0.000075341 m |
| Complete same-triangle derivative quads | 6,912 |
| Excluded grid/triangle-edge quads | 5,376 |
| GPU vs fitted triangle height maximum | 0.000074864 m |
| GPU vs fitted geometric normal maximum | 0.031473 degrees |
| Edge positions compared on both sides | 3,072 |
| Reproduced original ring/GPU edge maximum | 4.673521 degrees |
| Native's own interior/exterior grid-edge normal jump | maximum 4.834174 degrees |
| Ring vs corresponding native exterior normal | maximum 4.628567 degrees; p95 1.172528 degrees |
| Ring vs actual native interior normal | maximum 4.676308 degrees |

The native grid already has discontinuous geometric normals at some edges;
those must not all be attributed to migration. Nevertheless, at south edge
`(336.5,384)` metres, native interior and exterior normals coincide while the
ring adds **4.628567 degrees**. The ring triangle vertices in metres are
`(344,62.265201569,384)`, `(336,62.954479218,384)`, and
`(348.985504150,62.492835999,389.565216064)`. Its skewed first radial row spans
neighboring native cells rather than preserving that native exterior triangle.
This is a real additional ring slope, not solely GPU derivative roundoff.

There is also a distinct contact/query finding: at one off-grid position per
fitted cell (`cell origin + (2.25,4.75)` metres), the native surface API differs
from the height-fitted actual triangles by maximum **0.045285583 m**, p95
**0.019245089 m** across **764 points**. Grid-edge height agreement at mesh 256
does not establish interior query/raster parity. Do not mark contacts accepted
or silently use this API as exact rendered triangle authority. This diagnostic
does not yet implement a replacement native-interior query provider.

## Opt-in native-aligned collar prototype

1 December. `terrain_boundary_surface.gd.configure` now accepts an optional
`native_grid_collar` flag, **false by default**. The private variant adds an
explicit 8 m grid collar outside the original native rectangle. Its a-d diagonal
matches all 437 non-coplanar cells identified by the actual size-256 raster
calibration. It keeps the ownership rectangle at `[-384,384]`, begins the source
blend at `[-392,392]`, and retains the original `[-512,512]` source outer edge.
The 15,214 vertices / 26,736 triangles supply both rendering and height queries.
This preserves the native exterior triangle planes at the inner join rather
than interpolating across skewed radial samples there. It does not change native
source assets, data sampling APIs, production mesh size or campaign startup.

The extended normal/collar audit **20 checks passed**, exit 0,
`.runtime/terrain3d/boundary-collar-normals.log`; evidence remains
`godot-prototype/evidence/terrain3d/m0c-boundary-normals.json`, with a separate
`nativeGridCollar` result. At all **3,072** measured edge positions:

| Collar validation | Maximum difference |
|---|---:|
| Collar vs actual fitted native exterior height | 0.000000010 m |
| Collar vs fitted native exterior geometric normal | 0.000054426 degrees |
| Original inner-edge height retained | 0.000007614 m |
| Original source outer join, 4,096 positions | 0.000004077 m |

This removes the measured **additional** 4.628567-degree ring slope at the native
join while retaining the native grid's own normal discontinuities. It does not
establish geometric-normal smoothness across the remaining blend band or its
new collar-to-blend edge.

GPU/lifecycle fixture with `--native-grid-collar`: **55 checks passed**, exit 0,
`.runtime/terrain3d/boundary-collar-gpu-interior.log`; separate evidence
`godot-prototype/evidence/terrain3d/m0c-boundary-collar.json`. The baseline ring
evidence remains separate. All **28,161** rendered height samples match shared
mesh queries within **0.000807908 m**, base normals within **0.035630 degrees**;
**10,654** strictly interior same-triangle derivative quads match geometric
normals within **0.034831 degrees**. All 26,736 triangle centroids match their
query planes; ownership/contact rejection/material preservation/rollback checks
pass. Final captures:
`.runtime/terrain3d/boundary-surface-rasters/run-336960-5839123`.

The first collar raster run (`boundary-collar-gpu.log`) failed geometric-normal
calibration at exact triangle-edge samples. The final filter requires the minimum
barycentric weight of **every** point of the derivative quad to exceed 0.01;
merely choosing the same CPU triangle ID at an edge was insufficient. The
normal tolerance remains 0.1 degrees, and height/base-normal comparisons still
cover all original sample positions. The earlier failed captures/log remain
historical; they are not accepted evidence. No script/shader/renderer errors in
the final collar logs.

## Full campaign collar integration measurement

1 December. The private campaign audit's `--native-grid-collar` flag requires the
boundary LOD sweep. It stages the opt-in collar with the actual Roma source
material, source camera/lighting, existing reviewed exterior actors, original
coastline/ocean/hydrology and other campaign features. The source blend begins
at the explicit 784 m rectangle, which the calibrated probe now also supports.
Normal game entry and regional publication remain unchanged.

Final corrected full-startup audit **202 instrumentation/preservation checks
passed**, exit 0, `.runtime/terrain3d/boundary-collar-campaign-draw.log`. Independent
analytic calibration **19 checks passed**, exit 0,
`rendered-boundary-collar-calibration.log`, including all 3,136 collar-boundary
positions, height <1 mm, normal <0.1 degrees and renderer restoration.

| Actual campaign collar test | Maximum height difference | Maximum geometric-normal difference |
|---|---:|---:|
| Original inner edge, mesh 48 | 0.733405590 m | 6.222698 degrees |
| Original inner edge, mesh 128 | 0.192184925 m | 6.491470 degrees |
| Original inner edge, mesh 256 | 0.000075341 m | 4.850797 degrees |
| Collar-to-blend edge, mesh 256 | 0.000075341 m | 5.934107 degrees |

Inner tests have 3,072 samples each; the collar-to-blend test has 3,136. At that
new boundary the reference uses exact join heights and normals of the transition
triangle 1 cm outside the collar. GPU derivative quads at exact grid edges still
have side ambiguity. These normal differences do not imply additional inner-edge
slope: the prior 20-check audit established collar/native-exterior agreement
within 0.000055 degrees while native's own cross-grid normals can differ 4.83
degrees. They also do not establish smoothness or acceptance across the blend
band. Visual/contact/coverage/performance acceptance remains open.

Private composition submitted primitives at 128/256 are 1,660,272 / 2,113,880;
these counters include other campaign geometry and are not GPU timing. Original
mesh size **48**, process mode, LOD camera, prior native shader/parameters/skin,
authority and origin restore. All 35 site heights are unchanged, and original
actor/coast/hydrology preservation checks pass. Immutable captures/reports:
`.runtime/terrain3d/campaign-audits/run-1796152112-260672-213486997`, including
`boundary-composition.json`, per-size `composed.png`, and
`boundary-inner-mesh-256/collar-to-blend/rendered-boundary.json` plus rasters.
Current full report: `godot-prototype/evidence/terrain3d/campaign-origin-audit.json`.

The first `boundary-collar-campaign.log` attempt exhausted rendering-device
timestamp queries in ocean FFT while awaiting frames, and is not accepted.
The harness now forces drawing during startup/producer waits. The successful
rerun required exposing only its own occluded window without taking keyboard
focus to resume post-draw screenshot waits. The five capture waits have since
been replaced with explicit force draws for future runs; that capture-only edit
was parse checked, while the completed run used its previously loaded wait code.
No script/shader/renderer errors occur in the corrected completed log; existing
image-import warnings remain. Normal game startup code was not changed.

## Private verified native triangle authority

1 December. `terrain_native_triangle_provider.gd` now prepares bounded 8 m a-d
grid triangles and uses barycentric queries from those explicit buffers rather
than native API interpolation. It remains **unavailable** until an actual native
raster verifies at least four heights and one strict same-triangle normal in
**every** covered cell. Heights must match within 1 mm and geometric normals
within 0.1 degrees. The verification does not publish a campaign region.

The private policy currently requires identity terrain, native mesh 256, 8 m
spacing, the exact captured LOD camera pose and frame revision, source/native
epochs, data/material identity and shader code. Moving the LOD camera or changing
resolution makes it unavailable. Native map/region/edit signals permanently
invalidate the buffers; restoring edited heights cannot revive a stale raster
certificate. Unsupported or unverified coordinates have no native API/legacy
fallback. Explicit water surface remains unavailable. This is a fixed verified
window, not an accepted moving-camera/streaming policy.

`tools/terrain-native-triangle-validate.gd`: **35 checks passed**, exit 0,
`.runtime/terrain3d/native-triangle-provider-lifecycle.log`. Evidence:
`godot-prototype/evidence/terrain3d/m0c-native-triangle-provider.json`.
Cold original Roma/immutable guard uses the actual campaign LOD camera at
experimental mesh 256. A separate orthographic camera captures the native
vertex shader's exact output across the full 768 m interior, with the original
LOD camera retained. Shader/parameters/camera restore before certification.

| Full-interior verification | Result |
|---|---:|
| Cells / vertices / triangles | 9,216 / 9,409 / 18,432 |
| Actual raster height samples | 36,864, four per cell |
| Strict interior geometric-normal samples | 18,432, at least one per cell |
| Triangle query vs GPU height maximum | 0.000068188 m |
| Triangle query vs GPU normal maximum | 0.031673 degrees |
| Old surface API vs GPU height maximum | 0.150558472 m |
| Old surface API height p95 | 0.016342164 m |

The earlier 45 mm finding sampled only boundary-adjacent cells. The full interior
has a larger old-API discrepancy, now avoided by the private triangle queries.
The raster certificate records its rectangle, frame, source/native epochs,
native shader hash, LOD camera position, geometry counts and measured bounds.
Captures: `.runtime/terrain3d/native-triangle-fixtures/run-304340-2598767`.

The original source land raster and Tiber coastal-clearance classifier are
captured with their fingerprints; land is never inferred from terrain height.
The existing private building contact planner passes a 49-sample component
footprint at Roma. Existing farm ground/crop buffers use the triangle service
and retain the original 6 cm crop offset. Footprint, unknown/water land and
out-of-window rejection pass. Missing or incorrect raster evidence, repeat
certification, camera/resolution/frame/source/native changes, mid-query mutation
and a real in-memory native height edit are exercised. Retained authority is
unchanged. These are small component layouts, not all authored Roma district
records or live gameplay contact acceptance.

No script/shader/renderer errors in the final log. Original native height was
restored before cleanup. A separate SHA-256 readback confirms all nine immutable
region files still match the accepted bundle, whose SHA remains
`6e663037d235c438a04371678f1cf0970b27104ed4ac5fba94ca1326e7129a92`.
No saves, source assets, startup entry or regional eligibility were changed.

## Actual authored support records on combined triangle ownership

1 December. The full-startup `--native-triangle-contacts` audit now certifies the
actual frozen native skin/camera before private contact preparation. The reusable
`terrain_native_triangle_raster.gd` captures full-window height/geometric-normal
rasters and restores shader, parameters, LOD/view cameras, viewport AA/scaling/
dimensions and hidden nodes. The boundary provider temporarily binds that
verified native interior plus its own rendered ring and an explicitly enlarged
original-source triangle query extent, then restores its previous provider.
This is predetermined ownership, not fallback from unavailable native data.

Final **214 checks passed**, exit 0,
`.runtime/terrain3d/campaign-source-support-contacts.log`. The actual native
interior again verifies **36,864 heights / 18,432 normals / 9,216 cells** within
**0.000068188 m / 0.031673 degrees**, now under the live campaign material.
All **121 existing Roma visual support records** pass coverage/land/finite
height checks at their unchanged positions. The audit reads population-node
`contacts` metadata: these are the visible Roma kit, while the fresh no-save
baseline has zero active chain-display parts. It preserves the source kit's
five support probes, center-or-maximum floor mode and 15 cm floor offset;
chain-building relief admission rules must not be substituted for that policy.
Measured relief remains recorded, rather than moving or silently dropping houses.

The original agriculture template is prepared at the existing allocated plot
`(268.230110,521.769643)` metres, with **1,066 crops**. Every private crop buffer
agrees with its composed surface and original -6 cm offset within
**0.000003725 m**. Counts are **0 native / 405 boundary ring / 661 original legacy**.
This preserves an outlying farm during mixed rendering; it is not a claim that
the entire farm has migrated to native terrain. Original-source query coverage
is explicitly bounded to `Rect2(-1536,-1536,3072,3072)`; renderer ownership remains
unchanged. Uncovered source coordinates still reject instead of using a guessed
height. Source-policy support preparation is true; full live contact acceptance
remains false. Prepared building support heights have not yet been applied as
height overrides to all private cloned building instance buffers.

Immutable run:
`.runtime/terrain3d/campaign-audits/run-1796154930-426272-176755395`.
The `boundary-inner-mesh-256/triangle-contacts` directory contains
`triangle-certificate.json`, `authored-triangle-contacts.json` with every support
record, and both full-interior raster modes. Full audit report:
`godot-prototype/evidence/terrain3d/campaign-origin-audit.json`.
Original query provider, native shader/parameters, mesh 48, camera and origin
restore; all 35 site heights are unchanged and original actors/coast/hydrology
remain preserved. No script/shader/renderer errors in the final log; existing
image-import warnings remain. No source assets or user saves changed.

The rejected attempts are retained: `campaign-triangle-contacts.log` exceeded
its 90-second source-settle allowance; `campaign-triangle-contacts-settled.log`
timed out sequential coast readback and used the wrong source record location;
`campaign-combined-triangle-contacts.log` still applied an inappropriate relief
rule and lacked sufficient original-source query extent for the farm. None are
accepted. The diagnostic source settle allowance is now 240 seconds, with fast
failure if still unsettled. Coast verification has a 600-second allowance and
temporarily pauses only source viewport drawing while retaining source producers
and resource identities; drawing resumes before all camera/image parity checks.
All **1,253 coast chunks / 2,757,887 instances** are still hash/GPU verified.
These diagnostic allowances are not production performance acceptance.

Native geometry-policy research: the installed API exposes `set_clipmap_target`
separately from the viewing camera. The pinned implementation uses that target
for mesh placement and vertex morphing. This suggests testing a fixed focus
target while orbiting/zooming the view, rather than globally increasing mesh
size. This is a candidate policy, not implemented or proven by current results.
Primary sources: [Terrain3D target handling](https://github.com/TokisanGames/Terrain3D/blob/v1.1.0-stable/src/terrain_3d.cpp),
[mesher snapping](https://github.com/TokisanGames/Terrain3D/blob/v1.1.0-stable/src/terrain_3d_mesher.cpp),
[vertex morphing](https://github.com/TokisanGames/Terrain3D/blob/v1.1.0-stable/src/shaders/main.glsl).

## Full campaign fixed-focus evidence, 1 December

`campaign-focus-window-final.log` passes **249 checks**, exit 0, zero script,
shader or renderer errors (existing import warnings remain). Final evidence:
`godot-prototype/evidence/terrain3d/m0c-campaign-focus-window.json` and full
`campaign-origin-audit.json`. Immutable run:
`.runtime/terrain3d/campaign-audits/run-1796162773-645816-228415817/focus-window-48`.
This uses actual full-startup campaign actors, coastline, hydrology and material
composition, with source producers frozen during measurements.

Explicit fixed focus at origin and native **mesh 48** match all 9,216 cells of
the 768 m interior at the original view and three orbit/zoom poses:
`(1100,800,600)`, `(0,350,400)`, `(-500,2400,2800)` metres. Each proof independently
captures **36,864 heights / 18,432 geometric normals**, maximum errors
**0.000068188 m / 0.031673 degrees**. The original verified provider stays current
while the viewing camera moves. At every pose all **121** private Roma floor
origins remain within **0.000009239367 m**, all **1,066** original farm crops within
**0.000003724145 m**. Farm ownership stays **0 native / 405 ring / 661 legacy**.
The inner-edge GPU/collar height maximum is **0.000075341 m** at 3,072 samples;
the **4.850797-degree** geometric-normal discontinuity is still an open gate.

Full-composition submitted geometry at the same original camera:

| Geometry policy | Visible primitives | Draw calls |
| --- | ---: | ---: |
| Original camera-following mesh 48 | 1,399,392 | 170 |
| Experimental camera-following mesh 128 | 1,660,272 | 166 |
| Experimental camera-following mesh 256 | 2,113,880 | 162 |
| Fixed-focus mesh 48, grounded private buildings | 1,455,504 | 171 |

The focus case submits 31.15% fewer primitives than experimental mesh 256.
Moved-view focus counts are 1,553,030 / 1,338,232 / 1,593,498 primitives and
167 / 95 / 211 calls. These are measured full-composition submission counters,
not isolated Terrain3D GPU time or a production performance budget. Five forced
draws include other viewports and driver stalls; do not infer accepted FPS.

Native target/camera, mesh/process mode, complete shader/parameters, query
ownership, all private building buffers and campaign origin restore. All **35**
site heights remain unchanged (0 m error), **1,253 coast chunks / 2,757,887
instances** preserved. Moved-camera composition images were retained after fresh
draws following probe restoration; close-view image inspected. No source files,
immutable bundle assets or saves changed. Moving the focus, live source replacement,
roads/skirts, visual acceptance and normal continuity are not accepted by this test.
The initial `campaign-focus-window.log` run was stopped during source preparation
to correct composition capture timing; only the final 249-check run is accepted.

Reproduce with the existing full campaign GPU command, adding
`--campaign-focus-window` to `--building-test-no-save --use-guard-bundle
--include-ground --include-ocean --include-hydrology --include-coast
--material-transition --rendered-boundary --boundary-surface
--boundary-surface-lod-sweep --native-grid-collar --native-triangle-contacts`.

## Earlier cold focus and private grounding evidence

1 December focus policy evidence: the opt-in `focus-window-48` provider passed
**46 GPU checks** in `m0c-focus-triangle-provider.json`. At fixed focus origin,
mesh 48 and spacing 8 m, the 768 m square interior matches native raster geometry
at baseline and three orbit/zoom camera poses, each with **36,864 height / 18,432
normal samples**; maximum errors **0.000068188 m / 0.031673 degrees**. The provider
checks explicit target identity/pose and actual shader `_target_pos`; moving focus
or leaving the conservative unmorphed core invalidates it. Default mesh-256
frozen-camera behavior remains separate. Cold evidence directory:
`.runtime/terrain3d/native-triangle-fixtures/run-513296-3597793`.
This proves bounded cold geometry, not full campaign adoption, moving-focus
streaming, geometry budgets or live acceptance. Private actor grounding lifecycle
also passes **17 GPU checks**, including stale-context rejection, exact rollback,
source-buffer preservation and blocking incremental updates while overrides own
the private actors. Default frozen-camera regression passes **35 checks**, exit 0.

Actual full campaign private grounding completed: `campaign-private-grounding.log`
passes **218 checks**, exit 0, no script/shader/renderer errors (existing import
warnings remain). All **121/121** source support records match independent private
building instances and apply prepared floors within **0.000009239367 m**.
Source buffers remain unchanged and private buffers restore exactly. Original
camera, mesh 48, shader/parameters, query provider and origin restore; all **35**
site heights unchanged (0 m error). Immutable run
`.runtime/terrain3d/campaign-audits/run-1796161223-567956-232276895`, under
`boundary-inner-mesh-256/triangle-contacts`, contains full raster proof,
`authored-triangle-contacts.json` and inspected `grounded-private-roma.png`.
This run uses the frozen mesh-256 experiment for contact preparation. Roads/skirts,
visual continuity, live updates/streaming and live campaign focus-policy adoption
remain open. No live or publication acceptance follows.

## Actual Roma foundation and wall support, 2 December

Full campaign audit `campaign-roma-supports-locked.log` passes **265 checks**,
exit 0, no script/shader/renderer errors (existing image-import warnings remain).
`terrain_roma_skirt_stage.gd` replaces only independent private mesh copies:

| Original geometry | Verified vertices | Maximum support-height error |
| --- | ---: | ---: |
| 121 foundation boxes | 4,356 | 0.000006372482 m |
| Landscape wall curtain | 1,086 | 0.000005789820 m |

Foundation top heights match prepared building floors. Bottoms keep the existing
low-support minus 30 cm policy and minimum 30 cm depth. Wall centerline support
uses the same composed query context, preserving its existing -40 cm base offset
and authored height. No horizontal alignment, topology, encoded normal/tangent/UV
buffers or material bindings change. Surface position bytes are copied directly,
changing only Y values and recomputing bounds; an initial decoded/re-encoded
array attempt failed exact normal/tangent preservation and was rejected.
The helper passes **15 GPU lifecycle checks**, including stale context rejection,
foreign mesh protection and exact identity restoration.

Both the frozen mesh-256 comparison and fixed-focus mesh-48 composition pass;
every moved camera pose rechecks both support meshes. Existing 121 building floors,
1,066 crops and dense native GPU proofs remain accepted. Enabled landscape roads
use the original terrain-shader paint; hidden legacy street meshes stay hidden.
Support meshes restore before building buffers; original camera/target/mesh,
shader/query state and origin restore. All 35 site heights remain unchanged,
all 1,253 coast chunks / 2,757,887 instances retained. Close-view image inspected;
these source-policy checks do not establish full visual or normal continuity.

Evidence: `godot-prototype/evidence/terrain3d/m0c-campaign-roma-supports.json`,
`m0c-roma-skirt-stage.json`, and final `campaign-origin-audit.json`.
Immutable run `.runtime/terrain3d/campaign-audits/run-1796231114-287680-151612800`,
under `focus-window-48`, contains `focus-window-campaign.json` and all view images.
Full report is also archived by SHA-256 under `campaign-audit-reports`; exact
archive path is in the support evidence.

The first unlocked run failed frame-preparation site heights and expected Roma
tile availability before testing new geometry; it is not accepted. The audit now
enables the source world's existing automation input lock before initialization,
preventing desktop camera input during producer settling. Scripted camera tests
and all height/coverage criteria remain intact. For reproduction, add
`--automation-input-lock --roma-support-contacts` to the full focus-window command.
Normal game startup and controls are unchanged. No source assets, native bundle
or save files changed; no live region/publication acceptance.

## Compositor contact lifecycle, 2 December

`terrain_campaign_contact_lifecycle.gd` now owns private committed floor/support
stages through the actual compositor. Source notifications or stale dependency
polls close contact queries, hide the stale private actor root, restore support
meshes in reverse order, then restore floor buffers. Query calls independently
check freshness before polling, so changed inputs immediately return unavailable.
Foreign edits block restoration and discard, preserving unowned replacements;
repair permits retry. Old stages cannot republish. Only fresh current stages
restore readiness and visibility. Private attachment still cannot authorize
renderer/region publication; default startup and published update behavior remain
unchanged when no private lifecycle is installed.

GPU fixture `contact-lifecycle.log`: **81 checks passed**, exit 0. It uses the real
compositor, actor bridge, floor and support stages with seven synthetic events:
visibility, material, source buffer, source replacement, terrain epoch, actual
coordinate-origin shift to `(13.501,41.501)#2`, and explicit notification. Each
successfully retires and rebuilds a fresh second generation. It also checks
foreign mesh protection, blocked discard and recovery. Mutation/rebuild fixtures
do not imply automatic or live-world restaging acceptance.

Full campaign `campaign-contact-lifecycle.log`: **271 checks passed**, exit 0,
no script/shader/renderer errors (existing image-import warnings remain).
Actual mesh-256 and focus mesh-48 compositions both produce this ownership trace:
`published:1 -> queries-retired -> support-restored:1 -> support-restored:0 ->
floors-restored`. Phase becomes `rebuild_required`, query results unavailable;
detach restores original private visibility. Existing 121 floors, 4,356 foundation
vertices, 1,086 wall vertices, 1,066 crops, three camera poses and all-cell native
raster proofs remain verified. All 35 site heights unchanged, all 1,253 coast
chunks / 2,757,887 instances retained, final origin and renderer/query state restore.
No full-campaign source mutation or fresh generation is claimed: that event/rebuild
matrix is currently covered only by the real-compositor fixture.

Evidence: `godot-prototype/evidence/terrain3d/m0c-contact-lifecycle.json` and
`m0c-campaign-contact-lifecycle.json`, plus final `campaign-origin-audit.json`.
Immutable run `.runtime/terrain3d/campaign-audits/run-1796231975-394268-166835619`.
Full report SHA-256/archive path is in the lifecycle evidence. Reproduce the full
support audit with `--contact-lifecycle` and existing no-save/input-lock flags.

## Requested asynchronous certified restage, 2 December

`terrain_campaign_contact_restage.gd` now builds a fresh cooperative actor job from
the current source census, binds existing ground ownership, captures new all-cell
native raster proof, prepares Roma source-policy floor/low supports and original
foundation/wall meshes, and atomically adopts the new actors/contact generation.
It operates only in the inactive private compositor against an already-current
prepared boundary renderer. Old queries stay unavailable and actors hidden until
successful adoption. Source/native/frame changes cancel pending work. A GPU probe
always drains/restores before cleanup; normal teardown refuses while busy.

Full campaign `campaign-contact-restage.log`: **279 checks passed**, exit 0,
zero script/shader/renderer errors (existing image-import warnings remain).
The first job is cancelled during capture: raster restoration succeeds, teardown
is blocked while busy, phase becomes `cancelled`, no actor/query publication.
The second job successfully adopts a different actor snapshot and **contact
generation 2**, with ready queries only after adoption. It independently certifies
**36,864 heights / 18,432 normals / 9,216 cells**, maximum errors
**0.000068188 m / 0.031673 degrees**. All 121 floor origins and both original support
meshes pass the 1 mm check. New composition image inspected. Existing camera/crop/
coast proofs pass; final queries, supports/floors, private visibility, camera,
native state and origin restore. All 35 site heights unchanged (0 m error),
all 1,253 coast chunks / 2,757,887 instances preserved. Existing lifecycle
regression still passes **81 GPU checks**.

Successful actor job: **422 steps / 1,287 validations / 56 readback batches / 332
CPU-source buffers**. Maximum step **78.572 ms**, 240 soft 2 ms-budget overruns,
maximum readback callback **34.667 ms**. Cancelled job maximum step **200.998 ms**.
These measurements explicitly leave production performance acceptance open.
No raster proof reuse or live scheduling is authorized by this result.

Evidence: `godot-prototype/evidence/terrain3d/m0c-campaign-contact-restage.json`,
final `campaign-origin-audit.json`, and full-report SHA-256 archive recorded there.
Immutable run `.runtime/terrain3d/campaign-audits/run-1796233156-456060-134359208`,
under `focus-window-48/cancelled-restage` and `fresh-restage`. Fresh directory
contains `triangle-certificate.json` and `fresh-grounded-composed.png`.
Reproduce the full lifecycle command with `--contact-restage` added.
No source assets, native bundle or saves changed; no region live.

## Coalesced notification requests, 2 December

`terrain_campaign_contact_requests.gd` now connects opt-in private compositor
notifications and poll-detected contact staleness to the certified restage worker.
Queued bursts retain only the latest input request. New events cancel running work,
wait for native probe restoration, then start the latest snapshot. Stale boundaries
block with `boundary_required` and no spin; failed preparations wait for a new
event. Stop/discard cancels pending work and requires it to drain before teardown.
A new event emitted by the specification factory also remains queued.

Controlled asynchronous scheduler: **13 checks passed**, exit 0, including source
version changes, factory-side events, failure, stop and capture drain. The headless
Windows certificate-store diagnostic is unrelated to local scheduling. Actual
compositor lifecycle fixture: **83 GPU checks passed**, including automatic queuing
from a poll-detected visibility change and refusing a stale boundary.

Full campaign `campaign-contact-requests.log`: **283 checks passed**, exit 0, no
script/shader/renderer errors (existing import warnings remain). Six compositor
notifications produce exactly two attempts: **request 3** drains/cancels during GPU
capture without publishing; **request 6** alone succeeds, with fresh actors, dense
native proof, all 121 floors/foundation/wall supports and **contact generation 2**.
There are no intermediate attempts. Final loop is ready, with no pending/running
request. These are notifications on frozen source producers, not actual campaign
source/terrain/frame mutations or production scheduling acceptance.

Latest actor job: **410 steps**, maximum **84.408 ms**, 256 soft 2 ms-budget
overruns. Cancelled request 3 maximum **190.462 ms**. Performance gates remain open.
All prior native/camera/crop/coast proofs and final query/geometry/visibility/origin
restoration pass. All 35 site heights unchanged (0 m error), all 1,253 coast chunks /
2,757,887 instances preserved. Source assets, native bundles and saves unchanged;
no region live.

Evidence: `godot-prototype/evidence/terrain3d/m0c-contact-requests.json`,
`m0c-contact-lifecycle.json`, `m0c-campaign-contact-requests.json` and final
`campaign-origin-audit.json`. Full-report SHA-256 archive path is in request evidence.
Immutable run `.runtime/terrain3d/campaign-audits/run-1796234453-501096-160548723`,
under `focus-window-48/contact-requests`; exact per-request proof paths are recorded.
Reproduce the full restaging audit with `--contact-requests` added.

## Actual same-frame boundary regeneration, 2 December

`terrain_campaign_boundary_restage.gd` drains contact work, retires queries, builds
a fresh source/native ring and source-compatible native shader, awaits a guarded
commit checkpoint and replaces the stable stage facade. It generates from the
native base shader, avoiding nested old clips. The original complete material
rollback baseline remains attached to the facade; replaced roots and surface
watches retire. Contact queries require fresh certification after regeneration.
Changed origins are explicitly refused until whole-viewport native/frame restaging
exists. Boundary construction itself is synchronous bounded work, not accepted
frame-budget scheduling.

Full `campaign-boundary-regeneration.log`: **283 checks passed**, exit 0, no
script/shader/renderer errors (existing image-import warnings remain). This is a
separate accepted run from the earlier 283-check coalescing test. It exercises:

- Actual runtime source mesh replacement, copying positions with +10 mm Y.
  The old surface/contacts invalidate; one prepared boundary is cancelled and
  blocks teardown until drained. Fresh boundary ownership captures the new mesh;
  the original-source query domain measures **0.009999835826 m** displacement.
- Reconnected source-notification loop completes one fresh actor/contact rebuild,
  retaining all 121 floors, foundation boxes and landscape wall supports.
- Actual in-memory native edit raises vertex **(384,0,0) m** by **25 cm**. Fresh
  boundary and native GPU proof pass all **36,864 heights / 18,432 normals / 9,216
  cells**, maximum errors **0.000068188 m / 0.031673 degrees**, native epoch 3.
- Exact original source mesh identity and native height restore, a fresh original
  boundary reaches epoch 5 and fresh certified contacts adopt **generation 3**.
  Final native/query/support/visibility/camera/origin restoration passes.

All 35 site heights remain unchanged (0 m error), all 1,253 coast chunks /
2,757,887 instances retained. Bundle SHA-256 remains
`6e663037d235c438a04371678f1cf0970b27104ed4ac5fba94ca1326e7129a92`, all **9**
region-file hashes match. No source/native assets or saves written; no region live.
Existing lifecycle regression passes **83 GPU checks**. Two origin guard checks
refuse a changed frame before material/native preparation; the headless Windows
certificate-store diagnostic is unrelated. No whole-viewport rebase is accepted.

Evidence: `godot-prototype/evidence/terrain3d/m0c-campaign-boundary-regeneration.json`,
`m0c-boundary-restage-guards.json`, final `campaign-origin-audit.json` and recorded
full-report SHA-256 archive. Immutable run
`.runtime/terrain3d/campaign-audits/run-1796235891-589364-132420697`, under
`focus-window-48/source-replacement-contacts`, `native-height-edit` and
`restored-contacts`. Reproduce the full lifecycle audit with `--boundary-restage`
instead of the contact-restage/request flags. Earlier request-coalescing evidence
is independent and not repeated by this mutation run.

## Automatic parent/contact regeneration, verified 3 December

The completed 2 December `campaign-automatic-boundary-final.log` passes **281
checks**, exit 0, no script/shader/renderer errors (existing image-import warnings
remain). Saved artifacts and full-report/archive hashes were checked after server
recovery; no completed work was repeated. The request specification can provide a
stable boundary facade and current source selector. Stale boundaries automatically
regenerate without stopping or waiting on their owning queue. The specification
is reread after commit, so contact work receives the new surface. New events cancel
either stage, drain before retrying, and preserve the latest pending request.

Actual mutation sequence through one saved loop:

| Request | Boundary result | Contact result |
| --- | --- | --- |
| 1, +10 mm source mesh | Superseded by +20 mm mesh; cancelled | Never started |
| 2, +20 mm source mesh | Ready | Cancelled by native +25 cm edit during capture |
| 3, newest source/native inputs | Regenerated | Certified and published |
| 4, original inputs restored | Regenerated | Certified and published |

The edited source query shift is **0.019998693500 m**. Original source mesh identity
and native height restore exactly. Final contact generation is **3**, queue ready,
four attempts/four parent attempts, no pending/running work. All existing native,
camera, 121-floor/foundation/wall/crop and final renderer/query/visibility/origin
checks pass. All 35 site heights unchanged (0 m), 1,253 coast chunks / 2,757,887
instances preserved. Bundle hash remains
`6e663037d235c438a04371678f1cf0970b27104ed4ac5fba94ca1326e7129a92`, all nine region
file hashes match. No source/native asset or save writes; no region live.

Supporting tests: **22** controlled async request checks, **83** real-compositor GPU
lifecycle checks, **2** changed-origin guards. Source producers are otherwise frozen
in the full audit. Continuous animation, published scheduling, whole-viewport
rebasing and performance acceptance remain open. Actor maximum steps are
**75.015 / 73.696 / 109.366 ms** for requests 2/3/4; boundary geometry construction
is still synchronous. No accepted frame budget follows from correctness results.

The initial automatic run failed an audit-only mesh-256 provider expectation:
the expected provider was reassigned even though that case did not replace its
boundary. The final run updates that expectation only when surface identity
actually changes. No readiness thresholds were relaxed. Initial fixture lambda
formatting errors and interrupted restart output are not accepted evidence.

Evidence: `godot-prototype/evidence/terrain3d/m0c-campaign-automatic-boundary.json`,
final `campaign-origin-audit.json` and recorded SHA-256 archive. Immutable run
`.runtime/terrain3d/campaign-audits/run-1796245338-733500-132374892`, under
`focus-window-48/automatic-boundary`. Reproduce the full lifecycle GPU command
with `--automatic-boundary` instead of the explicit restage/request flags. Earlier
283-check runs cover different independent cases and retain their own archives.

## 3 December: measured shader identity reuse

Matched full GPU runs both pass 281 checks, exit 0; the after run has zero
script/shader/renderer errors. Nine focused cache guards pass. Exact source
identity/path/code/review/dependency hashes and converted-code/cancellation checks
remain required on reuse. Only repeated deterministic shader reconstruction is
skipped after discovery; geometry proofs are still fresh.

For requests 2/3/4, maximum repeated shader review changes from
66.717/67.093/64.211 ms to 9.583/9.609/9.695 ms; total review changes from
477.715/470.183/458.455 ms to 165.691/166.989/163.917 ms.
Overall actor step maxima **regress** from 77.283/86.698/72.832 ms to
192.862/171.390/183.699 ms. Discovery needs finer profiling; the restored request
also records a 181.421 ms MultiMesh allocation. These measurements do not accept a
frame budget or establish the cause of all stalls. Boundary construction remains
634-779 ms, source extension 133-147 ms, shader/stage preparation 648-692 ms.

Evidence: `m0c-rebuild-profile-before.json`, `m0c-shader-identity-cache.json`,
`m0c-rebuild-performance.json`; full before/after records and archived report
hashes are retained there. After immutable run:
`.runtime/terrain3d/campaign-audits/run-1796315459-347604-146285710`.
All nine region hashes and the immutable bundle hash match. No live adoption.

## Remaining work

Instrument discovery shader resolution and isolate the MultiMesh allocation
stall; budget synchronous boundary construction and actor work spikes, then
exercise continuous source processing. Establish geometry-only invalidation before
cosmetic/animated uniform changes can avoid rebuilds, preserving strict source and
frame checks. Keep boundary/native shader and uniform ownership coherent through
replacement. Whole-viewport origin changes remain blocked pending native/frame
restage. Published integration, moving-focus/streaming, live consumers and visual
acceptance remain open; automatic same-frame parent/contact regeneration and
supersession/restoration now pass.
The old surface API's measured 151 mm discrepancy must not enter live contacts.
Continue collar-to-blend/outer-edge geometry/coverage and material checks.
Choose a supported zoom/LOD policy with bounded performance
evidence before adopting higher resolution. Measure actual separate-mesh outer
edge coverage, including exact-edge roundoff, and natural/political/road/crop/coast
material response. Validate geometric-normal continuity,
classified footprints/contacts and lifecycle behavior before adoption. Retain the current default
mesh setting until a measured geometry budget and supported-zoom policy exist.
Full pilot coverage, water/harbor contact, application/save/streaming/performance
and visual/publication gates remain open. No region is live; canonical inputs,
immutable native bundles and user saves are unchanged.
