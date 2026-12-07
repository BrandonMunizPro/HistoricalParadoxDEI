# Sicily native coast and ocean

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
