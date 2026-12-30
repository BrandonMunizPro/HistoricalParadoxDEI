# Regional POC quality and plugin migration checklist

29 December 2026 latest user steering: **mainland Italy as one block, separated
by landmass**, after provisional Sicily approval. Research TreeGen Studio first;
the [initial assessment](TREEGEN-STUDIO-RESEARCH.md) is now complete. Preserve all
former Italian subregion coverage as internal witnesses, not approval stops.
**Target correction: edit the original POC launched by
`.\godot-prototype\run.ps1 -View etna` in place.** Bring the working plugins from
the other builds into that game, region by region. Separate-build completion
does not check off a POC region. See [the corrected target](POC-IN-PLACE-MIGRATION.md).
Track implementation separately from user approval for each geographic region.
This supersedes the earlier Italy-first and Thrace-first next actions.
Existing migration contracts, runtime manifests and completed evidence remain valid
for their recorded scope. This is an acceptance tracker, not a runtime manifest.

## Region implementation and approval tracker

**Implemented** means the complete regional quality work is integrated in the
actual original POC and verified against gates A-E below, with evidence linked.
**Approved** means the user has reviewed and accepted that regional result (gate F).
An unchecked implementation box can mean partial implementation; it does not erase
existing native terrain coverage. Prior acceptance of Sicily water is retained as
component acceptance in the donor build, not approval or implementation of the
requested in-place POC migration. On 29 December the user provisionally approved
the current Sicily POC to proceed to other regions, while explicitly retaining
severe vegetation pop-in as unfinished work. That exception is recorded below.

This is the main status table. The detailed inventories later in this file are
supporting coverage lists. Names are geographic work areas, not political borders;
settlement identity and source geography remain authoritative. Italy has one
top-level implementation/approval row, with its internal sections retained in
[the Italy block](POC-ITALY-MIGRATION.md). Grouping does not change runtime residency.

