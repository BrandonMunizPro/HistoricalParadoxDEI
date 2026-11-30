# Resume Terrain3D migration here

## Active objective

Migrate the existing campaign, all settlements and current features to the
accepted Terrain3D visual direction, region by region. Begin with the shared
foundation, then the Roma–Ostia–Aricia corridor. The user explicitly requires a
shared terrain elevation authority, regional manifests, preservation of all menus
and implemented features, and a checkpoint after every milestone.

17 November steering: finish this migration first. A later Roman-chain art pass
will use the user's forthcoming details and target less low-poly, more AAA-looking
visuals. Blender reference and deferred scope: [DEFERRED-ROMAN-ART.md](DEFERRED-ROMAN-ART.md).
Do not start that art redesign during the active migration.

## Current checkpoint

**30 November: migration paused for the user's requested commit/push backup.**
No further migration implementation is authorized during this backup step.
Backup validation: TypeScript typecheck passed; **40 test files / 555 tests
passed**; `npm run build` and its postbuild smoke completed successfully.
`npm run validate` stopped at full-repository ESLint: **74 errors**, including
documentation scripts, vendor JavaScript and unrelated source/tests. This backup
does not certify a clean full validation run. Changes are being committed and
pushed in separate dependency/art/runtime/documentation/evidence batches.
Ignored `.runtime/` caches/private candidates and local saves remain local under
the existing repository policy; the source, versioned assets and checkpoint
documentation are what these commits preserve remotely.
Corrected real ground/ocean audit completed **139 GPU checks, failed 2**:
both ocean surfaces' source clock/patch-center equality checks became stale after
the added ground-render frames. Do not call this a passing campaign audit.
Private ground metadata records **14 unique legacy roots / 1 derived shader
variant / explicit 1,024 m native rectangle**, source shader preserved. All other
checks passed, but that does not establish accepted visual/feature parity.
Evidence `campaign-origin-audit.json`, log
`.runtime/terrain3d/ground-ocean-guard-campaign-v2.log`. The renderer also emitted
timestamp-query-capacity errors; investigate separately before final acceptance.
Next migration action after backup: reconcile the staged ocean uniforms with the
current source after awaited rendering, rerun the combined audit and inspect its
private render. Far overlays, shores/rivers/harbors, full pilot, feature/save,
streaming/performance and atomic cutover remain open. No region live, normal
startup legacy, user saves untouched. Preserve the immutable guard archive.

**25 November in-progress ground audit correction.**
First real ground/ocean guard run rejected duplicate roots: `resident.context`
is the same node as `context_node`. Private diagnostic root census now deduplicates
by node identity before actor staging, preserving both explicit context/regional
coverage and remaining residents. First process is restoring/closing; next run
must use corrected script and a new log, not claim the rejected run passed.
Separate full-ground shader/ownership fixture **24 GPU checks passed**; exact
extracted construction body equals the immutable archived source after only
parameter rename (**6,378 characters**). Native-only, legacy-only and combined
pixel ownership proof remains valid. Next rerun the actual campaign with
`--use-guard-bundle --include-ocean --include-ground`, inspect private render and
record real root counts. No native publication, user saves or live-region claim.

**25 November in progress: real campaign ground bridging with explicit ownership.**
Moved the existing normal campaign terrain shader decoration unchanged into
`terrain_campaign_ground_shader.gd`; legacy startup uses that same pure builder.
Private material review accepts only exact base/derived code with 39 pinned
source/config/include files. Latest viewport regression **84 GPU passed** after
the extraction. The actual campaign audit now has diagnostic `--include-ground`:
copies context/regional/resident ground into the private native viewport and
applies one explicit 1,024 m ownership rectangle to both backends. Source ground
is retained outside the rectangle; ocean/crops remain part of the diagnostic.
Run `.runtime/terrain3d/ground-ocean-guard-campaign.log`, session 67870 is pending.
Do not claim success before inspecting it. The running script predates only
material-dedup hardening and report `privateGroundOwnership` metadata; rerun final
script after reviewing the first result. This still omits far regional overlays,
shore/river/harbor parity and production mask/publication integration. No region
live; normal startup legacy; user saves untouched.

**25 November latest: complementary native/legacy ground clipping verified.**
New private `terrain_ground_ownership.gd` uses one copied binary image and explicit
metre rectangle for CPU/native/legacy ownership, including interior holes and
half-open boundaries. Patches the actual generated Terrain3D world-coordinate
fragment and legacy kilometre `world_pos` fragment using complementary tests.
Fixture **20 GPU checks passed**. Native-only, legacy-only and combined 256x256
renders each match all **65,536 pixels**, establishing no hidden overlap or gap
in this fixture. Log `.runtime/terrain3d/ground-ownership-isolated.log`, evidence
`m0c-ground-ownership.json` and `ground-ownership.png`.
This uses synthetic legacy ground with the actual native shader; real campaign
ground bridging, region coverage-mask acceptance, physical/visual seams and
production ownership are still open. No compositor cutover integration yet.
Next preserve/review the actual derived campaign ground shader and stage legacy
ground outside native ownership in the same private view; preserve all overlays.
Full pilot/contact/features/save/streaming/performance gates stay open. No live
region, normal startup legacy, user saves untouched.

**25 November latest: actual derived ocean stages with nine-region campaign bundle.**
Actual opt-in guard/ocean audit **106 GPU checks passed**, process exit 0, log
`.runtime/terrain3d/ocean-guard-campaign-v3.log`. The private stage includes
**399 actors / 33,045 instances**, real background/patch ocean with independent
converted materials retaining live FFT/history textures, regional land/ocean
and fixed coast baseline bindings, original clock/patch coordinates, and the
existing classified farm/district plus **1,066** native crop transforms. All
35 legacy anchor heights unchanged; stage discarded and monotonic origin
restored. Original campaign renderer retained throughout; contacts unaccepted.
Read [OCEAN-COORDINATE-ADAPTER.md](OCEAN-COORDINATE-ADAPTER.md).
Final regressions: paired/variant ocean **32 GPU**, viewport **84 GPU**, shader
worker **23 GPU**, material **132 headless**, migration gates **48 headless**.
No script/shader/renderer errors in final logs; existing image-export warnings
remain. Gate validator explicitly reports the real pilot valid but ineligible.
Next implement geographic ground ownership, keeping the legacy world outside
the native area and all water/coast/river overlays. Full pilot, contact/feature,
save/streaming/performance and visual acceptance remain open. No region live,
normal startup legacy, user saves untouched. Guard input archives remain intact.

**25 November in progress: actual campaign regional ocean review.**
The first two opt-in ocean campaign audits rejected an unreviewed anonymous
shader: actual campaign sea is modified by Balkan, Anatolian and eastern
geographic mask decorators, not just a duplicated stock ocean shader. Preserved
those exact existing transformation blocks in shared `decorate_water` functions
in their three original modules. New `terrain_ocean_shader_review.gd` reproduces
only valid ordered variants, with source/config/include fingerprints; arbitrary
anonymous code and changed dependencies reject. Adapter preserves all existing
regional masks rather than dropping the runtime changes. Final paired/variant
fixture **32 GPU checks passed**, no shader errors in
`.runtime/terrain3d/ocean-regional-variants-final.log`; six valid shader variants
compiled. Earlier exploratory variant run emitted errors for invalid eastern
without Anatolian helpers and is not passing renderer evidence.
Actual guard/ocean campaign audit v3 is now running after the extraction/review
fix, `.runtime/terrain3d/ocean-guard-campaign-v3.log`, process session 90984.
Inspect before claiming actual integration passed. Next verify actual source
FFT/coast bindings and canonical derived source, then geographic ground ownership.
No production group expansion, native publication, user saves or live regions.

