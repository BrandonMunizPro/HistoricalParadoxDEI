# Correct migration target: edit the original POC in place

28 December 2026 user correction supersedes the separate continuous-build target.
The user wants the actual original POC, launched with
`.\godot-prototype\run.ps1 -View etna`, upgraded region by region with the plugin
systems already working in the other builds. Sicily is first, then Italy/Latium.
The POC is the implementation destination, not merely a reference service.

## Verified launch-path difference

- `godot-prototype/run.ps1 -View etna` uses the project's default main scene.
  `project.godot` selects `campaign_boot.tscn`; `campaign_boot.gd` loads
  `world.tscn`, whose original world script is `northern_italy_world.gd` extending
  `world.gd`. The production Etna camera remains selected by `--view=etna`.
- `Open-Continuous-Campaign.cmd` / `run.ps1 -Continuous` select
  `campaign_continuous_boot.tscn`. That boot adds `campaign_native_owner.gd`,
  whose current implementation hides the original world and replaces its visible
  terrain/camera with a sibling native renderer. This is the wrong destination
  for the user's corrected request.

Do not redirect the POC command to that separate boot, hide its original world,
or claim that changing an entry point completes an in-place migration.

## Required regional work

Keep the POC's scene, original landscape detail, settlement identities/layouts,
menus, gameplay and development state as the actual game being edited. Reuse
the accepted plugin land/coast/cliff/ocean resources and useful integration code
from the other builds. Replace the appropriate regional land/coast/water systems
inside this game, beginning with Sicily. Retain the original terrain/features
in regions not yet migrated. Do not expand another replacement map.

For each region, independently track Implemented and Approved. Implemented must
mean the actual POC command loads that region's plugin integration while retaining
its existing features and detail. Approved requires explicit user review. The
separate-build evidence is donor/reference evidence only, regardless of its tests.

## Existing POC integration points

The original `world.gd` already owns `terrain_surface_authority` and a migration
registry. Its `elevation`, `is_land` and placement sampling functions must use
the same regional surface that is rendered. Preserve this shared authority.
`initialize_terrain_surface_service` currently registers `campaign-legacy-v1`;
`terrain_migration_registry.gd` already stages/publishes region providers with
manifest/frame/source bindings and an explicit renderer commit. Also inspect
the existing `create_native_campaign_viewport` and actor/hydrology source hooks
before designing another adapter. Their presence alone is not a published region.
Existing visual entry points include `make_material`, `make_water`, tile loading,
`build_catana`, scenery, settlement population and the original camera/navigation.
The POC's `make_water` currently creates `ocean/ocean_controller.gd`; compare and
reuse the accepted donor ocean rather than discarding the rest of the game.

The POC camera is a `Camera3D` and existing geometry/navigation use kilometre
coordinates; accepted Terrain3D data/rendering uses metres. Resolve this unit and
scene ownership contract explicitly before integrating a plugin region. Simply
scaling a Terrain3D node or inserting the separate renderer is not a verified
solution. Preserve existing picking, shadows, camera behavior and live feature
nodes as part of the integration, not only screenshots or cloned approximations.

## Current status and next concrete action

Sicily's regional implementation is **complete and ready for review**, and is not user-approved. The earlier
69-region coastal derivative and its checks remain valid only for their recorded
separate-build scope. Preserve those files and immutable reports as reusable
resources; do not erase them or count them as POC completion.

The actual original boot now loads `poc_world.gd`, subclassing the original world,
and adds native Sicily parent/fine ground and ocean in the same viewport. The
same original camera and live feature nodes remain. A draw-time kilometre/metre
adapter explicitly submits transforms to the renderer and restores the game's
original units afterward. The shared authority distinguishes the development
candidate from approved regional publication. Versioned runtime candidate
manifests bind source/native resources; their implementation and approval flags
remain false. The first actual original-boot Etna/Taormina/Catana run passed
98/98 checks: same live nodes/camera, 15 original settlement records, shared
native queries, sample Catana contacts, controls and unchanged development state.
Measured frame rate was 27-28 FPS at 1600x900, with adapter means of 21.88-24.58 ms.
This does not establish original-build performance parity. The subsequent actual
UI/inspection regression passed 101/101 checks, with no additional engine errors
or cleanup leaks. Both scoped runs have hash-verified `receipt-v1/receipt.json`
beside their reports; neither receipt certifies whole-Sicily completion.

The UI overview exposed distant ocean extent, colour-boundary and coarse native
shoreline issues. Candidate v15 repairs those defects by reusing original
chart-water appearance on plugin ocean geometry and increasing distant terrain
mesh resolution. Its actual-boot UI rerun passed 101 checks, and the overview
capture was inspected. See the newest
[resume checkpoint](RESUME.md) for the active manifest and exact next test.

The final review-ready v21 runtime binds the passing regional 1052, water 430, UI 101 and absolute-camera reference 27 checks. Its actual original-boot smoke passed 76 checks. [Final review record](POC-SICILY-REVIEW.md). User approval and approved registry publication remain open.
