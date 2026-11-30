# Grain progression revision - 16 November 2026

Implemented the requested visual shift, keeping all four gameplay IDs and save
semantics. Costs, effects and construction turns are unchanged; this change is
about a stronger starting visual and a new top-tier composition.

| Current stage | Visual source | Modules | Crop strips | Crop area |
|---|---|---:|---:|---:|
| I | Former II, farmyard | 4 | 3 | 1,272 square metres |
| II | Former III, production farm | 5 | 4 | 1,734 square metres |
| III | Former IV, estate | 6 | 5 | 2,102 square metres |
| IV | New estate complex | 8 | 6 | 2,220 square metres |

The new complex adds another storage building and a second covered working
area, with a rearranged farmhouse, wing, long granary, raised grain store and
shed. Its larger threshing floor and six crop strips remain inside the existing
100m plot. The old smallholding no longer appears in the progression. The saved
AI concept reference has not been regenerated and depicts the earlier design.

Files: `tools/grain-farm-art.gd`, baked `assets/grain-farms/level-1.tscn` through
`level-4.tscn`, module/material resources and manifest,
`tools/building-chain-definitions.mjs`, generated gameplay definitions, the
runtime capture harness, the settlement definition tests, and documentation.
The authoring source and assets remain licensed as documented in
[provenance](../../godot-prototype/assets/grain-farms/PROVENANCE.md).

Validation:

- Native asset/model checks: 78 passed.
- Native building-chain display/model regression checks: 223 passed.
- Targeted Vitest settlement definitions: 7 passed. Includes exact module/field
  counts for all four stages, growing crop area and saved asset references.
- Native GPU standalone gallery: all four revised scenes rendered. Same camera,
  lighting and plot size; 45/58/71/94 draw calls and
  34,580/44,402/54,716/62,516 triangles, including crop foliage.
- Full campaign retest: **failed during world startup** before farm validation.
  The retry timed out at 278,664ms. No farm generation failure was established,
  but this does not certify the revised chain on real-map terrain. Old campaign
  PNGs are retained as previous-revision evidence only. The runtime harness now
  writes an explicit failure report and exits on startup timeout, avoiding
  misleading captures and follow-on missing-socket errors.

[New level IV render](../../godot-prototype/evidence/grain-farms/level-4.png),
[gallery measurements](../../godot-prototype/evidence/grain-farms/gallery.json),
[campaign failure record](../../godot-prototype/evidence/grain-farms/campaign/runtime.json).

Restart the game to load the new assets. The existing **Roma or Ostia -> Buildings
-> slot 2 -> grain chain** flow is unchanged. Saved I/II/III/IV buildings receive
the revised visual at the same gameplay tier. Use **Inspect selected district**
for the close camera. This remains development art requiring further polish.

The requested next research is complete in
[Settlement foundations: Rome II](SETTLEMENT-FOUNDATIONS-RESEARCH.md). The broader
core-chain/political-status architecture has not been implemented by this farm
revision.
