> Current status, 29 December: this is a historical donor-build record. The actual original POC Sicily integration is now implemented in commit 8c4b7cab; user approval remains open. See [the current checkpoint](RESUME.md) and [POC review evidence](POC-SICILY-REVIEW.md).

# Sicily coast, contacts and review evidence - 28 December 2026

**Scope correction:** the user requires editing the original POC launched by
`.\godot-prototype\run.ps1 -View etna` in place. The work recorded below was
performed in the separate continuous build and does not complete that request.
Its implementation/ready-for-review statements are historical for that build
only. Sicily's original-POC integration remains unfinished and unapproved.
Continue from [the corrected target](POC-IN-PLACE-MIGRATION.md); retain the
immutable data, captures and receipt as donor-build evidence.

Continuation of [the first Sicily quality pass](SICILY-QUALITY-PASS-2026-12-28.md).
**Sicily is implemented in the continuous build and ready for user review.**
Italy / Latium follows. Technical verification and final image inspection are
complete; user visual approval stays open. The continuous destination remains `.\Open-Continuous-Campaign.cmd` and
the original reference remains `.\godot-prototype\run.ps1 -View etna`.

[Open the final comparison and settlement gallery](../../godot-prototype/evidence/terrain3d/sicily-coast-2026-12-28/final_v1/review.html).
Launch the same game at the original Etna preset with
`.\Open-Continuous-Campaign.cmd --view=etna`, or use `--view=catana` for its city
preset. Normal production Etna boot is verified; first loading on the test
machine takes about 100 s overall, including 70.7 s under the native loading
cover. F11 enters fullscreen; Escape returns to the previous window mode.

## Source-preserving coastal derivative

`data/terrain3d/sicily-native/island-coast-v2/` contains 69 native regions:
12 graded 100 m parent, 49 sparse 25 m shore, four accepted 8 m Taormina detail
and four 25 m Etna landmark regions. Native units remain metres. The original
source manifests and accepted terrain files are untouched; this is a new revision.

The builder uses the authorized local GSHHG archive with its original hash,
the same original 18 m simplification, rounded float32 coastline projection and
shore classification catalog. All 14,887 segments match the original catalog;
61 closed rings, including nearby islands, are retained. Inland relief remains
the existing original-height presentation. Low sandy shores grade gently, while
source rocky shores retain rock toes and native cliff relief/materials. The
submerged shelf is authored to -80 m; it is not measured bathymetry. The finer
grid interpolates existing relief; it is not newly measured 25 m elevation data.

Coastal tile edges blend over 200 m to the actual revised parent. Only the outer
500 m Taormina / 1,000 m Etna transition bands receive the parent difference;
3,694,084 Taormina and 891,136 Etna protected core height pixels and all their
control bytes remain exact. The accepted source scenes remain sealed.

`sicily_coastal_map.gd` is an internal source scene for the existing continuous
owner. It retains coastal source images on the CPU and supplies the same shared
fine Terrain3D with at most four resident GPU regions. There is no second full
island GPU terrain, new launcher or original-renderer fallback. Source-derived
sandy/rocky ocean response covers the island; coastal ocean vertices use 4 m
spacing. Both near coast water and the parent ocean register with the original
native animation/static and water-LOD controls.

## Original features and identities

All 15 Sicily presentation records retain canonical ID, name, coordinates and
approval status: two approved sites (Catana and Akragas), 13 unapproved research
towns. The original generic layouts and detailed Catana geometry remain. Research
town labels retain their R marker and eligibility, using native projection.
Approved labels use source physical sizing; distant names no longer dominate
Etna. Picking uses the actual native label projection and original selection/UI.
Interactive camera height follows the same visible native terrain authority;
matched camera diagnostics retain the exact original absolute reference camera.

The contact adapter rebuilds original town footprints when the resident fine
surface changes. Four-corner land/grade checks and foundation supports use the
shared native query surface. Catana's 363 original house/roof pairs retain their
XZ layouts and paired roofs; 364 supports include its existing central monument.
Its three original street routes become 156 terrain-following segments. No new
road routes, settlement identities, construction systems or save state are added.

