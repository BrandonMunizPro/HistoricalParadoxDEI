# Original POC Roma integration checkpoint

V49 activates the original Roma height field through the same fine Terrain3D
owner and shared Ostia/Roma two-cell atlas. It retains separate original physical
ownership, original mesh interpolation/morph, normals, surface textures and paint,
original camera and live settlement identities, campaign state and UI. The gap
between footprints keeps original terrain authority. Italy remains one approval
block; this milestone does not complete or approve it.

The actual original-boot travel test passes **1,148 checks**, exit 0 with existing
certificate/image-import warnings only. Evidence:
`godot-prototype/evidence/terrain3d/poc-italy-roma/2026-12-30T16-41-54/`.
Its **297-input** receipt is sealed and independently reverified. Views include
Roma, Roma Tiber, Ostia, unmigrated gap, Sicily Etna and Roma return. Checks cover
actual camera poses, original identities/state/inventories, bounded residency,
shared field contacts, map identity/publication retention, GPU water ownership
and rendered Ostia sea contrast against an ocean-disabled control. Normal Ostia
capture inspected: blue water restored with original vegetation/UI present.

Two water defects were reproduced and repaired:

- Terrain3D writes private ocean uniforms directly to RenderingServer. Reading
  ShaderMaterial's old cache loses native tracking during shader transitions.
  V48 preserves renderer values, including RID-valued parameters. D3D12 negative
  control has four failures; fixed state regression passes 8 checks, with a
  sealed/reverified 286-input resource receipt.
- Restored shader parameters can leave empty ownership rectangles while shader
  identity and atlas publication stay the same. The cache now verifies current
  rectangles before skipping binding. Negative control has two failures; fixed
  resource regression passes 6 checks, with a 286-input receipt. Native isolated
  rendering passes 306 checks and 273/273 visible water witnesses; the separate
  full original-boot test confirms the repaired normal scene.

Full Roma all-zoom land/material/feature continuity and remaining Italy coverage
are still open. Performance also remains open: controlled V47 Roma measured about
25 FPS native versus 49 FPS original source without the render bridge. It found
both native fragment GPU cost and bridge CPU cost. V49's travel captures show
24-25 FPS at Roma, 14 at Ostia and 22 at Sicily; these are travel readings, not
new controlled measurements or a 30-60 FPS claim.

The working V51 candidate reduces repeated Roma PBR work and reuses exact static
coast visibility only while the source camera transform/projection are unchanged.
Its controlled original-boot comparison passes 301 checks: median GPU 38.0405 to
19.7570 ms, frame 39.512 to 27.745 ms (about 25 to 36 FPS), with all 1,440,000
ground pixels identical. A 295-input receipt is sealed/reverified at
`poc-roma-pbr-cost/2026-12-30T17-10-17`. V50's missed cache-gain gate is retained;
no threshold was relaxed. Rendered camera/coast comparisons are now running.
Pushed main remains verified V49 until V51's regression work is qualified. This
single controlled view does not certify all-view performance or whole Italy.
See [RESUME.md](RESUME.md).
