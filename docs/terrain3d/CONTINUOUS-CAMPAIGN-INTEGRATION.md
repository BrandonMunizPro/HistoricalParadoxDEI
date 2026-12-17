# Continuous campaign integration — 14 December 2026

The destination is one native continuous campaign map. The original supplies
reference geography, navigation/state, UI, identities, building state and saves.
Since 15 December the continuous boot selects a native visual owner with one
campaign viewport/camera and no old-renderer fallback. See
[NATIVE-VISUAL-OWNER.md](NATIVE-VISUAL-OWNER.md): 118 ownership/mode/travel and 14
actual-launch checks pass. Shared fine streaming/contact migration remains open.
The hybrid renderer/fallback descriptions and evidence below are historical,
superseded by this correction. Separate viewer completion is not integration.

Camera-motion follow-up: see [CONTINUOUS-CAMPAIGN-MOTION.md](CONTINUOUS-CAMPAIGN-MOTION.md).
Bounded scenery alignment: see [CONTINUOUS-SCENERY-ALIGNMENT.md](CONTINUOUS-SCENERY-ALIGNMENT.md)
for source CPU uploads, complete batch publication and retained vegetation during
new-cell grounding. Exact GPU 9,772, live motion 25 and live core route 70 checks
pass. Cold setup and remaining large frame spikes still need work.
Prepared tree loading follow-up: see [CONTINUOUS-PREPARED-TREES.md](CONTINUOUS-PREPARED-TREES.md)
for unchanged source geometry preparation, bounded model creation, clean background
load cleanup, 795 source checks, 22 motion checks and 70 live route checks.
Local panning no longer replaces ready vegetation with the bare base during
scenery loading; original duplicate drawing/jobs are suppressed with restoration,
and full tree meshes use a bounded screen-size detail policy. Motion 21, full
startup/settings/window 19 and live core route 70 checks pass. Regional loading
and native GPU/cell hitches remain; this is not a full migration cutover.

14 December user clarification: prioritize connecting the whole map using the
plugin regions before cleaning up individual regions. Preserve the accepted visual
direction; do regional corrections after continuous coverage is established, as
with the original map. The current conditional regional presentation bridge is
an intermediate implementation, not the requested unified plugin landscape.
This priority clarification adds no new runtime verification or completed coverage.

## Whole-map substrate follow-up

**Verified coverage stage, migration still in progress.** Full live RTX/D3D12
campaign sweep passes **288 checks** over all 23 prepared landscapes, retaining
the original UI/camera/building model and unchanged campaign publication. Evidence:
`evidence/terrain3d/continuous-campaign/2026-12-14T16-54-46/`; log candidate 10.
Full startup, detailed Pellaro, F11/Escape, Settings terrain/political roundtrip,
research/static-water fallback and cooperative close with running terrain pass
**19 checks** at `evidence/terrain3d/continuous-boot/2026-12-14T17-21-43/`.
Latest catalog/island-mainland ownership checks pass 46; direct RTX substrate
passes 1,367. Runtime/evidence bindings are in
`evidence/terrain3d/continuous-coverage-v1/receipt.json`.

The receipt verifies 8,087 input files and three validation reports. Captures are
retained separately in their report directories. Native gameplay publication
remains disabled; this fingerprint snapshot is a visual-stage record.

Launch `./godot-prototype/run.ps1 -View continuous` from the repository root.
This starts original Pellaro using RTX/D3D12 and geographic terrain mode; Settings
offers one Terrain/Political control. Individual diagnostic region buttons are
hidden in this branch. Original research and static-water controls keep their
renderer fallback. An original island-mask check prevents fresh Pellaro starts
from choosing Sicily's island-only parent in the overlapping envelopes.

The following describes the substrate; its coverage verification is not shared
fine-terrain or gameplay certification. Existing detailed scenes still own their
separate private grounds. Regional transitions take 6.102–23.985 s in candidate
10; main-thread base publication remains 327–537 ms in the RTX direct test.
Those stalls and shared fine ownership remain the next implementation work.

