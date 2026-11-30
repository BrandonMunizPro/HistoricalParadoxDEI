# Terrain3D installed and first geographic integration

**Continuing after a reboot: read [RESUME.md](RESUME.md) first.**

Next work: [region-by-region campaign and settlement migration plan](MIGRATION-PLAN.md),
with a [complete source inventory](migration-inventory.json). Planning does not
switch any campaign regions to the new renderer.
Required foundation contracts: [shared terrain elevation authority](TERRAIN-AUTHORITY.md),
[full feature parity](FEATURE-PARITY.md), and the
[planned pilot manifest](01-tiber-pilot.manifest.json).
Implementation evidence and the native publication gate are described in
[MIGRATION-GATES.md](MIGRATION-GATES.md). M0A and M0B are complete; M0C campaign
integration is in progress. No region has been switched to the new renderer.
The second user video and native vegetation/agriculture direction are recorded in
[FOLIAGE-REFERENCE.md](FOLIAGE-REFERENCE.md).
Verified coverage and native instancer backend substeps are documented in
[COVERAGE-AND-FOLIAGE.md](COVERAGE-AND-FOLIAGE.md).
Native state recovery and the first preserved crop asset are recorded in
[FOLIAGE-STATE-AND-ASSETS.md](FOLIAGE-STATE-AND-ASSETS.md).
Work-region lifecycle and the camera boundary are covered in
[FOLIAGE-REGION-LIFECYCLE.md](FOLIAGE-REGION-LIFECYCLE.md) and
[CAMPAIGN-CAMERA-BRIDGE.md](CAMPAIGN-CAMERA-BRIDGE.md).

16 November 2026. Terrain3D **1.1.0-stable** is installed at
`godot-prototype/addons/terrain_3d` and enabled in `project.godot`.
This official release supports Godot 4.5–4.8+, including the project's 4.7.2.
[Official release](https://github.com/TokisanGames/Terrain3D/releases/tag/v1.1.0-stable).

## Open it

Restart the Godot editor to load the native extension. Open
[`terrain3d_roma.tscn`](../../godot-prototype/terrain3d_roma.tscn) and select its
Terrain3D node to use the plugin's sculpting and painting tools. Press F6 to run
the scene. The terrain data directory is `data/terrain3d/roma/regions`.

From the campaign, open **Settings → Open Terrain3D map preview · Roma**.
The preview has its own metre-based world and camera. WASD/arrows pan, right drag
orbits, and the wheel zooms. Return to campaign or close the preview window to
resume the original view. Opening the preview suspends campaign updates; closing
it restores their previous state. It does not modify settlement development.

For the plugin's intended visual range, use **Settings → Open Terrain3D reference
demo**. This separate view uses the official release's terrain/materials and
ocean, with our orbit controls. It is a reference landscape, not an assignment
of those mountains to Roma. [Video comparison and GPU measurements](VIDEO-REFERENCE.md).

![Native Terrain3D Roma preview](../../godot-prototype/evidence/terrain3d/roma.png)

## Imported data and materials

- Four saved Terrain3D regions cover a 4.096 × 4.096 km area around the canonical
  Roma anchor. The existing map projection is used for geographic alignment.
- A 512 × 512 float heightmap uses 8m vertex spacing. It samples the project's
  existing filtered Copernicus Roma height data, keeping its existing 1.5× height
  presentation. Resampling does not create new measured 8m source detail.
- Original geographic files remain unchanged. The import manifest records the
  original height file's SHA256, origin, dimensions, units and presentation scale.
- Roma now uses the bundled demo's CC0 ground/cliff materials alongside the
  existing soil. Texture arrays are normalized to matching 1024px RGBA formats;
  albedo/height and normal/roughness retain their packed channels. Slope blending,
  projection and macro variation use the upstream material configuration.
  Procedural background terrain is disabled for this geographic preview.
- Sculpting changes the renderer derivative in the Terrain3D data directory;
  rebuilding the import overwrites those edits. It does not edit authoritative
  geography or rewrite archaeological/historical records.

## What is and is not migrated

The plugin is installed, enabled, editable and rendering our real geographic
data. **The full campaign map has not been replaced.** The Roma preview is a
working first integration rather than a claim of completing that migration.

The campaign currently renders in kilometres, while stock Terrain3D expects
metre-scale coordinates and constrains its vertex spacing. Its native node
also resets local transforms, so simply scaling the node would be incorrect.
The separate metre-based view avoids changing geographic facts or silently
moving settlements to make the plugin appear to fit.
[Terrain3D source: spacing and transform handling](https://github.com/TokisanGames/Terrain3D/blob/v1.1.0-stable/src/terrain_3d.cpp).

Next integration work is a reviewed render-unit/origin adapter, broader terrain
regions and streaming, coast/river and political overlays, then settlement and
vegetation alignment at metre scale. Camera zoom transitions, terrain height
queries and placement must agree before switching the main map renderer.
The plugin supplies terrain tools/rendering; materials, source resolution and
art direction still determine appearance. This first Roma view is not final
map art or a high-resolution reconstruction of ancient Rome.

## Validation and reproduction

`tools/terrain3d-validate.gd` checks native extension/version, cold region reload,
texture resources, five geographic height comparisons, controls, original-data
integrity and repeated opening/closing of the actual campaign preview window.
Native Vulkan capture results are in `evidence/terrain3d/validation.json`.

The native extension crashes when a newly imported active region set is
immediately reloaded through `data_directory`. The importer sets the directory
before initialization and imports/saves in place instead. Fresh loads and repeat
preview opens are tested. Use the graphics renderer for baking the scene's
material defaults; the headless dummy renderer serializes some uniform defaults
as null. The successful graphics import and validation logs are retained locally
in `.runtime/terrain3d`.

Reimport: run Godot with `--path godot-prototype --script
res://tools/terrain3d-import-roma.gd` using its Vulkan renderer. Validate with
`--script res://tools/terrain3d-validate.gd -- --capture`.

The reproducible installer is `tools/install-terrain3d.ps1`. It downloads the
official pinned archive when absent, verifies its recorded hash, validates
extraction paths and refuses to overwrite an existing plugin installation.
`addons/terrain_3d/installation-manifest.json` records installed file hashes.
Terrain3D's MIT license is retained in its addon directory; texture provenance
remains in `assets/landscape-quality/PROVENANCE.md`.