| Region | Implemented | Approved | Progress / evidence |
| --- | --- | --- | --- |
| **Sicily - FIRST** | [x] | [x] Provisional | User approved the current build for now to proceed on 29 December. Vegetation pop-in remains explicitly unresolved. Preserve v21/v26/v30 evidence. [Approval and exception](POC-SICILY-APPROVAL.md), [current checkpoint](RESUME.md). |
| Sicily zoom and land visibility repair | [x] | [x] Provisional | Included in current-build approval. v30: 70,212 active-scene checks, 509 rendered-land checks, zero missing sampled land points, clean exits and two sealed 221-input receipts. [Scope and limitations](POC-SICILY-ZOOM-CONTINUITY.md). |
| Sicily vegetation refinement | [x] | [ ] | Higher-detail trees/shrubs and regional groves render through Terrain3D in the original POC. v26: 184,253 passing assertions, six views, clean console/exit and re-verified 193-input receipt. [Scope, captures and limitations](POC-SICILY-VEGETATION.md). User review remains open. |
| Vegetation transition quality follow-up | [ ] | [ ] | User still reports severe pop-in on RTX 3060. Audit loading, visibility cutoffs and LOD transitions; measure on this hardware. Deferred with permission to continue regions, not accepted as solved. [Issue and acceptance](POC-SICILY-APPROVAL.md). |
| **Mainland Italy — ONE BLOCK** | [ ] | [ ] | Covers Tiber/Latium, Campania, Etruria, central Apennines/Adriatic, Apulia, Lucania, Calabria, northern Italy/Po and Alpine interfaces. Initial Ostia v33 passes 1,006 original-boot, 395 rendered-land zoom and 48,394 field-resource checks with sealed receipts. V35 west-water join/Sicily return passes 269 checks (222-input receipt). V39 frontier pan passes 403 checks / 9,096 visible land witnesses (247-input receipt); fixed source join passes 9,673 resource checks. V43 close material comparison passes 381 checks (269-input receipt). V44 corrects GPU coordinate drift; all 4,096 field samples pass fixed position/height/classification bounds, with actual-boot material 381 / pan 430 passing checks and sealed receipts. Roma source/support/atlas are prepared only; Roma/Aricia, remaining coverage, river/vegetation and visual acceptance remain open. [Italy coverage and next action](POC-ITALY-MIGRATION.md). All original anchor requirements below remain in scope. |
| Aeolian Islands | [ ] | [ ] | Existing paired witness; regional quality remains open. |
| Sardinia | [ ] | [ ] | Existing paired witness; regional quality remains open. |
| Corsica | [ ] | [ ] | Existing audit includes a hard material boundary; remains open. |
| Balearic Islands | [ ] | [ ] | Regional quality implementation/review pending. |
| Malta / Gozo / Comino | [ ] | [ ] | Existing paired witness; regional quality remains open. |
| Other existing Mediterranean islands | [ ] | [ ] | Census all remaining source islands; no omitted small islands. |
| Illyria | [ ] | [ ] | Existing paired witness; canopy/coast quality remains open. |
| Epirus | [ ] | [ ] | Regional quality implementation/review pending. |
| Istria / northern Adriatic | [ ] | [ ] | Existing paired witness; canopy/coast quality remains open. |
| Macedonia / Thasos | [ ] | [ ] | Existing audit includes repeated pale rock rows; remains open. |
| Thessaly | [ ] | [ ] | Regional quality implementation/review pending. |
| Mainland Greece | [ ] | [ ] | Regional quality implementation/review pending. |
| Peloponnese | [ ] | [ ] | Regional quality implementation/review pending. |
| Aegean Islands | [ ] | [ ] | Regional quality implementation/review pending. |
| Crete | [ ] | [ ] | Existing paired witness; regional quality remains open. |
| Western Anatolia | [ ] | [ ] | Regional quality implementation/review pending. |
| Central Anatolian plateau | [ ] | [ ] | Regional quality implementation/review pending. |
| Eastern Anatolia / Taurus | [ ] | [ ] | Regional quality implementation/review pending. |
| Pontus / northern Anatolia | [ ] | [ ] | Existing paired witness; shore/material quality remains open. |
| Levant | [ ] | [ ] | Regional quality implementation/review pending. |
| Cyprus | [ ] | [ ] | Regional quality implementation/review pending. |
| Egypt / Nile delta | [ ] | [ ] | Regional quality implementation/review pending. |
| Nile valley / southern Egypt | [ ] | [ ] | Regional quality implementation/review pending. |
| Egyptian oases / Siwa | [ ] | [ ] | Regional quality implementation/review pending. |
| Nubia / Kush | [ ] | [ ] | Regional quality implementation/review pending. |
| Cyrenaica | [ ] | [ ] | Regional quality implementation/review pending. |
| Tripolitania | [ ] | [ ] | Regional quality implementation/review pending. |
| Punic Africa | [ ] | [ ] | Regional quality implementation/review pending. |
| Numidia | [ ] | [ ] | Regional quality implementation/review pending. |
| Mauretania / Maghreb | [ ] | [ ] | Include eastern, central, western and Tingitana presentations. |
| Western Sahara sections | [ ] | [ ] | Preserve current source bounds and oasis records. |
| Central Sahara sections | [ ] | [ ] | Preserve current source bounds and oasis records. |
| Iberia | [ ] | [ ] | Mediterranean coast, interior and Atlantic subpasses required. |
| Gaul | [ ] | [ ] | Regional quality implementation/review pending. |
| Western Alpine joins | [ ] | [ ] | Verify continuity with northern Italy and Gaul. |
| Britain / Ireland | [ ] | [ ] | Regional quality implementation/review pending. |
| Northwest Europe | [ ] | [ ] | Regional quality implementation/review pending. |
| Central Europe | [ ] | [ ] | Regional quality implementation/review pending. |
| Northeast Europe | [ ] | [ ] | Regional quality implementation/review pending. |
| Thrace / Bosporus | [ ] | [ ] | Existing paired witness; shoreline quality remains open. |
| Danube corridor | [ ] | [ ] | Regional quality implementation/review pending. |
| Western Black Sea | [ ] | [ ] | Existing paired witness; shoreline quality remains open. |
| Northwestern Black Sea | [ ] | [ ] | Existing paired witness; shoreline quality remains open. |
| Crimea / Kerch / Taman | [ ] | [ ] | Existing paired witness; shoreline quality remains open. |
| Pontic / Eurasian steppe | [ ] | [ ] | Regional quality implementation/review pending. |
| Kerch-to-Pityus coastal join | [ ] | [ ] | Existing audit includes repeated pale rock rows; remains open. |
| Caucasus | [ ] | [ ] | Existing coastal witness; regional quality remains open. |
| Mesopotamia | [ ] | [ ] | Regional quality implementation/review pending. |
| Western Iran | [ ] | [ ] | Regional quality implementation/review pending. |
| Iran / Afghanistan | [ ] | [ ] | Regional quality implementation/review pending. |
| Arabia | [ ] | [ ] | Regional quality implementation/review pending. |
| Existing Central Asian coverage | [ ] | [ ] | Current campaign bounds only; regional census required. |
| Western Indus / Gandhara / Indian frontier | [ ] | [ ] | Current campaign bounds only; regional census required. |

