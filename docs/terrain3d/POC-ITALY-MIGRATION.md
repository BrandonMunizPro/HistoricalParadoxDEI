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
| Tiber / Roma / Ostia / Aricia | Cities, estuary, river, harbor approaches and Alban Hills | Pushed V49 Roma/Ostia integration and water repair pass 1,148 original-boot travel checks (297-input receipt). Working V51 optimization passes 301 controlled performance/material checks: about 25 to 36 FPS at Roma, 1.44 million identical ground pixels (295 inputs). Coast-cache camera comparison passes 327 checks at 12 poses with identical pixels (315 inputs). North shoreline quality needs live-source diagnosis; full ground/zoom/feature coverage remains open. Aricia source/provider/three-cell atlas and 4,096 GPU field samples are prepared only; lake cutouts/levels and original-scene activation remain pending. |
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

Active v35 repairs the sharp west water shading boundary while retaining the
native ocean clipmap and original 8 m dry-land mask. Its original-boot 269 checks
pass, with five views and a sealed/re-verified 222-input receipt. Native Sicily
near-water shader identity/parameters are restored after travel. The independent
resource-only state regression covers distant-to-near travel and current clipmap
tracking. West, estuary and Sicily-return captures were inspected.

The terrain frontier remains a blocker: the v33 original-outside-provider audit
finds exposed differences up to 15.5752 m east and 23.9385 m north. Its submerged
height comparisons have separate legacy-clamp semantics. A resource-only check
also rejects simply loading the existing 100 m native parent: two edges still
disagree (up to 82.6385 m). The old Ostia 25 m donor covers only 12.8 km. Next
qualify the actual original neighboring height/coast sources and author a joined
frontier that preserves the interior and shared authority, then extend coverage.

30 December checkpoint: Ostia's fixed 512 m frontier now joins the actual original N41E12 source rather than a donor parent. Resource qualification passes 9,673 checks. The V39 actual-original-camera pan proof passes 403 checks and 9,096 visible land witnesses with zero missing pixels, sealed and re-verified against 247 inputs. Source normals pass 33,288 resource checks. V43 close material comparison passes 381 checks, nine colour witnesses and maximum RGB difference 0.01975944, with a sealed/re-verified 269-input receipt. V40/V42 failures remain diagnostic history. V44 refines the identified GPU inverse-projection error; all 4,096 GPU field samples pass unchanged 2 m position / 0.25 m height and exact classification limits (resource fixture, not original-boot coverage). V44 original-boot material passes 381 checks (269-input receipt) and pan passes 430 checks / 9,096 visible witnesses / zero missing pixels (274 inputs); its 4,096-point GPU resource fixture has a sealed 264-input receipt. Roma original-source qualification passes 10,527 checks, and its support plus two-cell Ostia/Roma atlas are cold verified, but Roma has no active runtime provider yet. See [the live checkpoint](RESUME.md) and retained evidence READMEs for exact source/report boundaries. Whole Italy stays incomplete and unapproved. Next finish current-revision regression, then activate Roma through the same bounded terrain owner.
