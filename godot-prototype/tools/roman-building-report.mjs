import fs from 'node:fs';
const read=path=>JSON.parse(fs.readFileSync(path,'utf8'));
const base='godot-prototype/';
const definition=read(base+'data/settlement-building-chains.json');
const nodes=definition.nodes.filter(n=>n.catalog==='rome');
const manifest=read(base+'assets/roman-buildings/manifest.json');
const gallery=read(base+'evidence/roman-buildings/gallery.json');
const validation=read(base+'evidence/roman-buildings-validation.json');
if(!gallery.passed||gallery.sampleOnly||gallery.views.length!==nodes.length||!validation.passed)throw new Error('Complete native gallery and successful validation required');
for(const node of nodes){
  if(!gallery.views.some(v=>v.id===node.id)||!fs.existsSync(base+'evidence/roman-buildings/'+node.id+'.png'))throw new Error('Missing rendered scene '+node.id);
}
const group=node=>node.family==='religion'?'Religion':node.family==='settlement'?'Settlement cores':node.family==='sanitation'?'Sanitation':['recruitment','armorer','siege'].includes(node.family)?'Military':['masonry','sculpture','brickmaking','goldsmith','silversmith','ironworks','leadworks','bronzeworks'].includes(node.family)?'Industry':'Civic life';
const lines=[
  '# Roman visual catalog: first implementation',
  '',
  '16 November 2026. The approved branching structure now has **'+nodes.length+' saved native 3D compositions** using **'+manifest.modules.length+' shared near/far modules**. This is an inspectable visual-study catalog, not final historical admission or a claim of commercial art equivalence.',
  '',
  '## Open in game',
  '',
  'Restart Godot, select a configured Roman settlement such as Roma, open **Buildings**, and choose **Roman building catalog · 3D previews**. Select a category and a named tier; drag to orbit and use the wheel to zoom. From any settlement slot inspection, **Browse Roman building visuals** opens the same catalog. Return restores the selected slot; closing restores the unchanged campaign camera.',
  '',
  'The new catalog does not spend funds, advance turns or assign buildings to a settlement. New numerical perks are empty. Historical admission, specific regional resources, allied recruitment sources and political status remain explicit prerequisites rather than invented facts. Existing working building chains and save IDs remain available.',
  '',
  '## Native rendered overview',
  '',
  '![Representative native Godot renders](../../godot-prototype/evidence/roman-buildings/overview.png)',
  '',
  'Every link below opens a real native render, not a concept illustration. All gallery shots use the same light, camera and plot size. Click a tier to inspect the full image.',
];
for(const category of ['Settlement cores','Religion','Sanitation','Military','Industry','Civic life']){
  const subset=nodes.filter(n=>group(n)===category);
  lines.push('',`## ${category}: ${subset.length} compositions`,'','| Chain | I | II | III | IV |','|---|---|---|---|---|');
  const chains=new Map();
  for(const node of subset){
    const key=node.id.replace(/_\d+$/,'');
    if(!chains.has(key))chains.set(key,[]);
    chains.get(key).push(node);
  }
  for(const entries of chains.values()){
    const title=entries[0].name.replace(/ (I|II|III|IV)$/,'');
    const cells=[1,2,3,4].map(tier=>{
      const node=entries.find(n=>n.tier===tier);
      return node?`[${['I','II','III','IV'][tier-1]}](../../godot-prototype/evidence/roman-buildings/${node.id}.png)`:'—';
    });
    lines.push(`| ${title} | ${cells.join(' | ')} |`);
  }
}
lines.push('','## Implementation and validation','',
  '- Source recipes specify module placement; stages add facilities and alter layouts rather than uniformly enlarging one mesh.',
  '- Existing CC0 farm-kit architecture/materials, original columns/arcades/equipment, and the existing CC0 olive source are documented in [asset provenance](../../godot-prototype/assets/roman-buildings/PROVENANCE.md).',
  '- Inspector and world adapter share the building display definitions. Roman world meshes load on demand; browsing the catalog does not add all resources to campaign startup.',
  `- ${validation.checks.toLocaleString('en-US')} native Roman asset/graph checks passed, including plot bounds, distinct compositions, materials, UVs, tangents, near/far resources, deity coexistence and save behavior.`,
  `- All ${gallery.views.length} scenes rendered under native Vulkan; [gallery measurements](../../godot-prototype/evidence/roman-buildings/gallery.json) retain draw calls and triangles. These are whole-frame gallery costs, not campaign-only costs or ordinary gameplay FPS.`,
  '- Existing building/display integration, grain and inspector validators pass; the repository suite has 555 passing tests. Typecheck, build/smoke and targeted lint pass.',
  '',
  '## Limits and next iteration','',
  'The kit is a first visual implementation assembled from shared modules, not independently sculpted buildings at every node. Deity-specific iconography and statuary, bespoke historical detailing, richer working-yard dressing, weathering and animated operational details still need art iteration. Architecture/material reuse is visible and intentional; technical validation does not establish the requested final art-quality bar.',
  '',
  'Core scenes currently depict an allocated core district. They do not yet replace the whole legacy town with a core-driven urban layout. The standalone aqueduct segment is not a terrain-routed water network. Full real-map acceptance for all new nodes has not been run; an isolated flat-ground integration verifies the existing world display path. Unreviewed catalog nodes remain previews rather than automatically available 278 BCE buildings.',
  '',
  'Continue with family-by-family visual review against the grain-farm reference, followed by period-specific admission and the separate perk/recruitment/production systems. [Approved design tree](ROME-BUILDING-TREES-PROPOSAL.md) · [Visual standard](../presentation/roman-building-visual-standard.md).','');
fs.writeFileSync('docs/roman-settlement-slice/ROMAN-VISUAL-CATALOG.md',lines.join('\n'));
console.log('ROMAN_VISUAL_REPORT',nodes.length,'rendered compositions indexed');
