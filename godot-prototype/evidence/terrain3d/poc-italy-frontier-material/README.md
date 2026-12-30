# Frontier material comparison diagnostics

No accepted colour-continuity result. Fixed RGB-vector tolerance 0.05. Original source meshes and camera are compared in the actual original boot with actors/oceans/Canvas held.

- 10-33-25: interrupted after a stale source node was freed during camera tile selection. Exact helper/log retained.
- V39 10-38-03: 262 checks / five failures, exit 1; only three witnesses, all fail colour comparison.
- V40 10-45-56: 268 checks / nine failures, exit 1; nine rendered witnesses all fail, maximum difference 0.1793097. AO matching and denser sampling did not solve the seam. Exact helper/log retained.

The source-normal resource proof passes independently; texture identity checks pass in actual boot. These do not certify rendered matching. A separate channel diagnostic inspects albedo, normal, coordinates and scope before further production changes. No failed report is sealed or promoted.

Latest V44 original-boot evidence: 2026-12-30T11-44-25 passes 381/381 with nine colour witnesses, maximum RGB difference 0.01972406; sealed/re-verified 269-input receipt. East native capture inspected. The normal-estuary filename contains the startup overview, not an estuary feature qualification. Exit 0, known warnings only. Whole Italy is incomplete and unapproved.