## Sicily implementation and approval checklist

The actual POC integration is the checklist below. The older component table
after it records donor-build work only and does not check off the requested POC.

| POC Sicily requirement | Implemented | Approved | Evidence / next action |
| --- | --- | --- | --- |
| Original POC remains the actual game and launch destination | [x] | [ ] | Original `campaign_boot.tscn` / `world.tscn` boot, original visible world/camera and live node IDs verified. No launcher redirection or replacement viewport. [Passing actual-boot receipt, 98 checks](../../godot-prototype/evidence/terrain3d/poc-sicily-in-place/2026-12-28T21-12-10/receipt-v2/receipt.json). Earlier diagnostic failures remain preserved. |
| Plugin land, shoreline and cliffs in the POC | [x] | [ ] | Native parent/fine ground and cliffs verified in the original world across towns, capes and camera orbits. [Evidence](POC-SICILY-REVIEW.md). |
| Accepted plugin water integrated with POC coast | [x] | [ ] | Native near-shore response and continuous middle/overview water verified, including zoom-out and return. [Evidence](POC-SICILY-REVIEW.md). |
| Original detail, all 15 identities, features and state retained | [x] | [ ] | Original node IDs/layouts, 15 identities, 628 town contacts, Catana offsets, UI and development state verified. [Evidence](POC-SICILY-REVIEW.md). |
| Whole Sicily verified via the original POC command | [x] | [ ] | Final v21 actual-boot smoke and linked regional/water/UI/reference evidence passed; user approval remains open. [Evidence](POC-SICILY-REVIEW.md). |

### Historical donor-build components, not POC completion

Historical scope: these rows record the accepted donor ocean/shore look and
subsequent separate-build work. They are reusable reference components, not
implementation or approval of the original POC migration.

