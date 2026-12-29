# Sicily rendered-land visibility investigation

Use the actual original POC: `.\godot-prototype\run.ps1 -View etna`.

- `2026-12-29T13-05-26/`: first diagnostic. Raw images remain useful, but logical
  viewport coordinates lacked scaling to physical screenshot pixels. Its numerical
  missing-land counts must not be used as coverage proof.
- `2026-12-29T13-15-49/`: calibrated actual draw-camera projection and controlled
  camera/focus tracking comparison, runtime v26. 379 diagnostic assertions pass,
  251-input portable receipt seals. Reproduces total loss of 1,600 sampled points
  at far low-angle Etna with camera tracking; focus tracking renders them again.
  Actor producers are held during isolation; this is diagnostic comparison,
  not approval or proof of full product continuity.
- `2026-12-29T16-03-49/`: candidate v27 product check. Two assertions fail because
  25 coastal samples remain missing at far low-angle zoom. Unsealed failed record;
  do not overwrite it or count it as implementation acceptance.

- `2026-12-29T16-14-29/`: candidate v28 rendered-land repair. 508 assertions pass
  across 64 sampled frames / 32 zoom poses, with zero missing sampled interior
  points. The clean actual-boot report has a sealed 220-input receipt. Original
  actor producers are held only for terrain isolation; the full active-scene
  continuity run is separate.

- `2026-12-29T17-03-11/`: final candidate v30 passes **509 checks**, 64 sampled
  frames / 32 poses and zero missing sampled points, up to 1,600 per view. Clean
  console/exit; sealed 221-input receipt. Same terrain-isolation scope; final
  active-scene evidence is in `poc-sicily-zoom-continuity/2026-12-29T16-52-18/`.

See `docs/terrain3d/RESUME.md` for the active checkpoint and full-scene validation.
No next region or user approval is implied.
