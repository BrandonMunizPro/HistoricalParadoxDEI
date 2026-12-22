# Missing regional detail — 22 December 2026

The original map's whole geographic extent already has a continuous basic terrain
substrate: 12 W–75 E, 12–62 N. Missing regional detail means that only this basic
layer is available there. It does not mean the map has an empty hole, and routed
regional terrain does not imply complete fine coast, seam or gameplay parity.

The current runtime connects 37 prepared regional landscapes (Sicily, central and
southern Italy, plus 20 original catalog routes, Sardinia, Corsica, Malta, Crete,
Macedonia/Thasos, eastern Thrace/Bosporus, western Illyria, northern Adriatic/Istria,
northern Anatolia/Black Sea, western Black Sea/Lower Danube and northwestern Black
Sea, Crimea/Kerch/Taman, the Caucasian Black Sea coast and the Kerch-to-Pityus join).
Those routes primarily
cover Italy,
Greece/Aegean, Anatolia, coastal Maghreb/Libya, Egypt/Nile and Levant/Cyprus.
They are bounded windows, not complete countries.

| Where | What remains to add/connect |
| --- | --- |
| Around Italy and Sicily | Remaining island/coastal fine detail and joins. Sardinia/Corsica/Malta regional coverage and the Aeolian southern-parent connection are GPU verified. |
| Greece and eastern Mediterranean | Remaining northern/interior Balkan gaps. Crete, Macedonia/Thasos, eastern Thrace/Bosporus and western Illyrian regional coverage is verified; finer shores/contacts remain. |
| Iberia | Most of Spain and Portugal. Southern Hispania has prepared data and water/shore investigations, but no complete integrated regional route. |
| Western/northern Europe | Britain and Ireland; most of Gaul, northwest, central and northeast Europe; remaining Alpine areas outside northern Italy coverage. |
| North Africa | Large inland gaps behind the coastal windows, western/central Sahara and remaining Nile/Nubian coverage. Coastal windows do not cover the whole source sections. |
| Eastern map | Remaining Anatolian/Caucasus/Black Sea gaps; most Mesopotamia and Arabia; steppe, Iran/Afghanistan and western Indus. |

All **35 approved presentation records** have a detailed regional route. **143
other original presentation records** are outside those routes. Nesactium, Emona
and Segestica now have northern-Adriatic/Istrian regional coverage. Nine original Crete, six
Macedonia/Thasos, ten eastern-Thrace/Bosporus and nine western-Illyrian research
records now have regional routes, including Byzantium/Chalcedon and Scodra.
Caralis, Nora, Sulci and Tharros have Sardinian
regional coverage; Aleria has Corsican regional coverage; Melite now has Maltese
regional coverage. All keep their original identities and statuses.
Their identities/coordinates/statuses remain unchanged. This is route membership,
not confirmation that every routed settlement has migrated buildings/contacts.

The current machine-readable audit contains all 143 IDs/names/coordinates/statuses and
per-source counts: `godot-prototype/evidence/terrain3d/coverage-audit/2026-12-22T12-10-22/validation.json`.
Its **1,996 assertions pass**, exit 0. It samples global-mask land at half-degree
spacing, with an additional .02-degree original Italy-mask island census. These
coarse diagnostics cannot certify every island, shore or hole. Original source
sections overlap, so their counts must not be summed or treated as area coverage.
Restricted headless startup logs the known Windows root-certificate-store error.

First connection in this pass: use the existing saved southern parent for
previously unrouted Aeolian geography, including Lipari and Stromboli. No native
rasters need regenerating. Existing route priorities take precedence; fallback is
bounded by the parent's actual interior native sample rectangle, with two sample
spacings guarded at each edge. This adds regional parent relief, not new fine
island datasets. GPU validation passes **23 checks**, RTX 3060 / D3D12, exit 0:
`godot-prototype/evidence/terrain3d/aeolian-coverage/2026-12-18T15-02-45/validation.json`.
Recorded Lipari/Stromboli native heights match the authority exactly. Camera/coarse
owner, original renderer suppression, close-water policy and Pellaro return pass.
Inspected island captures show land, original scenery and ocean, with visibly
stepped coarse shores still requiring fine geometry. Final process has no engine/
script or exit resource errors. The previous failed GPU candidate is retained;
its Pellaro return assertion incorrectly assumed that original shore coordinate
was dry land. No original heights/classifications were changed to fix the fixture.

