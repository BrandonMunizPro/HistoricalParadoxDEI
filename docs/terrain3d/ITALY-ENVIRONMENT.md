# Original Italy environment transfer

3 December 2026. Frozen visual derivatives, no regional cutover.

Open `Open-Terrain3D-World.cmd`, then **Inspect Ostia** or **Inspect Aricia**.
Both towns now show original surrounding trees, shrubs and rocks. Ostia also
includes its existing nearby river ribbons. Original city layouts remain intact.

| Source subset | Scenery instances | River vertices | Parts |
|---|---:|---:|---:|
| Ostia, original settled 1.5 km view | 7,777 | 396 | 114 |
| Aricia, original settled 1.5 km view | 10,904 | 0 | 144 |

The builder captures existing visible regional scenery batches, filtered to the
interior of the corresponding native detail patch. It preserves source instance
indices, transforms, colors and custom data. Original river quads, horizontal
vertices, UVs, colors and authored shader survive. The accepted derivative uses
complete quads at the capture boundary. No new river or plant distribution is
generated. Source nodes and user saves receive no writes.

The runtime clones the frozen data before adjusting Y through the view's shared
geographic native surface authority. Plants retain their captured source-ground
offsets. Both banks at each original river cross section use the higher native
ground plus the original 3 m clearance. Queries are metres; the strategic renderer
uses 100 metres per render unit. The original meshes remain local kilometres
under a single scale/origin transform. All environment roots release on area exit
and reload on revisit; they display below the original local 37 km distance.

The water keeps authored ripple shading. Live GPU FFT textures cannot be stored
in the frozen scene and are explicitly cleared/disabled. Coastline, ocean and
harbor transfer is still pending. This is not streaming or raster-contact proof.

Accepted GPU evidence in `godot-prototype/evidence/terrain3d/italy-environment/`:

- `validation.json`: 557 checks, exit 0. Exact frozen-buffer hashes, horizontal
  layouts, source attributes, source dependencies, shared surface API targets,
  visible contribution, complete river quads, release/revisit and Aricia grain parity.
- `window-validation.json`: 14 checks, exit 0. Actual campaign window methods with
  a minimal processing owner over two open/Inspect Roma/return cycles.
- `ostia.png`, `ostia-river.png`, `aricia.png`: real GPU captures, visually inspected.
- `delivery.json`: exact implementation, data and evidence SHA-256 bindings.

Maximum scenery API-target error: 0.000059575 m. Minimum river-bank clearance:
2.999999374 m. Isolating the transferred river changes 8,231 sampled pixels.
Zero script/shader/renderer errors in both accepted builders and GPU suites;
existing source raw-image/export warnings remain.

Aricia's original and native full-grain allocations agree: 100 x 100 m plot,
~140/150 m anchor, incompatible. All four stages report
`Landscape exceeds allocated slot plot` in both renderers. This preserves the
original result; do not flatten terrain, relocate the anchor or weaken rules.

Recheck with the Godot executable recorded in `RESUME.md`, project path
`godot-prototype`, script `res://tools/terrain-world-environment-validate.gd` and
`-- --building-test-no-save --automation-input-lock`. Preserve accepted evidence
before rerunning; the validator writes its fixed evidence directory.

Next: original Ostia beach/surf and harbor approach. Any shoreline ownership or
height adaptation must keep rendered geometry and shared queries coherent.
Then extend to Roma's surrounding environment and the remaining regional layers.
