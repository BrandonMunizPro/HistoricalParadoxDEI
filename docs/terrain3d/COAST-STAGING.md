# Preserving source coastline instancing

30 November 2026. The persistent source coast contains **1,253 chunks /
2,757,887 instances**. Its MultiMesh matrices encode segment endpoints, normals,
distances and join heights. They must not pass through the ordinary spatial
actor transform or its 65,536-instance copy budget.

`terrain_campaign_coast_stage.gd` verifies one source GPU buffer at a time against
the corresponding immutable instance file. It shares that original instance
asset with a dedicated native node, keeps the node transform at identity, converts
its culling bounds into native metres and uses a reviewed shader to convert only
the decoded geographic position. An origin residual preserves the double-frame
offset when the shader's origin uniform is float32. Materials remain private;
source clock and global visibility updates are synchronized separately.

The class rejects changed descriptor/files/layout/frame and detects resource
notifications. It is not a certification of arbitrary external/manual writes to
shared GPU assets. Production owner coverage and publication eligibility remain
false. The compositor retains this layer across ordinary actor replacement and
disposes its references/callbacks on stage discard. It does not overwrite assets.

Evidence:

- Dedicated disposable-chunk lifecycle fixture: **15 GPU checks passed**,
  `coast-stage-immutable.log` / `m0c-coast-stage.json`.
- Paired shader fixture: **26 GPU checks passed** for sand, sloped rock normals,
  surf and encoded matrices at two clock values. Mean colour error below 0.000052;
  one sand silhouette pixel has high error. This is not visual acceptance.
  `coast-shader-rock-normal.log` / `m0c-coast-shader.json`.
- Actual full-startup Roma run: **141 GPU checks passed**, all **220,630,960**
  instance bytes verified, no duplicate instance-buffer upload, largest individual
  captured chunk **4,673,600 bytes**. This last number is not a peak-memory result.
  `full-startup-coast-campaign.log`.
- Visible shoreline route near Ostia: **157 GPU checks passed**, including two
  refined surfaces with **235,440 byte-exact source vertices** and initialized
  original coast textures. `ostia-full-coast-campaign.log`. This run precedes
  later explicit normal normalization (covered by the sloped-rock paired fixture)
  and the subsequent frozen paired-source image capture enhancement.

Full startup is explicitly requested for coast audits; the earlier direct-world
audits did not initialize the worldwide baseline and could retain null bindings.
Normal startup-route parity remains a separate gate.

The Ostia route uses a metre renderer and preserved legacy ground outside the
inland Roma guard. **It does not establish a live Terrain3D region at Ostia.**
Frozen paired audit subsequently passed **163 GPU checks**
(`ostia-coast-paired-campaign.log`). Both images in
`.runtime/terrain3d/campaign-audits/run-1796052774-20892-214381788` show the polygonal
shore and conspicuous river ribbon. Source image has campaign UI and a different
viewport size; this establishes baseline attribution, not pixel-exact parity or
visual acceptance. Terrain contact, visual seams/quality, full pilot,
streaming, memory/performance, features, saves and cutover remain unaccepted.
