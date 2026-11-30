# Inactive campaign candidate bundle mount

25 November 2026. `terrain_candidate_bundle.gd` verifies the private nine-region
bundle descriptor fingerprint, exact original generation snapshot signature,
archived input fingerprints, runtime coordinate mapping, saved region hashes,
region locations/dimensions and recorded cold/boundary checks. Historical input
copies are checked inside the bundle; unrelated newer adapter code does not
rewrite or relabel that completed generation snapshot. Bundle eligibility remains
false and accepted terrain revision null.

The geographic view accepts bundle configuration only while detached. It sets
the data directory before native initialization, adopts the bundle frame and
coverage declaration and creates separate material/asset managers. The compositor
accepts `candidateBundlePath` / `candidateBundleSha256` through its staged surface
binding. Its manifest/readiness/publication gates remain mandatory and unchanged.

An initial native crash exposed the public region resize operation being called
before initialization. The corrected path leaves scene spacing intact and lets
cold loading discover region size; it never resizes or reloads active data.
Final loader/isolation fixture **17 GPU checks passed**, including wrong hash/path
rejection, in-memory frame/bounds/metadata tamper rejection, single use, nine-region
mount, refused active reconfiguration and preservation of a concurrently open
stock preview after candidate material/asset edits and teardown. The final log
contains no script/shader/renderer errors.

Actual campaign audit with `--use-guard-bundle` passed **75 GPU checks** using the
verified nine-region data rather than the four-region stock fixture: **397 actors /
33,045 instances**, authored farm/district preparation, **1,066 native crop
transforms**, source/mask/coast revision checks, owner release, retained original
camera/rendering, zero legacy anchor-height changes and monotonic origin restore.
Contact readiness remained false. That run predates only the later candidate
material/asset isolation change, directly covered by the 17-check fixture.

Evidence: `m0c-candidate-bundle.json`, `campaign-origin-audit.json` under the normal
terrain3d evidence directory. Logs: `.runtime/terrain3d/candidate-bundle-isolation-gpu.log`
and `guard-bundle-campaign-stage.log`. The earlier crash log is retained separately.

Scope: private inactive mounting and resource diagnostics. It is not full pilot
coverage, active renderer publication, save integration, production streaming or
visual/LOD seam acceptance. Next integrate coherent candidate contact/resource
handoff and geographic legacy/native render ownership before any real cutover.

Publication handoff follow-up: compositor pins the private view's surface
authority publication revision at stage. Height/control edits invalidate readiness
and picking, even after pixel values are restored; a fresh coherent stage is
required. Bundle fingerprints are rechecked before registry publication and
inside its atomic renderer callback. These file checks stay outside the per-frame
readiness path. Fixture **83 GPU checks passed**, including rejection preserving
the authority revision/source renderer and rollback after an active map edit.
Log `.runtime/terrain3d/handoff-viewport.log`, evidence `m0c-viewport.json`.
This rejects stale snapshots; it does not implement active terrain edit adoption.
