# Southern Hispania source, eligibility and water-policy audit - 11 December 2026

The original-source parent at [-4.8,38.2] now has independent terrain and
eleven-record population eligibility proofs. A separate water-query candidate
preserves original raw triangles, island holes, levels and reservoir fragment
masking. It is not registered with a viewer or campaign. Read
[WESTERN-COVERAGE-HISPANIA-SOUTH-PREPARATION.md](WESTERN-COVERAGE-HISPANIA-SOUTH-PREPARATION.md)
for the retained parent and full source-water census.

## Source and identities

Source-v1 executes the original sampler functions and passes 14,763 masks with
zero mismatches. All selected positions on that regional lattice use Hispania;
13,927 land-height samples have maximum difference 0.105097597 m. Habitat has
13,927 samples/max blend difference 0.001963958 (<1/255), with original climate
and scope errors zero. A separate southwest corner audit checks 32,768 positions
and independently finds all 1,338 African-selected parent nodes: original water,
zero mask mismatches and no threshold skips. The tiny African corner is not
silently omitted because the regional lattice misses it.

Data-audit-v1 passes 105 checks. Gades, Malaca, Sexi, Abdera, Carmo, Corduba,
Castulo, Hispalis, Acci, Basti and Tutugi retain their complete canonical research
records, coordinates, alternate names, notes, sources and unapproved statuses.
The unchanged original population eligibility loop accepts all eleven as source
land. Original world projection/native metre-frame maximum difference is
0.109653659 m; nearest native grid-node original relief errors are below
0.011304 m. Original rivers remain zero; both complete raw lake records remain.

Sexi is not ready for parent-only settlement rendering. Its original coordinate
is source land at 19.145878713 m, but the coarse 100 m parent interpolates
-2.544518948 m across the coastal mask edge, a 21.690397661 m difference. Its
nearest grid node agrees within 0.003543205 m. Preserve the record and original
eligibility; build source-supported fine coastal geometry and footprint proof
before rendering its settlement. Do not move the coordinate or manufacture land.

## Raw water and candidate queries

Both complete raw polygons retain 184 vertices, 182 original triangles, three
boundary rings and one island hole. Original levels are 462.5 m for
source-lake-78-0 (Alcántara) and 727.3584455220957 m for source-lake-84-0 (Cíjara).
No source geometry, mask, historical policy, terrain height or lake bed is edited.

The water sample audit checks 7,098 positions, including raw triangle vertices,
centers and surrounding grids. Triangle/ring interior classification has zero
mismatches. Of 1,619 raw-triangle probes, 1,330 are hidden by the original
reservoir mask. Of the remaining 289, independent source and actual cold native
heights both allow water at 161 and occlude it at 128. These are sampled height
allowances rather than full rendered water-area measurements. The maximum
arbitrary-coordinate source/native height difference is about 5.19 m, while
tested height-allowance classification agrees throughout.

The new `native_hispania_south_water_policy.gd` candidate preserves the existing
ground sample outside the original triangles, under the original nearest-filtered
mask, or where actual native ground occludes the original water level. It returns
the exact original lake ID/level only for supported unmasked water above ground.
Missing ground and unproven two-metre raw-shore/ten-metre mask-boundary bands are
explicitly unavailable. It does not silently classify those bands as wet or dry.

Candidate query validation passes 6,333 available probes: eight water and 6,325
ground, with zero mismatches. Another 549 raw-shore and 216 mask-boundary probes
remain unavailable. Missing ground is rejected. The helper is bound as normalized
UTF-8/LF so Git line-ending conversion cannot invalidate its source binding.
No surface provider or campaign state is registered by this audit.

## Actual GPU evidence and retained candidates

The GPU harness executes the reviewed original shader variant, including the
African and Hispania historical reservoir masks, over independent point quads.
It preserves original discard code and changes only diagnostic output color,
lighting and the point-atlas coordinate feed. Controlled depth quads test the
actual cold-native height allowance. The point atlas is a diagnostic test, not
a regional terrain viewer.

All revisions have 7,098 raw-control probes/zero mismatches, and 5,674 stable
original-mask and native-depth probes each/zero mismatches. There are 1,424
reported mask-boundary guards. Two mask-only GPU/CPU precision differences lie
inside the ten-metre guard; controlled native-depth classification has no guarded
differences. These differences are retained, not erased by changing source masks
or tolerances.

The harness also boots the actual original campaign terrain and lake renderer.
It records an unchanged-material reference and a diagnostic capture with the
same original fragment suppression and depth test. Decorations/UI are hidden
for those terrain/water comparisons. The original shader variant is checked and
saved before diagnostic color changes. Positive water witnesses are required.

- Review-1 is retained as failed: its whole-lake Alcántara view has no usable
  guarded interior probes at that pixel footprint. Zero samples do not pass.
- Review-2 uses 4 km views centered on source-proven rim witnesses, but is
  retained as failed because logical 1920×1080 camera coordinates were compared
  directly with 1280×720 capture pixels.
- Review-3 corrects the logical-to-image pixel mapping and records both sizes.
  Source geometry, original materials/masks, levels, heights and guard thresholds
  are unchanged. It passes 19 checks, including the actual original lake views: 22 Alcántara
  and 20 Cíjara guarded interior probes, zero candidate differences, and one
  positive visible-water witness in each view. Earlier candidates are never
  reused as passed proof.

## Continuation checkpoint

Source-water-audit-receipt-v1 seals **1,516 inputs and 47 evidence files**.
All **1,499 prior inputs and eight prior evidence files** remain unchanged,
including UI, attributes, native data and all 43 bookmarked original water
files. The successful source, edge, data, samples, query and GPU review-3
processes exit 0 without script, shader or renderer errors. Existing raw-image
export warnings remain; the two failed GPU candidates and their logs remain
explicitly retained.

Read-only verification:

```powershell
node godot-prototype/tools/terrain3d-western-africa-hispania-south-audit-receipt.mjs --verify
```

GPU parity applies to the 42 guarded interior original-renderer probes, not
whole water areas or boundary classification. No complete water provider,
native terrain viewer, window/gameplay parity or campaign cutover is certified.

Next: validate actual native water rendering through the original fragment
mask and native terrain depth, resolve guarded edge queries, and add bounded
fine settlement/coast detail. Sexi requires explicit fine shore coverage before
houses. Do not attach a blanket raw-polygon lake provider, resurrect suppressed
reservoir interiors or lower a lake bed across the raw polygons.

Work remains local, uncommitted and unpushed. No region is campaign-live. Full
shore/bank/harbor, materials/zoom, building-session and gameplay parity gates
remain; Roman art stays deferred.
