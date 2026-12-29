# Original POC Sicily review evidence

Launch the actual game with `./godot-prototype/run.ps1 -View etna`.
Sicily's regional implementation is complete; user approval remains open in the
[regional checklist](REGIONAL-QUALITY-CHECKLIST.md). These records describe
scoped technical progress, not whole-island acceptance.

29 December follow-up: higher-detail Sicily vegetation is implemented in the
original POC through Terrain3D's instancer. Candidate v26 passes 184,253 assertions
across six views, has a clean console/exit and a re-verified 193-input portable
receipt. [Vegetation review, captures and performance limits](POC-SICILY-VEGETATION.md).
The v21 terrain/water milestone below remains intact and its 236-input receipt
also re-verifies. Explicit visual approval remains open.


## Current review-ready result — 29 December

Runtime v21 reports implementation complete and approval pending. Original
scene/camera/live actors, all 15 Sicily identities, source layouts, UI and model
state are retained. Maximum fine GPU residency is four tiles.

| Verification | Pass | Evidence |
| --- | --- | --- |
| Whole-island towns/coasts/orbits/contacts | 1052/1052 | [Portable receipt](../../godot-prototype/evidence/terrain3d/poc-sicily-regional/2026-12-28T22-32-52/receipt-v2/receipt.json) |
| Near/12km/35km/regional/overview/return | 430/430 | [Portable receipt](../../godot-prototype/evidence/terrain3d/poc-sicily-regional/2026-12-28T23-05-33/receipt-v2/receipt.json) |
| Original UI/inspection/art/state | 101/101 | [Portable receipt](../../godot-prototype/evidence/terrain3d/poc-ui/2026-12-29T11-02-36/receipt-v2/receipt.json) |
| Absolute-camera original comparison | 27/27 | [Report](../../godot-prototype/evidence/terrain3d/poc-sicily-reference/2026-12-29T11-04-51/validation.json) |
| Final v21 actual-boot smoke | 76/76 | [Final receipt: 236 inputs](../../godot-prototype/evidence/terrain3d/poc-sicily-regional/2026-12-29T11-10-35/receipt-v2/receipt.json) |

Native circuit performance was 22–34 FPS at 1600?900 on RTX3060/D3D12; final
FPS parity with the original renderer is not claimed. The reference-only process
has two existing ObjectDB cleanup warnings. The integrated-build passing logs
have no additional engine/shader/script/RID/leak errors beyond the known
certificate/source-image warnings. Tests were graphics-only with Dummy audio.

Review [near native coast](../../godot-prototype/evidence/terrain3d/poc-sicily-regional/2026-12-28T23-05-33/near-coast.png),
[Strait at middle zoom](../../godot-prototype/evidence/terrain3d/poc-sicily-regional/2026-12-28T23-05-33/strait-sicily.png),
[overview](../../godot-prototype/evidence/terrain3d/poc-ui/2026-12-29T11-02-36/campaign.png)
and [final Etna](../../godot-prototype/evidence/terrain3d/poc-sicily-regional/2026-12-29T11-10-35/etna.png).
The user should review the actual original command before Approved is checked.

## Earlier scoped technical milestones

| Actual original-boot verification | Result | Recorded revision | Evidence |
| --- | --- | --- | --- |
| Etna, Taormina and Catana; original live nodes/camera, state, 15 settlement identities, native authority and Catana contacts | 98/98 pass | Candidate v12 | [Report](../../godot-prototype/evidence/terrain3d/poc-sicily-in-place/2026-12-28T21-12-10/validation.json), [hash-verified receipt](../../godot-prototype/evidence/terrain3d/poc-sicily-in-place/2026-12-28T21-12-10/receipt-v2/receipt.json) |
| Original menus, search, focus, resizing, district inspection, Roman art preview, state preservation and distant water coverage | 101/101 pass | Candidate v14 | [Report](../../godot-prototype/evidence/terrain3d/poc-ui/2026-12-28T21-43-57/validation.json), [hash-verified receipt](../../godot-prototype/evidence/terrain3d/poc-ui/2026-12-28T21-43-57/receipt-v2/receipt.json) |
| Repaired distant native ocean/chart appearance and Sicily overview mesh, with original UI regression | 101/101 pass; overview image inspected | Candidate v15 | [Report](../../godot-prototype/evidence/terrain3d/poc-ui/2026-12-28T21-50-35/validation.json), [hash-verified receipt](../../godot-prototype/evidence/terrain3d/poc-ui/2026-12-28T21-50-35/receipt-v2/receipt.json), [overview](../../godot-prototype/evidence/terrain3d/poc-ui/2026-12-28T21-50-35/campaign.png) |

The three-view run measured 27-28 FPS at 1600x900 on the RTX 3060/D3D12.
Original-build performance parity remains unverified. The v14 UI overview
exposed a visible colour boundary and coarse distant Sicily silhouette despite
passing geometric ocean coverage. Its image is diagnostic for those defects.
The v15 overview repairs both in the inspected capture. Read
[RESUME.md](RESUME.md) for active wider verification.

## Recorded three-view images

- [Etna](../../godot-prototype/evidence/terrain3d/poc-sicily-in-place/2026-12-28T21-12-10/etna.png)
- [Taormina coast and native cliffs](../../godot-prototype/evidence/terrain3d/poc-sicily-in-place/2026-12-28T21-12-10/taormina.png)
- [Original Catana](../../godot-prototype/evidence/terrain3d/poc-sicily-in-place/2026-12-28T21-12-10/catana.png)
- [Original district inspection/art preview](../../godot-prototype/evidence/terrain3d/poc-ui/2026-12-28T21-43-57/inspection.png)

## Completed wider Sicily verification

The broader actual-boot checker visits all original settlement anchors below,
the Strait, west and southeast capes, returns to Taormina after travel, captures
selected pitch/yaw orbits and checks visible neutral-building native contacts.
Passing a town's source-identity query alone does not check off its visual work.

| Original settlement | Identity and native query | Travel/contact/visual completion | User approved |
| --- | --- | --- | --- |
| Akragas | Passed | [x] | [ ] |
| Catana | Passed; hero contact samples passed | [x] | [ ] |
| Gela | Passed | [x] | [ ] |
| Lilybaeum | Passed | [x] | [ ] |
| Panormus | Passed | [x] | [ ] |
| Segesta | Passed | [x] | [ ] |
| Eryx | Passed | [x] | [ ] |
| Thermae Himeraeae | Passed | [x] | [ ] |
| Tyndaris | Passed | [x] | [ ] |
| Tauromenium | Passed | [x] | [ ] |
| Syracuse | Passed | [x] | [ ] |
| Messana | Passed | [x] | [ ] |
| Leontini | Passed | [x] | [ ] |
| Selinous | Passed | [x] | [ ] |
| Camarina | Passed | [x] | [ ] |

Existing source IDs, coordinates, approved/research status and settlement layouts
remain authoritative; this table adds no simulation entities or approval.
