# Grain farms I-IV: testing handoff

Four separate 3D farm compositions are connected to the normal campaign building
panel. No visual-slice launch flag is required. This is a playable art and
progression test kit; it does not meet the finished Rome II visual target.

Revision: the original smallholding was removed. Former II/III/IV are now
I/II/III; IV is a new eight-module estate complex. Existing building IDs, costs,
queues and save compatibility are retained. A saved grain level stays that level
and receives the revised visual composition.
See the [revision report](GRAIN-FARM-REVISION.md) for current validation and limitations.

## Test in game

1. Restart the native Godot game. Select **Roma** or **Ostia**, then **Buildings**.
2. Select **slot 2**, choose **Grain farm I**, and advance one development turn.
3. Use **Inspect selected district on map** to see the completed farm.
4. Upgrade through **Grain farm II**, **III**, and **IV**. They require two,
   three, and four development turns respectively. Advance extra turns for income
   if the treasury is insufficient.
5. Use **Show / hide allocated slot footprints** to inspect the reserved blocks.

An existing development save keeps its existing buildings. If slot 2 already
contains a different general building, demolish it before starting this test.
Construction keeps the predecessor visible until the upgrade completes.

## What changes visually

| Level | Buildings/modules | Crop strips | Composition |
|---|---:|---:|---|
| I | 4 | 3 | Farmyard with farmhouse, wing, storage and covered working area |
| II | 5 | 4 | Production farm with raised grain storage |
| III | 6 | 5 | Estate with a long granary and working court |
| IV | 8 | 6 | New estate complex with additional store, second covered area and larger threshing floor |

The plot stays **100 x 100 metres**. Upgrades add buildings and rearrange the
working yard and crop strips rather than enlarging the same house mesh. Templates
use asymmetric offsets and rotations. Roofed architecture uses authored source
modules; foliage and terrain-following field surfaces use lightweight geometry.

Configured cities now have **8 total slots**, minor settlements **4 total slots**,
including their settlement centre and any harbor slot. Each slot has an explicit
100m plot anchor and orientation. Locked capacity still needs expansion. Existing
six-slot city saves gain two locked empty slots without losing queued work.

The first general plot is preflighted against the complete grain chain, terrain,
other allocated plots, and the existing city core. It stays fixed through upgrades.
This first pass does not replace the entire legacy town layout with slot districts.

## Actual rendered evidence

- [Level I asset render](../../godot-prototype/evidence/grain-farms/level-1.png)
- [Level II asset render](../../godot-prototype/evidence/grain-farms/level-2.png)
- [Level III asset render](../../godot-prototype/evidence/grain-farms/level-3.png)
- [Level IV asset render](../../godot-prototype/evidence/grain-farms/level-4.png)
- [Roma IV in the campaign](../../godot-prototype/evidence/grain-farms/campaign/roma-grain-4.png)
- [Ostia IV in the campaign](../../godot-prototype/evidence/grain-farms/campaign/ostia-grain-4.png)
- [Eight-slot city UI](../../godot-prototype/evidence/grain-farms/campaign/rome-eight-slots-ui.png)
- [Four-slot minor UI](../../godot-prototype/evidence/grain-farms/campaign/ostia-four-slots-ui.png)
- [Campaign validation and measurements](../../godot-prototype/evidence/grain-farms/campaign/runtime.json)

The four asset renders have been regenerated for this revision. Campaign captures
currently show the previous revision: the new campaign run timed out during world
startup before farm validation. `campaign/runtime.json` records that failure;
these old campaign PNGs do not validate the revised farm stages. The separate AI
concept sheet is a reference image and is not an in-game render.

## Asset handoff and provenance

Open `godot-prototype/assets/grain-farms/level-1.tscn` through `level-4.tscn`
for standalone previews. `manifest.json` records the compositions and ten shared
near/far building modules. `tools/grain-farm-art.gd` rebuilds the assets;
`tools/building-chain-definitions.mjs` rebuilds gameplay definitions from them.

[Full asset provenance and generated-image prompts](../../godot-prototype/assets/grain-farms/PROVENANCE.md)
describe the existing CC0 Kenney source modules and Poly Haven materials. The
built-in image generator made the saved concept sheet and the wheat alpha texture;
the actual 3D buildings are assembled source meshes, not the concept image.
The rejected 0 A.D. farmstead and warehouse are not used by this grain chain.

## Validation and limits

- Grain-specific native checks: **78 passed**.
- Building model/display regression checks: **223 passed**. Run native validators
  with `-- --building-test-no-save` to isolate them from local development saves.
- Earlier complete TypeScript suite: 554 passed. Revision-specific targeted
  checks and results are recorded in the farm revision report.
- Native GPU gallery: all four scenes captured with identical camera and lighting.
- Earlier native campaign harness passed all four stages at Roma and Ostia.
  This revision's complete cold-start campaign retest timed out before building
  preparation completed; no fresh campaign success is claimed.

The JSON evidence contains measured startup, preparation, rebuild and draw costs.
The previous revision's campaign run measured 47.833s total startup, 11.934s building-system
preparation, 7.231ms maximum individual plan, and 169.155ms last display rebuild.
Current standalone scene costs are recorded in `gallery.json`. The old campaign
timings above do not measure the new estate complex.
Forced-draw capture timing is not ordinary gameplay FPS. There is no controlled
before/after performance baseline for this new farm kit, and display rebuilds can
still hitch. Near/far building resources are available; crop detail is culled at
distance while the buildings remain represented.

These assets still need custom architectural detailing, crop color/close-up
polish and historical art review. Existing neutral town proxies are much coarser
and larger than the new farm pieces. Farms reserve space outside that legacy core;
this does not upgrade those houses. Internal roads and other building families
have not been replaced by this task. Terrain-safe full-chain placement is not
available at every settlement: the UI reports the reason rather than constructing
an invalid farm. Start acceptance testing at Roma and Ostia.