None of the 15 Sicily records has configured construction, farm sockets or harbor
sockets in the original building model. Those functional systems apply to the
six original configured Italian settlements. Sicily retains its original
unconfigured construction state; a fabricated port/building system is not a
migration requirement. Existing coast/approach geometry and source town proxies
are the applicable Sicily contacts. Source rivers remain the original features.

Warm crossing exposed a pre-existing routing defect: the retained Sicily bounding
rectangle also contains the opposite Strait coast. The native owner now applies
the original Sicily island mask to both cold starts and warm overlap travel.
The base reference selector remains untouched. This correction must pass the
final persistent-camera/world GPU travel test before regional completion.

## Completed verification and retained diagnostics

| Verification | Result | Evidence under `godot-prototype/evidence/terrain3d/` |
| --- | --- | --- |
| Native import and cold reopen | 2,622 checks; all 69 regions; maximum import error 1.14e-13 m | New native root manifest, `.runtime/terrain3d/sicily-island-coast-v2/{import,cold}.log` |
| Independent source coast oracle | 3,906 checks; all 61 islands/rings have actual native land; zero clear-shore side errors | `sicily-island-coast-source/2026-12-28T12-38-16/validation.json` |
| Parent/fine coast tile edges | 49 checks, 6,272 probes; maximum 0.0001221 m error | `sicily-coast-seams/` |
| Strait source-side routing | 25 checks, both prior-region directions; original selector negative control reproduces defect | `sicily-routing/` |
| Initial geometry GPU views | Eight matched views completed, exit 0; all eight inspected | `sicily-coast-2026-12-28/geometry_v1/native-ground/` |
| Contact smoke | Exit 0; 747 Catana parts retained, 364 foundations, 156 street segments | `sicily-coast-2026-12-28/contacts_smoke_v1/native-ground/` |
| Final continuous Sicily feature/contact/travel run | **249 GPU checks pass**, exit 0; all 15 towns, native picking/modal guards, 16 orbit poses, water controls, unchanged model and isolated save roundtrip; corrected Strait travel and retained Sicily revisit | `sicily-review/2026-12-28T13-02-54/validation.json` |
| Continuous Sicily UI/window regression | **87 GPU checks pass**, exit 0; original navigation/tabs/panels/search/modal focus, resize/chrome and F11/Escape fullscreen restoration; native ownership retained | `sicily-ui/2026-12-28T15-49-06/validation.json` |
| Additional coast/island/strategic GPU witnesses | **40 checks pass**, exit 0; Egadi islands, southeast cape, north/south coast, distant view and native political mode; disabling new coastal ground changes **2,681,349 bytes** with all ocean hidden | `sicily-perimeter/2026-12-28T15-50-02/validation.json` |
| Final shared-fine travel regression | **58 checks pass**, exit 0; zero source error / renderer switches, minimum 7,156 visible instances, four-tile maximum, six publications, persistent fine terrain/camera/world through Strait/Sicily/Etna/return | `shared-fine-stream/2026-12-28T15-57-29/validation.json` |
| Actual normal production boot | **10 checks pass**, exit 0; real continuous boot scene, original Etna preset, native loading screen and window controls, shared surface, reference renderer hidden | `sicily-launch/2026-12-28T16-01-12/validation.json` |
| Final matched/source/evidence audit | **447 checks pass**, eight ready views, zero eye/FOV conversion error, maximum basis error 1.7763568394002505e-15 | `sicily-coast-2026-12-28/final_v1/capture-audit.json` |
| Final immutable receipt | **342 SHA-256 bindings**; source/archive/native files, code, images, reports, positive/failed consoles and historical first-pass bindings | `sicily-coast-2026-12-28/final_v1/receipt.json` |

The independent source oracle records five side ambiguities within a 25 m cell
diagonal of another source shore. It does not certify exact sign at subgrid
outlines. The old parent negative control has 786 clear-shore side errors.
The first oracle's Godot float32 long-ray polygon test misclassified some sides;
the passing revision uses independent float64 winding-number edges. That failed
record is retained and is not counted as a successful check.