| Sicily component | Implemented | Approved | Current evidence / remaining work |
| --- | --- | --- | --- |
| Native ground/ocean and accepted coast/water baseline | [x] | [x] | Prior accepted Sicily baseline recorded in RESUME; preserve it. Approval applies to that baseline only. |
| Etna exposed perimeter repair | [x] | [ ] | [Repair evidence](ETNA-PERIMETER-REPAIR.md): 206 GPU, 31 window and 58 travel checks; no separate user approval recorded for this repair. |
| POC sun direction / camera-scaled woodland shadows | [x] | [ ] | [First quality pass](SICILY-QUALITY-PASS-2026-12-28.md): 38 isolation/conversion checks and matched GPU evidence; accepted native energy/color/environment retained. |
| Inland automatic grass/cliff blend with protected Etna treatment | [x] | [ ] | Repeated pale rock rows removed in the interior witness; original Etna and fine-coast materials retained. Final capture audit: 373 checks. This does not certify all ground materials. |
| Fine-coast -> coarse-interior native instance retirement | [x] | [ ] | 20 targeted GPU checks; clear instance batches before region removal. Earlier failed shutdown logs retained. Broader lifecycle certification remains separate. |
| Source/native Sicily identity census | [x] | [ ] | All 15 presentation records match ID/name/coordinates/status, including two approved anchors. Placement and interaction still require verification. |
| Whole-island plugin coastline / beaches / cliffs | [x] | [ ] | New 12 parent + 49 coastal native regions integrated; protected Taormina/Etna detail. 2,622 cold / 3,906 source / 49 seam checks; 40 additional GPU checks and final images inspected. Authored shelf and distant LOD limits documented. |
| POC-level inland relief / ground materials | [x] | [ ] | Original inland relief/protected Etna core retained; source slope treatment and eight matched final views inspected. PBR/color preference remains for user review. |
| POC-level woodland / canopy / shadows | [x] | [ ] | Source layout, native tree detail and POC sun/shadow range retained. Final views inspected; measured close/regional median 28.531 / 20.033 ms, p95 33.069 / 25.637 ms. |
| Catana / Akragas and every existing Sicily reference | [x] | [ ] | All 15 source town identities/contacts, approved native picking and original eligibility pass in 249 GPU checks; 87 UI/window checks. Existing native policy excludes unsafe footprints. Sicily has no configured construction/farm/harbor sockets in the original model; isolated six-site building-save roundtrip passes. |
| Island perimeter / interior / Strait continuity | [x] | [ ] | 25 routing / 249 feature-contact-travel / 40 perimeter / 58 fine-stream / 10 actual-boot checks pass; 16 orbit poses and native-only camera/world travel. Final matched and additional images inspected. |
| Complete Sicily in the separate build only | [x] | [ ] | Historical donor-build scope. The user's requested original-POC migration is unfinished and cannot be checked off from this evidence. |

## Two references

- Actual POC game to edit and validate: `.\godot-prototype\run.ps1 -View etna`.
  Etna is its starting camera, not the geographic limit of the original map.
- Plugin coast, water and cliff reference: Sicily in
  `.\Open-Continuous-Campaign.cmd`. That launcher currently starts at Pellaro;
  inspect Sicily and its shores in that same campaign.

Preserve POC landscape detail, settlement layout and identities, vegetation,
materials, lighting readability and existing game behavior. Use the accepted
Sicily native Terrain3D and ocean pipeline for replacement ground, coastal
geometry, rocky cliffs, beaches and water. Sicily establishes rendering quality;
Latium retains its own source geography, relief and appropriate shore types.
Changing a cliff texture alone does not satisfy plugin cliff migration.
The ocean is a separate water system; Terrain3D owns the land geometry.
Keep one visible ground owner and matching shared height/query authority.
Integrate the plugins into the POC region by region; retain its game and remaining
regions. Do not substitute the separate build or create another launcher.

## How an area is checked off

Every whole-region row starts open for this renewed quality pass. Existing terrain coverage,
Etna's verified seam repair and accepted Sicily water do not certify whole-region
visual or gameplay completion. Tables below overlap: work areas, physical sources,
native presentations and camera witnesses are different inventories, not additive
region counts. Checking one witness does not check off an entire province.

Use these gates for each area, with dated evidence links beside each completed box:

- [ ] A: POC and existing native before captures, same absolute camera, GPU,
  viewport and FOV; source coast, settlement census and save baseline recorded.
- [ ] B: Actual plugin ground and cliffs preserve the source silhouette and
  relief; no coarse stair-step outline, holes or conspicuous repeated rock rows.
- [ ] C: Sicily-quality native water, source-aligned coastline and graded
  sandy/rocky transitions; check surf, depth, estuaries and harbor approaches.
- [ ] D: POC-level ground detail, canopy/shadow mass, vegetation placement and
  lighting readability; inspect close, regional and distant views.
- [ ] E: Shared visible/query surface, picking, foundations, roads, farms, ports,
  IDs, menus and saves preserved; cold/warm loading and neighbor travel checked.