`campaign_continuous_base.gd` adds continuous geographic rendering beneath the
accepted detailed regional presentations. It uses a single private surface
authority, the original projection in metres and a rebased native 100 m grid.
Twenty-five original source sections feed both the distant overview and bounded
close windows. Each close window contains four 256-node Terrain3D regions.
Source arithmetic stays double precision until local render vectors are formed.
Terrain3D remains at its identity transform; its installed ground-spacing limit
is 100 m. A sparse 6.4 km overview supplies distant coverage, not local detail.

Close-window generation runs on one cooperative worker. The old view stays
available during preparation. A prepared window, its origin, camera frame and
overview ownership move together through the private authority's frame
transaction. Its perimeter blends to the actual overview triangle heights.
Sampled edge checks are not a complete fine-coast or arbitrary-frustum seam proof.
Original approved labels retain their source IDs; all 581 identity/coordinate/
approval records are bound in the substrate manifest, without promotion.

The read-only detail catalog connects 23 prepared landscape routes in total,
including the original three. Each scene keeps its original hash validation.
Changed/missing detail can use the continuous substrate. The detailed scenes
still have separate private terrain authorities: their ownership and actor
contacts have NOT been merged into the substrate's authority. This is a coverage
stage, not completion of shared fine terrain or campaign migration.

The campaign controller uses the base in geographic areas without ready detail,
and for geographic strategic zoom. Original political views, management and
functional-building proximity retain their current renderer. The building guard
now applies only within its former 120 km detail range; allowing that proximity
radius to grow at strategic zoom incorrectly forced the entire map back to the
original renderer, discovered by the first integrated follow-up regression.

The familiar launcher accepts `run.ps1 -View pellaro -Continuous` (or another
existing view name). `-View continuous` also selects the additive campaign boot.
Default activation and the normal original launch remain gated by gameplay and
feature evidence. Full boot/window and Settings roundtrip pass the 19-check
follow-up above. OS close delivery, minimization and in-process reopen remain.

### Earlier verification history