**25 November in progress: ocean coordinate adapter before geographic ownership.**
Reviewed actual `ocean/ocean_surface.gdshader` and its full include chain. Private
actor conversion preserves kilometre geographic masks/FFT phase/patch uniforms,
converts world vertex input/output and camera ray origin, and retains source FFT
textures. Paired GPU fixture **23 checks passed** across background/displaced
patch, natural/political mode and two clocks using deterministic synthetic FFT
textures/masks. Maximum channel error 1/255; maximum mean error 0.00000932735.
Final reviewed-shader viewport regression **84 GPU checks passed**.
Actual campaign `--use-guard-bundle --include-ocean` audit is running under
`.runtime/terrain3d/ocean-guard-campaign.log`; inspect before claiming completion.
The current running process predates the audit correction from nonexistent
`baseline_coast_segments` to the four actual `coast_baseline_*` texture keys;
rerun that corrected audit for meaningful baseline identity checks.
Ocean is diagnostic opt-in only; production actor groups are unchanged. Next
verify actual source FFT/coast texture bindings and then geographic ground
ownership. No coastline/harbor acceptance or native publication/save writes.

**25 November latest: coherent surface/bundle publication handoff verified.**
Compositor pins the staged native surface authority revision. Height/control edits
invalidate readiness, actor updates and picking; restoring pixels cannot revive
the previous revision. Restaging is required. Private bundle identity is checked
at publication entry and again inside the authority's atomic renderer callback,
without per-frame file hashing. Changed candidates retain the original renderer
and authority revision; rollback remains available for stale active diagnostics.
Viewport fixture **83 GPU checks passed**, zero failures, log
`.runtime/terrain3d/handoff-viewport.log`, evidence `m0c-viewport.json`.
This is rejection/restaging behavior, not live native terrain editing support.
Next implement geographic legacy/native ground render ownership and preserve
water/shore overlays. Full pilot/contacts/features/save/streaming/performance
gates remain open. No region live; startup legacy and user saves untouched.

**25 November latest: verified nine-region bundle mounted privately in the campaign.**
New `terrain_candidate_bundle.gd` checks descriptor/source/archive/coordinate and
native asset identities before detached view configuration. The compositor can
stage that exact bundle using `candidateBundlePath` / `candidateBundleSha256`.
Wrong hashes, unsupported paths, active reconfiguration and in-memory binding
edits reject. Final loader/isolation fixture **17 GPU checks passed**. Native
public resize before initialization caused an initial crash; corrected setup
does not resize and uses only pre-initialization directory configuration. Private
material/asset managers preserve a concurrently open stock preview and its data.
Read [CANDIDATE-BUNDLE-MOUNT.md](CANDIDATE-BUNDLE-MOUNT.md).

Actual campaign `--use-guard-bundle` run **75 GPU checks passed** on the nine-region
candidate: current **397 actors / 33,045 instances**, authored farm/district,
**1,066** exact native crop transforms/contacts, owner release, all legacy anchor
heights unchanged, original renderer retained, stage discarded and origin restored.
Log `.runtime/terrain3d/guard-bundle-campaign-stage.log`; canonical evidence
`campaign-origin-audit.json`. This run predates only subsequent material/asset
isolation hardening, separately verified by the 17-check fixture. Source surface
correction regressions now also passed final preview **20**, viewport **74** and
actual stock campaign **74** after control-hole invalidation hook.
Next coherent contact/resource handoff and geographic legacy/native render
ownership; nine-region local coverage does not cover the full pilot or replace
the remaining campaign terrain. Water/harbors, owner acceptance, performance,
native feature/save/streaming and cutover gates remain open. No region live,
normal startup legacy, user saves untouched. Keep old immutable data/evidence;
do not regenerate planning templates or overwrite accepted source assets.

**25 November latest: nine-tile resume/cold bundle verified; native sampler corrected.**
Guard v2 resume verified/reused its two completed tiles and generated seven more:
**9 tiles / 589,824 shared-source samples / 2,304 individual cold comparisons /
0 m error**. Combined private bundle finalized at
`.runtime/terrain3d/region-candidates/roma-guard-v2/bundle-v1`, with archived exact
generation inputs and immutable asset hashes. Combined **2,304 vertex + 288
boundary comparisons** passed; interpolation maximum error **0.000006179325283 m**.
Read [ROMA-GUARD-CANDIDATE.md](ROMA-GUARD-CANDIDATE.md).

Boundary investigation found a real API error: raw `get_height` differs from
surface interpolation by up to **1.54023233418005 m** in the diagnostic. Provider
now uses `get_surface_height` (including holes), validates requested normals,
and preview authority listens for control-map hole changes. Dedicated analytic
fixture **25 GPU checks passed**, maximum error **0.000003051944077 m**; regressions
foundation **1,277**, placement **36**, native foliage **29**, actual private
campaign/crop audit **74** passed after height correction. See
[NATIVE-SURFACE-SAMPLING.md](NATIVE-SURFACE-SAMPLING.md). Earlier raw-pixel contact
evidence is historical. Final preview/viewport/campaign runs after the additional
control-map hook are running under `.runtime/terrain3d/surface-final-*.log`.
Do not claim those passed before inspection. Guard bundle inputs predate these
sampler code changes and remain archived unchanged; do not overwrite or resume
generation against changed source signatures. Next mount the verified candidate
bundle in an inactive native view, preserving source bindings and control/hole
invalidation. Full pilot/visual seams/water/harbors/owners/performance/native
feature/save/streaming and atomic publication gates stay open. No region live,
normal startup remains legacy, user saves untouched.

**25 November guard import update: v2 initial two tiles passed; resume to nine running.**
v2 source signature `092832bbf9faac7df2dbaa9ab5a5104d6ea68afe6b80e0f76e7d9e1d94640d1b`.
Tiles **(0,0), (-1,0)** each passed **65,536 shared-source samples / 256 cold
comparisons / 0 m maximum error**, source unchanged. Their immutable completion
records/assets remain under `.runtime/terrain3d/region-candidates/roma-guard-v2`.
Resume launched with `--resume --limit=9 --tag=roma-guard-v2`; log
`.runtime/terrain3d/roma-guard-v2-resume-nine.log`. It must verify source signature
compatibility and skip the two completed tiles before producing seven more.
Next cold-load the combined nine-region set and validate sampler behavior across
shared boundaries; individual tile reloads do not establish seam/streaming parity.
No full pilot import or native activation; no saves or versioned assets modified.

**25 November latest: derived classifier integrated; bounded guard import in progress.**
Actual derived-classifier origin/environment/native-crop audit **74 GPU checks
passed**, retaining all 1,066 authored transforms and owner cleanup. Source coastal
policy/index fingerprints passed handoff revalidation. Log
`.runtime/terrain3d/derived-classified-native-crops.log`.
New bounded guard importer writes at most nine independent 2,048 m regions at 8 m
spacing, each sampled through the frozen shared derived source, saved privately,
cold-loaded and compared at 256 vertices. Completion atomically renames its own
staging directory; completed per-tile records/assets never overwrite. Resume
requires exact source signature and verifies existing asset hashes/proofs.

First two-tile v1 GPU run passed: **131,072 source samples / 512 cold comparisons /
0 m error**, source unchanged, saved Roma fixture untouched. Its source signature
pins that tool version. Review found native negative-X filenames use `terrain3d-01`
rather than `terrain3d_-01`; corrected resume filename validation is being verified
under new private **roma-guard-v2**, preserving v1 records. Current log
`.runtime/terrain3d/roma-guard-v2-two.log`; after success, resume with the same tag,
`--resume --limit=9`, and inspect source-signature compatibility before expansion.
Outputs `.runtime/terrain3d/region-candidates/roma-guard-v2`; existing original
single-tile candidate and versioned Roma assets are not modified. No full 575-region
import, seam acceptance, native activation or saves. All parent gates stay open.

**25 November latest: derived coastal policy captured; actual integration running.**
Found **26 mismatches / 2,601 Ostia probes** between base raster and final derived
campaign land rules (1,568 vs 1,552 land points). New private
`terrain_tiber_land_classifier.gd` copies fixed source index/segments and preserves
220 m nearest-segment lookup, normals, ordering and 6–35 m beach-dependent
clearance. It rejects unsupported geographic/baseline/local override scopes and
fingerprints source data/policies for handoff revalidation. Headless comparison
to the actual derived method passed **2,601 grid + 110 boundary probes**, **0
mismatches**. Read [TIBER-COAST-CLASSIFICATION.md](TIBER-COAST-CLASSIFICATION.md).
Base-mask cold-store fixture **32 checks / 1,250 base-world comparisons passed**.
Actual origin/farm/district/native crop audit now uses the derived classifier;
inspect `.runtime/terrain3d/derived-classified-native-crops.log` before acceptance.
Earlier **72 GPU checks** for all 1,066 crop transforms remain historical before
this integration. Next complete classified candidate bundle coverage and atomic
resource handoff; water, harbor, owner, feature/save/streaming and 2 ms gates remain
open. No normal native startup, region cutover or user-save writes.

