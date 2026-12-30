# Mainland Italy migration block

29 December user steering: **do Italy as one block, separated by landmass**.
Mainland Italy now has one Implemented checkbox and one Approved checkbox in
the regional tracker. Sicily remains a separate, provisionally approved island.
Sardinia, Corsica and other islands retain their own entries. This is a tracking
and acceptance grouping; it does not require loading the whole peninsula at once.

Continue the actual original POC in place. Retain its camera, live features,
settlement identities, gameplay and shared terrain authority. Keep native terrain
residency bounded and preserve all existing source coverage. Do not replace the
original POC with the separate continuous renderer.

## Internal coverage witnesses

These retain the former work-area requirements inside one Italy block. They are
implementation/verification sections, not separate regional approval stops.

| Section | Required coverage | Current status |
| --- | --- | --- |
| Tiber / Roma / Ostia / Aricia | Cities, estuary, river, harbor approaches and Alban Hills | Ostia v33 passes 1,006 original-boot checks (219-input receipt), 395 rendered-land zoom checks (239-input receipt) and 48,394 resource checks (215-input receipt). Roma/Aricia integration, river presentation and outer seams remain pending |
| Remaining Latium | All 15 original anchors and remaining presentation/research records | Pending |
| Campania | Existing towns, volcanic relief, coast and inland connections | Pending |
| Etruria | Source towns, plateaus and coast | Pending |
| Central Apennines / central Adriatic | Passes, relief, valleys and both coast interfaces | Pending |
| Apulia / Lucania | Existing records and coastal/inland continuity | Pending |
| Calabria / mainland Messina shore | Source coastline, strait and Sicily-facing water | Pending |
| Northern Italy / Po plain | All existing records, plains, rivers and lakes | Pending |
| Alpine interfaces | Original mountain coverage, passes and neighbor joins | Pending |

Preserve the detailed anchor, height-section and historical wave inventories in
[the regional checklist](REGIONAL-QUALITY-CHECKLIST.md). None is omitted by merging
the top-level rows. Whole-Italy implementation remains unchecked until all coverage,
native land/water/cliff quality, appropriate vegetation, shared contacts, original
features, zoom/pan/orbit and neighbor travel requirements are verified. Approval
requires user acceptance of this Italy block.

## Current checkpoint and next action

The existing [Latium work record](POC-LATIUM-MIGRATION.md) is the first subsection
of this Italy block. Its sealed five-view baseline and seven-donor audit remain
valid for their scope. Do not rename or regenerate historical proof files or
immutable runtime manifests just to reflect this new grouping.

The user requested TreeGen Studio research **first**. That initial assessment is
complete in [the research record](TREEGEN-STUDIO-RESEARCH.md): promising asset
source, untested on this project's Godot version, with a stock LOD controller
that switches visibility abruptly. No add-on is installed or adopted.

Current implementation: `ostia-shared-v2` provides two native support regions at
16 m spacing, fitting the installed grid at the shared Sicily origin. It is not
the authoritative surface: a sub-cell comparison rejects its shoreline changes.
`ostia-detail-v1` instead retains the complete original **8 m** height field for
native shader geometry and shared CPU queries. Qualification passes 48,394 checks,
zero sampled sign changes and less than 0.00001 m maximum donor difference.
V33 adds a dry-land mask to native water using that same field. Its real-boot
verification passes 1,006 checks with a sealed 219-input receipt; estuary, Etna
and return captures were inspected. The calibrated rendered-land isolation probe
passes 395 checks at 22 poses / 44 frames from 1.4 to 2,800 km, sealed and
re-verified against 239 inputs. The paused test now applies the original world's
distance-dependent clipping policy at each pose; its three failed earlier runs
are retained. Production v33 is unchanged by that test repair.
V31's missing water and coast coroutine error, and V32's
water over dry lowland, remain diagnostic history. Visual quality, river/estuary
details and outer seams remain open. Continue remaining Italy sections within
this block; a local witness does not complete the peninsula.
