# Bounded native scenery alignment — 14 December 2026

The private continuous campaign now spreads new vegetation height alignment over
successive frames. Existing ready vegetation remains visible. New batches stay
hidden until their complete corrected GPU buffer, adapted mesh/material and
native visibility bounds are ready. Original generation, caches, placements,
colors/custom attributes, regional art and manifest inputs remain unchanged.
This does not activate a region or complete shared fine ground ownership.

`campaign_continuous_scenery.gd` decorates the existing private scenery producer.
It claims new batches immediately after the original producer ticks, so the
sealed synchronous adapter skips those batches. It corrects only Y, using the
same surface authority, float32 source transforms and native geographic frame.
Each tick performs at most 128 surface samples, with a 2 ms cooperative target.
Atomic GPU publication/material work can exceed that time target.

Original CPU upload snapshots from `terrain_instance_source.gd` supply new,
unadapted transforms without renderer readback. Unbound nodes conservatively use
the existing renderer buffer path. These source snapshots are not a renderer
freshness or gameplay-contact certificate. The live run proves their use in
this private producer path; it does not establish general actor publication.

Pending work participates in owner mutation revisions and detail readiness.
Retired roots cancel their jobs. Controller close cancels pending alignment before
the original producer shutdown drains its existing asynchronous work. Native trees
skip partial nodes and reselect once per completed cell without camera movement.
This avoids repeatedly sorting all resident trees as individual species batches
finish. The existing full-model selection/budget and original proxies are retained.

Final RTX 3060 / Direct3D 12 motion compares against the prepared-tree checkpoint:

| Measurement | Previous checkpoint | Final |
|---|---:|---:|
| Maximum synchronous/native alignment update | 94.271 ms | 13.838 ms |
| Detailed presentation frames | 240/240 | 240/240 |
| Mean motion frame | 38.521 ms | 38.899 ms |
| p95 motion frame | 86.987 ms | 70.978 ms |
| Maximum motion frame | 350.202 ms | 432.844 ms |

The final run aligns 17,001 instances in 169 batches from 169 CPU source snapshots,
with zero renderer reads and no partial visible batches. Maximum work per tick
was 80 surface samples. Measured maxima: capture 0.375 ms, sample chunk 2.189 ms,
atomic publication 12.841 ms. At least 7,156 actual aligned GPU instances stayed
visible throughout movement. Screenshots were visually inspected for vegetation
and original campaign UI.

Short desktop timings vary. This bounds alignment work and improves its measured
spike; overall mean frame time is similar and the worst final frame is higher.
It is not a sustained FPS or whole-map streaming budget certificate. Full native
model creation still reaches roughly 200 ms; original source upload work, native
rendering and cold region initialization remain performance work.

Final evidence, relative to `godot-prototype/evidence/terrain3d/`:

- `continuous-scenery-adaptation/2026-12-14T20-02-13/validation.json`: **9,772 GPU
  checks**, exact full buffer equivalence to the sealed synchronous adapter,
  all non-Y attributes and node pose, visibility/cull conversion, partial-buffer
  hiding, owner revisions/readiness, stationary completion, source snapshots and
  readback fallback, one tree-selection wake per cell, retirement and close.
  Deterministic synthetic surface; this alone is not live terrain proof.
- `continuous-motion/2026-12-14T20-02-19/validation.json`: **25 live checks**,
  real original campaign, original simulation/camera/building model, movement
  through live cells, native uploaded trees, UI/fallback restoration, actual
  aligned instance counts and source snapshot path. Exit 0 with no script/shader,
  worker cleanup or leak warning.
- `continuous-campaign/2026-12-14T20-03-52/validation.json`: **70 live checks**,
  Sicily, South inland, Pellaro, central Italy and return; projection/resize,
  original camera/UI/building model, menu/base/strategic fallback, retained coast
  cache integrity and close cleanup. Exit 0 without script/shader errors, worker
  cleanup or leak warnings. Region transitions measured 6.239, 7.668, 9.107 and
  5.749 seconds; this is not a cold-I/O bound. Final null-scenery close guard
  additionally passes parse checking.

Receipt `continuous-scenery-adaptation-v1/receipt.json` binds 8,107 inputs and
21 evidence files, retaining 8,099 inputs unchanged from the prepared-tree receipt.
Only declared campaign controller/tree/motion-harness and prepared-tree source
binding changes are permitted. Generator:
`tools/terrain3d-scenery-adaptation-receipt.mjs` (`--verify`).

Intermediate records are retained. The first headless fixture failed because the
dummy renderer does not retain actual MultiMesh buffers; the validator now requires
a real rendering driver. The first live candidate passed 24 checks but reselected
trees after every species batch, increasing CPU work. The next candidate batched
selection but retained a 65.112 ms alignment outlier. Final code uses original CPU
uploads and records capture/sample/publication stages separately. No completed
validation or historical receipt was overwritten. Prepared tree meshes are byte
identical; only their source-script hash binding was refreshed for tree selection.

Next: split measured cold region initialization without breaking existing regional
hooks, then continue shared fine terrain/actor ownership. Final native picking,
live contacts and publication gates remain open.
