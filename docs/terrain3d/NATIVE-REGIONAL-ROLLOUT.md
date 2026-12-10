# Accepted native landscape rollout — 8 December

The user accepted the Sicily native ground/ocean and original-detail view, then
authorized better trees and expansion through the Italian peninsula, Greece,
Anatolia and every original-map region. This replaces the temporary Sicily-only
priority. Preserve the campaign migration plan, canonical identities and shared
terrain authority. These are private rendering windows until gameplay parity
and the existing regional publication gates are met.

## Work order

Latest native views add original Numidia [5,36]: Cirta and Milev each have native
8 m relief, with a separate original Numidian coast/plugin ocean. Both complete
records, 65 supported houses and original scenery share one private native
authority; original river/lake census remains zero. Actual GPU/source review
passes 10,524 checks, including 9,472 independent direct DEM relief samples,
14,207 fine coverage probes/zero mismatches and 986 original scenery contacts.
Native and Punic Africa-regression windows pass 26 each. Close inland views
keep all marine oceans disabled. Read
[NUMIDIA-NATIVE-LANDSCAPE.md](NUMIDIA-NATIVE-LANDSCAPE.md) and [RESUME.md](RESUME.md)
for exact source/cold/GPU/window proof and remaining gates. Next is eastern
Numidia: Calama and Thubursicum Numidarum sit between existing local windows.
Use preparation-v2 [7.6,35.7], whose census retains 20 records, three source
rivers and the entire original northern lake. Preparation-v1 [7.5,35.7] is a
retained data-only candidate with lake bounds extending beyond the east edge.
Neither preparation implements a detailed viewer or gameplay publication.

Earlier native viewers retain Punic Africa/Carthage, Tripolitania, eastern Cyrenaica/Siwa, Cyrenaica, Nubia/Kush, southern Egypt, Egypt delta/northern Nile, Levant/Cyprus, eastern,
central and western Anatolia, Aegean, western Greece, Adriatic, northern, southern
and central Italy, and Sicily. Historical results below remain retained evidence,
not the latest runtime revision. No area is a live gameplay cutover.

| Order | Work area | Required carryover |
|---|---|---|
| 1 | Central Italy: Roma, Ostia, Aricia, Neapolis and surroundings | Original city snapshots/IDs, native coast, original scenery and rivers |
| 2 | Southern peninsula: Calabria, Campania, Lucania, Apulia | Original coastline and settlement anchors, sandy/rocky shore distinction |
| 3 | Northern peninsula and Adriatic continuation | Existing northern terrain, Po drainage and all original settlement records |
| 4 | Greece: western mainland, Peloponnese, then Aegean | All original mainland/island coastlines, relief and records |
| 5 | Anatolia: west coast, central plateau, eastern coverage | All original terrain sections, river/material distinctions and records |
| 6 | Remaining original coverage | Resume the full inventory/coverage sweep in MIGRATION-PLAN.md, including Africa and the east; preserve all 25 source sections and every original record |

Each step handles source geometry first, native ground/ocean next, original
actors/scenery on the same height authority, then actual GPU comparison and
window/return checks. A saved parent grid does not finish a work area. Local
400 km rendering windows overlap geographically; they do not create additional
settlements or campaign state. Load only the active window and its bounded detail.

## Implementation

Northern follow-on: read [NORTHERN-NATIVE-COAST.md](NORTHERN-NATIVE-COAST.md).
Northern original-detail viewer, Ligurian native fine coast/ocean, original Alpine
relief/snow, 18 original lakes/levels/holes and all 17 source settlement records
are implemented and GPU-verified. Runtime presentation-v2 uses guarded native
parent-v4 and liguria-v1. Ancona/Conero Adriatic fine data is next preparation;
its viewer/authority/graphics checks precede Greece and Anatolia. No live cutover.

Southern Italy follow-on is implemented: read [SOUTHERN-NATIVE-COAST.md](SOUTHERN-NATIVE-COAST.md).
Open the new Southern Italy campaign entry/launcher for the original 18 records
and the fine Strait coast, including the dedicated Pellaro sandy beach and
Scilla rocky shoreline. Final southern presentation is v4, fine metadata v4 /
native geometry v3; central presentation v4 supports regional source/frame hooks.
Sicily detail-v6 is unchanged. Northern and Adriatic 100 m parents are now cold-
verified preparation, with detailed viewers/fine coasts next. No live cutovers.

