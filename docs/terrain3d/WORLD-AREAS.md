# Visible Terrain3D world areas

8 December: the Sicily native view now carries original vegetation, settlement layouts/IDs, Catana city, rivers and ground geology, plus original-source 25 m Etna relief. Normal OS window controls and F11/fullscreen launch are implemented. See the latest section of [SICILY-NATIVE-COAST.md](SICILY-NATIVE-COAST.md) for exact evidence and limits. This remains private presentation integration; no regional gameplay cutover is declared.

7 December Sicily-only native coast/water trial: see [SICILY-NATIVE-COAST.md](SICILY-NATIVE-COAST.md). Open Open-Sicily-Terrain3D.cmd or the dedicated Sicily campaign entry. Actual plugin ground and ocean, original closed coast rings, raised rock and gentler sandy wave response are implemented. Detailed coverage is Taormina/Naxos; remaining Sicily uses the coarser native parent. No region is live and actor/feature cutover remains incomplete. Original water is preserved in the pushed water-sicily-original-2026-12-07 tag.

7 December priority change: the user accepted upgrading the original campaign
in place, focusing on Italy and Sicily. `Open-Italy-Sicily.cmd` opens that game;
`Open-Italy-Sicily.cmd sicily` uses its existing Sicily preset. The separate native
map below remains available but is no longer the expansion priority. The current
original-map coast/ground pass and exact validation status are at the top of
RESUME.md. Reference texture use on the original mesh is not a native cutover.

7 December visual correction: the user rejected the grainy regional-v2 appearance.
The tile counts and earlier GPU checks certify data coverage, not visual quality.
The map now uses the installed demo's native PBR material pipeline. **Inspect Etna
landscape** opens the first 25 m native original-resolution source patch inside
Sicily. The matching old/new captures are in
`evidence/terrain3d/reference-surface/baseline/` and `final-review/`.
This is a visual-review candidate: most regions still need fine geometry and
environment work, and wide-view raster transitions remain unfinished. Consult
RESUME.md for the exact implementation, verification and limits.

7 December: regional v2 is built and GPU-verified: 30 views / 2,901 native tiles.
The map-first priority is Italy, Sicily, Anatolia, Africa and the eastern map.
Direct buttons open those views. The derivative keeps the v1
whole-map overview and increases physical-source section native density to 800 m;
Sicily gets a separate 400 m view. Combined Africa and eastern views use 2,400 m
spacing and the union of their existing physical-source bounds. No boundary or
settlement approval is invented. These are overlapping geographic work areas.

Build or resume this separate derivative with the same Godot command below,
adding `--regional-v2`. `--area=sicily` selects one area; comma-separated IDs
select several. `--defer-index` builds independent datasets without replacing the
map's area index. Completed manifests are retained only after native/source hashes,
identity source and profile/bounds checks pass. Changed data require a new revision.
The runtime uses `world-areas/v2/index.json` when present and v1 otherwise. The
whole-map overview remains v1. The 25 m Roma/Ostia/Aricia details, original scenery,
coast and private building session remain attached to Italy.

Italy retains its accepted 1,600 m v1 parent as well. An attempted 800 m parent
opened a 60.916 m gap at Aricia's frozen city-patch edge and was rejected before
delivery. It is retained only in `.runtime/terrain3d/rejected-regional-v2/`.
Finer Italy terrain requires new immutable city-edge blends and transition proof;
it is not enabled by replacing the parent under existing frozen detail patches.

Finer native spacing preserves more of the available source relief; it does not
turn coarse source data into measured finer terrain. Italy retains its existing
regional backdrop rather than silently replacing the city-patch reference surface.
Sicily reuses the existing Mediterranean-islands source grid. Dynamic terrain
streaming, all regional decorators, remaining settlement geometry and full campaign
feature parity remain unfinished. No regional live cutover is claimed.

The following records describe the established v1 baseline and earlier transfers;
see RESUME.md for current build and verification results.

The user rejected the current coarse base as insufficient visual detail on
3 December. The established original campaign is the detail baseline. After the
requested split-commit/push checkpoint, prioritize the whole-map Terrain3D render,
then transfer those existing details section by section. The base's successful
technical checks do not constitute acceptance of its current visual detail.

Open `Open-Terrain3D-World.cmd` in the repository root. It starts with the whole
existing map. The original campaign's common terrain shader and actual texture/
climate/relief bindings now shade the native terrain; the coarse baked colors are
retained in the data, but no longer supply the land surface appearance.
From the existing campaign, open the campaign menu and select **Terrain3D world
map · choose an area**. Settings also has an entry. The old Roma patch and the
upstream fictional reference remain separately labelled.

Choose an area in the top-left selector. WASD/arrows pan, right drag orbits, the
wheel zooms, and Home restores the area overview. The settlement selector focuses
an existing identity. Approved settlement labels use gold; other references remain
references and appear on approach. Escape returns to the campaign.