**25 November latest: crop transform fidelity verified; classification cold snapshots verified.**
Actual campaign audit **72 GPU checks passed**. All **1,066** native crop clumps
match authored positions/contact within **2 mm**, with unique instance matching
and preserved yaw/scale across native region/cell grouping. Native owner release,
farm/district preparation, source freshness, 35 unchanged anchor heights and
monotonic origin restoration passed. Log `.runtime/terrain3d/native-crop-contact-fidelity.log`.
Candidate land-mask/persistence fixture **32 headless checks / 1,250 base-world
classification comparisons passed**. New `terrain_land_snapshot_store.gd` writes
immutable private PNG+descriptor pairs under `.runtime/terrain3d`, atomically
finalizes descriptors, refuses existing/versioned destinations, rechecks source
mask/policy/crop hashes and cold-restores independent classification. JSON float
numeric fields are normalized only after exact grid checks; initial cold fixture
exposed this and the corrected final run passed. Corrupt-asset negative fixtures
are separate from the retained valid cold artifact. See `m0c-land-mask.json` for
its current artifact path; `.runtime/terrain3d/land-mask.log` for checks.

Important scope: classification snapshots explicitly say **source-raster-only**.
The 1,250 probes invoke the actual base `world.gd.is_land` method, not a copied
formula. Derived coastal-clearance/eastern surface policies remain separate;
do not treat this coarse raster as full harbor/coastline acceptance. Next validate
those derived classifications before coastal candidate adoption, and prepare
bounded resumable regional terrain coverage without overwriting saved Roma assets.
Full pilot coverage, atomic contact/resource handoff, production owner coverage,
2 ms tick budget, native feature/save/streaming evidence and cutover remain open.
Normal startup stays legacy; no live region or user-save writes.

**25 November latest: native crop ownership verified; full transform fidelity audit running.**
Expanded actual private campaign audit **71 GPU checks passed**: all **1,066**
authored Roma `agriculture_1` clumps upload through the real native instancer in a
new leased mesh slot (**1**), using preserved metre-space wheat, source field
positions/yaws/scales and **-0.06 m** root offset. Native renderer count matches the
source count, source/mask/terrain revisions remain current while source processing
is frozen for upload, and owner release removes the staged instances. Farm/district
preparation, live authority preservation and origin restore remain verified.
Log `.runtime/terrain3d/classified-native-crops-gpu.log`.
New bounded audit additionally compares all native instance transforms against
their exact authored records across native region/cell grouping: unique matching,
position/contact **2 mm** tolerance, preserved basis/yaw/scale. Inspect
`.runtime/terrain3d/native-crop-contact-fidelity.log` before claiming it passed.
No production cutover, full contact parity, save writes or normal native startup.

**25 November latest: authored environments verified on classified native Roma; crop instancer audit running.**
Actual private campaign audit **66 GPU checks passed**. Source-bound native
foundation diagnostic, authored `agriculture_1` at Roma's existing slot-1 allocation
and `rome_temple_jupiter_1` district surfaces prepared without changing live
resources. Farm: **3 fields / 1,272 m2 / 1,066 crop clumps / 6 surface draws**;
district: **3 surface draws**. Native crop-buffer contact offset and source-mask/
source/terrain freshness rechecks passed. All 35 anchor heights, original renderer,
private-stage discard and monotonic origin restoration remained verified.
Log `.runtime/terrain3d/classified-environments-gpu.log`.
Land-mask fixture now **23 checks / 1,250 actual probes passed**, including a fix
ensuring new crop provenance replaces inherited crop metadata (Ostia: **374 land /
251 water**, crop **63 x 53**). Private-contact regression **25 GPU checks passed**.

Expanded audit is now uploading the exact 1,066 authored crop positions/yaws/scales
to a newly leased native slot using the preserved metre-space wheat asset, on the
private classified terrain only. Source processing is frozen during upload;
ownership release, source freshness and exact native renderer count must pass.
Inspect `.runtime/terrain3d/classified-native-crops-gpu.log` before acceptance.
These template/resource diagnostics do not construct buildings, change source
settlement state, certify complete native contact parity or enable cutover.
Full pilot coverage/land/water/harbors, production owners, performance, feature/
save/streaming and atomic handoff gates remain open; normal startup stays legacy.

**25 November latest: source classification and native diagnostic foundation verified.**
Land-mask fixture **22 headless checks / 1,250 actual Roma+Ostia comparisons passed**,
retaining both land/water source cells and exact existing nearest-roundi policy.
Native callback tri-state/backward compatibility is covered. Surface foundation
**1,277 GPU checks passed**. Actual classified private Roma audit **62 GPU checks
passed**, including a 16-sample native foundation diagnostic (**35.7238388061523 to
36.4341850280762 m**). Original camera/rendering, zero anchor-height changes,
source authority preservation, private stage discard and origin restore passed.
Read [CANDIDATE-LAND-CLASSIFICATION.md](CANDIDATE-LAND-CLASSIFICATION.md).

Candidate environment elevation now rejects unknown/water classifications rather
than letting district/farm vertices use raw unknown terrain heights; private
contact regression **25 GPU checks passed**. Expanded actual campaign audit is
preparing authored agriculture/district resources privately using the existing
Roma farm plot allocation and copied definitions. Classified callbacks revalidate
the source crop as well as source/terrain revisions. Check
`.runtime/terrain3d/classified-environments-gpu.log` before claiming success.
Full coverage, water/harbors, native foliage/resource handoff, production owner
coverage, 2 ms full ticks, feature/save/streaming gates and cutover remain open.
No native activation or user-save writes.

**25 November continuation: source-bound candidate classification implemented; real audit running.**
New `terrain_candidate_land_mask.gd` crops/copies the existing regional land image
under the campaign's exact nearest-roundi, red > 0.5 policy at **512 pixels/degree**.
It fingerprints source file, policy and crop contents, preserves source resolution,
returns unknown outside captured bounds and can revalidate the current source crop
before handoff. **14 headless checks / 625 actual Roma comparisons passed**. Source
image mutation leaves the private snapshot unchanged but invalidates revalidation.
Evidence `m0c-land-mask.json`, log `.runtime/terrain3d/land-mask.log`.
Native provider callbacks now support explicit land/water/unknown strings while
preserving boolean callbacks. Invalid callback results remain unknown.
Shared surface foundation regression **1,277 GPU checks passed**. Actual campaign
origin/staging audit is now testing this classification with a private native Roma
foundation diagnostic; inspect `.runtime/terrain3d/classified-terrain-campaign-origin-audit.log`
before accepting it. This does not validate water heights, shoreline accuracy,
other pilot anchors, or all building/farm/foliage contacts. No native activation or
user-save changes; 2 ms performance and production owner acceptance remain open.

**25 November latest: actual candidate query and private farm component verified.**
Actual shared-origin/private terrain+actor staging/native-query audit **57 GPU
checks passed**, source actor snapshot current (**397 actors / 33,045 instances**).
All 35 anchor heights unchanged, original rendering retained, private stage
discarded and original origin restored monotonically. Actual saved native sample
**35.7238388061523 m**, classification still **unknown**, foundation coverage
correctly blocked. Final log `.runtime/terrain3d/campaign-contact-candidate-gpu.log`;
canonical evidence `campaign-origin-audit.json`. No native contacts accepted.

Candidate context tests **24 GPU checks passed**, including existing farm ground
meshes/crop buffers prepared privately at a synthetic **125 m** native surface,
preserved crop contact offset, and hiding on terrain revision loss. Context uses
separate preparation resident/distance inputs and never aliases live resident
state. Read [CONTACT-CANDIDATE-CONTEXT.md](CONTACT-CANDIDATE-CONTEXT.md).
The actual saved terrain still needs versioned land classification and full pilot
coverage before real farm/building contact eligibility. Next materialize/audit
candidate land classification from identified campaign mask sources, preserve
unknown/uncovered cells and validate source bindings; then prepare actual private
building/farm/district/foliage resources. Production owner coverage, 2 ms full tick,
native feature/save/streaming evidence and cutover stay open. No live regions or
user-save writes. Latest full driver peak **5.157 ms** (target remains unpassed).