V1 coastal regions were too small: indices exceeded Terrain3D's [-16,15] range.
Its partial native import is retained diagnostic data. V2 uses 1,024-pixel
coastal regions and cold reopens every expected tile. The initial v1 importer
also lacked a camera; those engine errors are not part of a passing run.

Review-v1 stopped on a validator assumption that unapproved records have `key`
fields. Existing IDs were always intact; the test now uses original names only
for evidence filenames. Review-v2 then exposed the actual warm Strait routing
defect after all 15 town contact checks passed. Keep both runs as diagnostics;
do not count a partial or failing report as regional success.

The final review-v3 rerun passes all 249 checks after the Strait correction.
Placed-house corner errors are at most 0.091 m; Catana's maximum is 0.013 m and
its road-vertex error is 0.015 m. Steep/water footprints remain rejected: this
preserves source layouts rather than inventing replacement coordinates. The
maximum contact rebuild is 276.6 ms on a terrain publication event. The 120-frame
samples at 1600x900 on RTX 3060 D3D12 are: Catana close median 28.531 ms / p95
33.069 ms; regional median 20.033 ms / p95 25.637 ms. Loading/publication work is
separate from these steady samples; no 60 FPS guarantee is made. Source caches
retain two regions and a warm Sicily revisit, with one persistent camera/world
and fine terrain, and no reference rendering or state mutation. This successful
run has no new engine/script/shader errors or leaked resources at shutdown.

The perimeter record named `whole-sicily` is a 110 km distant Sicily view; the
entire island does not fit inside that frame. It exercises the existing distant
terrain and political/water LOD, not close terrain quality at every island pixel.
Near island/cape views and source-ring verification provide separate coverage.

GPU evidence runners isolate child-process APPDATA/LOCALAPPDATA to workspace
`.runtime/gd`, preserving user saves and enabling shader caching in the sandbox.
The first Catana coast smoke had shader-cache write errors under original AppData;
it remains diagnostic. Later geometry/contact runs have only the known sandbox
root-certificate startup error and existing source-image export warnings. Final
acceptance requires complete console logs without other engine/script/shader or
resource-leak errors.

The prior first-pass receipt remains historical: its 149 bindings still verify
using the exact archived owner/stream sources in
`sicily-quality-2026-12-28/v1/published-substep-source/`. Do not rewrite that receipt
to point at this later implementation. Its standalone verifier targets the old
checkout and therefore needs those archived source substitutions for historical
verification; the new coast receipt binds this final revision separately.

## Review handoff and limits

All eight final matched images have been inspected, alongside the island/cape,
native political, actual-boot and UI/window witnesses. The original/reference
images remain in the earlier quality evidence. No repeated pale rock rows are
present in the inspected inland view; source woodland/shadows, graded native
shores and protected Etna/Taormina treatment remain. PBR/color preferences and
visual acceptance belong to the user's review, independently of the checks.

Sicily's Implemented column is checked in the regional tracker; its Approved
column remains unchecked. No other whole-region implementation or approval is
checked. Global campaign registry/cutover remains false; this implementation
runs in the actual continuous native owner rather than a standalone scene.
Original coordinates/statuses, source assets and user saves are not rewritten.

The authored shelf and 25 m interpolation are not new measured survey data.
Five subgrid side ambiguities remain recorded. Distant views retain the existing
coarser terrain and flat-water LOD, and native PBR colors differ from the POC.
Cold loading and publication contact rebuilds remain measurable costs; steady
frame samples do not guarantee 60 FPS. These are explicit review limits rather
than claims of exact visual equality at every position or zoom.

Verify the final immutable bindings from repository root:

`node godot-prototype/tools/campaign-sicily-coast-review.mjs --verify`

The final receipt reports check counts **3906 / 49 / 25 / 249 / 87 / 40 / 58 /
10 / 447**. Positive consoles are archived under `final_v1/logs/`; failed
pre-fix runs remain under diagnostics and their original evidence paths. No
completed report or original derivative was regenerated. All Godot test
processes completed. No commit or push was performed.

Next: the user reviews Sicily. Keep approval open until explicit acceptance;
address any Sicily corrections before proceeding to Roma -> Ostia -> Aricia.
