# Prepared original trees — 14 December 2026

This private campaign follow-up reduces model preparation spikes while retaining
the original geometry, textures, placements and lightweight proxies. It does not
complete shared fine terrain ownership or activate a campaign region.

Opt-in `--profile-load` diagnostic subclasses time South setup, details and trees.
The first profile measured 8.279 seconds in synchronous South initialization:
1.678 seconds manifest/hash work, 3.743 seconds terrain construction (including
0.585 seconds asset setup), 1.933 seconds original detail preparation. The next
profile localized a 767.621 ms tree update, including a 519.692 ms asset call.

`campaign-tree-prepare.gd` prepares the unchanged olive and Scots pine source
models outside camera movement. Two compressed meshes total 2,658,428 bytes.
The runtime verifies original source/script/shader hashes and mesh hashes before
using them. Missing/stale bindings retain the original model-loading path. The
other families still use their original binary geometry and existing conversion.
No regional runtime manifest or source art is modified.

The controller starts two background resource loads during setup. Tree owners
share immutable geometry/texture data and own their mesh/material containers.
All completed requests are collected, including unused families, and shutdown
waits for outstanding requests. Intermediate GPU runs exposed 1–2 leaked objects
from unclaimed background results; those records are retained as intermediate.

Full model preparation is limited to one new species per tree update. Remaining
source proxies stay visible; the next update continues preparation even when the
camera is stationary. The 96-model and screen-size selection policy is retained.

| RTX 3060 / D3D12, same local route | Before profile | Final motion |
|---|---:|---:|
| Maximum tree asset call | 519.692 ms | 205.518 ms |
| Maximum complete tree update | 767.621 ms | 211.495 ms |
| Maximum original detail process | 813.092 ms | 211.870 ms |
| Motion mean frame | 41.501 ms | 38.521 ms |
| Motion p95 frame | 87.279 ms | 86.987 ms |
| Motion maximum frame | 877.558 ms | 350.202 ms |

Short desktop recordings vary. This targets model-creation spikes; it is not a
whole-map frame budget or a claim that terrain initialization became asynchronous.
Final scenery adaptation still reached 94.271 ms; cold regional setup, native
rendering and remaining frame spikes need further work.

Final motion evidence:
`godot-prototype/evidence/terrain3d/continuous-motion/2026-12-14T19-43-13/validation.json`:
**22 checks**, 240/240 detailed movement frames, zero bare-base/coverage failures,
minimum 5,981 ready plants, actual close native trees uploaded, at most one new
species per update, original simulation/UI/identity and fallback preserved.
Final process exits 0 with no script/shader errors, worker cleanup or leak warning.
Captured movement PNGs were visually inspected for vegetation and original UI.

Source equivalence evidence:
`godot-prototype/evidence/terrain3d/continuous-prepared-trees/2026-12-14T19-42-58/validation.json`:
**795 checks**, exact vertex/normal/UV/color/index arrays and bounds, original
material settings/textures, independent material containers, both background
results claimed, owner caching and missing-binding fallback. Exit 0; existing
headless Windows certificate-store diagnostic remains unrelated to these checks.

Final live cross-region evidence:
`godot-prototype/evidence/terrain3d/continuous-campaign/2026-12-14T19-44-40/validation.json`:
**70 checks**, Sicily → South inland → Pellaro → central Italy → Sicily, then
original menu and base/strategic fallbacks, camera/UI/building model identity,
projection/resize, retained coast cache integrity and cleanup. Exit 0 without
script/shader errors, worker cleanup or leak warnings. Measured region transitions
in this run: 6.366, 7.073, 7.251 and 5.248 seconds; this does not bound cold I/O.

Receipt: `godot-prototype/evidence/terrain3d/continuous-prepared-trees-v1/receipt.json`.
It binds the before/final motion, exact source and final route reports/captures,
checks unchanged inputs from the historical motion receipt and permits only the
declared campaign controller/tree/motion-harness changes. Historical receipts and
completed validation records remain unchanged.

Next implementation: bound native scenery adaptation/uploads and split measured
cold region initialization while preserving existing regional hooks; shared fine
terrain/actors and native gameplay contacts remain migration requirements.
