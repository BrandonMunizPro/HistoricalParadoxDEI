# Sicily native coast and ocean

## 8 December: original Sicily detail and fullscreen

The native version now reuses the original Sicily vegetation assets, habitat and
scattering rules, settlement identities and neutral house layouts, original Catana
city generator, seven source river features, ground mosaic and Etna geology.
All placement uses the native view's shared height/land authority. Original site
anchors and approval flags are unchanged. Unsupported house footprints are omitted
and accepted houses get terrain-supported foundations. The source campaign still
owns gameplay; this is visual presentation transfer, not a regional cutover.

Use [Open-Sicily-Terrain3D-Fullscreen.cmd](../../Open-Sicily-Terrain3D-Fullscreen.cmd)
to launch directly in fullscreen. The normal launcher and campaign Sicily entry
open maximized. The campaign entry uses a real resizable OS window with normal
minimize/maximize controls. **F11** or the on-screen button toggles fullscreen;
**Escape** restores the prior window mode first. A further Escape returns to the
campaign. Main-window close and campaign return wait for in-flight scenery work
to cancel and worker threads to join.

The settlement selector visits all 15 original Sicily identities. Dedicated
buttons visit Catana and Etna. Fine coast coverage remains Taormina/Naxos; Etna
now also has four native regions at 25 m spacing, interpolating the existing
original GLO-30 crops with the existing 1.5 height presentation. Adjacent original
tiles are joined before sampling, and a parent perimeter overlap covers clipmap
edge triangles. Other Sicily terrain remains the coarser 100 m native parent.

Current detail manifest: `data/terrain3d/sicily-native/detail-v2/manifest.json`,
105 checked source/asset bindings and the full original settlement records.
Native Etna data: `etna-v2`. Completed earlier manifests and failed evidence are
retained. Future changes to bound source files need a new manifest revision;
do not overwrite existing runtime manifests or validation records.

Final evidence is under `evidence/terrain3d/sicily-native/details-v1/`:

- [Detail review](../../godot-prototype/evidence/terrain3d/sicily-native/details-v1/review-3/validation.json):
  **1,074 checks passed**. Near-coast view has 587 supported neutral houses;
  original Catana has 747 mesh instances. All 15 settlement identities remain.
  484 sampled scenery roots have maximum height error **0.0000610352 m**;
  neutral house XZ layout error is at most **0.0300266 m**, within the source
  float precision. Forty-three unsupported source house footprints are rejected
  in the fine-coast configuration without moving settlement anchors.
- [Coast regression](../../godot-prototype/evidence/terrain3d/sicily-native/details-v1/coast-regression/validation.json):
  **467 checks passed**, including the original 12,100-position closed-ring
  census with zero mismatches and unchanged native ocean vertex path.
- [Campaign window](../../godot-prototype/evidence/terrain3d/sicily-native/details-v1/window-release.json):
  **26 checks passed**, including actual OS fullscreen, minimize/maximize,
  F11/Escape/button restore, and two safe close/return cycles.
- [Standalone fullscreen](../../godot-prototype/evidence/terrain3d/sicily-native/details-v1/standalone-fullscreen.json):
  **7 checks passed**, including the actual `--fullscreen` root window and
  main-window exit. Final editor import also exits 0.
- Etna cold load: **1,156 checks**, maximum import error **0.000214021 m**,
  zero source fallback vertices. Existing original source samples are reused.
- The [implementation receipt](../../godot-prototype/evidence/terrain3d/sicily-native/details-v1/implementation-receipt.json)
  binds 153 inputs and verifies all 43 bookmarked original water files unchanged.
  Final runs exit 0 with no script/shader/renderer errors.

Compare [new rocky coast with detail](../../godot-prototype/evidence/terrain3d/sicily-native/details-v1/review-3/rock.png),
[Catana](../../godot-prototype/evidence/terrain3d/sicily-native/details-v1/review-3/catana.png),
[Etna](../../godot-prototype/evidence/terrain3d/sicily-native/details-v1/review-3/etna.png)
and the [actual regular Sicily reference](../../godot-prototype/evidence/terrain3d/sicily-native/details-v1/review-1/original-sicily-rock.png).
The final review retains that already-captured, unchanged-source regular-map
reference by hash. It does not claim to recapture it in every test run.

Scenery height adjustments use one batch upload per MultiMesh, keeping original
XZ/basis/color/custom values. The inactive coast mesh is hidden at larger zooms;
Etna uses a subdivision level appropriate to its 25 m grid. These changes fix the
slow Etna preparation caught in review-2, which is retained as a failed record.

Remaining gates: fine terrain around other Sicily coasts, detailed river-bank and
building-footprint contact certification, zoom/edge parity and gameplay features.
The user accepted the initial native coast/water look; this new detail pass has
been compared visually with the actual regular map, without declaring full parity.

## 7 December baseline

