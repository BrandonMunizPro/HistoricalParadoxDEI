# Sicily zoom and land visibility repair

Subsequent user decision: Sicily is **provisionally approved to proceed** as of
29 December, with severe vegetation pop-in explicitly deferred. This supersedes
the review hold recorded below. See [approval and remaining issue](POC-SICILY-APPROVAL.md).

The user reports pop-ins and missing land depending on zoom and requires Sicily
to be resolved before another region. Work remains in the actual original POC:
`.\godot-prototype\run.ps1 -View etna`. Sicily acceptance is reopened.

## Reproduced causes and repair

The native terrain grid previously followed the distant camera rather than the
viewed geography. A calibrated original-boot comparison reproduces all 1,600
sampled interior points disappearing in the 30,000 km low-angle Etna view; using
the installed plugin's `clipmap_target` restores those points in the same scene.
The actual original render camera remains unchanged.

Fine terrain also switched off at zoom distances 12 / 40 / 120 km, publishing a
new shared-authority revision. The original scenery producer then discarded every
ready cell. Parent mesh resolution changed separately at 300 km. Candidate v30
keeps fine residency geographic, anchors native clipmaps to the viewed geography,
holds parent resolution at 256, retains overlapping native cells through one map
upload, and adds window hysteresis. Native vegetation retains prepared data while
its original source cell remains cached; zoom visibility no longer clears it.
Fine native residency stays bounded to four cells. Source land data is unchanged.

Geographic terrain publications now update existing scenery heights through the
shared authority while retaining ready cells, reveal state and original anchors.
Only unfinished producers are cancelled. Updated native vegetation batches publish
together; water hiding is reversible. The original draw adapter also skips
detached or retiring geometry during transform flushes.

## Evidence and status

| Verification | Result | Scope |
| --- | --- | --- |
| Calibrated camera/focus comparison, v26 | 379 assertions; sealed 251-input receipt | Actual original boot, isolated native land; reproduces failure and target correction |
| First product repair, v27 | Failed two assertions | 25 southern coastal points still missed at far shallow angle; retained unsealed |
| Revised product rendered-land probe, v28 | **508/508; zero missing sampled points** | 64 sampled frames / 32 zoom poses, near and far up to 30,000 km; clean console/exit, sealed 220-input receipt |
| Policy and cache regressions | Pass headlessly | Four-cell bound, overlap, hysteresis, sparse coverage, zoom-independent selection, cached vegetation hide/restore and retirement |
| Full original scene with actors active, v30 | **70,212/70,212; clean exit/log; sealed 221-input receipt** | 111 zoom poses, 32 actual cursor-anchored wheel steps, orbit, four native overlap checks, 234 retained scenery checks and 118,171 scenery contacts |
| Final v30 rendered-land replay | **509/509; zero missing sampled points; clean exit/log; sealed 221-input receipt** | 64 sampled frames / 32 poses, up to 1,600 interior points per view |

[Rendered-land receipt](../../godot-prototype/evidence/terrain3d/poc-sicily-land-visibility/2026-12-29T16-14-29/receipt-v2/receipt.json).
[Final active-scene receipt](../../godot-prototype/evidence/terrain3d/poc-sicily-zoom-continuity/2026-12-29T16-52-18/receipt-v2/receipt.json).
[Final rendered-land receipt](../../godot-prototype/evidence/terrain3d/poc-sicily-land-visibility/2026-12-29T17-03-11/receipt-v2/receipt.json).
The v28 full-scene run is retained unsealed because its console caught detached
transform errors despite passing functional assertions. V29 and v30 correct and
recheck that failure. Targeted headless regression logs are preserved beside
the final active-scene evidence under `logs/`.
The first uncalibrated probe is retained as diagnostic history; it compared logical
viewport coordinates against physical screenshot pixels without stretch scaling,
so its numerical coverage is not valid proof.
Do not overwrite historical reports or count failed/diagnostic runs as acceptance.

The land probe holds original actor producers only during terrain isolation. It
does not certify complete feature continuity. The separate full-scene validation
passes. Etna, Taormina, west-coast return and final wheel captures were inspected.
The scoped repair is implemented and ready for user review. Sicily's overall
approval stays open and the next region remains blocked on that review.
No 30-60 FPS or performance-parity claim is made by this repair.
