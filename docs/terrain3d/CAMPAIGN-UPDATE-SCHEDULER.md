# Cooperative campaign actor scheduler

19 November 2026. M0C.3d component work. No campaign region is native/live.

20 November: asynchronous buffer batches and operation-level profiles now improve
staging; see [CAMPAIGN-READBACK-PROFILE.md](CAMPAIGN-READBACK-PROFILE.md). Performance
acceptance remains open; timings below are the earlier scheduler baseline.

## Implemented

`terrain_campaign_actors.gd` now exposes `begin_prepare()` / `prepare_step()`.
The synchronous preparation entry point uses the same implementation. Sources
are traversed iteratively with weak references and bounded queued node counts.
The native replacement stays detached while incomplete. Source resource watches
are installed before copying each actor. Existing asset/material review remains
mandatory. `retire_step()` releases flat actor nodes, watches, meshes and material
cache entries over separate work calls.

`terrain_campaign_actor_job.gd` advances preparation and validation in pages. It
checks source topology, actor properties/identities, materials and instance buffers.
Every work call and the final handoff checks the source revision and coordinate
frame. Shader animation values are synchronized at handoff. Cancellation never
publishes partial actors. Reports include work counts, maximum step time, phase
timings and overruns rather than assuming that the requested budget was met.

`terrain_campaign_update_driver.gd` coalesces dirty group notifications and source
revisions, evaluates the current source-group census, and keeps camera/shader
updates running while staging or retiring work. Only complete candidates replace
the visible actor snapshot. Prior/cancelled snapshots retire separately, using
the work limit instead of sharing a full build allowance in the same tick.
Unsupported source generations preserve the old rendering and wait for a new
generation before retrying, avoiding repeated invalid rebuilds every frame.

`terrain_campaign_viewport.gd.start_updates(revision_provider, max_items, max_usec)`
enables automatic process ticks only on an already-published staged compositor.
`notify_actor_change(group, reason)` schedules reconciliation. Manual `refresh()`
cannot race the driver. Dirty/in-flight generations block picking; the existing
full source checks still guard actual picking after reconciliation. Rollback,
close and tree teardown stop the driver and release pending work.

The public registry-backed campaign publication path remains unchanged. Positive
native viewport tests still use an isolated authority callback fixture, not an
eligible real region manifest. Normal campaign startup does not enable this driver.
Both new runtime modules are included in manifest evidence fingerprints.

## Source revision contract

The revision provider is required and must return a nonnegative monotonic integer.
Owners must advance it for every relevant source geometry, pose, hierarchy,
identity, label or non-animation material edit, including MultiMesh operations
that do not reliably emit resource notifications. Dirty group notifications also
invalidate in-flight work. Camera movement and reviewed animated shader values
can follow their lightweight paths without restarting structural work.

Paged validation cannot prove that an earlier-validated source stayed unchanged
through later frames without that owner revision. This is an explicit integration
requirement. Complete production edit-notification wiring has **not** been added;
the driver must remain opt-in. Dirty group names currently coalesce invalidations
for a full actor rebuild; they do not yet select individual rebuild regions.

## Verification and remaining limits

- Actor-job GPU fixture: **37 checks passed**, covering paged preparation and
  validation, incomplete invisibility, revision/frame cancellation, source edits,
  unsupported shaders, verified material notifications, adoption, coalescing,
  continuous camera/animation ticks, incremental retirement, failure preservation,
  retry suppression, recovery and monotonic revision rejection.
- Native viewport GPU regression: **73 checks passed**, including real automatic
  process ticks, existing menu input, source-generation picking guards and rollback
  stopping the driver before restoring legacy rendering.
- Incremental actor GPU regression: **41 checks passed**.
- Existing full campaign UI GPU regression: **83 checks passed**, retaining all
  35 approved sites and 687 research entries on the existing renderer.
- Manifest gates: **48 checks passed**; actual pilot preflight remains valid and
  ineligible. No user development saves or planning manifests were promoted.

Retained evidence: `m0c-actor-jobs.json`, `m0c-viewport.json`,
`m0c-actor-updates.json`, `campaign-actor-audit.json`, `migration-preflight.json`
under `godot-prototype/evidence/terrain3d`.

The real Roma audit stages all 396 actors / 33,010 instances. It freezes the
isolated source world's update loop for this measurement and uses a fixture
revision; it does not prove production edit notifications or concurrent live
terrain streaming. Final timing is retained in `cooperativeJob` in the audit JSON.

Final run, 8 items / 2 ms requested: **804 work calls**, **687 overruns**, worst
build call **33.179 ms**, worst validation call **15.598 ms**. Retirement completed
in **115 calls**, worst **1.576 ms**. Staging wall time was **11.449 seconds**.
The candidate source snapshot was current. Thirty animation-material updates
still took **0.804 ms** through the separate lightweight path. This is useful
functional/diagnostic evidence, and explicitly **fails** the requested 2 ms work
target. It is not acceptable evidence for seamless live region changes.

Work budgets are **soft**. Individual shader/material operations, renderer buffer
reads/uploads, visibility changes and final resource teardown cannot be preempted
between GDScript calls. Observed overruns remain a performance blocker; passing
functional scheduler tests does not pass campaign frame-time acceptance. Explicit
stop/rollback cleanup is synchronous. Final actor-root attachment is also atomic
and needs a separately measured publication cost in the normal campaign.

Next: profile and reduce the over-budget atomic build/validation operations,
wire every source owner's edit revision, then integrate coherent campaign frame,
terrain/contact staging, neighboring coverage and remaining feature/save evidence.
Do not mark M0C.3, streaming/performance or any real region complete from this work.