**25 November latest: real private staging verified; candidate contact component added.**
Expanded actual origin/private terrain+actor stage audit passed **53 GPU checks**,
**397 actors / 33,045 instances** in shared Roma frame **#1**; source camera and
all 35 anchor heights preserved (**0 m error**). Contact readiness stayed false.
Discard freed the staged view, retained its immutable unavailable provider ID,
then restored original origin at **#2** and settled producers. Final log:
`.runtime/terrain3d/campaign-origin-private-stage-final.log`; evidence:
`campaign-origin-audit.json`. An earlier fixture incorrectly expected provider ID
removal; the corrected final run passed with no script/shader/renderer errors.

New `terrain_contact_candidate.gd` prepares private native queries and building
contact plans without changing live authority. Source/terrain/frame/provider
freshness, conservative footprint coverage and unknown-land exclusion are required.
**19 headless checks passed** (exit 0; existing certificate-store environment error).
Read [CONTACT-CANDIDATE-CONTEXT.md](CONTACT-CANDIDATE-CONTEXT.md).
This is synthetic component work, not real native building/farm contact acceptance.
Next bind the actual saved native candidate and its height-edit revision, inspect
blocked building contacts with unknown land preserved, then prepare privately owned
building/farm/district/foliage resources and revalidate before handoff. Complete
coverage/land/water/source-owner/feature/save/streaming gates remain open. Worst
full driver tick **5.157 ms**, so **2 ms performance still unpassed**. No region
live and no user-save writes. Normal startup remains legacy.

**25 November latest: final worker/budget audit passed; private staging check running.**
Final Roma audit against the freshness-budget correction exited **0**: current
**397 actors / 33,045 instances**; full driver **633 calls / 7.901797 s**, worst
tick **5.157 ms**, publication **0.721 ms**. Driver build **3.160 ms**, validation
**3.732 ms** now include freshness scans; standalone **4.401783 s**. Main-thread
readback requests peaked at **37 us**. Renderer callback work remains separately
reported: **550.301 ms total / 12.556 ms worst**; shader worker **76.412 ms**.
The **2 ms target remains unpassed**. These are isolated diagnostic measurements.
Readback **22**, mesh **28**, scheduler **43**, viewport **74** GPU checks passed.
Actual origin audit previously passed **47** checks with zero height change.

Expanded actual origin audit now tests private Roma terrain/actor staging under
the prepared shared frame, with consumer readiness explicitly false because
native contacts/coverage/land remain unvalidated. It discards the staged view
before monotonic origin restoration. Log `campaign-origin-private-stage.log`;
verification pending. One fixture expectation was corrected during development:
discard retains an immutable provider ID whose freed terrain makes it unavailable;
the ID is not removed or reusable. Inspect the final rerun before acceptance.
Next: privately prepare candidate contact resources without publishing to the
live authority. Full native feature/save/streaming gates and cutover stay open.

**25 November sustained continuation: readback dispatch and actual origin audit in progress.**
Added capture request/poll/merge profiles to actor jobs. Fresh profiling Roma audit
passed; dispatch requests dominated (**13.070 ms** worst standalone / **12.041 ms**
driver), while polling peaked at **38 / 97 us** and merging **8 / 66 us**.
`RenderingServer.call_on_render_thread` dispatch now runs through a retained worker
task, with nonblocking main-thread task reclamation. GPU verification is running;
do not treat this change as accepted performance yet. Fresh readback/mesh/scheduler
fixtures and actual Roma audit precede the new real campaign origin audit.
`tools/terrain-campaign-origin-audit.gd` prepares/restores the legacy-only shared
Roma origin, waits for producers, checks all 35 anchor heights and original
camera/rendering, and retains diagnostic owner status. It publishes no regions.
Logs: `.runtime/terrain3d/dispatch-*.log`. Next inspect all results and resolve
any worker lifecycle/origin settling failures before proceeding. Production
coverage acceptance, 2 ms target, native contacts/streaming/cutover remain open.

Update: actual origin audit **47 GPU checks passed**, all **35 anchor heights
unchanged (0 m error)**, producers settled after commit and monotonic restore,
original rendering retained. Worker readback **22**, mesh **28**, scheduler **43**,
viewport **74** GPU checks passed, including cancelled unpolled worker release.
Actual Roma audit passed before the subsequent freshness-budget correction:
request peaks **58 / 47 us**, driver job build **1.934 ms**, validation **0.274 ms**,
full tick **10.475 ms**, publication **0.613 ms**. Full driver latency increased
to **18.033974 s / 1,325 calls** in this single run; no broad performance claim.
Freshness-budget correction removes redundant driver scans, accounts for scanning
inside job allowance, and preserves newer-generation retries. Its scheduler and
viewport fixtures passed. Final Roma audit is running in
`.runtime/terrain3d/budget-final-roma-audit.log`; inspect before accepting latest
campaign timings. The 2 ms target remains open. Next actual native contact staging
must respect missing coverage and unknown land/water; no live region/save changes.

**24 November reboot continuation: bounded GPU shader/owner verification complete.**
Private shader-worker fixture passed **23 GPU checks**, including exact rendered
pixel equivalence, source-edit rejection, cancellation and task reclamation.
Worker wall time was **16.468 ms**, reported separately; prepared shader binding
was **3 us** in this bounded fixture. This is not campaign budget acceptance.
World/political owner aggregation **14**, scheduler **43**, viewport **74**, and
material fidelity **132** GPU checks passed. The material fixture intentionally
exercises the synchronous path and still measured **20.413 ms** cold binding.
One mistaken invocation used a nonexistent plural material fixture filename;
the corrected `terrain-material-validate.gd` passed all 132 checks.

The production revision getter now returns **-1** until production owner coverage
is accepted, even when the separate diagnostic aggregate is ready. Actual Roma
audit now records the diagnostic aggregate and production getter. Fresh Roma/full
driver and existing UI regressions passed. Logs use
`.runtime/terrain3d/resume-*.log`.
The actual Roma audit has now **passed**, retaining a current snapshot of
**397 actors / 33,045 instances**, including political markers. Diagnostic owner
aggregation was ready with no blockers, while production revision correctly
remained **-1**. Cooperative staging took **3.651760 s**, worst build **12.217 ms**,
validation **11.912 ms**; five private shaders prepared in **94.195 ms worker
wall time**. The full isolated driver passed in **622 calls / 5.602511 s**, worst
complete tick **42.371 ms**, publication **0.377 ms**, shader worker **77.475 ms**.
The **2 ms target remains unpassed**; these frozen-source runs do not establish
live campaign performance. Existing UI **83 checks passed**, retaining **35 sites /
687 research records**. Expanded world-owner fixture **16 GPU checks passed**,
including both production coverage getter branches. Migration gates **48 passed**
headless (existing certificate-store environment error; exit 0); real pilot remains
structurally valid and ineligible. Final GPU runs exited 0 without script/shader/
renderer errors; existing image-export warnings remain.
Native startup remains disabled; no region is live and no user saves were written.
Next: profile/reduce full-driver validation (**39.545 ms** peak), preserving fresh
renderer checks. Continue actual legacy-origin preparation/consumer settling and
privately staged native contacts. Production owner acceptance, terrain/water/seams,
streaming, save/rollback and cutover remain open.

**23 November continuous run: owner integration, cold shader setup and coverage.**
User explicitly requested sustained work and authorized parallel tasks. Continue
without asking them to reapprove the migration scope. Mesh safety fixes passed
**28 GPU checks**. Hidden incremental tree staging and full-tick budget accounting
passed **43 scheduler / 74 viewport GPU checks**. Material fidelity **132**, actor
properties **46** (now including label offsets/local custom bounds), origin
preparation **24**, owner lifecycle **12**, building/farm/district owner fixture
**15**, placement **36** passed. Full existing campaign UI **83** passed after the
first scenery/population owner batch; it must rerun after newer producer edits.

