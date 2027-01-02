# Resume Terrain3D migration here

## Active objective / current continuation

Latest user steering: **GO**, keep working and notify them when **all mainland
Italy** is ready for one implementation/approval review. No subsection approvals,
no subagents. Original POC only: .\godot-prototype\run.ps1 -View etna. Preserve
live original actors/state/settlement IDs, shared authority, bounded residency
and Sicily's provisional approval with its unresolved vegetation/FPS exception.

Last committed AND pushed: **52c55770**, verified V49 Roma/water milestone and
Aricia original-source preparation. Working candidate **V51 / 282 immutable runtime
bindings**, with measured Roma PBR reduction and exact static-coast frustum cache.
V51 performance passes; rendered camera/coast verification is running. Pushed main
remains qualified V49. Aricia source/provider/support/three-cell atlas are OFFLINE
only and NOT selected by V51. Latest user steering on 2 January: WE CAN CONTINUE.
V45/V46 were retained diagnostic stages, not qualified native region activation.

Roma integration passes its first original-boot technical test, but has visual
and performance blockers and is NOT ready or approved:
- Same native fine owner/two atlas cells (-9,-14),(-8,-14), optional fixed 2x1
  window. Original Ostia and Roma height fields and physical authority rectangles
  remain separate. Gap retains original terrain; no extra terrain owner.
- Shared shader dispatch for Roma geometry/water, exact original local 129x129
  field and parent guard, original normal texture/material/paint and source
  showcase/identity-ground exclusions. Source rendering ROI includes Roma.
- Original camera follows the selected footprint, rather than clamping Roma to
  Ostia. Sicily's default 2x2/four-cell policy remains unchanged.
- V46 retains local geographic offsets before source lookup. V47 uses rounded
  double-derived fixed-latitude constants and small-angle sin/cos series as well
  as the V44 stable atan projection; source geography/heights are unchanged.

New qualification (resource/GPU fixtures ONLY, not original-boot region proof):
- Tiber policy **17 checks**, old view retention **15**; both exit 0, certificate
  warning only; sealed **286-input** resource receipts at their 15-23-29 folders.
- V47 Roma GPU **4096 samples**, four group assertions, unchanged 2 m geo /
  0.25 m height thresholds and exact classification: ALL pass, exit 0, certificate
  warning only. **287-input** resource receipt:
  poc-italy-roma-gpu-field/2026-12-30T15-30-04/receipt-resource-v1/receipt.json.
- V47 Ostia regression same **4096 samples/four assertions**, all pass; **287**
  inputs at poc-italy-gpu-field/2026-12-30T15-30-59/receipt-resource-v1/receipt.json.
- V45/V46 first Roma GPU fixtures failed 2123 height samples because literal
  source scanning missed uniforms declared through an include and never enabled
  Roma. Exact failed helpers/logs retained. The corrected reflected-uniform
  fixture found 18 actual V46 height misses; HDR diagnosis maximum 0.595215 m,
  with approximately 1.45 / 0.74 m source-index offsets. V47 fixes precision;
  no tolerance was weakened. The HDR metric is diagnostic, not accepted proof.

**COMPLETED**: actual original-boot Roma integration test, session **52737**:
node godot-prototype/tools/sicily-gpu-run.mjs poc-italy-roma-original-v47
poc-italy-roma-validate.gd --view=campaign --test-audio-dummy
Console .runtime/terrain3d/sicily-island-coast-v2/poc-italy-roma-original-v47-console.log.
The new fixture waits for original startup BEFORE applying poses and checks
actual camera focus/distance, avoiding the old mislabeled overview normal shot.
Six views: Roma, Roma Tiber, Ostia, unmigrated gap, Sicily Etna, Roma return.
It checks actual providers, texture dispatch, 2x1 publication, map identities,
source contacts, original inventories/state and supported actor protocols.
Result: **1136/1136**, exit 0 / known warnings only; sealed **294-input** receipt
at poc-italy-roma/2026-12-30T15-34-13/receipt-v2. Roma/Roma-Tiber/Sicily captures
inspected. Actual Ostia capture has gray/stone-looking sea versus the blue V35
reference: this is an unresolved visual blocker despite passing dispatch checks.
Do NOT call Roma ready from passing technical fixtures.

Controlled original-boot performance diagnostic **289 checks**, exit 0, at
poc-italy-roma-performance/2026-12-30T15-54-52 (unsealed diagnostic): same Roma
1.5 km camera, 24 warmup / 48 measured frames per stage. Native median frame
39.713 ms (~25 FPS), GPU 38.221 ms, bridge CPU 18.713 ms; original source with
bridge 34.701 ms / GPU 16.387 ms / bridge 20.125 ms; source without bridge
20.380 ms (~49 FPS), GPU 18.625 ms. Earlier travel screenshots showed 6-8 FPS;
these are not the controlled steady-state measurements. Target 30-60 remains
unmet; both native fragment work and the bridge need investigation.

Fast native-only water isolation at poc-italy-water-diagnostic/2026-12-30T16-08-55
shows blue water and 273 affected sea witnesses when original geometry is hidden.
UNSEALED: cleanup resumes a freed startup preparation coroutine. It does not
clear the full-scene Ostia blocker. Native private shader uniforms have actual
RenderingServer values that differ from ShaderMaterial's stored values;
near/far and Italy/Sicily shader swaps currently read the stale resource values.
The D3D12 negative control reproduces FOUR transition failures at
poc-italy-water-tracking/2026-12-30T16-22-24; exact source/log archived. Headless
dummy-renderer attempt at 16-22-09 is explicitly unusable for this renderer-state
claim. V48 adds shared read/write helpers for actual private renderer uniforms
(including RID-valued parameters), preserves current tracking at Italy entry,
LOD changes and Sicily return. Fixed D3D12 test **8/8**, exit 0 / certificate
warning only; **286-input resource receipt** at 16-23-08. This is state proof,
not rendered coast acceptance. Roma's 294-input original-boot receipt reverified.

V48 original startup finished and Roma/Ostia producers settled in
poc-italy-water-scene-diagnostic/2026-12-30T16-24-36. Both normal Ostia and
native-only captures still show gray sea: source overlays are not required to
reproduce it. Broad root scan was stopped after this conclusive isolation; exact
helper/console/captures retained, no final acceptance report or clean-exit claim.
The tracking fix does NOT clear this separate native ocean rendering blocker.

Native ocean diagnostic **284 checks**, exit 0, known warnings only, at
poc-italy-ocean-diagnostic/2026-12-30T16-34-45: actual renderer and stored
`poc_italy_rect` / `poc_roma_rect` are ZERO despite active providers and correct
native target/height parameters. This explains ownership discarding the water.
Warmup/source actors held; NOT a full original-boot certificate. Exact helper
and console archived. Earlier 16-31-34 / 16-33-02 failed fixtures are retained:
initially did not await plugin readiness, then bypassed its required boot parent.
Corrected fixture uses real boot and node_added warmup override.

V49 checks actual ownership rectangles before trusting the shader/publication
cache, repairing cleared/restored footprints without republishing native maps.
Corrected negative control fails TWO cache checks; initial fixture omitted its
frame and is invalid, retained separately. Fixed resource test **6/6** at
poc-ocean-ownership-cache/2026-12-30T16-38-28; receipt sealed/reverified.
V49 ocean isolation passes **306/306**, exit 0 / known warnings only, at
poc-italy-ocean-diagnostic/2026-12-30T16-39-15. Current water ownership is present
through Roma-to-Ostia history; all **273/273** visible sea witnesses change when
the original water fragment is restored. Ostia capture inspected: blue water
restored. This skips optional startup warmup and holds source actors, so it does
not by itself close the full-scene defect. Diagnostic helper source/log still
need archival (not an actual-boot acceptance receipt).

V49 full original-boot travel **1,148/1,148**, exit 0 / known warnings only,
at poc-italy-roma/2026-12-30T16-41-54. Sealed/reverified **297-input** receipt.
Original startup, six views, live actors/UI/state/identities, same two-cell atlas,
actual GPU ownership and Ostia ocean disabled/restored comparison pass. Normal
Ostia capture inspected: blue water with original vegetation/UI; prior gray sea
regression resolved in this view/history. All-zoom/material/feature acceptance
still pending. Roma 24-25 FPS, Ostia travel capture 14, Sicily 22; no FPS claim.

Aricia original source preparation passes **8,205** resource checks, sealed and
reverified **287-input** receipt at poc-aricia-source/2026-12-30T16-44-39. Original
N41E12 matches retained actual-boot Aricia anchor when using the same Vector2
focus (initial unquantized fixture 18.2 mm mismatch preserved). 4,096 footprint
samples, max source error 0.00005834 m, exact land-mask parity. Prepared immutable
aricia-source-v1 package only; NO runtime activation/support atlas. 339 water-mask
samples require original Alban lake mesh/levels and source terrain cutouts.
See POC-ARICIA-SOURCE-NOTE.md. Proposed three-cell row remains within four budget.

V49 PBR experiment **296/296**, exit 0 / known warnings only. Median GPU
**38.5165 -> 20.0370 ms**, frame **41.232 / 35.868 / 40.444 ms** (control / skip /
control), **1,440,000 pixels identical**, max RGB difference ZERO. Sealed/reverified
**292-input** actual-boot experimental receipt at
poc-roma-pbr-cost/2026-12-30T16-55-37. This is ~28 FPS overall, not 30-60 acceptance.

V50 adopts that same Roma-only PBR branch (default enabled), retaining native
geometry/normal/tangent setup and complete original material response. It also
adds exact static encoded-coast frustum reuse only while actual source-camera
transform AND projection are unchanged. Transform/projection/near/far changes
invalidate it and new chunks are evaluated. Resource regression **13/13**, sealed
and reverified **288-input** receipt at poc-coast-view-cache/2026-12-30T17-02-23.
V50 combined test fails ONE of 301 gates: cache gain 4.62% (< fixed 5%), despite
pixel identity and GPU savings. Exact diagnostic at poc-roma-pbr-cost/2026-12-30T17-03-37
retained and unsealed. V51 avoids redundant protocol/bounds lookup for already
qualified static coast IDs, keeping shadow-state and exact view invalidation.

V51 combined test **301/301**, exit 0 / known warnings only, at
poc-roma-pbr-cost/2026-12-30T17-10-17. Sealed/reverified **295-input** receipt.
GPU **38.0405 -> 19.7570 ms**; four frame medians **39.512 / 29.366 / 27.745 /
39.117 ms** (original, PBR only, PBR+cache, original return). Thus ~36 FPS in
this controlled Roma view; no all-view or whole-Italy FPS claim. **1,440,000 pixels
identical / max RGB difference ZERO**; no tolerance changed. Captures inspected.

V51 rendered coast-cache comparison **327/327**, exit 0 / known warnings only,
at poc-coast-view-render/2027-01-02T09-35-33. Twelve camera positions across all
four focus edges, **ZERO RGB difference** at every pose, stable original control,
same original camera/state and bounded native residency. **315-input** receipt
sealed/reverified. West and north cached captures inspected. This proves cached
versus uncached equality with source producers/clock held, not live streaming.

VISUAL FOLLOW-UP: the held north-edge capture shows staircase-like coastline
and an offset shore strip. It is identical in cached/uncached controls, so is not
introduced by the cache, but must not be called visually accepted. Reproduce the
same north pose with LIVE settled coastal producers and compare original POC
baseline before deciding whether this is a held-producer artifact or a source
frontier/shoreline-mask defect. Keep this ahead of regional visual acceptance.

V51 actual terrain pan **455/455**, exit 0 / known warnings only, at
poc-italy-frontier-pan/2027-01-02T09-41-01. **9,096 visible land witnesses / ZERO
missing**, twenty poses/forty frames, query/residency identities and offscreen
eviction/return pass. **299-input** receipt sealed/reverified; east isolation
capture inspected. Fixture applies the starting pose AFTER startup; eviction
target is genuinely unmigrated (12.9,42.05), instead of now-migrated Roma.

V51 optimization has scoped performance, material-pixel, rendered coast-cache
and terrain-pan proofs. Checkpoint/commit/push this qualified milestone, preserving
the explicit unfinished north shoreline / all-view / whole-Italy requirements.
RUNNING session **49545**, poc-italy-north-live-v51, helper
tools/poc-italy-north-normal-validate.gd: same observed north pose with LIVE settled
terrain/coast/actor producers at 8 and 3 km. Do not change bound source during it.
Then run the same helper with --poc-plugin-baseline for a fresh original-renderer
reference, and inspect both before choosing a shoreline correction. These are
diagnostics, not visual approval. Whole mainland Italy remains incomplete.

Initial PBR experiment at poc-roma-pbr-cost/2026-12-30T16-49-44 failed before
measurements: a comment-based shader marker was absent. Exact helper/console
archived; no GPU result/adoption. Corrected helper finds code tokens and saves
both generated shaders BEFORE startup preparation. Candidate construction now
passes (SHA f62685f2d15ba067681c576c24501f391c70755b68d33d4d7bd96e89a986c42b).

Aricia OFFLINE support is newly prepared, NOT bound by V50:
- aricia-shared-v1 cold reload **529 samples**, max error **0.00006091394494 m**;
  exactly cells (-8,-14),(-7,-14), 16 m support, original detail stays authoritative.
- tiber-shared-v2 composes disjoint original Ostia/Roma/Aricia ROIs into exactly
  three cells (-9,-14),(-8,-14),(-7,-14), fixed 3x1 row; cold reload **768** checks,
  exact control values and max RF round-trip error ~6e-14 m. No extra terrain owner.
- Both builders/verifiers exit 0 / certificate warning only. Exact logs archived
  under each prepared package's logs directory.
- Prepared original parent source wrapper, Aricia provider and three-cell loader
  pass **3,138 resource checks**, zero original height error, lake-mask coverage,
  bounded selection and activation/residency/closing guards. **306-input** receipt
  sealed/reverified at poc-aricia-provider/2026-12-30T16-59-36.
- None is instantiated by V50. GPU dispatch, original lake cutouts/levels and
  feature preservation are NOT integrated yet. Qualify before activation claims.
- Prepared GPU dispatch now passes **4,096 samples / five group assertions**:
  geography <=2 m, height <=0.25 m, exact source land/lake mask, including **112**
  lake-mask points; missing-dispatch negative control has 112 height failures.
  Exit 0 / certificate warning only at poc-aricia-gpu-field/2027-01-02T09-40-21;
  resource receipt sealed/reverified. This uses a fixture-only dispatch insertion;
  active V51 remains unchanged. Original-scene lake cutouts/features remain open.

Next actions:
1. V49 resolves reproduced Ostia coastal water/state-history defect in the tested
   normal view/travel history. Continue measured performance and all-zoom checks.
   Reverify the sealed Roma receipt and inspect remaining captures. If a bound code
   fix is required, create V48+ instead of modifying immutable V47. Do not change
   source during an active hashed run. Seal only with clean exit/log, actual
   view captures inspected and appropriate scope. Current test is not all-zoom,
   full rendered land/material/feature acceptance or a whole-Italy certificate.
2. Qualify Roma rendered land/pan/zoom, material/paint/river interfaces and existing
   features/contacts; rerun Ostia/Sicily transitions as needed. Change the old pan
   test's eviction target from now-migrated Roma to e.g. 12.9,42.05 before using it.
3. Checkpoint and commit/push the qualified milestone (authorization persists).
   Continue Aricia and remaining mainland sections, no extra approval stops.
4. Native vegetation/pop-in/FPS, river presentation and whole-Italy acceptance
   remain unfinished. Notify user for approval only when the full Italy block
   is implemented and verified; islands remain separate.

Atlas import precision correction: immutable cold manifest records maximum
1.7763568394002505e-15 m (JSON float round trip), printed as zero in the initial
log. Runtime gate uses the existing cold verifier's <0.00001 m limit. No source
map or completed validation was changed. Prior zero wording is rounded history.

## Historical V44 frontier checkpoint (superseded above)

User: continue **all mainland Italy as ONE implementation/approval block** and
notify them when the whole block is ready. Latest steering: GO. Work only in the
original POC launched by .\godot-prototype\run.ps1 -View etna. No subsection
approval stops; no subagents. Preserve original live actors/state/identities,
shared terrain authority and Sicily's provisional approval/vegetation exception.

Active runtime **V44 / 257 bindings**. Last pushed commit **4f98f8f4** (V35).
All 30 December work is currently uncommitted. Whole Italy is NOT complete or
approved. Current implementation is still the initial Ostia witness only.

Implemented in this working milestone:
- Fixed 512 m join inside Ostia's existing bounds, using actual original N41E12
  heights/mask/normals. Original 8 m interior remains unchanged. SAME fine owner,
  four-cell limit, shared CPU geometry/water query field.
- Italy opts into frustum residency beyond focus-only bounds; offscreen eviction
  and true focus-owner precedence retained. Sicily selection policy unchanged.
- Complete original material response at the join, including zoom transitions.
- V44 fixes GPU inverse projection using a stable latitude increment / small-angle
  atan series. Earlier GPU asin lookup drift exceeded 100 m at an edge point.

Verified evidence (under godot-prototype/evidence/terrain3d):
- V44 original-boot close material: **381/381**, nine rendered witnesses, maximum
  RGB-vector difference **0.01972406** (unchanged limit 0.05), exit 0 / known
  warnings only. **269-input actual-boot receipt** at
  poc-italy-frontier-material/2026-12-30T11-44-25/receipt-v2/receipt.json.
  V43 also passed/sealed; V40/V42 failures preserved. East V43 native/reference
  captures inspected; V44 east native and overview startup captures inspected; the file named
  normal-estuary.png remains the original startup overview, not an estuary
  feature certificate. Future normal-view fixtures must wait for startup BEFORE
  applying their review pose, then verify the actual camera pose.
- V44 GPU arithmetic fixture: **4096 samples**, four group assertions, all pass
  fixed 2 m geo / 0.25 m height and exact classification. Exit 0 / certificate
  warning only. **264-input resource-only receipt** at
  poc-italy-gpu-field/2026-12-30T15-11-17/receipt-resource-v1/receipt.json.
  Negative-control V42 fails 4096 geo / 916 height / 22 class samples. An earlier
  V44 passing report lacked the resource-only entry prefix and remains unsealed;
  no report was rewritten and no gate was relaxed. V43's 1323 geo misses retained.
- Original frontier source: **9673** resource checks / 223-input receipt; normals
  **33288** / 239 inputs; view residency **15** / 222 inputs.
- Earlier V39 actual pan **403**, 9096 visible witnesses / zero missing pixels,
  247-input receipt independently re-verified. **V44 pan passes 430/430**,
  9096 visible witnesses / zero missing pixels at 20 poses / 40 frames, exit 0
  / known warnings only. Sealed/re-verified **274-input actual-boot receipt** at
  poc-italy-frontier-pan/2026-12-30T15-11-35/receipt-v2/receipt.json. East/west
  isolation captures inspected. This holds actors/oceans/UI and does not certify
  full feature/normal-view continuity or whole Italy.

Roma preparation only, NOT selected / active / live: original source **10527**
resource checks (249-input receipt); native support cold verified (440 samples);
two-cell shared Ostia/Roma atlas cold verified (512 samples, zero import error),
shape 2x1 in cells (-9,-14),(-8,-14). Prepared provider fixture **810** passed
(256-input receipt), and new atlas loader code is being qualified. Its initial
fixture failed strict JSON float-array equality, was archived, and terminated
by its 90 s timeout. Corrected loader/provider fixture passes **814 checks**,
exit 0 / known certificate warning only, sealed **285-input** resource receipt
at poc-italy-roma-provider/2026-12-30T15-14-56/receipt-resource-v1/receipt.json.
Provider/atlas/shader code exists but is NOT bound by V44. Do not call Roma live.

Next concrete actions:
1. V44 material, pan and GPU-field receipts are sealed and re-verified. Roma
   loader is resource-qualified. Finish checkpoint/commit/push now.
2. Commit and push the verified frontier milestone
   (already authorized; do not ask again). Keep failed diagnostics immutable.
3. Integrate Roma through the SAME two-cell atlas/fine owner: optional fixed 2x1
   window, disjoint source ownership/providers, shared GPU height dispatch and
   original material/paint/feature exclusions. Preserve original feature nodes.
   Change the pan fixture's unowned eviction target from Roma before activation.
4. Verify actual original-boot Roma/Ostia/Sicily transitions, original features,
   geometry/contacts, pan/zoom/material/water and budget. Then Aricia and the rest
   of Italy. River presentation, vegetation pop-in/FPS and all-zoom visual quality
   remain open; whole-Italy approval only after its complete block is ready.

## 30 December implementation history

30 December continuation: user asks to keep working and notify them only when
**all mainland Italy** is ready for their review/approval. No subsection approval
stops. Last pushed baseline is `4f98f8f4` (V35). Active working candidate **V44**,
**257 bindings**, adds a fixed **512 m** frontier inside Ostia's existing bounds.
The original 8 m texture/interior stays unchanged; CPU and GPU use the same
original N41E12 mesh heights/land mask in the frontier, including the native
water dry-land test. It does not depend on zoom or camera distance.

Original-source qualification passes **9,673 resource-only checks**, exit 0,
known certificate warning only: maximum actual original sampler error
**0.00005957 m**, difference from all 256 recorded original-boot outside samples
**0.000003676 m**, zero joined-edge source error. Sealed **223-input** receipt at
`poc-italy-frontier-source/2026-12-30T09-53-54/receipt-resource-v1/receipt.json`.
The initial resource run has a log-directory permissions warning and is unsealed.
This is not active rendered continuity proof. `poc-italy-frontier-v36` completes
750 checks with two source-scenery settling timeouts (west/east), exit 1, unsealed
at `poc-italy-frontier/2026-12-30T09-56-22/`. All 256 boundary comparisons pass:
maximum exposed step **0.000003676 m**, zero source-mask classification changes.
The four full-scene edge captures, exact helper and console are retained. East
was inspected: height continuity is improved but a material-tone boundary remains
visible. Do not call the witness visually finished. The water comparison avoids
treating the original positive CPU seabed clamp as visible land.
Italy remains incomplete/unapproved; the user is not yet being asked to review.
The resource-only visible-residency regression also confirms the current policy
unloads a patch when the focus crosses each of its four edges even though its
terrain is still in the camera frustum: **four failures / 11 checks** at
`poc-italy-view-residency/2026-12-30T10-01-18/`, exact source/console retained,
unsealed. After V36's edge proof, repair opt-in Italy view retention under a new
immutable runtime revision, retaining real-focus-owner precedence, Sicily policy
and the four-region budget. V37 now implements explicit Italy frustum retention
and clamps its retained clipmap focus to the patch. The unchanged fixture passes
**15 checks**, exit 0, sealed resource-only receipt under `poc-italy-view-residency/`.
`poc-italy-frontier-pan-v37` completes **389 checks with eight failures**, exit 1,
unsealed at `poc-italy-frontier-pan/2026-12-30T10-12-32/`. Residency, identities,
authority, offscreen eviction/return and original state all pass. West's shallow
water-focused view misses 3-4 of 467 land samples on its distant silhouette
(unchanged fixed tolerance two); other edges pass. Preserve exact source/log and
captures. V38 tried tracking nearest land for water-focused clipmap density,
and adds a CLOSE frontier material match using the original PBR function,
textures and per-vertex source normals. Source normals pass **33,288 checks**
against the original mesh attributes, exit 0, maximum packed-normal difference
0.00009468; sealed resource-only receipt at
`poc-italy-frontier-shading/2026-12-30T10-20-42/receipt-resource-v1/receipt.json`.
This is not yet rendered material matching proof or far-zoom matching.
`poc-italy-frontier-pan-v38` completes **403 checks with eight failures**, exit 1,
unsealed at `poc-italy-frontier-pan/2026-12-30T10-19-31/`. Missing-pixel examples
show the three points at (430,340), (440,344), (434,351) are covered by the original
Canvas Ligurian flag icon. These were test occlusion, not evidence of missing
land/LOD. V39 removes the speculative nearest-land targeting and preserves V37's
original/clamped geographic focus. The isolation test now hides Canvas layers,
keeping exactly the same points and tolerance. `poc-italy-frontier-pan-v39` passes
**403/403**, **9,096 visible land witnesses**, **zero missing pixels**, 20 poses /
40 frames, exit 0 with clean log beyond known warnings. Its **247-input receipt**
is sealed at `poc-italy-frontier-pan/2026-12-30T10-26-57/receipt-v2/receipt.json`.
Actual original-camera residency, identities, query agreement, offscreen
eviction/return and model state pass. Source actors/oceans/Canvas UI are held
only during the isolation; this is not full feature/UI or whole-Italy proof.

The material-reference diagnostics remain FAILED and unsealed. The interrupted
10-33-25 run retained a freed source node; its exact helper/log remain archived.
The repaired V39 10-38-03 run completes 262 checks with five failures (three
colour witnesses, insufficient total count). V40 10-45-56 adds AO parity and
denser witnesses but completes 268 checks with nine failures: all nine colour
witnesses exceed the unchanged RGB-vector tolerance 0.05, maximum 0.1793097.
AO did not solve the mismatch. Both reports/captures are diagnostic history,
not accepted material continuity. V40 exact helper and console are retained.
A minimal GPU probe confirms material-active=true and expected scope/texture
parameters reach RenderingServer. The actual-boot channel diagnostic reveals
that the held fixture kept overview camera_distance=1100 in live originals
and global political_blend=1 after moving close. Source-channel shader swaps
also do not update permanent live bindings, so those channel captures are
unaccepted diagnostics. Exact source/log retained separately. A camera-only
retry was interrupted before comparison after this was identified. The corrected
V40 fixture applies both live/original camera controls and original political
update: 298 checks / eight colour failures, maximum 0.1447515. Preserve it.

V41 replaces the partial close-PBR match with the complete original terrain
fragment response inside the SAME fixed band: ecology, normals, relief,
shore response, Roma paint and political response, including near/far fades.
It evaluates original material only; ownership/height are unchanged. Minimal
RTX 3060 compile/draw passes with only known certificate warning. V42 limits
uniform copying to the intersection of actual source/native declarations.
257 immutable bindings include the added original shader include closure and
material inputs. Actual original-boot matched material proof is RUNNING as
poc-italy-material-full-response-v42, with corrected held-view controls.
Do not seal or call material matching complete before its result.

V42 actual material proof completed 381 checks / eight colour failures,
maximum 0.1447515, effectively unchanged. Exact helper/log retained. A fast
native fixture then identifies the primary defect: the shader inverse latitude
is off by >0.001 degree (over 100 m) at one edge point, displacing source height
and material lookup. A single Newton refinement of asin/atan against the same
forward spherical relation repairs the known-point test and restores native
coverage at its three projected witnesses. V43 implements that correction in
the Italy detail function only. The material response uses corrected source-UV
geography while retaining original coast_geographic semantics for the original
coast/political controls. Original source assets / Sicily projection routines
are unchanged. V43 actual-boot material proof is RUNNING as
poc-italy-material-projection-v43. Next run new prepared
tools/poc-italy-gpu-field-validate.gd, a 4096-point GPU arithmetic regression
with immutable V42 as negative control (2 m geo / 0.25 m height tolerances and
exact classification). V43 original-boot comparison now passes 381/381, nine actual rendered colour
witnesses, maximum RGB difference 0.01975944 against unchanged tolerance 0.05.
Clean exit/log beyond known warnings; sealed/re-verified 269-input receipt at
poc-italy-frontier-material/2026-12-30T11-39-13/receipt-v2/receipt.json.
East native/reference captures inspected: previous hard edge is gone at this
close pose, though the interior remains a different native material.

GPU arithmetic V43 11-42-37 fails one of four group assertions: all 4096 height
samples pass 0.25 m and classification matches exactly, but 1323 positions exceed
the unchanged 2 m geographic bound. Failed exact source/log retained. V44 avoids
absolute-asin cancellation: stable latitude increment plus small-angle atan
series and corrected fallback. GPU 11-44-11 passes all 4096 samples and four
group assertions; baseline V42 control fails 4096 geo / 916 height / 22 class.
No tolerance was raised. This passing report remains unsealed because its entry
label lacked the resource-only prefix required by the resource sealer. The
completed report is retained; the prepared helper now explicitly labels its
GPU arithmetic resource-only and includes the base assertion helper hash.
Rerun after current GPU job, then seal. V44 actual-boot material comparison is
RUNNING as poc-italy-material-precise-v44. Active runtime V44 / 257 bindings.

V39's passing pan receipt has been independently re-verified: 247 inputs.

Roma preparation is resource-only, NOT active/runtime/live:
- roma-source-v1 retains 16,641 actual original vertices, 1.5x presentation,
  parent morph and effective normals. Source qualification: 10,527 checks,
  exit 0, maximum local 0.000007471 m / parent guard 0.000003620 m, sealed
  249-input resource receipt. No donor substitute.
- roma-shared-v1 support imported/cold-verified in original shared frame at
  16 m / native region size 2048: one cell (-8,-14), 440 samples, maximum
  import difference 0.000003797 m. Region size must be set after initialization.
  Failed initialization builder/log retained under poc-italy-roma-build/.
- tiber-shared-v1 composes disjoint Ostia/Roma support ROIs into SAME two
  native cells (-9,-14),(-8,-14), shape (2,1). Cold verification passes all
  512 height/control samples, zero height difference, exit 0, known certificate
  warning only. Immutable manifest complete; not bound/selected by runtime.

Prepared Roma provider / shader include added but not bound to runtime. The
provider fixture passes 810 resource checks against the two-cell atlas, sealed
256-input resource receipt. Exact native-coordinate source agreement is zero;
geographic round-trip height difference is 0.0038821 m (Vector3 X/Z quantization
at this origin approximately 16/31 mm), separately bounded to 10 mm. The initial
1 mm geographic-round-trip fixture failure is retained and explained; no product
sampling was changed to satisfy it. Shader include needs actual GPU integration.

Next concrete action: finish V44 material proof, inspect captures and seal only
if clean, preserving failed records and tolerance. Checkpoint/commit/push, then integrate
Roma through the SAME fine owner using two-cell atlas and disjoint shared
surface providers. Extend optional window shape without changing Sicily's
policy. The pan test's offscreen target currently uses Roma and must move to
an unowned/offscreen location when Roma activates. River, Aricia, rest mainland,
vegetation/FPS, all-zoom presentation and whole-Italy approval remain open.

## Previous verified milestones

Italy implementation in progress, 29 December: active runtime candidate **v35**,
210 bound inputs. First Ostia witness now joins the existing geographic fine
dataset selection, sharing its four-region owner rather than adding a second
fine terrain. New disjoint development-candidate authority support retains Sicily
and leaves unmigrated providers unchanged. Native/source ownership clips use the
same active Ostia rectangle. Original world, camera, actors and state remain.
V31's 993 functional assertions pass, but capture inspection finds missing water
and its shutdown log has a pending coast coroutine. It remains unsealed diagnostic
history. V32 restores native water and retains the original 8 m height field;
its actual-boot 1,003 checks pass with clean exit/log beyond known warnings.
Capture inspection still finds wave rendering over dry lowland. V33 masks its
near water with the SAME authoritative 8 m field. `poc-italy-ostia-v33` passes
**1,006/1,006**, clean exit/log beyond known warnings. Its **219-input receipt**
seals and re-verifies at `poc-italy-ostia/2026-12-29T21-18-15/receipt-v2/receipt.json`.
Estuary, Sicily Etna and Ostia-return captures were inspected: native water is
present and dry lowland is no longer covered by wave rendering. The existing
straight original river ribbon remains a known presentation limitation.

The original proposed 8 m regrid into Sicily's shared origin exceeded the installed
Terrain3D region map extent. The failed `ostia-shared-v1/stage.json` has zero native
regions and is diagnostic only; no accepted manifest exists for it. Do not retry
or label it usable. A new **ostia-shared-v2** derivative uses explicit **16 m**
resampling from the existing 8 m donor, with two 2048-pixel native regions inside
the supported grid. Cold verification passes **1,089 samples**, maximum recorded
error approximately 1e-14 m against its sampled input. This proves saved import
parity, not parity with the original 8 m surface or visible quality. Resource-only
comparison rejects downsampling as the actual surface: 22.069 m maximum difference
and five material land/water sign changes. Keep that failed report unsealed.

The repair uses the 16 m native tiles ONLY for support/residency. A new immutable
`ostia-detail-v1` stitches all **4,194,304 original 8 m vertices**, cold-byte-equal,
into a 16 MiB height field driving both native shader vertices/normals and shared
CPU queries. Native near geometry aligns to the original grid. The final-source
qualification passes **48,394 checks / 48,387 positions**, **zero** sampled sign
changes, maximum difference **0.0000087023 m** from the installed donor sampler.
Its explicitly resource-only **215-input receipt** seals and re-verifies at
`poc-italy-detail/2026-12-29T21-19-16/receipt-resource-v1/receipt.json`.
The two native support regions occupy 96 MiB of raw maps before GPU copies/other
overhead, plus this 16 MiB field. No FPS target is met by these results.

Headless authority and existing detail-policy regressions pass on final source.
Rendered-land qualification now also passes: `poc-italy-land-clips-v33`,
**395/395 checks**, 418 buffered source-field land points, 22 poses / 44 frames
from **1.4 to 2,800 km**. At most one missing sample per frame (fixed tolerance
two); the same resident region identities remain across zoom. Exit 0, clean log
beyond the known certificate/source-image warnings. Its **239-input receipt**
seals and re-verifies at
`poc-italy-land-visibility/2026-12-29T21-54-21/receipt-v2/receipt.json`.
Close estuary and far city isolation captures were inspected. Source actors and
native oceans are hidden only in this diagnostic; normal water/feature proof is
the separate 1,006-check actual-boot run above.

Preserve all three failed isolation runs and exact helper sources/logs at
`poc-italy-land-visibility/2026-12-29T21-27-22/`, `2026-12-29T21-34-49/` and
`2026-12-29T21-40-54/`, unsealed. The isolation harness paused the world but kept
the startup overview near clipping plane at close poses. Applying the exact
existing `world.gd::_process` distance-dependent near/far policy fixes that test
setup. Hue-based antialias recognition and callback cleanup were also corrected.
Runtime remains V33: no production camera/terrain changes for these retries.

Next concrete implementation action: qualify the original POC's neighboring
height/coast sources and author an immutable terrain-frontier join that preserves
the present interior field and shares CPU/GPU authority. Inspect all four joins
and travel before extending to Roma/Aricia through the same bounded owner.
The native integration milestone is committed and pushed as `266a4883`.
The subsequent actual-boot perimeter audit fails seven of 744 assertions at
`poc-italy-ostia-seams/2026-12-29T22-00-59/`, unsealed with exact source/log/four
captures. Raw underwater comparisons include the original height clamp, but
exposed points still differ up to **15.5752 m east / 23.9385 m north**. The west
capture shows a sharp native/original water shading boundary. These are OPEN.

Candidate **v35**, 210 bindings, completes the scoped west-water repair:
Italy retains the native ocean clipmap but uses campaign water shading; Sicily's
near material is restored on return. The v34 full-scene diagnostic was stopped
after its initial Ostia/estuary captures. A fast resource-only regression exposes
a v34 parameter-restoration bug when Italy
changes from far to near before returning to Sicily: saved native values must be
restored rather than reading defaults through the far shader. V35 fixes that and
preserves current clipmap tracking; the resource-only fixture regression passes,
exit 0, known certificate warning only. Logs/exact test helper are retained under
`poc-italy-water-state/2026-12-29/`. Preserve V34 as a diagnostic revision.
`poc-italy-water-join-v35` passes **269/269**, exit 0, clean log beyond known
warnings. Its **222-input receipt** seals and re-verifies at
`poc-italy-water-join/2026-12-29T22-15-48/receipt-v2/receipt.json`. Five views
retain original camera/actors/state. Seven paired west-boundary colour probes
before and after travel show maximum RGB-vector step **0.002133**, below the
fixed 0.04 floor/adjacent-variation limit. West, estuary and Sicily-return captures
were inspected: west water shading is continuous; native Sicily near-water
shader identity and four parameters are restored. Terrain frontier discrepancies
and the existing river ribbon remain open. The older field/land/integration
receipts above are explicitly V33 evidence; V35 changes water state/shading only.

The subsequent resource-only proposed-parent comparison at
`poc-italy-frontier-parent/2026-12-29T22-24-31/` fails **two of 504 checks**.
The central-Italy 100 m native parent matches north/west, but exposed boundary
differences remain **8.7381 m east / 82.6385 m south**. Keep it unsealed and do
not adopt that parent alone as a seam repair. The original Ostia 25 m donor is
only 12.8 km wide, so it also cannot cover this whole 16.352 km witness boundary.
Use the actual neighboring original sources for the next join qualification.
Do not reuse the rejected 16 m approximation as the authoritative surface. The
original straight river ribbon, outer seams, Italy vegetation and the remaining
mainland coverage are still open. Whole Italy remains incomplete and unapproved;
no 30–60 FPS or vegetation-pop-in fix is claimed.

Latest user steering, 29 December: **mainland Italy is one migration/approval
block, separated by landmass**, and **research TreeGen Studio first**. This
supersedes separate Latium/Campania/etc. acceptance stops. Their source coverage
and witness requirements remain internal Italy checks; Sicily, Sardinia, Corsica
and other islands remain separate. See [the Italy block](POC-ITALY-MIGRATION.md).

The initial [TreeGen Studio research](TREEGEN-STUDIO-RESEARCH.md) is complete.
Pinned v2.31.0 official docs/source and a Godot render were inspected. It is a
promising asset source, but stock Godot LOD switches toggle visibility without
cross-fade; importer output is individual scenes rather than Terrain3D batches.
The documented engine test used Godot 4.8, versus our 4.7.2. No local compatibility
or performance trial was run, and nothing was installed/adopted. Keep our terrain,
source ecology and native instancing. Pop-in remains unresolved; do not prescribe
a new GPU. Continue the Italy block from the concrete action above.

Latest user decision, 29 December: **Sicily approved for now so work can proceed
to the other regions.** This supersedes the Sicily-only hold below. Approval is
provisional: the user still reports severe vegetation pop-in on an RTX 3060.
Do not treat that as resolved, blame the GPU or require a hardware upgrade.
Continue the original-POC migration with **mainland Italy as one block**,
starting in the Tiber / Roma / Ostia / Aricia section and preserving Sicily.
See [the approval and deferred vegetation issue](POC-SICILY-APPROVAL.md).

Latest visual requirement: vegetation must suit each region's terrain and look
visually appealing, not merely render through a plugin. User supplied a YouTube
reference starting at 0:38; the web tool could not access it, so no claim of video
inspection or visual matching is valid. A clip/screenshot would allow comparison
without blocking the regional migration. Keep RTX 3060 as the working target.
The earlier TreeGenStudio reminder ("treegeenstudio" in the user's message)
has now been actioned as research first, per the latest steering above. Adoption
and a local asset trial remain pending; continue Italy after this research.

Latium baseline milestone is complete. `poc-latium-baseline-v1` passes **228/228**
in the actual original boot with unchanged Sicily v30: Roma, Ostia, Aricia,
estuary and corridor captures, unchanged state and original providers. Clean exit
and console beyond known certificate/source-image warnings. Its **196-input
portable receipt seals and re-verifies** at
`poc-latium-baseline/2026-12-29T17-38-45/receipt-v2/receipt.json`.
All five captures were inspected; the estuary includes flat cyan water areas and
a straight river ribbon that must be explicitly checked during native integration.
Sampled capture FPS is 24-29 on the RTX 3060, not a performance acceptance test.
The read-only donor audit passes payload integrity for seven donor
groups / 61 inputs at `poc-latium-donor-audit/2026-12-29T22-39-49/audit.json`.
Two historical environment source bindings differ (`northern_italy_world.gd`);
they do not invalidate the frozen payload hashes or certify current live parity.
Donor parent/coast origins differ from the shared Sicily origin by non-grid-aligned
metre offsets, and older detail resources use 100 metres per render unit. A new
qualified, regridded derivative is required; translating Terrain3D nodes or copying
frozen actors over live settlements is not an acceptable integration.
Next: qualify/regrid the Ostia coastal ground into the shared frame under a new
immutable derivative, then integrate a source-aligned shore/estuary witness in the
same original camera/world. Existing donor manifests
are resources, not live POC regional implementation. Retain all identities and
shared authority. See [the Latium work record](POC-LATIUM-MIGRATION.md).

Previous steering, superseded by the provisional approval above:
Latest user steering: **stay on Sicily until zoom pop-ins and disappearing
landmass are resolved before moving to another region**. This takes priority
over the proposed FPS optimization pass. Reopen Sicily continuity acceptance;
older settled-view reports remain scoped history, not proof of continuous zoom.
Work in the actual original `run.ps1 -View etna` boot. Candidate v30 now passes
70,212 full-scene continuity checks and 509 rendered-land checks, each with a
sealed 221-input receipt. Zero sampled land points are missing in the final
64-frame / 32-pose sweep. The repair is ready for user review; keep Sicily active
until accepted. Preserve the shared terrain authority and original game.

29 December vegetation refinement is implemented and ready for review. The user reviewed Sicily as
"not bad" and requested replacement of its low-quality vegetation with plugin
vegetation. Keep the original POC command and existing Sicily terrain/water.
Terrain3D supplies the native instancer; this checkout's plugin demo does not
bundle tree models. The project's detailed regional tree assets now render through
that instancer, retaining original scatter anchors, species and exclusions,
with distance LODs and a Sicily-only ownership mask. The v21 terrain/water
evidence remains intact. Candidate v26 passed 184,253 assertions in six actual
original-boot views and has a re-verified 193-input portable receipt.
Next: user review of the actual original POC; vegetation Approved remains open.
See [the vegetation milestone](POC-SICILY-VEGETATION.md) for evidence and limits.

**Latest user correction: upgrade the original POC in place, region by region.**
The destination is `.\godot-prototype\run.ps1 -View etna`, not the separate
continuous build. Keep the POC's actual game/detail/features and bring in the
working plugin systems from the other builds. Sicily first, then Italy/Latium.
Read [POC-IN-PLACE-MIGRATION.md](POC-IN-PLACE-MIGRATION.md) before implementation.
Sicily's POC implementation is complete and ready for review; Approved stays open. The earlier completion
claim applied to the wrong build and is withdrawn for the requested migration.
Do not redirect the POC command to the separate renderer as a substitute.

28 December latest correction: **Sicily first, then Italy / Latium.** The main
[regional tracker](REGIONAL-QUALITY-CHECKLIST.md) now lists each geographic region
with independent **Implemented** and **Approved** columns plus progress/evidence.
Implemented means complete regional integration and technical quality verification;
Approved means the user's explicit acceptance of that region's reviewed result.
Existing native coverage is partial progress, not whole-region completion. Keep
Sicily's previously accepted native ground/ocean/coast baseline and the verified
Etna repair; restore remaining POC detail in Sicily before proceeding to Latium.
The tracker separates those completed components from unfinished whole-island
work. This correction supersedes the Italy-first order in the paragraph below.

28 December earlier user steering supersedes Thrace-first coastal refinement and the older
coverage-first priority: use `.\godot-prototype\run.ps1 -View etna` as the original
POC detail/game reference. Work region by region, **Italy / Latium first**, starting
Roma -> Ostia -> Aricia. Water, coastline and cliffs must use the existing native
plugin pipeline and attain the accepted Sicily appearance in
`.\Open-Continuous-Campaign.cmd`, while preserving each area's source geography
and the POC's overall detail. Sicily is the coast/water/cliff rendering reference,
not a replacement geography for Latium. Reuse the working native infrastructure;
no restart, extra launcher or automatic original-renderer fallback is authorized
by this steering. Preserve one visible ground owner and shared query authority.
Read [REGIONAL-QUALITY-CHECKLIST.md](REGIONAL-QUALITY-CHECKLIST.md) for the complete
work-area/source/presentation checklist and per-region completion gates. Existing
coverage records do not check off visual quality. Capture and accept a small
Latium section before widening the quality pass.

15 December launcher steering: keep only the original reference/POC launcher and
one launcher for the new native map. Do not create further regional/fullscreen/
preview entry points. Root `Open-Italy-Sicily.cmd` remains the reference and
`Open-Continuous-Campaign.cmd` remains the new map. The existing original
`godot-prototype/run.ps1` command runner is retained for compatibility.

15 December correction supersedes automatic renderer fallback: the user reports
that orbit/pitch changes break the native view and expose old rendering, and again
requires the original map as a reference rather than an underlying visible map.
Stop optimizing the hybrid handoff as the destination. Implement one native visual
world/camera with native context beyond regional coverage; original UI/state and
identities remain reference services. Do not restore original terrain for orbit,
menus or pending work. Verify arbitrary pitch/yaw, not only fixed-angle panning.
Full shared fine ownership and feature/contact migration are still required;
removing fallback alone must not be called a completed migration.

14 December follow-up: the user prioritizes **whole-map coverage and connection
before regional cleanup**, as with the original map. Existing plugin regions may
need visual edits; retain their accepted visuals and defer that polish while
assembling one navigable campaign landscape. The former integration launcher
opened the original campaign with conditional native regional presentations;
the native visual owner replaces that hybrid rendering policy on 15 December.
Fine regions still load geographically, so do not present this as completed
shared fine-tile streaming. The newer verification is recorded in
the current checkpoint; the 66-check run below is the earlier integration baseline.
Next implementation work remains shared ground ownership and continuous coverage,
starting Sicily/Strait/southern Italy, then connecting the prepared regions and
filling missing original-map geography. Preserve gameplay/state/identity contracts;
coverage-first does not authorize incorrect picking or building contacts.

14 December steering supersedes separate-viewer expansion: integrate the accepted
native regional work into **one continuous original campaign map**, then fill
missing geography inside that map. Start Sicily -> southern Italy -> central
Italy. Preserve the original campaign UI, camera/navigation, settlement identities,
building model and saves; the former original-renderer fallback is superseded by
the 15 December reference-only correction. Separate regional viewers remain
diagnostic tools, not the destination.
Do not continue southern Hispania viewer expansion as the next priority.

8 December latest authorization: the user loves the accepted native Sicily view
and authorizes better trees plus regional expansion: Italian peninsula next,
then Greece, Anatolia, then all original-map regions. This supersedes the prior
Sicily-only limit below. Preserve the successful native metre-space plugin
ground/ocean pipeline and original details/identities; do not restart the rejected
kilometre-scaled replacement map. No sub-agent delegation requested.

Latest steering: the user accepted the native Sicily coast/water look and asked
for the original Sicily map's level of detail plus fullscreen and normal window
controls. Preserve the accepted native ground/ocean baseline. Sicily only.

Previous steering: **Sicily only, actual Terrain3D ground and demo ocean**. Bookmark
the current FFT water, target the demo's graphic quality on high rocky coasts,
and retain inshore wave/wash behavior on sandy shores. The user explicitly rejected
texture-only changes and repeated standalone whole-world expansion. Start with
real Sicily coastal geometry and compare actual GPU views with the demo.

7 December steering supersedes the expansion priority below: the user accepted
upgrading the original campaign in place and said **focus on Italy and Sicily**.
Keep the original game, source coasts, ocean, geography and features; reuse useful
Terrain3D work. Do not continue bulk expansion of the separate map as the priority.

Migrate the existing campaign, all settlements and current features to the
accepted Terrain3D visual direction, region by region. Current priority: the
whole 3D map through Italy, Sicily, Anatolia, Africa and the eastern work areas.
The user explicitly requires a shared terrain elevation authority, regional
manifests, preservation of all menus
and implemented features, and a checkpoint after every milestone.

17 November steering: finish this migration first. A later Roman-chain art pass
will use the user's forthcoming details and target less low-poly, more AAA-looking
visuals. Blender reference and deferred scope: [DEFERRED-ROMAN-ART.md](DEFERRED-ROMAN-ART.md).
Do not start that art redesign during the active migration.

## Current checkpoint

### Sicily land visibility / zoom continuity reopened - 29 December 2026

User reports ongoing pop-ins and missing land depending on zoom. Work began
clean at c277c512/v26. The calibrated actual-boot comparison at
`poc-sicily-land-visibility/2026-12-29T13-15-49/` reproduces all 1,600 interior
samples missing in the 30,000 km low-angle Etna view with camera tracking, versus
zero with the installed plugin's separate clipmap-focus target. Its 379 diagnostic
assertions pass and its 251-input receipt seals; this is comparative diagnostic
evidence with original actor producers held, not product completion.

Zoom-driven fine switches at 12 / 40 / 120 km also publish a new authority revision
and cause the original scenery producer to discard every cell. The repair keeps
geographic fine data resident across zoom. Candidate v27 fixed the total loss but
failed two far-view checks (25 southern coastal samples); retain its failed report
at `2026-12-29T16-03-49/` without a passing seal. The first `13-05-26` probe used a
logical viewport coordinates against physical screenshot pixels without applying
the stretch scale; its numeric coverage is not valid proof.

Active candidate **v28**, 183 immutable bindings: native clipmaps use the viewed
geography focus, parent resolution stays 256 rather than rebuilding at 300 km,
fine selection is geographic, overlapping native cells survive one batched map
upload, and window hysteresis avoids thrashing. Native vegetation now retains
already-prepared data while its original source cell is cached, using visibility
domains rather than destroying data on zoom-out. Policy and vegetation-cache
headless regressions pass, with only the known certificate warning.

`poc-land-product-v28` passes **508/508**, 64 sampled frames over 32 zoom poses,
with **zero missing sampled land points** (up to 1,600 per view). Clean exit/log
beyond known certificate/source-image warnings. Its **220-input receipt seals**
at `poc-sicily-land-visibility/2026-12-29T16-14-29/receipt-v2/receipt.json`.
The full original-scene continuous zoom/pan/orbit run `poc-zoom-continuity-v28`
passed 31,250 functional assertions, including 111 zoom poses and real retained
native coast overlap, but its console caught detached geometry transform flushes.
It remains unsealed diagnostic evidence. Active candidate is now **v29** (183
bindings), adding scene-tree/retirement guards in the original draw adapter.
`poc-zoom-continuity-v29` passes **31,346/31,346**, including the actual cursor-
anchored `zoom_at` wheel path (32 steps), 111 fixed-focus zoom poses, orbit and
four overlap checks. Clean console/exit; its **220-input receipt seals** at
`poc-sicily-zoom-continuity/2026-12-29T16-39-02/receipt-v2/receipt.json`.

Active candidate is now **v30**, 184 immutable bindings. Geographic publications
now use `poc_sicily_scenery_contacts.gd` to stage height recontact of ready original
uploads, preserve cell identity/reveal and anchors, leave outside-region updates
intact, cancel only unfinished cells and support reversible water hiding. Native
cached batches refresh together for changed uploads rather than emptying/rebuilding
the forest over subsequent frames. The source-contact headless regression passes.
`poc-zoom-continuity-v30` passes **70,212/70,212** with clean console/exit beyond
the known certificate/source-image warnings: 111 zoom poses, 32 actual wheel
steps, four native overlap checks, 234 retained scenery identity checks and
118,171 scenery contacts. Its **221-input receipt seals and re-verifies** at
`poc-sicily-zoom-continuity/2026-12-29T16-52-18/receipt-v2/receipt.json`.
Etna, Taormina, west-coast return and final wheel captures have been inspected.
Final v30 rendered-land replay `poc-land-product-v30` passes **509/509**, with
zero missing sampled points across 64 sampled frames / 32 poses, up to 1,600
points per view. Clean exit/log beyond known warnings; its **221-input receipt**
seals at `poc-sicily-land-visibility/2026-12-29T17-03-11/receipt-v2/receipt.json`.
All three targeted headless regressions pass on the final source; their logs are
preserved beside the v30 full-scene evidence. Next: user review using the original
POC command, testing zoom/pan around Sicily before any next region.
No older evidence is overwritten.
Previous settled-view reports do not certify these repairs. Sicily implementation/
approval remains reopened; no next-region work and no 30-60 FPS claim yet.

### Sicily vegetation implemented; user review pending - 29 December 2026

Active development candidate is **v26**, 182 immutable bindings. The original
POC now constructs `poc_sicily_vegetation.gd` beside the native terrain adapter.
It transfers the original ready/visible tree batches to the persistent parent
Terrain3D instancer, keeps original X/Z and shared-authority root heights, hides
only replaced Sicily cards, and restores them during retirement/shutdown.
Detailed regional meshes are used near. Regional groves now also use actual 3D
geometry within 35 km, retaining their 24 original tree offsets; reduced woody
triangles and complete sampled leaf cards bound cost. Farther views use native
directional atlas LODs with metre-scaled custom bounds. Olive submeshes are merged
by material. Original coarse tangent-plane shear is retained in native bases.
Vegetation implementation is complete for this refinement; user approval remains open. The test harness lookup and sparse
native mesh-slot registration were fixed. The v23 run then exposed the native
cell count exhausting the old per-instance reveal shader buffer. Native materials
now use a regular reveal uniform, because they promote fully revealed source
batches. Candidate v25's six views passed **184,253 functional assertions** and
were visually inspected, but its portable seal correctly refused 764 scene-tree
errors: a retired source can still report visible before deferred deletion.
This is unsealed diagnostic evidence, not a clean passing milestone. Candidate
v26 explicitly rejects detached/queued sources and scans immediately on a shared
fine publication. Its isolated detached/queued/freed lifecycle regression passes
with only the known certificate warning. Actual-boot D3D12 test
`poc-vegetation-v26` passed **184,253/184,253** assertions across Etna, Taormina,
close woodland, orbit, 80 km zoom and return. Shutdown exits 0. Console has only
the known certificate/source-image warnings, with no additional script, shader,
scene-tree or cleanup errors. The **193-input receipt seals and re-verifies** at
`poc-sicily-vegetation/2026-12-29T12-39-56/receipt-v2/receipt.json`.
Older v21 terrain/water proof and the commits below remain unchanged milestones.
Final captures are at `poc-sicily-vegetation/2026-12-29T12-39-56/`; the final close
view and the matching six-view visual sequence were inspected. Etna transfers
16,598 original anchors; close woodland 11,731. All source cards replaced by
native instances are hidden exactly once; ownership, source X/Z, native root
contacts, native LODs, original state/inventories, outside Roma/Calabria providers,
four fine tiles, static clock and political visibility pass. Measured 16-27 FPS
at 1600x900 RTX3060/D3D12; native vegetation cold-work peak 360.114 ms. Performance
parity is not claimed. v21's 236-input terrain/water receipt also re-verifies.
v26 remains a scoped development candidate with regional completion/approval
publication flags false; this refinement does not republish the approved-region
registry or regenerate older regional evidence. Next is user visual review with
`.\godot-prototype\run.ps1 -View etna`, then record explicit acceptance separately.

### Commit and remote publication continuity — 29 December 2026

Original-POC Sicily implementation was committed as **8c4b7cab**. The user then
explicitly requested committing and pushing all remaining work. The companion
commit preserves the earlier continuous-build changes, supporting tools, licensed
terrain derivatives and historical evidence, including failed diagnostics without
changing their recorded outcomes. Those donor records do not replace the actual
POC completion evidence below or imply user visual approval.

Additional verification: all 29 remaining GDScripts parse, and source-island
Sicily/mainland routing passes 25 checks. Original-POC runtime v21 and its 236-input
portable receipt remain unchanged. Publication destination is **origin/main**;
use git log/status and the remote branch to verify the two commits are synced.

### Sicily implementation complete; user review pending — 29 December 2026

**Use the original command: `.\godot-prototype\run.ps1 -View etna`.**
The actual original boot, live world/camera, settlement layouts, scenery, UI and
development state remain. Sicily now uses native Terrain3D ground/cliffs and
ocean. Other regions retain their source terrain. Do not redirect to Continuous.

Active immutable runtime: **v21**, 115 source/resource/evidence bindings,
`regionalImplementationComplete=true`, `userApproved=false`, approved registry
publication false. This is review-ready integration in the actual POC; public
approval is never inferred from the passing technical checks.

Completed evidence (all original boot, D3D12/RTX3060):

- Regional circuit: **1,052/1,052**, all 15 original towns, 628 town building
  contacts, Strait/capes/orbits and return travel. Native adapter 16.49–19.57 ms;
  observed application 22–34 FPS at 1600?900; FPS parity is not claimed.
- Latest coast/water zoom/overview/return: **430/430**, full ocean extent,
  fine coast through 40 km, opposite Calabria stays legacy, same live camera.
- Original UI/inspection/art preview/state/overview: **101/101**.
- Absolute-camera original-renderer comparison: **27/27**, five captures,
  recorded native camera positions replayed within 1 cm, source FOV/window.
  The reference-only process retains its two pre-existing ObjectDB exit warnings;
  it is not represented as pristine cleanup evidence for the integrated build.
- Original shoreline cache release/restore regression: **7/7**.
- Final v21 original-boot/default Etna smoke: **76/76**, implementation true,
  approval false, original nodes/state and bounded fine terrain retained.

Final portable receipt, **236 verified input hashes**:
`godot-prototype/evidence/terrain3d/poc-sicily-regional/2026-12-29T11-10-35/receipt-v2/receipt.json`.
It binds the regional/water/UI proof receipts and their archived inputs. Portable
receipts keep console.txt inside evidence; no .runtime logs/databases are needed
from a checkout. The original v1 local receipts and failed diagnostics are
preserved on disk; do not rewrite them. Current integrated-build logs have only
the known certificate startup error and source-image export warnings, with no
other engine/script/shader/RID/leak errors. Graphics tests used Dummy audio;
audio behavior is not certified by those tests.

Fixes include in-place km/metre rendering of the same original nodes, shared
surface queries, preserved Catana offsets and neutral layouts, native fine
streaming (maximum four GPU tiles), original physical/chart water continuity,
coast detail range, and independent cached shoreline mesh lists for zoom return.
Raw-byte Git attributes preserve the manifest hashes across Windows checkouts.

The user explicitly requested a commit on 29 December. Commit title:
**Integrate Sicily terrain and water plugins into original POC**. Verify staged
runtime bytes before committing; use git log to locate the resulting commit.
Leave unrelated continuous-build changes outside this commit.

Next concrete action after this milestone: the user reviews Sicily using the
original command. Keep Approved unchecked until explicit acceptance; Italy/Latium
is next in the authorized regional plan. See POC-SICILY-REVIEW.md and the regional
checklist. The chronology below is historical and does not override this checkpoint.


### Usage-limit continuation: overview and wider Sicily checks, 28 December

Read this newest checkpoint before the historical run chronology below.
**Actual original-POC UI v3 passed 101/101 checks** against candidate v14:
`godot-prototype/evidence/terrain3d/poc-ui/2026-12-28T21-43-57/validation.json`.
Original menus, inspection's independent world/camera, Roman art preview,
development state, map-camera return and four distant ocean-coverage probes pass.
Console `.runtime/terrain3d/sicily-island-coast-v2/poc-ui-v3-console.log`
contains only the known certificate error/source-image warnings; no other
script/shader/surface/RID/leak errors. Actual overview screenshot still exposes
a rectangular colour boundary and coarse native shoreline at Sicily, so this
technical UI pass is explicitly **not** a visual overview pass.

Current candidate **v15** (105 bindings and exact source snapshots) reuses the
original POC's chart-water basin/shore shading in the plugin's distant clipmap,
and increases parent clipmap mesh resolution at overview distance. Native ocean
geometry remains the plugin's. Parse v19 passes, including the new wider checker
`tools/poc-sicily-regional-validate.gd`. **Actual-boot UI GPU v4 is active**:
inspect its overview image and complete log before accepting the visual repair.
The broader checker retains the existing three-view checks and adds all 15
original settlement travel stops, Strait/west/southeast cape witnesses, a return
to Taormina, selected pitch/yaw orbits and per-instance neutral-building contacts.
It has parsed but has **not run**. Next: verify v4, then execute the broader
checker sequentially on the GPU. Sicily Implemented and Approved remain open.

**Overview repair verified: UI v4 passed 101/101** against candidate v15.
Evidence `godot-prototype/evidence/terrain3d/poc-ui/2026-12-28T21-50-35/`.
Inspected `campaign.png`: rectangular water-colour ownership boundary removed,
native Sicily silhouette resolved at overview distance. Exact original chart
appearance is evaluated on native ocean geometry; ground mesh size increases
only at overview distance. Console has no new errors/leaks. Scoped receipt
sealed and all 117 input hashes verified.
Earlier 98-check and v14 UI scoped receipts also sealed/verified (111/115 inputs).

**Wider actual-boot Sicily GPU v1 is active**:
`.runtime/terrain3d/sicily-island-coast-v2/poc-regional-v1-console.log`, running
`tools/poc-sicily-regional-validate.gd` against v15. It uses full original
`world.is_settled()` at each stop, not a diagnostic startup shortcut. Original
source IDs remain unchanged; capture filenames alone sanitize Windows colons.
Next: inspect all captures, neutral-building contacts and orbit/travel results;
fix concrete failures before whole-region implementation or approval claims.

Wider v1 was **stopped as a failed diagnostic** after Etna/Taormina and selected
Taormina orbits. It found 44 original neutral instances with maximum contact
error **339.20 m**. Its map/cliff/ocean frame and sampled orbits passed, but the
contact result invalidates regional completion. Retained captures:
`godot-prototype/evidence/terrain3d/poc-sicily-regional/2026-12-28T21-51-55/`;
no completed validation report/receipt is claimed for that interrupted run.
The fine-publication invalidation can occur while the original settlement
producer is suspended; its later upload can then install stale terrain heights.
Candidate **v16** now recontacts the same completed original neutral nodes and
instance buffers when their producer/publication revision changes. Only Y and
label ground height change; IDs, X/Z, basis, tint and layout remain original.
Scenery already has original publication-revision invalidation and disables its
legacy placement cache for nonzero authority revisions; it was not replaced.
Parse v20 passed. **Wider GPU v2 is active** against v16, with maximum-error
instance/position/surface witnesses added to contact evidence. Next: verify the
Taormina repair, then complete all 15 towns/coasts/orbits and inspect results.

Wider v2 has now **verified the Taormina contact repair**: the same 44 original
neutral instances have maximum current-native contact error **0.0000141 m**,
versus 339.20 m in the stopped diagnostic. Selected Taormina pitch/yaw frames
also pass and are captured. Etna passes on v16. Catana and remaining island
stops are still running; no completed wider report/region completion claim yet.
Prepared `tools/poc-sicily-reference-capture.gd` (parse v21 passed) for matched
Etna/Taormina/Catana original-renderer captures after the native GPU run; it
requires explicit `--poc-plugin-baseline` and never changes the user launcher.

Wider v2 passed Etna, Taormina/selected orbits and Catana on v16, then was stopped
after Akragas exposed a missing optional `label` metadata lookup in the new
recontact path. Guarded with `has_meta`; current candidate is **v17**, 105
bindings with immutable source snapshots. Its console also recorded a Windows
WASAPI output-device invalidation; this is retained and not treated as a pass.
**Wider GPU v3 is active**, actual original boot/Etna startup, with
`--regional-towns-first`: directly checks all 15 source towns, three coast/Strait
stops and Taormina return, avoiding duplicate introductory three-view travel.
Final report records actual tested views; prior three-view results remain scoped
to their own revisions. New per-stop `progress-*.json` records survive interruption
and explicitly retain in-progress/nonapproved status. Next: inspect Akragas and
remaining town contact/visual results, then run the prepared matched original
reference captures. Whole-region implementation/approval remain open.

V3 progress: Akragas, Catana (3 km), Gela and Lilybaeum are captured; neutral
contacts pass (Akragas 45 instances, max 0.0000074 m; Gela/Lilybaeum 45 each,
submicrometre errors). Images inspected for Akragas/Gela/Lilybaeum: original
town layouts/scenery and native coasts remain. Akragas/Catana miss the adapter
30 ms ceiling (**32.15/31.87 ms**); Gela/Lilybaeum pass (**28.09/26.64 ms**).
The circuit continues to find all functional/visual failures before a targeted
performance repair. Windows WASAPI also logged an output-device error; retain
it and do not call the console pristine or certify audio from this run.
Current progress records/captures:
`godot-prototype/evidence/terrain3d/poc-sicily-regional/2026-12-28T22-04-37/`.
Potential measured-cost repair after the run: avoid repeated immutable shader
hash/classification and unchanged uniform-array copies in `poc_render_space.gd`,
with explicit source shader/code changes still invalidating cached adapters.
Do not mutate frozen running source/manifests or waive failed timing checks.

V3 has now captured **all 15 original Sicily settlement stops** on v17; all
checked neutral-building contacts pass. Maximum error among these stops is
0.0000148 m. No new placement/material/frame/identity failures appeared after
the contact/optional-label repairs. Strait/cape/orbit/return stops and final
state/source-hash checks are still running. Two earlier adapter timing failures
remain; do not convert this in-progress result into a passing regional receipt.
Prepared reference capture now also includes Akragas and Tauromenium town views
to compare hillside settlement detail with the original renderer.

**Wider v3 completed 1,052 checks / 19 stops, only two assertion failures**
(Akragas/Catana adapter 32.15/31.87 ms versus 30 ms ceiling). All 15 original
towns, 628 town-instance contacts, Strait/capes/selected orbits, Taormina return,
source hashes, original state/identities and fine budget passed their assertions.
Completed failed report:
`godot-prototype/evidence/terrain3d/poc-sicily-regional/2026-12-28T22-04-37/validation.json`.
The exact checker is archived under `source/tools/` there. Keep the failed record.
Inspection of Strait frames exposed an additional **middle-distance physical
water colour boundary**, not covered by the overview-only political repair.

Current candidate **v18**, 107 bindings/source snapshots, parse v22 passed.
New material-protocol memoization invalidates on source shader/code/path changes;
unchanged uniform arrays are no longer copied every frame; static ownership
bindings are cached by actual material/shader and weak entries pruned. Native
ocean geometry now reuses the original POC fragment shading at distance for both
physical/political appearance, with the original km phase/fields and shared
textures/clock. Near ocean remains the accepted demo sandy/rocky response.
The native far shader disables the original background's wave-patch hole since
the clipmap covers that space itself. **V18 has not had a GPU run yet.**

**Matched original-renderer reference GPU v1 is active**:
`.runtime/terrain3d/sicily-island-coast-v2/poc-reference-v1-console.log`, script
`poc-sicily-reference-capture.gd`, explicit `--poc-plugin-baseline`. Original
user launcher remains native in-place. This graphics test uses the runner's
explicit `--test-audio-dummy` switch to avoid the unrelated invalidating Windows
output device; production audio/launcher unchanged and audio unverified.
Next: finish/inspect five original reference captures, then GPU-check v18 shader,
timing and repaired Strait/middle/overview water before regional completion.

Reference v1 completed **20/20 checks / five captures**, original boot with plugin
explicitly disabled; evidence
`godot-prototype/evidence/terrain3d/poc-sicily-reference/2026-12-28T22-26-48/`.
Recorded reference FPS: Etna64, Taormina30, Catana65, Akragas64, Tauromenium61.
These use the same geographic pose/FOV/window; terrain-relative camera heights
differ with the two terrain providers, so do not claim identical absolute poses.
Taormina/Tauromenium original screenshots also expose existing legacy coast/
inland-water artefacts; preserve the captures as reference, not a visual pass.
Reference exit logged two ObjectDB leaks; no pristine cleanup receipt claimed.

**Wider GPU v4 is now active on candidate v18**, town-first / test Dummy audio:
`.runtime/terrain3d/sicily-island-coast-v2/poc-regional-v4-console.log`.
Next: check native shader compilation immediately, Akragas/Catana timings and
all original contacts, then inspect Strait physical water and remaining images.
UI/overview recheck remains necessary for the changed distant-water shader.

V4 has verified the targeted timing repair on v18: settled Akragas adapter
**18.87 ms** (25 FPS) and Catana **19.27 ms** (23 FPS), both below 30 ms;
contacts/frame/material checks still pass. Gela/Lilybaeum also captured with no
assertion failures so far. The adapter improvement does **not** establish original
FPS parity: reference Akragas/Catana were about 64/65 FPS in their recorded views.
Current progress/captures:
`godot-prototype/evidence/terrain3d/poc-sicily-regional/2026-12-28T22-32-52/`.
Next: finish remaining v4 circuit and inspect the repaired middle-distance ocean.

**Wider v4 passed all 1,052 checks / 19 stops on v18.** Full actual original
boot, all 15 source towns, native contacts, Strait/cape/selected orbits, Taormina
return, original state/IDs/source hashes and four-tile budget verified.
Adapter range **16.49-19.57 ms**, total application **22-34 FPS** at 1600x900.
Console has only the known certificate error/source-image export warnings; no
other script/shader/RID/leak errors. Scoped receipt sealed and **139 bindings
verified** beside `poc-sicily-regional/2026-12-28T22-32-52/validation.json`.
Inspected Strait images confirm the middle-zoom water-colour boundary is gone.

One remaining visual refinement from those images: the native coast reverted
to the 100 m parent at 12 km, showing a coarse outline. Current candidate
**v19** keeps the same bounded four coast tiles through 40 km; native parent
ocean handles distant water independently, with full-envelope coverage. Near
demo water retains its existing fine geometry/shore response. Distant original
standing-wave foam rings are disabled; original physical/chart colour, wind,
clock and fields remain. No donor raster/terrain assets changed. Parse v23 passes.

**Focused original-boot water GPU v1 is active** against v19:
`.runtime/terrain3d/sicily-island-coast-v2/poc-water-v1-console.log`.
`--regional-water-only` checks near, 12 km, 35 km, regional, overview and near
return; original contracts plus full ocean extent, exactly one native ocean,
middle-distance fine coast and opposite Calabria's original provider. Prior full
v18 circuit remains immutable evidence, not relabelled as v19. Next: inspect
these views, then rerun actual UI/inspection/overview and assemble regional review.

Focused water v1 completed **441 checks / six views** on v19, with three
overstrict test assertions about hidden neutral cache keys. Actual contacts,
12/35 km fine coast, ocean coverage, Calabria provider and native frame checks
passed. Removed the internal cache-key assertion; actual per-instance height
verification remains. Failed report/captures and checker snapshot retained in
`poc-sicily-regional/2026-12-28T22-55-49/`.

That run also exposed a **real original shoreline cache error** returning from
overview: `world_coast.gd.restore_patch` indexed an emptied shared mesh list.
`remember_patch` and `restore_patch` now shallow-copy the list (same source mesh
resources/identities), and malformed cached pairs are treated as cache misses.
This small original-core fix is necessary for the requested original POC's
zoom/return behavior; no source geometry or settlement layout was replaced.
Current candidate **v20**, 108 bindings/source snapshots including `world_coast.gd`;
parse v25 passed. **Focused water GPU v2 is active**:
`.runtime/terrain3d/sicily-island-coast-v2/poc-water-v2-console.log`.
Next: require clean overview/return, inspect refined coast/water images, then
rerun the actual UI regression. The exact-absolute-camera original reference
capture option is prepared (`--reference-match-native`, parse v24 passed);
the older reference script was archived beside its existing evidence first.

### Original POC Sicily integration - implementation in progress, 28 December

User directs immediate work in the original POC after the wrong-target correction.
`world.tscn` now uses `poc_world.gd`, a subclass of its existing
`northern_italy_world.gd`; the original boot and original game world remain.
Integration is enabled only under the actual `campaign_boot.gd`, not under the
separate continuous boot or manually instantiated donor worlds. No launcher
redirection and no separate viewport/world/city replacement is used.

Added a render-space adapter for the original live nodes: legacy game processing
keeps kilometre coordinates and its original camera API; draw-time world/camera/
materials cross to metres in the SAME viewport, with Terrain3D identity/top-level
nodes. Post-draw restores original transforms, materials, meshes and clips.
The adapter does not clone actor nodes or instance buffers. Native parent/fine
land and donor ocean are loaded as resources, retaining the POC's actual trees,
settlement layouts, labels, UI and development model.

`poc_surface_authority.gd` explicitly distinguishes a local development candidate
from approved registry publication; original shared query consumers use the same
service. No eligible regional manifest, public region publication or user approval
is claimed. Candidate shader ownership excludes the opposite Strait mainland.
Sicily remains unchecked until actual POC verification and visual work are done.

Diagnostic runs v1-v6 are not acceptance evidence. Fixed the Node `ready`
signal/member collision, shader integer casts, ImmediateMesh surface preservation,
the candidate provider's `status=ready` protocol and the original fullscreen ocean
ownership test after sea-ray reconstruction. Native height probes return finite
948.77 m parent / 866.10 m fine at the Etna focus. Added bounded adaptations for
the two exact current POC Italy/Sicily beach shader variants; unrelated donor
shader review records remain unchanged. Shared shader caches avoid recompiling
identical terrain/coast sources for each original material.

Headless script parse v7 passed (`.runtime/poc-parse-v7.log`). Original-boot GPU
v7 is active; no full POC GPU pass or accepted map image exists yet. Earlier v5
Etna image captured the loading screen, not terrain: the harness now explicitly
waits for actual startup completion before changing views. Runs v5/v6 were stopped
as diagnostics. The exact POC launcher now defaults to D3D12/GPU0 for the tested
RTX adapter while keeping the original default scene, explicit driver overrides
and headless behavior. Next: resolve GPU/startup/material errors, inspect actual
Etna/Taormina/Catana map images and verify original live feature IDs, picking,
terrain contacts and outside-region behavior. Do not count donor-build reports
as POC completion.

Follow-up during original-POC integration: v7 completed actual startup
(`DETAIL_VIEW_REVEALED`, 197870 ms) and settled/captured Etna without the earlier
shader errors, but its map image exposed a render synchronization error. Changes
in `frame_pre_draw` occurred after SceneTree's transform-notification flush; the
renderer therefore saw the original camera coordinates against metre terrain.
The image is diagnostic, not acceptable visual evidence. The adapter now explicitly
forces transform submission for the original live geometry/camera/sun before draw
and after restoration, and records the draw-time camera/terrain identity contract.
V7 was stopped after this finding. Added native ground/water political presentation
from the original POC's exact border decoration, matched CPU/GPU ownership mask
sampling dimensions, and retained the original Catana instance identities while
updating their recorded foundation offsets on fine-surface revisions. Avoided
unnecessary adapted shaders for mesh-local overlays entirely outside Sicily.
Headless parse v9 passed. GPU v8 is active against the frozen source hashes captured
at its start; it additionally checks native height dispatch, km camera projection,
draw-time coordinates, original UI interaction, static water and Roma legacy queries.
No complete passing POC GPU report or reviewable Sicily result is claimed yet.

V8 then confirmed the camera synchronization repair in the visible original POC:
native Etna/coast/ocean plus original live scenery and UI. Draw-time camera error
was about 0.01 m, both Terrain3D transforms identity, and no material errors were
recorded. This was still diagnostic: roughly 3 FPS revealed repeated uniform
copies for the shared material across 1,253 worldwide coast batches. Stopped v8
after identifying that cost rather than claiming it passed. The adapter now
refreshes each shared material/mesh once per draw and temporarily culls only
off-frustum, non-shadow-casting original persistent coast strips; it restores
their actual visibility after draw. Recent adapter CPU timings are now recorded.
Original river rebuild signatures include the shared terrain publication revision.

Added **versioned runtime candidate manifest**
`godot-prototype/data/terrain3d/poc-sicily/v1/runtime.json`: 102 exact source/native
resource bindings, original boot/world identity, unit/frame/bounds contracts and
four-tile fine budget. The actual POC plugin verifies these bindings before
initializing. It explicitly records development-candidate status, incomplete
regional implementation and no user approval/public region publication. Its
builder refuses to overwrite a versioned manifest. Parse v11 passed. Original
launcher argument checks confirm the default boot is retained, D3D12/GPU0 is used
for graphical POC, explicit Vulkan/GPU1 remains honored, and headless adds no GPU
override. Shell execution policy required a process-local Bypass for these checks;
no machine/user execution-policy setting was changed.

GPU **v9 is active** against frozen source hashes and the runtime manifest. Checks
now include the original 15 Sicily records, actual Catana instance contacts,
120 steady frames per pose and a 30 ms adapter CPU ceiling, alongside original
boot/feature IDs/UI/water/camera/query/state checks. Next: inspect all three actual
map captures and the completed v9 report, fix failures, then broaden coast/input/
seam evidence. Sicily Implemented and Approved remain open.

Performance follow-up: v9 failed the 30 ms draw-adapter ceiling (Etna, then
Taormina still in progress) and was stopped; no passing full report is claimed.
The narrow `poc-render-bench.gd` uses the actual original boot but intentionally
skips shared-asset warmup, so its report is profiling only. Bench v1/v2 completed
with about 100 ms adapter cost and ~7 FPS: geometry resource setup/restoration,
not camera transform submission (~2 ms combined), dominated. Both also reported
two ObjectDB objects at exit; investigate with verbose output before accepting
cleanup. Source uniform reads/writes are now batched; original separate UI
SubViewport geometry is excluded from the map adapter. Replacing offscreen coast
hide/show with unchanged source-AABB GPU culling did not resolve the main cost.

Current candidate manifest is **v4**, retaining earlier development revisions.
It binds the current adapter, which now switches only render-server mesh bindings
for drawing and restores their original RIDs; actual source Mesh/MultiMesh object
properties and instance buffers stay unchanged. Zero visibility ranges and
unchanged overrides are no longer written every frame. Parse v12 passed; verbose
bench v3 is active (`.runtime/terrain3d/poc-bench-v3-verbose.log`). Next: inspect
its measured cost/cleanup, fix remaining blockers, then repeat the complete original
boot/Etna/Taormina/Catana validator. The final historical donor receipt still
verifies all **342 bindings**; the old 149-binding standalone verifier requires
its documented archived owner/stream substitutions and is not a POC check.

Latest performance checkpoint, superseding v4 above: **runtime candidate v8**,
103 bindings; headless parse v13 passed. Bench v4 diagnosed the coast filter:
Godot auto-renames duplicate sibling nodes, so matching the display name skipped
only one of 1,253 batches. Exact source-shader identity now identifies them;
bench v5 reduced active coast rows to 28. That alone still cost ~82 ms / 9 FPS.
Bench v6 moved coast transforms to render-server-only overrides and added the
accepted far-water shader with the same ownership mask, but mesh binding churn
still cost ~81 ms / 10 FPS. Neither benchmark proves regional completion. Verbose
bench v3 identified the cleanup warning as two RefCounted objects with reference
count zero; a render/main-thread fence did not remove it in bench v6.

V8 stages stable converted mesh/material bindings after the original worldwide
coast producer finishes deriving its shaders. It retains the actual original
Nodes, MultiMesh instance buffers, camera, state and geometry data; only mesh/
material resources for those same nodes are adapted. Original bindings remain
retained for restoration. Uniform changes from retained source controls merge
into the live materials without overwriting direct node-control updates. Original
separate UI viewports retain original resources. Draw time now restores only
unit-sensitive transforms/clips/environment/ranges and coast render overrides,
avoiding a mesh rebind for every actor twice per frame. **Bench v7 is active**
(`.runtime/terrain3d/sicily-island-coast-v2/poc-bench-v7-console.log`). Next: inspect
timings and actual image, then complete the full original-boot validator and
address cleanup/remaining feature/coast/contact evidence. Sicily remains incomplete.

Continuation after usage interruption: bench v7 completed against candidate v8.
Steady adapter mean fell to **28.31 ms**, restoration ~**0.6 ms**, and the sampled
application was **19 FPS** at 1600x900 on the RTX 3060. No material/unit errors;
original world/camera still current/visible, no actor clones, identity native
terrain and camera error ~0.01 m. This is an improvement, not a performance
completion claim: the isolated benchmark skips normal asset warmup, total frame
rate remains below the original reference, and the two RefCounted exit warnings
remain. The actual-source UI regression copy is prepared as
`tools/poc-ui-validate.gd`, retaining the original test file/evidence.

**Full original-boot GPU v10 is now active**
(`.runtime/terrain3d/sicily-island-coast-v2/poc-in-place-v10-console.log`), with
candidate v8 and source hashes frozen. Next: inspect complete Etna/Taormina/Catana
captures, original 15-record identity/query and Catana contact checks, source
controls/state, camera/native frame and performance results. Then run the actual
POC UI suite; resolve concrete failures and broaden island coast/navigation/seam
evidence. Sicily Implemented and Approved stay open.

Full original-boot v10 completed **98 checks, five failures** against candidate v8.
All original node/state/site inventories, 15 Sicily source records and native
queries, Catana contact samples, source UI/header and static-water checks passed.
The five failures were the 30 ms adapter ceiling at Etna (31.98 ms) / Taormina
(31.88 ms), and three camera-centre assertions comparing logical viewport
coordinates to physical window size. The projection assertion now uses the
original viewport's visible rect and records both values. Completed v10 images
show actual Etna, native Taormina cliffs/water and Catana in the original POC;
all three are retained at `poc-sicily-in-place/2026-12-28T20-37-25/` with its
failed report. **No shader/engine/resource-leak errors** occurred in this full
normal-startup run beyond the known certificate warning and assertion failures.
An exact 27-file source archive is bound beside that report before later edits.

Current runtime candidate is **v10** (103 bindings plus exact source snapshots;
earlier development manifests retained). Original coast classification and its
fixed kilometre bounds are cached per actual node, reducing repeated source/
shader property lookups across worldwide batches. Retired source-node bindings,
derived meshes/materials and source texture references are now pruned; live
original nodes and buffers stay retained. Prune cost is included in measured
adapter time. Close merges pending source-control changes before restoring
original bindings. Parse v15 passed, including the prepared POC UI/inspection suite.
**Full GPU v11 is active**, frozen against candidate v10. Next: complete and inspect
its 98 checks/three captures; run `poc-ui-validate.gd` through the actual original
boot, then continue island-wide close coast/contact/navigation/seam validation.

Full v11 completed **98 checks with only two failures**, both the adapter's
30 ms ceiling: Etna 31.99 ms, Taormina 30.10 ms; Catana 29.51 ms passed.
All three camera checks now pass at logical screen (960,540) in a (1920,1080)
viewport displayed in the 1600x900 window. Other original-node, state, water,
15-record and contact checks pass. No shader/script/RID/leak errors were recorded.
Evidence: `poc-sicily-in-place/2026-12-28T20-47-31/validation.json`.

Current runtime candidate **v11**, 103 bindings with exact source snapshots.
Stable node bindings now skip repeated per-surface discovery; retained source
controls refresh once per unique material. Mesh-resource structural changes
invalidate/rebuild derivatives through deferred change notifications; callbacks
are disconnected on eviction/close. Original nodes and instance buffers remain.
Parse v16 passed. **Full original-boot GPU v12 is active** against frozen v11
sources. Next: inspect all three captures and timing/contact/state checks, then
run the prepared POC UI/inspection regression and broader Sicily travel/orbits.

V12 completed all three views/98 checks but regressed the frame-time ceiling in
all three. Its global material refresh kept the startup warmup's unused converted
materials alive through the sweep's own `frame_materials` list, including copies
whose actual world nodes use original mesh-local materials outside Sicily.
Other functional checks still passed. Fixed that dependency: only actually bound
converted overrides and live mesh materials keep derivative/source-control
references. The refresh list no longer self-pins unused warmup materials.
Current candidate **v12** (versioned source snapshots and 103 bindings);
**full GPU v13 is active**. It must finish before claiming a timing fix or POC
technical pass. UI/inspection and island-wide coverage remain next, with Sicily's
main Implemented/Approved boxes still open.

**First actual-POC technical integration pass: GPU v13 passed all 98 checks**,
candidate v12. Evidence:
`godot-prototype/evidence/terrain3d/poc-sicily-in-place/2026-12-28T21-12-10/validation.json`
and Etna/Taormina/Catana PNGs beside it. Exact original boot/world, original live
camera/city/settlement/vegetation/model identities, 35 sites/687 references, all
15 Sicily source records, native query dispatch, sample Catana contacts, logical
camera projection, static-water/header controls, unchanged development state,
identity native terrain and bounded fine tiles passed. Steady adapter means:
Etna **24.58 ms**, Taormina **21.88 ms**, Catana **22.63 ms**; application
**27/28/28 FPS** at 1600x900 RTX3060/D3D12. These are measured limited views, not
a 60 FPS claim or whole-island quality certification. Console v13 has only the
known certificate startup error/source-image export warnings, with no other
engine/script/shader/RID/leak errors. The primary source hashes stayed unchanged.

**Actual original-POC UI/inspection regression v1 is active**
(`.runtime/terrain3d/sicily-island-coast-v2/poc-ui-v1-console.log`). Original UI test
source/evidence remains intact; the new suite uses the actual original boot and
also checks separate inspection viewport exclusion, Roman art preview and model
state preservation. Next: inspect its results/images, seal the passing original-POC
substep receipt, then verify wider Sicily coasts/towns, orbits, boundaries and
streaming contacts. Whole Sicily Implemented and Approved remain open.

UI v1 completed 90 checks: only its obsolete three-control menu-count assertion
failed; actual menu includes the existing regional diagnostic viewer entries.
Inspection exclusion, Roman art preview/model retention and other UI checks passed.
It also exposed two shutdown surface-index errors when an original mesh had been
cleared. Close now restores overrides only for currently existing original mesh
surfaces. UI v2 replaced the menu count with required/disabled-action checks;
menu/inspection behavior passed and the surface errors disappeared, but four new
overview-water extent checks failed. Actual overview images exposed the native
seabed around Sicily because ocean geometry did not cover the distant island.

Native property roundtrip (`.runtime/poc-ocean-property-roundtrip.log`) proved the
installed plugin clamps ocean spacing to **100 m** despite its open-ended hint.
Current candidate **v14** adjusts both supported ocean mesh size (64/128/256) and
quantized spacing within the cap, preserving actual plugin ocean rendering. It
also invalidates original neutral-settlement terrain metadata on native detail
publications; that existing producer otherwise keys height reuse only by legacy
resident tile names. Actual POC source layouts/records remain authoritative.
**UI v3 is active** with explicit overview coverage telemetry. Next: inspect its
overview/inspection captures and complete console, then run final close/wider
Sicily validation against this revision before claiming completion.

### Corrected target and withdrawn Sicily completion claim - 28 December

The user explicitly corrects the destination: edit the actual POC opened by
`.\godot-prototype\run.ps1 -View etna`, incorporating the existing donor-build
plugins one region at a time. The agent mistakenly continued the separate
continuous renderer and labelled Sicily implemented. That is not POC completion.

Read-only launch trace verified `run.ps1` -> project default
`campaign_boot.tscn` -> `world.tscn` / `northern_italy_world.gd` / `world.gd`.
The separate `campaign_continuous_boot.gd` adds a native owner that hides the
original world. That approach is not the requested target. No launch command,
runtime code, source assets or completed evidence was changed in this correction.

Reopened Sicily's main Implemented checkbox; Approved remains unchecked.
The earlier component checks are explicitly retained as donor-build evidence,
and a separate POC implementation checklist is now open. The immutable 342-binding
receipt and previous technical reports remain historical evidence for their
actual separate-build scope, not proof of POC integration or user acceptance.

Next concrete action: follow the original POC's existing shared authority and
regional migration registry/render hooks, resolve the kilometre/metre contract,
then integrate a small Sicily coast section directly into that POC with its
original features and detail retained. Verify via the exact POC command before
expanding through Sicily. No new migration-scope approval is needed.

### Separate-build Sicily implementation - historical, superseded target

**Current status: Sicily Implemented checked, Approved unchecked.** Read
[SICILY-COAST-2026-12-28.md](SICILY-COAST-2026-12-28.md) and
[the final review gallery](../../godot-prototype/evidence/terrain3d/sicily-coast-2026-12-28/final_v1/review.html).
This is actual continuous-map integration and evidence, not a standalone demo or
planning-file cutover. Global runtime registry/campaign cutover remains false;
all other whole-region implementation/approval rows remain open.

Review with the existing launcher:
`.\Open-Continuous-Campaign.cmd --view=etna` (original Etna production pose),
or `--view=catana` for the close city preset. Original POC reference remains
`.\godot-prototype\run.ps1 -View etna`. F11/Escape and normal window controls
are retained. Normal production boot passes 10 checks, loading screen releases
with zero pending visible detail, and no original rendering. Measured test boot
takes 99.531 s overall, including 70.739 s under the native loading cover; allow
roughly 1-2 minutes for first loading on this machine.

Final completed verification, all processes exit 0:

- Native cold reopen: **2,622** checks / all **69** regions. Source oracle:
  **3,906** checks / all **61** source rings represented. New coast tile edges:
  **49** checks / **6,272** probes / max **0.0001221 m** parent difference.
- Routing **25** checks; actual continuous feature/contact/travel **249**;
  UI/window **87**; additional coast/island/strategic/GPU-ground **40**.
  All 15 source settlement identities retained; Catana 363 source house/roof
  pairs with supports, three original street routes; unsafe town footprints
  remain excluded by the existing native land/grade policy. Original Sicily
  construction/farm/harbor eligibility remains unconfigured, with no invented
  functional sockets or approved research records.
- Final shared-fine regression **58** checks:
  `shared-fine-stream/2026-12-28T15-57-29/validation.json`, zero source error,
  zero renderer switches, minimum **7,156** visible instances, max four fine
  tiles, six publications, persistent terrain/camera/world through Strait,
  Sicily, Etna and return. Normal production boot **10** checks:
  `sicily-launch/2026-12-28T16-01-12/validation.json`.
- Final matched-camera/source/evidence audit **447** checks, eight ready views,
  zero camera position/FOV error, max basis error 1.7763568394002505e-15.
  All eight final images and the additional coast/island/UI/boot witnesses
  inspected. Source/reference images remain intact; no exact visual equality
  or user approval is claimed from technical checks.
- Immutable `final_v1/receipt.json`: **342 SHA-256 bindings**, report counts
  **3906 / 49 / 25 / 249 / 87 / 40 / 58 / 10 / 447**. Includes all new native
  files, original archive/data, final code and captures, positive/failed logs
  and preserved first-pass receipt with its two archived source revisions.
  Verify: `node godot-prototype/tools/campaign-sicily-coast-review.mjs --verify`.

Final positive consoles are archived under `final_v1/logs/`. Only known sandbox
root-certificate startup errors and existing source-image export warnings remain;
no other engine/script/shader errors or resource leaks in those completed runs.
Failed v1 bounds/import, first oracle, review-v1 test assumption and review-v2
Strait defect records remain labelled diagnostics; do not overwrite them.

Practical limits: authored shelf/interpolated coastal relief are not measured
bathymetry/new survey data. Five subgrid shore-side ambiguities remain recorded.
Distant views retain existing coarser terrain/flat-water LOD. Measured 120-frame
Catana samples: close median **28.531 ms**, p95 **33.069 ms**; regional median
**20.033 ms**, p95 **25.637 ms**, RTX 3060 D3D12, 1600x900. Contact refresh max
**276.6 ms** in the full review run, occurring on publication rather than every
frame. Cold loading/publication hitches and subjective PBR/color preferences
are visible review considerations, not a 60 FPS or visual-approval guarantee.

**Next concrete action: the user reviews Sicily.** Keep Approved unchecked until
their explicit acceptance; respond to any visual corrections in Sicily first.
After that, continue the authorized Italy/Latium package, Roma -> Ostia -> Aricia.
No new launcher, original-renderer fallback, global cutover, art redesign, commit
or push was performed. All test processes have completed; files remain local.

### Whole Sicily coast continuation - 28 December, historical progress

User asks to continue until Sicily is done and ready for their review, without
stopping for each substep. Approval stays open. Continuing from the verified first
quality pass below. New coast work targets actual source-aligned geometry rather
than another material-only fix. Existing frozen derivatives remain intact.

Added `tools/terrain3d-sicily-coast-native.gd`, a new derivative importer/cold verifier
and source exporter. Headless export exits 0: all 12 original parent regions copied
read-only into `.runtime/terrain3d/sicily-island-coast-v1/original-parent.rf`.
Known sandbox certificate startup error remains; no native data saved over sources.

Continuation checkpoint: `island-coast-v2` now supplies the continuous Sicily
scene, with 12 graded 100 m parent regions, 49 sparse 25 m coastal regions and
four regions each for preserved Taormina/Etna detail. All 69 native regions cold
verify: **2,622 checks**, maximum import error 1.14e-13 m. V1's smaller coastal
regions exceeded Terrain3D's region-index bounds; retained failed diagnostic,
not production. V2 fits those bounds and loads all 69 regions.

Independent source oracle passes **3,906 checks**: exact 14,887 original coast
segments/61 closed rings, all 61 rings represented by positive land nodes, zero
clear-shore side errors (old parent negative control has 786). Five probes within
one 25 m grid diagonal of adjacent shore remain explicitly reported as subgrid
uncertainty. Protected Taormina/Etna inner cores and control bytes match originals.
The first oracle used Godot float32 long-ray polygon tests, which produced false
side results; the passing revision uses independent float64 winding numbers.

`sicily_coastal_map.gd` feeds CPU resources into the existing bounded four-tile
fine owner; it does not create a second island-wide GPU ground. Old frozen source
assets/manifests remain unchanged. The new ocean response covers the island,
retaining the accepted plugin water with 4 m coastal ocean vertices. Eight matched
GPU geometry captures completed (exit 0) in
`sicily-coast-2026-12-28/geometry_v1/native-ground/`; Catana, Akragas, Lilybaeum,
Panormus and Etna inspected so far. Whole-island implementation is still open.

GPU runs use workspace `.runtime/gd` child-only APPDATA/LOCALAPPDATA to permit
shader caching in this sandbox. Geometry-v1 has the known root-certificate startup
error and source-image warnings; no shader-cache write errors. Earlier Catana
smoke had cache errors and remains diagnostic only.

Next: validate the newly added native settlement contact/camera/picking adapters,
restore original research-town labels without approval promotion, inspect remaining
views, and finish GPU travel/water/UI/save/contact/performance evidence before
marking Sicily ready for user review. Do not promote standalone scenes to completion.

12:54 continuation: geometry-v1's eight views now inspected, including preserved
Taormina/Giardini and the interior. `campaign_sicily_labels.gd` restores the 13
unapproved town labels and source physical label scaling; native Sicily clicks
use the native camera, and interactive camera height uses the native surface.
Contact smoke exits 0, 747 Catana source parts retained, 364 support foundations
and 156 original-route street segments; refresh cost about 304 ms (publication
event, not per frame). Review-v1 proves Akragas 45 houses and Catana 363 house/roof
pairs within 1.3 cm native corner error, roads within 1.5 cm, then stops on a
validator bug assuming research records have approved-site `key` fields. Closed
that diagnostic normally; fix uses existing record name only for evidence filenames,
leaving canonical IDs unchanged. No completed review report for that failed run.
Catana close sample: 120 frames, median 29.257 ms, p95 32.294 ms, RTX 3060 D3D12.
This is one scoped steady sample; full review/performance still pending. Parent
ocean now also uses the new source shore field so distant views retain wash.

13:02 continuation: review-v2 completes all 15 source settlement contact checks;
maximum placed-house corner error 0.091 m, zero invalid placed corners/supports.
Catana retains 363 original house/roof pairs, 747 source parts, 364 foundations
and all 156 original street segments. Native picking, modal guards, 16 pitch/yaw
poses, water freeze/resume and regional raster fidelity pass so far. Final travel
uncovers a genuine retained-envelope bug: Sicily can keep mainland Pellaro after
crossing the Strait. New native-owner override resolves the overlap from the
original island mask on warm travel as well as cold start. Source base behavior
stays unchanged. Review-v2 uses the pre-fix code and must remain diagnostic until
the final passing rerun; prior source snapshot archived under
`sicily-coast-2026-12-28/runtime-before-strait-fix-v1/`.

All 49 new coast tile perimeters independently stitch to the new native parent:
49 checks, 6,272 probes, maximum 0.0001221 m difference. Report is in
`sicily-coast-seams/`; GPU mask/support contribution and actual island/cape review
still to finish. Do not mark Sicily complete from these partial results.

13:07 checkpoint: final review-v3 exits 0 and passes **249 GPU checks** at
`sicily-review/2026-12-28T13-02-54/validation.json`. All 15 town contacts, native
picking and modal guards, 16 pitch/yaw poses, interactive native camera targeting,
water freeze/resume, revised coastal raster/control fidelity and isolated six-site
save roundtrip pass. Sicily -> mainland Pellaro -> retained Sicily -> Etna now
passes with one persistent camera/world/fine terrain. Two cached regional sources,
one warm reuse; original renderer stays hidden. Console contains only the known
certificate startup error and existing source-image warnings, no new engine/
script/shader errors or leaks. Keep review-v2 failed routing report unchanged.
Remaining before user handoff: continuous Sicily UI/window regression, additional
Egadi/cape/strategic GPU witnesses, final matched captures/audit/receipt and the
existing shared-fine travel regression. Region approval remains unchecked.

15:50 resume after the user's token interruption: continuing the same authorized
Sicily work. Actual continuous Sicily UI/window run exits 0: **87 GPU checks**,
`sicily-ui/2026-12-28T15-49-06/validation.json`. Navigation/tabs, original panel
selection, search, modal focus/input, chrome, small/normal resize and F11/Escape
fullscreen restoration pass while native Sicily remains the visible owner.
Complete console is `.runtime/terrain3d/sicily-island-coast-v2/ui-v1-console.log`:
known certificate startup error only, existing export warnings, no other engine/
script/shader errors or leaks. Additional Egadi/cape/strategic/GPU-ground witness
run is active. Next: finish that run, inspect its images, final matched captures
and shared-fine regression, then publish the review gallery/receipt and update
Implemented separately from Approved. No Sicily approval is inferred.

15:55 checkpoint: additional perimeter run exits 0, **40 GPU checks** at
`sicily-perimeter/2026-12-28T15-50-02/validation.json`. Favignana, Marettimo,
Levanzo, Capo Passero, south sandy/north rocky coast and 110 km distant Sicily
views complete; native strategic political mode passes. The record named
`whole-sicily` is a 110 km distant view, not an assertion that the entire island
fits in its frame. New coastal ground changes **2,681,349 image bytes** when
disabled with all ocean hidden, proving actual GPU land contribution separately
from water. No new engine/script/shader errors or leaks. Favignana, Marettimo,
Capo Passero and distant/political images inspected so far; remaining images will
be inspected with final matched captures. Matched final capture run is active;
then finish shared-fine regression and normal boot/production Etna smoke, archive
final logs and audit bindings. No region implementation/approval claim yet.

### First Sicily quality substeps implemented and verified - 28 December

Read [SICILY-QUALITY-PASS-2026-12-28.md](SICILY-QUALITY-PASS-2026-12-28.md)
and its final comparison gallery. Sicily remains first and partially implemented;
no whole-region implementation, visual parity or new user approval is declared.

Implemented in the existing continuous native owner:

- Sicily source POC sun direction/bias and camera-scaled shadow range, retaining
  accepted native energy/color/environment and ocean. Regional woodland shadows
  return at Akragas, Panormus and the interior.
- Sicily coarse inland grass/cliff blend follows the POC slope endpoint, removing
  the sampled interior's repeated pale rock rows. Original fine-coast materials
  remain intact. When the Etna landmark is active, its original parent blend is
  retained as well to preserve volcanic rock treatment and avoid a new art join.
- Native instance batches clear before raster-region removal. This closes the
  reproduced fine-coast -> coarse-interior retirement failure. Source height,
  control/color maps, frozen assets/manifests, ocean/LOD and identities are intact.

Final verification, all completed processes exit 0:

- Lighting isolation/conversion: **38** headless checks,
  `sicily-lighting/2026-12-28T11-08-33/validation.json`.
- Targeted retirement: **20** GPU checks, zero source error,
  `sicily-fine-retirement/2026-12-28T11-21-27/validation.json`.
- Final shared-fine travel: **58** GPU checks, zero source error/switches, minimum
  **7,156** visible instances, four-tile maximum and six publications, persistent
  fine owner through Strait/Sicily/Etna/detail changes. Report:
  `shared-fine-stream/2026-12-28T11-31-52/validation.json`.
- Final capture audit: **373** checks, eight matched locations, zero camera-position
  and FOV error, maximum basis error 1.7763568394002505e-15; unchanged ground/query
  samples and **45** frozen source/native/ocean preservation bindings.
- Sicily source/native identity census: all **15** presentation records match
  ID/name/coordinates/approval status, including two approved anchors. This does
  not certify their rendered placement, port access or interaction.
- Immutable `receipt-v2.json`: **149 SHA-256 bindings**, four passing reports
  (38 / 20 / 373 / 58), zero binding failures. No source-control publication was
  performed; changes and retained evidence are in this local workspace.

Final document/code whitespace checks pass; milestone/tracker/gallery links
resolve; all 65 whole-region implementation/approval rows remain open with Sicily
first. Receipt re-verification passes 149 bindings with zero failures. No Godot
test process remains running.

Quality evidence root:
`godot-prototype/evidence/terrain3d/sicily-quality-2026-12-28/v1/`.
Use `comparison-v2.html` and `capture-audit-v2.json`; final Etna witness is
`native-etna-v3/`. Original/before/lighting/material phases and two Etna iterations
are retained: 34 captures total. First coarse-only Etna join and green-summit
revision were rejected visually; neither is approval. Their reports/source
snapshots remain diagnostic, without overwriting earlier completed evidence.

Before/lighting/first-ground runs reproduced 98 null-mesh errors after their
last capture; their consoles also reported leaked dependencies/storage buffers.
After instance retirement correction, the targeted retirement, final Etna and
final travel runs have no engine/script/shader/resource/leak errors other than
known sandbox root-certificate startup errors. Source-image export warnings
remain. Logs are archived with the new evidence; final travel's console tail
also covers process exit. This is scoped lifecycle evidence, not all-map closure.

Screenshots are not performance benchmarks. Coarse Sicily shoreline stair steps,
missing graded shores outside the accepted fine patch, regional water facets,
full contact/picking/save certification, all-angle boundary checks and whole-map
visual parity remain open. Implemented substeps are checked separately from
Approved in the regional tracker; complete Sicily boxes remain unchecked.

**Next concrete action:** refine the coarse Sicily coastline from original coast
geometry under a new derivative revision, starting Catana/Akragas matched views.
Preserve Taormina/Giardini's accepted plugin cliffs/beaches/ocean, Etna treatment
and shared query ownership; verify geometry and contacts, not just material color.
Italy/Latium follows Sicily. Do not resume geographic expansion or Thrace first.

### Per-region implementation / approval tracker; Sicily first - 28 December

Updated [REGIONAL-QUALITY-CHECKLIST.md](REGIONAL-QUALITY-CHECKLIST.md) with a main
table separating geographic regions and independent Implemented / Approved
checkboxes across 65 geographic rows. Original compound work areas are split into named geographic rows;
the original 18-wave, 25-source, 21-detail-entry and 17-witness inventories remain
as supporting coverage lists. Added a separate Sicily component table. The prior
accepted native ground/ocean/coast baseline is implemented and approved only for
that baseline scope. Etna's perimeter repair is implemented with the recorded
206 GPU / 31 window / 58 travel checks, without inventing user approval of the
repair or whole island. Complete-region boxes remain open.

Document verification exits 0: 65 unique regional rows, Sicily first, independent
implementation/approval boxes with all complete regions open, original 18 plan
rows retained, checklist links resolve and both edited files have no trailing
whitespace. No new technical acceptance or user approval was inferred.

Documentation only: no runtime/asset/manifest/save changes, no new GPU capture and
no new regional visual acceptance. POC detail/shore/woodland matching remains open.
The latest requested order is Sicily first, then Italy/Latium; prior chronological
checkpoints below preserve their original instructions and are superseded.

**Next concrete action:** capture new matched Sicily views at Etna/Catana,
Akragas, west/interior and sandy/rocky coasts. Preserve the accepted native ocean
and shared height/query authority. Implement the first remaining Sicily quality
correction, record technical evidence in Implemented, then record the user's
regional visual acceptance separately in Approved. Do not widen to Latium first.

### Italy / Latium priority and regional quality checklist recorded - 28 December

Recorded the user's two exact commands and created
[REGIONAL-QUALITY-CHECKLIST.md](REGIONAL-QUALITY-CHECKLIST.md). It retains all
18 geographic rows of the approved plan, all 25 current physical height sections
(exact name-set match to the frozen inventory), all 21 existing native detail
catalog entries, all 17 previous GPU review witnesses, and individual checkboxes
for the 18 approved Tiber/Latium anchors. Shared-foundation and final continuity
gates are tracked separately. Tables overlap and are not additive region counts.
The POC launcher's Etna starting view does not limit the inventory to Sicily.
The continuous launcher currently starts at Pellaro; Sicily is inspected within
that campaign as the accepted plugin coast/water/cliff reference.

Verification: checklist construction exits 0; 18 plan rows extracted; 25 current
physical section names equal the frozen set; 21 catalog entries and 17 prior
witnesses retained. All renewed quality acceptance boxes remain open. This is a
documentation checkpoint only: no runtime, terrain, assets, manifests, save or
identity changes; no new GPU run or visual acceptance. The earlier Etna repair
and audit evidence remain intact. Whole-map POC quality remains unfinished.

**Next concrete action:** capture new matched Roma/Tiber, Ostia estuary/coast and
Aricia/Alban Hills before images, plus a source-appropriate rocky/cliff witness.
Use fresh evidence paths and preserve Sicily's accepted native pipeline. Implement
one bounded Latium coastal section with plugin ground/cliffs and native water,
then verify POC-level detail, shared terrain contacts and camera/seam behavior
before widening the pass. Thrace remains on the checklist but is no longer first.

### Etna exposed perimeter repaired and verified — 23 December

User says go after the POC visual audit. Fixed the rectangular Etna hole in the
existing continuous native owner; no geographic expansion or original rendering
fallback. Two causes: centred window dropped half the 2x2 Etna source and cut
unblended interior relief (588.1494 m sampled difference); clipmap vertices adjacent
to absent fine data became invalid, removing boundary-straddling triangles even
after all four tiles loaded. Window origins now clamp to available source bounds.
`campaign_fine_support.gd` supplies outside boundary vertices from the actual
resident coarse height-array RID/region map, limited to a clipmap-sized support
band. Fragment ownership mask, source height/control bytes, shared surface queries,
native ocean/LOD, frozen assets/manifests, identities and saves are preserved.
No extra height textures; sampler bindings refresh and clear during source changes.

Final verification, all exit 0:

- Window selection: **31 checks** pass, `fine-window/2026-12-23T01-20-47/validation.json`.
- Etna GPU: **206 checks** pass, `etna-perimeter/2026-12-23T01-20-13/validation.json`.
  All four source tiles; exact height/control bytes; zero sampled authority error;
  maximum sampled outer parent difference 1.0931396484375 m. Old shader negative
  control reproduces the gap: corrected shader fills **6,791 exposed pixels**,
  introduces **zero** new exposed pixels; all **286** projected witnesses covered.
  Four 14 km perimeter side poses and five 22 km orbit poses keep native owners.
- Existing full shared-fine GPU travel regression: **58 checks**, zero source error,
  zero renderer switches, >=7,156 visible instances, four-tile max, six publications,
  same fine owner through Strait/Sicily/Etna/detail changes. Report:
  `shared-fine-stream/2026-12-23T01-22-24/validation.json`.
- New immutable receipt: `etna-perimeter-repair-v1/receipt.json`, **138 bindings**,
  three passing reports. Both final GPU logs have no engine/script/shader/resource/
  RID-leak errors; source-image export warnings remain. Headless test has the known
  sandbox root-certificate startup error, separately from passing functional checks.

Publication checks: staged receipt/catalog/native integrity passes **1,318 bindings**,
15 active catalogs, 35 parent entries and three passing reports. Staged whitespace
check passes; exact GPU-generated shader dumps retain compiler whitespace under
a narrowly scoped evidence attribute. No staged changes under terrain data/assets.

Publication: repair/evidence/gallery/docs pushed to `origin/main` as
`0c81a05aed6ddffc050c95d03b7342823d82bded`. Independent remote SHA confirmed;
working tree clean and HEAD...origin/main 0/0 before this doc-only publication
checkpoint. Next work remains the regional coastal refinement described below.

Read [ETNA-PERIMETER-REPAIR.md](ETNA-PERIMETER-REPAIR.md) and its before/after gallery.
Original audit images and failed diagnostic records remain intact. Failed pixel
test revisions missed thin holes / misclassified yellow MSAA coverage; corrected
acceptance recognizes red/green mixtures, uses exact GPU pixels and an old-shader
negative control. They were not overwritten or counted as passing acceptance.
Screenshots are not performance benchmarks; loading stalls and generic materials
remain. Other fine/coarse seams and full gameplay/contact certification are open.

**Next concrete action:** restore native regional coast refinement using the
matched Thrace/Byzantium headland as the first witness. Preserve the existing
source coast, native ocean and shared height/query ownership; keep prior before
images, make a new derivative revision for any changed frozen terrain, and compare
shape plus sandy/rocky transitions on the actual GPU. Then canopy/shadow readability
and repeated rock rows. Whole-map visual parity remains open; no new expansion.

### Original POC visual audit completed; visual parity fails — 22 December

Latest user steering pauses independent review/expansion to compare the new map
against the first POC (`godot-prototype/run.ps1 -View etna`). Completed the exact
original launch/capture (Vulkan, RTX 3060, 1920x1080) and inspected **17 matching
camera pairs** covering Etna plus all 16 named review locations. Both paired GPU
passes use D3D12/RTX 3060/1600x900, original worldwide coast and settlement baselines
prepared before reference images, exact absolute original camera reused by native.
Both completed processes exit 0; all 34 captures reach readiness; 17/17 capture
checks pass, zero source/native position error, zero FOV error, max basis error
0.0000000856006536764653. Original renderer/camera hidden in all native captures.
No engine/script/shader/resource/RID/leak errors in either completed log; existing
source-image export warnings remain. These checks do **not** certify visual parity.

**Actual image findings:** rectangular open seam around the Etna detail patch;
stepped coarse regional coasts and missing graded shore/surf transitions; woodland
loses the POC's dark canopy/shadow mass; conspicuous repeating pale rock rows in
Macedonia and the Kerch-Pityus join; hard ground-appearance boundary in Corsica.
Pellaro's 2 km native beach/trees are recognizable and retain the accepted ocean;
do not copy POC cyan/blue water cuts or offshore land overlays. The Etna seam's
precise cause is not established: shared ownership already disables old cutouts.
Native lighting's fixed 6000 m shadow range differs from the POC's 12.8 km at an
8 km camera; test this before attributing all woodland differences to tree density.

Read [POC-VISUAL-COMPARISON-2026-12-22.md](POC-VISUAL-COMPARISON-2026-12-22.md)
for all 17 regional findings, source inspection and a side-by-side browser gallery.
Evidence: `evidence/terrain3d/visual-parity-2026-12-22/matched-v2/`, including
`capture-audit.json`, image/metadata hashes and `comparison.html`; the exact user
command is in `user-command-v1/`. Initial partial v1 captures were discarded after
discovering missing reference coast startup; its aborted log is labelled separately.
Tools `campaign-visual-parity-capture.gd` and `campaign-visual-parity-gallery.mjs`
refuse to overwrite completed output. No production render/terrain/manifest/ID/save
changes made in this audit. Prior coverage milestones retain their narrower scope;
none is upgraded to visual acceptance. Updated independent review guide links audit.

**Next concrete action:** reproduce/close Etna's open perimeter seam using actual
resident fine-mask coverage, fine/coarse heights and rendered edge witnesses;
preserve shared ground/query authority and take the same 22 km before/after pose
plus close side views under a new evidence revision. Then restore native regional
coast refinement, canopy/shadow presentation and nonrepeating rock materials.
Preserve the approved native ocean/LOD and original frozen sources/manifests.
Do not resume geographic expansion or claim a visual match from source tests.

Publication: audit/evidence/tools/findings committed and pushed to `origin/main`
as `cc68ef2d4a2a51cdf47023c5c478cb77e85af8ec`; remote SHA independently confirmed,
working tree clean and HEAD...origin/main 0/0 before this doc-only checkpoint.
Staged audit verification passes **81 SHA-256 bindings**, zero failures; staged
whitespace check passes. All 17 source-camera scalar comparisons (pitch, yaw,
distance, FOV, near/far) also have zero mismatches at 0.00001 tolerance.

### Kerch-to-Pityus join verified; dated independent review ready — 22 December

User reiterates whole-map rendering/coverage first, specific regional edits later.
Complete next area, then provide all work completed over the last two days for
independent review. New `kerch_pityus-v1` parent saved/cold verified at [38.8,44.1], 4096 square
at 100 m, 16 native regions, same original island/northeast/central/Pontic source
precedence. [37.5,43.0,3.0,2.2] route guarded at 2,745 geographic points.
This fills the three documented global-mask land probes between prior windows;
it adds geography, not new canonical settlements. Original-adapter census has four
neighboring records (Phanagoria, Gorgippia, Hermonassa, Pityus), zero lakes/rivers.
Independent source oracle passes 367,228 checks, max 0.00000000000091 m, with
52,461 Pontic-domain probes. Build/cold reload exit 0: 4,356 checks, max import
error 0.00024187564850 m. Immutable parent/presentation/catalog generated; additive
route connected. Routing audit passes 1,996 checks, basic-only records remain 143.
Actual GPU passes 1,523 checks, including 1,412 dense land probes and a 13-pose
bidirectional Crimea/join/Caucasian-coast traverse. Former gap native land samples
324.4041/538.4447/329.0392 m. Original renderer hidden, persistent camera/coarse
owner, bounded cache, water and source/query agreement pass. GPU report:
`kerch_pityus-coverage/2026-12-22T12-10-27/validation.json` under terrain3d evidence.
Optional --review-area flag added only to existing continuous boot with separate
camera-only catalog; original production presets/IDs/manifests unchanged. Sixteen
named locations pass 53 argument/routing checks; actual production boot smoke test
passes six GPU checks, exit 0, correct pose/native authority/hidden original/UI/
loading-cover release. Final main/review GPU output has no engine/script/RID/
resource/ObjectDB exit errors; known headless certificate-store and source-image
warnings remain. Review reports under terrain3d evidence:
`review-locations/2026-12-22T12-11-31/validation.json` and
`review-boot/2026-12-22T12-12-54/validation.json`.
Inspected west-gap and actual review-start captures show native relief/scenery;
material tiling and coarse shores remain. Receipt `kerch_pityus-coverage-v1/receipt.json`
binds 242 inputs/five passing reports, generation/verification exit 0. See
[KERCH-PITYUS-NATIVE-COVERAGE.md](KERCH-PITYUS-NATIVE-COVERAGE.md).
Dated user guide [COVERAGE-REVIEW-2026-12-21-22.md](COVERAGE-REVIEW-2026-12-21-22.md)
lists all nine 21–22 December geography milestones (46 records gained routes,
basic-only 189 -> 143), older 18 December work separately, sixteen optional named
review locations, current coverage and open edits. Current total 37 prepared
regional landscapes; not a geographic completion percentage. Final Git staged-byte
audit passes **1,370 bindings, 15 active catalogs, 35 parent entries, five passing
reports**. Actual CRLF review-catalog bytes retained with a file-specific whitespace
rule; real trailing-space/blank-EOF/space-before-tab checks pass. Milestone/review
bundle committed as `d80113a891094425a7404c5d7cbecf9c1b81825f` and normally pushed
to `origin/main`, exit 0, under prior user authorization. Independent remote-head
query confirmed the same commit on GitHub. Documentation-only follow-up records
publication and the completed user review guide. Next
coverage: inland Harmozica.
Retain approved source/identity/UI/native-owner contracts, two launchers and all
prior shore/contact/loading blockers. No regional polish redesign in this pass.

### Caucasian Black Sea coast regional coverage verified — 22 December

Continuing authorized coverage-first work around Pityus, Dioscurias and Phasis.
New `caucasus_coast-v1` parent saved/cold verified at [41.2,42.6], 4096-square samples at
100 m, 16 native regions, using original island/central/Pontic precedence and
scoped Anatolian/context fallback. Read-only original adapter census: three full
frame settlement records, zero original lake records and zero original river
features. No water geometry invented. [39.7,41.7,3.2,2.3] route guarded
at 3,055 geographic points inside projected native samples. Original IDs/statuses,
prior sources/manifests, shared native owners and two launchers retained.
Independent source oracle passes
271,166 checks, max 0.00000000000091 m: 39,916 Pontic and 14,317 Anatolian-domain
geographic probes; island/central/context are inactive in these probes. Unchanged
original eastern triangle/land and Anatolian placement routines executed. Report:
`caucasus_coast-source/2026-12-22T11-47-11/validation.json` under terrain3d evidence.
Build/cold reload exit 0: 4,356 checks, maximum native import error
0.00023672027328 m. Immutable parent/presentation/catalog generated and additive
route connected. Routing audit passes 1,970 checks, basic-only records 146 -> 143,
report `coverage-audit/2026-12-22T11-50-58/validation.json` under terrain3d evidence.
Restricted headless certificate-store error and source-image export warning remain.
Actual RTX 3060 / D3D12 campaign passes **63 checks**, exit 0:
`caucasus_coast-coverage/2026-12-22T11-51-18/validation.json` under terrain3d evidence.
Three canonical frame records/statuses and fresh routes, 16 resident regions,
source/native agreement within 2 mm, query/rendered within 1 mm, interior GPU
terrain contribution, near/far water, arbitrary pitch/yaw and hidden original
renderer pass. Crimea/Kerch -> cached Dioscurias -> Pontus -> cached Phasis travel
retains native camera/coarse owner and bounded two-entry cache. Final GPU output
has no engine/script/RID/resource/ObjectDB exit errors; source-image warnings remain.
Native land at all three unchanged town anchors: Dioscurias 37.0389 m, Phasis
4.3697 m, Pityus 5.2540 m. Interior is land 2029.3096 m. Inspected town/interior
captures show native ground/ocean and original layouts/scenery; coarse shore
steps and material tiling remain. Low coastal dry points do not certify whole
footprints, wetlands, river completeness or building contacts.
Fresh `caucasus_coast-coverage-v1/receipt.json`: **225 inputs, three passing reports**,
generation and immediate verification exit 0. Earlier manifests/receipts unchanged;
their runtime hashes remain historical after additive catalog update. See
[CAUCASUS-COAST-NATIVE-COVERAGE.md](CAUCASUS-COAST-NATIVE-COVERAGE.md).
Final staged-byte audit passes **1,337 bindings, 14 active catalogs, 34 parent
entries and three passing reports**; staged whitespace checks pass. Milestone
committed as `b8201034483243b282cdbd9db66e556b4d21cb56` and normally pushed to
`origin/main`, exit 0, under prior user authorization. Independent remote-head
query confirms that exact commit on GitHub. Documentation-only follow-up records
the publication. Next geography: remaining regional-detail coastal join between
Kerch and Pityus, then inland Harmozica. Read-only fresh-route probes at
38.2 E/44.65 N, 39.1 E/44.2 N, 39.4 E/43.9 N are global-mask land but still route
to basic terrain. Do not claim this window completes all Black Sea regional detail.
Native basic world remains continuous. Existing fine shore/contact, lake authority,
South boundary and loading/performance gates remain; no public live-region or
full fine-shore/seam/contact/gameplay certificate.

### Crimea/Kerch regional coverage verified — 22 December

Continuing authorized coverage-first work around eleven remaining Crimean/Kerch/
Taman research records, including Kerkinitis, Tauric Chersonesos, Theodosia and
Panticapaeum. New `crimea-v1` parent saved/cold verified at [35.2,45.3], 6144 x 4096 samples
at 100 m, 24 native regions. Same original island/northeast/central/Pontic source
precedence and masks. Read-only original-adapter census: twelve full frame
records (including neighboring Olbia), one corrected original lake, zero original
river features. [32.5,44.3,5.2,2.1] route guarded at 4,515 geographic
points inside actual projected native sample bounds. Prior sources/IDs/statuses,
native owners and two launchers retained. Independent source oracle passes
621,412 checks, max 0.00000000000046 m:
22,540 central, 10,799 island, 4,572 northeastern and 50,862 Pontic geographic
probes. Source report `crimea-source/2026-12-22T11-24-54/validation.json` under
terrain3d evidence. Parent build/cold reload now exit 0: 6,468 checks, maximum
native import error 0.00005978345871 m. Immutable parent/presentation/catalog
generated and additive route connected. Routing audit passes 1,946 checks,
basic-only records 157 -> 146, evidence `coverage-audit/2026-12-22T11-31-07/validation.json`
under terrain3d evidence. Restricted headless certificate-store error and existing
source-image export warning remain. Actual RTX 3060 / D3D12 campaign passes
**2,206 checks**, exit 0, report `crimea-coverage/2026-12-22T11-31-26/validation.json`
under terrain3d evidence. Includes **2,079 original corrected lake vertex/level/
topology comparisons**, twelve canonical frame records/statuses, eleven fresh
routes, 24 resident native regions, source/native agreement within 2 mm, query/
rendered within 1 mm, interior terrain GPU contribution, near/far water,
arbitrary pitch/yaw and original-renderer suppression. Crimea -> northwestern
Black Sea -> cached Panticapaeum -> Pontus -> cached Chersonesos travel retains
camera/coarse owner and bounded two-entry cache. Final GPU output has no engine/
script or RID/resource/ObjectDB exit errors; source-image export warnings remain.
Previous publication is recorded below.
The one original lake record is wider parent context: vertex bounds north of
46.6436 N, beyond the active route's 46.4 N northern boundary. Retain full original
geometry/levels but do not claim that coastal screenshots verify lake visibility
or contact. North-coast context pose is labeled geographically, not as a lake test.
See [CRIMEA-NATIVE-COVERAGE.md](CRIMEA-NATIVE-COVERAGE.md).
Native land at eight new town anchors: Panticapaeum 29.4092 m, Nymphaeum 71.8630 m,
Tyritake 87.5920 m, Kimmerikon 92.0896 m, Theodosia 43.6816 m, Kerkinitis 13.9980 m,
Phanagoria 41.4211 m, Gorgippia 22.3059 m. Myrmekion, Tauric Chersonesos and
Hermonassa remain native water at -80 m; retain all three as fine-shore/contact
blockers. Coordinates/source land were not changed to force dry placement.
Inspected Panticapaeum/Chersonesos/Gorgippia captures show native ground/ocean and
original layouts/scenery where placement permits; coarse shore steps and sparse/
rejected houses at water anchors remain. Dry points do not certify footprints.
Fresh `crimea-coverage-v1/receipt.json`: **247 inputs, three passing reports**,
generation and immediate verification exit 0. Historical receipts/manifests remain
unchanged after additive catalog update. Final staged-byte audit passes **1,323
bindings, 13 active catalogs, 33 parent entries and three passing reports**;
whitespace checks pass. Milestone committed as
`f0555041659b11367e4d39278f6105aaecde5af1` and normally pushed to `origin/main`,
exit 0, under the user's earlier authorization. Independent remote-head query
confirmed the exact same commit on GitHub. Documentation-only follow-up records
this publication. Next: Caucasian Black Sea
coverage around Pityus, Dioscurias and Phasis. No public live-region/fine-shore/
seam/contact/gameplay or performance certificate. Prior water anchors, lake
authority, South boundary and loading gates remain open.

### Northwestern Black Sea regional coverage verified; commit/push authorized — 21 December

User requests continuation plus committing/pushing accumulated changes. Current
branch `main`, origin `BrandonMunizPro/HistoricalParadoxDEI`; pending files are the
documented water-LOD and regional coverage milestones since the shared-owner
commit. New `blacksea_northwest-v1` parent saved/cold verified at [31,46.5], 4096 square at
100 m, 16 native regions. Original island/northeast/central/Pontic precedence;
northeast source retained for the parent's northern margin. Original adapter
census: Kerkinitis/Olbia/Tyras, two corrected lakes and eight full river features.
Source oracle passes 375,698 checks, max 0.00000000000046 m; 35,760 central,
11,802 northeastern and 6,109 Pontic geographic probes, zero island/context.
Route [29.4,45.5,3.4,2.1] guarded at 2,967 geographic points.
Build/cold reload exit 0: 4,356
checks, max 0.00001620501280 m. Immutable feature/catalog generated and route
connected; routing passes 1,904 checks, basic-only records 159 -> 157, evidence
`coverage-audit/2026-12-21T16-06-43/validation.json` under terrain3d evidence.
Actual RTX 3060 / D3D12 campaign passes **2,272 checks**, exit 0, report
`blacksea_northwest-coverage/2026-12-21T16-07-00/validation.json` under terrain3d
evidence. Includes **2,217 rendered lake vertex/topology/level comparisons**, two
original corrected lake records, eight full rivers, all three original frame
records/statuses, two fresh routes, 16 resident native regions, source/native
agreement within 2 mm, query/rendered within 1 mm, native terrain GPU contribution,
near/far water, arbitrary pitch/yaw and hidden original renderer. Western Black
Sea/cached Tyras/Pontus/cached Olbia travel retains camera/coarse owner and bounded
two-entry cache. Final GPU output has no engine/script/RID/resource/ObjectDB exit
errors; source-image export warnings remain. Headless certificate-store error is
known and separate from passing assertions. Source report:
`blacksea_northwest-source/2026-12-21T16-03-38/validation.json` under terrain3d evidence.

Olbia native land 38.2383 m; Tyras native water -80 m at its unchanged anchor.
Keep Tyras on fine-shore/contact blocker list; no town/source was moved or forced
dry. Interior is land 144.8751 m. Inspected town captures show native relief,
original scenery/layouts and water, with coarse source shore steps still visible.
Lake visibility/contact and ground-versus-visible-water authority remain open.
Fresh `blacksea_northwest-coverage-v1/receipt.json`: **229 inputs, three passing
reports**, generation/verification exit 0. Historical receipts unchanged after
additive catalog update. See [BLACK-SEA-NORTHWEST-NATIVE-COVERAGE.md](BLACK-SEA-NORTHWEST-NATIVE-COVERAGE.md).

Initial staged-integrity audit passes 1,259 bindings, 11 active catalogs/31 parent
entries against the pre-new-route Git index. Final index audit passes **1,284
bindings, 12 active catalogs, 32 parent entries and three passing reports**.
Migration bundle committed as `1015312b41441a46551c0b960f86597eb237e02f` under
explicit user authorization and pushed normally to `origin/main`, exit 0.
Independent `git ls-remote origin refs/heads/main` confirmed that exact commit
on GitHub. A documentation-only follow-up records this publication result.
Raw source bytes preserved
by Git attributes; only receipt-required ignored evidence logs are force-staged.
No public live-region, fine-shore/seam/contact/gameplay or performance certificate.
Prior water anchors, lake authority, South boundary and loading gates remain.
Next geography: remaining Crimea around Kerkinitis, Tauric Chersonesos, Theodosia
and the Kerch settlements, before the Caucasian connection.

### Western Black Sea regional coverage verified — 21 December

Continuing authorized coverage-first work around Kallatis, Tomis and Histria.
New `blacksea_west-v1` parent is saved/cold verified: frame [28.5,44.5], 4096-square samples
at 100 m, 16 native regions, original island/central-frontier source precedence.
Source oracle passes 230,156 checks, max height error 0.00000000000046 m;
29,161 central-frontier and 16,870 island-domain geographic probes. Executes
unchanged original eastern triangle/land routines for both source domains.
Read-only original-adapter census selects four complete frame records (including
neighboring Odessos), zero lakes and 16 full river features. Original IDs/statuses,
prior manifests, native owners and two launchers are preserved. A 3,479-point
geographic grid guards [26.8,43.2,3.5,2.4] route against projected sample edges.
Build and cold reload exit 0; 4,356 cold checks pass, maximum error
0.00006461143494 m. Immutable parent/presentation/catalog manifests generated and
additive route connected. Routing audit passes 1,871 checks, basic-only records
162 -> 159, evidence `coverage-audit/2026-12-21T15-50-44/validation.json` under
terrain3d evidence. Headless runs emit known certificate-store warning; source
image export warning remains. Actual RTX 3060 / D3D12 campaign passes **67 checks**,
exit 0: `blacksea_west-coverage/2026-12-21T15-56-02/validation.json` under terrain3d
evidence. All four canonical frame records/statuses retained, three fresh routes,
16 resident native regions, source/native agreement within 2 mm, query/rendered
agreement within 1 mm, interior terrain GPU contribution, near/far water,
arbitrary pitch/yaw and original-renderer suppression. Original river producer
completes with **7,104 finite rendered ribbon vertices**; all 16 full source river
records retained. Mesh existence is not complete river visibility/contact proof.
Travel verifies overlap current-owner retention, crossing south to 43.1 N into
Thrace, Odessos return through overlap, cached Tomis, Pontus and cached Histria.
Camera/coarse owner persist and cache stays bounded to two entries. Final GPU
output has no engine/script or RID/resource/ObjectDB exit errors; existing
source-image export warnings remain. Source report:
`blacksea_west-source/2026-12-21T15-48-01/validation.json` under terrain3d evidence.
First GPU candidate `blacksea_west-coverage/2026-12-21T15-50-59/validation.json`
is retained and fails one of 65 assertions: its travel fixture stopped at Odessos
inside the intentional region overlap, so current-owner retention correctly kept
the western Black Sea loaded. Town/source/water/angles/river tests passed; 7,104
finite rendered river vertices. Native town samples are land at 1.9025 m Histria,
64.3218 m Tomis, 22.4042 m Kallatis. Fixture now checks overlap retention and crosses
south to 43.1 N before expecting Thrace; rerun passed. No source/coordinates/
production routing changes were made to fix the fixture.
Inspected town and river-context captures show original layouts/scenery, native
ground, water and a river ribbon; coarse shore steps remain visible. Histria's
low coastal/lagoon terrain needs finer geometry/contact verification. Dry point
samples do not certify whole settlement footprints or shoreline/building contact.

Fresh `blacksea_west-coverage-v1/receipt.json` binds **220 inputs and three passing
reports**, including sources, native regions, code, captures and all validation
logs. First failed overlap fixture report/log retained as historical inputs,
outside passing reports. Generation and immediate verification exit 0. Earlier
completed manifests/receipts remain unchanged after additive catalog update;
their runtime code hashes remain historical. See
[BLACK-SEA-WEST-NATIVE-COVERAGE.md](BLACK-SEA-WEST-NATIVE-COVERAGE.md).
Only the two approved root launchers remain. No public live-region, fine-shore,
seam/contact/gameplay or performance certificate. Prior water anchors, lake
authority, South boundary and loading gates remain open. Next concrete geography:
Tyras and Olbia on the northwestern Black Sea; audit original source precedence,
feature census and neighboring travel before remaining Crimea/Caucasus windows.

### Northern Anatolia/Black Sea regional coverage verified — 21 December

Authorized coverage added around Heraclea Pontica, Tios, Amastris, Sinope and
Amisos. The original-source parent is saved and cold verified in new
`pontus-v1` directory: frame [34,41.2], 6144 x 4096 samples at 100 m, 24 native
regions. The wider frame keeps all five towns together. Source precedence is
original island/central/Pontic frontier before Anatolian placement/context.
Independent source execution passes 227,256 checks (max 0.00000000000046 m):
32,810 Anatolian, 7,895 island and 4,746 Pontic-domain points; central/context
branches are inactive in these geographic probes. Original-adapter census finds
ten complete frame settlement records, zero lakes and zero rivers. New internal
scene/generator preserve original coordinates/statuses and all existing sources.
Projected route bounds are guarded at 3,654 points inside native samples:
[30.75,40.8,6.25,1.4]; the wider initial geographic envelope crossed the rotated
campaign projection's native edges and was narrowed before manifest generation.
Parent build exit 0; cold reload passes 6,468 checks, maximum error
0.00012192833674 m. Immutable presentation and additive catalog generated; route
connected in existing continuous campaign. Routing audit passes 1,836 checks,
basic-only identities 167 -> 162, report `coverage-audit/2026-12-21T15-15-53/validation.json`
under terrain3d evidence. Restricted headless certificate-store warning remains.
Actual RTX 3060 / D3D12 campaign passes **79 checks**, exit 0, evidence
`pontus-coverage/2026-12-21T15-16-11/validation.json` under terrain3d evidence.
Includes complete frame records, five fresh routes, all 24 resident regions,
source/native vertex agreement within 2 mm, native/query agreement within 1 mm,
interior GPU terrain contribution, near/far water, arbitrary pitch/yaw and hidden
original renderer. Pontus -> central Anatolia -> cached Heraclea -> Thrace ->
cached Amisos travel preserves camera/coarse owner and bounded two-entry cache.
Final GPU output has no engine/script or exit RID/resource/ObjectDB errors;
existing source-image export warnings remain. Source report is
`pontus-source/2026-12-21T15-12-19/validation.json` under terrain3d evidence.

Unchanged-anchor native samples: Heraclea land 123.5163 m, Amisos land 72.0001 m;
Sinope/Tios water -80 m, Amastris water -43.8907 m. Keep these three new water
anchors as unresolved fine-shore/contact work; do not move towns or force dry
terrain. Inspected Sinope/Heraclea/interior/coast-context/overview captures show
native relief, original scenery/layouts and near/far water; coarse shore steps
and source height/material transitions remain visible. This is regional coverage,
not full visual polish, contact acceptance or original streamed-parent parity.

Fresh `pontus-coverage-v1/receipt.json` binds **233 inputs and three passing
reports**; generation and immediate verification exit 0. Retained sources, native
regions, code, captures and all source/cold/manifest/GPU/routing logs. Earlier
completed manifests/receipts are unchanged; their runtime hashes are historical.
Two approved root launchers remain. See [PONTUS-NATIVE-COVERAGE.md](PONTUS-NATIVE-COVERAGE.md).
No live-region/fine-shore/seam/contact/gameplay or performance certificate. Prior
water anchors, lake authority mismatch, South boundary and loading gates remain
open. Next concrete geography: western Black Sea around Kallatis, Tomis and
Histria, preserving original source precedence and neighboring campaign travel.

### Northern Adriatic/Istria regional coverage verified — 21 December

Continuing authorized coverage-first gap around Nesactium, Emona and Segestica.
Building [14.7,45.5] parent from original northern physical buffers, island/frontier
precedence, then original Alpine/Balkan arithmetic with supplied source-regridded
parent. Source names are physical authoring buffers, not historical membership.
No generic Italy-mask override; actual selected source land mask retained.
Original corrected lake/river/identity contracts, prior manifests and two launchers
preserved. Source **63,428 checks pass**, max height error 0.00000000000057 m;
15,756 sampled points select the northern physical buffer, 72 central-frontier and
29 fallback. Original Alpine routine also checked independently with supplied
parent heights, not full original-renderer parent/picking certification. Report:
`istria-source/2026-12-21T14-48-25/validation.json` under terrain3d evidence.
Read-only original-adapter census: eight frame records, 12 corrected lake records
and 34 complete rivers. Cold native reload **4,356 checks pass**, maximum error
0.00017698055126 m, exit 0. Immutable native/presentation/catalog generated.
Routing **1,812 checks pass**, basic-only records 170 -> 167, evidence
`coverage-audit/2026-12-21T14-53-53/validation.json` under terrain3d evidence.
Headless startup emits known Windows certificate-store error.

Actual RTX 3060 / D3D12 campaign **671 checks passed**, exit 0:
`godot-prototype/evidence/terrain3d/istria-coverage/2026-12-21T14-54-33/validation.json`.
Includes **612 rendered lake-vertex/level comparisons**, 12 original corrected lake
records/topology/counts, 34 full rivers, complete canonical frame records/statuses,
three new record poses plus interior/lake/overview, source/native/query agreement,
native ground GPU contribution, near/far water and arbitrary pitch/yaw. Istria ->
northern Italy -> cached Nesactium -> Adriatic -> cached Emona retains native
camera/coarse owner and bounded two-entry cache, with original renderer hidden.
Nesactium, Segestica and Emona sample native land at 191.1280/151.5116/449.3029 m.
Final GPU output has no engine/script or exit resource errors; source-image export
warnings remain. Inspected Nesactium/Emona/lake-context captures show native ground,
original layouts/scenery and original water geometry; coarse shores/steps remain.
Lake-context ground query is land at 38.4242 m, not a lake-water/contact certificate;
visible-water/ground authority agreement and lake contacts remain open.

Fresh `istria-coverage-v1/receipt.json`: generation and immediate verification
exit 0, **227 inputs and three passing reports**, including original correction
sources, saved native regions, runtime/test code, captures and source/cold/manifest/
GPU/routing logs. Prior completed manifests/receipts unchanged after additive
catalog update. Only the two approved root launchers remain; `git diff --check`
passes. See [ISTRIA-NATIVE-COVERAGE.md](ISTRIA-NATIVE-COVERAGE.md).
No fine-shore/seam/contact/gameplay/live-region certificate. Earlier water-sampled
anchors, lake-authority mismatch, South boundary and loading/performance gates
remain open. Next concrete geography: audit remaining northern-Anatolian/Black Sea
coverage around Heraclea Pontica, Tios, Amastris, Sinope and Amisos; select bounded
original Anatolian/frontier/island source windows and verify neighboring travel.
Do not infer full coastal or gameplay parity from the regional routing census.

### Western Illyria regional coverage verified — 21 December

Continuing next authorized coverage-first geography. Building new [20,41.7]
regional parent with accepted original Balkan/island source rules. Explicitly
removed the generic Italy-mask override west of 20 E for this new builder.
Original sources/prior manifests and two launchers preserved. Original lake
corrections/holes/levels retained via the actual original read-only JSON adapter,
not raw lake polygons alone. Source **46,333 checks pass**, max height error
0.00000000000057 m; 11,583 sampled Balkan-domain points and zero island-domain
points (original precedence, not forced artificial coverage). Source report:
`illyria-source/2026-12-21T13-49-25/validation.json` under terrain3d evidence.
Cold reload **4,356 checks pass**, max error 0.00012206325437 m, exit 0.
Immutable native/presentation/catalog generated; full frame retains 15 original
settlement records, six original corrected lake records and 18 complete rivers.
Original correction path runs without entering a second campaign scene. Routing
**1,784 checks pass**, basic-only records 179 -> 170, evidence
`coverage-audit/2026-12-21T13-52-55/validation.json`. Restricted headless runs emit
known certificate-store startup error.

Actual RTX 3060 / D3D12 campaign **464 checks passed**, exit 0:
`godot-prototype/evidence/terrain3d/illyria-coverage/2026-12-21T13-53-15/validation.json`.
Includes **363 actual rendered lake-vertex/level comparisons** against the original
corrected-ring adapter, six lake triangle-count/topology records, 18 complete
rivers, full canonical frame records, nine new record poses plus interior/lake/
overview, source/native/query height agreement (including west of 20 E), native
ground GPU contribution, near/far water and arbitrary pitch/yaw. Illyria ->
Adriatic -> cached Illyria -> Greece -> cached Scodra preserves native camera/
coarse owner and two-entry cache; original renderer stays hidden. Final GPU
output has no engine/script or exit resource errors; source-image warnings remain.
Inspected lake-context capture shows original water geometry and native ground;
coarse shore/source steps and water/ground edges remain. Ground query at that lake
probe is -80.0000 m, not the rendered lake level: lake surface/contact authority
is not certified. Rhizon's unchanged town anchor samples water (-9.9969 m); other
eight newly routed record probes are land. Dry-contact/complete placement is not
claimed for Rhizon. Earlier shore anchors and South seam witness remain open.

Fresh `illyria-coverage-v1/receipt.json`: generation and immediate verification
exit 0, **216 inputs and three passing reports**, including original correction
sources, native regions, source/features, runtime/test code, captures and retained
source/cold/manifest/GPU/routing logs. Historical manifests/receipts unchanged after
additive catalog update. Only the two approved root launchers remain; final
`git diff --check` passes. See [ILLYRIA-NATIVE-COVERAGE.md](ILLYRIA-NATIVE-COVERAGE.md).
No live/fine-shore/seam/lake visibility/contact/gameplay certificate. Original
supplied-parent source arithmetic is verified, not full original parent sampling.
Next concrete geographic milestone: audit/connect remaining northern-Adriatic/
Istrian and adjacent inland gaps (currently Nesactium, Emona and Segestica in the
bounded 12–18 E / 44–48 N identity census) using original Alpine/Balkan/frontier
precedence and corrected water records. Preserve source contracts, existing owners,
canonical identities, old evidence and two launchers; loading/contact gates remain.

### Eastern Thrace/Bosporus regional coverage verified — 21 December

Continuing the next authorized coverage-first geography. Building new [27.9,41.5]
regional parent using original Mediterranean-island, central-European frontier,
Anatolian placement/land rules in original precedence, then source-regridded
context. No clamped Balkan heights extended past 25 E. Original inputs/prior
manifests preserved; no new launcher. Source verification **95,981 checks pass**,
max height difference 0.00000000000046 m. Regional-domain probes select 16,371
island and 7,524 Anatolian source points; central handoff tested separately at 400
outside-route points, not new covered geography. Report:
`thrace-source/2026-12-21T12-15-17/validation.json` under terrain3d evidence.
Earlier source candidate retained but rejected: it wrongly required a central
branch within a window where original island coverage takes precedence; production
source behavior unchanged. Cold reload **4,356 checks pass**, max error
0.00012183189392 m, exit 0. Immutable parent/presentation/catalog generated;
25 complete original frame records, ten newly routed research records, zero
original river/lake features selected. Routing **1,759 checks pass**, basic-only
records 189 -> 179, evidence `coverage-audit/2026-12-21T12-17-29/validation.json`.
Restricted headless checks emit known Windows certificate-store error.
Actual RTX 3060 / D3D12 campaign **108 checks passed**, exit 0:
`godot-prototype/evidence/terrain3d/thrace-coverage/2026-12-21T12-17-56/validation.json`.
Complete source IDs/coordinates/statuses, empty source hydrology, ten record poses
plus interior/strait/overview, source/native/query height agreement, actual native
ground GPU contribution, near/far water and arbitrary pitch/yaw pass. Thrace ->
Macedonia -> cached Byzantium -> western Anatolia -> cached Chalcedon preserves
native camera/coarse owner and bounded two-entry cache. Original renderer stays
hidden. Final GPU output has no engine/script or exit resource errors; existing
source-image export warnings remain. Inspected Byzantium/Bosporus captures show
native land/scenery/sea and a visible coarse channel. This is not open-channel or
arbitrary-strait-frustum certification. The chosen Bosporus point samples bank
land (73.8599 m); Byzantium/Chalcedon sample native land at 21.6336/25.6986 m.
Mesembria's unchanged anchor samples water (-53.7690 m); correct dry contact and
full settlement placement remain open there. Coarse source shores/seams remain.

Fresh `thrace-coverage-v1/receipt.json`: generation and immediate verification
exit 0, **220 bound inputs and three passing reports**, including original sources,
native regions, runtime/test code, captures and retained source/cold/GPU/routing
logs. Prior manifests/receipts unchanged after additive catalog update. Only the
two approved root launchers remain; `git diff --check` passes. See
[THRACE-NATIVE-COVERAGE.md](THRACE-NATIVE-COVERAGE.md).
No strait/shore/seam/contact/gameplay/live-region certificate. Earlier Thasos,
Itanos/Hierapytna anchors, South boundary and loading/performance gates remain.
Next concrete geographic milestone: audit and connect western Illyria around
Epidamnos/Apollonia/Lissos/Scodra with original Balkan/island sources and original
lake/river/settlement records. Do not inherit the generic builder's Italy-mask
override west of 20 E there; select the actual scoped source land policy. Validate
regional travel and preserve source/identity/feature contracts and two launchers.

### Macedonia/Thasos regional coverage verified — finalized 19 December

Continuing authorized northern-Greece coverage-first milestone. Source audit
identifies uncovered Macedonia/Thasos records; eastern Thrace/Byzantium remain
separate. Building new [22.8,41.4] 100 m regional parent with original Balkan
near triangles and rectangle/corridor blends, preceded by original Mediterranean-
island coverage/height/land rules where active. Existing regional priorities,
original sources/IDs, earlier manifests/receipts and two launchers preserved.
Independent original Balkan weight/elevation execution passes **62,125 checks**,
maximum height error 0.00000000000057 m, with 11,851 Balkan-domain and 3,680
island-domain points. Supplied-parent source arithmetic/precedence proof, not full
original-renderer parent-height or gameplay/contact parity. Source report:
`macedonia-source/2026-12-18T17-22-02/validation.json` under terrain3d evidence.
Cold native reload: **4,356 checks pass**, max error 0.00012201151094 m, exit 0.
Immutable parent/presentation/separate catalog generated. Full frame retains 10
original records; new route adds Thasos, Beroia, Edessa, Philippi, Stobi and
Herakleia Sintike. Source frame selects zero lake/river records; none invented.
Routing **1,724 checks pass**, basic-only records 195 -> 189, evidence
`coverage-audit/2026-12-18T17-22-50/validation.json`. Headless startup emits known
certificate-store error.

Actual RTX 3060 / D3D12 campaign **73 checks passed**, exit 0, evidence
`godot-prototype/evidence/terrain3d/macedonia-coverage/2026-12-18T17-23-34/validation.json`.
Full source records/statuses, empty original hydrology, six record poses plus
mountains/overview, source/native/query height agreement, actual native ground GPU
contribution, near/far water and arbitrary pitch/yaw pass. Macedonia -> Greece ->
cached Macedonia -> Aegean -> cached Thasos travel retains native camera/coarse
owner and bounded two-entry cache. Original renderer remains hidden. Final GPU
output has no engine/script or exit resource errors; source-image export warnings
remain. Inspected Thasos/Edessa captures show land/scenery and native water; coarse
shore/source-boundary steps remain visible. Thasos's canonical town anchor remains
regional source water (-80 m): route coverage is not correct dry contact or complete
settlement placement. Its identity/coordinate/status is unchanged. Crete's Itanos/
Hierapytna anchors and the South seam witness remain open too.

Fresh `macedonia-coverage-v1/receipt.json`: generation and immediate verification
exit 0, **208 inputs and three passing reports**, including original source rules,
native regions, runtime/test code, captures and retained source/cold/GPU/routing
logs. Historical manifests/receipts unchanged after additive catalog update.
Only the two approved root launchers remain; `git diff --check` passes.
See [MACEDONIA-NATIVE-COVERAGE.md](MACEDONIA-NATIVE-COVERAGE.md).
No shore/seam/contact/gameplay/live-region certificate. Source proof uses supplied
parent heights; full original-renderer parent sampling remains uncertified.
Next concrete geographic milestone: audit/connect eastern Thrace and Byzantium/
Chalcedon using original Anatolian/frontier/island source precedence; do not extend
the clamped Balkan source beyond its 25 E input boundary as new relief. Existing
western Illyrian, contact and loading/performance gaps remain open.

### Crete regional coverage verified — 18 December

Continuing authorized next coverage-first geography. New Crete source adapter
uses original Mediterranean-islands near/far triangle grids, land/coverage masks,
1.5 presentation and degree-edge morph from the original eastern/frontier rules;
not the Italy-only height sampler. Independent execution of unchanged original
sampling routines passes **17,021 checks**, maximum height difference
0.00000000000091 m, 5,608 regional land checks; source report at
`godot-prototype/evidence/terrain3d/crete-source/2026-12-18T16-54-23/validation.json`.
New versioned [25,35.2] regional parent: 4096-square / 100 m / 16 native regions.
Cold verification passes **4,356 checks**, maximum error 0.00009942500583 m,
exit 0. Immutable parent, presentation and separate Crete catalog generated.
Original rasters, earlier manifests and two launchers preserved. Full parent
frame contains 11 original records; the Crete-only route adds nine research
records (Knossos, Gortyn, Kydonia, Itanos, Phaistos, Lyttos, Hierapytna, Praisos,
Eleutherna). Melos/Knidos remain neighboring context. Zero original river/lake
records selected in the frame; none invented. Routing **1,689 checks pass**,
basic-only records 204 -> 195; evidence
`coverage-audit/2026-12-18T16-55-20/validation.json` under terrain3d evidence.
Headless checks emit the known Windows certificate-store startup error.
Actual RTX 3060 / D3D12 campaign **91 checks passed**, exit 0:
`godot-prototype/evidence/terrain3d/crete-coverage/2026-12-18T16-56-30/validation.json`.
Complete source records/statuses, empty original hydrology, all nine settlement
poses plus mountains/overview, source/native/query height agreement, actual native
ground GPU contribution, close/far water, arbitrary pitch/yaw and Crete -> Aegean
-> cached Crete travel pass. Native camera/coarse owner persist; original renderer
stays hidden. Inspected overview/Knossos captures show native ground, original
scenery/layout and sea. Interior probe height 3056.5425 m includes original 1.5
presentation. Itanos and Hierapytna canonical anchors sample regional source water
(-80 m): retained IDs/coordinates are not a dry-contact or settlement-placement
certificate. Fine coastal source/closure/contact work remains explicitly open.
Coarse shore/degree-morph steps remain. Final GPU process has no engine/script
or exit resource errors; existing source-image export warnings remain.

Fresh `crete-coverage-v1/receipt.json`: generation and immediate verification
exit 0, **204 bound inputs and three passing reports**, including original source
semantics, native regions, source/features, runtime/test code, captures and retained
source/cold/GPU/routing logs. Historical receipts/manifests unchanged after additive
catalog update. Only the two approved root launchers remain. `git diff --check`
passes. See [CRETE-NATIVE-COVERAGE.md](CRETE-NATIVE-COVERAGE.md).
No fine coast, seam, contact, gameplay or live-region certificate.
Next concrete geographic milestone: audit remaining northern Greece/Macedonia/
Thrace/Thasos source and identity gaps, select the next bounded original Balkan/
island-source parent and verify its connection to the accepted Greek/Aegean map.
Known South boundary, picking/building contacts and loading/performance blockers
remain open. Coverage-first steering continues; source-water anchors stay listed.

### Malta regional coverage verified — 18 December

Continuing next authorized geographic milestone. New Malta parent at [14.35,35.95]
uses original world/regional heights and Italy land mask, 100 m spacing. A smaller
1024-square grid with 16 native 256-square regions covers 102.4 km; no need to
retain the larger island parents' 409.6 km grid for Malta. Original rasters and
prior manifests unchanged. New internal scene and separate Malta catalog connect
the archipelago through the existing native owner/camera/cache and two launchers.
Cold verification passes **4,096 checks**, maximum error 0.00000749538938 m,
exit 0. Immutable native/presentation/catalog manifests generated. Exactly one
original settlement record (Melite), zero source rivers and zero lake records
in the bounded frame; no hydrology invented. Routing audit: **1,675 checks pass**,
basic-only records 205 -> 204, evidence
`coverage-audit/2026-12-18T16-40-50/validation.json` under terrain3d evidence.
Headless startup emits the known certificate-store error.

Actual RTX 3060 / D3D12 campaign **40 checks passed**, exit 0:
`godot-prototype/evidence/terrain3d/malta-coverage/2026-12-18T16-41-03/validation.json`.
Melite, Gozo and Comino are actual resident native land; recorded heights are
234.5975 / 103.8800 / 37.3178 m. Query/render agreement, visible native ground GPU
contribution, complete original Melite record/research status, empty original
hydrology, near/far and static-water behavior pass. Malta -> Sicily -> cached Malta
retains native camera/coarse owner across different native region sizes. Inspected
overview/Comino captures show native land/ocean; stepped shores and coarse scenery
placement remain visible. No engine/script or exit resource errors in final GPU
process output; existing source-image export warnings remain.

Fresh `malta-coverage-v1/receipt.json`: generation and immediate verification
exit 0, **185 inputs and two passing reports**, including saved native regions,
original sources/features, runtime/test code, captures and retained cold/GPU/routing
logs. Historical manifests/receipts unchanged after additive catalog update.
Only the two approved root launchers remain. `git diff --check` passes.
See [MALTA-NATIVE-COVERAGE.md](MALTA-NATIVE-COVERAGE.md).
No live-region, fine shore, seam, picking/building/contact or gameplay certificate.
Next concrete geographic milestone: inspect Crete's original Mediterranean-islands
height/coast/identity/feature sources, prepare a versioned native regional parent
from those sources, then integrate and prove Crete/Aegean travel in this map.
Do not assume the Italy-only sampler is sufficient for Crete. Known South boundary,
contacts and loading/performance blockers remain open.

### Corsica regional coverage verified — 18 December

Continuing the next authorized coverage-first geographic milestone. Building a
new original-source Corsica parent at [9,42.25], using the established regional
height/Italy land-mask 100 m pipeline. New internal scene/details and separate
immutable `detail-corsica-v1` catalog preserve Sardinia and older manifests.
Original route priorities remain: southern Corsica overlaps Sardinia's existing
route; northern Corsica overlaps the existing northern-Italy parent envelope.
The new route fills the previously basic-only middle, including Aleria, without
claiming one uniformly fine Corsica owner or certified joins. Cold verification
passed: 4,356 checks, maximum error 0.00010745835152 m, exit 0. Immutable native,
presentation and separate Corsica catalog generated. Parent-frame feature census:
six original records (Aleria plus mainland context), 11 complete source river
features and four original lake triangle records in the full parent frame, not
four claimed Corsican lakes. Routing passes 1,674 checks, basic-only records
206 -> 205; `coverage-audit/2026-12-18T15-50-45/validation.json` under evidence.
Headless startup emits the known certificate-store error.

Actual RTX 3060 / D3D12 campaign **103 checks passed**, exit 0:
`godot-prototype/evidence/terrain3d/corsica-coverage/2026-12-18T15-51-12/validation.json`.
Complete canonical records/statuses, original lake vertices/levels/topology/counts,
full river features, six geographic poses, actual native ground GPU contribution,
query/render height agreement and near/far water policy pass. Aleria remains
research. Corsica -> Sardinia -> cached Corsica -> northern source/overlap ->
Corsica passes with the same camera/coarse owner. Inspected Aleria and overview
captures show native land/scenery/river/ocean together; coasts and interior retain
coarse source steps. Ajaccio's chosen bay coordinate remains source water (-80 m),
not a dry-shore certificate. No engine/script or exit resource errors in final GPU
process output; existing source-image export warnings remain.

Fresh `corsica-coverage-v1/receipt.json`: generation and immediate verification
exit 0, **187 inputs and two passing reports**, including native regions, original
sources/features, runtime/test code, captures and retained cold/GPU/routing logs.
Historical receipts/manifests remain unchanged; the earlier Sardinia snapshot is
historical after the additive runtime-catalog update. `git diff --check` passes.
Only `Open-Italy-Sicily.cmd` and `Open-Continuous-Campaign.cmd` remain at root.
See [CORSICA-NATIVE-COVERAGE.md](CORSICA-NATIVE-COVERAGE.md).
No live-region, fine shore, seam, lake visibility/contact or gameplay certification.
Next concrete geographic milestone: Malta's original-source terrain and feature
census, connect through this same native campaign and verify Sicily/Malta travel.
Known South fine/coarse boundary, contacts and loading blockers remain open.

### Sardinia regional coverage verified — 18 December

Continuing authorized coverage-first rollout. New versioned Sardinia parent at
origin [9,40.3], derived from existing original world/regional heights and Italy
land mask with the established 100 m / 16-region parent pipeline. Cold reload:
4,356 checks, maximum error 0.00009982586243 m, exit 0. New immutable parent,
presentation-v2 and detail-additions-v2 manifests generated; previous catalog/data
untouched. Source census: five records in the parent frame (Caralis, Nora, Sulci,
Tharros and Aleria), 10 full river features, three original lake triangle records.
The deliberately Sardinia-only route adds four records; Aleria is still basic-only
in Corsica. Runtime routing audit passes 1,659 checks, reducing basic-only records
210 -> 206; final `coverage-audit/2026-12-18T15-12-02/validation.json` under evidence.
Restricted headless runs emit the known certificate-store startup error.

Actual RTX 3060 / D3D12 campaign: **97 checks passed**, exit 0, evidence
`godot-prototype/evidence/terrain3d/sardinia-coverage/2026-12-18T15-10-24/validation.json`.
Canonical records, original lake vertices/levels/triangle counts, complete river
features, six geographic views, actual native ground pixel contribution, matching
native queried heights, near/far water policy and Sardinia -> South -> cached
Sardinia travel pass. Original camera/world stay hidden; native camera/coarse owner
survive. Inspected Caralis, interior and overview captures show regional ground,
original scenery and ocean; coasts remain coarse and stepped. Final GPU output
has no engine/script or exit resource errors; source-image export warnings remain.
Earlier rejected GPU candidate and v1 manifests retained: fixture assumed missing
river top-level IDs and accessed report data after source teardown. V2 binds full
original river features and collects report before shutdown; no source edits.

Fresh `sardinia-coverage-v1/receipt.json`: generation and immediate verification
exit 0, **183 bound inputs and two passing reports**, including native regions,
original sources, runtime controllers, captures and retained logs. Earlier receipts
unchanged. See [SARDINIA-NATIVE-COVERAGE.md](SARDINIA-NATIVE-COVERAGE.md).
No live-region, fine shore, lakebed/visibility/contact or gameplay certification.
Next geographic milestone: original-source Corsica parent and feature census,
then integrate and verify travel in the same native campaign. Known South seam,
contacts and loading blockers remain open. Only the two approved launchers remain.

### Missing-detail census and Aeolian connection verified — 18 December

User accepts water optimization and authorizes continued missing-terrain work,
asking where/what remains. Whole-map basic substrate exists; prepared regional
detail is incomplete. Runtime routing audit: 1,634 checks pass, 210 original
settlement presentation records outside detailed routes. Evidence:
`godot-prototype/evidence/terrain3d/coverage-audit/2026-12-18T15-00-54/validation.json`.
Half-degree land probes are coarse diagnostics, not exact covered area; section
bounds overlap. A supplementary .02-degree original Italy land-mask census
detects island land missed by the half-degree grid. Restricted headless run emits
the existing Windows root-certificate-store error; assertions pass and exit 0.

Implemented lowest-priority southern-parent fallback only in previously unrouted
geography, constrained to actual interior native sample bounds. Connects Aeolian
islands north of Sicily without regenerating source rasters/manifests or changing
existing region priorities. **23 GPU checks pass**, RTX 3060 / D3D12, exit 0:
`godot-prototype/evidence/terrain3d/aeolian-coverage/2026-12-18T15-02-45/validation.json`.
Lipari native ground/authority height 184.0224 m and Stromboli 396.3129 m at the
recorded probes agree exactly. Return to Pellaro retains native data/camera/owner;
close water policy retained. No engine/script or exit resource errors in final
process output; existing source-image warnings remain. Earlier GPU candidate is
retained but rejected: its return assertion incorrectly required the original
Pellaro geographic bookmark to be dry land (it is water); fixture corrected without
changing any source height/classification. Island captures inspected. Coarse
100 m island relief has visibly stepped coasts; no new fine island raster, seam
or gameplay contact completion claim. `git diff --check` passes.

See [MISSING-TERRAIN.md](MISSING-TERRAIN.md) for remaining geographic detail:
nearby Sardinia/Corsica/Malta, Crete/remaining Greece; most Iberia, western/northern/
eastern Europe, Sahara/inland Africa and eastern map. All 35 approved presentation
records have a route; the 210 basic-only records keep original statuses/identities.
Next geographic milestone: prepare a versioned original-source Sardinia parent
and feature census, then connect it to this same campaign with GPU travel proof.
Known fine/coarse South seam, contacts and loading blockers remain open; this
coverage-first connection does not certify those. Historical receipts unchanged.

### Distant water rendering optimization verified — 18 December

User reports severe latency and asks for original-style close detailed water /
flat distant water. Added a native campaign material LOD controller: full accepted
ocean shader below 8 km; flat opaque native clipmap shader above 10 km, with
hysteresis between. Distant shader omits procedural waves, screen/depth refraction,
foam and transparency. Original rasters, terrain ownership and launchers preserved.

RTX 3060 / D3D12 actual campaign A/B: **37 checks passed**, exit 0, evidence
`godot-prototype/evidence/terrain3d/water-lod/2026-12-18T14-41-59/validation.json`.
Native viewport GPU medians detailed -> automatic: 12 km 11.239 -> 7.875 ms;
80 km 12.416 -> 8.746 ms; 600 km 6.922 -> 4.267 ms. About 30-38% lower GPU cost
at those distant poses. Detailed water restored on return to 2 km; inspected close
and 80 km captures. Whole-frame improvements are mixed: CPU/state/scenery/loading
work remains; this is not a sustained FPS claim or a full latency fix.

Native owner regression: **118 checks passed**, exit 0, evidence
`godot-prototype/evidence/terrain3d/native-visual-owner/2026-12-18T14-43-29/validation.json`.
24 pitch/yaw views, menu/research/political/static water, regional/strategic travel,
single camera/world and no legacy renderer switches. Both process runs had no
engine/script or exit resource errors; existing source-image export warnings remain.
`git diff --check` passed. See [WATER-LOD.md](WATER-LOD.md) for implementation,
measurement limits and exact results. Earlier completed receipts are historical
and were not regenerated after these controller additions.

Next concrete migration task remains consistent rendered/sampled fine/coarse
boundary correction at the 239.163 m South witness described below. Performance
follow-up should profile CPU/state/scenery stalls; water optimization alone does
not resolve those. Gameplay picking/building contacts remain uncertified.

### Shared coarse terrain and retained scenery verified privately — 15 December

Implemented `campaign_coarse_stream.gd` and `campaign_region_cache.gd`. Same coarse
and fine Terrain3D nodes, camera and world survive regional changes. A two-entry
LRU cache (active plus one inactive) retains original regional scenery/source
state; South -> Sicily -> South and strategic revisits reuse nine original South
scenery cells. Third-source central Italy evicts inactive Sicily. Inactive sources
stop scheduling and drain pending scenery/rivers/alignment against their original
still-active frame before parking. Hidden GPU regions are cleared at strategic
zoom. Cold source construction and geography-driven source/frame activation remain.
Only the two existing map launchers remain; no terrain/art/manifests regenerated.

Final RTX 3060 / D3D12 validations, under `godot-prototype/evidence/terrain3d/`:

- **147 checks**, `retained-regions/2026-12-15T18-03-56/validation.json`: exact coarse
  source height/control/uniforms; shared terrain/camera/world identities; source
  cell retention and inactive quiescence; bounded cache/LRU; strategic revisits;
  empty native datasets/cache and zero orphan MultiMesh nodes after close.
- **20,037 checks**, `continuous-scenery-adaptation/2026-12-15T17-54-36/validation.json`:
  exact source GPU buffers, bounded visible realignment, scheduling pause and close.
- **118 checks**, `native-visual-owner/2026-12-15T18-06-07/validation.json`: 24 angles,
  modes/menu and Sicily/central/South travel; zero original/base angle switches.
- **14 checks**, `native-owner-boot/2026-12-15T18-09-06/validation.json`: exact native
  launcher arguments, native-ready cover release at 44.266 s, F11/Escape/menu and
  complete close. No pending visible scenery at release.

All four final full consoles are clean, including exit-time resource/RID checks.
Earlier 146-check route reports leaked resources after the normal log closed and
are not accepted evidence. Cause: a non-rendering reference settlement coroutine
still held detached meshes during Roma/Neapolis assembly. Native close now stops
new reference updates and drains settlement/visual/building preparation as well
as scenery/rivers, then flushes deferred deletion. Final close waited 3.201 s for
that coroutine and left zero detached MultiMeshes. Original source code unchanged.
Inspected screenshots show native ground, ocean and retained vegetation together.
Fresh receipt `retained-regions-v1/receipt.json`; see
[RETAINED-REGIONS.md](RETAINED-REGIONS.md) for exact scope and lifecycle details.
Generation and immediate verification exit 0: 8,126 inputs, 20 evidence files,
8,117 prior inputs unchanged; four permitted controller/fine/scenery/test changes.

Remaining blockers: no peak RAM or frame-budget claim. Two CPU source/scenery
entries stay resident. Route coarse publication 301-428 ms; cached restoration
713/1,043 ms plus preceding parking work. Cold startup/loading still slow.
Actual South fine ownership perimeter: 128 finite samples, maximum source/coarse
delta **239.163 m** near **15.4719265 E, 38.1788796 N** (native vertices within two
source spacings of the edge). This is an open seam blocker, not a crack-width
measurement or boundary acceptance. Picking/building contacts remain uncertified.

Next concrete action: implement and prove a consistent rendered/sampled correction
at that actual fine/coarse ownership boundary, retaining immutable original
rasters, source manifests and accepted coast/water behavior. Validate boundary
heights/normals and motion across it before extending join certification along
Sicily/Strait/southern Italy. Keep shared owners, retained scenery, original
gameplay/state/settlement contracts and the two launchers. No public region live claim.

### Shared fine terrain verified privately — 15 December

Implemented one persistent host-owned fine Terrain3D node with at most a 2 by 2
window of accepted source-native regions. Same fine node and native camera survive
Strait -> Taormina -> Etna -> Taormina, including differing region dimensions.
Parent/fine ownership uses actual resident masks; source fine nodes are retired.
Coarse terrain/scenery still load as regional scenes. Original renderer remains
non-rendering reference/UI/state only. This is not completed shared map streaming
or a public region activation. Only the two approved launchers remain.

Scenery keeps its previous complete visible GPU buffer during height realignment;
repeated terrain updates restart unfinished sampling. Source cells and non-height
attributes survive. Native tree selection waits using original scenery proxies.
No native data, art, regional manifests or settlement identities regenerated.

Final RTX 3060 / D3D12 checks, under `godot-prototype/evidence/terrain3d/`:

- Fine streaming **58 checks**, `shared-fine-stream/2026-12-15T16-47-30/validation.json`:
  exact height/control images, zero sampled source-height error, live custom
  shader uniforms, actual water-disabled GPU ground contribution, retained cells,
  six publications, maximum four tiles, minimum 7,156 visible instances on local
  motion and zero renderer switches. Inspected Sicily image restores ground,
  native ocean and vegetation together.
- Scenery **20,036 checks**, `continuous-scenery-adaptation/2026-12-15T16-28-26/validation.json`:
  exact original synchronous buffers, visible complete-buffer retention, repeated
  authority changes, bounded samples, revision closure, retirement and close.
- Orbit/modes/core travel **118 checks**, `native-visual-owner/2026-12-15T16-50-26/validation.json`:
  24 pitch/yaw views, zero base/original angle switches, preserved camera/world,
  menu, political/research/static water modes and Sicily/central/South travel.
- Actual native launch **14 checks**, `native-owner-boot/2026-12-15T16-55-28/validation.json`:
  exact launcher `--view=pellaro` arguments, native-ready cover release at 40.087 s,
  F11/Escape/menu, original model identity and orderly close. No visible pending
  scenery at release. Earlier run without the launcher argument is not evidence.

All four final logs have no engine/script errors. Receipt:
`shared-fine-stream-v1/receipt.json`; generator/verifier:
`tools/terrain3d-shared-fine-receipt.mjs`. Prior-input preflight preserves 8,112
inputs; only native owner, scenery decorator and scenery test changed. See
[SHARED-FINE-STREAM.md](SHARED-FINE-STREAM.md) for implementation and pitfalls.
Receipt generation and immediate verification exit 0: 8,121 inputs, 21 evidence
files. Previous completed receipts/reports are retained unchanged.

Remaining blockers: Strait publication still 273-425 ms (all measured source
publications 25-425 ms); no frame-budget completion claim. Fine GPU map window
uses at most 16,777,216 texels versus the Strait source's 25,165,824; CPU source
images and initial full source loading remain, so no peak RAM reduction claim.
Interior fine/parent height differences reached 292.78 m; this is not a seam
measurement or boundary acceptance. Gameplay picking/building contact gates remain.

Next concrete action: extend persistent ownership to coarse ground across
Sicily/Strait/southern Italy and retain regional scenery, replacing scene-driven
handoffs. Measure actual resident-window/source boundary heights, coasts and
water continuity before calling any join seamless. Preserve current fine ground,
native materials/ocean policy, existing gameplay/state contracts and two launchers.

### Launcher consolidation completed — 15 December

Exactly two root CMD launchers remain: original `Open-Italy-Sicily.cmd` and new
`Open-Continuous-Campaign.cmd`, both unchanged. Archived 47 other root CMDs and
eight top-level Godot preview PS1s under `docs/terrain3d/archived-launchers/` with
non-executable `.txt` extensions. Archive manifest records original paths, sizes
and exact SHA-256 hashes for all 55 files (11,409 bytes). No current native-owner
receipt input is relocated; original `run.ps1` and commands such as `-View etna`
continue to work. Developer tools/evidence scripts remain outside normal entry
points. Root README identifies the two map versions.
Verification: all 55 archive byte lengths/hashes match; only two root CMDs and
the single original top-level project PS1 runner remain. Retained launchers and
runner have no Git diff. Current native-owner receipt verifies 8,115 inputs and
16 evidence files, exit 0. Milestone JSON parses and `git diff --check` exits 0.

Workspace audit: approximately 47.1 GiB of disk storage, primarily Git (16.07),
map data (14.50), evidence (7.59) and scratch (6.43). No Godot process was running.
Launcher cleanup is not a RAM or substantial disk-space reduction. No assets,
terrain data, completed evidence, Git history or caches were deleted. Details:
`STORAGE-AUDIT-2026-12-15.md`. Next migration action remains shared native fine
ground/scenery streaming; keep reference rendering disabled in the new map.

### Native visual owner correction verified — 15 December

Added `campaign_native_owner.gd` and `campaign_native_background.gd`; the continuous
boot now selects the new owner. Implemented architecture: one native map world and
persistent metre camera, original reference camera non-current and world hidden,
regional tile-mask clipped distant geography in the same world, no angle/menu
handoff to the old map. One private visual authority routes regional ground and
reference-derived distant geography. Sealed regional scripts/data are untouched.
The original baseline reproduces **8/24** pitch/yaw views switching to the coarse
base (`native-visual-owner/2026-12-15T13-07-46/`). Those angle witnesses did not draw legacy
ground, but the old policy also explicitly restores that renderer for menus/modes.
The first new-owner GPU candidate keeps detailed South visible **24/24** with
zero base/legacy switches; its viewport-enumeration assertion failed and is not
final acceptance. PNGs at 8 and 48 degrees were visually inspected, showing stable
native ground, water and vegetation. Added source-data native political/research/
water adapters and asynchronous visual snapshots of functional building models.
The renderer is now a sibling of the reference campaign in the actual boot.
Final RTX/D3D12 ownership/modes/core travel validation passes **118 checks**, exit
0, at `native-visual-owner/2026-12-15T13-13-36/validation.json`. All 24 pitch/yaw
combinations retain detailed South; zero angle-driven base/legacy switches. The
single map viewport and persistent camera/world survive menus, research, native
static/animated water, political mode and travel through Sicily, central Italy
and South. Native research labels match all 674 source-eligible references;
35 approved labels retain identities. Plugin internal MouseViewport/DBufferViewport
passes explain the initial enumeration failure; final topology distinguishes those
utility passes from the campaign map viewport.

Actual continuous launcher validation passes **14 checks**, exit 0, at
`native-owner-boot/2026-12-15T13-20-23/validation.json`: native-ready cover release,
reference camera inactive, independent sibling visual owner, original UI/model,
F11, Escape, menu and close without restoring original ground. Startup now uses
`campaign_native_loading.gd`, disables old landscape preparation and waits for
native terrain/scenery (39.584 seconds measured). The first boot fixture failed
F11 because it kept GUI input disabled; final input delivery is enabled and passes.
Final logs have no script/shader, worker-cleanup or ObjectDB leak warnings.

Evidence paths above are relative to `godot-prototype/evidence/terrain3d/`.
Receipt `native-visual-owner-v1/receipt.json` verifies **8,115 inputs / 16 evidence
files**, retaining **8,106 prior inputs unchanged**; only the existing continuous
boot changes, plus newly bound native owner/context/features/loading/test code.
Generator `tools/terrain3d-native-owner-receipt.mjs` (`--verify`). Details and
limits: `NATIVE-VISUAL-OWNER.md`. Startup, low-angle and political PNGs inspected.
No completed migration, native contact/picking parity or region activation claim.
Functional building model snapshots render natively, but contact/placement parity
remains gated. Next concrete implementation: shared fine ground/scenery streaming
instead of focus-driven whole regional scene replacement, with adjacent coast/
water continuity proof. Do not restore old rendering or resume polishing the old
hybrid controller as the destination. Existing 14 December performance evidence
describes that historical controller, not a new-owner performance certificate.

<!-- sequential-publication-start -->
### Repository publication — 15 December

All terrain, regional/runtime integration and verification evidence have been published as 18 separately pushed commits. This final documentation commit completes the 19-commit checkpoint.
Each batch is at most 150 MiB of source files and is pushed before the next
commit. Last verified published commit: `06008a6abf82189219b70e5c1a487abbe5502a1e` (Preserve Terrain3D migration validation and visual evidence (3/3)).
The latest scenery receipt verifies 8,107 inputs / 21 evidence files; original
region manifests and completed validation records are retained. No new region
activation or migration feature is claimed by this repository checkpoint.
Local restart journal: `.runtime/commit-push/progress.json`. Continue cold region
initialization after publication.
<!-- sequential-publication-end -->

### Bounded native scenery alignment verified — 14 December

The user authorized continuing after prepared-tree verification. Added additive
`campaign_continuous_scenery.gd`, a decorator around the existing private scenery
producer. It keeps original generation/cache/placements, claims newly uploaded
nodes before the sealed synchronous adapter sees them, hides only unfinished new
batches and corrects Y over successive ticks (128 sample maximum, 2 ms cooperative
target). Completed buffers/materials/visibility bounds publish together. Original
ready vegetation remains visible. Native trees skip partial nodes and reselect
once a whole cell finishes without requiring camera movement. Owner mutation revisions
cover partial work; retirement and close cancel it before original shutdown.

Exact GPU comparison with the sealed synchronous adapter passes **9,772 checks**,
exit 0, including all non-Y buffer attributes, final full buffer equivalence,
readiness/revision ownership, retirement and close. The first headless attempt
failed because the dummy renderer returns empty MultiMesh buffers; it was stopped
and the validator now explicitly requires a real renderer. Successful RTX log:
`.runtime/terrain3d/continuous-scenery-source-exact-final.log`. This is synthetic surface
equivalence, not live-map acceptance. Initial live motion passes 24 checks:
`continuous-motion/2026-12-14T19-56-01/`, max native alignment tick 14.965 ms
versus prior synchronous 94.271 ms. Minimum 7,156 actually visible aligned GPU
instances; no visible partial batches. It also increased CPU tree reselection
work, so the final candidate wakes selection once per completed cell rather
than each species batch. Final exact GPU suite includes this batching and
closed-state behavior. Prepared tree geometry is unchanged; its manifest binding
was refreshed for the changed additive tree-selection script. A subsequent
candidate retained a 65.112 ms alignment outlier, despite lower overall tree
reselection work. Final code now uses `terrain_instance_source.gd`'s original
CPU upload snapshots for new unadapted nodes instead of renderer readbacks,
with conservative readback fallback for unbound nodes. GPU exact suite exercises
both paths and verifies identical output. Final live run explicitly requires
producer snapshots and zero renderer reads; stage timing is recorded rather
than assuming the 2 ms cooperative target is a hard latency guarantee.
Final RTX/D3D12 verification is complete:
- Exact GPU source equivalence **9,772 checks**, exit 0:
  `continuous-scenery-adaptation/2026-12-14T20-02-13/validation.json`.
- Live motion **25 checks**, exit 0:
  `continuous-motion/2026-12-14T20-02-19/validation.json`. Detailed vegetation
  remains visible 240/240 frames, minimum 7,156 actually visible aligned GPU
  instances, zero partial visible batches, 169 source snapshots and zero renderer
  reads. Maximum alignment update **13.838 ms** versus prior **94.271 ms**;
  sample chunk max 2.189 ms, atomic publication max 12.841 ms. Hard sample limit
  128 holds (observed max 80). Mean motion frame 38.899 ms, p95 70.978 ms,
  worst 432.844 ms; remaining large frame spikes are not resolved.
- Live core route **70 checks**, exit 0:
  `continuous-campaign/2026-12-14T20-03-52/validation.json`. Sicily, inland South,
  Pellaro, central Italy and return preserve camera/UI/building model, geographic
  projection/resize, original menu/base/strategic fallbacks, coast cache integrity
  and producer cleanup. Final logs have no script/shader errors, worker cleanup
  or leak warnings. A final null-scenery close guard also passes parse checking.

Evidence paths above are relative to `godot-prototype/evidence/terrain3d/`.
Receipt `continuous-scenery-adaptation-v1/receipt.json` binds **8,107 inputs and
21 evidence files**, retaining **8,099 previous inputs unchanged**. Generator:
`tools/terrain3d-scenery-adaptation-receipt.mjs` (`--verify`). Historical receipts
and completed validation records remain unchanged. Full implementation/results:
`CONTINUOUS-SCENERY-ALIGNMENT.md`. No region activation or whole-map frame budget
claim. Next concrete implementation: split measured cold region initialization,
starting South, without breaking regional hooks or source validation; then
continue shared fine ground/actor ownership and native gameplay contacts.

### Prepared original tree loading verified — 14 December

The user authorized continuing after the local vegetation continuity fix.
Added opt-in `--profile-load` diagnostic subclasses for South initialization,
detail processing and campaign native trees; default regional scenes/data remain
sealed. First live RTX/D3D12 motion profile passes **21 checks**, exit 0, in
`godot-prototype/evidence/terrain3d/continuous-motion/2026-12-14T19-30-56/validation.json`.
South synchronous setup measured 8278.973 ms: manifest/hash work 1678.393 ms,
terrain construction 3743.434 ms (including 584.792 ms texture/asset construction),
detail preparation 1932.682 ms. Detail process maximum 1094.534 ms; scenery
adaptation maximum 109.070 ms. These measurements do not yet identify the
remainder of that process spike. Native presentation stayed visible 240/240 frames.
Second profile (`continuous-motion/2026-12-14T19-35-42/`) localized the expensive
work: native tree asset preparation max 519.692 ms; tree update max 767.621 ms.
Implemented prepared unchanged olive/pine geometry (2.66 MB), checked source and
artifact hashes, background resource requests and independent per-owner material
containers. Remaining families use their existing source binary-model path.
Also bound new full model preparation to one species per update, retaining source
proxies until replacement is ready. Added complete claiming/draining of background
requests: intermediate GPU runs passed assertions but leaked 1–2 unclaimed
background results at exit; those runs are retained and are not final acceptance.
Final headless source equivalence / independent material ownership / background
request completion / fallback validation passes **795 checks**, exit 0. Final
RTX motion (`continuous-motion/2026-12-14T19-43-13/`) passes **22 checks**, exit 0,
without script/shader errors, worker cleanup or leak warning. Max tree update
211.495 ms versus 767.621 ms; maximum overall motion frame remains 350.202 ms.
Detailed vegetation stays visible 240/240 frames with minimum 5,981 ready plants.
Final live cross-region cleanup validation
(`continuous-campaign/2026-12-14T19-44-40/`) passes **70 checks**, exit 0, without
script/shader errors, worker cleanup or leak warnings. Sicily, South inland,
Pellaro, central Italy and return retain original camera/UI/building model,
fallbacks and coast cache integrity. Full implementation, measured limits and
evidence: `CONTINUOUS-PREPARED-TREES.md`.
No region cutover is claimed. Next concrete implementation: bound native scenery
adaptation/uploads (94.271 ms measured maximum in final motion), then split
measured synchronous cold setup without breaking regional hooks. Shared fine
ground/actors and native gameplay contacts still remain migration requirements.
Historical `continuous-motion-v1` receipt remains unchanged; new diagnostic code
changes its bound controller/test inputs. New receipt:
`continuous-prepared-trees-v1/receipt.json`, generator
`tools/terrain3d-prepared-trees-receipt.mjs` (`--verify`).
Receipt creation/verification passes: **8,103 inputs, 21 evidence files**.
`git diff --check` exits 0; ledger JSON parses. No existing source save is changed.

### Camera-motion vegetation fix verified — 14 December

The user's disappearing-vegetation report is reproduced and fixed for local
movement within covered native terrain. Baseline camera travel crossed scenery
cells and revisited Pellaro: **176/240 frames** incorrectly hid the detailed view
behind the bare base while ready vegetation still existed. Final candidate keeps
the detailed scene visible **240/240 frames**, with **zero bare-base frames**,
zero coverage failures and minimum **5,981 ready plants** throughout that route.
This is a local continuity fix, not a claim of vegetation in every base-map area.

Implemented in additive campaign code; sealed regional viewers/scripts, terrain,
settlement identities, water geometry and art remain unchanged:
- `campaign_continuous_terrain.gd` gates presentation on actual terrain readiness
  and coverage, not whether every scenery/river job is finished. Ready vegetation
  stays on screen while new cells load.
- `campaign_continuous_render_lease.gd` hides the covered original Node3D world
  and suppresses its new scenery jobs. Camera, UI, simulation and existing jobs
  continue; original visibility/prefetch state restores on fallback/shutdown.
  No global viewport-disable ownership is taken and cache modes are not changed.
- `campaign_continuous_trees.gd` keeps original placements and lightweight tree
  proxies. Full source models are selected by crown pixel size (20 px entry /
  16 px retention), capped at 96; close native trees are verified uploaded.
  Tree normal-matrix inversion is computed once per mesh rather than per vertex.
- Application close stops new original jobs and joins existing scenery/river work.
  Intermediate runs exposed a thread cleanup warning; final motion/startup/core
  route logs have no such warning after the drain fix.

Final RTX 3060 / D3D12 verification:
- Motion **21 checks**, exit 0:
  `godot-prototype/evidence/terrain3d/continuous-motion/2026-12-14T18-31-46/`.
  Compared with baseline `2026-12-14T18-02-37/`: mean frame **64.664 -> 48.209 ms**,
  p95 **116.428 -> 65.110 ms**, worst final frame **396.628 ms**. Original viewport
  GPU time **19.567 -> 0.971 ms**. Short controlled desktop samples; not a sustained
  FPS/global streaming guarantee. Original world processing/model/camera identities,
  ready vegetation, close native trees and menu/quit restoration pass.
- Full native Pellaro startup, Settings modes, research/static-water fallback,
  F11/Escape and pending-worker close **19 checks**, exit 0:
  `godot-prototype/evidence/terrain3d/continuous-boot/2026-12-14T18-34-30/`.
- Live Sicily -> inland Calabria -> Pellaro -> central Italy -> Sicily plus
  original menu/base/strategic fallback **70 checks**, exit 0:
  `godot-prototype/evidence/terrain3d/continuous-campaign/2026-12-14T18-47-34/`.
  Actual cache contents/array ownership are checked; requiring a positive detach
  counter was obsolete once hidden work was suppressed. The earlier 69/70 run is
  retained as a failed harness candidate. Focused cache ownership: **6 pass**.
  Catalog/initial island-mainland ownership: **46 pass**.

New immutable motion receipt:
`godot-prototype/evidence/terrain3d/continuous-motion-v1/receipt.json`;
verify with `node godot-prototype/tools/terrain3d-continuous-motion-receipt.mjs --verify`.
The old coverage-v1 receipt remains a historical snapshot; its runtime-code hashes
intentionally predate this patch. Do not rewrite it or sealed regional records.
Motion reproduction and changed-code/new-evidence bindings are separate from it.

Launch is unchanged: `./godot-prototype/run.ps1 -View continuous`.
Remaining: native GPU time is still ~31 ms in the final sample, cold cell work
still hitches, and this core route records a **27.532 s** regional transition.
The geographic base remains without streamed vegetation where a detailed region
is unavailable or finite coverage/frustum guards require fallback. Fine shared
ground/scenery ownership, native picking/live contacts and final feature/OS
lifecycle gates remain unfinished. No region is campaign-live; no default cutover.
Next concrete work: profile/bound native cell adaptation and GPU scenery cost,
then remove synchronous regional initialization while keeping current forests
visible. Continue shared Sicily/Strait/southern ownership; no viewer expansion
or Roman art redesign. Changes remain local, uncommitted and unpushed.

### Earlier in-progress motion notes (superseded by the verified patch above)

### Camera-motion vegetation fix in progress — 14 December follow-up

User reports initial vegetation disappears while navigating and the map is laggy.
Confirmed in code: the campaign controller replaces the entire detailed scene
with the vegetation-free base whenever new scenery cells or river work are
pending. Original 3D rendering and scenery generation also continue underneath.
The prior coverage tests visited settled destinations and did not prove moving
camera continuity. Do not repeat that coverage result as proof this bug is fixed.

Implemented candidate: terrain readiness/coverage continues to guard presentation,
but pending scenery no longer replaces ready vegetation with the bare base.
Additive `campaign_continuous_render_lease.gd` hides only the covered original
Node3D world and sets original scenery's new-job prefetch threshold to zero.
It keeps camera/UI/simulation and existing producers running and restores prior
visibility/scheduling on original fallback and shutdown. It does not change
prebaking/cache destinations or any sealed regional scripts/assets/manifests.
`show_base()` no longer resumes/repauses original rendering/ocean every frame.
These changes parse; GPU motion/fallback and performance verification is pending.

Baseline recording is running with a preserved pre-change controller at
`.runtime/terrain3d/campaign-continuous-motion-baseline.gd`; log
`.runtime/terrain3d/continuous-motion-baseline-1.log`. The new actual-campaign
motion harness crosses local vegetation-cell boundaries and revisits Pellaro,
measuring detail-pending/bare-base/native frames, real ready vegetation, uploaded
native instances, frame times and original visibility/scheduling restoration.
Next: collect baseline, run fixed candidate on the identical route, inspect
captures and error logs, then verify existing startup/settings/window fallback.
Do not run overlapping game instances when comparing desktop timing.

The completed coverage-v1 receipt below remains an immutable historical snapshot;
its code fingerprints intentionally differ during this follow-up. Retain it and
write new motion evidence rather than overwriting the old record. No live region
or full gameplay/streaming parity claim. Fine shared ownership and long regional
initialization stalls remain separate work after this reported regression.

### Continuous visual coverage stage verified — 14 December

The first coverage stage is implemented and verified; **campaign migration remains
IN PROGRESS, with no live regions**. One private metre-space substrate now covers
the original map extent using all 25 source sections. A bounded four-region
Terrain3D window supplies 100 m close ground; a sparse 6.4 km derived overview
supplies distant coverage. All 581 source identity/coordinate/approval bindings
remain intact. Twenty-three prepared detailed landscapes route geographically
under the original campaign camera/UI/model in one OS window. Their detailed
terrains are still separate private scenes, not yet one fine-ground authority.

Launch from the repository root:
`./godot-prototype/run.ps1 -View continuous`.
It starts at original Pellaro, uses the tested RTX 3060 / Direct3D 12 adapter 0
path, and defaults to geographic terrain at strategic zoom. Existing bookmarks
also work with `-View <name> -Continuous`. `Open-Continuous-Campaign.cmd` has the
same Pellaro/terrain/renderer defaults. The normal original launch is unchanged.
Settings hides the separate regional launch buttons and provides one **Map view:
Terrain / Political** toggle. Existing political shading is retained when chosen.
Research markers, static water, management/inspection and functional-building
proximity retain original rendering until native equivalents are integrated.
Fresh Pellaro uses the original island mask to select southern mainland terrain;
fresh Messana remains Sicily, while already loaded overlap ownership stays stable.

Verified evidence:
- Direct substrate: **1,367 GPU checks**, exit 0, on Intel Vulkan and RTX/D3D12.
  RTX report: `godot-prototype/evidence/terrain3d/continuous-base/2026-12-14T16-35-58/`.
- Actual original campaign, **live simulation and animated water**: **288 checks**,
  exit 0, all 23 distinct landscapes / 25 route witnesses / 24 load transitions.
  UI/camera/building-model identities and campaign terrain publication are retained;
  native bounds/projection/resize, geographic base fallback and shutdown pass.
  Report/captures: `godot-prototype/evidence/terrain3d/continuous-campaign/2026-12-14T16-54-46/`.
  Log `.runtime/terrain3d/continuous-campaign-validation-10.log` has zero
  script/shader/renderer errors; existing raw-image export warnings remain.
- Actual boot/startup cover, correct detailed Pellaro, F11/Escape input, Settings
  terrain/political roundtrip, research/static-water fallback and close with a
  genuinely running terrain worker: **19 checks**, exit 0. Report/capture:
  `godot-prototype/evidence/terrain3d/continuous-boot/2026-12-14T17-21-43/`;
  log `.runtime/terrain3d/continuous-boot-gpu-4.log`. Earlier boot passes 9/10
  checks are separately retained. OS close-signal delivery, minimization and
  in-process reopen are not implied by the cooperative handler test.
- Latest headless catalog/initial island/mainland routing: **46 checks**, exit 0.
  Direct source/census arithmetic: **1,319 checks**, max 1.5290879673557356e-10 m.

Coverage fingerprint receipt:
`godot-prototype/evidence/terrain3d/continuous-coverage-v1/receipt.json`.
Verify with `node godot-prototype/tools/terrain3d-continuous-coverage-receipt.mjs --verify`.
This binds the visual-stage code/data/evidence, not a gameplay cutover certificate.
The sealed snapshot verifies **8,087 input files and three validation reports**;
captures remain retained in the report directories. A separate `--verify` run
passes. Final GPU logs contain zero script/shader/renderer errors; launcher syntax
and `git diff --check` pass. No test game process remains running.

Limits remain material: observed regional transitions take **6.102–23.985 s**;
direct RTX worker builds take 3.907–7.663 s and main-thread native publication
327–537 ms. Async whole-scene initialization and interactive publication budgets
are unfinished. Coarse overview and window-edge sampling do not certify fine
shore/bank/water seams, arbitrary frusta, picking or live building contacts.
Detailed scenery snapshots remain private; actual functional settlements still
use the original campaign's renderer and state. Preserve all sealed datasets,
canonical identities, feature/save contracts and original rollback rendering.

**Next concrete action:** move prepared fine ground/shore/water into shared
streamed ownership on the continuous substrate, starting Sicily/Strait/southern
Italy, then transfer actual actors/picking/contacts to that authority/revision.
Keep broad map coverage available while doing this; defer regional art cleanup
and further standalone-viewer expansion. Meet publication/parity/budget gates
before activating this as the normal campaign. Roman art remains deferred.
All changes are local, uncommitted and unpushed. Earlier failed/partial runs are
retained below; do not mistake them for accepted verification or regenerate them.

### Earlier coverage verification notes (superseded by the stage above)

### Latest verification update — coverage follow-up still in progress

The additive whole-map base now passes **1,367 direct GPU checks** on both Intel
Vulkan and **RTX 3060 / Direct3D 12**. Latest RTX evidence:
`godot-prototype/evidence/terrain3d/continuous-base/2026-12-14T16-35-58/`;
log `.runtime/terrain3d/continuous-base-d3d12-gpu-1.log`. Four native regions per
window, camera rebasing, actual overview land pixels, all 581 original identity
bindings, approved-only label census, sampled perimeter heights and cooperative
close pass. RTX workers: 3,907–7,663 ms; main-thread native publication:
327–537 ms. This still misses an interactive publication budget.
Catalog geographic/resource checks: **44 passed**, 23 prepared landscape routes.
The source policy and all generated derivatives remain additive, metre-native,
private and explicitly not campaign-live. Source/census arithmetic: 1,319 passed.

Integrated candidate 7: **67/68 assertions**, failing geographic strategic
coverage because the original functional-building guard grew its radius at all
zooms. Guard is now restricted to its old <=120 km detail range. Candidate 9's
later base/strategic checks pass, but the run fails Sicily readiness after a
325,563 ms initialization/warm-up. It is NOT accepted. Candidate 8's live Intel
sweep reaches Sicily/south/central/Adriatic/Aegean/central Anatolia, then times
out at eastern Anatolia with initialization still busy. It was explicitly stopped
afterward; logs/captures remain, with no completed acceptance report. Two game
processes overlapped for part of these runs, so no isolated performance claim.

Vulkan currently enumerates only Intel. Selecting the installed NVIDIA Vulkan
manifest per process fails initialization and Godot falls back to Direct3D 12.
Direct3D adapter 0 exposes the RTX and passes the direct substrate suite. No
Windows driver/settings changes were made. The additive launchers currently
select Direct3D 12 / adapter 0. `run.ps1 -View continuous` starts original Pellaro
under the integration; `-View <existing-name> -Continuous` keeps that bookmark.
The default original launcher path stays unchanged. PowerShell launch script
parses; full boot/window verification is still pending.

**Earlier pending run, now completed above:** full live RTX/D3D12 candidate 10,
`.runtime/terrain3d/continuous-campaign-validation-10.log`. No other game process
was active at its launch. Finish/inspect this run; do not imply success from the
direct substrate suite. Then run `tools/campaign-continuous-boot-validate.gd`
with `--view=pellaro --building-test-no-save` for actual boot/startup/F11/Escape
and cooperative close with pending native work. That harness parses but has not
yet run. OS close delivery, minimization and reopen remain additional gates.

The detailed regional scenes still own independent private terrains. Joining their
fine ground/shore/water and actors into the base's authority remains substantive
implementation work, beyond connecting their geographic camera routes. Gameplay
picking/contacts, exact fine seams, bounded initialization and default activation
remain unfinished. No campaign region is live; no full migration completion claim.

### Whole-map connection work in progress — 14 December follow-up

The user's "so go" authorizes implementation of continuous coverage first.
Additive `campaign_continuous_base.gd` now supplies a whole-map metre-space
overview plus a worker-built 100 m native close window on one private authority.
It uses all 25 original physical-section source grids and retains all 581
settlement identity/coordinate/approval records. Native ground is never scaled:
the installed plugin clamps ground spacing above 100 m, independently verified.
Each close window is four 256-node native regions; workers cancel/drain on close.
The 6.4 km sparse overview is a distant representation, not fine regional terrain.
The existing accepted detailed regional landscapes are not replaced by this base.

New derivatives are under `data/terrain3d/continuous-base/`; completed original
regional manifests/receipts remain unchanged. The controller now has the substrate
under its regional presentations; geographic gaps/zoom may use it, while gameplay
and political/management fallback remain original. A new read-only catalog routes
the 21 prepared non-central regional scenes (plus existing Sicily/central), but
the newly cataloged routes have NOT yet passed integrated GPU verification.
`run.ps1 -View etna -Continuous` selects the additive boot using the familiar
launcher. This command's full startup/window path is not yet verified.

Verification so far: independent source/overview/census **1,319 checks pass**,
maximum source difference 1.5290879673557356e-10 m. First direct substrate GPU
run passes **1,363 arithmetic/lifecycle checks**, exit 0, on **Intel UHD Graphics**,
not the previous RTX device. Evidence:
`godot-prototype/evidence/terrain3d/continuous-base/2026-12-14T16-14-05/`.
Five actual native windows built in 3,741–7,024 ms on a worker; all four regions,
camera rebases, sampled overview/native edge heights and cancellation pass.
Screenshot inspection caught invisible upper overview faces despite that test
pass; this run is NOT visually accepted. Overview culling has been corrected and
a second GPU invocation with actual visible-land pixel assertions is running
(`.runtime/terrain3d/continuous-base-gpu-2.log`). Controller/base parsing and four
retained routing checks pass. No actual campaign-wide feature or seam claim.

Next: inspect corrected overview captures and GPU result, then run the actual
campaign route with substrate fallback, cataloged regions and launcher lifecycle.
Retain failed candidates. Shared fine-region ownership, exact shore/water parity,
native gameplay picking/contacts and default activation remain unfinished.

### Windows update / reboot handoff — 14 December

Work is paused at the verified first continuous-camera integration checkpoint
below. No development action needs to remain running across the reboot. The final
GPU regression finished with exit 0; its report is saved on disk, not just in chat.
All implementation changes are local and uncommitted/unpushed. Preserve existing
uncommitted regional work; do not reset, clean or regenerate completed manifests.

After restart, work from `C:/Users/brand/HistoricalGame` and read this checkpoint
plus `CONTINUOUS-CAMPAIGN-INTEGRATION.md`. Resume the authorized **single original
campaign map** integration, not separate regional viewer expansion.

First concrete action: launch `Open-Continuous-Campaign.cmd` and verify its full
startup/loading flow, F11/Escape restore behavior, and closing while native terrain
is loading. The 66-check live route used the actual campaign scene but did not
exercise that complete launcher/fullscreen path. Then address shared terrain
ownership across Sicily/Strait/southern Italy and the 5.7–8.6 second initialization
stalls, followed by actual building contacts/picking. Do not declare the map fully
integrated or activate native gameplay from the existing camera-only proof.

**14 December first continuous-camera integration verified; campaign migration IN PROGRESS.**
Read [CONTINUOUS-CAMPAIGN-INTEGRATION.md](CONTINUOUS-CAMPAIGN-INTEGRATION.md).
Additive `campaign_continuous_boot.tscn` boots the actual original campaign through
its existing loading flow, then attaches `campaign_continuous_terrain.gd`.
`Open-Continuous-Campaign.cmd` launches this integration branch. The normal default
launcher and all sealed regional input scripts/data remain unchanged.
The controller routes Sicily/south/central by the original camera's geographic
focus, preserves ownership in overlaps, uses the existing metre camera bridge,
and presents native scenery under the original campaign UI in the same OS window.
Only one native regional presentation is retained; teardown awaits original
scenery/river worker drain. Unsupported areas, strategic zoom, UI management,
political views and functional-settlement proximity retain original rendering.
Frustum probes on sea/6 km relief planes guard finite parent edges; these are
conservative sampled guards, not a continuous terrain-seam certificate.
No native providers are published to the campaign authority. Existing regional
scenery remains a private presentation; native picking, live building contacts,
continuous overlapping terrain ownership, async load budgets and full gameplay
parity are still required before default activation.
Final live candidate 6 passes **66 checks**, exit 0, on the RTX 3060 Laptop GPU.
Retained report/captures:
`godot-prototype/evidence/terrain3d/continuous-campaign/2026-12-14T13-30-42/`.
Log: `.runtime/terrain3d/continuous-campaign-validation-6.log`; independent scan
finds zero script/shader/renderer errors. Existing raw-image import/export
warnings remain. The actual original campaign continues processing with water
animation enabled through Sicily -> inland Calabria -> Pellaro -> central Italy
-> Sicily. Original camera/UI/building-model identities and campaign publication
remain unchanged; window resize/projection, menu/overview/uncovered-area fallback,
regional menu adaptation and native worker release pass. Two actual source coast
cache arrays detach correctly; zero incomplete entries are encountered.
Recorded cold initialization: 5,828 / 7,394 / 8,555 / 5,738 ms. Loading stalls,
duplicate rendering/scenery work and missing shared terrain ownership remain.
Routing checks: **4 passed**; coast cache ownership checks: **6 passed**; boot and
controller parse checks exit 0. F11/Escape ownership is carried separately by
`campaign_window_controls.gd`; actual integrated fullscreen/full boot regression
is still pending, rather than implied by the controlled route test.
Live candidate 5 passed **65 assertions**, exit 0, but its log caught original
`world_coast.gd:58` restoring a cache entry whose aliased mesh array had been
cleared during local/global transitions. This is not a clean accepted run.
Additive `campaign_coast_cache_guard.gd` detaches cached/working array ownership
before source updates and rejects already incomplete cache entries; immutable
source coast scripts remain unchanged. **6 ownership regression checks pass**.
Source FFT processing is suspended during visible native rendering and restored on
fallback. GPU warm-up/close drain no longer awaits an unbounded desktop draw.
The harness now isolates UI input and includes native inland Calabria and the
Pellaro fine coast, plus central Italy and Sicily revisit. Capture inspection of
candidate 5 confirms actual inland ground/houses and fine sandy coast under the
original campaign UI; no seamless boundary/gameplay certification follows.
Final candidate 6 Sicily revisit capture is also visually inspected.
The first GPU invocation retains an initial harness issue: manually paused source
world with startup-cover gating; the harness now removes that cover only for its
controlled-camera test. Final runtime boot still uses the real startup cover.
Next: verify full launcher startup/fullscreen and close while loading, then build
shared Sicily/Strait/southern ground ownership with original neighboring land and
identities intact; replace synchronous scene initialization with bounded preload.
Integrate actual campaign actor contacts/picking on the same certified surface
before native gameplay/default activation. Do not resume separate-viewer expansion.
Changes remain local, uncommitted and unpushed. No campaign-live claim.

**11 December southern Hispania native water and Sexi detail verified locally.**
Read [HISPANIA-NATIVE-WATER-SEXI-DETAIL.md](HISPANIA-NATIVE-WATER-SEXI-DETAIL.md).
New native water component retains all 184 original raw vertices/182 triangles/
one island hole and original levels. All 546 expanded vertices, native anchors,
original float32 legacy shader XZ anchors and UVs checked; native vertex conversion
reverses exactly to the original historical-mask shader body. No mask/source/
raw-record/terrain edits or lake-bed grading. Components remain unregistered.
Native review-1 retained FAILED: six GPU wet answers within 0.052 m of raw shore
disagree with actual native pixels. Early bootstrap log retains missing explicit
parent-policy initialization, corrected before comparison output. Policy-v3 uses
GPU fallback except exact shore uncertainty (one legacy float32 coordinate ULP in
metres plus one native float32 ULP, <0.15 m). No guess of wet/dry in that band.
Native review-2 passes 7,873 checks: 6,552/7,098 queries ready; 219 old guards
resolved by actual original triangle/mask GPU readback (5 water/214 ground), one
bounded batch/cache. Remaining 546 raw-shore probes explicitly unavailable.
Seventy-six actual native Terrain3D/water pixel tests match, 13 wet pixels, zero
differences. Pending/missing-ground/capacity remain unavailable; revision cache
invalidation passes. Diagnostic audit, not a full regional viewer/provider.
Sexi fine-v1: four 2048-node 8 m native regions, one original closed coast ring,
zero source fallbacks/lake grading, cold 4,356/max 0.000121178186 m. Canonical
[-3.69,36.73] becomes fine land at 14.753197670 m (coarse parent -2.544518948 m),
without moving or promoting its original record. Isolated actual layout review
passes 102 checks: 15 supported houses/30 original-filter rejections; 75 footprint
contacts/max base error 0.000003814697 m, minimum support 0.799999237 m. Shared
private authority, original IDs/basis/offsets/colors and close plugin ocean remain.
Fine coverage 4,735/zero mismatches; independent habitat 2,547/max blend
0.001916322 plus six original authored shore controls/max 2.24393957e-8.
Native-water-sexi-receipt-v1 seals 1,593 inputs/20 evidence. All 1,516 prior inputs
and 47 prior evidence remain unchanged, including UI, attributes, native terrain
and all 43 original water files. Successful final geometry/water/Sexi build/cold/
layout/habitat processes exit 0 without script/shader/renderer errors; failed
candidates/logs remain separately retained. Never overwrite completed records.
Current verification:
`node godot-prototype/tools/terrain3d-western-africa-native-water-sexi-receipt.mjs --verify`.
Next concrete action: integrate verified water and Sexi fine terrain into a full
private eleven-record southern Hispania presentation. Before provider registration,
add GPU capability guards, cooperative pending query cancellation/drain on close,
source revision handling and conservative unavailable float32 shore behavior.
Then actual regional scenery/house/water/ground/original GPU and menu/window/
fullscreen/return/reopen proofs. Current isolated harnesses are not full viewers
or normal-campaign publication; no full boundary or water-area parity claim.
Local, uncommitted and unpushed; no region is campaign-live. Preserve shared
terrain authority, all canonical identities, original water and completed regions.
Shore/bank/harbor/material/zoom/building-session/gameplay gates remain. Roman art
stays deferred.

**11 December southern Hispania source/eligibility and interior water-policy audit completed.**
Read [HISPANIA-SOUTH-SOURCE-WATER-AUDIT.md](HISPANIA-SOUTH-SOURCE-WATER-AUDIT.md).
Original parent [-4.8,38.2] and all prior runtime inputs stay unchanged.
Source-v1: 14,763 masks/zero mismatches, 13,927 Hispania land heights/max
0.105097597 m; habitat 13,927/max blend 0.001963958, original climate/scope errors
zero. Separate 32,768-point southwest corner audit independently verifies all
1,338 original African-selected nodes as water, no mismatches/threshold skips.
Data-v1 passes 105 checks: eleven complete canonical unapproved records, all
originally population eligible. Original/native frame max difference 0.109653659 m.
Nearest settlement grid-node height errors <0.011304 m. Zero source rivers/two
complete raw lake records, original topology/levels/island hole remain intact.
Sexi is original source land at 19.145878713 m but coarse parent interpolates
-2.544518948 m; nearest node agrees within 0.003543205 m. Preserve the coordinate,
source eligibility and geometry; fine shore/footprint proof needed before houses.
Water cohorts: 7,098 probes; zero triangle/ring interior mismatches or tested
source/native height-allowance differences. Of 1,619 raw-triangle probes, original
mask hides 1,330; remaining 289 include 161 height-allowed water/128 occluded.
New unregistered native_hispania_south_water_policy.gd candidate returns original
water IDs/levels only inside original polygons, unmasked and above native ground.
Outside/masked/occluded preserves ground; missing ground unavailable. Query proof:
6,333 available probes, 8 water/6,325 ground, zero mismatches; 549 raw-shore/216
mask probes unavailable at explicit 2 m/10 m precision guards. Boundary parity
and campaign/provider registration remain false. No blanket raw-polygon water.
Actual GPU review-3 passes 19 checks: raw control 7,098/zero mismatches, original
mask and controlled-native-depth 5,674 stable probes each/zero mismatches. Two
mask-only precision differences lie inside the reported 10 m guard. Actual
original campaign close lake views: 22/20 guarded interior probes, zero query
candidate differences, one positive visible-water witness per lake. Original
shader variant, unmodified-material references and diagnostic captures retained.
Review-1 is retained FAILED (whole-lake Alcantara view had zero interior probes).
Review-2 is retained FAILED (logical 1920x1080 camera coordinates sampled directly
as 1280x720 image pixels). Review-3 corrects only logical-to-image mapping, records
both dimensions, retains 4 km views and positive witnesses; no source, terrain,
mask, material asset, water level or guard threshold changed.
Source-water-audit-receipt-v1 seals 1,516 inputs/47 evidence; all 1,499 prior
inputs/eight prior evidence unchanged, including UI, attributes, native data and
43 original water files. Final source/edge/data/samples/query/GPU3 processes exit
0 without script/shader/renderer errors; existing raw-image export warnings remain.
Current verification:
`node godot-prototype/tools/terrain3d-western-africa-hispania-south-audit-receipt.mjs --verify`.
Next concrete action: validate actual native raw-water rendering through the
original fragment mask and native terrain depth, resolve guarded edge queries,
and build bounded fine settlement/coast detail with explicit Sexi coverage.
Use the proven candidate only within certified scope; do not register it as a
complete water provider or claim boundary/full area parity from 42 interior
original-renderer probes. No lake-bed grading or reservoir resurrection.
No southern Hispania viewer/GPU viewer/window/gameplay certification yet. Local,
uncommitted and unpushed; no region is campaign-live. Preserve completed viewers,
shared terrain authority, canonical identities and original water. Roman art stays
deferred; shore/bank/harbor/material/zoom/building-session/gameplay gates remain.

**11 December western coverage audit and southern Hispania cold preparation completed.**
Read [WESTERN-COVERAGE-HISPANIA-SOUTH-PREPARATION.md](WESTERN-COVERAGE-HISPANIA-SOUTH-PREPARATION.md).
Original scoped census: 69 records, 34 eastern Maghreb/three western Maghreb/32
Hispania; original physical scopes do not change political or canonical IDs.
Seven private viewer seals and retained actual successful GPU proofs are checked.
Of 69 records, 39 are selected by those viewers, 30 are not; 15 have bounded fine
geometry. All 37 scoped African settlement records are selected, but African
terrain/water/feature completeness is not established. Western Sahara has zero
settlement records; that is not terrain coverage. Full source rivers 51, with
44 having vertices outside those seven parents; full vertices 2,030/outside
1,865. Raw source lake records 16, with 15 having uncovered vertices. These are
geometric facts about seven western parents, not full global feature parity.
Independent Godot coverage validation passes 1,936 checks/zero failures.
Selected southern Hispania [-4.8,38.2] has eleven original records and ten
previously unselected identities, zero source rivers and two whole raw lake
polygons. Original records: Gades, Malaca, Sexi, Abdera, Carmo, Corduba, Castulo,
Hispalis, Acci, Basti, Tutugi. No new historical approval or population proof.
Original Alcantara/Cijara reservoir masks are PARTIAL: 241/400 and 219/328 probes
hidden. Retain raw topology/levels AND exact original per-fragment policy, not
blanket wet/dry polygons. Raw total 184 vertices/182 triangles/three boundary
rings/one hole, original levels 462.5/727.3584455220957 m. No lake-bed grading,
reservoir resurrection, whole-record deletion or automatic lake water provider.
Cold original-source parent-v1: sixteen 100 m native regions, 4,356 checks/max
1.1368683772161603e-13 m. Vertices 16,775,878 Hispania/1,338 western Maghreb,
land 15,811,744. Parent preparation only; source/water-visibility/eligibility/fine
terrain/viewer/GPU/window/gameplay proofs remain outstanding. Data lake ledger
explicitly marks raw polygons uncertified as water authority and carries original
suppression bindings. Modern DSM remains the original proxy, not pre-dam relief.
Coverage-receipt-v1 seals 1,499 inputs/eight evidence; all 1,154 prior inputs and
33 prior evidence unchanged, including UI, attributes, native terrain and all
43 original water files. Coverage ledger binds 1,474 inputs. Final scope/audit/
import/cold processes exit 0 without script/shader/renderer errors.
Current verification:
`node godot-prototype/tools/terrain3d-western-africa-coverage-receipt.mjs --verify`.
Next concrete action: southern Hispania independent original source/relief/mask/
habitat and eleven-record population audit, then original reservoir fragment
visibility/terrain-occlusion and shared water-query policy proof before a viewer.
Keep original island hole, triangle indices/levels and per-fragment exclusions.
Do not count raw geometry, cold preparation or planning manifests as live terrain.
Local, uncommitted and unpushed; no region is campaign-live. Shore/bank/harbor/
material/zoom/building-session/full gameplay gates remain. Preserve completed
viewers, shared terrain authority, canonical identities and original water.
Roman art remains deferred.

**11 December Tingitana private native landscape implemented and verified locally.**
Read [TINGITANA-NATIVE-LANDSCAPE.md](TINGITANA-NATIVE-LANDSCAPE.md), backed by
[TINGITANA-SOURCE-DATA-AUDIT.md](TINGITANA-SOURCE-DATA-AUDIT.md).
Unchanged original parent [-5.8,34.7] and five complete canonical research records
remain authoritative. Four bounded 8 m fine areas cover original eligible
Malaca/Tingis/Lixus/Volubilis. All cold loads pass 4,356 checks each; Malaca has
six native regions/max 0.000060626659 m, others four each/max 0.000015181112,
0.000015130919 and 0.000060929203 m. All retain one original closed ring, zero
source fallbacks and bounded parent interpolation coverage. Independent Volubilis
DEM proof passes 4,739 checks/4,736 samples/max 0.000060822330 m.
Presentation-v1 binds 253 sources, five exact records and four original
population-eligible layout IDs. Carteia stays at its original water coordinate,
unapproved and excluded from population rendering; no invented land/houses or
relocation. All five records remain selectable. Original layouts/bases/colors
remain; shared-authority native footprint heights and foundation supports are
conformed at actual transformed XZ. Marine oceans are selected per close coast;
Volubilis interior disables all oceans; wide parent ground/land exclusion stays
complete. One private surface authority; no published regions or campaign fork.
GPU review-1 passes 13,907 checks. Fine coverage 18,942/zero mismatches; habitat
12,235/max blend 0.001952936 plus 61 authored controls/max 2.89842195e-8. Actual
houses 125 with 625 footprint contacts/max base error 0.000001907349 m, minimum
foundation support 0.799963355 m. Town counts Malaca 42, Tingis 26, Lixus 16,
Volubilis 41. Scenery 767/max 0.000015258789 m. Ocean 14,763/zero mismatches,
8,581 land/6,182 water. Ten native captures, three actual original coast
references/four climate probes and original campaign Carteia exclusion pass.
Tree promotion zero at sampled interior; original proxies/cap 256 remain.
Original rivers/lakes zero. Serial Tingitana/western Maghreb/eastern Numidia
window suites pass 26 each. Final build/cold/relief/GPU/window/parser processes
exit 0 without script/shader/renderer errors; raw-image export warnings remain.
Viewer-receipt-v1 seals 1,154 inputs/33 evidence. Preservation passes 1,052
unchanged prior inputs/all seven prior audit evidence, 376 selected runtime
bindings and all 43 bookmarked original water files. Only exact additive UI/
byte attributes change prior inputs, proven by original snapshots/exact delta.
Do not overwrite completed source/data/viewer manifests, receipts or evidence.
Current verification:
`node godot-prototype/tools/terrain3d-tingitana-viewer-receipt.mjs --verify`.
Next concrete action: build a read-only original Hispania/western-African
settlement and water coverage ledger against the verified private viewing
windows, then select the next bounded native parent frame from uncovered
original records/features. Planning files alone cannot prove viewer coverage
or campaign-live status. Preserve canonical identities and source precedence.
Shore/bank/harbor/material/zoom acceptance, full building-session and campaign
gameplay parity remain cutover gates. Local, uncommitted and unpushed; no region
is campaign-live. Preserve completed regions, shared authority and original water.
Roman art remains deferred.

**11 December Tingitana source and five-record audit completed locally.**
Read [TINGITANA-SOURCE-DATA-AUDIT.md](TINGITANA-SOURCE-DATA-AUDIT.md).
Parent-v1 [-5.8,34.7] remains unchanged: sixteen 100 m regions, cold 4,356/max
1.1368683772161603e-13 m. Source-v1 passes 14,763 masks/zero mismatches:
7,991 western Maghreb land samples/max 0.101864129 m and 590 Hispania/max
0.068611331 m. Selections 12,902 western/1,861 Hispania; eastern scope inactive.
Habitat 8,581/max blend 0.001996718, original climate/scope errors zero.
Data-audit-v1 passes 82 checks. All five complete canonical records/statuses and
native parent coverage are preserved. Original world projection/native frame
max difference 0.069170691 m. Nearest settlement grid nodes max 0.006019880 m.
The unchanged original population eligibility loop accepts four and water-rejects
unapproved Carteia at its original [-5.41,36.18] coordinate. Preserve all five
records and original four-record eligibility; do not relocate Carteia or invent
land/houses. Carteia parent interpolation is -70.16721344 m versus source water
-80 m; arbitrary-coordinate coarse interpolation is disclosed separately, not a
detail-placement proof. Its nearest native grid node agrees exactly. Independent
complete original river/lake selection remains zero. Source/data/parser checks
exit 0 without script/shader/renderer errors. No viewer/GPU/window proof exists.
Source-data-receipt-v1 seals 1,054 inputs/seven evidence; all 1,025 prior inputs
and 25 prior evidence remain unchanged without exceptions, including UI,
attributes, native geometry and all 43 bookmarked original water files.
Current verification:
`node godot-prototype/tools/terrain3d-tingitana-audit-receipt.mjs --verify`.
Next concrete action: bounded fine terrain for the four eligible original
settlement layouts and original coast controls, then private Tingitana viewer
with shared native surface authority. Keep Malaca's northern-edge fine pocket
inside saved parent interpolation coverage. Retain all five original records
and explicit Carteia population exclusion. Require actual detail contacts,
original/native GPU comparison and window regressions before viewer completion.
Campaign shore/bank/harbor/material/zoom/building-session and full gameplay gates
remain. Local, uncommitted and unpushed; no region is live. Preserve completed
regions, original water and shared authority. Roman art remains deferred.

**11 December western Maghreb native coasts implemented and verified locally.**
Read [WESTERN-MAGHREB-NATIVE-COAST.md](WESTERN-MAGHREB-NATIVE-COAST.md).
Original [-1.5,35] parent-v1 stays unchanged; original settlement/river/lake census
is zero. All three original African/Iberian scopes remain active. Source-v1:
14,763 masks/zero mismatches; land samples 4,204 eastern Maghreb/max 0.060512046 m,
5,107 western Maghreb/max 0.095684233 m, seven Hispania/max 0.023296901 m.
Habitat 9,318/max blend 0.001975176, original climate/scope differences zero.
Two original western/eastern fine coasts each have four native 8 m regions,
one/four closed rings, 4,356 cold checks each/max 0.0000304175984/0.00003051571514 m,
zero source fallbacks. Presentation-v1 binds 241 sources. Private native ground,
original scenery/habitat, shared surface authority and original-land ocean
exclusion are wired; close coasts activate exactly their own plugin ocean.
GPU review-1 passes 6,872 checks: 9,470 fine coverage/zero mismatches; 6,135 habitat/
max blend 0.001999265 plus 31 authored controls/max 2.80492446e-8; 660 scenery
contacts/max 0.000030517578 m. Ocean 14,763/zero mismatches, 9,318 land/5,445 water.
Two actual original renderer references/four climate probes match, including
original Iberian land. Tree promotion zero at sampled interior; proxies/cap 256
remain. Serial western Maghreb/central Maghreb/eastern Numidia window suites pass
26 each. Final source/build/cold/GPU/window processes exit 0; no script, shader
or renderer errors. Existing raw-image/export warnings remain.
Receipt-v1 seals 1,025 inputs/25 evidence; 915 prior inputs/all 29 prior evidence
remain unchanged, 364 selected runtime bindings pass, all 43 original water files
stay unchanged. Only exact additive UI/byte attributes change prior inputs;
original snapshots, delta and next-parent policy are bound. Do not rewrite prior
receipts/manifests/evidence. Current verification:
`node godot-prototype/tools/terrain3d-western-maghreb-receipt.mjs --verify`.
Tingitana [-5.8,34.7] parent-v1 is cold data preparation only: sixteen native
100 m regions, 4,356 checks/max 1.1368683772161603e-13 m; 14,726,569 western Maghreb
and 2,050,647 Hispania source vertices. Original census copy preserves Malaca,
Carteia, Tingis, Volubilis and Lixus IDs/coordinates/research approval statuses;
zero source rivers/lakes. Inherited descriptive status text mentions central
Maghreb, but actual ID/frame/directory/native geometry are Tingitana and bound.
Next concrete action: independent Tingitana source-precedence, mask, relief,
habitat and five-record audit before detailed terrain/settlement viewer work.
No Tingitana independent source/GPU/window/viewer proof exists yet. All private
viewers still need shore/bank/harbor/material/zoom/building-session and full
campaign gameplay gates. Work is local, uncommitted and unpushed. No region is
live. Preserve completed regions/features, shared authority and original water.
The later Roman art pass remains deferred.

**11 December central Maghreb native coasts implemented and verified locally.**
Read [CENTRAL-MAGHREB-NATIVE-COAST.md](CENTRAL-MAGHREB-NATIVE-COAST.md).
Original [1.7,35.4] retains zero settlement/river/lake records; no city, harbor or
water route is introduced. Parent-v1 has sixteen native 100 m regions, cold
4,356/max 1.1368683772161603e-13 m. All 16,777,216 nodes use original scopes:
16,019,060 eastern Maghreb, 758,156 Hispania (water here); no source-land fallback.
Source-v1 retains a failed test requiring western Maghreb land despite earlier
eastern-source ownership. Unchanged data/tolerances pass source-v2: 14,763 masks/
zero mismatches, 11,517 original heights/max 0.089769344 m and habitat/max blend
0.001973644, original climate/scope errors zero. Hispania supplies 703 sampled
water points; western scope supplies zero in this central window.
Two fine original rocky/sandy coasts each use four native 8 m regions and retain
two/three closed original rings. Cold 4,356 each/max 0.000057087752/0.000015160968 m,
source fallbacks zero. Original DEM interpolation, accepted Sicily shore grading
and parent transition remain; no measured 8 m/ancient bathymetry claim.
Presentation-v1 binds 233 sources. All original scenery uses one private native
surface authority and ordered African/Iberian habitat. Each close coast activates
only its own plugin ocean; close inland views disable marine oceans. Wide parent
ground and original-land ocean exclusion remain complete.
Actual GPU review-1 passes 5,963 checks: 9,472 fine coverage/zero mismatches;
5,330 habitat/max blend 0.001972001 plus 32 independently source-proven authored
coast controls/max difference 1.4025e-8; 557 scenery contacts/max 0.000030517578 m.
Ocean mask 14,763/zero mismatches (11,517 land/3,246 water). Two actual original
references/three climate probes match. Native tree promotion zero at sampled
interior; original proxies and cap 256 remain. Serial central Maghreb, Numidia
and eastern Numidia window suites pass 26 each, exercising actual OS window/
fullscreen/return/reopen/shutdown. Final source/build/cold/GPU/window exits 0
without script/shader/renderer errors; raw-image/export warnings remain.
Receipt-v1 seals 917 inputs/29 evidence. Preservation passes 739 unchanged prior
inputs/62 prior evidence, exact additive UI routing/byte attributes and 356 unique
selected runtime bindings. Bound original UI/attribute snapshots and supplemental
next-parent byte policy prove the exact permitted changes. All prior versioned
runtime sources/native geometry and all 43 bookmarked original water files remain
unchanged. Main menu/settings and normal/fullscreen launchers are wired.
Next western Maghreb [-1.5,35] parent-v1 is cold preparation only: sixteen native
100 m regions, 4,356/max 1.1368683772161603e-13 m, zero original settlement/river/
lake records. Authoring selected 5,786,298 eastern Maghreb, 8,749,670 western
Maghreb and 2,241,248 Hispania vertices. An initial authoring attempt stopped
before target/stage/native output until its unchanged census ledger copy existed;
same builder/original ledger then completed. No independent next-area source/
habitat audit, detailed viewer, GPU/window proof or publication is claimed.
Later Tingitana [-5.8,34.7] remains census-only: Malaca, Carteia, Tingis, Volubilis,
Lixus; zero source rivers/lakes. Canonical coordinates/statuses stay unchanged.
Next concrete action: independent western Maghreb source-precedence/land/habitat
audit, including active western African and Iberian scopes, then original fine
coasts/shared-authority viewer and actual original/GPU/window proof before Tingitana.
Work is local, uncommitted/unpushed. No region is live; shore/bank/harbor contacts,
materials, zoom edges and full building-session/gameplay parity remain cutover
gates. Preserve approved Sicily, completed regions and all existing features.

**11 December eastern Numidia detailed viewer implemented and verified locally.**
Read [EASTERN-NUMIDIA-NATIVE-LANDSCAPE.md](EASTERN-NUMIDIA-NATIVE-LANDSCAPE.md).
Corrected [7.6,35.7] retains all 20 complete original records/statuses, 873
supported original houses, three complete source rivers and the original northern
lake (21 vertices/19 triangles/2 m level). Parent/source/data milestone below is
retained. Fine Calama/Thubursicum/Hippo Regius each have four native 8 m regions:
cold 4,356 each/max 0.000060961/0.000061012/0.000060847 m, zero source fallbacks.
Lake-v2 uses 6144x4096/six 2048-node regions, whole original lake coverage and
ownership clipped inside the parent: cold 6,468/max 0.000030428 m, zero fallbacks.
Parent edge blends clamp to a complete saved sampling cell (204600 m); source
heights/geography are unchanged. Authored 25 m lake beds/150 m banks remain
presentation geometry, not surveyed bathymetry. Presentation-v1 binds 212 sources,
including the original ordered Tripolitanian/eastern Maghreb/frontier habitat.
All actors, scenery, river ribbons and lake water use one private native surface
authority. Close inland/lake views disable marine oceans; each coastal bookmark
enables only its own plugin ocean. Parent-land and original-lake ocean exclusion
prevent inland marine flooding. Main menu/settings and both launchers are wired.
Final GPU review-3 passes 13,468 checks: 20,286 owned fine coverage/zero mismatches;
9,472 independent inland DEM probes/max 0.000077313352 m; 19,233 original habitat
probes/max blend 0.001977093 plus 49 independently source-proven authored coast
controls/max difference 2.034e-8. Ocean exclusion: 14,763/zero mismatches (12,457
land/2,306 water). Scenery: 978 contacts/max 0.000061035156 m. Original lake:
2,500 topology probes/zero mismatches, 19 rendered triangles, zero queried/rendered
level error, 1,330 fine deep beds/max error zero. The 227 bank probes remain
uncertified. Source rivers render 1,624 triangles; no continuous-bank claim.
Four actual original-renderer references/five climate probes match. Final JSON
link audit reports geographic difference 1.776e-15 degrees, climate 2.776e-17,
zero angular/range error. Native tree promotion zero at sampled interior; original
proxies and cap 256 remain. Serial eastern Numidia, Numidia and Punic Africa
native-window suites pass 26 each: real maximize/minimize/fullscreen/restore,
return/reopen and cooperative shutdown. Final GPU/window exits 0 without script,
shader or renderer errors; existing raw-image/export warnings remain.
Lake-v1 remains a failed candidate (1024-region coordinate budget and incomplete
parent interpolation stencil); v2 adds finite-height/import-count guards. GPU
review-1 retains two diagnosed test failures (smoothed shore classification and
river inspection beyond original draw range). Independent source witness proves
the authored shore blend; review-2 passes native checks but fails JSON string
comparison. Review-3 uses explicit numeric units below serialization precision.
No terrain/material/source or original height/control tolerances were changed.
Preservation preflight passes 516 unchanged prior inputs/34 prior evidence,
exact additive campaign UI routing and 335 unique selected runtime bindings.
Removing only two new menu/settings buttons, two native-window path additions
and one title assignment reconstructs the previous normalized UI hash. An interim
text-decoding error was corrected before acceptance. All prior versioned runtime
manifests/source files and both original eastern Numidia preparations are intact.
Viewer-receipt-v1 seals 741 inputs/62 evidence, including failed candidates;
all 43 original bookmarked water files remain unchanged. All three window suites
pass 26 each. Work is local, uncommitted/unpushed.
Next: western original coverage source/settlement/water census and selection of
the next complete native window. Preserve approved Sicily and completed sources.
No region is live; shore/bank/harbor contacts, materials, zoom edges and full
building-session/gameplay parity remain campaign cutover gates.

**11 December eastern Numidia parent/source/data audit completed locally.**
Read [EASTERN-NUMIDIA-NATIVE-LANDSCAPE.md](EASTERN-NUMIDIA-NATIVE-LANDSCAPE.md).
Corrected frame [7.6,35.7] now has a separate `numidia-east-parent-v3` with
sixteen native 100 m regions. All 16,777,216 vertices retain original ordered
sources (16,727,080 eastern Maghreb/50,136 Tripolitanian); 13,588 preparation-mask
differences corrected. Original near/far relief, degree-edge morph and habitat
remain. Cold 4,356/max 1.1368683772161603e-13 m. Independent source-v1 passes
14,748 masks/zero mismatches; eastern Maghreb 12,409 heights/max 0.154559858 m,
Tripolitania 38/max 0.002036431 m. Fifteen authored lake-area probes separate.
Parent habitat 8,931/max blend 0.001981974, original climate/scope errors zero.
Data-audit-v1 passes 245 checks: 63 parent source hashes/sixteen native hashes,
all 20 complete original records/statuses and both Calama/Thubursicum identities
retain coverage. Three complete unchanged source river records have 127 vertices:
113 inside 500 m display inset/110 contiguous segments, 14 outside retained.
Original lake retains 21 vertices/19 triangles/2 m level and full grid coverage;
2,500 triangle/query probes/zero mismatches, 1,557 wet, 1,330 deep beds/max authored
error 0.000001907349 m. All 227 near-bank samples remain uncertified. Parent
authors 25 m beds/150 m bank transition at 8,011 vertices; not surveyed bathymetry.
All Godot export/import/cold/source/data-audit exits 0; restricted headless logs
retain the known root certificate store diagnostic, with no script/shader errors.
Parent-data-receipt-v1 binds 145 inputs/seven evidence files, rechecks all
517 prior Numidia receipt inputs/34 evidence files unchanged, and verifies all
43 original bookmarked water files unchanged. No GPU/window proof, detailed
viewer or campaign publication is claimed. Completed regional bindings and
preparation v1/v2 are retained; work is local, not yet committed/pushed.
Next: original-source fine Calama/Thubursicum relief and coast/lake detail, then
versioned presentation, shared-authority scenery/actors/river/lake water and
actual original/GPU/window proof. Preserve Tripolitanian scope/climate overlap;
do not copy old Numidia's zero-water assumptions. No region is live; full parity
and shore/bank/harbor/material/zoom gates remain. Continue western coverage later.

**10 December Numidia/Cirta/Milev implemented, verified and pushed.**
Read [NUMIDIA-NATIVE-LANDSCAPE.md](NUMIDIA-NATIVE-LANDSCAPE.md).
Original [5,36] retains both complete records, 65 supported original houses and
zero river/lake records. Parent-v2 has sixteen native 100 m regions; cold passes
4,356/max 0.00000000000011 m. All original scoped terrain/land masks are retained;
independent source proof passes 14,763 masks/zero mismatches, 10,762 mainland
heights/max 0.177367 m, 7,711 parent habitat samples/max blend 0.001969978,
original climate/scope error zero. Native 8 m Cirta/Milev relief and original
Numidian coast each have four regions; cold 4,356 each/max 0.000061013,
0.000060960 and 0.000060714 m, source fallbacks zero. Original closed ring counts
one/one/two. Coast N37E005 DEM HTTP 404 is explicit zero-land-mask-verified
water-only padding, with no measured marine claim. Presentation-v1 binds 198
sources. Actual GPU/source review-1 passes 10,524 checks: 14,207 fine coverage/
zero mismatches, 9,472 direct original DEM inland relief samples/max 0.000061020 m,
12,443 fine habitat/max blend 0.001967701 (35 authored coast samples separate),
986 scenery contacts/max 0.000061036 m; 14,763 actual-native regional ocean-mask
comparisons/zero mismatches (10,762 land/4,001 water). Inland close views disable
all marine oceans, and the coastal bookmark activates only its own plugin ocean.
Three actual original references/four climate probes match; native tree promotion
zero at sampled interior, cap 256/proxies remain. Final serial GPU, native window
and Punic Africa regression are clean; window suites pass 26 each. All final
source/build/cold/GPU/window exits 0 without script/shader/renderer errors;
raw-image/export warnings remain. Receipt binds 517 inputs/34 evidence, all 43
original bookmarked water files unchanged. Prior/current runtime binding preflight
passes 348 unique inputs. All 552 unique receipt artifacts are tracked; staged
Git hash audit passes all 517 inputs/34 evidence files. Whitespace audit preserves
sealed source EOF/CRLF bytes and excludes byte-identical original licenses; all
new ocean/coast R8 masks are binary. Implementation/data/evidence commit
`d33b6148b402c251e3a18dee77ded2f24ede0a48` is pushed to origin/main.
Git commit/push skip optional auto maintenance after the prior low-disk repack.
Next: eastern Numidia, prioritizing Calama and Thubursicum Numidarum which fall
between existing [5,36] and [10,36] viewing windows. Preparation-v1 [7.5,35.7]
is retained as a data-only candidate: part of the original lake lies outside its
east boundary. Corrected v2 [7.6,35.7] fully contains the original lake bounds;
it has 20 complete records, three source river records, one original lake at 2 m
(21 vertices/19 triangles). Both next cold loads pass 4,356 samples: v1 max
0.000120364 m, v2 max 0.000120663 m. Census and both candidates are preserved.
Neither next preparation is a detailed viewer/source-precedence/visible-water
proof. Continue v2 source/lake/river/settlement audit before western coverage.
No region is live; shore/bank/harbor contacts, materials, zoom edges and full
gameplay parity remain cutover gates. Approved Sicily and completed runtime
source bindings remain unchanged.

**10 December Punic Africa/Carthage implemented, verified and pushed.**
Read [PUNIC-AFRICA-NATIVE-COAST.md](PUNIC-AFRICA-NATIVE-COAST.md).
Original [10,36] retains all 31 complete records, 1,340 supported houses, seven
source rivers and one original 21-vertex/19-triangle lake at 2 m. Parent-v2 has
sixteen native 100 m regions; cold 4,356/max 0.00000000000011 m. Independent
source-v2 passes 14,748 masks/zero mismatches, 7,703 mainland heights/max
0.078784 m and eight island heights/max 0.024183 m; two retained prepared-parent
points outside active audited sources are separate. Fifteen authored lake-area
probes are separate. Habitat 5,528/max blend 0.001967747, original climate/scope
error zero. Initial source-v1 is a retained failed proof candidate (wrong ordered
African sampler and two out-of-scope parent controls); terrain/tolerances unchanged.
Four 8 m pockets retain Carthago/Hippo-lake/Hadrumetum-Ruspina/Cossyra closed
original coasts: cold 4,356 each/max 0.000013443/0.000030211/0.000007607/
0.000046740 m, zero source fallbacks. Presentation-v1 binds 199 sources; Cossyra
uses original island terrain/frontier habitat. Lake bed/bank grading is authored
in parent and Hippo fine; every private ocean excludes the original lake polygon.
GPU review-1 passes 874 checks: 18,943 fine coverage/zero mismatches, 8,850 habitat
samples/max blend 0.001967768; 775 scenery contacts/max 0.000003815 m. Regional
ocean mask 14,763 samples/zero mismatches (7,722 land/7,041 water). Lake proof
2,500 probes/zero mismatches, 19 original triangles, no exposed deep beds, zero
queried/rendered level error. Seven source rivers render 1,402 ribbon triangles;
227 near-lake-bank probes remain outside contact certification. Four actual
original coast references and five climate probes match. Serial GPU, native and
Tripolitania-regression windows are clean; window suites pass 26 each. All final
source/build/cold/GPU/window exits 0 without script/shader/renderer errors;
raw-image/export warnings remain. Receipt binds 502 inputs/41 evidence; all 43
original bookmarked water files remain unchanged. Prior/current runtime binding
preflight passes 338 unique inputs. All 544 unique receipt artifacts are tracked;
staged hash audit passes all 502 inputs/41 evidence files. Whitespace audit
preserves sealed source EOF/CRLF bytes and excludes byte-identical original
licenses. Implementation/data/evidence commit `cac8cdbb6f8436c241e1d1f5c1e21f07dcc3096b`
is pushed to origin/main; Git commit/push skip optional auto maintenance.
Next region: Numidia/Cirta/Milev [5,36], preparation-v1 cold 4,356/max
0.000120348 m; saved original census has two records and zero rivers/lakes. No
Numidia detailed viewer/source-precedence proof or campaign publication is claimed.
Remaining shore/river-bank/harbor contacts, materials, zoom edges and full gameplay
parity remain campaign cutover gates. Original approved Sicily and completed
regional runtime bindings remain unchanged.

**10 December Tripolitania implemented, verified and pushed.**
Read [TRIPOLITANIA-NATIVE-COAST.md](TRIPOLITANIA-NATIVE-COAST.md).
Original [14,32] retains Oea, Sabratha, Leptis Magna, 127 supported houses and zero
river/lake records. Parent-v2 has sixteen 100 m regions; cold passes 4,356/max
0.000000000000114 m. Source proof: 14,763 masks/zero mismatches, 9,294 land
heights/max 0.041823 m, 6,655 parent habitat samples/max blend difference
0.001958340, scope error zero. Three fine pockets have four native 8 m regions
each, four/one/one original closed land rings and 4,356 cold checks each: Leptis
max 0.000015185 m, Oea 0.000003814 m, Sabratha 0.000007539 m, no source land
fallbacks. Oea's absent N33E012/N33E013 DEM tiles are explicit HTTP 404/zero-land
water-only padding, with no measured marine claim. Runtime presentation-v1 binds
194 sources. First GPU candidate fails a >50 contact minimum with 43 samples/
0.000007629 m max error; initial concurrent GPU/window startup also reports a
shader-cache header diagnostic. Read-only audit finds Vulkan headers valid and
separate GLES entries; no cache deletion. Final serial review-2 passes 447
checks, 14,205 fine coverage/zero mismatches, 8,438 habitat samples/max blend
error 0.001968790, 380 adaptive scenery contacts/max 0.000007629 m, and 14,763
actual-native regional ocean-mask probes/zero mismatches. All three actual
original coast references and four climate probes match geographic poses.
Final serial GPU, Tripolitania and Siwa-regression windows are clean; 26 checks
per window suite. All final source/build/cold/GPU/window processes exit 0 without
script/shader/renderer errors; raw-image warnings remain. Receipt binds 473
inputs/45 evidence and verifies all 43 original bookmarked water files unchanged.
All 519 unique receipt artifacts are tracked; staged Git hash audit passes all
473 inputs/45 evidence. Whitespace audit preserves sealed EOF blank lines and
CRLF source bytes and excludes byte-identical original licenses; ocean R8 masks
are explicitly binary. Implementation/data/evidence commit
`3c88f7f21b4836a047d71402ae37c33ae872a507` is pushed to origin/main.
Skip optional Git auto maintenance after the earlier low-disk repack failure.
Next: Punic Africa/Carthage source/coast/settlement/lake audit. Data preparation
only punic_africa-v1: 4,356 cold/max 0.000116761 m, frame [10,36], 31 original
records including Cossyra and one original source-lake-116-0 (21 vertices/19
triangles, level 2 m). Census is saved in Tripolitania evidence. No next-area
viewer or source-scope/water proof is claimed. No campaign region is live;
remaining shore/harbor contacts, materials, zoom edges and gameplay parity remain.

**10 December eastern Cyrenaica/Siwa implemented, verified and pushed.**
Read [SIWA-EASTERN-CYRENAICA-NATIVE-LANDSCAPE.md](SIWA-EASTERN-CYRENAICA-NATIVE-LANDSCAPE.md).
Original [25.5,30.5] retains two records, 90 supported houses, zero source rivers/
lakes. Parent siwa-east-parent-v2 has sixteen native 100 m regions; cold passes
4,356/max 0.00000000000003 m. Source proof: 14,763 masks/zero mismatches,
10,688 Cyrenaica land heights/max 0.015229 m, 1,424 Egypt/max 0.016596 m;
8,691 parent habitat controls/max blend difference 0.001961929, scope error zero.
Native Siwa and Antipyrgos each have four 8 m regions, one/three original land
rings, zero source fallbacks; 4,356 cold each, max 0.000007492/0.000014626 m.
First GPU/original comparison passes 101 checks, 9,472 fine coverage/zero
mismatches, 6,008 habitat samples/max 0.001962983, 58 scenery contacts/max
0.000001907 m. Actual wide capture exposes regional ocean through low inland
terrain. Presentation-v2 adds a private original-parent land mask to regional
plugin ocean; close coastal water/ground/identities remain unchanged. The first
mask-authoring candidate used incorrect typed-array byte conversion and is
retained without a validation claim; corrected mask-v2 has explicit 0/255 bytes
and requires independent actual native mask verification. Final v2 binds 189
sources; GPU review-2 passes 151 checks and 14,763 actual-native ocean mask
comparisons (12,112 land/2,651 water), zero mismatches. The actual wide capture
removes the inland ocean leaks. Coverage/habitat/scenery counts remain as above.
Actual original image reuse verifies passed v1 proof, matching geographic poses/
climate and bound image hashes. Final Siwa/Cyrenaica-regression windows pass
26 each. All source/build/cold/GPU/window processes exit 0 without script/shader/
renderer errors; raw-image warnings remain. Receipt binds 447 inputs/32 evidence
and verifies 43 original bookmarked water files unchanged. All 480 unique receipt
artifacts are tracked; staged Git hash audit passes 447 inputs/32 evidence.
Binary R8 ocean masks are explicitly marked binary. Whitespace audit preserves
sealed EOF blank lines/CRLF source bytes and excludes byte-identical licenses.
Implementation/data/evidence commit
`32bb3603ae4322a4b6fa385874f31e344a81a15b` is pushed to origin/main.
Tripolitania parent preparation only:
4,356 cold/max 0.000060372 m, no detailed viewer/source-scope audit/publication.
Next: Tripolitania original source/coast/settlement audit (Oea, Sabratha,
Leptis Magna), then native detail/coastal ocean and original/GPU/window proof.
Retain private regional ocean land exclusion for low inland ground where needed.
Skip optional Git auto maintenance after the prior low-disk repack failure. No Siwa/campaign region is live; full parity remains.

**10 December Cyrenaica implemented, verified and pushed.**
Read [CYRENAICA-NATIVE-COAST.md](CYRENAICA-NATIVE-COAST.md).
Original [22,32] retains seven records, 262 supported houses, zero original river
features and zero lakes. Corrected sixteen-region parent cold passes 4,356/max
0.000000000000114 m. Source proof passes 14,763 masks/zero mismatches, 9,173
land heights/max 0.044625 m; 6,570 parent habitat samples/max blend difference
0.001966955 and zero proxy scope error. Apollonia/Cyrene and Ptolemais each use
four native regions at 8 m, with three/six original closed land rings. Fine cold:
4,356 each; maximum 0.000060815 m and 0.000030493 m, zero source land fallbacks.
Absent Copernicus N33E021/N33E022 tiles have HTTP 404/zero original fine land
nodes and explicit water-only raw placeholders; no measured marine claim.
Presentation-v1/GPU review-1 is a retained failed candidate: Apollonia's sampled
shore is low, not the intended high rocky bookmark; low rocky shore cells also
inherited desert sand base. Ptolemais-v2 corrects 19,237 source-supported rocky
shore control cells within 120 m, keeping every height byte unchanged and
retaining habitat blends/overlay. Rock bookmark now targets Ptolemais, sand
bookmark Apollonia. Final presentation-v2 binds 184 sources; GPU review-2 and
repeat window checks pass: review-2 has 276 checks, 9,470 original coast samples/
zero mismatches, 217 scenery contacts/max height error 0.000061035 m, and 7,175
fine habitat samples/max blend difference 0.001979753 (<1/255); 87 beach-control
samples are separate. Actual original Ptolemais/Cyrene captures and three climate
probes agree at matching geographic poses. Original interior fertility remains
0.578553; the desert UI label is not a calibrated dry-biome claim. Native tree
promotion is bounded at 256. Final Cyrenaica/Nubia-regression windows pass 26
each. Final source/build/cold/control/GPU/window processes exit 0 without script,
shader or renderer errors; raw-image warnings remain. Receipt binds 435 inputs/
48 evidence and verifies 43 original bookmarked water files unchanged. All 484
unique receipt artifacts are tracked; staged Git hash audit passes all 435
inputs/48 evidence, with the sealed-source/license whitespace policy.
Implementation/data/evidence commit
`53f649aa2f59fb31d5f7ef5c6cfe9a4a9b6cb440` is pushed to origin/main.
Git commit/push skip optional auto maintenance after the prior disk-space error.
Eastern Cyrenaica/Siwa parent preparation only: 4,356 cold samples,
maximum 0.000015258 m, no detailed viewer/source-scope audit/publication.
Next: eastern Cyrenaica/Siwa original source/oasis audit and native detail
viewer, then Tripolitania. No Cyrenaica is live; source coast/harbor
contacts, other materials, zoom edges and gameplay remain cutover gates.

**10 December Nubia/Kush implemented, verified and pushed.**
Read [NUBIA-KUSH-NATIVE-LANDSCAPE.md](NUBIA-KUSH-NATIVE-LANDSCAPE.md).
Original frame [32.5,18.2] retains four complete records: Meroe, Kawa,
Musawwarat es-Sufra and Naqa, with 180 supported houses/thirteen original river
features. Original lake census is zero. Parent nubia-kush-parent-v2 has sixteen
100 m regions; Kawa/Nile and Meroe/Nile each have four native regions at 8 m.
Parent cold: 4,356/max 0.000000000000114 m. Fine cold: 4,356 each, Kawa max
0.000030436 m and Meroe 0.000030517 m, zero fallbacks. Source proof: 14,763
land/mask samples, zero mismatches, max original Nubia height difference
0.029806 m; 10,600 parent habitat samples/max blend error 0.001967665, scope
error zero. Initial slow per-vertex habitat builds stopped before stage/native
output; batch controls retain original GDScript relief/parent sampling. Fine GPU
controls pass 9,472 independent points, max blend error 0.002108512 (<1/255).
Presentation v1 original-renderer comparison passes 145 checks. Captures expose
strong demo cliff normals over flat desert; v2 uses private subdued normal/AO,
broader detiled detail and original arid albedo, preserving native PBR/geography.
Final presentation-v2 binds 177 sources; GPU review-2 passes 194 checks, 9,472
fine coverage samples/zero mismatches, 97 scenery contacts/max height error zero,
and 1,292 original river triangles. Actual original image reuse verifies passed
v1 proof, matching camera poses/climate and image hashes. Nubia v2 and southern
Egypt-regression window checks pass 26 each. Final source/build/cold/GPU/window
processes exit 0 with no script/shader/renderer errors; raw-image warnings remain.
Nile ribbons retain local ground-contact gaps; these are not certified continuous
banks. No Nubia/campaign region is live. Receipt binds 376 inputs and 37
evidence files and verifies all 43 original water bookmark files unchanged.
All 414 unique receipt artifacts are tracked; staged Git hash audit passes all
376 inputs/37 evidence files. Whitespace audit preserves sealed EOF blank lines
and excludes byte-identical original source licenses. Implementation/data/evidence
commit `d4af19b58fdd1143b47dabb3df273edeb6db8c18` is pushed to origin/main.
Git optional auto-repack ran out of disk after recording this commit; push
succeeded. Its failed read-only temporary pack tmp_pack_1MtFj2 was verified
and removed (3,720,347,648 bytes), leaving all existing packs/objects intact.
Checkpoint commits skip optional auto maintenance; a large repack still needs
more free disk. This is separate from the passing rendering/build proofs.
Next: Cyrenaica original coast/source/
settlement audit. No Cyrenaica preparation/viewer is claimed. Remaining bank/
harbor contacts, regional materials, zoom edges and gameplay parity remain gates.

**9 December southern Egypt implemented, verified and pushed.**
Read [SOUTHERN-EGYPT-NATIVE-LANDSCAPE.md](SOUTHERN-EGYPT-NATIVE-LANDSCAPE.md).
Original frame [32,25.5] retains thirteen records, 569 supported houses and eight
source river features. Parent egypt-south-parent-v2 has 28 native regions at
100 m and a 307.2 km southern guard beneath original source-lake-15-0: 940 source
vertices, 946 triangles, four island holes, level 269 rendered metres. Thebes/Nile
and Aswan/Philae each have four native regions at 8 m. Cold checks pass
7,524 parent and 4,356 each fine pocket, zero source fallbacks. Source proof:
20,702 masks/zero mismatches; Egypt height max 0.084506 m, Nubia 0.026254 m;
14,842 habitat/control samples, maximum blend difference 0.001964882.
First GPU/original-renderer comparison passes 230 checks, 9,472 fine coverage
samples/zero mismatches, 161 scenery contacts and 1,950 original river triangles;
2,500 independent lake classifications agree, all four holes remain dry.
Actual captures exposed distant fine draw-ring cutouts. Presentation v2 retains
v1 and switches to complete parent rendering above 40 km. Final GPU review-2
passes 233 checks, including complete-parent distance rendering and restoration
of fine clipping on close navigation. Southern v2/delta-regression window checks
pass 26 each. Final source/cold/GPU/window processes exit 0 with no script,
shader or renderer errors; existing raw-image/export warnings remain. Nubia/Kush parent preparation only: 4,356 cold samples,
maximum 0.000056737 m. No Nubia viewer or gameplay publication.
Receipt binds 399 inputs and 42 evidence files; all 43 original water bookmark
files are unchanged. All 442 unique receipt artifacts are tracked; staged Git
hash audit passes 399 inputs/42 evidence, with clean whitespace under the sealed
source/license policy. Implementation/data/evidence commit
`f65490bb58e82d1f18871fa3a56ad84a9f243943` is pushed to origin/main.
Next: Nubia/Kush original source/Nile/oasis audit, then fine original-detail
viewer and the remaining approved African work areas. Bank contacts, a straight regional
terrain/source transition in the wide lake capture, zoom edges and gameplay
parity remain cutover gates. No campaign region is live.

**9 December Egypt delta/northern Nile completed and pushed.**
Read [EGYPT-DELTA-NATIVE-COAST.md](EGYPT-DELTA-NATIVE-COAST.md) and
`godot-prototype/evidence/terrain3d/native-egypt-delta/implementation-receipt.json`.
Original frame [30.5,30.5]
census has seventeen complete settlement records and ten source river features;
no original lake meshes intersect. Final egypt-delta-parent-v3 is cold-verified,
4,356 samples/max 0.000000000000114 m. Source proof v2 passes 14,763 masks/zero
mismatches, 10,248 Egypt land heights/max 0.071005 m and 7,343 alluvium controls/
max blend quantization error 0.001959465; habitat scope error is zero. Candidate
parent-v2 clamped low near-heights before the original degree-edge blend,
producing a 2.553414 m discrepancy; v3 applies the original final clamp instead.
Candidate v2 and an intermediate v3-v3 namespace are retained, not active.
Fine alexandria-canopus-v2 rebases only the outer 500 m to v3 (11,233 changed
vertices/max 0.979618 m); Memphis v2 changes zero vertices. Fine interiors and
controls remain intact. Cold checks: 6,468 coast/max 0.000003805 m; 4,356 inland/
max 0.000015085 m. Six/four native fine regions retain thirty/one closed land rings.
The Egypt-specific habitat proxy restores the original alluvium response to the
existing scenery clients without constructing a second terrain/campaign renderer.
Runtime egypt-delta-presentation-v3 binds 163 sources and loads seventeen original
records, 698 supported houses and ten source rivers. Failed presentation-v1/
first GPU run lacked the source bounds required by the scenery proxy; v2 retains
original metadata and the candidate files remain. Native arid river water uses a
private native-adapted original ripple material. V3 adds the original arid texture/
colour recipe to native PBR ground, correcting the grey desert appearance in v2.
V2 GPU/reference proof passes 352 checks. Material GPU review-3's strict JSON
roundtrip equality checks failed despite equivalent camera/climate numbers;
review-4 uses numeric tolerances and preserves review-3 evidence. Final review-4
passes 348 checks against unchanged v3 geometry/material: 7,232 coastal and 4,736
inland coverage samples/zero mismatches; 301 scenery contacts/max 0.000001907 m;
2,036 rendered original Nile river triangles; original fertile/dry/Fayum climate
and matching original coast/Nile image hashes/poses pass. Original palm proxies
remain; the dry-desert bookmark correctly has zero promoted native trees.
Egypt/Levant-regression native windows pass 26 each. Final source/cold/bookmark/
GPU/window processes exit 0 without script/shader/renderer errors; existing
raw-image/export warnings remain. Receipt binds 436 inputs and 78 evidence files
(including retained failed candidates) and checks all 43 bookmarked original
water files unchanged. Edge-authoring emitted missing
camera diagnostics; the read-only cold wrapper registers a camera and final cold
logs are clean. Southern Egypt parent
egypt_south-v1 is data-only preparation, cold 4,356/max 0.000064943 m.
Implementation/data/evidence commit `968b970eca83034ce58d49ebb86d01181bd4b53f`
is confirmed on origin/main. All 515 unique receipt artifacts are tracked; all
436 input and 78 evidence hashes pass against staged Git blobs. Whitespace audit
passes with EOF blank lines permitted and original source licenses excluded from
style checks; their bytes match the original copies. On Windows, read the whole
Git index once rather than passing all 515 paths as command-line arguments.
This checkpoint is documentation only. Next: southern Egypt source/Nile/water
audit before its detailed native viewer and GPU/window proof, then remaining
Egyptian/African areas. River/bank/harbor contacts, remaining shores, climate/
material distinctions, zoom edges and building-session/gameplay parity still
gate full campaign cutover. No region is live; previous bindings and bookmarked
original water remain untouched.

**9 December Levant/Cyprus completed and pushed.**
Read [LEVANT-CYPRUS-NATIVE-COAST.md](LEVANT-CYPRUS-NATIVE-COAST.md) and
`godot-prototype/evidence/terrain3d/native-levant-cyprus/implementation-receipt.json`.
Original census: 28 complete settlement
records after extending the active/native window 102.4 km west, including Nea
Paphos and the whole original Cyprus coast. No original lake meshes intersect.
New parent levant-cyprus-parent-v2 follows original source precedence,
with a 5x4 native region footprint [-307200,-204800,512000,409600]. Original
GLO-30 crops and closed-ring masks supply Byblos/Berytus (six fine native
regions) and Kourion/Cyprus (four). Mainland mask preserves twenty original
closed land rings; Cyprus fine mask preserves one. Parent cold passes 5,412/max
0.000000000000114 m; mainland fine 6,468/max 0.000121951 m; Cyprus fine
4,356/max 0.000058098 m; no source fallbacks. Source proof v2 passes 18,425
masks/zero mismatches, max source height differences 0.154376 m Anatolia,
0.147420 m Levant and 0.085392 m islands. Sixteen Arabian transition witnesses
pass/max 0.021440 m; one near-scope-threshold sample is separate. Proof v1 is
retained and v2 adds the small transition coverage without changing terrain.
All four runtime rocky/sandy bookmarks pass headless preflight. Runtime
levant-cyprus-presentation-v1 binds 152 inputs and loads 28 original records,
1,021 supported houses and zero source rivers/lakes. One private authority
supplies two fine coasts, selecting only the active close plugin ocean. GPU
review-1 passes 336 checks: 7,251 mainland plus 4,736 island original closed-coast
samples/zero mismatches; 273 scenery contacts/max 0.000003815 m; native tree
instances 256/18/232/189 across rocky/sandy mainland/island poses. Actual rocky/
sandy controls and two-patch/parent ocean switching pass; canonical Kourion and
Nea Paphos, full Cyprus native envelope and single shared authority pass.
Both matched original-renderer references and all native coast/town/overview
captures are retained. Final GPU/source/cold/bookmark/window exits 0 without
script/shader/renderer errors; stock raw-image/export warnings remain.
Receipt binds 370 inputs and 29 evidence files and verifies all 43 original
bookmarked water files unchanged. Levant/eastern-Anatolia regression windows
pass 26 each. Egypt delta preparation
egypt_delta-v1 passes 4,356 cold/max 0.000059755 m, data only.
Implementation/data/evidence commit `c82a6892d7996b26aace958f9ac24af8b175c939`
is confirmed on origin/main. All 400 unique receipt artifacts are tracked; all
370 input and 29 evidence hashes pass against staged Git blobs. Whitespace audit
passes with EOF blank lines permitted to preserve sealed runtime bytes; original
license copies are excluded from style checks and verified byte-for-byte.
This checkpoint is documentation only. Next: Egypt delta/Nile original-source,
coast and water audit before detailed native viewer work, then remaining Egypt
and African areas in the approved queue. Bank/harbor/river contacts, remaining
fine shores, climate/material distinctions, zoom-edge and building-session/
gameplay parity remain full campaign cutover gates.
Completed runtime bindings and original water remain untouched; no live region.

**9 December eastern Anatolia completed and pushed.**
Read [EASTERN-ANATOLIA-NATIVE-LANDSCAPE.md](EASTERN-ANATOLIA-NATIVE-LANDSCAPE.md)
and `godot-prototype/evidence/terrain3d/native-anatolia-east/implementation-receipt.json`.
Original active-frame census at
[37,39]: five complete records (Amaseia, Mazaka, Tyana, Zeugma, Samosata), no
original lake meshes. Original-source parent anatolia-east-parent-v2 is saved
and cold-verified: 4,356 samples/max 0.000000000000114 m. It follows original
Levant/frontier/Anatolian precedence; source counts are 16,755,074 Anatolian and
22,142 Levant vertices, with no original land-mask changes. Source proof v2
passes 14,763 mask samples/zero mismatches: 14,743 Anatolian land heights/max
0.194530 m and 20 Levant/max 0.008244 m. Frontier scopes are audited inactive.
First proof incorrectly required active Pontic coverage and is retained as a
failed test assumption; original scope/data were unchanged. Mazaka/Erciyes fine
terrain has six native 2,048-cell regions at 8 m from two original GLO-30 crops
and all-land closed continental coverage. Fine cold passes 6,468 samples/max
0.000240911 m. Runtime anatolia-east-presentation-v1 seals 151 original bindings;
viewer loads five settlements, 213 supported houses and 17 source rivers.
Eastern/central-regression native window checks pass 26 each. GPU review-1
passes 553 checks: 7,252 continental coverage samples/zero mismatches, 527
scenery contacts/max 0.000122070 m, 256 native tree instances and actual fine
Erciyes relief at 5,783.704 rendered metres (includes 1.5 presentation scale).
All five settlement, relief, overview and matched original Mazaka captures are
retained. Final GPU/source/cold/window exits 0 with no script/shader/renderer
errors; existing raw-image/export warnings remain. Receipt binds 323 inputs,
twenty evidence files and verifies all 43 original bookmarked water files unchanged.
Levant/Cyprus preparation levant_cyprus-v1 is cold-verified, 4,356 samples/max
0.000207960 m, data only. Implementation/data/evidence commit
`488c4552caa10ecd3c073528725ef5b0a7b74886` is confirmed on origin/main.
All 344 unique receipt artifacts are tracked; all 323 input and twenty evidence
hashes pass against the staged Git blobs. Scoped diff check passes; original
source license copies retain their bytes. This checkpoint is documentation only.
Next: original Levant/Cyprus source/coast/water audit before detailed native
viewer work, following the approved queue toward Egypt and Africa.
Older completed bindings and original water remain untouched; no new live region.

**9 December central Anatolia completed and pushed.**
Read [CENTRAL-ANATOLIA-NATIVE-LANDSCAPE.md](CENTRAL-ANATOLIA-NATIVE-LANDSCAPE.md)
and `godot-prototype/evidence/terrain3d/native-anatolia-central/implementation-receipt.json`.
Runtime anatolia-central-presentation-v1, parent anatolia-central-parent-v2 and
fine ancyra-interior-v1 are wired to launchers/campaign menu. All seven original
records/statuses/notices, 301 supported houses and original habitat/scenery remain.
One shared private native lake/land authority supplies every detail client.
Four original lakes retain 308 source vertices, 304 triangles, six boundary loops,
two island holes and exact original rendered levels. All fit the parent without
a guard. The Ancyra fine pocket uses original GLO-30 relief/closed continental
coverage without invented coasts or offshore ocean. No campaign region is live.

Cold reload: 4,356 samples each; parent max 0.000000000000114 m, fine
0.000121927 m, eastern preparation 0.000239789 m. Source proof v2: 14,088 scalar
masks/zero mismatches; 14,075 Anatolian land samples/max 0.209045 m against
original Vector2 height functions. 675 authored lake/bank samples are separate.
The failed first source proof is retained; one original Vector2 mask conversion
moves a sample 0.069877 m across a texel threshold. Final proof reports that
separately using the unchanged mask function body with scalar coordinates.
Initial fine/east cold commands emitted relative-log directory errors; clean
read-only sealed reload with an absolute log path reverified all three outputs.

GPU review-1 passed 568 checks: 4,736 fine coverage samples/zero mismatches,
519 scenery contacts/zero height error, 146 actual native tree instances,
2,500 actual lake-triangle/classification samples/zero mismatches, two dry holes,
304 water triangles/zero exposed beds/zero authority-level error. Rendered level
roundoff is 0.000000000000227 m. Actual original comparison uses the final native
geographic Ancyra pose. Central/western-regression OS windows passed 26 each.
Final GPU/source/cold/window exits 0 with no script/shader/renderer errors;
stock raw-image/export warnings remain. Receipt binds 313 inputs and 23 evidence
files and verifies all 43 original bookmarked water files unchanged. Older
completed runtime manifests/data/proofs remain intact.
Implementation/data/evidence commit
`5b77c75c0a98ce4ab088cb7c3e74b49e47672fbd` is confirmed on origin/main.
All 337 unique receipt artifacts are tracked; all 313 input and 23 evidence
hashes passed audit against Git's staged blobs. Scoped diff check passed;
source license copies retain original bytes. This checkpoint is documentation only.
Next concrete action: eastern Anatolia original-source/water
audit before native detail implementation. Its anatolia_east-v1 is data-only
preparation. Remaining fine shores, river/bank/harbor contacts, climate/material,
zoom-edge and building-session/gameplay parity still gate full campaign cutover.

**8 December western Anatolia completed and pushed.** Read
[WESTERN-ANATOLIA-NATIVE-COAST.md](WESTERN-ANATOLIA-NATIVE-COAST.md) and
`godot-prototype/evidence/terrain3d/native-anatolia-west/implementation-receipt.json`.
Runtime anatolia-west-presentation-v1, parent anatolia-west-parent-v3 and fine
ephesus-kusadasi-v1 are wired to launchers/campaign menu. All 49 original
records/statuses/notices, 1,843 supported houses, one source river, habitat/scenery
and bounded actual Terrain3D tree instances remain. One shared private native
lake/land authority supplies detail clients. Source-lake-46-0 keeps all 73 source
XZ vertices/71 triangles and its original rendered level. Its full mesh/bed extend
into a sourced 204.8 km eastern guard, while the active settlement census remains
49. Native plugin ground/ocean and actual rocky/sandy controls follow accepted
Sicily. No region/gameplay state is published or live.

Guarded parent cold: 6,468/max 0.00000000000011 m. Fine cold: 6,468/max
0.000060654 m/zero source fallbacks. Original-function source proof v4:
21,985 masks/zero mismatches, 18,789 Anatolian land samples/max 0.242641 m,
eight island selections/one land sample/max 0.002382 m; original Vector2 versus
scalar-double construction. 104 authored lake/bank samples are separate; complete
lake native coverage and exact original XZ/topology/level pass. Source v1/v2 and
failed beach preflight remain; final census/preflight corrected test/target scope,
without editing source coasts. Final GPU review-1 passed 368 checks: 7,252 coast
samples/zero mismatches; 318 scenery contacts/max 0.000061036 m; 71 actual lake
triangles at original level, six water contacts/zero level error or exposed bed;
2,035 fine-parent compatibility samples/max 0 m. Actual original reference uses
the final native geographic camera pose. Western/Aegean-regression OS windows
passed 26 each. All final GPU/source/cold/window exits 0, no script/shader/renderer
errors. Existing raw-image/export warnings remain. Receipt binds 341 inputs and
verifies all 43 original bookmarked water files unchanged. Completed older
runtime manifests/data/evidence remain intact.
Implementation/data/evidence commit
`66467dfa81d5576d5dc772408075e3ee6e21d9f0` was successfully pushed to origin/main.
HEAD and origin/main matched and the worktree was clean after the push. All
368 receipt inputs/evidence/receipt artifacts are tracked, including proof logs.
The final index audit matched all 341 source-input and 26 evidence hashes against
the receipt before committing. This checkpoint records that confirmed push.

Launch `Open-Western-Anatolia-Terrain3D.cmd`, its fullscreen variant or the
campaign entry. Central Anatolia parent anatolia_central-v1 is cold-verified
preparation only: 16 native 100 m regions, 4,356/max 0.000237311 m. Next:
census central Anatolia's original records/waters
and all overlapping source precedence, build its native original-detail view
and local terrain, verify actual GPU/authority/window proof, then eastern
Anatolia. Other fine shores, bank/harbor contacts, regional climate/material
distinctions, building-session/gameplay parity and zoom edges remain cutover gates.

**Earlier western-Anatolian build checkpoint.** New parent
anatolia-west-parent-v2 cold verification passed 4,356 samples/max
0.00000000000011 m. Original island/Anatolian/mainland source precedence is
retained. One original inland-water record, source-lake-46-0 (73 vertices,
71 triangles), is retained with its original level; native 25 m beds/150 m bank
grading are authored presentation. The active window contains 49 unchanged
original settlement records. Fine ephesus-kusadasi-v1 is building six native
2048-vertex regions at 8 m from four original GLO-30 crops and eight original
closed GSHHG rings. Original sources, completed data and runtime manifests are
untouched. Next: independent source/lake proof, fine cold/bookmark preflight,
shared native lake/land authority and original-detail integration, actual GPU
and native-window comparison, then commit/push. No new region is live.

Independent source-validation-v3 passes 14,724 mask contacts/zero mismatches;
12,433 original Anatolian land contacts/max 0.150032 m versus original Vector2
samplers, and eight island-scope selections (one land contact/max 0.002382 m).
39 samples in authored lake/bank bounds are separated from source-relief parity.
The exact original water topology and level match. Source-validation v1/v2
remain intact: their failures were inappropriate minimum island-land/contact
counts inherited from the larger Aegean window, not terrain discrepancies.
The western view and shared original lake/land authority are wired; fine coast
build and bookmark/GPU/window verification remain. Central Anatolia parent data
preparation is building separately; no central view or cutover claim.

The original water extends beyond the active eastern edge. New guarded parent
anatolia-west-parent-v3 adds 204.8 km east coverage, retains the 49 active records
and complete source water geometry, and passes 6,468 cold samples/max
0.00000000000011 m. Final source-validation-v4 passes 21,985 masks/zero mismatches,
18,789 Anatolian land contacts/max 0.242641 m and eight island selections/one land
contact/max 0.002382 m. It verifies native coverage at every original lake vertex;
104 authored lake/bank samples are separated. Fine coast cold: 6,468/max
0.000060654 m, zero fallbacks. Bookmark preflight v2 passes native Dilek rock and
the existing classified sandy strip. V1's failed beach-target preflight remains.
Runtime anatolia-west-presentation-v1 binds 153 inputs; GPU review-1 is running.
Read [WESTERN-ANATOLIA-NATIVE-COAST.md](WESTERN-ANATOLIA-NATIVE-COAST.md).
Central Anatolia parent preparation is now cold-verified: 4,356/max 0.000237311 m.

**8 December Aegean/Piraeus completed and pushed.** Read
[AEGEAN-NATIVE-COAST.md](AEGEAN-NATIVE-COAST.md) and
`godot-prototype/evidence/terrain3d/native-aegean/implementation-receipt.json`.
Runtime aegean-presentation-v1, parent aegean-parent-v2 and fine
piraeus-attica-v1 are wired into the native original-detail window, launchers
and campaign menu/settings. All 60 complete original settlement records,
2,247 supported houses, original habitat/scenery and bounded actual Terrain3D
tree instances remain. No original river or lake-render records intersect this
window. One private native surface authority supplies all detail clients.
Actual plugin PBR ground/ocean uses identity metre transforms, original closed
coasts and separate raised-rock/native-sand bookmarks. No campaign publication.

Fine cold: 6,468/max 0.000057570 m, zero source fallbacks. Parent cold:
4,356/max 0.00000000000011 m. Original island/Anatolian/Balkan precedence is
verified by executing original sampling function bodies: 14,763 mask contacts,
zero mismatches; 228/2,028/2,173 land relief samples, respective maxima
0.071670/0.131351/0.127024 m (original Vector2 versus scalar-double native
construction). No scope-threshold samples were skipped. Bookmark preflight
passed on actual native rock/sand controls. GPU review-1 passed 285 checks,
7,229 independent original closed-ring coast samples/zero mismatches and 254
scenery contacts/max 0.000015259 m. Actual original Piraeus comparison is
captured at the final geographic bookmark/range/yaw/pitch/FOV.
Aegean and western-Greek-regression OS window checks passed 26 each. Final
GPU/source/cold/window runs exited 0 with no script/shader/renderer errors;
existing raw-image/export warnings remain. Receipt binds 307 inputs and all
43 original bookmarked water files are unchanged. Accepted earlier runtime
manifests, completed data and evidence remain intact. No region is live.
Implementation/data/evidence commit
`212c131b8dfda1711a8a1111c07005a12971069b` was successfully pushed to origin/main.
The implementation worktree was clean. All 330 receipt inputs/evidence/receipt
artifacts are tracked, including proof logs. The final index audit matched all
307 source-input and 22 evidence hashes against the receipt before committing.
This checkpoint records the confirmed push; continue the next authorized region
without repeating approval or regenerating completed manifests.

Launch `Open-Aegean-Terrain3D.cmd`, its fullscreen variant, or the Aegean menu
entry. Western-Anatolian parent anatolia_west-v1 is cold-verified preparation
only: 16 native 100 m regions, 4,356/max 0.000120179 m. Next: refine western
Anatolia with original source precedence, original
Ephesus/Kusadasi fine coast and its original-detail viewer/GPU proof, followed
by central/eastern Anatolia. Remaining fine shores, bank/harbor contacts,
regional climate/material distinctions, building-session/gameplay parity and
zoom-edge coverage remain campaign cutover gates.

**Earlier Aegean/Piraeus build checkpoint.** Aegean parent v2 is
cold-verified: 16 native 100 m regions, 4,356 comparisons, maximum
0.00000000000011 m. The original baked Mediterranean-island coverage takes
precedence, then original Anatolian scope, then Balkan scope. Original source
land masks, triangle relief and degree-edge near/far placement morph are baked
into native geometry; completed greece_east-v1 is retained. Independent source
verification is next, including island/Anatolian precedence. All 60 complete
original settlement records must remain. Fine piraeus-attica-v1 is building:
six 2048-vertex regions at 8 m over Piraeus/Athens/southern Attic shore, 31
original closed rings and four original GLO-30 crops. No Aegean viewer is yet
complete or published. Next: source/parent proof, fine cold verification,
actual shore-bookmark preflight, original-detail integration and GPU/native
window comparison, then commit/push. No sub-agent delegation.

Attic fine data is now cold-verified: 6,468 comparisons, maximum 0.000057570 m,
zero source fallbacks. Actual runtime-method bookmark preflight passed for
Piraeus rocky shore (24.805567 m) and southern Attic sand (3.244896 m).
Original-function parent check passed 14,763 mask contacts/zero mismatches;
land relief: 228 island, 2,028 Anatolian and 2,173 Balkan samples, maximum
differences 0.071670/0.131351/0.127024 m respectively, with original Vector2
precision versus scalar-double construction. Runtime aegean-presentation-v1
binds 148 sources and all 60 records. GPU review-1 is running; no completed
Aegean visual milestone or campaign publication yet. Read
[AEGEAN-NATIVE-COAST.md](AEGEAN-NATIVE-COAST.md).
Western Anatolia parent anatolia_west-v1 is cold-verified preparation only:
4,356 comparisons/max 0.000120179 m, no original-detail viewer or fine coast.

**8 December western Greece completed and pushed.** Read
[WESTERN-GREECE-NATIVE-COAST.md](WESTERN-GREECE-NATIVE-COAST.md) and
`godot-prototype/evidence/terrain3d/native-greece/implementation-receipt-v2.json`.
Runtime greece-west-presentation-v2, parent greece-west-parent-v2 and fine
patraic-gulf-v1 are integrated in a native original-detail window. Original
61 complete records/statuses/notices, 2,221 supported houses, one source river,
habitat/scenery and bounded actual Terrain3D tree instances are retained. Real
plugin ocean/ground use identity metre transforms and the accepted Sicily PBR
pipeline, with actual rocky and visible native-sand bookmarks. All detail clients
share one private native surface authority. No region/gameplay state is published.

Fine cold: 6,468 samples/max 0.000119956 m/zero source fallbacks. Parent cold:
4,356/max 0.00000000000011 m. Independent parent proof: 7,229 original relief
samples/max 0.000121439 m; 13,743 source mask samples/zero mismatches; no original
lake-render records intersect the window. Final GPU review-2 passed 425 checks,
7,252 full-precision independent closed-coast samples/zero mismatches and 396
scenery contacts/max 0.000030518 m. Actual original map comparison uses the final
native geographic bookmark/range/yaw/pitch/FOV. All final GPU/source/cold/window
runs exited 0; no final script/shader/renderer errors. Existing raw-image/export
warnings remain. Greece and Adriatic-regression native window checks passed
26 each. Final receipt v2 binds 293 inputs and verifies all 43 original water files
unchanged. Failed review-1/source snapshots and candidate v1 remain intact;
review-2 corrects an inland bookmark and uses scalar float64 containment.
The retained precision follow-up corrects the initial vertex-collapse diagnosis;
executed review-2 source snapshots and original receipt remain intact.
Implementation/data/evidence commit
`415410c5d3772c1ceb5343e4bd3f3180141b535a` was successfully pushed to origin/main.
All 326 final receipt inputs/evidence/receipt artifacts are tracked, including
proof logs. Final review-tool diagnostic wording and receipt-generator revision
are included with this checkpoint; they change no runtime or test algorithm.
The final index audit matched all 293 source-input hashes and 37 evidence hashes
against receipt v2, including the retained executed-source snapshots.

Launch `Open-Western-Greece-Terrain3D.cmd`, its fullscreen variant or the campaign
menu/settings entry. Aegean greece_east-v1 parent is cold-verified preparation
only: 16 regions, 4,356/max 0.000093463 m; no Aegean fine coast/detail viewer.
Next: audit original Greek-island/Anatolian
source precedence within the Aegean window, source a bounded original Piraeus/
Attic fine coast and integrate its original-detail view with GPU/authority proof.
Then Anatolia. Remaining fine shores, bank/harbor contacts, building-session/
gameplay parity and zoom-edge coverage remain campaign cutover gates.

**Earlier western Greek build checkpoint.** New parent
greece-west-parent-v2 is cold-verified: 16 native 100 m regions, 4,356 samples,
max 0.00000000000011 m. Original scoped Balkan triangle relief/1.5 presentation
and original source land coverage are baked into the grid; completed parent v1
is retained. Bounded Patraic Gulf fine coast around Patrae/Naupactus is building:
six 2048-vertex regions at 8 m, original closed rings and four original Copernicus
point-lattice crops. The western Greek window contains 61 unchanged original
settlement records. No original lake-render records intersect this window;
do not invent new inland-water features. Next: cold-verify fine geometry, connect
original-detail viewer/shared authority, inspect actual GPU rock/beach/city
captures against the original, test the native window, then commit/push. No Greek
view or region is yet a completed milestone or campaign cutover.

Fine Patraic Gulf geometry is now cold-verified: 6,468 comparisons, maximum
0.000119956 m, zero source fallbacks. Runtime greece-west-presentation-v2 binds
138 sources/61 records, 2,221 supported houses and one original source river.
Review-1 is retained, including candidate source snapshots: its rocky bookmark
was inland, and the packed Geometry2D polygon predicate misclassified one inland test point. Independent float64 scalar containment has zero
mismatches across the same 7,252 points; terrain/mask geometry is unchanged.
The corrected rocky bookmark uses the identified actual original raised shore.
GPU review-2 passed 425 checks: 7,252 full-precision independent original coast
samples/zero mismatches, actual raised-rock/native-sand/tree-instance checks and
396 original scenery contacts/max 0.000030518 m. Actual original comparison at
the final native geographic pose/range/pitch/yaw/FOV is captured. Native window
verification/release receipt and commit/push remain before this milestone is
finished. Read
[WESTERN-GREECE-NATIVE-COAST.md](WESTERN-GREECE-NATIVE-COAST.md).
Aegean greece_east-v1 parent is cold-verified data preparation only: 4,356
comparisons, maximum 0.000093463 m. No Aegean original-detail viewer/fine coast.

**8 December Adriatic integration completed and pushed.** Read
[ADRIATIC-NATIVE-COAST.md](ADRIATIC-NATIVE-COAST.md) and its evidence/receipt.
The new native Adriatic viewer
loads 24 parent regions and four 8 m Conero fine regions, with the original 30
settlement records, 1,142 supported houses and 30 source rivers. Parent
italy-adriatic-parent-v2 cold verification passed 6,468 samples, max
0.00000000000011 m. It retains original rollout-scoped Dalmatian relief and
four original inland-water IDs/levels, with authored beds/bank grading and a
204.8 km western source guard. Runtime italy-adriatic-presentation-v1 binds 143
sources. Private lake/land authority is shared by all detail clients; derived
plugin sea materials exclude the original lake polygons. Original water assets
are untouched. GPU review-1 passed 202 checks: 4,735 independent original coast
samples/zero mismatches, four lakes/11 contacts/zero level error or exposed bed,
149 scenery contacts/zero height error, 1,369 fine-parent comparisons/zero
difference. Original Conero comparison uses the same final geographic pose and
camera settings. Source proof: 3,074 original scoped triangle relief samples,
max 0.001074626 m; exact original four water geometries/68 triangles/levels.
Adriatic and northern-regression OS window tests passed 26 checks each. Final
GPU/window/source/cold exits 0, no script/shader/renderer errors. Receipt binds
277 inputs and verifies all 43 original bookmarked water files unchanged.
No region is live or cut over to gameplay. Launchers/menu/settings are wired.
Implementation/data/evidence commit
`2f99af3db853ef5a322bafa71331bca6b741aebd` was successfully pushed to origin/main;
HEAD and origin/main matched and the worktree was clean after the push. All
294 receipt inputs/evidence/receipt artifacts are tracked, including proof logs
excluded by the general ignore rule. This checkpoint records that confirmed
push. Completed manifests, captures and validations are retained.

Western Greece parent greece_west-v1 is now cold-verified preparation only:
16 native 100 m regions, 4,356 samples, max 0.000120796 m. No Greek viewer or
fine coast yet. Next: source a bounded original
Patrae fine coast, build the original-detail western-Greek view and verify actual
GPU/authority comparisons. Continue Greece then Anatolia; remaining other fine
shores, bank contacts, building-session/gameplay and zoom edges remain gates.

**8 December completed and pushed: northern view and Ligurian coast.**
Read [NORTHERN-NATIVE-COAST.md](NORTHERN-NATIVE-COAST.md). Runtime bindings:
italy-north-presentation-v2, italy-north-parent-v4 and liguria-v1. Northern
launchers/campaign menu are wired. Original 17 records/IDs/notices, 720 supported
neutral houses, scenery/habitat/native trees and 54 source rivers are retained.
Original Alpine triangle relief/1.5 presentation and snow/rock fields are on
actual native geometry/PBR. All 18 original lakes retain their IDs/water levels,
corrected original rings and island topology, with one shared private visible
land/water authority for all presentation clients. No region is live.

Parent v4 has 24 native 100 m regions: original active 409.6 km window plus a
204.8 km sourced northern terrain guard, addressing the false sea seen at the
Alpine data edge in review-1. Cold: 6,468, max 0.000000000000114 m. Ligurian
fine: six 2048-vertex regions, 49.152 x 32.768 km, 8 m interpolation of original
GLO-30; 6,468 cold checks, max 0.000060673 m, zero source fallbacks.

Final GPU review-3: 501 checks passed; 7,231 independent original coast samples /
zero mismatches; all 18 lakes/64 water contacts have zero level error; original
island hole checked against actual water triangles. Scenery: 323 contacts, max
0.000030518 m. Fine-parent compatibility: 2,035 / max 0 m. Northern/southern
native windows: 26 each, passed. Final native/GPU/cold/window exits 0 and no
final script/shader/renderer errors. Original raw-image/export warnings remain.
Actual original Ligurian comparison is captured at the final native geographic
bookmark/range/pitch/yaw/FOV; its hash and camera pose are in review-3 evidence.

Adriatic Ancona/Conero fine data is now cold-verified with the explicit-config
pipeline: 4,356 samples, max 0.000028348 m, four 2048-vertex regions, 8 m grid,
zero source fallbacks, against the verified Adriatic parent. It is preparation
only, not a finished viewer or live area. Next: its original-detail viewer and
fine-coast GPU/authority checks, then Greece and Anatolia. Remaining fine shores,
lake/river bank and original building-session/gameplay parity stay cutover gates.
Release receipt binds 303 inputs and verifies all 43 bookmarked original water
files unchanged. Implementation/data/evidence commit
`aa6d8c31c37af6c2b052f02c0a709cc7b6799448` was successfully pushed to origin/main.
The worktree was clean after pushing. All 339 receipt inputs/evidence/receipt
artifacts are tracked, including proof logs excluded by the general ignore rule.
This checkpoint records the confirmed push. Earlier candidates/evidence remain
intact. Continue the Adriatic viewer/fine-coast integration without repeating
authorization or restarting accepted Sicily, central, southern or northern views.

**Earlier northern build checkpoint.**

**Northern Italy in progress after the latest “keep going”.** Original Alpine
source triangle relief and original lake shapes/levels are transferred into a
new metre-native parent, italy-north-parent-v3: 4,356 cold comparisons, max
0.00000000000011 m, exit 0. V2's flat lake guard is retained; V3 instead grades
authored beds up to original lake levels and banks back to original relief.
18 original lake records and island-hole topology are retained in lakes.json.
Original sourced Alpine snow/bare-rock color fields are included in the native
PBR material; there is no shader-only height displacement.

The Ligurian fine coast is building from exact original closed-ring coastline
and original GLO-30 crops joined across 9E. Reusable bounded config/source/mask/
native tools are added for subsequent regions; completed southern/Sicily data
are untouched. Northern viewer/land-water authority/detail clients, menu and
launchers are implemented, but GPU/cold coast proofs are still pending. Next:
cold-verify Liguria, bind presentation, compare actual native views against the
original map, verify lakes/holes/levels and window lifecycle, then commit/push.

**8 December latest completed milestone: southern window and Strait fine coast.**
Read [SOUTHERN-NATIVE-COAST.md](SOUTHERN-NATIVE-COAST.md). Southern Italy now opens
through the campaign menu and dedicated maximized/fullscreen launchers. Actual
native 8 m coast/ocean covers Scilla/Rhegion/Pellaro and facing Sicily, with the
original dedicated Pellaro sandy beach profile preserved. All 18 original IDs
and complete records remain; 762 supported neutral houses, original Catana's
747 instances, 13 source rivers and bounded native trees use the shared surface.

Final southern GPU review-2: 334 checks passed; independent original closed
coast containment 7,179 / zero mismatches; dedicated Pellaro shoreline 334 /
zero mismatches. Scenery contacts: 234, max 0.000003815 m; 256 native beach-view
trees. Retained actual original Pellaro reference is bound by hash. Sicily/
central GPU regression passed 1,034 checks; central source city XZ remains exact.
Southern/central native OS windows passed 26 checks each; final metadata/runtime
binding passed 5. Final cold/GPU/window exits 0; no final script/shader/renderer
errors. Existing original raw-image/export warnings remain.

Runtime: southern presentation-v4; calabria-strait-v4 metadata referencing v3
native geometry. V4 separates the byte-identical v2 base-stage reuse from v3's
19,487-vertex original Pellaro beach edit; geometry/shore hashes are unchanged.
Pellaro V3 cold: 7,251 samples, max 0.000003792 m; base V2: 6,468, max
0.000060977 m, zero source fallbacks. Central presentation-v4 is the geography/
source-hook refactor; Sicily detail-v6 and approved terrain/ocean are unchanged.
Evidence: godot-prototype/evidence/terrain3d/native-south/. Receipt binds 353
inputs and verifies all 43 bookmarked original water files unchanged.
Implementation/data/evidence commit `3fb1e04efa246511b20339187ecb6ce7649e088e`
was successfully pushed to origin/main, with a clean worktree. All receipt
inputs/evidence, including ignored proof logs, are tracked. This checkpoint
records that confirmed push; no region is published live.

Northern and Adriatic parents are now cold-verified data only: 4,356 checks each,
max errors 0.000166960 m / 0.000121243 m. They have no completed native detail
viewers yet. Next concrete action: northern original-detail viewer and first
fine Ligurian/northern Adriatic coast, then remaining Italian presentation,
Greece and Anatolia in authorized order. Southern remaining fine shores,
river-bank/harbor and gameplay parity remain explicit cutover gates.

**Earlier southern build checkpoint.** Southern native viewer
and original-detail consumer are implemented; GPU review is next. Source frame
is [16,39.2], with the existing verified southern parent and a new native fine
Strait window covering Scilla/Rhegion/Pellaro and facing Sicily. Fine data:
calabria-strait-v2, six 2048-vertex native regions at 8 m interpolation,
32.768 x 49.152 km. Original GLO-30 crops joined across 38N, zero source
fallbacks. Cold load: 6,468 checks, max 0.000060977 m, exit 0.

The original mainland run-splitting/simplification was audited explicitly;
both complete closed-ring mask derivations are byte-identical across all
25,165,824 samples. V2 records the explicit original run handling and reuses
the identical staged V1 native grid byte-for-byte, with an independent cold
verification and complete original coast chunk bindings. No completed data
or evidence was overwritten. Southern runtime binding: south-presentation-v1.
Central renderer now has geographic/source/detail hooks for continued regional
work, preserving metre identity transforms; its new binding is central-v4.
Sicily detail-v6 remains unchanged. Launchers/menu are wired; window/GPU and
original-map comparisons remain before accepting this milestone or pushing it.

**8 December latest completed milestone: native trees and central Italy.**
Read [NATIVE-REGIONAL-ROLLOUT.md](NATIVE-REGIONAL-ROLLOUT.md). Sicily now promotes
nearby original anchors into actual native Terrain3D tree instances; original
far woodland is restored on zoom-out/travel/shutdown. Final GPU review-3 passed
1,034 checks, with 216 native trees across eight assets, zero sampled root-height
error, all original city bases/XZ retained, and the original coast's interior
land/water sides verified. Roma/Ostia/Aricia retain 600/45/45 instances; Roma's
121 architectural contacts and 5,442 support/wall vertices are grounded natively.
All 44 original central-area settlement records remain; no second campaign boots.

Italy's campaign native OS window and Sicily's regression each passed 26 checks
(two open/close cycles, minimize/maximize, F11/Escape and return-state restoration).
Final GPU/window/cold processes exited 0 with no script/shader/renderer errors.
Evidence/receipt: godot-prototype/evidence/terrain3d/native-expansion/.
Receipt binds 261 implementation inputs and proves all 43 bookmarked original
water files unchanged. Earlier reviews remain with their diagnosed failures;
review-3 is the final accepted automated verification. Source raw-image/export
warnings remain. Implementation/data/evidence verification is complete.

Implementation/data/evidence commit `8012290e422d4fefabb4e7a8dbea6d9a1489b57b`
was successfully pushed to origin/main. Worktree was clean after the push.
Receipt tracking audit additionally caught six proof logs excluded by the global
log ignore rule; those exact evidence logs are explicitly committed. All receipt
inputs and evidence artifacts are tracked. Continue the southern Italy work
above without repeating authorization or restarting the accepted Sicily view.

Use Open-Italy-Terrain3D.cmd or Open-Italy-Terrain3D-Fullscreen.cmd, or the new
Italy entry in the original campaign menu/settings. Central Italy parent,
three 25 m city patches and 8 m Ostia native coast are active private visual
consumers (runtime manifests detail-v6 and italy-central-presentation-v3).
Southern parent is cold-verified data only. No new region is published live.
Next concrete work: southern Italian detailed coast/presentation (Calabria and
the original settlements), then northern/Adriatic Italy, Greece, Anatolia and
the remaining original source sections in that order. Detailed river/harbor
contacts, other fine coasts, zoom/edge and gameplay parity remain cutover gates.

**8 December expansion in progress:** Italy central (Roma/Ostia/Neapolis)
parent data is built in native metres: 16 regions, 100 m spacing, 409.6 km window;
4,356 cold-loaded source comparisons, maximum error 0.000121485 m, exit 0.
`native-regions/italy_central-v1/manifest.json` records source/hash bindings.
This is parent data only, not a completed viewer, fine coast or live region.
Installed plugin demo has instancing/LOD examples but no tree pack. A bounded
native tree consumer is being implemented with the existing licensed 3D assets,
preserving original scatter anchors and far woodland. Native INSTANCE_CUSTOM
differs from the original scenery shader and needs explicit adaptation.
New detail-v3 binds the current tree integration; GPU validation is in progress.
Next: verify actual tree geometry, finish central Italy viewer with original
Roma/Ostia assets, then southern/northern/Adriatic work windows before Greece.

Later in-progress checkpoint: real native tree geometry rendered successfully;
first GPU review checks passed but its log caught non-contiguous per-terrain
mesh slots after travelling between city patches. Fixed by installing slots in
native order per terrain; a clean second review is running. Current runtime
bindings are Sicily detail-v6 and Italy central-presentation-v3. Three converted
25 m city patches passed 6,075 cold samples, max 0.000053406 m. The rejected first
city conversion exceeded native region-map bounds near Ostia; only v2 is used.
Ostia now has its own 8 m native coast/ocean from the original signed coast field,
original 25 m inland relief and the accepted Sicily shore grading: 4,489 cold
samples, max 0.000003808 m. This avoids the old lowered bed/surface dependency
and coarse-ocean triangles observed in review-1. Southern Italy parent data also
passed 4,356 cold samples, max 0.000116476 m; presentation/fine coasts are pending.
Launch Italy with Open-Italy-Terrain3D.cmd (or -Fullscreen); campaign menu entry
uses the same native OS window/fullscreen/return lifecycle as accepted Sicily.
No new region is live. Final visual and window checks remain before committing.

**8 December: original Sicily detail and fullscreen implemented and verified.**
Read the new 8 December section of [SICILY-NATIVE-COAST.md](SICILY-NATIVE-COAST.md).
The accepted native ground/ocean baseline remains. The original vegetation assets,
habitat/seed rules, neutral settlement layouts and IDs, Catana generator, hydrology,
ground mosaic and Etna geology now run as private native-authority consumers.
No second campaign boots and no region is published live.

Normal launcher/campaign entry maximize. The campaign entry is now a real native,
resizable, non-popup/non-transient OS window with minimize/maximize controls.
Open-Sicily-Terrain3D-Fullscreen.cmd launches fullscreen. F11/button toggles it;
Escape restores the prior mode before returning to campaign. Both main-window
exit and map-window return cooperatively cancel producers and join worker threads.

Runtime detail manifest: detail-v2/manifest.json, 105 checked source/asset inputs
and 15 complete original settlement records. Code/text hashes normalize LF; binary
assets remain raw. Source native data: sicily-v2 parent, taormina-v7 coast, new
etna-v2 (four metre-native 25 m regions). Etna reuses original GLO-30 crops, joins
the 15E point lattices before interpolation, retains 1.5 height presentation and
1 km source/parent blending. No source coastline or original water changes.

Final evidence: evidence/terrain3d/sicily-native/details-v1/.
review-3: 1,074 checks passed; 587 supported neutral houses in the fine-coast
configuration, 747 original Catana instances, all 15 identities. 484 sampled
scenery contacts: max height error 0.0000610352 m. Source neutral XZ error max
0.0300266 m; 43 unsupported footprints rejected without moving site anchors.
Actual regular Sicily reference captured in review-1 and retained by hash in later
reviews; original source helpers are unchanged. Coast regression: 467 passed,
12,100 original-ring samples / zero mismatches. Window release: 26 passed;
standalone --fullscreen: 7 passed. Etna cold: 1,156 / max 0.000214021 m / zero
source fallbacks. Final editor/GPU/window/standalone/cold exits 0, no final script,
shader or renderer errors. Original raw-image/export warnings remain in logs.

Detail implementation receipt binds 153 inputs and verifies all 43 bookmarked
water files unchanged. Rejected staged etna-v1, runtime detail-v1 and failed
review-2 are retained: the first Etna attempt had a source tile seam/default-size
issue, and review-2 caught slow preparation. Current code batches scenery Y
updates, hides inactive coast geometry, and uses Etna subdivision appropriate to
25 m source detail. Native parent overlap covers the observed Etna clipmap gap.

Remaining: fine terrain around other Sicily coasts, detailed river-bank/building
contacts, zoom/edge parity and gameplay migration before regional cutover. The
user accepted the native coast look; do not restart material-only water experiments
or whole-world expansion. Next milestone: another Sicily fine coast and its
existing detail, preserving the shared authority and current window controls.
All completed data/evidence records are retained. New bound-code changes require
a new detail manifest revision. Implementation/native data: a15c498f. Final evidence/docs: b81c0d6f. Both were
successfully pushed to origin/main. All receipt inputs and evidence artifacts are
tracked; worktree was clean after that push. This checkpoint records the confirmed
push and will also be pushed. Original water bookmark remains on origin unchanged.

**7 December: native Sicily coast/water trial implemented and verified.**
Read [SICILY-NATIVE-COAST.md](SICILY-NATIVE-COAST.md) and its release-v7 evidence.
Open Open-Sicily-Terrain3D.cmd or the original campaign's dedicated Sicily menu
entry. This is actual Terrain3D geometry and native ocean_enabled clipmap using
the demo ground/ocean pipelines, not the rejected material-only adaptation.

Original FFT/ocean/surf water is unchanged and bookmarked in the pushed annotated
tag water-sicily-original-2026-12-07 at
3cc6bb983c9949001a744ed1fb61aa598ffeacd3. The final implementation receipt checks
original water bytes against the bookmark. Default original gameplay remains
available; the native trial opens through existing campaign window/return methods.
No region is marked live. Native actor/feature cutover remains incomplete.

Current runtime data: sicily-v2 parent, taormina-v7 fine. Parent: 12 regions,
100 m spacing, 13,300 cold samples, max error 0.000120192 m. Fine: 4 regions,
16.384 km square, 8 m grid interpolation of roughly 30 m GLO-30 source, 4,489
cold samples, max error 0.0000609943 m. Original coast topology uses exact source
archive/simplification/rounding/float32 rings in source-coast-v1, including Isola
Bella. V7 replaces erroneous extended-normal land signs with closed-ring coverage.
Raised rock toes, continuous seabed, sandy land grading and sand/grass control
blending are authored presentation, not measured high-resolution bathymetry.

Final release-v7 GPU review: 467 checks, zero failures, shared height error 0 m;
independent nonzero-winding source-ring census: 12,100 points, zero mismatches.
Actual plugin ocean contribution and animated beach waves are verified by rendered
image differences. Window review: 12 checks over two actual UI method cycles with
a minimal owner, not gameplay parity. Final editor/cold/GPU/window native exits 0,
zero final script/shader/renderer errors. Source raw-image/export warnings retained.

Actual rocky/beach/whole-island frames and actual installed demo comparison are in
[release-v7](../../godot-prototype/evidence/terrain3d/sicily-native/release-v7/validation.json).
Earlier candidates, completed data manifests and failed validation records are
retained. Review-v7's two apparent containment mismatches were Geometry2D ray
ambiguities far inland; the independent nonzero-winding census resolves them
without terrain exceptions or tolerance changes. Review-v7-island's first strong
normal setting was visually rejected as grainy; release-v7 uses a restrained,
broader domain. Technical passes do not establish the user's visual acceptance.

Remaining: comparable fine coasts around the rest of Sicily, parent/fine seam and
zoom-transition certification, and native actor/feature/contact parity before any
regional cutover. Next concrete action: extend the proven original closed-ring
and shore-grading workflow to another Sicily coast patch; keep scope Sicily-only.
Do not restart whole-world expansion or replace original water without keeping its
bookmark. Source/evidence receipts and commit/push state are recorded below.

Implementation receipts: release-v7/implementation-receipt.json binds 115 inputs
and 43 unchanged original water files against the bookmark. Native data/generators:
49472f59. Native renderer/campaign entry/tests: 0db1def7. Evidence/checkpoint:
e17710b5. Source, renderer and evidence commits were successfully pushed to
origin/main. This final checkpoint also retains the four final verification logs
explicitly despite the repository-wide log ignore rule. The annotated water tag
was already pushed. No runtime verification is outstanding for this trial; the
remaining migration work and visual acceptance limits above still apply.

**7 December: demo-coast comparison completed; material-only direction visually rejected.**
The user says the original-campaign coast still does not meet the Terrain3D demo
look. The earlier 73-check material pass is not visual acceptance. Inspected
`evidence/terrain3d/reference.png` beside the latest Syracuse capture: the demo
has irregular raised rock terrain, depth-visible submerged surfaces and restrained
shore response; the campaign has a broad uniform beach ribbon and heavy foam
bands over opaque cyan water. Grass/ground colour changes cannot fix this gap.

Current candidate adapts the actual MIT Terrain3D ocean example's wave functions,
depth reconstruction, refraction guards, depth-colour fade and Fresnel response
over the original FFT sea, retaining its vertex displacement and geographic masks.
It switches the original sea materials only in close physical Italy/Sicily views;
other views retain the original shader. Sky reflections are restored on exit.
Offshore legacy surf strips are suppressed while this response is active, retaining
the narrow original swash. This does not add native terrain geometry or measured
bathymetry; existing submerged source-coast strips are the only nearshore bed.
The optical/material experiment runs, but **does not meet the visual target**.
It is isolated behind `--italy-reference-coast` (or the capture-only
`--coast-review`). The normal campaign constructor returns before modifying sea,
beach/surf shaders or environment. Do not enable it by default or call it a fix.

Candidate code: `italy_sicily_coast.gd` and `.gdshaderinc`; actual original-campaign
paired captures use the existing review tool with `--coast-review`. First run had
a reflection-enum parse error and was stopped; the engine's enum was inspected
and corrected to `Environment.REFLECTION_SOURCE_SKY`. Candidate 2 passes **29**
checks / two paired views, native exit **0**. It reveals an angular underwater
strip edge and the original flat cliff-wall mesh. Candidate 3 adds source-coverage
fade and actual packed cliff normal/roughness response: **40** checks / three
paired Italy/Sicily views, native exit **0**, zero script/shader/renderer errors.
The shelf edge is concealed, but the cliffs now look like repetitive textured
walls. **Both are visually rejected**. Editor import exits **0**, zero errors.
Latest code's only subsequent runtime change is the default-off isolation guard.
Actual data/height/land source hashes and sampled queries are unchanged.

Evidence and explicit rejection: `evidence/italy-sicily-coast-reference/`,
`review-status.json`; logs `.runtime/terrain3d/italy-sicily-coast-reference-2.log`
and `-3.log`; import `italy-coast-experiment-import.log`. No geometry migration
or measured bathymetry was implemented in these material experiments.

**Next concrete action: replace the simplified coastal mesh**, starting with the
actual Taormina source-coast view. Use native Terrain3D ground geometry and finer
source relief while retaining original horizontal coast positions, game systems
and shared height/query authority through the existing campaign bridge. A
continuous submerged presentation needs an explicit source/interpretation record;
distance-to-shore shading is not measured bathymetry. Preserve real beaches where
supported; do not paint fictional cliffs across flat coasts. The upstream demo's
irregular native height field and continuous underwater terrain are the missing
foundation. Do not resume grass/tint/foam iterations as the main solution, create
another separate whole-map demo, or infer quality acceptance from passed checks.
Prior completed manifests/evidence remain intact.

**7 December: first original-campaign Italy/Sicily close-ground/coast-join pass implemented.**
The user accepted the original-campaign route, then explicitly said continue.
Implementation commit: **2863b2ef**. `Open-Italy-Sicily.cmd` opens the original
campaign; optional argument `sicily` selects its existing Sicily preset.

The original ground renderer now uses the demo's existing CC0 packed cliff/soil/
grass textures, real normal/roughness channels and the existing CC0 aerial meso
photograph at close range. The inland edge of the original beach uses the same
geographic ground colour, removing the mismatched backshore strip. Original
coast geometry, surf, FFT ocean, hydrology, source heights and settlement identities
are retained. Roma paint and the earlier scoped landscape experiment retain
precedence. Scope reuses the first two rectangles and first four corridors of the
existing cartographic rollout; these are visual envelopes, not political borders.
The contribution is full below 8 km and fades to the original regional treatment
by 35 km, with the same distance on the beach. This is **reference texture reuse
on the existing mesh**, not native Terrain3D ground cutover or completed art.

Actual GPU campaign review: **73 checks / six views / 12 paired images**, native
Godot exit **0**, zero script/shader/renderer errors. Tarquinii, Pellaro and
source-located Syracuse show the close-ground change. Sicily regional, Etna
oblique and central Italy have **zero changed sampled pixels** against the original
surface in the same scene/camera. All **30** sampled height/land queries agree
across the material toggle. Original persistent coast has **2,757,887** instances
and the original FFT ocean is ready in every view. Editor import exits **0** with
zero errors. Existing raw-image/export warnings remain.

Current evidence: `evidence/italy-sicily-in-place/delivery-review/`, with
`delivery.json` binding 51 code/source/asset/evidence files to SHA-256 and status
`visual_review_required`. Logs: `.runtime/terrain3d/italy-sicily-delivery-review.log`
and `italy-sicily-editor-import.log`. Earlier numeric records are retained under
`history/`; intermediate images remain in `.runtime/terrain3d/italy-sicily-diagnostics/`.
`before` failed six unprepared-coast checks; candidate 1 passed 31 but was visually
rejected for flat ground/seam; candidate 2 passed 73 but was rejected for flat
regional appearance. The first final `review` passed 73. A subsequent
`verified-review` attempt failed at Pellaro's 180-second scenery readiness limit
(native exit 1, incomplete worker shutdown warning). The final delivery run uses
the existing coast capture tool's 480-second allowance and passes the same strict
readiness checks. This does not establish runtime loading/performance acceptance.

Next: improve finer Italy/Sicily relief geometry and cliff/shore presentation
inside the original campaign, sharing its elevation/query authority and retaining
its source coast and game features. Do not return to bulk separate-map expansion
or describe this material pass as the requested finished visual upgrade. No
native region live; no Roman art redesign. Prior native datasets and completed
validation records were not overwritten. Delivery confirmed: **2863b2ef** and
evidence/checkpoint **0faf4297** are pushed to `origin/main`; post-push working
tree was clean and remote/local divergence was **0 / 0**.

**Earlier 7 December coast reuse assessment (route now resolved above).**
The user requested Italy/Sicily coasts matching the original, then proposed
upgrading the original campaign in place instead of continuing the separate map.
An asynchronous question asks which route to prioritize; no answer yet. Do not
treat the proposed pivot as an approved campaign cutover or erase previous work.

Inspected saved original `evidence/italy-rollout/final/sicily-oblique.png` and
`sicily-strategic.png`, original `evidence/world-coasts/final/pellaro/` and
`tarquinii/`, and current `evidence/terrain3d/reference-surface/final-review/sicily.png`
and `regressions/coast/ostia-coast.png`. These are existing captures, not a new GPU
validation run. The original already has detailed beach/surf geometry, a persistent
source-segment coast catalog and an FFT ocean. The native view reuses original
global/regional mask bindings but only transfers detailed coast around Ostia;
elsewhere basic sea shading does not reproduce the original coastal presentation.
The current Sicily overview also visibly exposes a hole at the Etna patch: prior
numeric edge/query passes do not establish a complete rendered surface.

Recommendation: keep the original campaign as the main game and upgrade its
rendering incrementally, retaining original coastline/hydrology, settlements,
scenery, game systems and ocean. Terrain3D replaces the ground renderer; it is
not a filter that can be attached to the old mesh. Reuse source geography and
existing bridge/native work rather than recreate features. First visible scope
should be one matching Italy/Sicily coastal view with preserved source coast,
working sea/shore and improved ground, before expanding the conversion. Next:
resolve the user's route preference, then implement that bounded comparison.
No runtime files or coast geometry changed during this assessment; no new tests
run or regions marked live.

**7 December: native reference-material / fine Etna review candidate implemented.**
Delivery confirmed: implementation `d4530279`, source/native terrain `a851bc06`,
resource identity `1e19a096` and evidence/checkpoint `2f625f64` are pushed to
`origin/main`. Post-push working tree was clean and remote/local divergence was
`0 / 0`. This confirms delivery, not visual acceptance.

The user rejected the grainy regional-v2 appearance. Its technical checks establish
geographic/data correctness, not the requested visual upgrade. Do not describe
those screenshots, or the full map, as visually accepted. The quality target is
the installed Terrain3D demo, not the old terrain shader on a denser grid.

The geographic map now uses the demo's complete native PBR shader and actual
normalized CC0 cliff/ground packed albedo-height/normal-roughness assets, including
slope blending, projection, detiling, AO and filtered texture sampling. The old
grain/mosaic fragment body is excluded; original declarations still provide
geographic masks, climate, geology and political bindings. Texture frequencies
convert the explicit 100 m/render-unit scale. Sky lighting is based on the demo.
The upstream ocean wave functions provide pausable, pixel-filtered **normal-only**
sea response; this is not full ocean geometry, refraction, foam or original FFT.

Use **Open-Terrain3D-World.cmd > Inspect Etna landscape**. This is the first real
fine-geometry quality proof inside Sicily, not a fictional demo island. New
`data/terrain3d/landmarks/etna-v1/` contains two original-resolution Copernicus
GLO-30 source crops and four 512-sample native tiles on a 25 m projected grid.
The modern DSM source resolves roughly 25 m east-west / 31 m north-south here;
original point-sample coordinates, URLs, raw SHA-256 bindings and attribution are
retained. Existing 1.5 height presentation is preserved. One-kilometre blends meet
the unchanged Sicily parent and source-coverage edges; unavailable crop margins
explicitly retain parent heights. Fine mesh tessellation is 3, with **material
displacement 0**. Shared geographic queries select this same native patch.

Cold native import proof: **3,721 samples / 0 m import error**. Final GPU review:
**344 checks**, exit 0, zero script/shader/renderer errors; **260** perimeter
samples differ from parent queries by at most **0.09765625 m**, and sampled shared
query/native differences are **0 m**. This is not GPU raster-contact or normal
certification. A zero-footprint vertical edge skirt closes some raster cracks;
small gaps remain in the wider diagnostic camera, so transition certification is
still open. Final inspection framing was visually reviewed; it is a candidate
for the user's review, not user-approved final art.

Matched legacy comparison: **294 checks**, seven captures under
`evidence/terrain3d/reference-surface/baseline/`; current seven captures are under
`final-review/`. The Etna landscape camera matches exactly. Earlier material-only
`after/` and `candidate-2/` were visually rejected. `candidate-3/`, `candidate-4/`
and `review/` retain intermediate geometry/framing evidence, not acceptance.

GPU regressions: **28,455 regional**, **8,687 coast**, **557 environment**, **45
farm**, **14 campaign-window** checks pass, exit 0 with zero script/shader/renderer
errors; source save unchanged. Logs are `.runtime/terrain3d/reference-native-*`;
final review is `reference-surface-final-review.log`; matched baseline is
`reference-surface-baseline.log`. Editor import also exits 0 with zero errors.
Existing raw-image/export warnings remain. New reports do not overwrite earlier
accepted evidence, manifests, city/coast data or whole-map regional datasets.

Builder sequence: `terrain3d-import-etna-source.mjs`, then GPU
`terrain3d-build-etna-detail.gd` to stage, then a **new process** with
`--verify-staged` to validate and write its manifest. Completed manifests refuse
overwrite. Set native region size only after initialization for a new empty
directory; use aligned image origins. Both parent and fine materials must have
world background **NONE**: the default FLAT background modifies edge height
queries toward zero and caused the rejected verification runs. Those earlier
diagnostics are not the accepted import proof. Do not hot-reload active data.

Next: obtain visual feedback on this concrete example, then carry fine regional
terrain and the reference material/environment treatment across the geographic
work areas. Finish visible transition, vegetation and water quality before more
bulk coarse-tile expansion. Most regions still have coarse geometry and incomplete
environment layers; the whole-map visual upgrade remains unfinished. Preserve
settlement identities, city/farm/coast behavior and source saves. No region live;
no Roman art redesign started. Commit/push code, new data and evidence separately.

**Earlier 7 December visual correction trace (superseded by checkpoint above).**
The user explicitly rejected the grainy regional rendering: the migration must
deliver the richer appearance of the installed Terrain3D reference demo. The prior
regional checks establish data/geometry correctness, not visual acceptance.
Increasing grid density while reusing the old common shader did not satisfy that
objective. Do not call the regional-v2 screenshots the accepted visual upgrade.
Reference: `terrain3d_reference.tscn`, `demo/data/M_terrain.tres`, its CC0 packed
ground/cliff textures, and `evidence/terrain3d/reference.png`.
Current work: replace the noisy legacy surface treatment with reference PBR ground/
cliff response, distance filtering, sky lighting and better sea response; compare
actual matched GPU views before claiming improvement. Preserve native heights,
shared authority, city/coast identity and previous evidence. No region live.

In progress: `terrain_world_reference_surface.gd` now adapts the **complete native
demo shader**, packed ground/cliff normal/roughness assets and the actual upstream
ocean wave functions for normal-only sea response. The first two material-only
candidates are technically rendered but **visually rejected** (too flat/muddy);
their captures remain under `evidence/terrain3d/reference-surface/after/` and
`candidate-2/`, with the old treatment under `before/`. Do not call them accepted.
The legacy grain/mosaic fragment body is not used by this experimental PBR path.

The close-up geometry was also too coarse. A bounded Etna original-resolution
Copernicus GLO-30 crop has been fetched using the project's existing dataset,
under `data/terrain3d/landmarks/etna-v1/source/` with source URLs, grid origin,
sampling, raw hashes and attribution. A 25 m native patch and shared-query routing
are in progress, with 1 km parent/source-coverage edge blends. Source/save and all
completed original datasets are unchanged. The native build must initialize data
before setting 512-sample regions and align image origins to the native region
grid. Rejected unaligned files are outside runtime in `.runtime/terrain3d/`.
Current import verification: `etna-detail-build-staged.log`; final manifest is
refused unless sampled import positions pass. Next: finish those checks, inspect
the actual Etna landscape, validate perimeter/query parity and existing city/coast
regressions, then commit/push a clearly labelled visual-review candidate.

**7 December checkpoint: regional map-first Terrain3D build verified.**
The user reaffirmed Italy, Sicily, Anatolia, Africa and the eastern map as the
priority. This supersedes the harbor-first next action in older checkpoints.
The installed Terrain3D plugin now has **30 selectable views / 2,901 native tiles**:
the existing whole-map and Italy bases plus **28 new datasets / 2,865 new tiles**.
All 25 original physical-source sections use 800 m native spacing; standalone
Sicily uses 400 m. Combined Africa and eastern views use 2,400 m spacing and bounds
derived from their source-section union. Whole-map spacing remains 9,600 m; Italy
retains its accepted 1,600 m parent and unchanged 25 m city/coast details. Increased
grid density is not increased measured source resolution. Original source relief,
projection, 1.5 height presentation, common material bindings and identities remain.

Open **Open-Terrain3D-World.cmd**, then use **Italy / Sicily / Anatolia / Africa /
East**. The full area selector and settlement lookup remain available. Whole-map
census remains 581 identities; Sicily has 18, combined Africa 254 and East 273.
These overlap; references retain their existing status. The private shared surface
service queries the displayed native geometry. Campaign source/save adoption has
not occurred, and no region is live. Existing city/farm/coast sessions are retained.

Accepted GPU regional validation: **28,455 checks**, exit 0, zero script/shader/
renderer errors. All 30 cold loads, every native/source fingerprint, complete
identity census, actual shortcut navigation and area revisit pass. At **8,703**
sampled native vertices, stored-map/API error is **0 m**; maximum original-source
height difference is **0.000363137 m** (float storage). Thirteen overview and five
reference-point close captures were produced. Sicily close, Anatolia overview,
combined Africa and East were visually inspected. Accepted evidence is in
`godot-prototype/evidence/terrain3d/regional-v2/` with SHA-256 `delivery.json`.

Additional GPU regressions: **8,687 coast**, **557 scenery/river**, **45 original
four-stage farm**, **14 actual campaign-window method** checks; all exit 0 with
zero script/shader/renderer errors. Coast pixel/animation contributions remain
8,744 / 1,996; source save unchanged. Final editor import and full retention/index
builder also exit 0 with zero errors. Existing raw-image/export warnings remain.
Logs: `regional-v2-validation.log`, `regional-v2-coast.log`,
`regional-v2-environment.log`, `regional-v2-farm.log`, `regional-v2-window.log`,
`regional-v2-final-import.log`, `regional-v2-index-accepted.log`, under
`.runtime/terrain3d/`. New evidence does not overwrite earlier accepted records.

The attempted finer Italy parent was **rejected before delivery**: saved-height
edge gaps grew from 0.011164 m to 16.251189 m at Roma and from 0.089741 m to
60.915756 m at Aricia. Its unversioned data are preserved under
`.runtime/terrain3d/rejected-regional-v2/italy-800m/`; diagnostic measurements and
hashes are retained in `italy-parent-rejection.json`. The final index explicitly
uses the accepted v1 Italy parent, not this rejected candidate. This comparison
is not GPU raster seam certification. A finer Italy parent requires new immutable
city-edge blends and transition evidence; do not swap it underneath frozen patches.

Implementation commits **4710341c / 4296bae5 / b4fc4725** are already pushed.
Separate accepted data commits: Europe/Sicily **76a34440**, Africa **ef36e51e**,
eastern map/final index **0b82eb69**. Accepted evidence/delivery checkpoint
**28a4ec49** is pushed. A subsequent remote fetch confirmed **0 / 0 divergence**
and a clean working tree. This documentation follow-up records that verified
upload. Original v1, city/coast data and previously accepted evidence have no
working-tree changes. No accepted runtime data or planning templates were replaced.

Builder resumes with `--regional-v2`, verifying completed native/source hashes,
profile/bounds and the identity source before retention. Comma-separated
`--area=` selects independent datasets; `--defer-index` leaves the index alone.
All builders are finished. The initial sequential build was deliberately stopped
after Anatolia and resumed in disjoint eastern batches; that interrupted log is
not the accepted final retention/index verification. See [work areas](WORLD-AREAS.md).

**Next concrete action:** continue original regional surface decorators, scenery,
coast/water and remaining map-detail transfer by section, prioritizing Sicily,
Anatolia, Africa and the East. Keep finer Italy behind its edge-reblending proof.
Dynamic source scheduling, original ocean FFT, the broader building catalog,
campaign feature/save adoption and raster-contact/normal/live gates remain open.
Preserve the map-first direction; do not resume isolated harbor work ahead of it.
Roman art redesign remains deferred.

**3 December checkpoint: original Ostia beach/surf visibly transferred.**
Implementation: `2c90c968`; frozen coast/native bed: `ff8e503f`; evidence and
checkpoint are in their following separate commit. Push all three after review.
Use `Open-Terrain3D-World.cmd` then **Inspect Ostia coast**. The accepted V3
derivative captures the actual source beach/surf meshes and portable source coast
field from the settled existing 3 km view at 12.235 / 41.75. Both source vertex
buffers remain unchanged (117,720 vertices each); each selected complete-quad
subset has 484,176 indices / 161,392 triangles. The original sand/ground/rock,
bank styles, wash and surf shaders are retained with the strategic coordinate
conversion. Wash/surf animation now follows the private view's pausable clock.

Ostia's native detail footprint extends one 6.4 km region west to include the main
sea-facing beach: **six 25 m native tiles**, rather than four. Roma/Aricia patches
remain separate and unchanged. The V3 derivative retains the original four-tile
source and adds a source-sampled western extension with a 500 m parent-edge blend.
9,265 native presentation-bed vertices are lowered beneath the shoreline, by at
most 11.719742715 m; this is presentation accommodation, not measured bathymetry.
Source beach vertices are unchanged. Both rendered native land response and
geographic land/water queries use the same captured original coast field.
Shared queries resolve the highest displayed native/beach/sea surface; no
shader-only ground displacement is introduced. The existing native sea response
continues under the surf with corrected flat-water normals. Full original ocean
FFT remains a separate pending layer. Source city/environment manifests and all
previous accepted data/evidence are preserved.

Accepted GPU coast validation: **8,687 checks**, exit 0, zero script/shader/renderer
errors (`ostia-coast-validation-v3.log`): 2,606 land + 1,720 water triangle/sea
samples; maximum geographic-vs-mesh/API height error **0 m** at sampled points.
Rendered shoreline changes 8,744 sampled pixels; advancing original surf/wash
time by five seconds changes 1,996. Native hashes, original vertices/quad indices,
portable field/material binding, area release/revisit and gated harbor pass.
Overview and close beach captures visually inspected after V3 corrections.
Additional GPU regressions: **557 environment**, **45 original farm**, **14
actual campaign-window method** checks, all exit 0 with zero errors. Source save
unchanged. Corresponding `ostia-coast-*-regression.log` files are accepted.
Final builder and editor import also exit 0, zero errors; existing raw-image/export
and intentional scaled-height-map warnings remain. Data:
`data/terrain3d/italy-coast/ostia-v3/`; evidence:
`evidence/terrain3d/ostia-coast/` (validation, captures, regression subfolders,
window report and delivery SHA-256 bindings). See [coast transfer](OSTIA-COAST.md).

V1 passed 3,868 technical checks but failed visual coverage: the previous city AOI
cut off the main beach. V2 extended the AOI but still used the old native coast
mask and sloped beach normals on the temporary native sea plane. Neither is
accepted. Their unversioned data are retained in
`.runtime/terrain3d/rejected-coast-captures/`. V3 fixes coverage, shared coast-mask
routing and sea normals. Do not regenerate these scratch versions into runtime.

**Next concrete action: reuse the existing source shoreline candidates and harbor
land-approach/footprint policy against this native coast, validate original harbor
building-chain placement and expose it in the isolated view.** Harbor candidates
remain gated until that evidence passes. Then continue Roma's river/regional
environment and the remaining Italy details. Dynamic source streaming, full ocean,
building catalog, source-save adoption and raster-contact/normal/live gates remain
open; no region is live. Keep separate implementation/data/evidence commits and
push the accepted checkpoint, as previously authorized.

**3 December checkpoint: Ostia/Aricia surrounding scenery and Ostia river.**
Integration is committed as `1a29fc3e`; Ostia and Aricia source derivatives have
separate data commits `c14b2f2a` / `f421d7ae`. Evidence/documentation follow in
their own commit, with all four commits pushed together after delivery review.
Runtime now transfers **7,777 original Ostia scenery instances and 396 original
river vertices**, plus **10,904 original Aricia scenery instances**. These are
the settled source 1.5 km-view regional vegetation/rock batches inside each
existing 25 m native city patch, not newly invented distributions. Original node
transforms, instance XZ/bases/colors/custom data, river XZ/topology/UVs and materials
are retained. Vertical placement uses the shared private native surface, including
source scenery ground offsets and the original river's 3 m bank clearance.
Ostia has 114 source parts; Aricia has 144. No Aricia river exists in this captured
source subset, so none is fabricated. Static captured water ripple shading is
retained; live RenderingDevice FFT textures are explicitly unavailable.

Accepted GPU validation: **557 checks**, exit 0, zero script/shader/renderer
errors (`city-environment-validation-accepted.log`). Maximum scenery API-target
error is **0.000059575 m**; minimum sampled river-bank clearance is
**2.999999374 m**. Isolated river visibility changes 8,231 sampled pixels.
Source-layout/attribute/byte checks, actual rendered contribution, area release
and revisit pass. Actual campaign map-window fixture: **14 checks**, exit 0,
zero errors (`city-environment-window.log`), two open/Inspect Roma/return cycles.
Both source builders and final editor import also exit 0 with zero errors.
Existing raw-image/export warnings remain. Captures of Ostia, its river and
Aricia visually inspected. Data: `data/terrain3d/italy-environment/`.
Accepted evidence: `evidence/terrain3d/italy-environment/validation.json`,
`window-validation.json`, three captures and SHA-256 `delivery.json`.
See [environment transfer details](ITALY-ENVIRONMENT.md).

Aricia grain parity is now **verified**, not an unresolved migration regression:
original and native reject all four grain stages with the same
`Landscape exceeds allocated slot plot` result and same ~140/150 m anchor and
100 x 100 m plot. No placement rules were changed. The stricter intermediate
validator initially rejected int/float JSON dictionary types; numeric comparison
was corrected before final acceptance. That failed log is not accepted evidence.
An initial unaccepted Ostia capture used triangle rather than complete-quad
filtering; scratch data is retained in `.runtime/terrain3d/rejected-environments/`.
The accepted builder/capture preserves complete original river quads.

**Next concrete action: transfer the established Ostia beach/surf coastline and
shoreline/harbor approaches, then original Roma river/regional environment and
the remaining Italy details.** Coast render ownership and queried surface must
agree; do not add shader-only height deformation. Harbor sockets remain disabled.
Regional streaming, animated ocean, broader city/building catalog, source-save
adoption, raster-contact/normal certification and regional live cutover remain
open. This is a frozen visual layer milestone; no region is live.

**3 December checkpoint: original grain chain and three Italy settlement views.**
Code/session integration is pushed as `d930dc22`; Ostia and Aricia native/source
data are separately pushed as `8412f464` and `82c55b7e`. Accepted evidence and
documentation follow in their own checkpoint commit.
Roma now hosts the original `SettlementBuildingSystem` and model in a private
native-view working session. Its existing grain stages, prices, turn counts,
placement rules, crop/field/fence environment and plot anchors are reused. UI:
Inspect Roma, Build/upgrade grain farm, Advance turn, Inspect farm. Session changes
are explicitly unsaved. Opening from the campaign copies its current model and
plot anchors; the source model/save receives no writes. Native height and original
source land masks now share the private view authority. The original two-argument
building-system behavior remains unchanged; an optional private-session argument
disables loading/writing campaign saves for this view.

Final native farm GPU test passes **45 checks**, exit 0, zero script/shader/renderer
errors (`native-farm-session-final.log`). All four stages render with
1,066 / 1,501 / 1,782 / 1,813 original crop clumps; building/crop API targets agree
within 0.000003703 m. State/treasury/queues and plot anchors survive area revisit;
canonical definitions and original save hash are unchanged. Grain-IV capture
visually inspected. Current evidence:
`evidence/terrain3d/native-farm-session/final/` (initial Roma-only run retained in
its parent). The working copy also supports the original selected city's model;
major/minor slot capacities remain 8/4. Original campaign model/plot anchors seed
the view when opened through the campaign UI; source state is never modified.
Plot anchors and logical state survive switching cities as well as areas.
This does not adopt persistence or harbor placement into the campaign.

The existing city derivative builder now captures authorized Ostia/Aricia source
views with `--city=ostia` / `--city=aricia`, retaining Roma v3 unchanged. Both are
built and visibly integrated: **45 original neutral settlement instances each**,
each with **four 25 m native tiles**. Roma retains its 600 instances/two tiles.
The ten native tiles use three nonoverlapping material-ownership footprints and
one private geographic height authority. Source instance buffers and all horizontal
poses/bases remain unchanged; vertical placement uses the displayed surface.
These are the existing default 1.5 km-view layouts, not new architecture, harbor
reconstructions or the separate identity showcase. Native source-vs-parent relief
can differ substantially (Aricia reaches ~670.5 m over its patch); this is why
fine source geometry is retained instead of merely changing coarse terrain color.

**83 corridor GPU checks pass**, exit 0, zero script/shader/renderer errors
(`italy-corridor-validation.log`), covering Roma/Ostia/Aricia identities, source/native
hashes, instance layouts, surface routing, slot capacities, three ownership patches
and area exit. Captures in `evidence/terrain3d/italy-corridor/` visually inspected
for Ostia and Aricia. **14 actual campaign-window method checks pass**, exit 0,
zero errors (`italy-farm-window-accepted.log`), using a minimal processing owner.
The initial window run exposed a deferred controls-resize callback after detachment;
it now checks viewport/tree availability. That errored run is not accepted.
Controls scroll in smaller windows. Use Inspect Roma / Inspect Ostia / Inspect
Aricia; then Build/upgrade grain farm, Advance turn and Inspect farm.

Aricia currently reports no compatible full grain-chain plot under the unchanged
terrain/footprint limits. Its farm is not forced into invalid ground. Harbor sockets
are deliberately unavailable until existing shoreline/approach data is migrated.
Full building catalog UI, source-save adoption, river/coast/harbor geometry,
surrounding regional scenery, dynamic source scheduling, raster-contact/normal
certification and regional live cutover remain open. Source data/art and user saves
are unchanged; only an optional save-isolated constructor path was added to the
existing building-system code. Original two-argument behavior is retained.

**Next concrete action: transfer the established Ostia coast/river/harbor and
nearby scenery layers, Aricia's established local environment, and resolve its
native grain-plot parity using the existing placement policy.** Continue Italy
detail before expanding the same layer contracts to other work areas. No region live.

**3 December checkpoint: original Roma city and nearby scenery visibly transferred.**
Renderer integration is separately backed up as `7cbf6e13`; the frozen city and
native tiles are backed up as `95afad4e`. Accepted evidence/documentation follow
in their own commit, preserving the user's split-commit/push workflow.
Open `Open-Terrain3D-World.cmd`, then press **Inspect Roma**. This keeps the normal
whole-map entry and opens Roma within the Italy Terrain3D area. Actual original
close-up scene data is captured from the settled campaign, not rebuilt as a new
layout: **21 geometry parts / 600 instances**, comprising **121 buildings** and
**479 nearby original scenery instances**. Original roofs, textures, wall and
horizontal poses/bases are retained. No Roman art redesign was started.

Two new native tiles provide **25 m** effective terrain spacing beneath Roma,
sampled from the original settled campaign elevation service, with a **500 m**
blend to the surrounding 1,600 m Italy base. Complementary fragment ownership
removes the parent only under the detail footprint. One private geographic
`TerrainSurfaceAuthority` selects the visible native surface for camera, labels,
building/scenery grounding and support geometry; outputs stay in metres despite
the strategic 100 m/render-unit display. This does not publish to the campaign
registry. Instance Y is adapted to the new surface; **all source XZ positions and
bases remain exact**. Original source buffers are preserved in the frozen scene.
The **4,356 foundation + 1,086 wall vertices** retain horizontal layout/topology
while their vertical supports follow the same view surface.

Accepted GPU validation: **46 checks**, exit 0, zero script/shader/renderer errors
(`roma-world-detail-final-v3.log`). All 121 building targets agree within
**0.000003422 m**; sampled fine/parent boundary error **0 m**. Source instance
buffer hashes, native tile hashes, canonical source hashes, camera focus, Spain
switch/removal and Roma revisit pass. Both `roma-city.png` and `roma-close.png`
visually inspected and contain real rendered buildings/scenery. Evidence:
`godot-prototype/evidence/terrain3d/roma-world-detail/validation.json` and captures.
Runtime derivative: `data/terrain3d/italy-details/roma-v3/manifest.json`,
`actors.scn` and `regions/`. Builder: `tools/terrain3d-build-roma-detail.gd`.
Additional actual campaign UI map-window fixture: **14 checks**, exit 0, zero
script/shader/renderer errors (`roma-world-window-final.log`), including Inspect
Roma and return over two complete window cycles with a minimal processing owner.
This does not certify full gameplay inside the transferred city.

This is the original **1.5 km-view Roma presentation**, transferred as a frozen
visual derivative. It is not every building-chain/identity showcase or all of
Italy. Native API height targets/screenshots are not GPU raster-contact
certification, general seam-normal acceptance, source-animation scheduling,
save/building interaction or live cutover. The 25 m mesh regrids existing source
data; it adds no new geographic measurements. Source assets/saves, original
settlement identities and the immutable Roma guard bundle remain unchanged.

Rejected attempts: v1 lacked complete buffer evidence; v2's buffer-hash method
was invalid and its partial census is rejected. Both new, unversioned scratch
derivatives were moved inside the workspace to
`.runtime/terrain3d/rejected-city-derivatives/`; accepted/runtime manifests were
not overwritten. V3 guards the complete census and uses full-precision contact
coordinates. Initial close-camera near/far precision produced an empty capture
and light-frustum errors despite passing placement checks. Projection ranges now
follow view scale, shadows enable only nearby, startup projection is conditioned,
and the final validator also requires visible image variation. Earlier errored
logs are not accepted. Existing raw-image import and intentionally scaled native
height-map warnings remain; export readiness is not claimed.

**Next concrete action: expand the visible transfer to the existing Roma farm /
building-chain layers and other Italy settlements, starting with Ostia/Aricia;
then continue section by section.** Preserve the existing scene detail and shared
surface routing. Whole-map native view remains the starting point; no region live.

**3 December checkpoint: full-map entry and original common surface transferred.**
The prior ten-commit checkpoint was pushed and verified clean at `b31f7f10`.
The full-map renderer milestone is separately pushed as `40f6fe8b`; its accepted
evidence and documentation are kept in the following focused checkpoint commit.
The new view/launcher now opens the whole map. A native fragment bridge reuses
`world.gd.make_material()` and the actual common `terrain.gdshader`, preserving
original ground/rock/climate/river-corridor/relief assets and parameters with an
explicit 0.1 km/render-unit coordinate conversion. Native terrain vertices and
height maps are unchanged. The bridge does not claim regional decorators or
city/farm/tree/river geometry migration. Geographic extent fitting reduces empty
padding and reserves space for the area controls.

Final GPU validation passes **6,110 checks** over all 27 areas, exit 0; **12**
actual UI window-method checks pass over two full-world open/return cycles,
exit 0. Zero script/shader/renderer errors; existing source image-import warnings
remain (the existing raw-image loading path is not an export acceptance).
Checks include the original ground/relief texture references and explicit shader
coordinate scale, plus all previous native hashes/source/identity/height checks.
All exact native vertex errors remain **0 m**. Final world and Italy screenshots
visually inspected; the map now fills the usable viewport with the controls clear.

Initial technical run also passed but visual inspection caught source texture
clamping beyond the world extent. That initial render is not accepted. The final
bridge restricts land response to the actual -12..75 / 12..62 bounds, with sea
outside, and retains full-resolution source coast masks at whole-map distance.
Accepted evidence: `godot-prototype/evidence/terrain3d/world-original-material/final/`
(`validation.json` and seven captures), plus parent `window-validation.json`.
Logs: `world-original-material-final.log`, `world-original-material-window.log`.
Final `delivery.json` binds implementation, reports, native index and captures by
SHA-256. The initial parent-folder captures remain explicitly rejected.
Earlier `world-areas/` records and native manifests are preserved.

**Next concrete action: migrate the original city/building visuals into Italy,
then farms, vegetation and river/coast geometry, followed by other work areas.**
The common surface-material transfer is not regional-decorator, political UI,
animated ocean, geometry-resolution/streaming or full gameplay acceptance. World
native spacing remains 9,600 m; selecting Italy retains its 1,600 m base until
finer native terrain is built. Texture detail does not add geometric resolution.
No native data, canonical source assets, save state or campaign authority
publication changes. No region live.

**3 December latest steering: commit/push first, then whole-map render and original detail.**
The user explicitly finds the new strategic base too coarse compared with the
established campaign. It is not accepted as final visual detail. First checkpoint
all current changes in focused commits and push them; then prioritize the whole
map in Terrain3D and transfer the original build's existing detail section by
section. Preserve terrain relief/material detail, cities/buildings, vegetation,
farms, water/coasts/rivers and existing features/identities. The existing map is
the detail baseline. Do not substitute more isolated profiling milestones for
that visible work. The deferred Roman art redesign remains separate.

**Split Git checkpoint:** publication target is `origin/main`, starting from
`fc2c0f50`. Nine focused code/data commits have been pushed successfully through
`723f84e1`; migration documentation and visual evidence form the tenth commit.
Groups: runtime foundation (`506c41e8`), validation tools (`5e9e217c`), campaign
evidence (`a5f80bbc`), world renderer/launcher (`9680221d`), Italy/Spain
(`4969cdc0`), remaining Europe (`cb7332d9`), Africa (`4a4fad95`), eastern map
(`7e6e15cf`), whole-map overview/index (`723f84e1`), then documentation/evidence.
The generated native batches are separately reviewable; no individual changed
file exceeds 3 MiB. `.gitattributes` retains raw bytes for fingerprinted migration
inputs/evidence so Windows line-ending conversion cannot invalidate their hashes.
Ignored `.runtime` scratch/cache data remains outside version control. Resume
visible whole-map work next, followed by established-detail transfer by section.

**3 December user steering: visible whole-map area rebuilding takes priority.**
The user explicitly requested Italy, Spain, the rest of Europe, Africa and every
currently rendered map area. Defer further isolated performance tuning while
building the visible regional terrain base. Existing correctness evidence and
remaining campaign-publication gates are retained; this does not approve silently
changing settlement identities, shared campaign authority or saves.

**Completed visible base: 27 areas / 456 native Terrain3D tiles.**
The whole existing extent (-12..75 longitude, 12..62 latitude), Italy, and all 25
physical source sections now have built native terrain datasets, not planning
templates. Individual European/African/eastern areas and a whole-map overview
render from the existing source relief and coastline. Each generated manifest
records source/native hashes and settlement census under
`data/terrain3d/world-areas/v1/`. Whole-map census preserves **581** existing
presentation identities within the current map bounds; Italy includes 155.
Overlapping work areas retain original IDs, coordinates and approval status.

Open **`Open-Terrain3D-World.cmd`** at repository root, or campaign menu >
**Terrain3D world map - choose an area** (also in Settings). New
`terrain3d_world.tscn` supplies area selection, settlement lookup, decluttered labels,
pan/orbit/zoom, Home reset and Return. Existing Roma/reference entries remain.
Instructions and geographic groups: [WORLD-AREAS.md](WORLD-AREAS.md).

Accepted GPU validation: **6,028 checks**, all 27 cold native loads, all native
tile/source fingerprints, exact settlement identities/status/coordinates, native
vertex height queries (maximum error **0 m**), area revisit and camera focus/reset,
plus seven screenshots. Additional **12** actual campaign UI map-window method
checks pass across two open/reopen/return cycles, with a minimal processing owner;
this is not full campaign gameplay parity. Both runs exit 0 with zero
script/shader/renderer errors. Logs: `world-areas-validation-final.log`,
`world-areas-window-final.log`; evidence:
`godot-prototype/evidence/terrain3d/world-areas/validation.json`,
`window-validation.json`, and Italy/Spain/Gaul/Africa/Egypt/eastern/world captures.
`delivery.json` records exact implementation/index/report/screenshot hashes and
the verified 456-tile count for this milestone.
Italy, Spain and eastern Maghreb captures visually inspected.

Strategic XYZ uses uniform 100 metres per render unit to fit continental coverage
within Terrain3D's 100-unit spacing limit, with the existing precise geographic
projection and 1.5 height presentation. This is an explicitly scaled visual
derivative, not the stock metre-native contact provider; no authority publication
or local contact certification is inferred. Detailed cities/buildings, farms,
rivers and campaign parity still require migration into these areas. This is a
usable visible regional base, not a certified local/contact or live cutover.
**Earlier steering (Git checkpoint completed at `b31f7f10`):** finish the requested focused commit/push checkpoint, then
establish the whole-map Terrain3D rendering view and migrate the established
original map detail section by section, beginning with Italy.** Bring existing
city/building visuals, farms, vegetation, rivers/coast details and political
materials across Spain, Europe, Africa and the eastern areas. Retain settlement
identities and explicit scale/frame conversion, tie every geometry-dependent
consumer to the shared authority, and preserve campaign controls/saves.
Performance refinements remain deferred behind this visible-area work unless
they prevent displaying or navigating the areas. No region live; legacy startup
and campaign terrain authority remain unchanged.

Rejected attempts retained in logs: initial uninitialized native material; first
atlas validation found JSON's default float serialization lost final coordinate
digits, and native initialization appended its default gray checker over the
color shader. Builder now writes full-precision JSON. A targeted identity repair
restored canonical coordinates without changing terrain bytes/hashes; native
checker is explicitly disabled after initialization. Final validation uses exact
coordinate equality and geographic land-color checks, not weaker tolerances.

**3 December checkpoint: repeated shader review reduced; performance gate open.**
The matched before/after full GPU audits both pass **281 checks**, exit 0.
The after log `campaign-rebuild-profile-after.log` has zero script/shader/renderer
errors (existing image-import warnings remain). Nine focused shader-cache guard
checks also pass, exit 0; the headless platform certificate-store diagnostic is
unrelated. Initial derived fixture used an unsupported decoration variant and was
corrected; that attempt is not accepted evidence.

An exact shader-object identity cache avoids reconstructing reviewed derived
source during material cloning after discovery. It retains exact source object,
path, normalized code, review policy, all dependency-file hashes, private converted
code and cancellation guards. No geometry/freshness/proof rules changed.
`--contact-rebuild-profile` enables detailed actor/material/capture profiling;
boundary snapshots record construction, source extension, shader/stage preparation
and commit/retirement timings.

| Request | Shader review maximum before / after | Review total before / after | Actor step maximum before / after |
| --- | --- | --- | --- |
| 2 (cancelled capture) | 66.717 / 9.583 ms | 477.715 / 165.691 ms | 77.283 / 192.862 ms |
| 3 (edited inputs) | 67.093 / 9.609 ms | 470.183 / 166.989 ms | 86.698 / 171.390 ms |
| 4 (original restored) | 64.211 / 9.695 ms | 458.455 / 163.917 ms | 72.832 / 183.699 ms |

This accepts the measured reduction in repeated review work, **not overall frame
performance**. Actor maxima regressed in this run: requests 2/3 spend their worst
step outside individually profiled clone operations (discovery needs finer
instrumentation), and request 4 records a 181.421 ms MultiMesh allocation. GPU
synchronization remains a possible contributor, not a demonstrated root cause.
Boundary construction remains synchronous: 634-779 ms, source extension
133-147 ms, shader/stage preparation 648-692 ms, commit/retirement 43-54 ms.

Evidence: `m0c-rebuild-profile-before.json`, `m0c-shader-identity-cache.json`,
`m0c-rebuild-performance.json` (full records, comparison and all nine matching
region-file hashes). Bundle remains
`6e663037d235c438a04371678f1cf0970b27104ed4ac5fba94ca1326e7129a92`.
After full-report SHA-256:
`45d1762ed42ecdf98fb7d29e68fc28093052766a873d6cbbf1b9357798186dc1`,
archived under `.runtime/terrain3d/campaign-audit-reports/`.
Immutable before/after runs:
`.runtime/terrain3d/campaign-audits/run-1796314798-39104-156130140` and
`.runtime/terrain3d/campaign-audits/run-1796315459-347604-146285710`.
No region live; M0C remains in progress. Legacy startup, source assets, immutable
native bundle and user saves remain unchanged.

**3 December checkpoint: automatic same-frame regeneration verified, 281/281.**
The completed 2 December GPU run
`.runtime/terrain3d/campaign-automatic-boundary-final.log` passes **281 checks**,
exit 0, zero script/shader/renderer errors (existing image-import warnings remain).
Results and full-report archive were verified after server recovery; no completed
tests were rerun. Actual source/native edits now drive one retained request loop:

- Request 1 starts boundary preparation for a +10 mm source mesh, then cancels
  when a +20 mm replacement supersedes it. No contact job starts for request 1.
- Request 2 commits the newer boundary but cancels its contact capture when an
  actual native vertex is raised 25 cm. It publishes no contact generation.
- Request 3 automatically rebuilds the parent again and publishes only the latest
  certified edited geometry. Its legacy query domain measures **0.019998693500 m**
  source displacement; native height includes the actual +25 cm edit.
- Request 4 restores original source mesh identity and native height through the
  same saved loop. Final state is ready, four attempts/four boundary attempts,
  no pending/running work, final contact **generation 3**.

All native/camera/floor/support/crop and final renderer/query/visibility/origin
checks pass. All **35** site heights unchanged (0 m), **1,253 coast chunks /
2,757,887 instances** preserved. All **9** immutable region-file hashes match;
bundle hash remains `6e663037d235c438a04371678f1cf0970b27104ed4ac5fba94ca1326e7129a92`.
No source/native asset or save writes. Supporting tests pass **22 controlled
request checks**, **83 GPU lifecycle checks**, **2 changed-origin guard checks**.
Source producers are otherwise frozen during this audit: continuous live animation
and published scheduling are not accepted. Maximum actor steps: **75.015 ms** for
cancelled request 2, **73.696 ms** for request 3, **109.366 ms** for restored request 4.
Synchronous boundary construction and these spikes leave performance gates open.

Evidence: `m0c-campaign-automatic-boundary.json`, `m0c-contact-requests.json`,
`m0c-contact-lifecycle.json`, `m0c-boundary-restage-guards.json`, final
`campaign-origin-audit.json` and SHA-256 archive recorded in automatic-boundary
evidence. Immutable run
`.runtime/terrain3d/campaign-audits/run-1796245338-733500-132374892`, under
`focus-window-48/automatic-boundary`, with per-request proofs and recorded outputs.
This run has different cases from earlier independent 283-check runs; their
archived evidence remains valid.

**Deferred performance action (superseded by visible-area steering above):** instrument discovery shader resolution and isolate the
MultiMesh allocation stall; cooperatively prepare expensive initial shader review
and boundary construction without weakening input checks. Recheck full actor step
maxima after each measured change, then exercise continuous source processing.
Establish geometry-only invalidation contracts before allowing cosmetic/animated
uniform updates to avoid unnecessary geometry rebuilds; do not weaken freshness
checks or reuse proofs without evidence. Keep shader/uniform ownership coherent
while a replacement boundary is active. Whole-viewport origin changes remain
blocked pending coherent native/frame restaging. Moving-focus/streaming,
normal/visual/save/performance and regional gates remain open. M0C stays in progress;
no region live. Whole-map migration remains the objective.

**Work log for the completed automatic regeneration milestone:**
The saved contact request specification can now supply a stable boundary-stage
facade and a current source selector. A stale surface automatically starts guarded
same-frame boundary regeneration, retains its owning request loop (no self-wait),
rereads the specification after commit, then starts fresh certified contacts.
New notifications cancel either stage and retain only the latest pending request.
Stopping/discarding drains both stages; failures wait for a fresh event.

**22 controlled async request checks passed**, exit 0
(`contact-boundary-requests.log`, `m0c-contact-requests.json`). Cases include newer
geometry during parent preparation, an edit during contact capture, fresh facade
surface selection, parent failure and stop/drain. Initial fixture runs had a test
lambda formatting error and are not accepted; corrected fixture passes. The
headless Windows certificate-store diagnostic is unrelated to local scheduling.
Full GPU rerun `.runtime/terrain3d/campaign-automatic-boundary-final.log` is
**accepted privately**, 281 checks passed. It replaces source geometry by +10 mm, supersedes it
with +20 mm during parent preparation, edits a native vertex +25 cm during contact
capture, and requires only the latest generation to publish. It then restores
original mesh/height through the same saved loop. Origin changes remain blocked;
Exact real mutation/cancellation/restoration outcomes are recorded above.
Previous independent source/native run remains 283 checks below.
Initial `campaign-automatic-boundary.log` run rejected before the new mutation
sequence: an audit-only provider expectation was reassigned for the mesh-256
baseline merely because the automatic-boundary flag existed, although that baseline
does not replace its boundary. It now reassigns the expected provider only when
the actual boundary-surface identity changes. No readiness thresholds weakened.
Rerun: `.runtime/terrain3d/campaign-automatic-boundary-final.log`.
The tool runtime reset during the first restart. Saved code/checkpoint were
verified, no old Godot process remained, and the corrected final-log run was
started cleanly. Do not treat interrupted tool output as completed evidence.

**2 December latest: actual source/native boundary regeneration passes 283 checks.**
Final `.runtime/terrain3d/campaign-boundary-regeneration.log`: **283 checks passed**,
exit 0, zero script/shader/renderer errors (existing image-import warnings remain).
This is a different accepted run from the earlier 283-check notification test.
The actual runtime Roma source mesh is replaced by a copied mesh with +10 mm
vertex heights. Old boundary/contacts become unavailable. Prepared regeneration
is cancelled once without adoption; teardown is blocked until it drains. A fresh
boundary then adopts the replacement mesh, and its legacy query domain measures
**0.009999835826 m** displacement. The reconnected request loop completes one fresh
actor/contact rebuild with all **121** floor origins and original supports.

An actual private native vertex at **(384,0,0) m** is raised **25 cm** in memory.
Boundary regeneration at the new epoch and fresh dense GPU proof pass:
**36,864 heights / 18,432 normals / 9,216 cells**, maximum errors
**0.000068188 m / 0.031673 degrees**, native epoch 3. Original source mesh identity
and native height are then restored exactly; boundary epoch advances monotonically
to 5 and fresh original-input actors/contacts adopt **generation 3**. Final private
geometry/query/visibility, camera/target/shader and origin restoration pass. All
**35** site heights unchanged (0 m), **1,253 coast chunks / 2,757,887 instances**
preserved. Bundle SHA-256 remains
`6e663037d235c438a04371678f1cf0970b27104ed4ac5fba94ca1326e7129a92`;
all **9** region-file hashes still match. No native data or source asset was saved.

Regression: **83 GPU lifecycle checks** pass. Two headless guard checks verify a
changed origin is refused before native preparation; the Windows certificate-store
diagnostic is unrelated. This worker is same-frame only, not whole-viewport rebase
acceptance. Boundary geometry construction currently runs synchronously around its
asynchronous drain/commit checkpoints; production performance remains open.

Evidence: `m0c-campaign-boundary-regeneration.json`,
`m0c-boundary-restage-guards.json`, final `campaign-origin-audit.json` and full-report
SHA-256 archive recorded there. Immutable run
`.runtime/terrain3d/campaign-audits/run-1796235891-589364-132420697`, under
`focus-window-48/source-replacement-contacts`, `native-height-edit`, and
`restored-contacts`. This run does not repeat the six-notification sequence; its
previous independent evidence remains valid.

**Next concrete action:** connect `boundary_required` to automatic coalesced
same-frame boundary regeneration and resume the saved contact-request specification
after commit. Currently the parent regeneration is explicitly requested, then the
caller reconnects contacts. Test superseding source/native edits during parent
preparation and contact capture. Whole-viewport origin changes remain explicitly
blocked until a coherent native/frame restage exists. Profile and budget boundary
construction and actor-step spikes before live scheduling. Moving-focus/streaming,
normal/visual/save/performance and regional gates remain open. M0C in progress,
no region live; whole-map migration remains the goal. User saves unchanged.

**Work log for the completed same-frame boundary milestone:**
`terrain_campaign_boundary_restage.gd` now drains contact work, retires queries,
prepares a fresh source/native boundary and source-compatible native skin, restores
the current shader while awaiting its commit checkpoint, rejects cancellation or
stale dependencies, then replaces the existing stable boundary-stage facade.
Replacement uses fresh clip shaders and keeps the first stage's full rollback
baseline; retired meshes/surface watches are released. Fresh boundaries require
new GPU-certified contacts afterward. Origin changes explicitly require coherent
whole-viewport restaging first and are not accepted by this same-frame worker.

Existing lifecycle regression: **83 GPU checks passed**, exit 0
(`boundary-restage-lifecycle-regression.log`). **Private path accepted:**
completed `.runtime/terrain3d/campaign-boundary-regeneration.log` with
`--boundary-restage`. The audit temporarily replaces the actual runtime Roma source
mesh with a copied 10 mm height displacement, cancels prepared boundary work, then
regenerates and reconnects the request loop. It edits an in-memory native boundary
vertex by 25 cm and captures fresh dense proof, restores original mesh identity and
height, then regenerates/certifies original inputs again. Native revision advances
monotonically; no assets or saves are written. Exact mutation/cancellation/query/
actor/restoration results are above. Previous notification run remains 283 checks below.

**2 December latest: coalesced contact requests pass 283 campaign checks.**
Final `.runtime/terrain3d/campaign-contact-requests.log`: **283 checks passed**,
exit 0, zero script/shader/renderer errors (existing image-import warnings remain).
The actual inactive compositor receives six notifications in two bursts. Exactly
**two** requests run: **request 3** cancels during native capture and drains with
renderer restoration and no publication; **request 6** prepares fresh actors,
recertifies all 9,216 cells and adopts **generation 2**. Requests 1/2/4/5 do not
run. Final loop state ready, pending/running false. Queries/old actors remain
unavailable/hidden while work drains; only the latest certified stages publish.
Source producers remain frozen in this diagnostic; no actual campaign source or
terrain mutation is claimed by the notification sequence.

**13 controlled async scheduler checks** pass (coalescing, supersession/drain,
stale boundaries, failure/stop and factory-side source events). **83 real-compositor
GPU lifecycle checks** pass, including queuing a poll-detected stale source exactly
once and blocking the invalid boundary before launching any work. Full campaign
retains all native/camera/floor/support/crop proofs and final restoration. All
**35** site heights unchanged (0 m), **1,253 coast chunks / 2,757,887 instances**
preserved. Latest actor job: **410 steps**, maximum **84.408 ms**, 256 soft-budget
overruns; cancelled request 3 maximum **190.462 ms**. Performance remains unaccepted.

Evidence: `m0c-contact-requests.json`, `m0c-contact-lifecycle.json`,
`m0c-campaign-contact-requests.json`, final `campaign-origin-audit.json` and full
SHA-256 report archive (path/hash in request evidence). Immutable run
`.runtime/terrain3d/campaign-audits/run-1796234453-501096-160548723`; request proof
directories are under `focus-window-48/contact-requests`, exact paths in records.

**Next concrete action:** implement coherent boundary-renderer regeneration for
actual source/terrain/frame invalidation, then notify this request loop when a
fresh boundary is ready. Current loop correctly blocks with `boundary_required`
and waits for a fresh event instead of retrying stale geometry. Exercise actual
source replacement/terrain edits/origin changes and cancellation while the parent
boundary is rebuilding. Keep strict frame/source/raster checks. Profile and reduce
measured actor-step spikes before live scheduling. Moving-focus/streaming,
normal/visual/save/performance and regional gates remain open. M0C in progress;
no region live, source asset/bundle/save changes. Whole-map migration remains the goal.

**Work log for the completed request-loop milestone:**
`terrain_campaign_contact_requests.gd` now queues private restages through the
compositor. Bursts collapse to the latest request; newer events cancel running
work and wait for probe restoration before launching another job. Poll-detected
staleness also queues a request. Stale boundaries block without spinning; failures
wait for a new event; stop/discard cancels and drains. Normal startup stays opt-in.
**13 scheduler checks passed**, exit 0 (`contact-requests.log`,
`m0c-contact-requests.json`), using a controlled asynchronous worker. Headless
Windows root-certificate-store diagnostic is unrelated to these local scheduler tests.

**Full-campaign private acceptance complete:** the audit accepts `--contact-requests`.
It sends three initial compositor notifications, supersedes the first GPU proof
with three more, and requires exactly two attempts with only request 6 adopted.
Completed `.runtime/terrain3d/campaign-contact-requests.log`, 283 checks passed.
Existing 279-check run remains historical evidence below. Current boundary is still
required; whole-boundary regeneration, actual source replacement, moving focus,
performance and live/regional gates remain open. No region live or save changes.
Real compositor lifecycle regression now passes **83 GPU checks**, including
automatic queuing from poll-detected source staleness and stale-boundary blocking.
The scheduler also preserves a newer event emitted during specification creation.
In-progress full run directory:
`.runtime/terrain3d/campaign-audits/run-1796234453-501096-160548723`.
Request 3 has drained its GPU capture and request 6 has started; intermediate
requests were coalesced. Final latest-generation/contact/restoration results now
pass in the completed 283-check run.

**2 December latest: certified private restaging passes 279/279.**
Final `.runtime/terrain3d/campaign-contact-restage.log`: **279 checks passed**,
exit 0, zero script/shader/renderer errors (existing image-import warnings remain).
The actual campaign cancels one restage during GPU capture: capture drains and
restores the renderer, teardown is blocked while busy, no actor/query generation
publishes and the old private root remains hidden. A second requested job builds
fresh actors, captures new **36,864 height / 18,432 normal / 9,216-cell** proof
(maximum **0.000068188 m / 0.031673 degrees**), prepares all **121** Roma floors
and foundation/wall supports, then atomically adopts **generation 2**. New actor
identity differs from the retired snapshot; private queries are ready only after
publication. Fresh composition image inspected. No certificate is reused.

Successful actor preparation: **422 cooperative steps / 1,287 validations / 56
readback batches**, 332 CPU-source buffers. Maximum step **78.572 ms**, 240 soft
2 ms-budget overruns, maximum readback callback **34.667 ms**. This is correctness
evidence, not accepted live performance. Cancelled attempt had a 200.998 ms maximum
step and did not publish. Final support/floor/query resources, actor visibility,
camera/target/shader and origin restore. All **35** site heights unchanged (0 m),
**1,253 coast chunks / 2,757,887 instances** preserved. Existing 81-check lifecycle
regression still passes.

Evidence: `m0c-campaign-contact-restage.json`, final `campaign-origin-audit.json`
and SHA-256 full-report archive (path/hash in restage evidence). Immutable run:
`.runtime/terrain3d/campaign-audits/run-1796233156-456060-134359208`, under
`focus-window-48/cancelled-restage` and `fresh-restage`; latter includes
`triangle-certificate.json` and `fresh-grounded-composed.png`.

**Next concrete action:** connect automatic source notifications to a coalesced,
cancellable restage request loop and test superseding requests. The worker currently
requires an explicit request and an already-current boundary renderer. Actual
source/terrain/frame changes that invalidate that renderer need coherent boundary
regeneration before contact restaging; do not retry stale boundaries or weaken
revision/geometry checks. Profile and reduce measured work-step spikes before
live scheduling. Moving-focus/streaming, visual/normal/save/performance and regional
gates remain open; M0C in progress, no region live. Whole-map migration remains
the goal. Source assets, immutable bundles and user saves unchanged.

**Work log for the completed restaging milestone:**
`terrain_campaign_contact_restage.gd` now prepares a fresh cooperative actor job,
binds reviewed ground ownership, captures a new all-cell native GPU proof, prepares
source-policy floor/low supports and original foundation/wall geometry, then
atomically adopts the fresh actors and second contact generation. It requires a
current already-prepared boundary renderer; no old raster proof is reused. Pending
work keeps prior contacts retired and actors hidden. Notifications cancel in-flight
work; certification drains its camera/material restoration before cleanup. Teardown
refuses while busy, foreign ownership blocks cleanup. Normal startup is unchanged.

Existing compositor lifecycle regression still passes **81 GPU checks**, exit 0
(`contact-restage-parse.log`). **Worker accepted privately:** completed full campaign
`.runtime/terrain3d/campaign-contact-restage.log` with `--contact-restage`. It cancels
one job during GPU capture, verifies unavailable/hidden state and safe teardown
blocking, then runs a fresh successful actor/contact generation and retains an image.
Current API explicitly requests a restage; automatic notification-driven retry,
whole-boundary regeneration, actual source/terrain replacement and moving focus
remain pending. Exact actor-job/raster/contact/restoration results are above.
Prior accepted full campaign was
271 checks below; M0C in progress, no region live or save changes.

**2 December latest: private contact lifecycle passes 271 campaign / 81 fixture checks.**
Final `.runtime/terrain3d/campaign-contact-lifecycle.log`: **271 checks passed**,
exit 0, zero script/shader/renderer errors (existing image-import warnings remain).
Both actual mesh-256 and fixed-focus mesh-48 Roma compositions adopt contact
ownership and retire through the compositor. Queries become unavailable first,
then wall and foundation meshes restore, then floor buffers. The stale private
root is hidden until detach or fresh publication. Source resources remain intact;
camera/target, shader/query state, private visibility and origin restore. All
**35** site heights unchanged (0 m error), **1,253 coast chunks / 2,757,887
instances** preserved. Existing dense native/camera/121-floor/1,066-crop/support
geometry proofs still pass. No region is live.

Real compositor/actor-bridge fixture: **81 GPU checks passed**, exit 0. Seven cases
cover visibility/material changes, source buffer edit/replacement, terrain epoch,
shifted coordinate frame `(13.501,41.501)#2`, and explicit notifications. Every
case retires safely, refuses old-stage reuse and accepts a fresh second generation.
Foreign support replacement blocks floor restoration and destructive discard;
repair of expected ownership permits recovery. These mutation/rebuild events are
synthetic inputs, not full live-world source replacement acceptance.

Evidence: `m0c-contact-lifecycle.json`, `m0c-campaign-contact-lifecycle.json`, final
`campaign-origin-audit.json`; full report archived by SHA-256 as recorded in the
lifecycle evidence. Immutable run
`.runtime/terrain3d/campaign-audits/run-1796231975-394268-166835619`, including
`focus-window-48/focus-window-campaign.json` and the mesh-256 contact report.

**Next concrete action:** implement the private restaging worker that prepares
fresh certified query/contact stages and hands them to this lifecycle after source
changes. Current rebuilding supplies fresh stages explicitly; no automatic GPU
certification worker or published scheduler integration is implemented. Keep
queries unavailable and old actors hidden throughout asynchronous rebuild, cancel
stale work, and exercise actual source replacement/terrain/frame events. Determine
which changes affect geometry before reusing any raster proof; do not weaken
source/frame/geometry checks for speed. Moving-focus/streaming, visual/normal,
save/performance and pilot/regional gates remain open. M0C in progress; whole-map
migration remains the objective. Source assets, immutable bundles and saves unchanged.

**Work log for the completed lifecycle milestone:**
`terrain_campaign_contact_lifecycle.gd` is now attached through the actual
compositor's opt-in private contact methods. Source notifications, polling or
discard retire queries first, hide the stale private root, restore support meshes
in reverse order, then restore floor buffers. Foreign edits leave restoration
failed and block discard; repair permits retry. Retired stages cannot republish;
only fresh current floor/support stages restore query readiness. Normal renderer
publication remains unavailable while private contacts are attached.

**81 GPU checks passed**, exit 0 (`contact-lifecycle.log`,
`m0c-contact-lifecycle.json`). Real compositor/actor bridge with synthetic input
events verifies visibility/material changes, source buffer edits/replacement,
terrain epoch edits, origin rebase, explicit notifications and fresh generation
rebuilds, plus foreign-edit protection and discard recovery. Rebuilding supplies
fresh prepared stages explicitly; no automatic GPU certification worker or live
scheduler adoption is claimed. Full campaign audit now accepts
`--contact-lifecycle`, adopting actual grounded Roma actors/supports and proving
query retirement, visibility suppression, restoration order and clean detach.
**Completed verification:** `.runtime/terrain3d/campaign-contact-lifecycle.log`,
271 checks passed. Previous
accepted campaign run remains 265 checks below; no region live or save changes.
In-progress actual campaign ownership evidence now passes mesh-256 retirement:
trace `published:1 -> queries-retired -> support-restored:1 -> support-restored:0
-> floors-restored`, phase `rebuild_required`, queries unavailable, actor visibility
restored on detach. Source meshes/buffers remain intact. Immutable run
`.runtime/terrain3d/campaign-audits/run-1796231975-394268-166835619`.
Mesh-48 moved-view/retirement and final source restoration now pass in the
completed run. Origin fixture uses a genuinely shifted frame
`(13.501,41.501)#2`, followed by fresh actors and contact stages.

**2 December latest: private Roma support geometry passes 265/265.**
Final `.runtime/terrain3d/campaign-roma-supports-locked.log`: **265 checks passed**,
exit 0, zero script/shader/renderer errors (existing image-import warnings remain).
Actual **121 foundation boxes / 4,356 vertices** follow prepared building floors
and low supports within **0.000006372482 m**; original landscape wall **1,086
vertices** follows its source centerline support policy within **0.000005789820 m**.
Both the mesh-256 comparison and fixed-focus mesh-48 experiment pass. All three
moved views recheck both support meshes alongside the existing 121 building floors,
1,066 crops and full native raster proofs. Original source geometry, horizontal
positions, encoded attributes and material bindings are preserved. Support meshes
restore by exact identity before building buffers; final target/camera, shader,
query ownership and origin restore. All **35** site heights unchanged (0 m error),
**1,253 coast chunks / 2,757,887 instances** preserved. Close-view image inspected;
this does not close visual/normal-continuity gates.

Evidence: `m0c-campaign-roma-supports.json`, `m0c-roma-skirt-stage.json` (15 GPU
lifecycle checks), final `campaign-origin-audit.json`. Immutable run:
`.runtime/terrain3d/campaign-audits/run-1796231114-287680-151612800`, including
`focus-window-48/focus-window-campaign.json` and moved-camera composition images.
Full report snapshot is also archived by SHA-256 under
`.runtime/terrain3d/campaign-audit-reports` (path/hash in support evidence).

**Next concrete action:** integrate private grounding/support ownership with the
campaign actor update lifecycle. On source/terrain/frame invalidation, retire
queries and restore support meshes before floor buffers, then rebuild from current
source identities and revisions. Exercise source replacement, visibility/material
updates, terrain edits and origin rebase; preserve unavailable behavior during
rebuild. Moving-focus/streaming and live handoff remain open. Enabled roads retain
their existing terrain-shader paint; hidden source street meshes stay hidden.
M0C remains in progress; no region live. Whole-map migration, visual/save/performance
and pilot/regional release gates remain. Source assets, immutable bundles and user
saves unchanged.

**Work log for the completed support milestone:**
`terrain_roma_skirt_stage.gd` prepares private replacements for the existing
36-vertices-per-contact foundation boxes and the landscape wall curtain. It uses
the same composed terrain query context as grounded buildings, preserving original
horizontal vertices, topology, encoded normal/tangent/UV buffers and material
bindings. Only height bytes and bounding boxes change. Source resources receive
no writes; stale inputs/foreign replacements reject and original private mesh
identities restore. Skirts keep the original minimum 30 cm depth and low-support
minus 30 cm policy. Wall base/top offsets remain -40 cm/original authored height.
Initial decoded-array rebuild failed exact normal/tangent preservation due to
encoding roundoff; rejected. Direct copied surface-buffer height edits now pass
**15 GPU lifecycle checks**, exit 0 (`roma-skirt-stage.log`,
`m0c-roma-skirt-stage.json`). This is fixture evidence, not actual campaign acceptance.

Full campaign audit now has `--roma-support-contacts`, explicitly matching the
original source skirt/wall mesh resources to private actor copies. It exercises
both the mesh-256 comparison and fixed-focus mesh-48 view proofs, checks all
support vertices at every moved view and restores support meshes before building
buffers. Existing enabled roads remain terrain-shader paint; hidden street meshes
are not promoted. **Completed verification:**
`.runtime/terrain3d/campaign-roma-supports-locked.log`, 265 checks passed.
Previous accepted campaign run remains 249 checks below. M0C in progress; no live
region, source asset, immutable bundle or save changes.
First `campaign-roma-supports.log` run rejected before support preparation: site
height drift after frame preparation and expected Roma tile unavailable. No new
geometry was accepted. Source code hash remains unchanged; audit had left desktop
camera input enabled while asynchronous source producers settled. The audit now
enables the existing `world.automation_input_locked` flag before initialization,
preserving scripted camera tests and production behavior. Height/coverage
criteria are unchanged; drift diagnostics added if it recurs. Rerun log:
`.runtime/terrain3d/campaign-roma-supports-locked.log`.
Locked run now passes actual support preparation and all three focus-camera
support checks: **121 boxes / 4,356 vertices**, maximum height error
**0.000006372482 m**; original landscape wall **1,086 vertices**, maximum
**0.000005789820 m**. Both private mesh identities restore, as do target/camera and
building buffers. Evidence directory:
`.runtime/terrain3d/campaign-audits/run-1796231114-287680-151612800`, including
`focus-window-48/focus-window-campaign.json`. Final origin/producer restoration
passes in the completed 265-check run.

**1 December latest: full campaign focus-window audit passes 249/249.**
Final `.runtime/terrain3d/campaign-focus-window-final.log`: **249 checks passed**,
exit 0, zero script/shader/renderer errors (existing image-import warnings remain).
Accepted private evidence: `m0c-campaign-focus-window.json`, final full report
`campaign-origin-audit.json`, immutable run
`.runtime/terrain3d/campaign-audits/run-1796162773-645816-228415817/focus-window-48`.
Native mesh **48** with fixed focus at origin supports original view plus three
camera orbit/zoom poses. Each independently certifies **36,864 heights / 18,432
normals / 9,216 cells**, maximum errors **0.000068188 m / 0.031673 degrees**.
Each moved view retains all **121** existing Roma private floors within
**0.000009239367 m**, and all **1,066** crops within **0.000003724145 m**.
Farm domains remain **0 native / 405 ring / 661 legacy**; no farm relocation.
Inner-edge GPU/collar height maximum **0.000075341 m** at 3,072 samples;
geometric-normal jump **4.850797 degrees** remains an open continuity gate.

Full-composition submitted primitives: default camera-following mesh 48
**1,399,392**; experimental mesh 256 **2,113,880**; fixed-focus mesh 48 at the
original camera **1,455,504** (31.15% below mesh 256). Focus moved-view counts
**1,553,030 / 1,338,232 / 1,593,498**, draw calls **167 / 95 / 211**.
Forced-draw wall times include other viewports/driver stalls and are not accepted
GPU timings or production performance budgets. Close-view composition inspected.
Original target/camera, mesh/process mode, shader/parameters, query provider,
private buffers and origin restore; all **35** site heights unchanged (0 m error),
all **1,253 coast chunks / 2,757,887 instances** preserved. Source producers were
frozen for measurements; this is not live camera-driven source replacement.

**Next concrete action:** adapt the existing Roma foundation skirts and any
explicit road/wall support geometry to the same composed query authority in
private copies, preserving source layout/material identities and exact rollback.
Landscape-enabled roads are primarily painted by the shared terrain shader;
inspect actual source geometry before treating hidden street meshes as live roads.
Then integrate source-update/rebase/streaming invalidation and rebuilding for the
focus provider and grounded actors before live handoff. Moving the focus itself,
normal continuity, full visual/save/performance/pilot/regional gates remain open.
M0C stays in progress; no region live. Whole-map migration remains the objective.
Canonical source resources, immutable bundles and user saves unchanged.

**Work log for the completed focus-window audit:**
The campaign audit now accepts `--campaign-focus-window` with the native-grid
collar. It temporarily anchors native mesh **48** to a private focus target,
measures actual inner-edge GPU/collar agreement, and runs the existing source
support preparation/121-instance grounding/1,066-crop checks with policy
`focus-window-48`. While overrides are active, three orbit/zoom camera poses each
independently recertify the full native interior, measure submitted geometry,
recheck floors and every crop, and retain composition images. Camera, geometry
target/mesh/process mode, query ownership and private buffers restore afterwards.
**Completed:** GPU run `.runtime/terrain3d/campaign-focus-window-final.log`
passes 249 checks. The initial `campaign-focus-window.log` run was deliberately stopped
during source preparation to add fresh composition draws after raster probes;
it is not completed evidence. Previous accepted campaign run remains 218 checks.
Next action is the support-geometry work above. No live region
or save changes; movement of the focus itself and streaming remain unaccepted.
In-progress focus evidence now completes in immutable run
`.runtime/terrain3d/campaign-audits/run-1796162773-645816-228415817/focus-window-48`:
baseline plus three camera poses each certify 36,864 heights / 18,432 normals,
maximum errors 0.000068188 m / 0.031673 degrees. Each pose preserves all 121
building floors (0.000009239367 m error) and 1,066 crops (0.000003724145 m).
Inner edge: 3,072 samples, height maximum 0.000075341 m; geometric-normal maximum
4.850797 degrees remains an open continuity gate. Focus target/camera/mesh and
buffers restore. Full audit final origin restoration/census checks now pass.

**1 December latest: private Roma grounding verified; full audit 218/218.**
Final `.runtime/terrain3d/campaign-private-grounding.log`: **218 checks passed**,
exit 0, **zero script/shader/renderer errors** (existing import warnings remain).
All **121/121** existing Roma private building instances use source-style floors,
maximum error **0.000009239367 m**, with exact buffer rollback. Original camera,
mesh 48, shader/parameters, query ownership and origin restore. All **35** site
heights remain unchanged (maximum error **0 m**); coast census and other source
features preserved. Immutable run and contact/image paths are recorded below.
The image was inspected; floor origins pass, roads/skirts and visual acceptance
remain open. This campaign run uses the frozen mesh-256 experiment for contacts;
the separately verified mesh-48 focus policy is not adopted there yet.

**Next concrete action:** integrate the focus-window policy into the full private
campaign composition, repeat dense raster/contact checks across camera orbit/zoom
and measure geometry costs while retaining normal mesh 48. Then resolve road/skirt
support and safe source-update/rebase/streaming lifecycle for grounded actors.
Whole-map migration remains the objective; M0C stays in progress. Roma/Ostia/Aricia
and regional release gates remain pending; no region live. Source resources,
immutable bundle and user saves unchanged.

**Earlier this checkpoint: focus-window cold proof and grounding implementation.**
`m0c-focus-triangle-provider.json`: **46 checks passed**, exit 0, log
`.runtime/terrain3d/focus-triangle-provider.log`. Explicit fixed focus at origin,
mesh **48**, spacing 8 m, bounded 768 m interior: baseline plus three moved
view-camera poses each certify **36,864 heights / 18,432 normals**. Maximum errors
**0.000068188 m / 0.031673 degrees**. Actual material `_target_pos` and target pose
must remain current; focus movement, unsupported mesh, stale epochs and excess
coverage reject. Camera motion is permitted only by this explicit private policy.
Default frozen-camera mesh-256 policy remains separate. Immutable cold run
`.runtime/terrain3d/native-triangle-fixtures/run-513296-3597793`.
This is cold fixture evidence, not full campaign focus or performance acceptance.

Private `terrain_actor_grounding_stage.gd` now prepares exact support-to-instance
matches and reversible height-only overrides on independent compatibility actor
buffers. Horizontal coordinates/bases/colors/custom data are retained; source
resources never receive writes. Incremental actor publication is blocked while
the private stage owns overrides. Full campaign audit attempts all 121 floors,
a composition image, millimetre contact measurement and exact rollback.
**Verification completed:** `.runtime/terrain3d/campaign-private-grounding.log`.
Campaign contact result: **121/121** independent private Roma
instances applied, maximum floor error **0.000009239367 m**, exact buffer
rollback true. Retained `grounded-private-roma.png` inspected; this verifies floor
origins, not road/skirt rebuilding or visual acceptance. Immutable run
`.runtime/terrain3d/campaign-audits/run-1796161223-567956-232276895`, under
`boundary-inner-mesh-256/triangle-contacts`. Final restoration/census checks pass
in the 218-check completed run above.
Grounding lifecycle fixture: **17 GPU checks passed**, exit 0, report
`m0c-actor-grounding.json`, log `actor-grounding.log`. Covers partial/duplicate
support rejection, explicit culling-bound rejection, stale query/source data,
source buffers and instance channels, publication lock and foreign-edit-safe
rollback. Real GPU buffers are required; the first headless attempt used dummy
renderer buffers and is not accepted. Default frozen-camera policy regression
also passed **35 checks**, exit 0 (`native-triangle-regression.log`).
Next action is the full campaign focus-policy integration described above.
Camera/streaming/save/performance/visual/pilot/regional gates remain open;
M0C in progress, no region live. The 214-check run below is the prior accepted run.

**1 December latest: actual campaign queries and authored support records pass.**
Final `.runtime/terrain3d/campaign-source-support-contacts.log`: **214 checks
passed**, exit 0, no script/shader/renderer errors (existing image-import warnings
remain). Actual frozen native skin/camera verifies the complete 768 m interior:
**36,864 heights / 18,432 normals / 9,216 cells**, maximum errors
**0.000068188 m / 0.031673 degrees**. Temporary private combined query ownership
uses certified native triangles inside, the actual ring triangles in the band,
and explicitly bounded original source triangles outside. The original query
provider, full native shader/parameters, mesh **48**, camera and origin restore.
All 35 site heights are unchanged; original actor/coast/hydrology census retained.

All **121 existing Roma visual support records** prepare at their unchanged
positions under their existing center-or-maximum support policy and +15 cm floor
offset. This does not impose chain-building relief rules on Roma's visual kit;
there are zero active chain-display parts in this fresh no-save baseline.
The authored agriculture template at the existing allocated plot
**(268.230110,521.769643) m** builds its private meshes/crop buffers. All **1,066
crops** match the composed surface plus original -6 cm offset within
**0.000003725 m**. Domains: **0 native interior / 405 ring / 661 legacy exterior**.
The farm was not moved or mislabeled fully native; its outlying source geometry
is queried explicitly through a bounded 3 km source-triangle extent.
These are private support preparations, not yet applied height overrides to all
cloned building actors or live contact/publication acceptance.

Immutable run `.runtime/terrain3d/campaign-audits/run-1796154930-426272-176755395`:
`boundary-inner-mesh-256/triangle-contacts/triangle-certificate.json` and
`authored-triangle-contacts.json`, full rasters and composition images. Current
full report: `godot-prototype/evidence/terrain3d/campaign-origin-audit.json`.
Source 3D drawing is temporarily paused only during immutable coast-buffer
readback and restored before visual/camera checks; all **1,253 chunks / 2,757,887
instances** still undergo full source/GPU identity validation. Initial rejected
audit attempts and reasons remain below as history, not accepted evidence.

**Previous checkpoint next action:** validate a bounded focus-anchored native geometry policy
so ordinary camera orbit/zoom can retain verified triangle queries, preferably
without globally increasing mesh 48 to 256. The installed native API exposes
`set_clipmap_target` separately from viewing camera; pinned shader/mesher source
has been inspected, but no new policy is implemented or accepted. Measure dense
GPU heights/normals and costs while moving the viewing camera before changing
provider readiness rules. Then apply the prepared source-style support heights
to private cloned Roma instances and verify complete terrain contact/rollback.
Camera/streaming/save/performance/visual/full-pilot/regional gates remain open.
M0C stays in progress. No live region; normal startup, canonical identities,
immutable assets and user saves unchanged. Whole existing map remains the goal.

**1 December in progress: authored campaign contacts on certified native triangles.**
The private full-startup audit now has `--native-triangle-contacts`, requiring
the existing collar/LOD experiment. At mesh 256 it prepares the new triangle
provider against the actual frozen native skin/camera and source revisions,
then `terrain_native_triangle_raster.gd` captures all-cell GPU proof before any
contact preparation. It reads existing authored Roma display-part footprints/
positions and the original agriculture plot/template, records explicit rejected
footprints, and checks every private crop buffer against triangle height.
All materials/camera/viewport/visibility state restore before certification;
private contacts never enter live authority. Initial
`.runtime/terrain3d/campaign-triangle-contacts.log` failed the 90-second post-origin
source settle allowance (regional-scenery owner still busy); do not accept it.
The diagnostic allowance is now 240 seconds and initial/rebased source waits
fail fast if still unsettled. Readiness/contact conditions were not relaxed.
That rerun verified actual native raster queries but failed full-coast readback
timing and authored-contact assumptions. It is **not accepted** (210 checks,
six failures). Roma's live visual support records are under population node
metadata, not the currently empty chain-display parts; its unchanged farm plot
at roughly `(100,380)` m extends into the ring beyond the native-only rectangle.
The boundary surface now supports an explicit temporary verified-native query
handoff plus restoration, preserving native/ring/source domains and source land
classification. Authored contact audit reads existing Roma support records and
keeps the source support envelopes/positions; farm queries cross the ring.
During immutable coast-buffer verification only, source viewport 3D drawing is
temporarily paused (source processing/resources unchanged) and then restored;
all census/hash checks remain required, with a 600-second diagnostic allowance.
That combined run completed full coast/raster preservation but still failed two
farm checks; it is not accepted. It read 121 existing Roma visual records, with
nine rejected by an inappropriate new 10 m relief rule. The source Roma visual
does not impose that chain-building admission rule: it uses its existing five
support samples and center-or-maximum floor mode +15 cm. The revised audit now
preserves that exact source support policy, with finite/land/coverage checks.
The boundary query service can explicitly extend its original-source triangle
coverage to a bounded 3 km rectangle for unchanged outlying farm plots, keeping
renderer ownership unchanged. Farm crop-domain counts distinguish native, ring
and original legacy ground; no exterior farm is mislabeled native.
Running `.runtime/terrain3d/campaign-source-support-contacts.log`.
Inspect completion and
restoration next. Cold provider/consumer fixture below has passed; actual authored
full-campaign acceptance is not yet claimed. No normal-startup/save/cutover edits.

**1 December latest: full-interior triangle authority and private contacts verified.**
`terrain_native_triangle_provider.gd` builds explicit 8 m a-d triangles in a
bounded window, unavailable until actual native raster samples verify every
cell. Fine mesh **256**, exact LOD camera pose, identity terrain, frame, source/
native revisions, shader code and data pointers are checked; native map/region
signals permanently invalidate retained geometry. No silent bilinear fallback.
Publication eligibility remains false; no startup integration.

Cold real-Roma/immutable-guard fixture **35 checks passed**, exit 0,
`.runtime/terrain3d/native-triangle-provider-lifecycle.log`; evidence
`godot-prototype/evidence/terrain3d/m0c-native-triangle-provider.json`.
The complete **768 m interior** has **9,216 cells / 9,409 vertices / 18,432
triangles**. All **36,864 GPU heights** (four per cell) agree within
**0.000068188 m**, with **18,432 strictly interior geometric-normal samples**
within **0.031673 degrees**. Source land-raster/coast classification is captured
with its original fingerprints. Existing private building contact, footprint,
farm meshes and crop buffers pass; original 6 cm crop offset retained. This
uses small component footprints/layouts, not full authored Roma district proof.
Missing/bad raster evidence, unknown/water land, out-of-window coordinates,
camera/resolution/origin/revision changes and mid-query mutation reject. An
actual in-memory height edit invalidates the provider; restoring the original
height does not revive its stale certificate. Retained authority unchanged.
No script/shader/renderer errors in final log. Captures:
`.runtime/terrain3d/native-triangle-fixtures/run-304340-2598767`.

The old API's full-interior error now measures **0.150558472 m** maximum, p95
**0.016342164 m**, over those 36,864 points; prior 45 mm result covered only
the boundary-adjacent cells. Native fine-triangle queries remove this measured
discrepancy in the fixed private fixture, not yet in live gameplay.

**Next concrete action:** integrate verified triangle queries into the private
full-startup campaign collar audit, using the actual frozen native material/
camera/source versions and authored Roma building/farm records. Capture full
interior evidence before contact preparation, verify existing authored geometry
and crop buffers, then discard/restore the original renderer and authority.
Moving-camera/LOD recertification or a bounded fine-window policy, streaming/save,
outer coverage, transition-band normals, full pilot/visual/performance and regional
publication gates remain open. No live region; source/immutable assets and user
saves unchanged. Whole-map migration remains the approved objective.

**1 December latest: full campaign collar integration measured and restored.**
User reaffirmed that the goal is migrating the entire existing map into the
new Terrain3D presentation; Roma is only the pilot, not the total scope. Keep
the approved regional plan and existing geography/settlement identities.
`tools/terrain-campaign-origin-audit.gd --native-grid-collar` now opts into the
validated collar only when the private boundary LOD sweep is requested. It
retains live source/actor/coast/water/material bindings, measures the inner join
at sizes 48/128/256, and additionally measures the 784 m collar-to-blend edge at
256 using boundary heights and transition-side normals. Native probe supports
that explicit rectangle; no normal-startup or publication wiring changed.
Corrected full-startup audit **202 instrumentation/preservation checks passed**,
exit 0, `.runtime/terrain3d/boundary-collar-campaign-draw.log`. Actual capture:
`.runtime/terrain3d/campaign-audits/run-1796152112-260672-213486997`.
At mesh 256, **3,072 inner-edge samples** have maximum height difference
**0.000075341 m**, geometric-normal difference **4.850797 degrees** (native's
existing grid discontinuities remain). The **3,136 collar-to-blend samples**
also match height within **0.000075341 m**, while transition-side geometric
normal difference reaches **5.934107 degrees**. These are diagnostic bounds,
not full seam/contact/visual acceptance. At default 48, height mismatch still
**0.733405590 m**; larger mesh setting is not adopted. Size **48**, process mode,
camera, native shader/parameters/skin and shared authority restored; 35 site
heights unchanged, all original actors/coast/hydrology preserved. Corrected log
has no script/shader/renderer errors; existing image-import warnings remain.
Full report `godot-prototype/evidence/terrain3d/campaign-origin-audit.json`.
Initial `.runtime/terrain3d/boundary-collar-campaign.log` failed before captures
with repeated ocean FFT rendering-device timestamp exhaustion while the audit
awaited frames; do not accept that run. Its exact created processes were stopped.
The diagnostic harness now explicitly forces drawing during startup and producer
settle waits, without changing normal game startup. The corrected run also
needed its own occluded diagnostic window exposed without keyboard focus before
post-draw capture resumed. The five screenshot waits have now been changed to
explicit force draws for future runs; that final capture-only edit was parse
checked, while the completed campaign run used the earlier waits. Independent
collar-rectangle analytic calibration **19 checks passed**, exit 0,
`rendered-boundary-collar-calibration.log` (784 m rectangle, 3,136 samples,
height <1 mm, normal <0.1 degrees, restoration).

**Next concrete action:** implement a private native fine-triangle height/query
provider from explicit 8 m vertices and the verified diagonal, with dependency,
frame and supported-render-LOD checks. Compare its off-grid heights/normals with
the actual size-256 GPU rasters before routing private building/farm contacts
through it. The existing bilinear/native surface API's measured 45 mm off-grid
discrepancy must not enter live contacts. Continue collar-to-blend/outer coverage
and visual checks alongside a bounded zoom/performance policy. Streaming/save,
full pilot and regional gates remain open. No live region or user-save changes.

**1 December latest: opt-in native-aligned collar implemented and privately validated.**
`terrain_boundary_surface.gd.configure(..., native_grid_collar=true)` now builds
an explicit **8 m** collar with the raster-verified native a-d cell diagonal.
It keeps original inner ownership `[-384,384]`, starts the source blend at
`[-392,392]`, and keeps the original outer source join `[-512,512]`. Mesh/query
buffers remain shared; default construction/campaign path is unchanged.
New variant: **15,214 vertices / 26,736 triangles**, no production adoption.

Against actual campaign raster-fitted exterior triangles, all **3,072** inner
edge positions now have additional slope difference at most **0.000054426
degrees** (previously **4.628567 degrees**), and height difference under
**0.000000010 m**. Inner height change under **0.000007614 m**; original source
outer join preserved at **4,096** positions within **0.000004077 m**.
Normal/collar audit **20 checks passed**, exit 0,
`.runtime/terrain3d/boundary-collar-normals.log`; evidence
`godot-prototype/evidence/terrain3d/m0c-boundary-normals.json`.

New variant GPU/lifecycle fixture **55 checks passed**, exit 0,
`.runtime/terrain3d/boundary-collar-gpu-interior.log`; evidence
`godot-prototype/evidence/terrain3d/m0c-boundary-collar.json`. **28,161** height
samples match shared mesh queries within **0.000807908 m**; base normals within
**0.035630 degrees**. **10,654 strictly interior same-triangle derivative quads**
agree within **0.034831 degrees**. An earlier collar run failed geometric-normal
calibration on exact triangle-edge samples; final filter requires every quad
point's minimum barycentric weight >0.01. Height/base-normal sampling and the
0.1-degree normal tolerance were retained, not relaxed. Earlier failed log
`boundary-collar-gpu.log` remains historical. Final captures:
`.runtime/terrain3d/boundary-surface-rasters/run-336960-5839123`.
Ownership, source material preservation, unknown-land contact rejection and
automatic renderer rollback pass. No script/shader/renderer errors in final logs.

**Next concrete action:** stage this opt-in collar in the private full-startup
campaign audit, repeat actual height/normal/coverage capture including the
collar-to-blend edge, and restore original renderer/size 48. Retain native's
existing geometric-normal discontinuities; do not claim smoothness across the
whole blend band from this inner-edge result. The native-interior API's measured
45 mm off-grid query discrepancy still requires explicit triangle authority.
Bounded LOD/zoom performance, contacts, streaming/save/full-pilot/visual and
publication gates remain open. M0A/M0B complete, M0C active, M1-M4 pending;
no regional cutovers or later rollout waves started. Normal startup legacy;
source/immutable terrain assets and user saves unchanged.

**1 December latest: normal cause isolated; off-grid query discrepancy measured.**
`tools/terrain-boundary-normal-validate.gd` **15 checks passed**, exit 0,
`.runtime/terrain3d/boundary-normal-audit.log`, evidence
`godot-prototype/evidence/terrain3d/m0c-boundary-normals.json`. It reads immutable
actual size-256 campaign rasters and cold-loads the same source/guard, never
modifying geometry. **764 native cells** fit by off-grid raster heights alone;
**437 unambiguous cells all use the same a-d diagonal**, 327 near-coplanar cells
height-ambiguous. Independent **6,912 complete same-triangle 2x2 quads** match
native GPU heights within **0.000074864 m**, geometric normals **0.031473 degrees**.
All **3,072** edge positions reproduce the prior **4.673521-degree** result.

Intrinsic native normals jump up to **4.834174 degrees** across this grid edge.
Ring-vs-native-exterior change still reaches **4.628567 degrees**: at south
`(336.5,384)` metres the two native sides have identical normals but the ring
triangle differs 4.628567 degrees. This is an added ring slope, not wholly a
derivative-raster artifact or pre-existing native discontinuity. Ring first-row
triangles span skewed radial samples across native cells; exact worst vertices
are recorded in the evidence. No geometry change/adoption yet.

**Additional contact blocker:** at 764 off-grid cell positions, the native
surface API differs from height-fitted actual fine triangles by up to
**0.045285583 m**. Its agreement along the grid-aligned boundary does not prove
interior contact agreement, even at mesh 256. Preserve explicit query authority;
do not silently accept native API heights as exact rendered triangle heights.

**Next concrete action:** privately construct an explicit native-aligned 8 m
triangle collar at the ring's inner edge, with the verified fine-grid diagonal
and queries from those same triangles. Compare against actual raster-fitted
exterior normals/heights so no additional slope is introduced at the join;
retain native's own existing grid discontinuities. Validate interpolation/query
behavior, original source outer join and GPU parity before campaign staging.
Native-interior triangle queries, LOD/zoom performance, outer coverage, contacts,
visual/streaming/full-pilot/publication gates remain open. Startup legacy, no live
region, source/immutable assets and user saves unchanged.

**1 December latest: corrected inner LOD/cost sweep complete; normal seam remains open.**
Full-startup corrected run **201 instrumentation/preservation checks passed**,
exit 0, `.runtime/terrain3d/boundary-inner-lod-corrected.log`. All three sizes
measure **3,072** inner-edge positions with original camera, ring and materials.
Native/ring height maxima: mesh 48 **0.733405590 m**, 128 **0.192184942 m**,
256 **0.000075472 m** (under 0.1 mm). Geometric-normal maxima respectively
**5.889539 / 6.330550 / 4.673522 degrees**; base-normal maxima **0.030174 degrees**.
Fine geometry closes the measured height mismatch at this camera, not the full
normal/coverage/contact/visual gate. No new production setting adopted.

Full private composition submitted primitives: **1,399,428 / 1,660,308 /
2,113,916** at sizes 48/128/256 (128 +18.64%, 256 +51.06% vs original).
Draw calls **170 / 166 / 162**, objects **186 / 174 / 167**. These include
legacy actors/coast/ring, not isolated native-only geometry or production
performance. Five forced-draw wall-time observations per size are retained but
include other viewports/driver stalls; do not present them as GPU timing/FPS.
Original **48**, process mode, LOD camera, native shader/parameters/skin and
authority restored; all 35 site heights unchanged, original origin restored.
No script/shader/renderer errors in corrected run; existing image-import warnings.

Immutable corrected run:
`.runtime/terrain3d/campaign-audits/run-1796146721-679088-159808686`.
`boundary-composition.json` includes costs, both inner experiments and restoration;
per-size `boundary-inner-mesh-128/256` contain composed images/raster reports.
Current full report: `godot-prototype/evidence/terrain3d/campaign-origin-audit.json`.
Earlier `.runtime/terrain3d/boundary-inner-lod-campaign.log` had a counter API
signature error/null costs; its passed flag is not valid cost evidence and is
superseded. Source-image comparison confirms the pale line east of Roma also
exists in original `source.png`; it is not a newly introduced seam indicator.

**Next concrete action:** isolate the remaining geometric-normal difference at
size 256: compare native fine-grid normals on each side of the inner edge with
ring triangles, using complete same-triangle derivative quads away from exact
grid boundaries. Separate normal discontinuities already present in native
geometry from ring-introduced changes before modifying edge topology. Then
validate outer-edge coverage and a bounded supported-zoom/performance policy.
Visual/contact/streaming/full-pilot gates remain open. No live region, normal
startup integration, save changes or immutable terrain asset edits.

**30 November latest: full-startup boundary composition measured; seam still fails.**
`tools/terrain-campaign-origin-audit.gd --boundary-surface` now temporarily
prepares the ring from the live frozen Roma tile, creates fresh source-compatible
native skin with transition on `[-384,384]`, and composes it with existing
reviewed exterior/coast/hydrology actors. Duplicate exterior clone is hidden.
The probe now supports the reviewed 768 m inner rectangle (3,072 positions),
comparing actual frozen native LOD raster against the ring's triangle queries.
All temporary native overrides/parameters are restored before normal audit
checks resume. Final audit **189 instrumentation/preservation checks passed**,
exit 0, `.runtime/terrain3d/boundary-composition-campaign.log`. This is not seam
acceptance. At original native mesh size **48**, all **3,072** inner-edge samples
are available: native GPU/ring height maximum **0.733405590 m**, p95
**0.274707079 m**; geometric-normal maximum **5.889539 degrees**, base-normal
maximum **0.030174 degrees**. Native GPU/data API maximum **0.733406067 m**.
The ring matches the native data edge, but current rendered clipmap LOD does not.
The composed image retains a pale line east of Roma; later source-image comparison
confirms that line also exists in original terrain, so it is not new seam evidence.
Visual acceptance remains false. No script/shader/renderer errors; existing image-import
warnings remain. Complete prior native shader/parameters/skin, source authority,
coast/hydrology/actors, original origin and 35 site heights restored/preserved.
Actual run: `.runtime/terrain3d/campaign-audits/run-1796075833-217320-149091380`,
with `boundary-composed.png`, `boundary-composition.json` and
`boundary-inner-default/rendered-boundary.json`. Current audit report:
`godot-prototype/evidence/terrain3d/campaign-origin-audit.json`.
Independent analytic probe calibration **18 checks passed**, exit 0,
`rendered-boundary-inner-calibration.log`, including the new 768 m rectangle and
explicit comparison callback (height <1 mm, normals <0.1 degrees, restoration).

**Next concrete action:** run a controlled inner-edge mesh-size 128/256 experiment
with this same live composition and original camera, restore 48, and measure
height/normal agreement and geometry cost. Do not adopt a larger global mesh
setting without supported-zoom/performance evidence. If rendered-edge agreement
requires a different geometry/LOD policy, resolve that explicitly before claiming
a seam. Actual separate-mesh outer-edge coverage, geometric-normal continuity,
visual/contact/streaming/performance/pilot gates remain open. No campaign
publication, user-save changes or normal-startup integration.

**30 November latest: private three-renderer staging and rollback, 55 checks passed.**
`terrain_boundary_ownership.gd` clips legacy exterior / ring / native interior
through one GLSL predicate. Legacy/ring ownership uses the actual projected
metre position, avoiding cancellation through kilometre material coordinates.
`terrain_boundary_stage.gd` prepares detached private exterior/ring nodes,
preserves the entire reviewed source fragment except its ownership discard,
copies current source uniforms, and retains native shader override/enabled/full
parameter dictionary. Explicit rollback, stale dependency rollback, rejected
stale commit and automatic per-frame ring-transform invalidation all restore it.
Original source/retained authority remain unchanged. Cold immutable guard test
renders the committed composition but does not accept its campaign appearance.

Final fixture **55 checks passed**, exit 0,
`.runtime/terrain3d/boundary-stage-gpu.log`; report
`godot-prototype/evidence/terrain3d/m0c-boundary-surface.json`.
Neutral ring GPU geometry results remain within **0.715 mm** query agreement.
Separate synthetic clipping fixture: **22,057 positions / 66,171 domain
comparisons**, **0 gaps, 0 overlaps, 0 off-edge mismatches**. There are **920
exact mathematical edge CPU/GPU classification disagreements** from raster
interpolation; each such position still has exactly one GPU owner in the flat
fixture. This is explicitly recorded, not a claim of exact-edge campaign seam
acceptance. Real separately tessellated geometry still needs edge coverage tests.
Captures: `.runtime/terrain3d/boundary-surface-rasters/run-168932-6498403`.

**Next concrete action:** attach this stage only to the private full-startup
campaign audit after preparing source-compatible native skin with its material
transition recentered on the inner rectangle. Measure actual native inner-edge
rendered LOD geometry, ring/exterior coverage (including exact-edge roundoff),
geometric normals and material/road/crop/coast response, then restoration.
The fixture uses cold source data/default material bindings; live-material
visual parity, classified contacts, streaming replacement and performance remain
unaccepted. No normal startup wiring, region publication or user-save changes.

**30 November latest: private boundary mesh/query and GPU prototype, 37 checks passed.**
`terrain_boundary_surface.gd` cold-builds a ring between native interior
`[-384,384]` and existing outer `[-512,512]` metre bounds. Its 14,064 vertices /
26,772 triangles include original source-edge intersections and native 8 m edge
vertices. `terrain_mesh_surface.gd` supplies queries from the same triangle buffers.
Against the original Roma mesh and immutable guard, 8,196 paired edge samples
show maximum outer/inner height differences **0.000003894 / 0.000007321 m**.
All 26,772 triangle centroid queries pass; maximum height error **0.000015242 m**.
ArrayMesh vertex/index roundtrip and dependency/frame/closure invalidation pass.
Neutral ring GPU raster/query comparison: **28,161 heights**, maximum
**0.000714353 m**, p95 **0.000256287 m**; base-normal maximum **0.035246 degrees**.
**11,356** complete single-triangle derivative quads show geometric-normal maximum
**0.033033 degrees**. No missing samples; **36,864** interior samples remain clear.
Existing private contact context binds successfully but correctly rejects the
unclassified real ring's footprints/building contacts. Revision, frame, source
deformation/transform/additional-pass and rendered-mesh changes invalidate it;
closure never changes the retained authority or falls back to a different provider.
Evidence: `godot-prototype/evidence/terrain3d/m0c-boundary-surface.json`, log
`.runtime/terrain3d/boundary-surface-gpu.log`, exit 0, **37 checks**. Original source
geometry/material/transform preserved. Captures:
`.runtime/terrain3d/boundary-surface-rasters/run-716072-6734911`.
Read [boundary prototype evidence and limits](RENDERED-BOUNDARY.md#private-boundary-surface-prototype).
This is cold source/native data plus a neutral ring raster, not composed campaign
rendering. Three-renderer ownership, accepted land/contact footprints, smooth
geometric-normal seam, production material, performance and adoption remain open.
**Next concrete action:** privately compose legacy exterior, ring and native
interior with complementary clipping and transactional restoration; preserve the
reviewed source material/road/crop/coast response on the ring and measure the new
native inner edge against actual rendered LOD geometry. Do not assume the 8 m
data-edge match proves native clipmap agreement at its default mesh size 48.
Normal startup legacy; no live region or changes to saves/immutable guard.

**30 November latest: boundary causes isolated; physical seam remains blocked.**
Final full-startup resolution experiment **184 instrumentation/preservation
checks passed**, exit 0, `roma-rendered-boundary-lod-sweep.log`. This **does not
mean the seam passed**. Measured native GPU/source triangle maximum difference:
mesh 48 **1.148503 m**, mesh 128 **0.405227 m**, mesh 256 **0.256545 m**. Native
rendered/query maximum: **0.981731 m / 0.267494 m / 0.0000763 m** respectively.
Default **48 was restored**; no larger production setting adopted. At 256,
geometric normals still differ by up to **7.911957 degrees**, base normals
**4.099364 degrees**. Contact and both diagnostic seam bounds remain unaccepted.

Cold source-grid cross-check **6 checks passed**: 516 exact boundary vertices
match original source heights within **0.0000037758693 m**, whereas 4,096
fractional points differ up to **0.2567740 m**. Original imported samples are
preserved; between-vertex resampling/interpolation remains after finer geometry
reduces the LOD contribution. Source triangles agree with the actual shared
legacy authority within **0.000763536 m**. Do not overwrite/reimport immutable
guard assets to conceal these findings.

Read [rendered-boundary contract, evidence and limits](RENDERED-BOUNDARY.md).
Actual captures and three geometry reports:
`.runtime/terrain3d/campaign-audits/run-1796072708-479348-161109659`.
Calibrated native GPU/source triangle fixture **17 checks passed** (0.122 mm
height and under 0.01-degree normal error); original renderer, full coast,
hydrology, crops, authority, material state and origin restoration passed.
No script/shader/renderer errors in final actual log; existing image-export
warnings remain. Source side is triangle/vertex reconstruction, **not** successful
source GPU raster parity; failed early calibrations below are historical.

**Next concrete action:** implement a private boundary-surface prototype that
reconciles original source triangles and native grid through one explicit
height/query authority and nonoverlapping renderer ownership. Validate geometry,
normals, footprint/contact and restoration before considering adoption. A larger
mesh size also needs performance/zoom evidence. Native-interior political relief,
full pilot coverage and feature/save/streaming/visual/publication gates remain
open. No region live; normal startup legacy; user saves and immutable terrain
bundles untouched.

**30 November latest: real rendered boundary mismatch measured; geometry experiment pending.**
Full-startup audit **181 checks passed**, exit 0,
`roma-rendered-boundary-campaign.log`, including completed/restored measurement
instrumentation. **This is not seam acceptance.** Across **4,096 samples** around
the 1024 m Roma ownership rectangle: native GPU versus reconstructed source
triangles maximum height difference **1.1485032233 m**, p95 **0.27584199 m**;
geometric-normal difference maximum **8.349812 degrees**, base-normal difference
**4.099364 degrees**. Native rendered height versus its surface API differs by
up to **0.9817314148 m**. Source triangles versus shared legacy authority differ
by at most **0.00076353594 m**. Both diagnostic seam limits fail; publication and
contacts remain explicitly unaccepted.

Immutable captures/measurement:
`.runtime/terrain3d/campaign-audits/run-1796072353-445132-143897304`.
Native is measured by GPU; source is reviewed vertex/triangle reconstruction,
not a successful source GPU raster comparison. Original renderer, authority,
material bindings, height maps and origin restoration passed. Calibration
fixture **14 checks** passed; 0.122 mm height and under 0.01-degree normal error.

Next test is native geometry resolution, without rewriting data or selecting a
new live provider. Running `roma-rendered-boundary-lod-sweep.log` compares the
default mesh size with **128 and 256** in a frozen private campaign view, then
restores the original geometry setting. Exact native camera/mesh bindings are
now recorded in each measurement. Inspect experiment results next; reducing
sampling error does not waive source-resampling, contact or performance gates.
Normal startup legacy, no live region, user saves/immutable bundles untouched.

**30 November resumed: boundary probe calibrated; actual measurement running.**
Revised measurement compares native GPU-rendered vertices/normals against a
read-only reconstruction of the reviewed source mesh triangles and vertex
deformation. It explicitly does **not** claim legacy GPU raster parity; the
earlier blank-source capture calibration failed and is retained below.
New `terrain_legacy_triangle_probe.gd` preserves triangle diagonals, parent
reveal/normal blending and source lake-bed vertex rules; extra passes/mesh LODs
reject rather than being silently ignored.

Final fixture **14 GPU/geometry checks passed**, exit 0,
`rendered-boundary-calibration-final.log`. Across 4,096 independent plane samples:
maximum native raster height error **0.0001220703125 m**; geometric normal error
**0.0094447 degrees**, base-normal error **0.0098536 degrees**. Nonplanar source
diagonals and three parent-reveal values pass. Export uses exact native
`v_vertex+displacement`, avoiding an inaccurate inverse-view roundtrip. Shader,
debug flags, parameter dictionary, visibility, viewport and LOD camera restore.

Actual full-startup combined audit running:
`.runtime/terrain3d/roma-rendered-boundary-campaign.log`, with
`--material-transition --rendered-boundary`. Next inspect measured maxima and
restoration; distinguish successful instrumentation from physical seam acceptance.
No contact/publication eligibility, live region, normal startup or save change.

**30 November in progress: rendered-boundary measurement calibration.**
Resumed after accidental voice-mode interruption. New
`terrain_rendered_boundary_probe.gd` instruments private shader copies to encode
rendered height and geometric/base normals while retaining native LOD camera and
frozen processing. New analytic calibration script is
`tools/terrain-rendered-boundary-validate.gd`. It is **not passing yet** and has
not been integrated into the campaign audit. Latest failed fixture:
`rendered-boundary-explicit-camera.log`; output
`.runtime/terrain3d/rendered-boundary-fixtures/run-333132-2915973`.

Native encoded raster works after disabling/restoring Terrain3D debug overlays
(otherwise the checkerboard was appended after diagnostic output). Synthetic
legacy source pass remains blank; isolated minimal source mesh renderer draws
correctly, so source capture logic still needs diagnosis. Current fixture reports
**0 complete sample pairs**, `completed=false`, and restores original shader,
parameter dictionary, visibility, camera and viewport state. Do not claim seam
measurements or calibration success from these failed records. Separate minimal
tests/logs remain under `.runtime/terrain3d`; immutable terrain bundles, normal
campaign and user saves untouched. Next isolate the source-pass render state,
complete independent analytic height/normal calibration, then add actual Roma
boundary measurement to the private campaign audit. Previous 179-check campaign
result below remains the latest passing actual integration evidence.

**30 November latest: private Roma material transition verified.**
Final live-source full-startup campaign audit **179 GPU checks passed**, exit
**0**, `.runtime/terrain3d/roma-native-material-live-source-v2.log`. Transition
uses the actual `legacy-ground/roma-local` material at **1.5 km camera distance**
(base template remains **1000 km**), with all four ownership corners inside its
source tile. A **128 m band inside solid rectangular native ownership** evaluates
reviewed source material response on native geometry and blends toward native
PBR inward. No legacy ground overlap or terrain/ownership edits are introduced.

Viewed frozen `native.png` and `native-without-material-transition.png` in
`.runtime/terrain3d/campaign-audits/run-1796068158-96096-454321094`: the sharp
rectangular color edge is visibly softened and Roma roads remain present. This
is scoped material improvement, not accepted height/normal seams or final visual
parity. Full coast census, hydrology, lighting, crop transforms, source renderer,
all 35 anchor heights and monotonic origin restoration passed. Final log has no
script/shader/renderer errors; existing image-export warnings remain.

Dedicated material fixture **15 GPU checks passed**,
`native-material-transition-map-modes.log`: unchanged measured native interior,
edge response, live textures/political colors, natural-mode restoration,
width/hole rejection, disable/restore, height/mask isolation and frame invalidation.
Ground-stage lifecycle regression **29 GPU checks passed**,
`material-ground-stage-regression.log`, including replacement and rollback.
Irregular ownership/hole-edge transitions are explicitly unsupported and reject.
Performance of the added material evaluation remains unaccepted.

The final audit temporarily stalled while its window was minimized, awaiting
`frame_post_draw`; confirmed via window state. Restoring only that diagnostic
window without focus allowed capture and completion. Keep GPU audit windows
restored for current capture harness; do not interpret minimized elapsed time as
performance evidence. Earlier template-bound/failed harness runs below are
superseded by this final result. See [surface compatibility](SURFACE-COMPATIBILITY.md).
**Next concrete action:** quantify live legacy/native rendered height and normal
agreement along the ownership boundary, then complete native-interior political
relief shading and full pilot coverage. Contact, feature/save/streaming,
performance, full visual/publication gates remain open. No region live; normal
startup legacy; user saves and immutable terrain bundles untouched.

**30 November in progress: native/source material boundary transition.**
New `terrain_native_material_transition.gd` evaluates reviewed campaign material
response on native geometry within an explicit ownership-edge band and blends
to untouched native PBR inward. It extracts the source natural/political response
and reconstructs original geographic UVs; no legacy mesh is added and no terrain
height/ownership data are modified. Skin/compositor expose an inactive opt-in.
Currently restricted to solid rectangular ownership; holes reject explicitly.

Dedicated fixture **12 GPU checks passed**, exit 0,
`native-material-transition-clean.log`: edge changes, exactly unchanged measured
interior pixels, source texture identity/live updates, width rejection, hole
rejection, height/mask isolation, disable/restore and origin invalidation.
Restricted first run passed checks but had shader-cache write errors; clean
desktop/cache rerun has none. Full-startup actual run pending: session **48980**,
`.runtime/terrain3d/roma-native-material-campaign.log`, `--material-transition`
(128 m band). Next inspect final result and frozen with/without-transition images
before claiming actual boundary improvement. Normal/contact seam, complete
political relief parity, performance, full pilot/feature/save/streaming and live
publication gates remain open. No region live; user saves untouched.

Material transition follow-up: source inspection found the original base material
is a template, while resident Roma ground receives live camera distance/detail
uniforms. The actual audit now explicitly selects `legacy-ground/roma-local`,
checks that all ownership corners lie within that tile, and verifies its camera
distance before binding. Running session 48980 predates that source-selection
correction, so repeat with the corrected audit before accepting integration.
Ground-stage lifecycle regression **29 GPU checks passed** in
`material-ground-stage-regression.log`, including callback/manual/scheduled
replacement with the transition retained and active reconfiguration rejected.
Initial actual run exited 0 with **173 GPU checks passed**, but viewed capture
still has a bright edge band under template-distance material settings; this is
not accepted boundary parity. First live-source audit hit an audit-only invalid
dictionary access (`tile.bounds`) before material staging; its diagnostic
processes were stopped. Bounds now come from `world.tiles["roma-local"].bounds`,
with explicit fail-fast corner/distance checks before expensive native/coast
staging. Corrected run pending: `roma-native-material-live-source-v2.log`, session
**88692**. Inspect that result and frozen comparisons next. Latest retained
campaign JSON still belongs to the earlier 173-check template-bound run; do not
use it as proof of corrected source selection.

**30 November latest: Roma terrain road/ground paint restored in private native view.**
Full-startup combined campaign audit **169 GPU checks passed**, exit **0**,
`.runtime/terrain3d/roma-native-paint-campaign.log`. Actual source paint texture
and kilometre bounds are retained; frozen native comparison with paint disabled
and restored changes **161,731 pixels**, mean maximum-channel contribution
**0.0035547065**, with unchanged sampled native height and restored source binding.
Viewed `native.png` and `native-without-paint.png` in
`.runtime/terrain3d/campaign-audits/run-1796056252-19660-207851671`: the missing
Roma roads/paths are visibly restored across the patch. This is paint-contribution
verification, not full source/native pixel parity or terrain-contact acceptance.
Source renderer, full coast census, hydrology, lighting, crop transforms, all 35
anchor heights and monotonic origin restoration passed. No script/shader/renderer
errors in the final campaign log; existing image-export warnings remain.

Native-surface fixture **41 GPU checks passed**, `native-surface-roma-paint-v2.log`;
ground ownership/replacement/rollback regression **25 GPU checks passed**,
`paint-ground-stage-regression.log`. Source paint block is extracted unchanged
from reviewed legacy shader; native PBR base, geometry and terrain authority are
retained. The conspicuous rectangular material boundary remains unaccepted.
**Next concrete action:** inspect native/source base-material contributions at
the ownership edge and implement a coherent geographic material transition
without concealing height/contact disagreement; complete political relief shading
and full pilot coverage afterward. Contact, feature/save/streaming/performance/
visual/publication gates remain open. No region live; normal startup legacy;
user saves untouched.

**30 November in progress: restoring Roma source terrain paint.**
Identified missing markings as the existing `roma_landscape_mask` fragment
contribution, not missing road actors. Native surface skin now extracts the exact
reviewed source paint block and its foundation-photo/mask/rectangle uniforms,
applies it over generated native PBR before political tint, and retains original
kilometre sampling and crop/tilled/road/path channels. Source shader and terrain
height authority are unchanged. **41 GPU checks passed**, exit 0,
`native-surface-roma-paint-v2.log`: stripe alignment, unpainted preservation,
photograph modulation, moved bounds, all paint channels and live texture clearing.
First fixture run had a test image/texture size mismatch, corrected before v2;
restricted shader-cache writes required desktop/cache access for clean rerun.

Full-startup combined campaign audit running: session **38475**, log
`.runtime/terrain3d/roma-native-paint-campaign.log`. New frozen native comparison
temporarily clears only the private paint bounds, restores source uniforms and
retains `native-without-paint.png` beside source/native captures. Actual markings
and final integration are **pending inspection**, not yet accepted. Next inspect
result and images, record contribution/unchanged-height checks, then continue
material seams and political relief shading. No region live, normal startup
legacy, user saves untouched.

**30 November latest: campaign source lighting integration verified privately.**
Final full-startup run **165 GPU checks passed**, exit **0**, log
`.runtime/terrain3d/roma-native-lighting-final.log`. Explicit actual depth-opacity
assertion passed; original campaign sun/environment are staged independently in
metres. Full coastline **1,253 chunks / 2,757,887 instances / 220,630,960 bytes**,
four hydrology surfaces / 133,070 vertices, 14 ground roots, 1,066 native crop
transforms, all 35 anchor heights and monotonic origin restoration passed.
No native coast instance-buffer duplication. Native contacts/publication remain
unaccepted; this is resource/conversion integration, not final visual parity.

Final lighting fixture **18 checks passed**, with zero pixel error in both
paired GPU fog modes. Native-surface/controller fixture **33 GPU**, ground-stage
regression **25 GPU** and viewport regression **87 GPU** passed. Read
[surface/lighting evidence and limits](SURFACE-COMPATIBILITY.md).
Viewed both final images in
`.runtime/terrain3d/campaign-audits/run-1796055441-2236-198813247`: native patch
still has a conspicuous material rectangle and lacks source road/ground markings
visible inside Roma in the source image. Source includes UI/different viewport
size; these are qualitative findings, not pixel-exact campaign comparisons.
**Next concrete action:** identify and preserve the source terrain road/paint
contribution in native PBR without replacing native terrain authority; then
complete political relief shading, material/height/contact seam and full pilot
coverage gates. Earlier origin-restoration timeout remains undiagnosed, although
subsequent runs passed under the unchanged bound; timeout diagnostics retained.
Feature/save/streaming/performance/publication gates remain open. No live region,
normal startup legacy, user saves untouched.

**30 November resumed: surface integration and controller borders verified;
campaign lighting in progress.** Full-startup reproduction
`roma-native-surface-resume.log` exited **0**, **159 GPU checks passed**,
including origin restoration under the unchanged 90-second bound. Earlier
restoration timeout has **not reproduced or been diagnosed**; diagnostic output
is retained. Native surface fixture now **33 GPU checks passed** in
`native-surface-controller-borders.log`: nonuniform territory IDs, equal-color
different owners, same-owner suppression, disabled borders and live transfers.

New private `terrain_campaign_lighting.gd` and compositor `stage_lighting`
preserve campaign environment/sun settings, converting fog attenuation inversely
and fog/AO/shadow distances to metres. Reference environment/light are disabled
only in the staged view; source resources remain untouched. **12 headless
property/lifecycle checks passed** (`campaign-lighting-fixture.log`), not GPU
pixel parity. Actual combined GPU run is pending: session **74499**, log
`roma-native-lighting-campaign.log`. Next inspect its result and frozen image,
then address remaining political relief shading/material seams and full pilot
coverage/contact gates. No region live; normal startup legacy; no save writes.

Lighting follow-up: **18 checks passed** with GPU pairs for both fog modes and
zero measured pixel error (`campaign-lighting-paired-fog-final.log`); ground-stage
regression **25 GPU checks passed**. Depth fog opacity must remain dimensionless;
only exponential fog density scales inversely. Corrected this distinction after
launching session 74499, so that earlier campaign run cannot certify the final
fog conversion even if it passes. Repeat the actual audit with the corrected
bridge and explicit depth-opacity assertion before accepting integration.
Read [surface/lighting evidence and limits](SURFACE-COMPATIBILITY.md).

**30 November resumed: investigating actual origin-restoration timeout.**
The interrupted `roma-native-surface-campaign.log` finished **159 GPU checks,
one failure**: `Actual producers settle after origin restoration`. Native source
surface compatibility, full coastline and private contact/crop staging checks
passed, but the combined audit is **not passing**. Viewed its native capture:
Roma retains the conspicuous rectangular native material seam; visual acceptance
remains false. Added timeout producer/queue/process diagnostics to the actual
audit without relaxing its 90-second readiness bound. Reproduction running in
`roma-native-surface-resume.log`, session **10851**, with guard bundle, ground,
ocean, hydrology and full coast. Next inspect timeout diagnostics, fix the actual
cause, rerun and then complete nonuniform political border/lighting parity.
No region live; legacy startup and user saves retained.

**30 November in progress: native surface compatibility.** Frozen paired Ostia
audit completed **163 GPU checks**, zero failures (`ostia-coast-paired-campaign.log`).
Images in `.runtime/terrain3d/campaign-audits/run-1796052774-20892-214381788`
show the polygonal coast and blue river ribbon in both original and native
renderers; source image includes UI/different viewport size, so this is visual
baseline attribution, not pixel-exact image acceptance.

New `terrain_native_surface_skin.gd` keeps generated Terrain3D PBR and adds
fingerprinted source water/lake/fixed-coast/near authored-ground exclusions and
the original political helpers at the configured replacement blend. Native
compositor opt-in is bounded to Tiber ownership corners and rebinds the same
complementary ground mask. Shared terrain builder can now omit legacy regional
overlay ownership clips; its existing default behavior is preserved. Source
material/frame/shader invalidation, dynamic local samplers and global palettes
remain checked. Native material/height/contact policy is not accepted by this.

Actual generated Terrain3D fixture **28 GPU checks passed** in
`native-surface-signed-coast.log`: regional/strategic water, signed floating-point
coast/refined-strip distance, lake bed, authored exclusions, map mode restoration
and live faction palette changes. Integrated ground stage **25 GPU checks passed**
(`ground-stage-surface-skin.log`), including manual/scheduled replacement/rollback.
Full-startup actual Roma combined run is pending: session **92778**, log
`roma-native-surface-campaign.log`. Next inspect that result/images, complete
political border/lighting parity as needed, then advance full pilot coverage
against the shared source authority. All live/publication/contact/streaming/save/
performance/visual gates remain open; no save writes or live regions.

**30 November latest: full coastline and visible Ostia resources verified.**
Full-startup Roma coast run **141 GPU checks passed**, all **1,253 chunks /
2,757,887 source instances / 220,630,960 bytes** verified in the dedicated layer,
without duplicate native instance-buffer uploads. Largest captured chunk
4,673,600 bytes (not a peak-memory measurement). Visible shoreline route near
Ostia **157 GPU checks passed**, additionally retaining **2 refined beach/surf
surfaces / 235,440 source vertices** and non-null initialized ocean coast inputs.
Read [COAST-STAGING.md](COAST-STAGING.md) for exact scope and logs.
The Ostia image remains legacy ground rendered in metres outside the inland Roma
guard; it is not an accepted native Ostia terrain region. Viewed capture shows
polygonal coast and a conspicuous river ribbon; visual acceptance remains false.

Paired sand/rock/surf/encoded shader fixture now **26 GPU checks passed** after
explicit world-normal normalization. General actor conversion rejects encoded
coast data; dedicated lifecycle fixture **15 GPU checks passed**. New actual audit
enhancement freezes one source process frame, reconciles actor visibility/poses,
mirrors exact source camera and saves both source/native images to a new immutable
run directory. Run `.runtime/terrain3d/ostia-coast-paired-campaign.log`, session
39682 pending. Inspect before claiming that enhanced audit passed. Next compare
its images, then implement native terrain water/lake/ground exclusions and
political-map behavior before expanding the pilot. All contact/feature/save/
streaming/performance/visual/publication gates remain open; source renderer and
user saves are retained. No region live, normal startup legacy.

**30 November in progress: full-startup static coastline staging.**
New `terrain_campaign_coast_stage.gd` verifies one bounded source chunk at a time
using retained-RID worker readback and byte comparison against its immutable file.
Native nodes share the original encoded MultiMesh assets, use identity transforms,
private reviewed materials and converted culling bounds. No duplicate native
instance upload. Descriptor/file/frame/layout invalidation, source clock/visibility
and cancellation/teardown passed **15 GPU checks** in a disposable one-chunk fixture
(`coast-stage-immutable.log`, `m0c-coast-stage.json`). Compositor now stages,
advances, synchronizes and discards this dedicated layer separately from actors;
readiness requires a complete coast stage and correct authority frame.

Actual `--include-coast` audit explicitly requests normal startup preparation.
Running log `.runtime/terrain3d/full-startup-coast-campaign.log`, session 90642.
Source full startup has initialized **1,253 chunks / 2,757,887 instances**,
**220,630,960 instance bytes / 240,995,936 texture bytes**, preparation **5,137 ms**.
Source loading cover revealed at **47,157 ms**. Do not count these as native
staging completion: the dedicated native verification run remains pending.
Next inspect the actual result, verify non-null source coastal bindings, then
exercise visible shoreline rendering (Roma guard remains inland and not an
accepted coastal region). Full pilot/contact/features/save/streaming/performance/
seam/visual gates remain open; original renderer retained and user saves untouched.

**30 November in progress: encoded coastline shader conversion verified.**
Shared fixed-coast construction extracted unchanged from committed legacy code
into `coast_baseline.gd.decorate_beach`. Reviewed local beach/surf and fixed
encoded-instance shaders now preserve original kilometre sampling. Fixed coast
must use a dedicated identity-transform node, source immutable MultiMesh, native
culling bounds and decoded-position conversion (with float-origin residual).
The general spatial actor bridge explicitly rejects encoded coast materials.
Paired fixture **20 GPU checks passed**, six images/two clocks, log
`.runtime/terrain3d/coast-shader-identity.log`. Mean colour errors under 0.000052;
one beach silhouette pixel has high error, and encoded coast max channel error
0.07059. This is scoped shader/position preservation, not visual acceptance.
Reviewed-shader viewport regression **87 GPU checks passed**.

Important scope finding: prior origin audits instantiate `world.tscn` directly,
so they do not request campaign_boot's full startup preparation. Their original
fixed-coast texture bindings may be null; equality proves binding preservation,
not initialized coastline parity. Full startup/normal campaign-route gate remains
open. Before actual dedicated-coast integration, request full startup (or explicitly
prepare the original coast catalog/baseline), and require non-null initialized
source texture/batch proofs. Next implement bounded static coast staging for all
1,253 source chunks / 2,757,887 instances without copying their 220,630,960-byte
instance assets into the general actor bridge. All publication/visual/full-pilot
gates remain open; no live region or save writes.

**30 November latest: actual campaign inland hydrology stage passed.**
Combined ground/ocean/hydrology/crop run **136 GPU checks passed**, exit 0,
`.runtime/terrain3d/hydrology-ground-ocean-campaign-v2.log`. Native private stage
now includes **417 actors / 33,045 instances**, four independent lake/river
surfaces with **133,070 byte-exact source vertices/topology**, including strategic
world/regional rivers and near ribbons. Ground (14 roots), original ocean/FFT,
1,066 native crop transforms, source anchor heights, retained original renderer
and origin restoration passed. No script/shader/renderer errors; only existing
image-export warnings. This proves staging/resource preservation, not accepted
water elevation/contact, shoreline/harbor visuals or production water streaming.
Inland exclusion builders exactly match committed legacy construction after
variable/return extraction. Paired inland **69 GPU**, viewport **85 GPU**,
immediate geometry **13 GPU**, array capture **28 GPU**, ground lifecycle/preview
isolation **22 GPU** checks passed.

Next coastline obstacle: baseline contains **2,757,887** instances, beyond the
general actor bridge's 65,536-instance diagnostic budget. Its matrices encode
shoreline data, not ordinary spatial transforms. Do not increase that budget or
naively transform these matrices. Preserve the immutable source instance assets
through a dedicated reviewed coast layer with correct shader decoding and bounded
staging; then verify real coastline integration. Full pilot, contact/features,
save/streaming/performance/seams/visual gates remain open. No live regions,
normal startup legacy and user saves/guard archives untouched.

**30 November in progress: inland-water shading and actual hydrology staging.**
Added reviewed kilometre/metre inland shader adaptation while retaining original
FFT history/flow/clock units. Existing African and Hispania historical reservoir
exclusions moved into shared pure `terrain_inland_water_shader.gd` functions used
by legacy setup and exact derived-source review. Source/include fingerprints
updated after that extraction; no masks/geometry/history policies replaced.
Paired fixture **69 GPU checks passed** across four source variants, natural and
political views, two clocks and visible/excluded masks. Maximum channel error
approximately **1/255**, maximum mean **0.000030502**. Reviewed-shader viewport
regression **85 GPU checks passed**. Logs `inland-water-paired.log`,
`inland-review-viewport.log`; evidence `m0c-inland-water.json`.

World now retains the original lake mesh identity and exposes a read-only
`native_campaign_hydrology_sources` census for diagnostic staging; production
actor/owner acceptance remains unchanged. Actual combined audit includes lakes,
strategic world/regional rivers and settled local ribbons, checking independent
native copies and byte-exact packed geometry/topology. Run
`.runtime/terrain3d/hydrology-ground-ocean-campaign-v2.log`, session 23483 pending.
First launch hit an audit variable-name parse error before campaign startup;
corrected before v2. Do not claim actual hydrology parity until inspection.
Next inspect v2, preserve remaining coast/far overlays and continue pilot gates.
No region live, normal startup legacy, user saves/immutable guard archive intact.

**30 November latest: reusable actual ground stage passed; water geometry support added.**
Actual combined audit v4 **127 GPU checks passed**, exit 0, log
`.runtime/terrain3d/ground-ocean-guard-campaign-v4.log`, using reusable compositor
ground staging: **413 actors / 33,045 instances**, 14 ground roots, original
ocean/history/coastal bindings and 1,066 exact native crop transforms. No script,
shader, renderer or timestamp-capacity errors. Counts differ from v3 because
inline material patching checks were replaced by shared implementation checks.
Dedicated ground lifecycle fixture **20 GPU** and stock viewport **84 GPU** passed.
The captured material rectangle remains visually unaccepted; contacts/region
eligibility remain false and original renderer stays active in the real audit.

Next water obstacle: existing lake/river geometry uses ImmediateMesh. Added exact
independent ArrayMesh reconstruction for synchronous diagnostics and retained-RID
worker capture for scheduled jobs. **13 GPU checks passed**, preserving mixed
triangle/strip topology, attributes/materials, copy isolation and changed-source
rejection; ArrayMesh regression **28 GPU checks passed**. ImmediateMesh clearing
does not reliably signal Resource.changed; added cheap explicit surface-count
freshness checks. Logs `immediate-water-mesh-final.log`,
`immediate-array-regression.log`; evidence `m0c-immediate-mesh.json`.
Next adapt/review original inland-water world-coordinate shader and its historical
reservoir exclusions, then stage actual lakes/rivers. Coast/far overlays, full
pilot, contact/feature/save/streaming/performance and visual acceptance remain
open. No region live; normal startup legacy; user saves and immutable guard inputs
untouched. Backup completed previously at remote main `fc2c0f50`; new migration
work after that commit is currently local.

**30 November resumed: ocean timing fixed; reusable ground ownership integrated.**
User reauthorized migration after the eight-commit backup. Combined actual
ground/ocean/crop audit v3 **141 GPU checks passed**, exit 0, log
`.runtime/terrain3d/ground-ocean-guard-campaign-v3.log`. Reconciles existing staged
shader animation after awaited ground rendering; source time/patch comparisons
now match. Profiler timestamp capacity increased from 256 to 1024; final v3 log
has no script/shader/renderer/timestamp errors. Private stage: **413 actors /
33,045 instances**, 14 unique ground roots, 1,066 native crop transforms; no
region publication or user-save writes. Existing image-export warnings remain.
Viewed the captured Roma image: native rectangle has an obvious material edge;
visual seams/contact parity are explicitly unaccepted.

New `terrain_campaign_ground_stage.gd` and compositor `stage_ground_ownership`
retain one complementary mask through callback/manual/scheduled actor rebuilds,
validate complete named ground roots and their original global-kilometre frame,
and reject missing/moved ground while retaining the prior renderer. Dedicated
fixture **20 GPU checks passed**, log `ground-stage-compositor-frame.log`.
The actual campaign audit now calls this reusable implementation; v4 is running
under `.runtime/terrain3d/ground-ocean-guard-campaign-v4.log`, session 36961.
Do not relabel v3's inline diagnostic as proof of v4 until inspected. Next verify
v4, preserve remaining regional/water/coast/river overlays and develop full pilot
coverage/contact/feature/save/streaming/performance/visual acceptance. Normal
startup legacy, no region live, immutable guard archive untouched.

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

## Archived foundation next actions (superseded by Active objective above)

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