Source/census proof passes 1,319 checks. Corrected direct GPU substrate proof
passes 1,367 checks, exit 0, on Intel UHD Graphics, retained at
`evidence/terrain3d/continuous-base/2026-12-14T16-26-53/`. It covers native travel
through Sicily/Strait/Calabria/central Italy/Spain, camera rebasing, four-region
allocation, sampled overview/native edges, actual overview land pixels, original
approved-label census and cooperative pending cancellation. Workers take
3,875–6,874 ms in this run; native publication takes 443–610 ms on the main thread.
The latter exceeds an interactive streaming budget and is not hidden as solved.
The Vulkan renderer currently exposes only Intel; explicit index 1 falls back to
Intel despite Windows reporting an installed RTX 3060. That invocation is an Intel
result; the later isolated RTX/Direct3D result is recorded above. A process-only
NVIDIA Vulkan-manifest probe followed the
[Khronos loader driver-selection documentation](https://github.com/KhronosGroup/Vulkan-Loader/blob/main/docs/LoaderDriverInterface.md);
it failed Vulkan initialization and Godot selected Direct3D 12. System driver
settings were not changed.

Retain the earlier candidates: the first direct run passed arithmetic tests but
screenshot inspection rejected invisible upper overview faces; culling was fixed.
The second direct run passes 1,334 checks and visible-land tests. Integrated
candidate 7 passes 67 of 68 assertions and catches the strategic building guard.
It is not accepted. Candidate 8 later timed out and was stopped; candidate 9 also
timed out during overlapping test processes. Isolated live candidate 10 passes
all 288 checks and is the accepted coverage sweep. Boot candidate 3 caught a
Settings-heading hook mismatch; candidate 4 fixes it and passes all 19 checks.

## First integration stage (historical baseline)

`Open-Continuous-Campaign.cmd` starts the actual original campaign through an
additive boot scene and attaches `campaign_continuous_terrain.gd`. The default
launcher and sealed native input scripts/datasets remain unchanged.

Sicily, southern Italy and central Italy are selected automatically by geographic
camera focus. Current ownership persists in overlaps. One native landscape is
retained in a private SubViewport below the original campaign UI in the same OS
window. The existing camera bridge converts the original camera to local metres.
Private navigation/UI and standalone title/close ownership are disabled. Separate
regional launch buttons are hidden in this branch's menus; diagnostics retain them.

Native loaders retain their hash checks. Unavailable/changed data retain original
rendering. Producer shutdown drains before terrain release. The source FFT is
suspended during native presentation and restored on fallback; original water
assets/bookmarks remain unchanged. There is no new simulation or save model.

Original rendering remains for strategic zoom, uncovered geography, management,
political views, inspection and proximity to functional building-system sites.
No native provider is published to the campaign's gameplay surface authority.

## Verification commands and initial baseline limits

Run `tools/campaign-continuous-validate.gd` with desktop/GPU Godot and
`-- --building-test-no-save --live-simulation --all-regions`. Timestamped evidence is retained under
`evidence/terrain3d/continuous-campaign/`. `--routing-only` now passes six headless
routing checks. The GPU harness uses the actual original campaign/UI/model with
controlled camera destinations. Without `--live-simulation`, source processing
and FFT are paused; the final accepted run uses live processing and animated
water. It checks route/revisit, camera projection, window ownership/resize,
fallback and shutdown. This cannot certify gameplay/contact or continuous seams.

Initial attempts remain retained: first failed on startup-cover gating with a
paused world; second exposed stale destination checks and FFT profiling overflow
and was stopped; third failed in southern Italy after a separate diagnostic window
opened. Input isolation and menu adaptation were added for the next run. Those
failed candidates do not certify the full route.

The live candidate 5 passed 65 assertions but logged an original coast-cache
restoration error. Working/cached mesh arrays shared ownership, so clearing a
working patch emptied its cached meshes. The additive cache guard detaches that
ownership before source updates and rejects incomplete entries without changing
sealed source scripts. Six focused ownership checks pass. The final live rerun
passes **66 checks**, exit 0, with zero script/shader/renderer errors in its log.
Actual cached/working ownership detaches twice. Evidence is
`evidence/terrain3d/continuous-campaign/2026-12-14T13-30-42/validation.json`;
log is `.runtime/terrain3d/continuous-campaign-validation-6.log` at repository root.
Native initialization takes 5.7–8.6 seconds in this run. Actual inland Calabria,
Pellaro and Sicily captures show native scenery beneath the original campaign UI.
The controlled test does not exercise full launcher startup, integrated OS
fullscreen, or close during loading. Boot/window-control scripts parse; those
specific application-level checks remain next. Existing image-export warnings remain.

Automatic scene selection is not seamless terrain ownership. Screen-ray probes
on sea/6 km relief planes guard finite parent bounds only. Regional datasets can
omit neighboring land/records; whole-frame source coverage and overlapping coast
parity still need proof. Native heights can differ from original picking/contact
surfaces. Local scenery snapshots are not live building displays. Synchronous
initialization stalls and duplicate rendering costs remain. No area is campaign-live.

## Next work

1. Verify full live boot, F11/Escape and OS close during loading. Extend lifecycle
   checks to cancellation, minimization and reopen; retain the accepted live route.
2. Establish shared ground ownership across Sicily/Strait/southern Italy, with
   neighboring land/identities preserved through travel and zoom. Preload bounded
   destinations and remove synchronous loading stalls.
3. Transfer actual campaign actors, building contacts, picking and water queries
   onto one certified authority/revision. Meet publication/rollback gates before
   default activation; preserve menus and save behavior.
4. Connect other prepared landscapes through that verified path, then fill missing
   geography in the continuous map. Roman art redesign remains deferred.
