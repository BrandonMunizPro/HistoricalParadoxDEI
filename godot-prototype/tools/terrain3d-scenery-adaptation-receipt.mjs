import fs from 'node:fs';
import path from 'node:path';
import crypto from 'node:crypto';
const root='godot-prototype/evidence/terrain3d/continuous-scenery-adaptation-v1/',output=root+'receipt.json';
const priorPath='godot-prototype/evidence/terrain3d/continuous-prepared-trees-v1/receipt.json';
function fingerprint(p,encoding='raw'){
 const b=fs.readFileSync(p);return {sha256:crypto.createHash('sha256').update(encoding==='utf8-lf'?b.toString('utf8').replace(/\r\n/g,'\n'):b).digest('hex'),encoding};
}
function verify(r){
 for(const group of ['inputs','evidence'])for(const [p,b] of Object.entries(r[group]))if(fingerprint(p,b.encoding).sha256!==b.sha256)throw Error('Scenery alignment '+group+' changed: '+p);
 console.log('SCENERY_ADAPTATION_RECEIPT_VERIFIED',Object.keys(r.inputs).length,'inputs',Object.keys(r.evidence).length,'evidence');
}
if(process.argv.includes('--verify')){verify(JSON.parse(fs.readFileSync(output)));process.exit(0);}
if(fs.existsSync(output))throw Error('Retain completed receipt; use a new revision');
const reports=process.argv.slice(2);if(reports.length!==4)throw Error('Pass before-motion, final-motion, exact-GPU and live-route validation.json paths');
const parsed=reports.map(p=>JSON.parse(fs.readFileSync(p)));
if(parsed.some(r=>!r.passed||r.failures.length))throw Error('Every validation must pass');
const after=parsed[1].details;
if(after.nativeFrames!==240||after.bareBaseFrames!==0||after.minimumVisibleAlignedInstances<=0||after.partialVisibleViolations!==0||after.sceneryAdaptation.maxSamplesPerTick>128||after.sceneryAdaptation.completedNodes===0||after.sceneryAdaptation.sourceSnapshots===0||after.sceneryAdaptation.rendererReads!==0)throw Error('Complete bounded source-upload native alignment not proved');
if(!parsed[3].details.liveSimulation)throw Error('Live cross-region regression required');
const prior=JSON.parse(fs.readFileSync(priorPath)),inputs={},evidence={};
const allowed=new Set(['godot-prototype/campaign_continuous_terrain.gd','godot-prototype/campaign_continuous_trees.gd','godot-prototype/tools/campaign-continuous-motion-validate.gd','godot-prototype/assets/terrain3d/campaign-trees-v1/manifest.json']);
let unchanged=0;
for(const [p,b] of Object.entries(prior.inputs)){
 const current=fingerprint(p,b.encoding);
 if(current.sha256!==b.sha256&&!allowed.has(p))throw Error('Unexpected previous input change: '+p);
 if(current.sha256===b.sha256)unchanged++;
 inputs[p]=current;
}
for(const p of ['campaign_continuous_scenery.gd','tools/campaign-scenery-adaptation-validate.gd','tools/terrain3d-scenery-adaptation-receipt.mjs'])inputs['godot-prototype/'+p]=fingerprint('godot-prototype/'+p,'utf8-lf');
inputs[priorPath]=fingerprint(priorPath);
for(const p of reports){
 evidence[p]=fingerprint(p);
 for(const name of fs.readdirSync(path.dirname(p)))if(name.endsWith('.png')){const file=path.join(path.dirname(p),name).replaceAll('\\','/');evidence[file]=fingerprint(file);}
}
const receipt={schemaVersion:1,status:'verified_private_bounded_native_scenery_alignment',regionCutover:false,priorPreparedInputsUnchanged:unchanged,permittedChangedPaths:[...allowed],inputs,evidence,checks:parsed.map(r=>r.checks),before:parsed[0].details,after,scope:'Original private scenery generation/cache/placements preserved behind a campaign decorator. New nodes hidden until complete native-Y/material/bounds publication; 128 sample hard limit and 2ms cooperative target; pending mutation revisions, retirement and close cancellation. One native-tree wake per completed cell. Exact GPU-buffer source equivalence and live motion/core route proof. Not a whole-map frame budget or campaign region activation.',remaining:['Scenery source generation/GPU upload costs and remaining full native model creation spikes','Cold terrain/manifest/detail initialization','Shared fine ownership, native gameplay contacts and final publication gates']};
fs.mkdirSync(root,{recursive:true});fs.writeFileSync(output,JSON.stringify(receipt,null,2)+'\n');verify(receipt);