Production revision hooks now cover regional scenery, population, visual
composition, building displays and nested farms/districts. World/political/faction
marker writers and a fail-closed global aggregate are being implemented; do not
enable native updates until coverage is reviewed. Read
[CAMPAIGN-ORIGIN-PREPARATION.md](CAMPAIGN-ORIGIN-PREPARATION.md) and
[SOURCE-OWNER-REVISIONS.md](SOURCE-OWNER-REVISIONS.md).

Last full-driver Roma audit exited 0: **396 actors / 33,010 instances** current,
worst tick **24.833 ms**, publication **0.447 ms**. These are historical diagnostics
before the latest edits, not current-source acceptance. A fresh GPU material
fixture identified **19.159 ms cold shader binding**, while other material stages
were at most 1.040 ms. Private converted-shader worker preparation and its job
integration are now implemented but awaiting GPU verification. Worker time must
remain reported separately; **2 ms performance is still unpassed**. See
[CAMPAIGN-TREE-STAGING.md](CAMPAIGN-TREE-STAGING.md).

Read-only native census completed: **6 required anchors, only Roma covered; 5
out of coverage**, no missing IDs. Live authority unchanged, accepted native
campaign revision null. See [NATIVE-CONTACT-CENSUS.md](NATIVE-CONTACT-CENSUS.md).
New candidate importer budget: **575 regions / 37,683,200 samples at 8m**, about
**431 MiB raw maps / 863 MiB CPU+GPU allowance**. Only one new Roma tile is being
imported/cold-reloaded under `.runtime/terrain3d/tiber-candidate`; no full import
or existing Roma asset overwrite. Read [TIBER-CANDIDATE-IMPORT.md](TIBER-CANDIDATE-IMPORT.md).
Manifest gates **48 passed** after synthetic fingerprint setup was corrected.

Next: GPU verify shader-worker/job integration and owner aggregation; rerun actual
Roma/full driver and existing UI against the final sources. Inspect bounded
import source-coverage/cold-reload results before expanding terrain generation.
Native origin preparation remains explicit, then consumers must settle and
native contact resources must be staged privately. Parent M0C.3, performance,
streaming, native contact/full feature/save evidence and cutover remain open.
Normal startup is legacy; no region is live and no user-save writes occurred.

**Latest 23 November: M0C.3h asynchronous ArrayMesh staging verified.**
Actor jobs discover/watch meshes before render-thread RID capture. Cloning
reconstructs private ArrayMesh surfaces from captured packed data, retaining the
stored resource properties, names and adapted materials. GPU mesh fixture **23
checks passed**, including exact arrays/LODs/colors/dormant blend data, source isolation, mutation rejection
and cancellation. An initial fixture exposed the different RenderingServer LOD
serialization; corrected conversion passed the clean final GPU run.
GPU regressions passed: readback **20**, scheduler **39**, actor updates **44**,
viewport **73**; manifest gates **48** passed headless (certificate-store environment
error; exit 0). Final isolated Roma audit exited 0, source current, **396 actors /
33,010 instances**. Main-thread mesh clone total **482.789 -> 4.336 ms** (45 meshes,
**0.298 ms** worst); staging **4.701 -> 4.010 s**, overruns **88 -> 56**. Worst build
**20.631 ms**, validation **12.323 ms**, hidden attachment **2.855 ms**. Renderer
callbacks **568.130 ms total / 12.828 ms worst**, 53 mixed/validation batches.
The **2 ms target remains unpassed**; capture work is moved, not eliminated.
Final GPU logs have no script/shader/renderer errors; existing image export
warnings remain. Tests and timings are bounded fixtures/frozen-source diagnostics,
not campaign performance acceptance. Read the last section of
[CAMPAIGN-READBACK-PROFILE.md](CAMPAIGN-READBACK-PROFILE.md).
Next: split material adaptation/state reflection timings within clone-resource
and geometry-property spikes (19.522 / 16.792 ms worst), then reduce those calls.
Preserve fresh renderer instance validation; direct renderer mesh edits still
require authoritative source revisions. Full owner wiring, full campaign driver/
publication timing, streaming and cutover remain open. No normal-game activation,
user-save writes or region cutover occurred. No region is live.

**Latest 23 November: M0C.3g allocation and attachment profiling verified.**
Added separate mesh duplication, MultiMesh allocation/upload counters, optional
full scheduler tick/publication timing, and hidden-root attachment/detachment
timing in the isolated Roma audit. Scheduler GPU regression **39 checks passed**
on RTX 3060 Laptop GPU; fixture maximum tick **623 us**, publication **99 us**.
These small fixtures do not establish campaign performance. Manifest gates
**48 passed** headless (certificate-store environment error; suite exit 0).
Actual Roma GPU audit exited 0, source current, **396 actors / 33,010 instances**:
45 mesh duplications **482.789 ms total / 12.189 ms worst**, 352 MultiMesh
allocations **8.663 ms total / 1.502 ms worst**, uploads **2.755 ms total /
0.047 ms worst**. Hidden-root attachment **3.047 ms**, detachment **0.435 ms**.
Worst build **34.414 ms**, validation **12.730 ms**, 88 overruns, wall **4.701 s**.
The **2 ms target remains unpassed**. This profiling step claims no speedup.
GPU logs have no script/shader/renderer errors; existing image export warnings
remain. Read [CAMPAIGN-READBACK-PROFILE.md](CAMPAIGN-READBACK-PROFILE.md), last section.
Next: reduce `ArrayMesh.duplicate(false)` geometry readback/reconstruction using
versioned owner geometry inputs or safely reusable immutable geometry; preserve
material adaptation, mutation rejection and renderer fidelity. Then split/profile
remaining material-property spikes. Full campaign publication/driver timing is
still unmeasured; fixture timing and hidden tree attachment do not certify it.
Parent M0C.3, all-owner revisions, streaming and native cutover remain open.
No normal-game activation or user-save writes occurred. No region is live.

**Latest 20 November: M0C.3f versioned CPU scenery uploads verified.**
Details: [CAMPAIGN-READBACK-PROFILE.md](CAMPAIGN-READBACK-PROFILE.md), final section.
New `terrain_instance_source.gd` binds a copied CPU upload to its exact MultiMesh,
layout and monotonic record revision. Regional scenery publishes through this
helper at the existing upload point. Actor jobs use owner records for construction
and still read every source buffer freshly from the renderer for validation.
Managed re-upload/release cancels pending work; unregistered renderer edits remain
detectable by the fresh validation pass. CPU records are not freshness proofs.

GPU fixture **23 checks passed** for source binding, immutable copies, exact
color/custom/transform data, layout/finite rejection, record revisions, ready-stage
rejection, weak lifetime and retained renderer validation. Regressions: placement
**36**, native viewport **73**, readback **20**, manifest gates **48**, full existing
UI **83**. Final GPU logs have no script/shader/renderer errors; existing source-image
export warnings remain.

Actual Roma audit: **332 CPU-owned buffers**, **396 actors / 33,010 instances**,
current source snapshot. Readback batches **88 -> 47**, renderer callback work
**1,076.299 -> 473.445 ms**, staging wall time **5.286 -> 4.607 s** in isolated
frozen-source runs. **348 work calls / 87 overruns**; worst build **31.647 ms**,
validation **12.885 ms**, renderer callback **12.795 ms**, retirement **1.741 ms**.
Animation-only updates **0.800 ms**. The **2 ms target is still unpassed**.

M0C.3f is complete only for this partial scenery-owner integration. M0C.3,
performance, full edit-notification wiring and streaming remain open. Next: reduce
clone-resource/geometry-property allocation stalls and extend owner revisions to
all mutation paths; measure attachment/full driver ticks before activation. Pilot
remains valid/ineligible. No normal-game native activation, user-save writes,
live region cutover or deferred Roman art work occurred.

**Latest 20 November: M0C.3e readback batching and profiling verified.**
Read [CAMPAIGN-READBACK-PROFILE.md](CAMPAIGN-READBACK-PROFILE.md).
Optional actor operation profiles and per-kind validation profiles identified
repeated instance-buffer readbacks as the dominant cumulative staging delay.
New `terrain_multimesh_readback.gd` batches up to eight retained RIDs through the
render thread, with mutex-protected completion, nonblocking polling and discarded
cancelled results. Jobs discover buffers in pages, capture once for cloning, then
capture again for fresh validation. Layout mismatches reject before upload.
Shader material cloning copies the reviewed cached layout without repeated
resource duplication; original textures and parameter values remain preserved.

