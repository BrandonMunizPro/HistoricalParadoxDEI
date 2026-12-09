# Levant and Cyprus native coast — 9 December 2026

This private regional viewer extends the accepted Sicily metre-space Terrain3D
ground, demo ocean and original-detail pipeline through the Levant and Cyprus.
The native parent/active window extends 102.4 km west of the prepared window so
Nea Paphos and the whole Cyprus coastline remain covered. It retains all 28
complete original settlement records, their canonical coordinates, statuses and
notices. Geographic overlap does not create duplicate campaign state.

`levant-cyprus-parent-v2` has twenty 100 m native regions at identity transform,
extent [-307200,-204800,512000,409600], frame [35,34.5]. Original source precedence
selects 8,681,195 Levant, 8,064,664 Mediterranean-island, 4,038,480 Anatolian and
263 Arabian vertices; 186,918 remain prepared-parent/open-water coverage. The
996,786 mask corrections restore original source coverage missing from the
single-source preparation, including Cyprus. They do not alter original masks.
No original lake mesh intersects this window and no lake is invented.

Two fine coasts use the same original GLO-30 samples, closed packed coastline
rings, 1.5 height presentation, rocky/sandy/submerged grading and 500 m parent
transition as the accepted native coast pipeline:

- `byblos-berytus-v1`: six 2,048-cell regions at 8 m, twenty original closed
  land rings, two source crops spanning Byblos and Berytus.
- `kourion-cyprus-v1`: four 2,048-cell regions at 8 m, one original closed
  island ring and two source crops around Kourion and the nearby sandy coast.

These grids interpolate source elevations; shore/bathymetric grading is authored
presentation, not measured 8 m relief or surveyed ancient bathymetry. The island
and mainland patches share one private native surface authority. The viewer
selects exactly one matching fine plugin ocean at close range, and the parent
ocean at regional range. Completed shared regional map/water code is unchanged.

Cold verification passes 5,412 parent samples (maximum 0.000000000000114 m),
6,468 Byblos/Berytus samples (0.000121951 m) and 4,356 Kourion samples
(0.000058098 m). Both fine coasts have zero source fallbacks.
Original-function source proof v2 passes 18,425 masks with zero mismatches:
4,992 Levant land heights (maximum 0.147420 m), 814 island heights (0.085392 m)
and 1,347 Anatolian heights (0.154376 m). One scope-threshold point is reported
separately; no Vector2 mask discrepancy occurs. Sixteen direct witnesses cover
the small 263-vertex Arabian transition missed by the broad grid; all original
classifications/heights agree, maximum 0.021440 m. Completed proof v1 is retained;
v2 adds this coverage without changing terrain or original scopes.

Headless preflight verifies actual runtime rocky/sandy selection against both
saved coasts. Chosen mainland heights are 26.472 m rocky and 2.859 m sandy;
Cyprus heights are 30.521 m rocky and 1.607 m sandy. GPU/reference/window checks
are recorded separately; this preflight alone makes no graphics-quality claim.

Open `Open-Levant-Cyprus-Terrain3D.cmd`, the fullscreen variant, or the Levant and
Cyprus campaign map/settings entry. The native OS window supports maximize,
minimize, F11 fullscreen, and cooperative return/close. Original detail, source
river rendering and bounded native tree promotion follow the existing clients.
The regional consumer is not a gameplay/live-region cutover. Original detail
loads 1,021 supported houses; the original source census has zero rivers/lakes
inside this window.

GPU review-1 passes 336 checks: 7,251 mainland and 4,736 island closed-coast
contacts with zero mismatches; 273 original scenery contacts, maximum height
error 0.000003815 m; native tree instances 256/18/232/189 at the four shore poses.
Actual rocky/sandy ground controls and the corresponding close plugin ocean
pass at both coasts. Canonical Kourion uses its own fine ocean; canonical Nea
Paphos stays in the widened western parent. Full Cyprus native coverage and one
shared private authority pass. The regional overview uses only parent ocean.
Original-renderer comparisons use the final native geographic shore poses for
both coasts. Actual native captures cover four shores, seven towns and the overview.
Levant and eastern-Anatolia regression native windows pass 26 checks each.
Final GPU/source/cold/bookmark/window processes exit 0, with no script, shader
or renderer errors. Existing raw-image/export warnings remain.

The immutable receipt under
`godot-prototype/evidence/terrain3d/native-levant-cyprus/implementation-receipt.json`
binds 370 inputs and 29 evidence files and verifies all completed regional runtime
bindings and all 43 bookmarked original water files. All 400 unique receipt
artifacts are tracked and their input/evidence hashes passed staged Git audit.
Implementation/data/evidence commit `c82a6892d7996b26aace958f9ac24af8b175c939`
is pushed to origin/main. The whitespace audit permits extra EOF blank
lines to preserve sealed runtime bytes, including one in native_levant_map.gd;
original license copies are checked byte-for-byte and excluded from style checks.

Next follows the approved queue: Egypt's delta and Nile, then the remaining
Egyptian/African sections. `egypt_delta-v1` is cold-verified parent preparation
only: 4,356 samples, maximum error 0.000059755 m. Its original-source/water audit,
detailed native coast, original actors and GPU/window proof still come next.
Remaining fine shores, bank/river/harbor contacts, climate/material distinctions,
zoom-edge coverage and building-session/gameplay parity gate full migration.
