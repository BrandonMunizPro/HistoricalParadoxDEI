# Tingitana private native landscape - 11 December 2026

The Tingitana viewer uses the audited original frame [-5.8,34.7], complete
five-record identity census and original four-record population eligibility.
Read [TINGITANA-SOURCE-DATA-AUDIT.md](TINGITANA-SOURCE-DATA-AUDIT.md) for the
independent 14,763-mask source proof and 82-check identity/data audit. No canonical
record, approval status, original river or lake is added or moved.

The existing sixteen-region 100 m parent remains unchanged. Four bounded fine
areas now use actual Terrain3D geometry at 8 m interpolation of original GLO-30
point samples. They retain one original closed GSHHG ring each, original binary
land masks, source crop manifests and licenses, accepted Sicily shore grading
and a 500 m parent transition. Source fallback counts are zero.

| Original eligible layout | Native regions | Cold samples | Maximum error (m) |
|---|---:|---:|---:|
| Malaca and coast | 6 at 2048 nodes | 4,356 | 0.000060626659 |
| Tingis and coast | 4 at 2048 nodes | 4,356 | 0.000015181112 |
| Lixus and coast | 4 at 2048 nodes | 4,356 | 0.000015130919 |
| Volubilis relief | 4 at 2048 nodes | 4,356 | 0.000060929203 |

Malaca is near the parent's northern edge. Its fine grid starts at native
[147456,-204800] and stays within saved parent interpolation coverage. Partial
native region intersections are counted explicitly; six saved native regions
cover the whole bounded image. No import or cold proof assumes four full regions.

The fine terrain is interpolated modern DSM relief at the original presentation
scale, with authored shore/submerged grading. It is not measured 8 m relief or
surveyed ancient bathymetry. Original source-order habitat, African/Iberian
oases, dry fertility and climate remain shared between ground and scenery.

## Original records and runtime behavior

Presentation-v1 binds 253 sources and the complete Malaca, Carteia, Tingis,
Volubilis and Lixus records. Every original record remains selectable, including
unapproved Carteia at its original water coordinate. The original population
eligibility audit supplies four eligible layout IDs. Carteia receives no houses,
relocation, approval or manufactured land.

The viewer reuses the original neutral house layouts, seeds, XZ offsets, basis,
mesh and colors for the four eligible records. A native contact pass samples
actual transformed house center/corners through the same private surface
authority used by ground and scenery. It adjusts only vertical house placement
and foundation depth. Missing native land fails initialization rather than
silently manufacturing a settlement footprint. The GPU review verifies four layouts and 125 houses: Malaca 42, Tingis 26,
Lixus 16 and Volubilis 41.

Three coast controls select original source-supported coastal positions near
Malaca, Tingis and Lixus. Each close coastal view activates only its own plugin
ocean. Close Volubilis interior views disable every marine ocean. Wide views
restore complete parent ground and the original-parent-land ocean exclusion.

Open with `Open-Tingitana-Terrain3D.cmd`, its fullscreen variant or the additive
campaign menu/settings entry. This remains a private native visual consumer;
it does not boot a second campaign or publish terrain regions.

## Actual native and original verification

GPU review-1 passes **13,907 checks**, with zero failures:

- Four fine coverage sets total 18,942 samples and zero original closed-ring
  mismatches. All four actual native transforms remain identity metre space.
- Original habitat: 12,235 samples/max blend difference 0.001952936 (<1/255).
  Another 61 authored shore controls use independent original coast/DEM
  predicates; maximum difference 2.89842195e-8.
- All 125 houses have 625 actual footprint probes. Maximum base height error is
  0.000001907349 m; minimum foundation bed support is 0.799963355 m. Foundation
  tops meet actual house bases through the shared terrain authority.
- Original scenery: 767 contact samples, maximum height error 0.000015258789 m.
- Parent ocean exclusion: 14,763 samples, zero mismatches, 8,581 land/6,182 water.
- Ten actual native coast/town/record/interior/overview captures and three actual
  original-renderer coast references retain matching camera poses. Four climate
  probes match the original renderer. The original campaign population also
  confirms Carteia's water rejection in every comparison run.
- Coastal controls activate only their selected fine plugin ocean. The Volubilis
  interior disables all marine oceans. Overview restores complete parent ground
  and land-masked ocean; return to close navigation restores fine ownership.
- Native tree promotion is zero at the sampled interior; original proxies and
  the 256 cap remain. Original river and lake selections remain zero.

Separate independent Volubilis relief verification passes 4,739 checks: 4,736
actual cold native samples agree with original two-tile point-lattice
interpolation within 0.000060822330 m, away from parent transition grading.

The Malaca coast, Lixus and Volubilis town views and matching original Malaca
reference were visually inspected. These proofs retain geography and layouts;
material/shore/zoom acceptance and full gameplay are separate cutover gates.

Serial Tingitana, western Maghreb and eastern Numidia OS window suites pass
26 checks each. The suites exercise menu/window routing, native maximize/minimize,
fullscreen/restore, return/reopen and cooperative producer shutdown. Final build,
cold, independent relief, GPU, parser and window processes exit 0 without script,
shader or renderer errors. Existing raw-image/export warnings remain.

Viewer-receipt-v1 seals **1,154 inputs and 33 evidence files**.
Preservation passes 1,052 unchanged prior inputs, all seven prior
source/data evidence files, 376 selected runtime bindings and all 43 bookmarked
original water files. Only exact additive campaign UI routes and byte/mask
attributes change prior inputs. Original snapshots and the exact integration
delta are retained under `evidence/terrain3d/native-tingitana/`. Completed source
audits, parent terrain, prior manifests and validation records remain unchanged.

Read-only verification from the repository root:

```powershell
node godot-prototype/tools/terrain3d-tingitana-viewer-receipt.mjs --verify
```

Next: build a read-only ledger of original Hispania/western-African settlement
and water features against verified private viewing windows. Use uncovered
original records/features to select the next bounded parent frame. Planning
manifests do not establish verified viewer coverage or campaign-live status.

Work is local, uncommitted and unpushed. No region is campaign-live. Remaining
shore/bank/harbor contacts, material/zoom acceptance, building-session behavior
and full campaign gameplay parity remain cutover gates. Roman art stays deferred.
