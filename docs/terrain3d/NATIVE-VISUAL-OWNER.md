# Native visual ownership correction — 15 December 2026

The user again rejected an old map underneath the plugin map and reported broken
rendering when camera angles changed. The previous controller was a hybrid:
separate native regional and coarse-base viewports covered an original campaign
renderer, restored for several menus/modes/site guards. Its conservative frustum
guard also treated upward sky rays as failed coverage. Fixed-angle panning tests
did not establish arbitrary-angle continuity.

The baseline reproduces **8 switches in 24 pitch/yaw combinations**, at 8°/15°
pitch. Those switches showed the coarse plugin base rather than legacy ground;
legacy rendering was nevertheless an explicit fallback for other operations.
Both policies conflicted with the requested native map ownership.

The normal `-View continuous` boot now creates `campaign_native_owner.gd` as a
sibling of the reference campaign. The reference retains original UI, simulation,
navigation state, settlement identities, building model and saves. Its world is
hidden and camera non-current; the main viewport has no original map camera.
Menus, angles and modes never reactivate it.

The native owner uses one campaign map viewport and a persistent metre camera.
Regional terrains use that same camera. Distant source-derived geography is a
mesh in the same native world/frame, clipped out where actual resident regional
tiles own the ground. It is not another fullscreen map layer. Terrain3D's internal
MouseViewport/DBufferViewport utility passes remain; they are not additional map
compositors. The first diagnostic incorrectly counted those as map viewports;
final checks distinguish the actual map owner and report the topology.

One private visual authority routes regional ground and distant context. Native
scenery alignment uses that authority. Frame changes do not publish uncertified
regions into the original gameplay registry. Fine data still load as geographic
scenes: this is **not completed shared fine-tile streaming or all-boundary seamless
map certification**.

`campaign_native_features.gd` presents existing mode data in the native world:
political fields/palette, 35 approved labels, 674 eligible research references and
animated/static native water. Research eligibility matches the original filter;
references are not promoted to approved settlements. Functional building visuals
use the existing asynchronous actor snapshot adapter and original model state.
Native contacts/placement and picking parity remain unverified. Mode bindings do
not establish full raster or gameplay parity.

`campaign_native_loading.gd` waits for native terrain/scenery readiness. Original
startup landscape preparation is disabled in the reference service. The final
actual startup cover released once after 39.584 seconds with no pending visible
native scenery. This is a desktop measurement, not a latency budget guarantee.

Final RTX 3060 / D3D12 evidence, relative to
`godot-prototype/evidence/terrain3d/`:

- Baseline **2 checks**, `native-visual-owner/2026-12-15T13-07-46/validation.json`:
  reproduces the 8/24 angle-driven coarse-base switches.
- Native ownership, modes and travel **118 checks**,
  `native-visual-owner/2026-12-15T13-13-36/validation.json`: 24/24 pitch/yaw views
  retain detailed South; zero base/legacy angle switches; one map viewport and
  persistent camera/world; shared private visual authority; original model
  identity; menu, research eligibility, static/animated water and native political
  shader binding. Sicily, central Italy and South retain that camera/world with
  no reference rendering. Region preparation still measures 7.594–14.109 seconds.
- Actual launcher **14 checks**,
  `native-owner-boot/2026-12-15T13-20-23/validation.json`: native-ready startup,
  independent sibling reference service, original UI/model, no legacy map camera,
  F11, Escape, menu and cooperative close without restoring original ground.
  Functional visual snapshots are ready at startup; contacts remain uncertified.

Final processes exit 0 without script/shader errors, worker cleanup or ObjectDB
leak warnings. Low-angle, startup and political PNGs were visually inspected.
Intermediate failures are retained: first baseline diagnostic used the null
assigned `world_3d` property instead of `find_world_3d()`; first new-owner run passed
orbit checks but miscounted plugin utility viewports; first boot fixture kept GUI
input disabled during F11 injection. Final boot enables real event delivery.

Receipt `native-visual-owner-v1/receipt.json` binds **8,115 inputs / 16 evidence
files**, retaining **8,106 prior inputs unchanged**. The sole changed prior input
is the continuous boot; new owner/background/features/loading/tests are bound
separately. Generator `tools/terrain3d-native-owner-receipt.mjs --verify`. No sealed
regional code, manifest, source art, completed validation or prior receipt changed.

Next: replace focus-driven regional scene replacement with shared fine ground and
scenery streaming under this owner; prove adjacent fine/coast/water continuity,
native picking and building contact parity. Keep old geography as reference data.
Do not restore original rendering to cover gaps or return to polishing the hybrid
handoff as the migration destination.
