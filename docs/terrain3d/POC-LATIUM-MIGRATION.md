# Original-POC Latium migration

Sicily is provisionally approved to proceed. Latest user steering groups
**mainland Italy as one block**. This record is its initial Tiber corridor /
Roma / Ostia / Aricia subsection, not a separate regional approval stop. See
[the Italy block](POC-ITALY-MIGRATION.md). Continue editing the actual original
POC; keep its camera, live settlements, gameplay and shared authority.

## Baseline, donor qualification and initial Ostia integration

`tools/poc-latium-baseline-capture.gd` runs `campaign_boot.tscn`, retains Sicily
v30, checks the three original settlement identities, and records Roma, Ostia,
Aricia, the estuary and Tiber corridor before native integration. It checks that
Latium remains on the original terrain provider and source/state do not change.
The first run passes **228/228**, exits 0 and has no unexpected console errors.
Its sealed, re-verified **196-input receipt** is at
`poc-latium-baseline/2026-12-29T17-38-45/receipt-v2/receipt.json` under the evidence
tree. All five captured views were inspected. Capture FPS samples are 24-29 on
the RTX 3060; this is not an FPS target or performance acceptance benchmark.
The estuary baseline shows flat cyan water areas and a straight river ribbon;
check those explicitly when adapting native water and the existing river.

`tools/poc-latium-donor-audit.mjs` is read-only. The first audit passes payload
integrity for seven existing donor groups and records 61 distinct input hashes:
`poc-latium-donor-audit/2026-12-29T22-39-49/audit.json` under the evidence tree.

- Central Italy parent and Ostia coast use metre units with origin 13.5, 41.5.
  Their offset into the shared Sicily frame is approximately -158570.026 m east,
  -403801.774 m south and is not aligned to their native sample grids.
- Older Roma/Ostia/Aricia details and environment use origin 13, 42 and 100 metres
  per render unit. They cannot be treated as identity/metre terrain unchanged.
- Two frozen environment manifests reference an older `northern_italy_world.gd`.
  Payload bytes match; present live-source parity still requires verification.
- Frozen actors are donor reference only. Preserve the original live settlement
  nodes rather than substituting archived scene copies.

The subsequent scoped Ostia integration is recorded in
[the Italy checkpoint](POC-ITALY-MIGRATION.md): active v33 shares the bounded fine
owner, preserves the original 8 m height field and masks native water on dry land.
Its actual-boot 1,006 checks and 219-input receipt do not complete this section.
Rendered-land zoom isolation also passes 395 checks (sealed 239-input receipt).
V35 also passes 269 original-boot west-water-join/Sicily-return checks with a
sealed 222-input receipt. The land frontier still fails comparison (up to
15.5752 m east / 23.9385 m north against the original outside provider).
Next repair
outer land joins, verify river/port presentation and then extend to Roma/Aricia. Preserve
actual sandy shores; include cliffs only where source geography warrants them.
Whole Italy remains unchecked and unapproved.

## Visual requirement carried across regions

The user requires attractive graphics and vegetation appropriate to the terrain.
Plugin instancing is an implementation choice, not an art-quality acceptance gate.
Preserve documented regional species/biome distribution and original exclusions
around water, steep ground, farms, roads and settlements. Review canopy shape,
density, scale, color and lighting at close, regional and overview distances,
including movement and transition quality on the RTX 3060.

Reference supplied: https://www.youtube.com/watch?v=iIBWgnprhYU&t=38s . The web
tool could not access the selected video, so it was not visually inspected.
A user-provided clip or screenshot would allow a precise comparison; work proceeds
without inventing observations about the reference.

The requested **TreeGen Studio** research is now complete for the initial
assessment. See [findings and adoption limits](TREEGEN-STUDIO-RESEARCH.md).
Asset adoption and a local compatibility/performance trial remain pending.

The unresolved Sicily vegetation bursts remain a separate follow-up in
[the approval record](POC-SICILY-APPROVAL.md). No hardware upgrade, vegetation
seamlessness, new FPS target or regional completion is claimed here.

30 December checkpoint: Ostia's fixed 512 m frontier now joins the actual original N41E12 source rather than a donor parent. Resource qualification passes 9,673 checks. The V39 actual-original-camera pan proof passes 403 checks and 9,096 visible land witnesses with zero missing pixels, sealed and re-verified against 247 inputs. Source normals pass 33,288 resource checks. V43 close material comparison passes 381 checks, nine colour witnesses and maximum RGB difference 0.01975944, with a sealed/re-verified 269-input receipt. V40/V42 failures remain diagnostic history. V44 refines the identified GPU inverse-projection error; all 4,096 GPU field samples pass unchanged 2 m position / 0.25 m height and exact classification limits (resource fixture, not original-boot coverage). V44 original-boot material passes 381 checks (269-input receipt) and pan passes 430 checks / 9,096 visible witnesses / zero missing pixels (274 inputs); its 4,096-point GPU resource fixture has a sealed 264-input receipt. Roma original-source qualification passes 10,527 checks, and its support plus two-cell Ostia/Roma atlas are cold verified, but Roma has no active runtime provider yet. See [the live checkpoint](RESUME.md) and retained evidence READMEs for exact source/report boundaries. Whole Italy stays incomplete and unapproved. Next finish current-revision regression, then activate Roma through the same bounded terrain owner.