GPU checks passed: readback **20**, actor updates **44**, viewport **73**, scheduler
**37**, full existing UI **83**; manifest gates **48**. Final GPU logs have no
script/shader/renderer errors; existing source-image export warnings remain.
Actual Roma audit still preserves **396 actors / 33,010 instances** and a current
source snapshot. Staging wall time improved from the instrumented **10.832 s**
baseline to **5.286 s**; work calls **804 -> 389**, overruns **687 -> 130**.
Renderer work is separately reported: **88 batches**, **1,076.299 ms total**,
**14.338 ms worst callback**. Worst build was **38.566 ms** and validation
**14.134 ms**, so the **2 ms target remains unpassed**. Retirement worst **1.575 ms**.
Animation-only updates remained **0.806 ms** for 30 materials. These are isolated,
frozen-source diagnostic runs, not live frame-time acceptance.

M0C.3e is complete only for the bounded optimization/verification scope. M0C.3,
performance, streaming and full source-owner revision wiring remain in progress.
Next: profile/reduce clone-resource and geometry-property spikes; wire versioned
CPU instance records from owners (regional scenery already holds upload buffers),
cover all mutations, then integrate campaign frame/terrain/contact staging. Also
measure root attachment and full driver ticks. No normal-game activation, live
region cutover, development-save writes or Roman art redesign occurred.

**Latest 19 November: M0C.3d cooperative actor jobs and opt-in scheduler verified.**
Read [CAMPAIGN-UPDATE-SCHEDULER.md](CAMPAIGN-UPDATE-SCHEDULER.md).
New `terrain_campaign_actor_job.gd` pages hidden actor preparation and validation;
`terrain_campaign_update_driver.gd` coalesces dirty groups/revisions, keeps camera
and shader animation updating, swaps only complete candidates and retires prior
snapshots in batches. `start_updates()` is explicit and requires an authoritative
monotonic source revision. Every geometry/pose/topology owner must advance it,
including mutations without resource signals. Production notification wiring is
not complete; do not enable this automatically or call it live migration.

GPU checks passed: scheduler **37**, native viewport **73**, incremental actors
**41**, manifest gates **48**, existing full campaign UI **83**. Final GPU logs
have no script/shader/renderer errors; existing source-image export warnings remain.
The actual Roma audit staged all **396 actors / 33,010 instances**, validated a
current source snapshot and retired it across **115 calls**. With 8 items / 2 ms
requested per call: **804 work calls**, **687 overruns**, worst build **33.179 ms**,
worst validation **15.598 ms**, worst retirement **1.576 ms**, total wall time
**11.449 seconds**. Animation-only update remained **0.804 ms** for 30 materials.
These are isolated, frozen-source diagnostics, not live frame-time acceptance.

M0C.3d is complete for functional cooperative scheduling only. Parent M0C.3 and
performance/streaming remain in progress. Atomic renderer/resource calls still
break the 2 ms target, and complete source-owner revision wiring remains open.
Next: profile/reduce those atomic calls, connect authoritative source notifications,
then stage campaign frame/terrain/contacts coherently. No live region or automatic
normal-game startup activation. Deferred Roman art remains after migration.

**Latest 19 November: M0C.3c incremental properties, animation and dynamic groups verified.**
Read [CAMPAIGN-INCREMENTAL-UPDATES.md](CAMPAIGN-INCREMENTAL-UPDATES.md).
`terrain_campaign_actors.gd` now stages/validates property changes and updates
existing actor nodes without mesh/MultiMesh cloning. Materials preserve adapted
shader identity and update values, with structural shader changes rejected.
In-place instance-buffer edits are explicitly checked and require replacement.
`terrain_campaign_viewport.gd` has camera-only refresh, incremental property refresh,
and a dynamic source selector; `world.native_campaign_actor_sources()` declares
required groups and optional research/city groups at refresh time.

GPU checks passed: actor updates **41**, viewport **65**, existing campaign UI
**83**, manifest gates **48**. Real Roma audit again prepared **396 actors /
33,010 instances**, retaining a current source snapshot and adapter/review hashes.
Final timings in this single run: initial snapshot **202.779 ms**, no-op full
reconciliation **60.895 ms**, 30-material full property reconciliation **60.705 ms**,
and **30 shader-material updates in 0.787 ms**, with no geometry clones. These are
diagnostic timings, not frame-budget acceptance. Camera-only refresh also avoids
the actor scan. Shader-only refresh does not certify geometry freshness for picking.

M0C.3c is complete only for these explicit component operations. M0C.3/M0C remain
in progress. Next: bounded structural reconciliation, dirty-region notifications
and an automatic update driver, then coherent campaign frame/terrain/contact
staging. Full topology replacement is synchronous and unbudgeted. No native live
cutover, automatic game-loop activation or user development-save writes occurred.
Pilot remains structurally valid and ineligible. Deferred Roman art stays queued.

**Latest 17 November: M0C.3b staged viewport and actor/material components verified.**
Read [CAMPAIGN-VIEWPORT-BRIDGE.md](CAMPAIGN-VIEWPORT-BRIDGE.md).
New modules: `terrain_campaign_viewport.gd`, `terrain_campaign_actors.gd`,
`terrain_campaign_materials.gd`. The world exposes a lazy compositor factory;
normal startup still uses the legacy renderer. Source UI remains above a separate
native SubViewport. Public publication uses the manifest registry, and the real
pilot remains ineligible. Actor snapshots preserve Mesh/MultiMesh/Label3D and
reject unsupported visuals. Thirteen shader policies are hash-reviewed, including
tree billboard wind phase/amplitude conversion. Renderer switches and rollback
callbacks require an authority transaction. This is bounded component work,
not a campaign cutover or full feature parity.

Final component run: **54 GPU checks passed**, including surface-override,
visibility and unsupported-visual guards, with a clean GPU log. Manifest gates
**48 passed**. Existing full campaign UI regression **83 passed** after adding
the optional factory. The read-only actual Roma 1.5km audit prepared **396 actors /
33,010 instances**, with a current source snapshot and no adapter errors. It checks
declared groups, including hidden cached actors, not all campaign render layers.
Full snapshot preparation measured **159.667 ms** in this run; it cannot be assumed
to fit a per-frame update budget. Disabled research markers are explicitly absent.
Evidence: `m0c-viewport.json`, `campaign-actor-audit.json`, normal evidence folder.
Do not label audit completion as adapter acceptance: check `readyForStaging`.

Pilot preflight reran: structurally valid, **ineligible**, no region cutover.
M0C.3b is recorded complete only for this bounded component scope; M0C.3 and M0C
remain in progress. Next: incremental/budgeted actor updates and dynamic group
selection, then coherent campaign origin/frame and terrain/contact staging.
Full snapshot refresh currently has no frame-budget tuning or automatic driver.
Coherent campaign origin staging, terrain/water/political layers, camera-driven
terrain streaming and complete save/rollback/parity evidence remain open.

**Latest 17 November: foliage work-region lifecycle and camera bridge verified.**
Read [FOLIAGE-REGION-LIFECYCLE.md](FOLIAGE-REGION-LIFECYCLE.md) and
[CAMPAIGN-CAMERA-BRIDGE.md](CAMPAIGN-CAMERA-BRIDGE.md).
`terrain3d_foliage_regions.gd` stages geographic owner batches, activates validated
versions, unloads/reloads draw batches while retaining the catalog, validates owner
transfer ordering, saves active/unloaded selection and cold-restores into a fresh
adapter. **46 GPU checks passed**; evidence `m0c-foliage-regions.json`.

Shared foliage state codec now exposes bounded decode and staged text file helpers
for the composite catalog. Ordinary native foliage state regression passed again:
**38 GPU checks**. No terrain-data streaming or campaign cutover has been added.

`terrain_campaign_camera.gd` preserves projection/picking across the kilometre/
metre boundary with prepared camera/frame commits and stale-input rejection.
**223 GPU checks passed**, including the cold-loaded native Roma scene. Worst
tested screen projection error: **0.038102 pixels**. Evidence `m0c-camera.json`
and `native-campaign-camera.png`. Preserve matching logical viewport aspect ratios;
window content scaling means physical screenshot dimensions are not always the
camera's logical viewport dimensions. Camera attributes are explicitly unadapted.

