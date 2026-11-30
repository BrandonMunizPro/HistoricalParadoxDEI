# Preserve the derived Tiber coastal land policy

25 November 2026. The base regional mask is not the entire campaign placement
policy. `northern_italy_world.is_land()` first consults the fixed coast catalog
within 220 m of a segment and uses the existing 6–35 m beach-dependent clearance.
The separate Pellaro local override and eastern surface overrides are outside
the explicitly supported Tiber candidate domain.

Query-only Ostia census found **26 disagreements in 2,601 probes** between the
base raster and the actual derived method: base land **1,568**, derived land
**1,552**. A raster-only mask must not be accepted as complete coastal policy.

`terrain_tiber_land_classifier.gd` privately copies the applicable fixed index
cells and source segment records, preserving source index order, signed normals,
nearest-segment cutoff and beach clearance. One complete index-cell guard surrounds
the projected work bounds. It retains an independent base-raster snapshot and
fingerprints source mask, policy scripts, index files and used source chunks.
`source_files_current()` must pass again before handoff; production source owner
coverage remains a separate requirement. Work outside the bounded Tiber domain,
local-coast overlap and alternate coast baseline modes reject explicitly.

`tools/terrain-coastal-policy-census.gd` compared the compiled snapshot against
the actual derived method on **2,601 grid probes + 110 boundary probes**, with
**zero mismatches**. Boundary probes cover the 6/35 m clearance and 220 m lookup
cutoff. This is a query-only headless source-policy diagnostic, not native terrain
coverage, harbor/water-height acceptance or a live campaign cutover.
Evidence: `godot-prototype/evidence/terrain3d/coastal-policy-census.json`; log:
`.runtime/terrain3d/coastal-policy-census.log`.

The actual campaign private-origin/farm/district/native-crop audit is now using
the compiled classifier. Inspect its final results before claiming acceptance:
`.runtime/terrain3d/derived-classified-native-crops.log`. The existing 72-check
crop transform audit predates this classifier integration and remains historical.