7 December 2026: an inspection-ready Sicily renderer now uses actual Terrain3D
ground and its native ocean clipmap. Open `Open-Sicily-Terrain3D.cmd`, or the
original campaign menu/settings entry **Sicily · Terrain3D coast and ocean**.
Its buttons select the rocky Taormina coast, sandy Giardini Naxos shore, whole
Sicily and the actual installed plugin reference demo. Escape returns to campaign.

This is a working native terrain/water trial inside the campaign's existing map
window. The original campaign still owns gameplay. Native actor/feature parity
and regional cutover gates are not complete; no region is marked live.

## Implemented

- Actual identity-transform, metre-space Terrain3D ground: 12 parent regions at
  100 m spacing, plus four 1024-square regions at 8 m spacing across a 16.384 km
  Taormina/Naxos coastal patch. Other Sicily shores remain coarse parent geometry.
- The installed demo's complete ground PBR shader and normalized original cliff
  and grass maps, plus native sand controls. Fragment ownership clipping joins
  parent/fine coverage; material displacement is zero for native height agreement.
- Actual `ocean_enabled` geometry with the plugin's `M_ocean.tres` and complete
  native ocean vertex, depth, refraction, lighting and foam pipeline. Sea datum
  is zero. Beach response reduces wave amplitude to 15%, strengthens shore foam,
  and uses a separately smoothed shore-type field. Rocky shores retain full demo
  wave amplitude. Sicily uses an 18 m optical range, .5 depth curve and .1 m
  minimum optical depth to show the immediate shore without exposing the whole
  authored 80 m shelf. Whole-island water uses a broader wave domain and normal
  distance range so its surface remains readable when zoomed out.
- Original coast topology from the existing GSHHG archive, checked against the
  existing archive hash, with the same 18 m simplification, corner rounding and
  float32 segment vertices. Closed-ring coverage preserves Sicily and Isola Bella
  and removes the false wedges caused by extending nearest-segment normals.
- Coasts grade into Copernicus GLO-30 relief: rocky cliff toes use nearby inland
  relief, capped at 55 m and blended back over 350 m; sandy land grades over
  600 m. These are authored presentation profiles. The 8 m grid interpolates
  approximately 30 m source samples, retains the existing 1.5 height presentation,
  and does not represent measured 8 m terrain or surveyed bathymetry.
- The native view's shared surface authority reads actual native height and
  normal data. Fifteen original settlement identities/names remain as labels.
  Its water query reports nominal sea level, not a wave-contact certificate.

## Original water bookmark

Annotated tag **water-sicily-original-2026-12-07**, already pushed to origin,
points to `3cc6bb983c9949001a744ed1fb61aa598ffeacd3`. Original FFT/ocean/surf
implementation is unchanged. The implementation receipt checks its bytes against
that tag. Opening the original campaign continues to use that original water.

## Verification and comparison

Final evidence: [release-v7](../../godot-prototype/evidence/terrain3d/sicily-native/release-v7/validation.json).

- Native cold load: parent 13,300 samples, maximum error 0.000120192 m;
  fine v7 4,489 samples, maximum error 0.0000609943 m.
- Actual GPU review: 467 checks passed; shared native height error 0 m.
- Independent nonzero-winding census against original closed rings: 12,100
  positions, zero land/water mismatches. The source grid uses even-odd filling.
- Actual plugin ocean contribution verified by rendered enabled/disabled images;
  beach waves change the rendered image over time.
- Campaign window methods: 12 checks passed over two open/reopen/return cycles
  with a minimal processing owner. This is not a full gameplay parity test.
- Final editor import, cold load, GPU review and window review exit 0. No script,
  shader or renderer errors in the final logs. Existing raw-image loading/export
  warnings are retained in the logs; an exported game build is not certified here.

Compare [rocky coast](../../godot-prototype/evidence/terrain3d/sicily-native/release-v7/rock.png),
[sandy shore](../../godot-prototype/evidence/terrain3d/sicily-native/release-v7/beach.png),
[animated beach frame](../../godot-prototype/evidence/terrain3d/sicily-native/release-v7/beach-waves.png),
[whole Sicily](../../godot-prototype/evidence/terrain3d/sicily-native/release-v7/island.png)
and [actual plugin demo](../../godot-prototype/evidence/terrain3d/sicily-native/release-v7/plugin-demo.png).

Technical checks establish implementation and source agreement, not the user's
visual acceptance. Earlier candidates and failed views are retained. This pass
removes the exposed-shelf appearance, relief lookup edge, false land wedges,
unblended sand and noisy whole-island water found during comparison.

## Remaining work

Extend comparable fine geometry around the rest of Sicily; validate parent/fine
edge and zoom transitions, actors, contacts and preserved campaign features before
any regional cutover. Keep the original water bookmark and original campaign
available while completing those gates. The next concrete milestone is extending
the proven closed-ring/shore grading pipeline to another Sicily coastal patch,
without expanding into Italy or other regions.
