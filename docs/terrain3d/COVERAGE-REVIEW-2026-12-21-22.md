# Independent terrain review: 21–22 December 2026

23 December: [Etna perimeter repair](ETNA-PERIMETER-REPAIR.md) closes the exposed
rectangle found by the comparison. Other regional appearance issues remain open.

**22 December visual audit:** [comparison with the original POC](POC-VISUAL-COMPARISON-2026-12-22.md)
finds material visual mismatches. The coverage checks below remain coverage
evidence; they do not certify matching appearance. The audit includes a browser
gallery of 17 matching-camera image pairs and the regional findings.

The work below followed the coverage-first priority; the newer visual audit now
pauses expansion for comparison and identified repairs. The coastal join between
Kerch and Pityus is implemented and its
regional GPU checks pass. This guide separates the actual verification dates from
the dates when batches were committed or pushed.

## Open an area yourself

From PowerShell in the repository root, use the existing continuous-map launcher:

```powershell
.\Open-Continuous-Campaign.cmd --review-area=coastal-join
```

Replace `coastal-join` with any review ID below. This opens the same continuous
campaign, camera and UI at a named location. It adds no standalone viewer or new
launcher, changes no settlement identities and leaves the normal launch unchanged
when the optional argument is absent. Most new towns are research records, so they
are not listed by the approved-settlement search; these shortcuts avoid that issue.
Close the current map before launching the next shortcut so only one renderer runs.

Use WASD/arrows to pan, the wheel to zoom, right drag to orbit, Q/E to rotate and
F11 for fullscreen. Home returns to the overview. Settings can show research
reference markers. Allow the loading cover to clear before judging a location.
Pan beyond the initial point: each shortcut is a starting camera, not the whole
region. Town locations retain their original coordinates.

## Completed on 21–22 December

These are nine geography milestones: eight regional expansions plus the coastal
join. Forty-six original research records gained regional routes, reducing
basic-only presentation records from **189 to 143**. The join adds geography and
does not add another settlement to that count.

| Verified | Area and places to inspect | Review ID / starting point | GPU evidence |
| --- | --- | --- | --- |
| 21 Dec | Eastern Thrace/Bosporus: Byzantium, Chalcedon, Perinthos, Bisanthe, Kypsela, Doriskos, Kabyle, Apollonia Pontica, Mesembria, Odessos | `thrace`: Byzantium, 28.98 E / 41.01 N | [108 checks](THRACE-NATIVE-COVERAGE.md) |
| 21 Dec | Western Illyria: Epidamnos, Apollonia, Oricum, Lissos, Scodra, Rhizon, Olcinium, Byllis, Antipatrea | `illyria`: Scodra, 19.512 E / 42.068 N | [464 checks](ILLYRIA-NATIVE-COVERAGE.md) |
| 21 Dec | Northern Adriatic/Istria and inland connection: Nesactium, Emona, Segestica | `istria`: Nesactium, 13.968 E / 44.914 N | [671 checks](ISTRIA-NATIVE-COVERAGE.md) |
| 21 Dec | Northern Anatolian/Black Sea coast: Heraclea Pontica, Tios, Amastris, Sinope, Amisos | `pontus`: Heraclea, 31.42 E / 41.29 N | [79 checks](PONTUS-NATIVE-COVERAGE.md) |
| 21 Dec | Western Black Sea/Lower Danube: Kallatis, Tomis, Histria | `blacksea-west`: Tomis, 28.638 E / 44.173 N | [67 checks](BLACK-SEA-WEST-NATIVE-COVERAGE.md) |
| 21 Dec | Northwestern Black Sea: Tyras and Olbia | `blacksea-northwest`: Black Sea Olbia, 31.905857 E / 46.692386 N | [2,272 checks](BLACK-SEA-NORTHWEST-NATIVE-COVERAGE.md) |
| 22 Dec | Crimea/Kerch/Taman: Panticapaeum, Nymphaeum, Myrmekion, Tyritake, Kimmerikon, Theodosia, Tauric Chersonesos, Kerkinitis, Phanagoria, Gorgippia, Hermonassa | `crimea`: Panticapaeum, 36.47 E / 45.35 N | [2,206 checks](CRIMEA-NATIVE-COVERAGE.md) |
| 22 Dec | Caucasian Black Sea coast: Pityus, Dioscurias, Phasis | `caucasus`: Dioscurias, 41.02 E / 43.0 N | [63 checks](CAUCASUS-COAST-NATIVE-COVERAGE.md) |
| 22 Dec | Kerch-to-Pityus regional-detail join: former basic-land gaps at 38.2 E / 44.65 N, 39.1 E / 44.2 N, 39.4 E / 43.9 N; travel Gorgippia toward Pityus/Dioscurias and back | `coastal-join`: 39.1 E / 44.2 N | [1,523 checks, 1,412 land-route probes](KERCH-PITYUS-NATIVE-COVERAGE.md) |

The evidence links contain exact report and screenshot paths. Verification includes
source/terrain reload checks, original records, native rendered/query agreement,
water distance policy and regional travel. Larger assertion counts often reflect
checking every original lake vertex; they are not visual-quality ratings.