- [ ] F: New matched GPU after images and pitch/yaw orbits inspected; measured
  performance recorded; user visual acceptance recorded before final check-off.

For inland areas, retain a written water/cliff applicability decision and test
any actual rivers/lakes instead of manufacturing a coastline. Frozen terrain
changes require a new derivative revision; never overwrite completed evidence.
No row is live or accepted merely because its checkbox exists.

## Next landmass block after Sicily: mainland Italy

One implementation/approval block. The initial Tiber / Ostia work below is an
internal witness; all remaining Italian sections stay in scope. See
[the complete coverage list](POC-ITALY-MIGRATION.md).

- [ ] Capture Roma -> Tiber corridor -> Ostia estuary/coast -> Aricia/Alban Hills
  in both references before implementation, using new evidence paths.
- [ ] Establish one source-aligned Ostia shore/estuary witness with native water
  and plugin coastal land; include an actual rocky/cliff witness where source
  geography warrants one. Preserve low sandy shores rather than adding cliffs.
- [ ] Match the POC's inland detail, woodland and lighting in the same work area.
- [ ] Prove shared contacts, port access, camera orbit and adjacent terrain seams.
- [ ] Inspect this initial section at POC detail and Sicily coast/water/cliff
  quality, then continue the rest of mainland Italy within the same block.

Approved-anchor checklist (other presentation/research records still require census):

| Accepted | Work area | Settlement | Existing identity key |
| --- | --- | --- | --- |
| [ ] | 01-tiber-pilot | Roma | `roma` |
| [ ] | 01-tiber-pilot | Ostia | `ostia` |
| [ ] | 01-tiber-pilot | Aricia | `aricia` |
| [ ] | 02-latium | Tibur | `tibur` |
| [ ] | 02-latium | Praeneste | `praeneste` |
| [ ] | 02-latium | Norba | `norba` |
| [ ] | 02-latium | Tarracina | `tarracina` |
| [ ] | 02-latium | Antium | `antium` |
| [ ] | 02-latium | Lanuvium | `lanuvium` |
| [ ] | 02-latium | Anagnia | `anagnia` |
| [ ] | 02-latium | Fregellae | `fregellae` |
| [ ] | 02-latium | Arpinum | `arpinum` |
| [ ] | 02-latium | Setia | `setia` |
| [ ] | 02-latium | Formiae | `formiae` |
| [ ] | 02-latium | Minturnae | `minturnae` |
| [ ] | 02-latium | Diana at Nemi | `diana-nemi` |
| [ ] | 02-latium | Tusculum | `tusculum` |
| [ ] | 02-latium | Velitrae | `velitrae` |

## All geographic work areas from the approved plan

Sicily is provisionally approved; mainland Italy is the next single block.
Rows below preserve original wave IDs and detailed coverage, not independent
Italian approval regions. Local witnesses remain necessary within the Italy block.

