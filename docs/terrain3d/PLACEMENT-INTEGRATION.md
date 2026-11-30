# Placement adapters: M0C.2a checkpoint

Completed adapter/cache substep, 16 November 2026. Normal campaign terrain is
still legacy; these changes prepare consumer behavior for a later native switch.
The parent M0C.2 boundary/contact milestone and M0C renderer milestone remain open.

## Behavior

`terrain_surface_authority.sample_placement` selects the published provider first.
Only the legacy provider permits a consumer's existing placement policy callback.
This preserves source-tile, force-near and coastal placement behavior before
cutover. Native regions use the native surface directly; consumer callbacks cannot
replace it with old heights. All service heights are metres; the campaign boundary
converts to kilometres. Separate land-only queries avoid doing height work for
every rejected vegetation candidate. Unknown/unavailable native land is excluded.

The settlement sampler uses this boundary, tags cached samples with publication
metadata and checks provider readiness before reusing them. Publication/edit/
rollback/origin revisions invalidate samples, coast caches and plans, increment
entry revisions and queue regeneration. Existing async revision checks prevent
older settlement work committing after invalidation.

Building contact uses the same boundary and preserves the legacy coastal rule.
Plans invalidate on publication changes. Unavailable foundation samples return
an explicit unavailable height; affected display groups hide instead of receiving
nonfinite transforms. Water-domain structure offsets remain the existing explicit
rule and still require the later water/harbor integration gate.

Farm/district meshes include publication revisions in their update keys. A mesh
refresh stages its sampled geometry before replacing existing meshes. Farms also
stage crop/fence transforms. Missing terrain hides these environments without
uploading invalid geometry; recovery retries even without a new publication.

Vegetation reads height and land through the placement boundary. A revision hides
and releases both coarse/local cells, including pinned and in-flight cells; root
ownership checks cancel obsolete uploads. Legacy disk placements are neither read
nor overwritten after any publication. Native persistent foliage storage and
instancer transfer remain separate work. Invalidation is deliberately global at
this stage; scoped region/guard-cell invalidation can be added when streaming is
integrated. Native publication is still gated off in the actual campaign.

## Verification

`tools/terrain-placement-validate.gd`: **34 checks passed on Vulkan / RTX 3060
Laptop GPU**. Covers a real cold-loaded native Roma fixture, legacy coastal parity,
native priority, cached-height invalidation, edits to crops/fences/foundations,
rollback, classification, provider loss/recovery and a real asynchronous upload
cancelled while its worker is running. Uniform editable terrain and delayed worker
are synthetic test fixtures, not evidence of migrated campaign regions.

Run from the repository root:

```powershell
& 'C:/Users/brand/tools/godot/4.7.2-stable/Godot_v4.7.2-stable_win64_console.exe' --path godot-prototype --script res://tools/terrain-placement-validate.gd --log-file C:/Users/brand/HistoricalGame/.runtime/terrain3d/m0c-placement-gpu.log -- --building-test-no-save
```

Use GPU access: the headless dummy renderer returns zero MultiMesh transforms
and cannot validate the actual crop/fence transform assertions. Retained evidence:
`godot-prototype/evidence/terrain3d/m0c-placement.json`.

Other checks passed during this substep: campaign UI 83, building chains 1,689,
grain farm 78, Roman buildings 4,388 (182 compositions), surface authority 1,277,
manifest gates 48 and campaign-height dispatch 116. Existing image/export warnings
and the restricted certificate-store warning remain as previously documented.

## Next work

Complete geometric guard coverage across region edges for footprints/routes,
native crop water/plot exclusions and guard-cell loading; verify narrow data holes
and seam behavior. Then integrate the native instancer as described in
`FOLIAGE-REFERENCE.md`, adapting metre units and shader instance data. M0C.3 still
needs the metre-space render/shader/camera/input switch, streaming and durable
state recovery. Do not mark M0C.2 or any region live from these adapter tests.