Sicily remains in `sicily_native.tscn` with its approved native heights and water.
`native_region_trees.gd` promotes up to 256 nearby original tree anchors into the
plugin's real `Terrain3DInstancer`. The installed plugin demo supplies instancing
and LOD examples, rocks/crystals and a vegetation brush, but no tree asset pack.
Use the existing licensed olive/Scots pine GLBs and textured oak/pine/cypress/
ash/scrub geometry. Existing distant woodland and original seeds/habitat remain.
Palm proxies remain unchanged. Metre-baked tree vertices use explicit native
shader wind/height units and exclude the source-only `INSTANCE_CUSTOM` fade/shear.
Native mesh slots are installed contiguously per terrain, including when a tree
species was first encountered in another patch. Source proxies are restored on
zoom-out, travel/unload and shutdown.

`native_region.tscn` extends the accepted Sicily native renderer for central
Italy. The parent has 16 native regions at 100 m spacing. Three 25 m city patches
reuse the original saved Roma/Ostia/Aricia terrain in metre space. A separate
Ostia 8 m native coast uses the captured original signed coastline/shore type,
the original 25 m relief and Sicily's authored sand/cliff/submerged grading.
This grid interpolates source detail; it is not measured 8 m relief or bathymetry.
Its captured field/data perimeter blends to parent terrain over 500 m. Original
shore-side parity is checked inside that transition. Native ocean geometry uses
the close coast's 8 m clipmap; the parent ocean is used at wider zoom.

The original Roma snapshot retains 21 mesh parts, 600 instances, 121 grounded
architectural contacts and 5,442 support/wall vertices; Ostia/Aricia retain their
45-instance layouts. Original XZ coordinates and bases remain unchanged. The
regional consumer retains all 44 complete original settlement records, neutral
layouts elsewhere, original scenery/hydrology and ground habitat. Shared native
height queries place every consumer. These are visual consumers, not gameplay
or river-bank contact certification.

Launch `Open-Italy-Terrain3D.cmd` or `Open-Italy-Terrain3D-Fullscreen.cmd`, or use
the Italy entry in the existing campaign menu/settings. F11/button toggles
fullscreen; Escape restores the window before returning to campaign. The native
OS window retains minimize/maximize and waits for producer shutdown.

## Data and evidence

- Italy central parent `native-regions/italy_central-v1`: 4,356 cold comparisons,
  maximum height error 0.000121485 m.
- City terrain `italy-central-details-v2`: 6,075 cold comparisons,
  maximum 0.000053406 m.
- Ostia coast `ostia-native-coast-v2`: 4,489 cold comparisons,
  maximum 0.000003808 m.
- Southern parent `italy_south-v1`: 4,356 cold comparisons,
  maximum 0.000116476 m. Data only; no southern presentation/fine coast yet.
- Runtime presentation bindings: Sicily `detail-v6`, Italy
  `italy-central-presentation-v3`. Earlier manifests/data are retained.
- GPU records: `godot-prototype/evidence/terrain3d/native-expansion/`.
  Review-1 exposed cross-patch native mesh slot ordering and coarse Ostia ocean/
  old lowered-bed dependence. Review-2 fixed those; its two shore-side failures
  were 56 m from the captured-field boundary, inside its documented 500 m blend.
  The final review explicitly separates that transition from interior parity.
- Final review-3: 1,034 checks passed; 216 native Sicily tree instances across
  eight assets with zero sampled root-height error; all city XZ differences 0.
  Italy/Sicily native window checks: 26 each, passed. Final GPU/window/cold exits
  0; final logs contain no script, shader or renderer errors. Receipt binds
  261 inputs and all 43 original bookmarked water files remain unchanged.

Remaining: finish northern/Adriatic detailed presentation and remaining Italian
fine shores, then
Greece and Anatolia in the authorized order. Central Italy still needs detailed
river-bank/harbor contacts, remaining fine coasts, zoom/edge parity and gameplay
integration before cutover. The original FFT water bookmark remains authoritative
for the unchanged original campaign. No region is marked live by this document.