| Accepted | Wave | Area and subregions | Required scope |
| --- | --- | --- | --- |
| [ ] | 01 | Tiber corridor: Roma → Ostia → Aricia | 3 approved anchors; city, harbor, rural district, river and coastal handoff |
| [ ] | 02 | Remaining Latium and southern coastal interface | 15 approved anchors; hilltops, inland towns, coast and valley connections |
| [ ] | 03 | Campania: Capua → Neapolis/Cumae → Nola/Pompeii → Maleventum/Poseidonia | 7 approved anchors; dense coastal development, volcanic relief and inland transitions |
| [ ] | 04 | Etruria, central Apennines and central Adriatic | 8 approved anchors; plateaus, ports, passes and cross-peninsula continuity |
| [ ] | 05 | Remaining southern Italy: Apulia → Lucania → Calabria / Messina shore | Every existing research/presentation record; coastal/inland continuity and channel navigation |
| [ ] | 06 | Sicily: Catana/Etna → interior → Akragas → west | 2 approved anchors plus all existing references; volcanic slopes, island coast and ports |
| [ ] | 07 | Northern Italy, Po plain and Alpine interfaces | Plains, river network, mountain passes, border joins and all existing records |
| [ ] | 08 | Western/central Mediterranean islands: Sardinia, Corsica, Balearics and smaller islands | Island footprints, straits and harbor approach; no lost small islands |
| [ ] | 09 | Illyria/Epirus → Macedonia/Thessaly → mainland Greece/Peloponnese → Aegean/Crete | Rugged coasts, islands, Greek settlements and shared border transitions |
| [ ] | 10 | Anatolia: west coast → plateau → Taurus/Pontic ranges | All existing local settlements/references and terrain-driven materials |
| [ ] | 11 | Levant and Cyprus | Coastal towns, inland transitions, island joins and appropriate vegetation |
| [ ] | 12 | Egypt: delta → Nile valley → Nubia/Kush | Floodplain, river levels, arable strips, oases and desert settlements |
| [ ] | 13 | Africa: Cyrenaica → Tripolitania → Punic Africa → Numidia/Mauretania → existing Sahara sections | Every existing African section and oasis reference; no generic green biome |
| [ ] | 14 | Iberia | Mediterranean coast, interior and Atlantic; preserve joins with islands/Africa |
| [ ] | 15 | Gaul → western Alpine joins → Britain/Ireland → northwest Europe | Forest/agricultural terrain, coasts and long-distance camera jumps |
| [ ] | 16 | Central/northeast Europe → Thrace/Danube → Pontic coast/steppe → Caucasus | Large river systems, mixed biomes and existing source fallback tracking |
| [ ] | 17 | Mesopotamia → western Iran → Iran/Afghanistan → Arabia | River plains, arid ranges, oasis contexts and southern coverage |
| [ ] | 18 | Central Asian coverage → western Indus/Gandhara/Indian frontier | All existing eastern terrain sections and references within current bounds |

- [ ] Wave 00 shared foundation regression: existing features, coordinates,
  terrain queries, water system, bounded streaming and save compatibility.
- [ ] Wave 19 final world continuity sweep: no unassigned geographic records,
  missing source sections, forgotten small islands or untested regional joins.

## Every original physical height section

Read from the current data directories, cross-checked against the frozen migration
inventory. These are source sections, not claims of native coverage or quality.
Italy's initial local terrain is tracked by the work-area and settlement tables
above; this binary-section inventory does not replace it.

| Accepted | Physical source section |
| --- | --- |
| [ ] | `africa_cyrenaica` |
| [ ] | `africa_maghreb_east` |
| [ ] | `africa_maghreb_west` |
| [ ] | `africa_nubia` |
| [ ] | `africa_sahara_central` |
| [ ] | `africa_sahara_west` |
| [ ] | `africa_tripolitania` |
| [ ] | `alpine` |
| [ ] | `anatolia` |
| [ ] | `arabian_plateau` |
| [ ] | `balkans` |
| [ ] | `britannia` |
| [ ] | `egypt` |
| [ ] | `eurasian_steppe` |
| [ ] | `europe_central` |
| [ ] | `europe_northeast` |
| [ ] | `europe_northwest` |
| [ ] | `gaul` |
| [ ] | `hispania` |
| [ ] | `indus_west` |
| [ ] | `iran_afghanistan` |
| [ ] | `levant` |
| [ ] | `mediterranean_islands` |
| [ ] | `mesopotamia_iran_west` |
| [ ] | `pontic_caucasus` |

## Every existing native detail catalog entry

Source: [detail-catalog-v1.json](../../godot-prototype/data/terrain3d/continuous-base/detail-catalog-v1.json). These entries are
implementation references; no catalog completion or cutover flags are changed.

