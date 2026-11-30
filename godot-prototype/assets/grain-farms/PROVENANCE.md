# Grain farm test kit, levels I–IV

Four separate original farm layout scenes, each occupying one 100 × 100 metre
settlement plot. These are test-ready modular assets, not an assertion of finished
Rome II art quality or surveyed archaeological reconstructions.

Revision: the smallholding layout is retired. Former II-IV are now I-III.
New IV is an original eight-module estate composition with six crop strips
and an enlarged threshing floor. No new external art was acquired. The saved
concept sheet predates this renumbering and is reference only.

## Authored source geometry and materials

Architectural components come from Kenney's **Fantasy Town Kit 2.0**, CC0 1.0:
plain walls, square doorway/window modules, gable roofs and wood posts. The
existing original GLBs and license are retained in
`../neapolis-free/source/`; acquisition and source hashes are documented in
`../neapolis-free/PROVENANCE.md`. No complete medieval/fantasy buildings are used.
No 0 A.D. farmstead or warehouse is reused in this grain chain.

Plaster and terracotta texture sets reuse the CC0 Poly Haven inputs already
documented in `../roma/PROVENANCE.md`. Tufa/timber materials reuse the existing
project materials and their provenance in `../roma-showcase/PROVENANCE.md`.
The farm-specific plaster shader blends the photographic surface with warm
lime-plaster color. Normals and roof roughness are retained; tangents are baked.

`tools/grain-farm-art.gd` composes these authored source modules offline into
ten reusable near/far resources and four separate PackedScene farm assets.
It does not create buildings from BoxMesh/CylinderMesh or random house spawning.
The layouts differ in farmhouse/wing/store/porch arrangement, raised granaries,
working court, threshing floor and crop-strip layout. Level IV adds a long granary.
The live adapter grounds individual buildings and drapes fields/fences to terrain.

## Generated bitmap inputs

The built-in `image_gen` tool produced:

- `concept-levels-1-4.png`: design reference only; not an in-game render.
- `wheat-cutout.png`: the actual alpha-cutout texture used on instanced foliage.

Full prompts are saved in `concept-prompt.txt` and `wheat-prompt.txt`. Original
generated alpha is preserved. `wheat-texture.res` is the engine-ready mipmapped
resource; the game does not rely on a file outside this repository. The model
reference is not secretly used as a billboard or represented as finished 3D art.

## Files and remaining art work

`level-1.tscn` through `level-4.tscn` are standalone previewable asset scenes.
`manifest.json` records modules, near/far resources, compositions, crop fields,
yard/threshing layout and plot dimensions. Ground overlays and vegetation use
lightweight mesh surfaces/cards; architectural geometry comes from the source kit.

Final custom architectural detailing, more irregular edges, crop close-up polish,
hand-reviewed Republican forms, sophisticated HLOD/impostors and visual integration
with the legacy city/roads remain future production work. No CA or Paradox meshes,
textures or settlement layouts were copied.
