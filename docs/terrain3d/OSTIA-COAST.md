# Original Ostia coast transfer

3 December 2026. Accepted frozen source visual derivative; no regional cutover.

Open `Open-Terrain3D-World.cmd`, then **Inspect Ostia coast**. This opens the
existing source 12.235 / 41.75 coastline view inside the native Italy area.

The V3 derivative reuses actual settled production beach and surf meshes,
captured at 3 km distance. Original vertex buffers (117,720 vertices each),
normals, UVs and style colors are retained. Complete source quads are selected
within the new native footprint; each mesh has 484,176 retained indices,
161,392 triangles. A portable image texture preserves the original GPU coast
field. The reviewed material conversion is adjusted from metres to the existing
100 metres/render-unit strategic view; authored local units remain kilometres.
The original beach/wash/surf shaders use a private pausable view clock.

The previous Ostia city footprint ended too close to the sea. Its native patch
now extends one 6.4 km region west, with six 25 m tiles. The original four-tile
source remains immutable. The new west extension samples existing terrain with
a 500 m parent-edge blend. The new derivative lowers 9,265 native vertices below
the shoreline, up to 11.719742715 m, to make room beneath the original geometry.
This bed is a rendering accommodation, not a bathymetric dataset. Original beach
vertices receive no vertical changes. Roma and Aricia native patches are unchanged.

A triangle index resolves the original beach mesh. Shared geographic queries
select the highest displayed native ground, beach or sea surface. Offshore
classification and native land color use the same captured source coast field.
The existing native sea color/roughness continues under source surf using flat
water normals; full original animated ocean/FFT is still pending. Surf's cosmetic
wash does not move ground queries. This does not certify GPU raster contacts,
seam normals, historical shoreline accuracy or gameplay harbor approaches.

Accepted evidence: `godot-prototype/evidence/terrain3d/ostia-coast/`.

| Suite | Checks | Result |
|---|---:|---|
| Original coast / native surface | 8,687 | Pass, exit 0 |
| Existing Ostia/Aricia environment | 557 | Pass, exit 0 |
| Original four-stage Roma grain chain | 45 | Pass, exit 0; source save unchanged |
| Campaign map window methods | 14 | Pass, exit 0 |

Zero script/shader/renderer errors in accepted suites and builder. Existing
raw-image/export and intentional scaled-height warnings remain. At 2,606 land
and 1,720 water samples, geographic height agrees with displayed triangle/sea
height with maximum measured error 0 m. Original shoreline contributes 8,744
sampled pixels; five seconds of original wash/surf time changes 1,996 samples.
Overview and close captures were visually inspected. The delivery record binds
code, native data and accepted evidence by SHA-256.

V1 technical results were rejected visually because the old city footprint cut
off the sea-facing beach. V2 extended the footprint but retained old native land
color and incorrect sea-plane normals. Both remain scratch data under
`.runtime/terrain3d/rejected-coast-captures/`; V3 is the runtime version.

Builder: `tools/terrain3d-build-ostia-coast.gd`, refusing existing manifests.
Coast validator: `tools/terrain-world-coast-validate.gd`. Run with the Godot
executable in `RESUME.md`, project path `godot-prototype`, a workspace log and
`-- --building-test-no-save --automation-input-lock`. Preserve accepted evidence
before rerunning because the coast validator uses a fixed output directory.
Environment/farm/window regressions were directed into new subfolders here;
earlier completed evidence was not overwritten.

Next: transfer existing source shoreline candidates and harbor approach/footprint
validation, then the original harbor building chain. `coast_candidates()` stays
gated until those checks pass. Continue the remaining Italy layers afterward.
