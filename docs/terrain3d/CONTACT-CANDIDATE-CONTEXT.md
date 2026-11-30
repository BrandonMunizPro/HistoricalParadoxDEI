# Private candidate contact context

25 November 2026. `terrain_contact_candidate.gd` owns a separate query authority
for preparing contacts against a native candidate in the already-prepared live
coordinate frame. It does not register or publish anything in the live authority.
Its private coverage region only enables the existing geographic coverage guard;
it is not a migration manifest or an accepted campaign region.

Configuration requires a ready native provider, declared bounds and authoritative
source/terrain revision callbacks. Queries fail closed if either revision, provider
readiness, the live authority snapshot, shared frame or private authority changes.
The callbacks must cover all relevant changes; this component does not discover
unregistered writers. Production owner coverage remains unaccepted.

Native samples retain metre heights and expose consumer kilometres at the placement
boundary. Legacy policy callbacks are never called. Outside coverage remains
unavailable. Unknown/water land classifications fail land and footprint queries.
Building preparation first guards the complete conservative rotated bounding box,
then invokes the existing `settlement_composition.contact` slope/relief planner
using private native samples. Successful plans carry the captured source/frame/
terrain binding. A recorded `current` flag describes preparation time only;
callers must recheck context freshness before handing off candidate resources.

`tools/terrain-contact-candidate-validate.gd` passed **19 headless checks**, including
existing building contact preparation at exact native height, rotated footprint
coverage, boundary/unknown-land exclusion, no legacy fallback, source/terrain/frame
changes, mid-query changes, provider loss and closed-context rejection. Source
authority state and provider registrations remain unchanged. Godot exit 0 with
the existing Windows certificate-store error. Evidence:
`godot-prototype/evidence/terrain3d/m0c-contact-candidate.json`; log:
`.runtime/terrain3d/contact-candidate.log`.

GPU extension passed **24 checks**. The context now provides the existing farm
environment's coordinate, elevation, footprint and revision boundary using its
own preparation inputs, with no live resident aliases. An isolated existing farm
generated private ground meshes, crop and fence buffers; crop contact preserved
the existing offset at the exact **125 m** synthetic native surface. A terrain
revision change hid the private farm rather than falling back to legacy heights.
Log: `.runtime/terrain3d/contact-candidate-gpu.log`. This is synthetic native
component coverage, not a real Roma farm contact acceptance.

The actual campaign origin/staging audit also passed **57 GPU checks**, binding
the saved Roma provider to diagnostic source revisions and the native preview's
height-edit revision. Its native sample was **35.7238388061523 m**. Classification
remained **unknown** and foundation footprint acceptance remained blocked.
Candidate queries left live authority unchanged. Log:
`.runtime/terrain3d/campaign-contact-candidate-gpu.log`; evidence:
`campaign-origin-audit.json`. The original renderer and monotonic origin restore
were retained. Production source coverage and native contacts remain unaccepted.

Scope: synthetic component and private building-contact planning only. Actual
campaign building/farm/district meshes, source-identity bindings, native foliage
batches, terrain-edit invalidation integration and atomic handoff remain open.
Actual saved Roma terrain still has unknown land classification and lacks five
pilot anchors. Do not substitute a constant land callback or old campaign heights
to make native candidate contacts appear eligible. No live cutover or saves.
