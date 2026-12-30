# Original-POC Ostia rendered-land isolation

These tests boot the original campaign and retain its camera/world. Only for
terrain isolation, source actors and native oceans are hidden and the native
terrain's final colour is marked red/green. Full-scene water/feature proof lives
in the separate `poc-italy-ostia` evidence. None of these reports establishes
whole-mainland Italy completion or user approval.

Retain failed diagnostics and their exact helper sources/console logs:

- `2026-12-29T21-27-22/`: 373 checks, 24 failures. Native oceans remained on,
  absolute colour thresholds missed some antialiased far fragments, and a camera
  callback outlived the retired world. Unsealed.
- `2026-12-29T21-34-49/`: 373 checks, 20 failures. Native oceans off, hue-based
  fragment recognition and corrected callback cleanup. Close views still failed.
  Unsealed.
- `2026-12-29T21-40-54/`: 373 checks, 20 failures. Original presentation
  controllers frozen, native render modes retained, final emission changed,
  fog/glow off. These changes did not fix close views. Unsealed.

The isolation harness paused `world.gd::_process` and retained the startup
overview near clipping plane while moving to close poses. That invalidates the
close-view setup. The revised helper applies the same existing distance-based
near/far policy as the original world at every pose. Product v33 is unchanged.
`2026-12-29T21-54-21/` passes **395/395**, exit 0 with clean log beyond known
certificate/source-image warnings. Its **239-input receipt** is sealed and
re-verified. There are 418 buffered source-field land points, 22 poses / 44
frames from 1.4 to 2,800 km, at most one missing sample per frame against the
unchanged tolerance of two. The same native region identities remain resident.
Close-estuary and far-city captures were inspected. The failed reports remain
failed. River presentation, outer seams, vegetation and remaining Italy are open.
