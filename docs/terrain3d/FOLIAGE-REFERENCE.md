# Second video reference: foliage and agriculture

User reference, checked 16 November 2026:
https://www.youtube.com/watch?v=0k6TzWEATFY&t=152s

Public metadata identifies LuisCanary's Spanish tutorial, “Cómo hacer un Terreno
3D en Godot — Texturas, Esculpir y Vegetación”, duration 15:22. Direct browser
playback was unavailable. Public page metadata and storyboard previews were
retrieved and inspected; this is not a claim of full audiovisual playback.
Local metadata and boards: `.runtime/terrain3d/reference-foliage/`.

## What it demonstrates

The supplied 2:32 timestamp is around creating terrain from scratch. The chapter
list places importing vegetation at 10:44 and adding plants/trees at 12:17.
Storyboard sheets 7–9 show an external forest pack downloaded/imported, individual
mesh assets prepared, foliage painted onto the ground and trees added afterward.

The video links AssetQuest's forest kit. That link currently redirects to its
Stylized Forest Kit: https://assetquest.itch.io/stylized-forest-kit . This is
external art, not a bundled Terrain3D asset library. Its stylized appearance is
not the quality/style target for our Roman campaign; choose appropriate detailed
Mediterranean assets for the campaign. No asset purchase or import was performed.

## Confirmed in the installed 1.1 version

- Mesh Asset Dock plus brush painting: trees, grass, rocks and other meshes.
- Placement can be supplied from code using `add_transforms` or `add_multimesh`.
- Artist-authored near/far LODs and shadow impostors support larger vegetation
  scenes. Budgets still need profiling on the user's RTX 3060 Laptop GPU.
- Instance transforms can be updated to follow terrain edits.
- This supplies placement/rendering infrastructure. Meshes, textures, foliage
  materials and lighting still need to be supplied/configured.

Primary references, pinned to installed version:

- https://terrain3d.readthedocs.io/en/1.1/docs/instancer.html
- https://terrain3d.readthedocs.io/en/1.1/api/class_terrain3dinstancer.html
- https://terrain3d.readthedocs.io/en/1.1/docs/environment.html

## Migration direction

Use the native instancer for suitable static foliage in migrated terrain regions.
Keep geographic/biome placement rules and historical approval rules in the game;
feed approved metre-space transforms into Terrain3D. Use the editor brush for art
direction where appropriate. Do not duplicate native instances with legacy cells.

Agricultural use is an implementation inference from arbitrary-mesh/API support,
not a demonstrated built-in farming system. Supply wheat/barley meshes, olive
trees or vines; place rows inside the game's farm footprints with exclusions for
roads, water and settlement plots. The existing farm/building system remains the
owner of IDs, field layout, upgrades, stats and persistence.

Before switching foliage, test source asset units/pivots and per-region ownership.
Existing custom MultiMeshes encode shader flags and tangent gradients in custom
instance data; the documented native API exposes transforms and colors, so their
material/data contract needs an explicit adaptation. Existing kilometre-sized
assets must also be adapted to metres. A direct `add_multimesh` call alone is not
sufficient. Verify terrain contact, edits, LODs, cold reload, removals and frame/VRAM
budgets before accepting the transfer.

This reference updates M0C.2/M0C.3 foliage implementation direction. It does not
mark any campaign region migrated or establish farm gameplay features.
