# Actor staging readback profile and batching

20 November 2026. M0C.3e component optimization. Campaign cutover, source-owner
notification coverage and performance acceptance remain open.

## Measured cause and change

Optional operation profiling now separates actor watching, resource cloning,
geometry properties, attachment/transform and source stamps. Validation records
per-kind timing. In the first instrumented Roma run, watching resources spent
3.900 seconds and fresh instance-buffer validation spent 3.963 seconds. Actor
validation itself took about 11 ms total. Repeated renderer readbacks dominated
the cooperative work; label/pose copying was comparatively inexpensive.

`terrain_multimesh_readback.gd` captures up to eight MultiMesh RIDs per request
through `RenderingServer.call_on_render_thread()`. It accesses only RenderingServer
RIDs on that callback, retains source resources until completion, and protects
completion/cancellation/results with a mutex. Polling does not wait for unfinished
work. Cancelled requests never publish late results. Callback time is reported
separately; render-thread work is not treated as free main-thread performance.
The threading boundary follows the official
[RenderingServer documentation](https://docs.godotengine.org/en/stable/classes/class_renderingserver.html#class-renderingserver-method-call-on-render-thread).

Actor jobs discover unique source buffers in bounded pages, capture them in
batches before cloning, and capture them again for fresh validation. Cloning
reuses the first captured input instead of reading the source buffer a second
time. Captured stride/count mismatches reject the candidate before a renderer
upload. Revision and frame guards still span all asynchronous stages; full
production source-owner edit notifications are still required.

Shader material cloning now creates a material from the reviewed shader and
cached stored-property layout, preserving parameter values, textures, priority,
name and local-to-scene setting. This avoids repeated resource-duplication
reflection. Source assets, shaders, meshes and building chains are unchanged.

The new readback module is included in migration evidence fingerprints. The
existing public manifest registry still rejects the actual planned pilot.

## Final diagnostic run

Same Roma census: **396 actors / 33,010 instances**, with 352 unique MultiMeshes
and 1,218 validation items. The source world's update loop is frozen for this
isolated test; it is not a concurrent campaign streaming test.

| Measurement | Before batching, instrumented run | Final run |
|---|---:|---:|
| Staging wall time | 10.832 s | 5.286 s |
| Cooperative work calls | 804 | 389 |
| Calls exceeding requested 2 ms | 687 | 130 |
| Resource-watch work | 3,899.549 ms | 8.704 ms |
| Buffer-validation work | 3,962.689 ms | 2.608 ms |

The final run additionally records **88 readback batches**, **1,076.299 ms total
renderer-callback time**, and **14.338 ms worst callback**. Worst build call was
**38.566 ms**, worst validation call **14.134 ms**, worst retirement **1.575 ms**.
Thirty animation-material updates took **0.806 ms** through the separate path.
These are single diagnostic runs, not controlled frame-time acceptance tests.
Peak clone/upload stalls are still too large; the 2 ms target is **not passed**.

Retained final evidence: `godot-prototype/evidence/terrain3d/campaign-actor-audit.json`.
It includes operation profiles, renderer callback times and runtime source hashes.
Earlier profile measurements are recorded from the first instrumented run's
console output; the audit's canonical JSON contains the latest run.

## Verification and continuation

- `terrain-readback-validate.gd`: **20 GPU checks passed**, including exact
  transform/color/custom-data fidelity, empty buffers, source lifetime,
  cancellation, layout mismatch, fresh validation of in-place edits and revision
  changes while a read is in flight.
- Incremental actor regression: **44 GPU checks passed**, adding material
  priority/name, vector/boolean parameter and texture-identity preservation.
- Native viewport regression: **73 GPU checks passed**, including automatic
  updates, original UI input and rollback.
- Scheduler regression: **37 GPU checks passed**; existing full campaign UI
  regression **83 passed**, retaining 35 sites and 687 research entries.
- Manifest gates: **48 checks passed**; actual pilot remains valid and ineligible.

Next profile the remaining clone-resource and geometry-property spikes and avoid
unnecessary geometry/renderer allocation. Regional scenery already owns CPU
instance buffers at upload (`regional_scenery.gd`); connecting those buffers to
versioned owner records may remove more readback work once every mutation path
advances its revision. Do not trust unversioned metadata as a freshness proof.
Also measure final root attachment, full driver ticks and live notification
coverage before approving performance or enabling any actual region.

## Later 20 November: versioned CPU upload records

`terrain_instance_source.gd` now retains a copied upload on its exact source
MultiMesh, with a weak source binding, layout signature and increasing record
revision. The record's lifetime follows the source resource; snapshots do not
keep the source alive. Plain metadata and copied records bound to another
resource are rejected. Wrong-sized or nonfinite uploads cannot replace a valid
record. Both input and returned buffer arrays are copied to protect retained data.

Regional scenery publishes through this helper where it previously assigned
`mm.buffer`. Actor jobs use these records for construction and invalidate pending
work if a record is replaced or released, including immediately before handoff.
They still read **every source buffer freshly from the renderer for validation**.
An unregistered direct instance edit therefore cannot masquerade as a valid CPU
record. CPU ownership records are useful inputs, not renderer freshness proofs.
Other unowned sources continue using the asynchronous readback fallback.

The new source module, regional scenery implementation and CPU buffer packer are
included in migration evidence fingerprints. This is partial owner integration;
global pose/hierarchy/material notifications and all other owners remain open.

Final isolated Roma run: **332 CPU-owned buffers**, readback batches **88 -> 47**,
renderer callback work **1,076.299 -> 473.445 ms**, staging wall time
**5.286 -> 4.607 seconds**. The census remains **396 actors / 33,010 instances**,
and full source freshness passed. There were **348 work calls / 87 overruns**;
worst build **31.647 ms**, validation **12.885 ms**, renderer callback **12.795 ms**,
retirement **1.741 ms**. Thirty shader-material updates took **0.800 ms**. These are
single frozen-source diagnostics, and the **2 ms target remains unpassed**.

Verification: `terrain-instance-source-validate.gd` **23 GPU checks passed**,
including immutable data, exact renderer equivalence, source identity/layout,
revision changes, ready-candidate rejection, weak lifetime and unregistered edits.
Terrain placement regression **36**, native viewport **73**, renderer readback
regression **20**, manifest gates **48**, full existing UI **83** passed. Evidence:
`godot-prototype/evidence/terrain3d/m0c-instance-source.json` and the canonical
`campaign-actor-audit.json`. Source shaders, building chains and user saves were
not redesigned or migrated by this substep.

## 23 November: M0C.3g allocation and attachment breakdown

Optional actor profiles now split mesh duplication, MultiMesh allocation and
buffer upload. Optional scheduler profiling wraps the complete tick, including
early returns, and separately measures the adoption callback. Its snapshot copies
timing records. The isolated Roma audit measures hidden-root tree attachment and
detachment before retirement; this is not a native compositor publication.

Roma GPU audit exited 0 with a current source snapshot, 396 actors and 33,010
instances. Mesh duplication: 45 calls, 482.789 ms total, 12.189 ms maximum.
MultiMesh allocation: 352 calls, 8.663 ms total, 1.502 ms maximum. Buffer upload:
352 calls, 2.755 ms total, 0.047 ms maximum. These timings measure CPU call duration,
not eventual GPU completion; nested profiles must not be added together.
The breakdown identifies mesh duplication as a substantial synchronous cost;
it does not isolate duplication's internal engine operations.

Hidden-root attachment took 3.047 ms, detachment 0.435 ms. Staging took 4.701 s
across 349 calls / 88 overruns; worst build 34.414 ms, validation 12.730 ms,
renderer callback 12.642 ms, retirement 1.305 ms. Fresh renderer validation remains
enabled. No performance improvement or 2 ms budget acceptance is claimed.

Scheduler GPU fixture: **39 checks passed**, including profiling call counts and
publication inclusion in complete ticks. Three publications; 524 measured ticks;
maximum tick 0.623 ms and publication 0.099 ms. This small synthetic fixture is
not full campaign driver evidence. Manifest gates: **48 passed** headless, pilot
valid/ineligible; a certificate-store environment error appeared, suite exit 0.
GPU logs have no script/shader/renderer errors; existing image export warnings
remain. Retained JSON: `campaign-actor-audit.json`, `m0c-actor-jobs.json`,
`m0b-migration-gates.json` under the normal terrain3d evidence directory.
Logs: `.runtime/terrain3d/m0c-allocation-audit.log`,
`m0c-profile-scheduler.log`, `m0c-profile-gates.log`.

Next reduce mesh duplication through versioned owner geometry inputs or safe
immutable geometry reuse, retaining shader/material adaptation and source mutation
rejection. Profile remaining material-property stalls separately. Full campaign
adoption, authoritative owner notifications, streaming and cutover remain open.

## Later 23 November: M0C.3h asynchronous ArrayMesh surface capture

The RID-only readback helper now accepts ArrayMesh as well as MultiMesh. Discovery
watches each unique mesh before capture; Resource.changed invalidates the job
during capture and before handoff. Captured packed surfaces replace the synchronous
surface getter during ArrayMesh reconstruction; other stored properties, surface
names and adapted materials are retained. Direct/synchronous actor preparation and
scripted meshes retain the duplication fallback. Candidates own separate meshes;
source mesh edits do not mutate already captured geometry. Fresh MultiMesh renderer
validation is unchanged. Direct renderer mesh mutations without resource signals
still require the caller's authoritative revision; no complete owner wiring is
claimed.

This relies on the installed Godot 4.7.2 ArrayMesh `_surfaces` storage contract.
RenderingServer LOD dictionaries are converted to alternating distance/index-data
entries; blend-shape data and 2D flags are preserved. Revalidate this path on engine
upgrades. Engine implementation reference:
[ArrayMesh serialization](https://github.com/godotengine/godot/blob/master/scene/resources/mesh.cpp).
Only renderer RIDs/counts cross the callback boundary, with retained resource
lifetimes and mutex-protected polling/cancellation. No scene or Resource property
access occurs on the render thread.

Final GPU mesh fixture **23 passed**: exact vertex/index/normal/UV/color data, LODs,
dormant blend arrays/declarations through MultiMesh, surface names, material
adaptation, independent resource/RID ownership, change rejection during capture
and after validation, recovery and cancellation. Animated MeshInstance blend
shapes remain explicitly unsupported. Initial development failures exposed LOD
serialization mismatch and a fixture using that unsupported animation path;
corrected final run exited 0 with a clean log.

GPU regressions: readback **20**, scheduler **39**, actor updates **44**, viewport
**73**. Manifest gates **48** passed headless, real pilot valid/ineligible;
certificate-store environment error appeared, suite exit 0. GPU logs have no
script/shader/renderer errors; existing source-image export warnings remain.

Final isolated Roma: **396 actors / 33,010 instances**, 332 CPU-owned instance
buffers, source freshness passed. Comparing single runs with M0C.3g:

| Measurement | M0C.3g | M0C.3h final |
|---|---:|---:|
| 45 mesh clones, main-thread total | 482.789 ms | 4.336 ms |
| Worst mesh clone | 12.189 ms | 0.298 ms |
| Staging wall time | 4.701 s | 4.010 s |
| Work calls / overruns | 349 / 88 | 319 / 56 |
| Worst build / validation | 34.414 / 12.730 ms | 20.631 / 12.323 ms |
| Hidden attachment / detachment | 3.047 / 0.435 ms | 2.855 / 0.429 ms |
| Renderer callback total / worst | 478.945 / 12.642 ms | 568.130 / 12.828 ms |

The final run uses 53 capture/validation batches versus 47. Mesh readback work
moves to the renderer; it is not free. The `mesh_duplicate` profile category now
includes reconstruction. These diagnostics do not establish controlled frame-time
improvement or performance acceptance. Worst retirement was 1.646 ms; animation
and incremental properties passed. The **2 ms target remains unpassed**.

Evidence: `godot-prototype/evidence/terrain3d/m0c-mesh-capture.json`, canonical
`campaign-actor-audit.json` and the existing regression JSON files. Final logs:
`.runtime/terrain3d/m0c-mesh-capture.log`, `m0c-allocation-audit.log`,
`mesh-terrain-*-validate.log`, `m0c-mesh-gates.log`.

Next split material adaptation/state reflection costs within clone-resource and
geometry-property spikes (19.522 and 16.792 ms worst). Full campaign attachment/
publication and driver tick measurements, owner revisions, streaming and native
cutover remain open. No source art or saves were changed by this substep.

## 25 November: worker-dispatched render readback

Actor jobs now report capture request/poll/merge costs separately. A profiling
Roma run found request dispatch at **13.070 ms** standalone / **12.041 ms** in the
driver, versus at most **97 us** polling and **66 us** merging. The dispatch call
itself could wait for renderer work on the main thread.

Readback now submits dispatch through WorkerThreadPool using only retained
resource RIDs and surface counts. Main-thread resource capture stays unchanged.
A deferred reaper waits only for completed tasks, including cancelled requests
whose original callers stop polling. The existing fresh second renderer capture,
buffer comparisons and source revision guards remain in place.

GPU readback **20**, mesh fidelity **28**, scheduler **43** checks passed. Fresh
actual Roma audit passed with **397 actors / 33,045 instances** current. Worst
dispatch request fell to **58 us** standalone / **47 us** driver. Driver actor-job
build peaked at **1.934 ms**, validation **0.274 ms**. Full tick still peaked at
**10.475 ms**, publication **0.613 ms**. Standalone staging **4.130857 s**, full
driver **18.033974 s / 1,325 calls**: latency increased in this single diagnostic
run. Renderer work still costs time; this moves waiting and does not prove live
frame performance. The **2 ms target remains unpassed**.

The subsequent verified correction includes freshness scanning in the actor step
budget and avoids the driver's redundant pre-step scan. Stale jobs retry newer
revisions; stable construction failures retain blocking. Expanded readback **22**,
scheduler **43**, viewport **74** GPU checks passed. Final actual Roma audit exited
0, current **397 actors / 33,045 instances**: full driver **633 calls / 7.901797 s**,
worst tick **5.157 ms**, publication **0.721 ms**. Driver build **3.160 ms** and
validation **3.732 ms** now include freshness checks; standalone staging
**4.401783 s**. Main-thread dispatch peaked at **37 us**; renderer callback work
remains **550.301 ms total / 12.556 ms worst**, shader worker **76.412 ms**.
Single-run comparisons do not establish controlled live performance. The **2 ms
target remains unpassed**. Logs: `.runtime/terrain3d/dispatch-*.log`, `budget-*.log`,
`budget-final-roma-audit.log`; canonical evidence `campaign-actor-audit.json`.