Sardinia's new original-source regional parent is integrated and passes 97 GPU
checks; see [SARDINIA-NATIVE-COVERAGE.md](SARDINIA-NATIVE-COVERAGE.md).
Corsica's new original-source parent is integrated and passes 103 GPU checks;
see [CORSICA-NATIVE-COVERAGE.md](CORSICA-NATIVE-COVERAGE.md).
Malta/Gozo/Comino regional coverage passes 40 GPU checks;
see [MALTA-NATIVE-COVERAGE.md](MALTA-NATIVE-COVERAGE.md).
Crete coverage passes 91 GPU checks and 17,021 independent original-source checks;
see [CRETE-NATIVE-COVERAGE.md](CRETE-NATIVE-COVERAGE.md). Itanos/Hierapytna still
sample source water at their unchanged anchors; regional routing does not imply
correct dry shore contacts or complete settlement placement.
Macedonia/Thasos regional coverage passes 73 GPU checks and 62,125 supplied-parent
source arithmetic checks; see [MACEDONIA-NATIVE-COVERAGE.md](MACEDONIA-NATIVE-COVERAGE.md).
Thasos's unchanged town anchor also remains regional source water and needs a
fine shoreline/contact pass.
Eastern Thrace/Bosporus coverage passes 108 GPU checks and 95,981 source checks;
see [THRACE-NATIVE-COVERAGE.md](THRACE-NATIVE-COVERAGE.md). Mesembria's unchanged
anchor samples water; narrow-strait/dry-contact and fine coastline proof remain open.
Western Illyrian coverage passes 464 GPU checks, with six original corrected lake
records and 18 full rivers preserved; see [ILLYRIA-NATIVE-COVERAGE.md](ILLYRIA-NATIVE-COVERAGE.md).
Rhizon remains a water-sampled town anchor; lake visibility/contact and ground-query
versus visible water-level agreement remain uncertified.
Northern Adriatic/Istria passes 671 GPU checks, retaining 12 original corrected lake
records and 34 full rivers; see [ISTRIA-NATIVE-COVERAGE.md](ISTRIA-NATIVE-COVERAGE.md).
The three new canonical record probes are native land; fine coasts, lake contacts,
seams and prior authority/performance gates remain unfinished.
Northern Anatolia/Black Sea coverage passes 79 GPU checks and 227,256 source
checks; see [PONTUS-NATIVE-COVERAGE.md](PONTUS-NATIVE-COVERAGE.md). Heraclea Pontica,
Tios, Amastris, Sinope and Amisos now have regional routes. Sinope/Tios remain
native water at -80 m and Amastris at -43.8907 m at unchanged anchors; finer
shoreline/contact work remains open.
Western Black Sea/Lower Danube coverage passes 67 GPU checks and 230,156 source
checks; see [BLACK-SEA-WEST-NATIVE-COVERAGE.md](BLACK-SEA-WEST-NATIVE-COVERAGE.md).
Kallatis, Tomis and Histria now have regional routes with original identities and
16 full river features retained. All three town probes are native land, while
fine shores, settlement contacts and river visibility/contact remain unfinished.
Northwestern Black Sea coverage passes 2,272 GPU checks, preserving two original
corrected lakes and eight full river features; see
[BLACK-SEA-NORTHWEST-NATIVE-COVERAGE.md](BLACK-SEA-NORTHWEST-NATIVE-COVERAGE.md).
Tyras and Olbia have regional routes; Tyras remains native water at its unchanged
anchor and needs fine shoreline/contact work.
Crimea/Kerch coverage passes 2,206 GPU checks and 621,412 source checks; see
[CRIMEA-NATIVE-COVERAGE.md](CRIMEA-NATIVE-COVERAGE.md). Eleven original research
records now have regional routes. Myrmekion, Tauric Chersonesos and Hermonassa
remain native water at unchanged anchors and need fine shoreline/contact work.
Caucasian Black Sea coast coverage passes 63 GPU checks and 271,166 source checks;
see [CAUCASUS-COAST-NATIVE-COVERAGE.md](CAUCASUS-COAST-NATIVE-COVERAGE.md). Pityus,
Dioscurias and Phasis have regional routes and native land at unchanged anchors.
Fine shore/footprint contacts and source hydrology completeness remain open.
Kerch-to-Pityus regional-detail join now passes 1,523 GPU checks, including 1,412
dense land-route probes and a 13-pose bidirectional coastal traverse. The three
former gap witnesses select resident regional native terrain. This adds geography
without adding settlement identities; basic-only records remain 143. See
[KERCH-PITYUS-NATIVE-COVERAGE.md](KERCH-PITYUS-NATIVE-COVERAGE.md).
Next geographic work connects inland Harmozica. Continue
using original sources/identities, the
same native map and the two existing launchers. Each new region still needs a
versioned runtime manifest, original feature/shore policy and GPU travel proof.
The known 239.163 m fine/coarse South boundary witness, picking/building contacts,
loading stalls and full shared source streaming remain open migration work.

Independent review guide and named locations for 21-22 December (with earlier
18 December work listed separately): [COVERAGE-REVIEW-2026-12-21-22.md](COVERAGE-REVIEW-2026-12-21-22.md).