| Accepted | Catalog ID | Existing scene |
| --- | --- | --- |
| [ ] | `adriatic` | `res://native_adriatic.tscn` |
| [ ] | `aegean` | `res://native_aegean.tscn` |
| [ ] | `anatolia_central` | `res://native_anatolia_central.tscn` |
| [ ] | `anatolia_east` | `res://native_anatolia_east.tscn` |
| [ ] | `anatolia_west` | `res://native_anatolia_west.tscn` |
| [ ] | `central_maghreb` | `res://native_central_maghreb.tscn` |
| [ ] | `cyrenaica` | `res://native_cyrenaica.tscn` |
| [ ] | `egypt` | `res://native_egypt.tscn` |
| [ ] | `egypt_south` | `res://native_egypt_south.tscn` |
| [ ] | `greece` | `res://native_greece.tscn` |
| [ ] | `levant` | `res://native_levant.tscn` |
| [ ] | `north` | `res://native_north.tscn` |
| [ ] | `nubia` | `res://native_nubia.tscn` |
| [ ] | `numidia_east` | `res://native_numidia_east.tscn` |
| [ ] | `numidia` | `res://native_numidia.tscn` |
| [ ] | `punic_africa` | `res://native_punic_africa.tscn` |
| [ ] | `siwa` | `res://native_siwa.tscn` |
| [ ] | `south` | `res://native_south.tscn` |
| [ ] | `tingitana` | `res://native_tingitana.tscn` |
| [ ] | `tripolitania` | `res://native_tripolitania.tscn` |
| [ ] | `western_maghreb` | `res://native_western_maghreb.tscn` |

## Existing named GPU review witnesses

Keep all previous camera evidence. Add Sicily and then Italy/Latium matched witnesses in a new
revision; this list of previous captures does not cover all campaign geography.

| Accepted | Witness | Review ID |
| --- | --- | --- |
| [ ] | Etna / Sicily | `etna` |
| [ ] | Eastern Thrace / Bosporus | `thrace` |
| [ ] | Western Illyria | `illyria` |
| [ ] | Northern Adriatic / Istria | `istria` |
| [ ] | Northern Anatolia / Black Sea | `pontus` |
| [ ] | Western Black Sea | `blacksea-west` |
| [ ] | Northwestern Black Sea | `blacksea-northwest` |
| [ ] | Crimea / Kerch / Taman | `crimea` |
| [ ] | Caucasian Black Sea coast | `caucasus` |
| [ ] | Kerch-to-Pityus coastal join | `coastal-join` |
| [ ] | Aeolian connection | `aeolian` |
| [ ] | Sardinia | `sardinia` |
| [ ] | Corsica | `corsica` |
| [ ] | Malta / Gozo / Comino | `malta` |
| [ ] | Crete | `crete` |
| [ ] | Macedonia / Thasos | `macedonia` |
| [ ] | Close / distant water review at Pellaro | `water` |

## Inventory and checkpoint

Inputs read on 28 December; existing counts remain historical inventory counts,
not a new runtime census. Frozen inventory: 35 approved anchors,
581 presentation records and 687 research references.
Research-only, uncertain, excluded and missing-coordinate records keep their status.
All must be reconciled per work area; approved anchors alone are insufficient.

Original checklist-construction checkpoint (historical): 18 geographic plan rows, 25 current physical
sections, 21 native detail entries, 17 existing GPU witnesses and
18 approved Latium/Tiber anchors.
No rendering, terrain, assets, manifests, identities, saves or completed GPU
evidence changed in this documentation checkpoint. No new visual check passes.

Historical correction: the user corrected the implementation destination to the
original POC. Sicily's completion claim is withdrawn for that target and its
Implemented checkbox is reopened. Sicily Implemented is now checked from actual-POC verification; all regional Approved boxes remain open. The separate-build [gallery](../../godot-prototype/evidence/terrain3d/sicily-coast-2026-12-28/final_v1/review.html),
[milestone](SICILY-COAST-2026-12-28.md) and 342-binding receipt remain historical
donor-build evidence only; their passing checks do not demonstrate POC integration.

Next concrete action: user review of the completed Sicily implementation via `.\godot-prototype\run.ps1 -View etna`. See [review evidence](POC-SICILY-REVIEW.md). Approved remains unchecked; Italy/Latium follows Sicily in the authorized plan.