Open recorded captures directly: [Thrace/Byzantium](../../godot-prototype/evidence/terrain3d/thrace-coverage/2026-12-21T12-17-56/byzantium.png),
[Illyria/Scodra](../../godot-prototype/evidence/terrain3d/illyria-coverage/2026-12-21T13-53-15/scodra.png),
[Istria/Emona](../../godot-prototype/evidence/terrain3d/istria-coverage/2026-12-21T14-54-33/emona.png),
[Pontus/Amisos](../../godot-prototype/evidence/terrain3d/pontus-coverage/2026-12-21T15-16-11/amisos.png),
[western Black Sea/Tomis](../../godot-prototype/evidence/terrain3d/blacksea_west-coverage/2026-12-21T15-56-02/tomis.png),
[northwestern Black Sea/Olbia](../../godot-prototype/evidence/terrain3d/blacksea_northwest-coverage/2026-12-21T16-07-00/olbia.png),
[Crimea/Panticapaeum](../../godot-prototype/evidence/terrain3d/crimea-coverage/2026-12-22T11-31-26/panticapaeum.png),
[Caucasian coast/Dioscurias](../../godot-prototype/evidence/terrain3d/caucasus_coast-coverage/2026-12-22T11-51-18/dioscurias.png),
[new coastal join](../../godot-prototype/evidence/terrain3d/kerch_pityus-coverage/2026-12-22T12-10-27/middle-gap.png).

## Earlier work included in the recent pushes

These were verified on **18 December**, so they are not counted as new 21–22
December work. They are included so you can review the full recent expansion batch.

| Area | Review ID / starting point | Evidence |
| --- | --- | --- |
| Aeolian islands, including Lipari/Stromboli, connected through the existing southern parent | `aeolian`: 14.95 E / 38.47 N | [23 checks](MISSING-TERRAIN.md) |
| Sardinia: Caralis, Nora, Sulci, Tharros | `sardinia`: Caralis, 9.12 E / 39.22 N | [97 checks](SARDINIA-NATIVE-COVERAGE.md) |
| Corsica: Aleria | `corsica`: 9.51 E / 42.1 N | [103 checks](CORSICA-NATIVE-COVERAGE.md) |
| Malta/Gozo/Comino: Melite | `malta`: 14.4 E / 35.88 N | [40 checks](MALTA-NATIVE-COVERAGE.md) |
| Crete | `crete`: Knossos, 25.16 E / 35.3 N | [91 checks](CRETE-NATIVE-COVERAGE.md) |
| Macedonia/Thasos | `macedonia`: Philippi, 24.286 E / 41.013 N | [73 checks](MACEDONIA-NATIVE-COVERAGE.md) |
| Detailed close water / cheaper flat distant water | `water`: Pellaro at 2 km; zoom out beyond 10 km and back below 8 km | [37 checks and native-owner regression](WATER-LOD.md) |

The water change reduces GPU work at the tested distant poses. It is not a promise
that loading, CPU work or whole-game frame rate is solved.

## What is rendered, and what remains

The original map extent already has basic native ground: **12 W–75 E, 12–62 N**.
The current campaign connects **37 prepared regional landscapes**, including the
new join. These are bounded windows, not complete countries. All **35 approved
presentation records** have regional routes. **143 other original presentation
records** still use basic terrain outside those routes. Counts are not a geographic
completion percentage: windows overlap and large unpopulated areas also need work.

Remaining regional-detail coverage includes most Iberia; Britain/Ireland and much
of Gaul/central/northern Europe; inland Balkan/Anatolian/Caucasian gaps; inland
North Africa/Sahara and remaining Nile/Nubian gaps; much of Mesopotamia, Arabia,
steppe, Iran/Afghanistan and western Indus. Next bounded connection is inland
Harmozica. See [MISSING-TERRAIN.md](MISSING-TERRAIN.md) for the current inventory.

Specific edits remain deferred while coverage grows: finer shores and joins,
lake/river completeness and visible-water authority, picking/building contacts,
loading stalls and the known southern fine/coarse mismatch. The shared native
camera/owners, original UI/state and settlement identities are retained; full
fine-tile streaming and gameplay/contact parity are not complete.

These original anchors still sample native water and need a fine shore/contact
pass: Itanos/Hierapytna (Crete), Thasos, Mesembria, Rhizon, Sinope/Tios/Amastris,
Tyras, Myrmekion/Tauric Chersonesos/Hermonassa. They were not moved or forced dry.
Do not treat regional route membership as proof that every footprint is grounded.

## Independent checks

At each location, inspect the coast, inland relief, scenery/town layouts and water.
Zoom in/out and orbit; the original renderer should stay hidden. Travel across
region edges and note visible seams or stalls for the later editing pass. A useful
report is the review ID, nearest town or coordinates, camera distance and the issue.
The current receipt and detailed milestone files retain screenshots and actual
validation output so you can compare your view with the recorded run.

Named camera locations are separately checked against fresh runtime routing.
An additional GPU smoke test exercises the actual continuous boot and loading
cover with `--review-area=coastal-join`; its final result is recorded in the
current [resume checkpoint](RESUME.md).

The coastal join, optional review startup and this guide were published in commit
`d80113a891094425a7404c5d7cbecf9c1b81825f` on `origin/main`; an independent remote-head
query confirmed publication. A documentation-only follow-up records that result.
