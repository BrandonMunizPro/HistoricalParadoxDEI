# Partial production source revisions

23 November 2026. Regional scenery and settlement population now expose
`source_revision()`, backed by `terrain_campaign_owner_revision.gd`. This is
partial owner integration; it does not supply a globally authoritative campaign
revision and does not enable the native scheduler or publish a region.

The revision is monotonic and nonnegative while stable, and returns -1 while
an asynchronous mutation lease is open. Build wrappers advance the generation
before starting and after every normal completion/cancellation return. Regional
upload wrappers hold nested leases, so an upload completing cannot prematurely
expose an unfinished parent build. A coroutine that never completes remains
unavailable, intentionally; it cannot certify half-built sources.

Regional scenery covers build/root attachment, uploads, cancellation, resident
eviction, source-surface invalidation, actual root visibility changes and geometry
transparency changes. Reviewed shader animation and reveal uniforms do not advance
the structural revision. Transparency remains a geometry property and therefore
does advance it during fades. Idle property assignments are deduplicated.

Settlement population covers asynchronous population replacement, in-place proxy
shrinking, resident retirement and actual label position/size/visibility changes.
Its label updater also changes some original settlement marker sizes; those writes
advance this owner's generation conservatively. Lighting managed by Roma's helper
and the separate visual pipeline/building systems are outside this owner contract.

Retirement now detaches nodes immediately before queueing destruction. A deferred
queue_free alone could otherwise change source hierarchy after a revision had
already been exposed as stable. Existing asynchronous ownership checks still
reject cancelled regional roots. No saved data, coordinates or settlement IDs
change.

`tools/terrain-owner-revision-validate.gd` passed **12 headless checks**, covering
property deduplication, nested leases across frames, completion/cancellation,
independent histories, immediate retirement, absence of later deferred hierarchy
changes and compilation of both producers. This fixture does not instantiate the
full producer worlds and does not certify every live mutation path. Evidence:
`godot-prototype/evidence/terrain3d/m0c-owner-revisions.json`; log:
`.runtime/terrain3d/owner-revisions.log`. Godot exited 0; the restricted environment
reported its existing root certificate-store error. No GPU fixture was run by
this subtask; use the coordinated actual Roma audit for producer integration.

Next wire revisions for the settlement visual renderer/building system, world
marker/research roots and their mutations; then aggregate all required owner
generations into one monotonic revision that fails closed while any owner is
unavailable. Regional/population revisions must not alone authorize `start_updates`.
Coherent origin publication remains separate: authority `publish_frame` requires
all active providers to support the staged frame, an atomic renderer callback,
and staged native camera/actors/contact plans. No campaign cutover is implied.

## Second producer batch: pipeline, building displays and environments

The visual renderer and building system now expose independent `source_revision()`
values. Visual rebuilds and direct `attach_plan` calls hold nested asynchronous
leases through staging attachment, the render-frame wait, retained-layer reparent
and old-node retirement. Baseline label changes use deduplicated property writes;
preparing/busy visual owners report unavailable revisions. Retiring published
nodes detaches immediately rather than deferring hierarchy mutation to queue_free.

Building preparation is unavailable while asynchronous asset/plot work proceeds.
Refresh and plot-overlay mutations hold synchronous leases. Building ticks track
LOD mesh, shadow, visibility, labels and actual foundation-transform changes.
Group transforms retain their last published CPU values, avoiding a new renderer
readback or revision bump for every unchanged building instance on idle frames.

Farm and district `setup` accept an optional shared owner revision. Building
displays pass their owner into these helpers, so their nested setup, geometry
replacements, crop/fence transform uploads and actual visibility changes advance
the same generation. Standalone previews retain independent default trackers.
Unchanged, hidden and persistently unavailable surfaces do not repeatedly advance
the revision. Invalid surfaces remain hidden; successful recovery rebuilds them
against the shared placement service and reopens visibility.

Dedicated fixture `tools/terrain-building-owner-validate.gd`: **15 GPU checks
passed**, including actual building `tick()` in-place contact transforms, LOD
mesh replacement and stable idle/far ticks, as well as shared farm/district
ownership, hidden/unavailable stability and geometry recovery. Initial fixture
found repeated idle revisions caused by float64 input to float32 render properties;
the owner helper now compares float32 stored representations for `pixel_size` and
`transparency` before writing, without rounding other properties. Final GPU run
passed with no script/shader/renderer errors.

GPU regressions: native placement **36**, actor properties **44**, base owner
lifecycle **12** passed. Logs: `.runtime/terrain3d/building-owner-gpu.log`,
`owner-terrain-placement-validate.log`, `owner-terrain-actor-updates-validate.log`,
`owner-terrain-owner-revision-validate.log`. Evidence under the normal terrain3d
folder: `m0c-building-owner.json`, `m0c-placement.json`, `m0c-actor-updates.json`,
`m0c-owner-revisions.json`. The earlier headless crop-transform check failed
because the dummy renderer returns zero MultiMesh transforms; final GPU data
supersedes that invocation. Full pipeline composition and building-state
integration still need actual campaign audit evidence. Global owner coverage and
native activation remain incomplete.

## 24 November: world/political aggregation and production gate

World marker/research/city writes, political point transforms/custom data,
visibility/transparency and faction/northern label suppression now participate
in explicit owner revision tracking. `terrain_campaign_revision_set.gd` aggregates
registered root identities and contributing producer callbacks, rejects unavailable
or regressing owners, and exposes diagnostic readiness. This census does not
discover arbitrary external writers and does not certify production coverage.
The initial GPU fixture passed **14 checks** for political mutations and aggregate
stability, owner leases, unknown/replaced roots and explicit coverage blockers.

`world.native_campaign_actor_revision()` now returns **-1** until
`productionCoverageAccepted` is true. The separately inspectable diagnostic
status remains available for audits. Thus diagnostic readiness alone cannot
authorize a production driver. Production acceptance remains false; no native
updates are enabled. The actual Roma audit records both diagnostic status and the
production getter alongside historical partial-owner values.

Expanded fixture passed **16 GPU checks**, including rejection of a ready
diagnostic revision by the production getter and exposure after explicit coverage
acceptance in an isolated overridden host. Actual Roma's seven selected groups
had a ready diagnostic aggregate with no blockers, while production revision
remained **-1**. Current snapshot and isolated driver passed with **397 actors /
33,045 instances**. Existing UI regression passed **83 checks**, preserving
**35 sites / 687 research references**. Frozen-source diagnostics do not prove
live producer completeness. Log: `resume-terrain-world-owner-gate.log` under
`.runtime/terrain3d`.