Next concrete step: gated normal-campaign viewport/actor/material facade and
camera-driven region selection. Include every required menu/feature and existing
labels/selection before publication. Terrain data staging, material/custom-data
adaptation, whole-state recovery and performance evidence remain open. The
deferred Roman art-direction work remains after migration.

**17 November latest: native foliage state and preserved wheat asset substeps
completed.** Read [FOLIAGE-STATE-AND-ASSETS.md](FOLIAGE-STATE-AND-ASSETS.md).
`terrain3d_foliage_state.gd`: versioned geographic JSON, bound surface/asset IDs,
staged file replacement, fresh-adapter restore and failure preservation. Adapter
following now supports deferred/coalesced authority edits, pending retries and
release/disconnect. **38 GPU checks passed**; evidence `m0c-foliage-state.json`.

`terrain3d_mesh_baker.gd` plus `tools/terrain3d-bake-wheat.gd` produced
`assets/terrain3d/foliage/grain-wheat.tscn` and provenance manifest. Existing crop
mesh geometry is converted 1000x to metres, preserving shader/texture. **20 GPU
checks passed**, including 81 real native crop instances and zero measured vertex
error. Evidence `m0c-native-wheat.json` and `native-wheat.png` under the usual
evidence directory. This is preserved art, not a Roman art redesign.

Final 17 November regressions: native foliage ownership **29 checks passed**,
manifest gates **48 passed**, existing grain farms **78 passed**. Real pilot
preflight remains structurally valid and ineligible, with all outstanding gates
recorded in `migration-preflight.json`. No pre-existing campaign assets, Roman
chain definitions or development save files were changed by these substeps.

No campaign cutover, native forest replacement or campaign save integration
occurred. Next: staged-region owner-batch/asset lifecycle, remaining native
foliage material/custom-data adaptation, then M0C.3 metre-space render/camera/
input/shader facade, streaming and whole-state recovery. Keep the real pilot
ineligible until all consumer/renderer/feature gates pass. The deferred Roman
art pass remains queued after migration and awaits the user's detailed direction.

**Completed: M0A — coordinate frame and shared surface-service foundation.**
**Completed: M0B — regional manifest/evidence validation and cutover registry gates.**
**In progress: M0C — campaign adapter and existing feature integration.**
M0C partial implementation: `world.gd.elevation` now uses the shared legacy
authority. The derived regional overlay stack moved to `legacy_surface_elevation`
to avoid recursive dispatch. Native publication remains disabled by unmet gates.
No campaign region has been cut over. The normal game still uses its existing
renderer; the Terrain3D Roma/reference windows remain diagnostic previews.

Completed before migration implementation: Terrain3D 1.1.0 installation, Roma
height import, richer upstream reference demo, GPU comparison, planning inventory,
24-item feature checklist, manifest schema and planned pilot manifest.

## M0A implementation and verification — 16 November 2026

- `godot-prototype/terrain_coordinate_frame.gd`: double-precision geographic
  projection and origin subtraction; explicit local metres/legacy kilometres;
  versioned origin frames.
- `terrain_surface_authority.gd`: immutable provider IDs, staged publication,
  renderer/consumer readiness gates, retained rollback, deterministic regional
  ownership, revision checks, footprint samples/normals, explicit water queries,
  bounded subscriptions and origin-change transactions.
- `terrain_legacy_provider.gd`: explicit callable adapter. Not bound to the
  existing world yet; wrapping the derived elevation path still needs care.
- `terrain3d_surface_provider.gd`: cold-loaded native data with identity-transform,
  region readiness and origin compatibility checks. A sub-0.01mm grid snap avoids
  nanometre projection errors choosing the wrong cell at exact grid boundaries.
- `terrain3d_map_view.gd`: Roma preview camera now queries the shared authority;
  native height-change signals increment its revision and refresh camera height.
  The fictional upstream reference retains its own local-only sampling.
- Native foundation validation: **1,277 checks passed**, covering all 581
  presentation records and 35 approved anchors. Worst geographic/render-vector
  roundtrip: **0.241712m** across the full inventory; local 10m offsets after
  rebasing pass the 0.001m tolerance. Actual saved Terrain3D heights, unavailable
  data, publication failure, rollback, normal sampling and edits were exercised.
- GPU preview regression: **33 checks passed** on Vulkan Forward+ / RTX 3060
  Laptop GPU, including open/reopen/close, campaign processing/render restoration,
  texture compatibility and untouched source heights.
- Evidence: `godot-prototype/evidence/terrain3d/m0a-surface-authority.json` and
  `validation.json`. Logs are under `.runtime/terrain3d/`.

Scope at M0A completion: no campaign consumer was rerouted. M0C has since connected
the public campaign elevation entry (see below). No region is live. Full feature parity, save/load, streaming,
shader conversion and campaign rollback remain unverified migration gates.
The preview's provider publication is a diagnostic fixture, not a campaign
cutover. Land/water classification remains unknown without an explicit source.

### Re-run M0A checks

From the repository root in PowerShell:

```powershell
& 'C:/Users/brand/tools/godot/4.7.2-stable/Godot_v4.7.2-stable_win64_console.exe' --headless --path godot-prototype --script res://tools/terrain-surface-validate.gd --log-file C:/Users/brand/HistoricalGame/.runtime/terrain3d/m0a.log -- --building-test-no-save
& 'C:/Users/brand/tools/godot/4.7.2-stable/Godot_v4.7.2-stable_win64_console.exe' --path godot-prototype --script res://tools/terrain3d-validate.gd --log-file C:/Users/brand/HistoricalGame/.runtime/terrain3d/preview-gpu-regression.log -- --capture --building-test-no-save
```

The second command needs normal desktop/GPU access. Restricted headless runs
emit a Windows root-certificate-store warning, but both suites exit successfully.
Do not substitute a headless preview run for the GPU/window regression result;
the same `validation.json` path records whichever invocation ran last.

## Important findings

- `world.tscn` uses `northern_italy_world.gd`, which extends `world.gd`.
- The derived world applies regional height overlays. Vegetation and settlement
  planners also have distinct coastal/near-height paths. Avoid adding a wrapper
  around `world.gd.elevation` that recursively calls the derived override or drops
  those surface adjustments.
- Terrain3D is metre-based and resets local transforms. Do not scale its node.
- Reloading freshly imported active regions through `data_directory` crashed the
  native extension. Set the directory before initialization; use cold/staged loads.
- Existing shaders use kilometre-space coordinates; a parent scale alone will
  break terrain/coast/material sampling. The campaign adapter must cover shaders,
  overlays, camera, input and objects together before cutover.

## M0B implementation and verification — 16 November 2026

Implemented native schema/semantic validation, hashed evidence and surface-bundle
contracts, complete regional anchor census and all 24 feature obligations. Added
a staged registry with provider/bundle binding, revalidation before publication,
atomic notification state, rollback and manifest revision replay prevention.
See [migration gate contract](MIGRATION-GATES.md) before authoring any proof files.

**48 checks passed**, including a complete synthetic candidate, dropped neighboring
settlements, omitted features/dependencies, incomplete coverage, stale asset/report
bindings, malformed evidence, fake live declarations, provider/origin changes,
failed commits and rollback. M0A regression remains **1,277 checks passed**.
Real pilot preflight: **valid=true, eligible=false**, with concrete missing work
listed. The planned pilot manifest was not modified. No cutovers occurred.

Evidence: `godot-prototype/evidence/terrain3d/m0b-migration-gates.json` and
`migration-preflight.json`. Re-run with Godot headless, `--path godot-prototype`,
`--script res://tools/terrain-migration-gates-validate.gd` or
`--script res://tools/terrain-migration-validate.gd`. Use a repository-local
`--log-file` under `.runtime/terrain3d` to avoid restricted user-log paths.

Scope limits: registry is ready for adapter calls but not attached to the normal
campaign yet. Repository-root validation/export packaging, durable registry state
rehydration and geometric boundary crossings need M0C integration. The synthetic
fixtures under `.runtime` are not evidence of migrated campaign behavior.

## M0C in-progress checkpoint

