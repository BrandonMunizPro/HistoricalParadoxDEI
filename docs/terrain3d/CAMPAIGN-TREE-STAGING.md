# Hidden incremental actor tree staging

23 November 2026. Component work only; no real campaign native cutover.

The scheduled viewport path attaches an empty invisible candidate root before
cooperative construction. Each actor enters the target tree during its bounded
build call. Adoption accepts only a detached candidate or a hidden candidate
owned by the expected native view. It reveals the complete replacement, hides
the prior root and detaches the prior root for incremental retirement. Failed
jobs retain the prior rendering; cancellation/stop releases attached partial trees.
Manual initial stage/publication paths remain synchronous and require their own
future budget work.

The driver now deducts camera, animation and source-selection work from its soft
build/retirement allowance. It retains a minimum one-microsecond work allowance
for progress; individual engine calls can still overrun. Final validation and
adoption occupy separate ticks. The optional profiler reports source selection,
camera, animation, hidden staging, publication and complete tick costs.

GPU scheduler **43 checks passed**, including hidden staging, retained prior
snapshot, separate validation/adoption ticks and freeing a partial attached root
on stop. Native viewport **74 checks passed**, including scheduled hidden staging,
existing UI input and authority rollback. Latest fixture logs:
`.runtime/terrain3d/staging-terrain-actor-jobs-validate.log` and
`staging-terrain-viewport-validate.log`; retained JSON is in the normal terrain3d
evidence directory. These small fixtures are not campaign performance acceptance.

The actual Roma audit now measures a complete driver using 396 actors / 33,010
instances and the real source camera, inside an independent disabled viewport.
It does not publish terrain, validate native contacts or exercise a real regional
manifest. Before full-tick budget deduction, this diagnostic recorded 434 calls,
6.412 seconds including retirement, worst complete tick 24.833 ms, publication
0.447 ms and empty hidden staging 0.015 ms. Source snapshot was current. The
standalone job's empty-root attachment was separately 0.005 ms, reveal 0.069 ms,
hide 0.017 ms and detachment 0.525 ms in an earlier run. These are historical
diagnostics; consult the canonical audit and resume for newer runs.

The **2 ms target remains unpassed**. Source-owner completeness, cold material
setup, renderer callbacks, coherent terrain/contact staging, full initial campaign
publication and streaming still require work.

## 24 November: private shader worker verified after reboot

`terrain_shader_preparation.gd` prepares only private converted shaders on a
WorkerThreadPool task. Actor jobs collect reviewed material chains during
discovery, start preparation before buffer capture, and wait nonblockingly for
exclusive worker handoff before cloning. Cancellation retains task resources
until completion; deferred reclamation also handles callers that stop polling.
Source shaders and scene nodes remain on the main thread.

`terrain-shader-preparation-validate.gd` passed **23 GPU checks** on RTX 3060
Laptop GPU: exact rendered pixel equivalence to synchronous adaptation, original
texture identity, metadata/next-pass preservation, changed/unreviewed shader
rejection, cancellation and unpolled owner release. Worker wall time **16.468 ms**
includes renderer synchronization; prepared binding **3 us** is a bounded fixture
measurement. Worker time is separate from main-thread budgeting. Scheduler **43**,
viewport **74**, and material fidelity **132** GPU checks passed. The synchronous
material fixture still measured **20.413 ms** cold binding. These results certify
component correctness, not campaign performance or native publication.

Evidence: `m0c-shader-preparation.json`, `m0c-actor-jobs.json`,
`m0c-viewport.json`, `m0c-materials.json` under the terrain3d evidence directory;
logs `.runtime/terrain3d/resume-*.log`.
