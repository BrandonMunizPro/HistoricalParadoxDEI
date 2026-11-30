# Legacy-only campaign origin preparation

23 November 2026. `terrain_campaign_origin.gd` provides a bounded first step
toward the Roma native campaign frame. It does not publish native surfaces,
certify object contacts, activate the compositor or change any region manifest.

The compositor exposes `prepare_legacy_origin(lon, lat)` and
`restore_legacy_origin()`. The first method prepares and commits a frame-only
authority transaction synchronously. It requires a fully configured inactive
compositor, no staged native view/update driver, an authoritative default legacy
provider, no published or staged regions, and an unsuppressed original source
viewport. Coordinates must be finite and in range. Existing same-origin requests
are rejected rather than producing needless invalidation.

The preparation records the exact authority frame/publication revision, default
provider identity/readiness, source camera and viewport signature. Commit rechecks
them and the candidate frame identity before invoking the existing
`authority.publish_frame(candidate, callback)` transaction. Its callback rechecks
readiness inside the authority transaction; it does not call compositor `ready()`,
which would still see the previous frame at that point. The callback makes no
renderer changes. Legacy source camera/render transforms and surface sampling stay
unchanged, and the shared authority publishes the new local metre frame only
after the callback succeeds.

Authority emits its existing global `origin_changed` invalidation after the frame
commit. All dependent producers/contact caches must settle before calling native
`stage()`. No prepared source snapshot is certified current just because its frame
matches. The existing explicit consumer-readiness callback, manifest gates,
rollback requirements and contact validation remain mandatory for any later
native publication. This helper does not make the actual Roma pilot eligible.

Rollback restores the prior geographic origin through a new frame transaction
with a higher origin revision; it never reuses an earlier revision object. It
requires the same inactive/unstaged legacy-only conditions. Discard any hidden
native stage first. A different intervening origin prevents restoring an obsolete
preparation. Rollback packets and commit packets cannot replay.

Dedicated fixture `tools/terrain-origin-validate.gd`: **24 GPU checks passed**,
including unchanged source camera/rendering, post-commit consumer invalidation,
legacy heights, requested Roma frame, stale camera/publication rejection,
incompatible providers, active/published/staged/suppressed state rejection,
failed callback preserving the prior frame without notification, invalid inputs,
monotonic rollback and compositor entry points. Evidence:
`godot-prototype/evidence/terrain3d/m0c-origin.json`; headless log
`.runtime/terrain3d/origin-headless.log`, `origin-gpu.log`. Headless and GPU runs
exited 0; the restricted headless environment emitted its existing certificate-store
error. The final RTX 3060 Laptop GPU log contains no script/shader/renderer errors.
Additional checks reject a same-ID provider replacement and a modified candidate
frame before commit.

Next run this path with the actual legacy campaign while retaining the existing
UI, wait for producer invalidations and contacts to settle, then stage Roma against
the new shared frame without publishing it. Native terrain/contact coherence,
water/political layers, complete owner revisions, streaming and real region gates
remain open. This is frame preparation, not campaign migration completion.

## 25 November: actual campaign preparation and restoration verified

`tools/terrain-campaign-origin-audit.gd` passed **47 GPU checks** using the actual
legacy campaign at Roma 1.5 km. It commits the shared Roma frame, leaves the
source camera and original rendering intact, waits for actual consumers to settle,
and compares all **35 anchor heights**: maximum change **0 metres**. Seven declared
actor groups then reported a ready diagnostic owner aggregate with no blockers;
production actor revision stayed **-1**. No native view or update driver activates.

Restoration returned to the original geographic origin with a newer frame
revision (**Roma #1 -> original #2**) and actual producers settled again. Retained
evidence: `godot-prototype/evidence/terrain3d/campaign-origin-audit.json`; log:
`.runtime/terrain3d/dispatch-terrain-campaign-origin-audit.log`. GPU exit 0, no
script/shader/renderer errors; existing image-export warnings remain. Saving was
disabled. These are legacy frame transactions, not native contact parity or
publication acceptance. Next privately stage native terrain/actor contacts against
the prepared shared frame; missing native coverage and land/water classification
must remain explicit blockers.

Expanded private staging/native-query audit now passes **57 GPU checks**.
The prepared shared frame stages **397 actors / 33,045 instances** with a current
source snapshot in the private native view. Consumer readiness remains explicitly
false. The candidate query context binds the saved terrain's height-edit revision,
returns native height with unknown land and rejects foundation coverage. Discard
frees the view; the immutable provider ID remains registered but unavailable.
Origin restoration and producer settling still pass. Canonical evidence remains
`campaign-origin-audit.json`; final log `campaign-contact-candidate-gpu.log`.
No native campaign contacts, region or feature parity are accepted by this result.
