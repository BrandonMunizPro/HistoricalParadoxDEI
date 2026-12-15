import fs from 'node:fs';
import path from 'node:path';
import crypto from 'node:crypto';
const root='godot-prototype/evidence/terrain3d/continuous-prepared-trees-v1/',output=root+'receipt.json';
const priorPath='godot-prototype/evidence/terrain3d/continuous-motion-v1/receipt.json';
function fingerprint(p,encoding='raw'){
 const b=fs.readFileSync(p);return {sha256:crypto.createHash('sha256').update(encoding==='utf8-lf'?b.toString('utf8').replace(/\r\n/g,'\n'):b).digest('hex'),encoding};
}
function verify(r){
 for(const group of ['inputs','evidence'])for(const [p,b] of Object.entries(r[group]))if(fingerprint(p,b.encoding).sha256!==b.sha256)throw Error('Prepared-tree '+group+' changed: '+p);
 console.log('PREPARED_TREE_RECEIPT_VERIFIED',Object.keys(r.inputs).length,'inputs',Object.keys(r.evidence).length,'evidence');
}
if(process.argv.includes('--verify')){verify(JSON.parse(fs.readFileSync(output)));process.exit(0);}
if(fs.existsSync(output))throw Error('Retain completed receipt; use a new revision');
const reports=process.argv.slice(2);if(reports.length!==4)throw Error('Pass before-profile, final-motion, exact-source and live-route validation.json paths');
const parsed=reports.map(p=>JSON.parse(fs.readFileSync(p)));
if(parsed.some(r=>!r.passed||r.failures.length))throw Error('Every validation must pass');
if(parsed[1].details.nativeFrames!==240||parsed[1].details.bareBaseFrames!==0||parsed[1].details.loadProfile.trees.preparedLoads<1)throw Error('Final live prepared-tree presentation not proved');
if(!parsed[3].details.liveSimulation)throw Error('Live cross-region regression required');
const prior=JSON.parse(fs.readFileSync(priorPath)),inputs={},evidence={};
const allowed=new Set(['godot-prototype/campaign_continuous_terrain.gd','godot-prototype/campaign_continuous_trees.gd','godot-prototype/tools/campaign-continuous-motion-validate.gd']);
let unchanged=0;
for(const [p,b] of Object.entries(prior.inputs)){
 const current=fingerprint(p,b.encoding);
 if(current.sha256!==b.sha256&&!allowed.has(p))throw Error('Unexpected change to sealed previous input: '+p);
 if(current.sha256===b.sha256)unchanged++;
 inputs[p]=current;
}
for(const p of ['tools/continuous-south-load-profile.gd','tools/continuous-south-detail-profile.gd','tools/continuous-tree-profile.gd','tools/campaign-tree-prepare.gd','tools/campaign-tree-prepare-validate.gd','tools/terrain3d-prepared-trees-receipt.mjs','assets/terrain3d/campaign-trees-v1/20.res','assets/terrain3d/campaign-trees-v1/24.res','assets/terrain3d/campaign-trees-v1/manifest.json'])inputs['godot-prototype/'+p]=fingerprint('godot-prototype/'+p,p.endsWith('.res')?'raw':'utf8-lf');
inputs[priorPath]=fingerprint(priorPath);
for(const p of reports){
 evidence[p]=fingerprint(p);
 for(const name of fs.readdirSync(path.dirname(p)))if(name.endsWith('.png')){const file=path.join(path.dirname(p),name).replaceAll('\\','/');evidence[file]=fingerprint(file);}
}
const receipt={schemaVersion:1,status:'verified_private_prepared_original_tree_geometry',regionCutover:false,priorMotionInputsUnchanged:unchanged,permittedChangedPaths:[...allowed],inputs,evidence,checks:parsed.map(r=>r.checks),before:parsed[0].details,after:parsed[1].details,scope:'Prepare unchanged olive/pine full source geometry outside camera movement; start background resource loading at controller setup, own per-region mesh/material containers while sharing immutable geometry/textures. Source fallback preserved. Short desktop timing comparison, not a whole-map frame-budget guarantee.',remaining:['Cold regional terrain/hash/detail initialization','Scenery adaptation and remaining native GPU/frame spikes','Shared fine terrain ownership, gameplay contact/publication gates']};
fs.mkdirSync(root,{recursive:true});fs.writeFileSync(output,JSON.stringify(receipt,null,2)+'\n');verify(receipt);
