# Northern Italy native landscape — 8 December

The user authorized continuing the regional rollout after southern Italy.
Northern Italy now has its original-detail view, a fine Ligurian coast around
Genua/Camogli/Portofino, original Alpine relief and snow/rock fields, and the
original lakes. This is a private visual consumer, not a live campaign cutover.

Open `Open-Northern-Italy-Terrain3D.cmd` or its fullscreen launcher, or use the
Northern Italy entry in the existing campaign menu/settings. F11/button,
minimize/maximize, Escape restoration and producer shutdown use the accepted
native-window lifecycle.

## Native geography and original features

- Frame `[10.5,44.5]`; all Terrain3D transforms remain identity, in metres.
- Parent `italy-north-parent-v4`: 24 native regions, 100 m grid, 409.6 km wide
  and 614.4 km north/south. The original 409.6 km active window keeps its exact
  17 settlement records. A 204.8 km sourced northern guard prevents the Alpine
  horizon from becoming a false sea. The guard adds terrain, not new settlement
  records or campaign state.
- Original Alpine source triangle interpolation and 1.5 height presentation are
  baked into the actual native grid. Original Alpine snow and bare-rock fields
  decorate the full native PBR material. No shader-only height displacement.
- Liguria `liguria-v1`: six 2048-vertex native regions, 49.152 x 32.768 km at
  8 m interpolation. Original GLO-30 point samples are joined across 9E without
  holes or per-tile clamping. The grid does not create measured 8 m source detail.
  All 12 original closed land rings/islets remain, with original run splitting,
  18 m simplification, corner rounding and float32 packing. Native rocky/sandy
  grading and the actual plugin ocean retain the accepted Sicily method.
- All 17 complete original settlement records, IDs, coordinates and notices
  remain; 720 supported neutral houses use original seeded layouts. No city
  is shifted to conceal unsupported footprints. Original scenery, habitat,
  bounded native trees and 54 source rivers use the same private authority.

## Lakes and shared authority

All 18 original lake records in the active northern window retain their IDs and
regional water levels. Original corrected rings replace the older simple rings
exactly where the original map already did so. Where an island hole exists,
the original water triangle topology is retained; the island stays dry.

The native parent has authored lake beds and graded banks at the unchanged
original water datum. The 25 m interior depth and 150 m bank transition are
presentation, not measured bathymetry. Lake water retains the original inland
water shader and ripple behavior. Coastal sea uses the plugin ocean.

Before any detail client is constructed, the northern initialization hook creates
one private land/water authority. Land uses actual native heights; a visible
lake returns its original water level and upward normal, with the native bed
height available separately. Lake queries and rendered water agree, source
scenery is rejected from water, and every detail client shares the same service.
No active/published campaign authority is replaced and no region is published.

## Verification and retained candidates

- Parent v4 cold load: 6,468 samples, maximum 0.000000000000114 m error.
- Ligurian fine cold load: 6,468 samples, maximum 0.000060673 m error;
  zero source fallbacks. The source point lattice has adjacent tile columns,
  with no duplicated shared samples and no holes.
- GPU review-3: 501 checks passed. Independent original closed-ring comparison:
  7,231 samples, zero mismatches. Original lake checks: all 18 records, 64 water
  contacts, zero water-level error, no exposed sampled bed and one island hole
  checked against both authority and actual rendered water triangles.
- Original scenery: 323 sampled contacts, maximum 0.000030518 m error.
- The final guarded parent matches the fine coast's recorded v2 source parent
  at all 2,035 compatibility samples, maximum difference 0 m. The Alpine guard
  is actual saved native land geometry, not a background-image fill.
- Actual campaign native-window checks: 26 northern and 26 southern regression
  checks passed. Final native/cold/window processes exit 0, with no final
  script/shader/renderer errors. Existing raw-image/export warnings remain.

Evidence: `godot-prototype/evidence/terrain3d/native-north/`. Review-1 retains the
first view and original comparison; review-2 adds the sea-facing raised-shore
bookmark, legible regional labels and sourced northern guard. Review-3 checks
the actual island triangles and captures the original renderer at the final
native geographic bookmark/range/pitch/yaw/FOV, preserving each renderer's own
ground elevation. Original comparison SHA-256:
`7bec8b83f50d7b3c34638e972af056c00e5bfe67d80cc209139aae976336fcff`.

Parent v2 (first flat lake guard), v3 (graded shores) and presentation v1 remain
recorded. Runtime uses parent v4 and `italy-north-presentation-v2`; Ligurian
geometry remains v1. The fine grid was built against parent v2 and the explicit
compatibility test verifies its unchanged source heights in the final parent.
No completed manifest or validation record was overwritten.

Reusable explicit-config tools now crop original point data, derive original
closed coast masks and build/cold-verify metre-native fine grids for subsequent
regions. Ancona/Conero preparation now passes 4,356 cold checks, maximum
0.000028348 m error, with zero source fallbacks. Its four native 2048-vertex
regions have 8 m interpolation; it remains data preparation only until its
original-detail viewer and GPU/authority checks are completed. Continue there,
then Greece and Anatolia in the authorized order. Other fine shores, detailed
lake/river banks, original building-session integration, gameplay/zoom-edge parity
and campaign cutover remain separate gates.

The implementation receipt binds 303 inputs and confirms all 43 bookmarked
original water files unchanged. Accepted Sicily, central and southern runtime
presentation bindings remain unchanged and are checked again by that receipt.
