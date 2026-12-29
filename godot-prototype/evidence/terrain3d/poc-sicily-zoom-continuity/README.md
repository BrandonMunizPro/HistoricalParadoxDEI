# Sicily original-POC zoom continuity

Actual entry: `.\godot-prototype\run.ps1 -View etna`. Original actor producers
remain active during these tests.

- `2026-12-29T16-20-51/`: v28 functional assertions pass, but the console reports
  detached-node transform errors. Retained as an **unsealed diagnostic**, including
  its raw console in `logs/v28-console.txt`.
- `2026-12-29T16-39-02/`: v29 passes 31,346 checks with clean console/exit and a
  sealed 220-input receipt. Adds scene-tree guards and real wheel-zoom coverage.
- `2026-12-29T16-52-18/`: final candidate v30 passes **70,212 checks** with clean
  console/exit and a re-verified **221-input receipt**. Covers 111 zoom poses,
  32 actual cursor-anchored wheel steps, orbit, four native overlap checks,
  234 retained scenery identity checks and 118,171 shared-authority contacts.

Known certificate/source-image warnings remain. These are scoped repair records,
not user approval, whole-region publication or a 30-60 FPS claim. See
`docs/terrain3d/POC-SICILY-ZOOM-CONTINUITY.md` and `RESUME.md` for current status.
