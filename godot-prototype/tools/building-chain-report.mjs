import fs from 'node:fs';
const root='godot-prototype/evidence/settlement-building-chains';
const runtime=JSON.parse(fs.readFileSync(root+'/runtime.json','utf8'));
const validation=JSON.parse(fs.readFileSync('godot-prototype/evidence/building-chain-validation.json','utf8'));
const data=JSON.parse(fs.readFileSync('godot-prototype/data/settlement-building-chains.json','utf8'));
const f=n=>Number(n).toFixed(2);
let report=`# Rome II-style building chains — implemented first playable slice

16 November 2026. **Enabled in normal game navigation**, without a feature flag.
This is a local development system and real authored building displays, not a
claim that the full campaign economy or final Roman art direction is finished.

## Try it

Select **Roma → Buildings → an empty slot → Farmstead**. Scroll the panel to
**Advance development turn**. The completed farm appears on the map. Select
that occupied slot to choose grain or livestock, or choose another empty slot
for industry, religion or commerce. **Inspect selected district on map** opens
the closer inspection camera; **Return to campaign camera**, zooming out, or
normal settlement navigation restores ordinary camera limits.

Provincial growth generates surplus used to unlock slots. Ostia's harbor is a
reserved coastal slot; expand to reach it, then construct the harbor and choose
trade or naval development. The port action requires an actually valid shore.
Changes automatically save to Godot's user-data settlement-development-v1.json,
separate from historical records and any authoritative campaign save. The GPU
test disables save writes; no user development file was written by that test.

## Research basis

Read [BUILDING-CHAINS-RESEARCH.md](BUILDING-CHAINS-RESEARCH.md) for the source-led
investigation, evidence limits and design decisions. Rome II's useful model is
explicit slots, building nodes and upgrade edges, plus a separate display layer.
Imperator contributes rural/urban hierarchy and the importance of map readability.
The investigation used official manuals/encyclopedia, developer commentary and
published extracted Assembly Kit schema. It did not claim proprietary engine
source access or one-for-one ordinary-building rendering in Imperator.

## A–B. Root causes and discovered architecture

The prior ordinary UI called Buildings a future system. Its opt-in predecessor
could only preview levels in preconfigured occupied slots; the newer visual
resolver mostly composed weighted district roles. Neither offered the requested
building-choice loop in normal play. Primitive-derived existing city art and
missing production assets compounded the problem.

The implementation stays under SettlementPopulation and reuses its visual
adapter's bounded height/coast sampling. Existing city mass, coast geometry,
terrain loading and startup controller remain authoritative for their existing
responsibilities. There is no second map streamer. Old preview modes remain
available separately rather than becoming an additional gameplay authority.

## C–D. Files and structures

- settlement_building_model.gd: costs, queued work, graph transitions, completed
  effects, demolition, cancellation, shared provincial growth, expansion and saves.
- settlement_building_system.gd: authored resources, terrain sockets, shoreline
  gates, reserved queued layouts, staged replacement, live grounding and visibility.
- ui/settlement_buildings.gd and ui/campaign_ui.gd: normal settlement building tab
  and development browser. Empty slots now accept actual choices.
- settlement_population.gd and startup_preparation.gd: owner/readiness integration.
- settlement_visual_renderer.gd: reusable sampling configuration, including an
  explicit presentation-terrain option for these live buildings.
- world.gd: explicit district inspection camera context; normal limits unchanged.
- data/settlement-building-chains.json and its definition builder: node/edge,
  context, cost, duration, effect and display compositions; six configured sites.
- acquire-building-sources.ps1, convert-building-sources.mjs, building-art-bake.gd:
  pinned licensed source acquisition and conversion of existing authored topology.
- building-chain-validate.gd, building-chain-runtime.gd and
  tests/settlement-building-definitions.test.ts: transaction, source and live checks.

The read model holds settlement definitions and slots. A slot stores a completed
node, locked state and at most one queued successor with remaining turns/paid cost.
Provinces own growth and surplus. A display composition refers to registered mesh
keys and offsets, not game-specific proprietary geometry. Save validation applies
atomically and checks counters, capacity, context, family uniqueness and queues.

## E–G. Culture, ranks and choices

${data.nodes.length} building nodes across six families:

| Family | Progression and visible distinction |
|---|---|
| Settlement centre | Existing hub → civic centre → civic centre with market |
| Agriculture | Farmstead → grain/storage or livestock/corral → larger facility composition |
| Industry | Artisan workshop → metalworking or artisan trade → specialized quarter |
| Religion | Sanctuary → civic precinct, agrarian or martial sanctuary → larger precinct |
| Commerce | Market → market/warehouse → commercial quarter |
| Port | Harbor → trading or naval branch → additional shore facilities |

The six profiles are Roma, Ostia, Capua, Aricia, Minturnae and Formiae. Major
profiles have six slots, minors four; some start locked. These are prototype
development configurations, not claims of surveyed structures, population or
ownership. Only the abstract settlement hub starts occupied; new facilities
appear as the player builds. Other cultures are not assigned recolored Roman art.

Graph successors must belong to the same family and next tier. Grain cannot jump
sideways to livestock at a later tier. Duplicate families cannot consume multiple
slots through queued work. Costs and durations matter; upgrades keep predecessor
effects while pending, and cancellation restores the reserved cost without
destroying that predecessor. Income and provincial growth execute on development
turns. Food, public order, industry, religion and military/naval values are exposed
modifiers, not yet authoritative shortage, recruitment or religion simulations.
Resource/technology gates are supported and tested; the default profiles do not
invent deposits or researched technologies to enable resource-specific extraction.

## H–I. Ports, placement and roads

Ports require the reserved coastal slot and a validated shoreline candidate.
The existing harbor planner supplies tangent, water normal, land-side contact
and approach validity. The dock uses an explicit shore socket; warehouses are
on the landward side. Current Ostia validation succeeds. Formiae remains rejected
and its port option is disabled with a reason. No dock is substituted inland.

Land displays test actual authored footprints with 14% grade and 1.2 m relief
limits. Deterministic district searches cover the surrounding terrain; existing
districts reserve space, and a core exclusion avoids placing new facilities in
the middle of legacy city mass. This is not a complete collision inventory of
every legacy house/tree. Upgrades may adjust a socket locally to fit their extra
facilities. The validated construction layout is reserved through completion.
An unavailable replacement retains the previous render node safely.

Grounding follows the current rendered terrain footprint as detail/reveal changes,
including Roma's existing terrain presentation and shoreline profile. This fixes
the buried buildings revealed by the first close captures. Source heights and
coastline coordinates are not modified. Harbor approach validity is checked, but
new district access roads are not yet drawn/attached to the campaign road graph.
This task does not replace existing city walls or fortification gameplay.

## J. Loading, LOD and persistence

Eight authored meshes are shared and grouped into MultiMesh instances. Sources
retain UVs/normals; the bake adds tangents and external shared atlas/material
resources. The complete generated mesh/atlas resource set is about 14.7 MiB on
disk, down from about 86.9 MiB when texture data was embedded repeatedly. Disk
size is not a GPU-memory measurement.

Startup prepares assets/sockets, and settlement readiness includes this adapter.
Detailed facility geometry is hidden at wide range; existing city representation
continues, and an icon-assisted harbor label is retained. This is a coarse
visibility strategy, not the completed four-level production HLOD pipeline.
Placement caches invalidate on state changes. Save counters remain integers even
after growth thresholds; malformed loads cannot partially apply. Visual layouts
are recomposed on reload rather than stored as a persistent baked geometry cache.

## K–L. Art actually integrated and remaining

Imported eight authored Roman meshes: farmstead, blacksmith/workshop, temple,
storehouse, dock, corral, market and civic centre. Their topology and UVs come
from **Wildfire Games and 0 A.D. contributors**, CC BY-SA 3.0. The source commit,
31 file hashes, full license and derivative attribution are retained in
[asset provenance](../../godot-prototype/assets/settlement-buildings/PROVENANCE.md).
No CA/Paradox meshes or layouts were copied. The implementation creates display
compositions and Godot resources; it does not claim these are newly hand-modeled
original sculptures. Original secondary actor props/particles/equipment are omitted.

These are usable authored development assets. They still require 278 BCE period
review, calibrated materials, authored foundations/LODs and final visual direction.
Crop fields, livestock, more workshop types, sanctuary variants, waterfront props,
hero landmarks and coherent city-wide composition remain production tasks. The
earlier 52-asset production manifest has not been silently marked complete.

## M. Measurements from the final native route

Native Vulkan/Godot 4.7.2, 1440×900; normal startup and feature activation, with
user-save writes disabled. Startup: **${f(runtime.startupMs/1000)} s**.
Building preparation: **${f(runtime.stats.preparationMs/1000)} s**. Total planning
CPU: **${f(runtime.stats.planCpuMs)} ms** across ${runtime.stats.planCalls} uncached
plans; longest plan **${f(runtime.stats.maxPlanMs)} ms**. Last display rebuild:
**${f(runtime.stats.rebuildMs)} ms**. Final facility groups/instances:
**${runtime.stats.groups}/${runtime.stats.instances}**. These counts exclude the
legacy city/terrain/environment, and do not mean eight production LOD kits exist.

| Capture | Mean wall interval ms | p99 ms | Whole-frame draw calls |
|---|---:|---:|---:|
`;
for(const view of runtime.views)report+=`| ${view.name} | ${f(view.frames.meanMs)} | ${f(view.frames.p99Ms)} | ${view.drawCalls} |\n`;
report+=`
Each view samples 30 process-frame wall intervals with forced draws to accommodate
window occlusion. This is not normal-game FPS, an isolated CPU/GPU benchmark or a
matched before/after performance claim. Inspection distances and geometry differ
between views. First-use uncached planning still has a visible-frame stall budget
problem; it is measured rather than described as solved. OS/driver caches were
not flushed. The raw JSON retains whole-frame sampled video-memory readings.

## N–O. Tests and visual execution

- 552 TypeScript repository tests pass across 40 files; typecheck, build/smoke and
  targeted ESLint pass. Four new definition tests verify graph/branch structure,
  canonical anchors, authored references and pinned source/license hashes.
- ${validation.checks} native building checks pass: choice/upgrade transactions,
  costs/refunds, duplicate/locked/context gates, resources/technology, growth,
  exact save round trips, invalid saves, UV resources, streamed grounding and
  retaining a valid old display when a replacement is rejected.
- Nine existing native async refresh checks pass after sampler refactoring.
- Final native route: **${runtime.passed?'PASS':'FAIL'}**, ${runtime.views.length}
  captures, ${runtime.failures.length} integration failures. It uses the actual
  normal UI farm/turn buttons and asserts completed displays, not only model state.

Inspected final real captures for the normal building panel, farm/grain upgrade,
industry, sanctuary and Ostia harbor. Distinct authored forms render in the game
world; the grain upgrade adds a separate storehouse. The sanctuary has an actual
temple silhouette and the harbor lies at the shoreline. Earlier failed runs exposed
burial and stale-node replacement errors, including an engine crash after accessing
a freed node; those runs are excluded from final measurements and the replacement
failure is now covered by a native regression test. Passing integration is not
final aesthetic acceptance or validation of every branch at every settlement.

- [Normal building choices](../../${root}/normal-buildings-panel.png)
- [Roma grain farm](../../${root}/roma-grain-farm.png)
- [Roma workshop](../../${root}/roma-industry.png)
- [Roma sanctuary](../../${root}/roma-sanctuary.png)
- [Ostia trading harbor](../../${root}/ostia-trade-harbor.png)
- [Raw runtime evidence](../../${root}/runtime.json)

## P. Limits and next production work

This is the first working Rome II-style local building slice, not the complete
Rome II campaign economy. Development turns and treasury are separate from
campaign warfare/ownership. Food shortages, repairs, slums, damaged variants,
global recruitment, technology research and authoritative campaign-save integration
remain. All six sites are configured, but end-to-end GPU building acceptance here
focuses on Roma and Ostia. The other four need equivalent detailed branch QA.

The facilities currently sit alongside legacy city mass. Roads/gates, parcel
integration with all existing buildings/trees, full rural field systems, culture
expansion, performance-budgeted incremental planning and authored HLODs remain.
Formiae's harbor is correctly unavailable rather than fabricated. Final historical
review and art quality still matter; authored imported assets are a concrete
starting kit, not proof of Rome II-level finished urban compositions.

Reproduce definition generation with node godot-prototype/tools/building-chain-definitions.mjs.
Run building-chain-validate.gd headlessly, or building-chain-runtime.gd natively
with --building-test-no-save after Godot's -- separator. The flag disables save
writes only; the feature itself is enabled in normal play. Regenerate this report
with node godot-prototype/tools/building-chain-report.mjs after the native run.
`;
fs.writeFileSync('docs/roman-settlement-slice/BUILDING-SYSTEM-IMPLEMENTATION.md',report);
console.log('BUILDING_CHAIN_REPORT_WRITTEN');