### Latest checkpoint: M0C.2b coverage guard and M0C.2c native foliage backend completed

Read [COVERAGE-AND-FOLIAGE.md](COVERAGE-AND-FOLIAGE.md) for contracts, test commands
and limitations. These are verified substeps; the parent M0C.2/M0C migration is
still in progress. No campaign region or foliage renderer has been cut over.

`terrain_coverage_guard.gd` now checks a conservative geographic rectangle against
all published ownership boundaries, then probes footprint grids or route corridors
at a declared metre spacing. **24 coverage checks passed**: adjacent native
regions, sub-centimetre ownership gaps between coarse probes, corridor widths,
water/unknown masks, missing data, invalid inputs, sample budgets and mid-query
revision changes. Evidence: `godot-prototype/evidence/terrain3d/m0c-coverage.json`.

`world.guard_native_footprint` and building foundations use this guard wherever
their footprint intersects a published region. Farm updates guard a conservative
whole plot covering fields, yard, threshing surface and fences. Unsafe native plots
hide rather than using legacy/water height. Updated GPU placement suite:
**36 checks passed**, including native boundary-crossing buildings and farm water
exclusion. Before any production native cutover, optimize repeated foundation
probes with revision/readiness-safe caching and integrate street route guards and
region/guard-cell streaming. Finite-spacing probes are not a proof of arbitrary
sub-grid terrain holes or visual seam quality. Conservative rotated bounding boxes
can reject some valid placements near region corners.

`terrain3d_foliage_adapter.gd` now owns dedicated mesh slots, stable game instance
IDs and independent owner batches. It converts geographic roots to the shared
metre frame, samples native land/height, refreshes after edits and removes only
owned instances. Populated/painted slots, other adapters' slots and external edits
are protected. Native renderer dirty flags are excluded from edit fingerprints.

**29 native foliage GPU checks passed**, including real native rendered instance
counts, actual edited terrain heights, stable replacement without duplication,
movement into negative native regions, independent owners, explicit release,
unowned painted-instance preservation and external-edit conflicts. Evidence:
`godot-prototype/evidence/terrain3d/m0c-native-foliage.json`. Generated cards are
disposable test assets, not campaign foliage art. No persistent native files were
saved. Tagged 1.1 source confirmed internal RenderingServer RIDs rather than scene
nodes; verify rendering with native asset instance counts, not node searches.

Next concrete work: prepare metre-space foliage assets/materials and connect a
staged region's owner batches, preserving biome/field/plot rules and old shader
custom data semantics. Add native batch persistence and streaming; connect street
route guards. M0C.3 must still handle render/shader/camera/input origin changes and
state recovery. Dense native foundation probes need caching/performance evidence
before campaign cutover. Current adapter refresh is explicit, not an automatic
subscription. Native void API updates are not an atomic campaign publication.

The user supplied a second Terrain3D tutorial and requested inspection of its
trees/vegetation and possible agriculture capability. Read
[FOLIAGE-REFERENCE.md](FOLIAGE-REFERENCE.md): public storyboard previews confirm
external vegetation import and native foliage painting. Installed 1.1 supports
code-driven mesh placement too. Use its instancer for suitable foliage/crop
visuals during the native migration, preserving game-owned placement/field rules.

The interrupted placement work is implemented and verified. Read
[PLACEMENT-INTEGRATION.md](PLACEMENT-INTEGRATION.md) for the exact contract and
remaining scope. Legacy placement callbacks remain in effect only under the
legacy backend; published native surfaces override those callbacks. Separate
land-only queries avoid duplicate height work. Settlement caches/plans, building
contact plans, farm/district meshes and vegetation cells now respond to terrain
publication revisions. Invalid providers cannot supply cached settlement contact;
farm/district updates stage valid geometry and hide/recover on missing terrain.

**34 GPU placement checks passed** on the RTX 3060 Laptop GPU, including actual
native saved Roma heights, edited crop/fence/foundation transforms, rollback,
classification, provider loss/recovery and a real asynchronous vegetation upload
cancelled by a revision. Retained evidence:
`godot-prototype/evidence/terrain3d/m0c-placement.json`. Run this suite with desktop
GPU access, not headless: the dummy renderer returns zero MultiMesh transforms.

Regressions passed: campaign UI **83**, building chains **1,689**, grain farm **78**,
Roman buildings **4,388** (182 compositions), surface authority **1,277**, manifest
gates **48**, campaign-height dispatch **116**. The last UI pass predates only the
final unavailable-terrain farm/district staging hardening, directly covered by the
GPU placement and grain/Roman suites afterward.

M0C.2a is complete; parent M0C.2 is still **in progress**. Next: geometric
footprint/route guard coverage, native field water/plot exclusions and narrow
holes/seams, then the native foliage backend and metre-space render adapter.
Invalidation currently discards all local/coarse vegetation cells on a published
revision; region-scoped optimization and native persistent instance storage remain
open. No actual campaign region is native/live. Do not activate one until the
consumer, renderer, feature and manifest gates pass together.

- `world.gd`: creates the legacy authority and migration registry at startup;
  public `elevation` samples metres then converts back to campaign kilometres.
  The unchanged source sampling body is now `legacy_surface_elevation`.
- `northern_italy_world.gd`: applies its regional overlays in that virtual legacy
  implementation, once. Scenery's special parent-only calls explicitly target
  the base legacy implementation, preserving force-near and coastal policies.
- `tools/campaign-surface-validate.gd`: **116 checks passed** across all 35 anchors,
  actual base/derived method dispatch with synthetic grids and overlays, units,
  coastal policy, unavailable values and rejected pilot activation. Evidence:
  `godot-prototype/evidence/terrain3d/m0c-campaign-surface.json`.
- Slot inspection regression: **571 checks passed**.
- Full GPU campaign UI regression: **83 checks passed**, retaining 35 approved
  sites and 687 research references. The first invocation found
  test harness drift: input sent before startup cover release and an old six-item
  future-systems expectation (construction is now in Buildings). The harness now
  awaits startup readiness (90s bound) and checks the five current placeholders.
  The GPU rerun exited 0 with no failed checks. Evidence:
  `godot-prototype/evidence/campaign-ui-fidelity/validation.json`; log:
  `.runtime/terrain3d/m0c-ui-regression.log`. These are existing-renderer regression
  results, not full native Terrain3D feature parity. Existing image-import/export
  warnings remain and need export packaging work before release.

**M0C.1 completed:** public height routing and existing UI regression. The parent
M0C milestone remains in progress. Re-run height dispatch with Godot headless and
`--script res://tools/campaign-surface-validate.gd`. Re-run the GPU UI suite with
`--script res://tools/campaign-ui-validate.gd`. Both use `--path godot-prototype`,
a local `--log-file`, and `-- --building-test-no-save`.

Remaining M0C work: metre-space rendering/shader/camera/input adapter; other
placement paths (settlement source-tile sampling, coastal policies, vegetation),
revision-driven caches, streaming, durable registry restoration and full feature
evidence. The current normal campaign still renders legacy terrain.

## Next concrete actions

1. Continue M0C.3 with material adaptation/reflection spikes and owner revisions for
   all mutation paths. Mesh capture now avoids synchronous surface readback during
   cooperative cloning, but the 2 ms target remains unmet (20.631 ms worst build).
   Measure full publication/tick cost before activation.
2. Stage coherent origin/frame, terrain coverage and object contacts together;
   complete water/political/neighbor/streaming/save/feature evidence before native
   publication. Then migrate Roma, Ostia and Aricia. A preview is not a live region.

## Read next

- [Migration plan](MIGRATION-PLAN.md)
- [Shared authority contract](TERRAIN-AUTHORITY.md)
- [Feature parity](FEATURE-PARITY.md)
- [Milestone ledger](milestones.json)
- [Planned pilot manifest](01-tiber-pilot.manifest.json)
- [Frozen inventory](migration-inventory.json)

Working directory: `C:/Users/brand/HistoricalGame`.
Godot: `C:/Users/brand/tools/godot/4.7.2-stable/Godot_v4.7.2-stable_win64_console.exe`.
Native checks use `-- --building-test-no-save` when building state is involved.
Keep generated logs/caches in `.runtime/terrain3d` and retained evidence under
`godot-prototype/evidence/terrain3d`.
