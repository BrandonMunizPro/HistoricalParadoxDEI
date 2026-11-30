import fs from 'node:fs';
const root='godot-prototype/evidence/roman-settlement-slice';
const names=['preview-before_revision','preview-after_revision','preview-startup-final_revision'];
const runs=names.map(name=>JSON.parse(fs.readFileSync(`${root}/${name}/runtime.json`,'utf8')));
const fixed=(n,d=2)=>Number(n).toFixed(d);
let text=`# Roman visual pipeline follow-up — 16 November 2026

This checkout already contained the initial Roman visual architecture and its
14 November audit/measurements. This revision repairs that implementation; it
does not deliver a production Roman city kit. **Production acceptance fails.**

## A–B. Causes and repository architecture

[AUDIT.md](AUDIT.md) documents primitive-derived neutral/prototype geometry,
repeated silhouettes, camera-dependent proxy scale, city-specific branches and
proximity residency. The existing owner is SettlementPopulation; its visual
adapter uses MultiMesh, threaded resource requests, bounded mesh/height caches,
terrain/coast samplers and startup baseline preparation. The development model
is a disposable presentation model, not an authoritative population simulation.

The follow-up found additional defects: district reservations were mistaken for
physical foundations; gate/corner contact used centre-only samples; jetty water
validation sampled only a distant point; roads ended under warehouses; harbor
expansion omitted housing invalidation; removed buildings retained infrastructure
levels; baseline labels became stale; an upload could commit an obsolete state.

## C–D. Files and data contracts

Changed runtime files: settlement_visual_composition.gd,
settlement_visual_renderer.gd, settlement_visual_state.gd, and
src/presentation/settlement-visual-state.ts. Updated native validation and runtime
capture tools and TypeScript contract tests. Added settlement-visual-refresh.gd,
settlement-visual-acceptance.mjs, its Node tests, and this report generator.
New evidence directories retain the before, isolated after and final startup runs.

The existing schema remains version 1: SettlementVisualState, VisualPolicy,
rank profiles, asset manifest and layer signatures. No campaign save migration
or historical-site edit is required. Parcel signatures now include coastal,
port and fortification levels. Acceptance JSON separately inventories integration,
missing assets, placement failures and screenshot coverage; it cannot grant
aesthetic acceptance.

## E–G. Culture, ranks, population and specialization

The existing roman_italic profile retains 278 BCE tufa/stucco/timber/terracotta
direction, five composition tiers, population/prosperity bands and weighted
commercial/military/religious/civic/agricultural districts. Rank changes budgets
and footprint, never architectural scale. Unknown demographics remain null.
Graphical culture comes from architectural culture or an explicit override,
not controller ownership. Other cultures remain unavailable extension points.
No additional culture kit or anachronistic Imperial landmark was introduced.
Removing a port/walls chain now clears its infrastructure contribution in both
native and TypeScript adapters. Population and specialization continue to drive
their existing composition rules; there is no new demographic simulation.

## H–I. Placement, ports, walls and roads

Physical foundation checks use assetFootprint while collision reservations retain
their full district clearance. Existing relief and grade limits are unchanged.
Gate/corner pieces now pass full contact validation; any unsafe enclosure is
rejected whole. Road routing has six bounded deterministic detour candidates,
and internal approaches are checked against the settlement boundary.
Jetty validation samples both water edges along its length and rejects zero
direction vectors. A harbor approach ends outside the landward warehouse face.
No coastline, height source or historical anchor was altered.

## J. LOD, refresh and preloading

LOD thresholds come from the selected profile, with existing hysteresis. Baseline
rank/port/fort labels refresh immediately. Concurrent rebuilds are queued;
revision checks after the upload yield preserve the prior node and dirty state
instead of committing stale geometry. Missing cultures settle their requested
LOD while retaining a label. No new streamer or disk cache was added.

Normal startup is exercised in the final run, but a retained label is not an
authored city/port silhouette. Physical harbor and city baselines remain blocked
by missing art. The final capture harness forces a draw instead of waiting
indefinitely for post-draw when a native window stops presenting. An earlier
aborted after run hit that problem and ocean timestamp-query overflow; it is
excluded from measurements. The completed isolated after run predates only the
final warehouse-entrance correction; final startup captures use the final code.
The harness also forces warmup draws during startup, so its preparation time is
not an identical reproduction of ordinary window presentation. The final GPU
runtime JSON reports passed=true and 24 views; the command wrapper returned
exit 1 despite that report. The retained log contains image-import warnings and
no script errors. This is capture/integration evidence, not a clean process-exit
claim. The separate native placement and refresh checks both exited successfully.

## K–L. Production art

All 52 required manifest assets remain production-missing. Existing original
prototype meshes exercise the opt-in slice only. No production architecture was
reused or created, and no protected game assets were copied. The asset inventory
remains [roman-assets.json](../../godot-prototype/data/settlement-visuals/roman-assets.json):
residential clusters, civic/religious/military districts, fortifications, ports,
rural pieces, roads, props, hero assets, foundations and HLODs. Existing material
sources and their licensing do not constitute an authored Roman building kit.

## M. Native measurements

Godot 4.7.2, native Vulkan Forward+, RTX 3060 Laptop, 1280×720.
Single sequential runs; no OS/driver cache flush and no art-equivalent speedup
claim. Preparation includes different warmup work in startup mode. Each view
samples 60 process-frame wall intervals after 12 frames; these include streaming,
scheduling and presentation and are not isolated CPU or GPU timings. Peak memory
below is the maximum sampled view, not a continuously measured process peak.

| Run | Preparation s | Planner active s | Longest planner chunk ms | Sampled video GiB | Sampled static GiB |
|---|---:|---:|---:|---:|---:|
`;
for(let i=0;i<runs.length;i++){
  const r=runs[i];
  text+=`| ${names[i]} | ${fixed(r.startupMs/1000)} | ${fixed(r.pipeline.generationMs/1000)} | ${fixed(r.pipeline.maxGenerationChunkMs)} | ${fixed(Math.max(...r.views.map(v=>v.videoBytes))/2**30)} | ${fixed(Math.max(...r.views.map(v=>v.staticBytes))/2**30)} |\n`;
}
text+='\n| Fixture | Before parcels | Final parcels | Final enclosure rejection | Final harbor rejection | Final close mean / p99 ms | Final close draw calls |\n|---|---:|---:|---|---|---:|---:|\n';
for(const fixture of Object.values(runs[2].pipeline.entries)){
  const old=Object.values(runs[0].pipeline.entries).find(e=>e.site===fixture.site);
  const view=runs[2].views.find(v=>v.case===fixture.site&&v.distanceKm===.65);
  text+=`| ${fixture.site} | ${old.plan.acceptedPieces} | ${fixture.plan.acceptedPieces} | ${fixture.plan.walls||'—'} | ${fixture.plan.harbor||'—'} | ${fixed(view.frames.meanMs)} / ${fixed(view.frames.p99Ms)} | ${view.drawCalls} |\n`;
}
text+=`
Draw calls are whole-frame engine totals, not settlement-only counts. Runtime JSON
retains refresh latency, LOD transitions, cache hits/misses/estimated bytes,
baseline count and per-view sampled memory. Planner chunks still exceed an
interactive frame budget; no general performance improvement is established.
Preparation differences are strongly cache/environment sensitive. Material-only
draw counts and isolated GPU/CPU timing were not measured.

## N. Verification

- 548 TypeScript repository tests pass with two workers; typecheck, build/smoke
  and targeted ESLint pass. An initial unconstrained run timed out in two existing
  5-second integrity tests while native capture was active; bounded workers pass.
- 449 native placement/contract checks pass, including whole enclosure rejection,
  authored-footprint foundations, detours, water sockets and warehouse access.
- Nine native renderer checks pass, including state changes during asynchronous
  upload, retained dirty layers, baseline refresh and unavailable-culture LOD.
- Six fixture states/layer signatures match across TypeScript and GDScript.
- Two standalone Node acceptance tests pass: integration success cannot imply
  production success, and incomplete/out-of-directory captures fail coverage.

## O. Captures and visual inspection

Each completed route contains 24 captures: Roma, Ostia, Capua, Aricia, Minturnae
and Formiae at 0.65/4/35/500 km. These are synthetic visual states on canonical
anchors, not historical starts. Before and final real images were inspected for
Roma, Capua and Ostia. Roma remains an empty/sparse development result rather
than a recognizable capital; Capua gains prototype placement, and Ostia still
lacks authored waterfront infrastructure. These screenshots fail final art
acceptance. See the final runtime/acceptance JSON and linked captures below.

- [Before Roma](../../${root}/preview-before_revision/roma-0.65.png)
- [Final Roma](../../${root}/preview-startup-final_revision/roma-0.65.png)
- [Final Capua](../../${root}/preview-startup-final_revision/capua-0.65.png)
- [Final Ostia](../../${root}/preview-startup-final_revision/ostia-0.65.png)
- [Final native report](../../${root}/preview-startup-final_revision/runtime.json)
- [Acceptance inventory](../../${root}/preview-startup-final_revision/acceptance.json)

## P. Remaining work

Production asset authoring/review and recognizable city silhouettes are still
required. Roma/Aricia terrain placement and Formiae harbor routing remain
acceptance failures. Bounded waypoint detours are not a full terrain navigation
solver. Walls retain a profile-defined irregular footprint rather than a
terrain-adaptive enclosure search. Campaign-wide road graph attachment,
agricultural fringe fields, visible construction/damage art, production HLODs,
foundation sockets and broad slope/coast-angle/daylight/rapid-pan QA remain.
The fixture route exercises repeated zoom/camera jumps but is not a dedicated
rapid-pan benchmark. Normal startup uses existing caches, not a verified
flushed-cache cold start. Current default visuals remain because enabling this
development slice as final Roman art would violate the asset/quality gate.
`;
fs.writeFileSync('docs/roman-settlement-slice/REVISION-REPORT.md',text);
console.log('SETTLEMENT_REVISION_REPORT_WRITTEN');