Press **Inspect Roma** for the first transferred city. This opens the original
121-building Roma layout, wall and 479 nearby scenery instances inside the Italy
view, over two native 25 m terrain tiles. Source horizontal layouts and textures
are preserved; vertical placement/supports follow the shared private native view
surface. The 500 m patch-edge blend meets the coarse Italy terrain. Zoom and orbit
normally to inspect the city. Selecting another area releases the detail layer;
Inspect Roma loads it again. This is the existing 1.5 km-view presentation, not a
new Roman redesign or the separate building-chain/showcase scene.

**Inspect Ostia** and **Inspect Aricia** open their original settlement layouts,
each with 45 source instances over four 25 m native tiles. All three city patches
share the same private geographic surface service and complementary parent/detail
ownership. These transfers retain the existing default presentation; detailed
harbor/river geometry and other surrounding source scenery are still pending.

The Italy view now reuses the original building-chain system for the selected
city. **Build / upgrade grain farm**, **Advance turn**, and **Inspect farm** use
its existing four grain stages, costs, construction times, assets, fields, crops,
fences and plot checks. Inspect farm frames the allocated plot. The state remains
in the current map session when changing cities/areas. When opened from the
campaign, its current building model and allocated plot anchors are copied into
the view. Changes here do not update that source model or its save, as labelled
in the controls. Direct launch starts from the original catalog defaults.

Roma's complete grain chain passes. Aricia's current native plot fails the existing
full-family terrain rules, so construction stays disabled there. Those rules have
not been relaxed, and harbor placement has not been enabled without shoreline data.

The regional terrain base covers the whole current map, Italy, and all 25 existing
physical-source sections. Groups separate Europe, Africa and the eastern map.
Spain/Portugal, Gaul, Britain, the Alps, central/northern Europe, the Balkans and
Mediterranean islands have individual work areas. African work areas include both
Maghrebs, Tripolitania, Cyrenaica, Egypt, Nubia and western/central Sahara. Existing
eastern coverage continues through Anatolia, the Levant, Arabia, Mesopotamia,
Caucasus, Iran/Afghanistan, the steppe and the Indus.

These are overlapping geographic work areas, not newly assigned political
boundaries. The entire-map view supplies a continuous geographic overview.

Each area's `godot-prototype/data/terrain3d/world-areas/v1/<id>/manifest.json`
records bounds, geographic origin, source hashes, native tile hashes, terrain
resolution and the exact existing settlement IDs/coordinates/approval status.
`index.json` contains the completed generated areas. No existing pilot manifest,
immutable Roma bundle or campaign registry is rewritten.

The renderer uses the existing precise projection and source elevation with the
existing 1.5 height presentation. Strategic coordinates uniformly represent 100
metres per render unit in X, Y and Z, fitting continent-scale data within the
native Terrain3D spacing limit. The native region transform stays identity. This
mapping is explicit in every manifest and applies to terrain, camera and labels.
Do not mount this strategic dataset through the stock metre-native contact
provider or publish it as a certified local campaign surface.

The base currently implements native terrain/relief, original common ground/rock/
climate and relief material bindings, source-resolution coastline/sea color,
regional navigation and settlement identity labels. It adapts geographic fragment
coordinates back to original kilometres and leaves native geometry untouched.
World texture clamping is bounded to the existing geographic extent; padded native
tiles outside that extent show sea. This does not increase the native grid's
9,600 m world / 1,600 m Italy spacing. Detailed native terrain and streaming remain
necessary for the established close-up scene detail.

Beyond Roma's transferred layout, regional shader decorators, political UI,
animated ocean, other detailed city
geometry, farms/crops, trees, rivers/harbors, political materials and full campaign
interaction still need migration. Existing gameplay and shared campaign elevation
authority continue in the existing campaign. A visible base is not a live cutover.

Build/resume the new derivative with:

```powershell
& 'C:/Users/brand/tools/godot/4.7.2-stable/Godot_v4.7.2-stable_win64_console.exe' --path godot-prototype --script res://tools/terrain3d-build-world-areas.gd -- --building-test-no-save --automation-input-lock
```

Use `--area=italy` for a single work area. Completed manifests are retained; use
a new derivative version for algorithm/source changes. No elevation downloads,
save writes or settlement promotions occur. The builder reads the existing source
census instead of regenerating planning/runtime manifests.

GPU validation uses `res://tools/terrain-world-areas-validate.gd`. Evidence is
stored in `godot-prototype/evidence/terrain3d/world-areas/`, including rendered
captures and exact test outcomes. Original-material acceptance is separately kept
under `world-original-material/final/`, with 6,110 passing checks and seven GPU
captures; its parent `window-validation.json` records 12 passing window-method
checks. Initial material screenshots in the parent folder retain the rejected
texture-clamping attempt. Consult RESUME.md for the latest accepted state.
