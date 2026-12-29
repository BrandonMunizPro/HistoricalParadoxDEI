# TreeGen Studio research — 29 December 2026

**Recommendation: trial it as a vegetation asset source, while retaining our
Terrain3D placement, batching and shared terrain authority.** It is a promising
way to produce varied models; it is not a verified cure for vegetation pop-in.
Research is complete for this initial assessment. No add-on was installed and
no runtime, asset, source anchor or migration manifest was changed.

## What was verified

The intended tool is SamG-Coder's **TreeGen Studio**, repository **ProcThreeTree**.
The release endpoint resolved to **v2.31.0**, published 28 December. The main
README already advertised v2.32.0 during research, so this assessment pins code
and documentation to v2.31.0 rather than mixing revisions.
[Project](https://github.com/SamG-Coder/ProcThreeTree),
[pinned release](https://github.com/SamG-Coder/ProcThreeTree/releases/tag/v2.31.0).

It provides editable plant recipes, textured geometry and reduced mesh levels.
The project states that its generated plants and textures may be used in
commercial projects under MIT, with the licence included. Imported third-party
materials retain their own terms. Preserve the relevant notices with any assets
we adopt. [Pinned README and terms](https://github.com/SamG-Coder/ProcThreeTree/blob/v2.31.0/README.md),
[licence](https://github.com/SamG-Coder/ProcThreeTree/blob/v2.31.0/LICENSE).

The Godot add-on imports `.treegen` files as PackedScenes. Official testing is
documented for **Godot 4.8 Forward+**; our project is **4.7.2 Forward+ / D3D12**.
Compatibility with our build has not been tested. The documented engine format
carries mesh levels, materials, wind and optional collision. Distant impostors
have a separate export path rather than being automatically supplied by the
Godot tree scene. [Godot guide](https://github.com/SamG-Coder/ProcThreeTree/blob/v2.31.0/docs/engines/godot.md),
[engine format and plugin guide](https://github.com/SamG-Coder/ProcThreeTree/blob/v2.31.0/docs/engines/plugins.md).

## Important source findings for this game

The pinned Godot `tree.gd` selects LOD by projected tree size and directly toggles
child visibility. It has no cross-fade or hysteresis in that controller. Its
importer creates individual MeshInstance3D parts beneath LOD groups, not a
Terrain3D instancer batch. The wind shader depends on mesh CUSTOM0 data. Thus,
installing the add-on and spawning thousands of its stock scene roots would not
establish seamless transitions or suitable campaign performance.
[LOD controller](https://github.com/SamG-Coder/ProcThreeTree/blob/v2.31.0/plugins/godot/addons/treegen/tree.gd),
[importer](https://github.com/SamG-Coder/ProcThreeTree/blob/v2.31.0/plugins/godot/addons/treegen/import.gd),
[foliage shader](https://github.com/SamG-Coder/ProcThreeTree/blob/v2.31.0/plugins/godot/addons/treegen/foliage.gdshader).

Downloaded source was inspected without execution or installation. SHA-256:

| v2.31.0 file | SHA-256 |
| --- | --- |
| `tree.gd` | `a25840eb4a62eff64f3791c36d4e465e87077bc0b5ef1b297b67c2edbf0109a1` |
| `import.gd` | `6769b3794c24378ab330b480c9533e478ca1f2dbf66106023c6b093e76bacc71` |
| `foliage.gdshader` | `a5c128ec99c091b54233c2519e4ccb0eeb2ff40992904f9a0e04690e1a7aa5fb` |

The official Godot tree render was visually inspected. It demonstrates textured
bark and an articulated leafy crown, but one isolated tree does not establish
forest quality, campaign-scale readability, our lighting match or movement
quality. [Official render](https://raw.githubusercontent.com/SamG-Coder/ProcThreeTree/v2.31.0/docs/images/screens/godot.webp).

## Italian vegetation candidates

The pinned catalogue contains **Italian Stone Pine** (*Pinus pinea*) and
**Mediterranean Olive** (*Olea europaea*); the regional palette also lists
**Holm Oak** (*Quercus ilex*). These are candidates, not permission to scatter
one generic Mediterranean mix across all Italy.
[Species catalogue](https://github.com/SamG-Coder/ProcThreeTree/blob/v2.31.0/docs/library/species.md),
[regional palette](https://github.com/SamG-Coder/ProcThreeTree/blob/v2.31.0/docs/library/regions.md).

Kew records Italy in the distributions of
[stone pine](https://powo.science.kew.org/taxon/urn%3Alsid%3Aipni.org%3Anames%3A263221-1),
[holm oak](https://powo.science.kew.org/taxon/urn%3Alsid%3Aipni.org%3Anames%3A296290-1)
and [olive subsp. europaea](https://powo.science.kew.org/taxon/urn%3Alsid%3Aipni.org%3Anames%3A77172513-1).
Those broad modern ranges do not prove the exact ancient distribution, local
habitat or planting density. Preserve the game's source ecology and distinguish
wild woodland, cultivated groves, river margins, uplands and Alpine areas.

## Proposed adoption trial — not yet performed

Use a small existing vegetation footprint and fixed seeds to compare a few
species/variants. Keep original anchors, exclusions and regional identity. Import
reduced geometry and a matching distant representation into Terrain3D assets;
preserve wind attributes and account for the original POC's kilometre/metre draw
adapter. Do not import TreeGen terrain or whole scenes over our map.

On the RTX 3060, compare close and regional appearance, near/far silhouette and
lighting, loading bursts, continuous zoom/pan, frame times, draw calls and memory.
Fix residency and overlap/fade transitions independently of the tree generator.
Adopt only after that trial passes and the user accepts the visual result. No
60 FPS, Godot compatibility or pop-in elimination claim is made by this research.
