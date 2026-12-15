import fs from 'node:fs';
import path from 'node:path';
import crypto from 'node:crypto';
const root='godot-prototype/evidence/terrain3d/continuous-motion-v1/',output=root+'receipt.json';
const priorPath='godot-prototype/evidence/terrain3d/continuous-coverage-v1/receipt.json';
function fingerprint(p,encoding='raw'){
 const bytes=fs.readFileSync(p);return {sha256:crypto.createHash('sha256').update(encoding==='utf8-lf'?bytes.toString('utf8').replace(/\r\n/g,'\n'):bytes).digest('hex'),encoding};
}
function verify(r){
 for(const group of ['inputs','evidence'])for(const [p,b] of Object.entries(r[group]))if(fingerprint(p,b.encoding).sha256!==b.sha256)throw Error('Motion receipt '+group+' changed: '+p);
 console.log('CONTINUOUS_MOTION_RECEIPT_VERIFIED',Object.keys(r.inputs).length,'inputs',Object.keys(r.evidence).length,'evidence');
}
if(process.argv.includes('--verify')){verify(JSON.parse(fs.readFileSync(output)));process.exit(0);}
if(fs.existsSync(output))throw Error('Retain completed motion receipt; use another revision');
const reportPaths=process.argv.slice(2);if(reportPaths.length!==4)throw Error('Pass baseline, final motion, startup and route validation.json paths');
const reports=reportPaths.map(p=>JSON.parse(fs.readFileSync(p)));
if(reports.some(r=>!r.passed||r.failures.length))throw Error('Every selected validation must pass');
if(!reports[0].details.baseline||reports[0].details.bareBaseFrames===0)throw Error('Baseline did not reproduce the reported disappearance');
if(reports[1].details.bareBaseFrames!==0||reports[1].details.nativeFrames!==240)throw Error('Fixed movement presentation is incomplete');
if(!reports[2].mapModeChecks||!reports[2].nativeStartupRequired||!reports[3].details.liveSimulation)throw Error('Full startup/settings and live route proof required');
const prior=JSON.parse(fs.readFileSync(priorPath)),inputs={},evidence={};
const changed=new Set(['godot-prototype/campaign_continuous_terrain.gd','godot-prototype/tools/campaign-continuous-boot-validate.gd','godot-prototype/tools/campaign-continuous-validate.gd','docs/terrain3d/milestones.json']);
let unchanged=0;
for(const [p,b] of Object.entries(prior.inputs)){
 const current=fingerprint(p,b.encoding);
 if(current.sha256!==b.sha256&&!changed.has(p))throw Error('Unexpected change to a prior coverage input: '+p);
 if(current.sha256===b.sha256)unchanged++;
 inputs[p]=current;
}
const baselinePath='.runtime/terrain3d/campaign-continuous-motion-baseline.gd';
const original=prior.inputs['godot-prototype/campaign_continuous_terrain.gd'];
if(fingerprint(baselinePath,original.encoding).sha256!==original.sha256)throw Error('Baseline controller differs from sealed coverage-v1');
fs.mkdirSync(root,{recursive:true});
fs.copyFileSync(baselinePath,root+'baseline-controller.gd');inputs[root+'baseline-controller.gd']=fingerprint(root+'baseline-controller.gd','utf8-lf');
for(const p of ['campaign_continuous_render_lease.gd','campaign_continuous_trees.gd','tools/campaign-continuous-motion-validate.gd','tools/terrain3d-continuous-motion-receipt.mjs'])inputs['godot-prototype/'+p]=fingerprint('godot-prototype/'+p,'utf8-lf');
inputs[priorPath]=fingerprint(priorPath);
for(const p of reportPaths){
 evidence[p]=fingerprint(p);
 for(const name of fs.readdirSync(path.dirname(p)))if(name.endsWith('.png')){const capture=path.join(path.dirname(p),name).replaceAll('\\','/');evidence[capture]=fingerprint(capture);}
}
const receipt={schemaVersion:1,status:'verified_local_motion_and_render_budget_fix',regionCutover:false,priorCoverageInputsUnchanged:unchanged,permittedChangedPaths:[...changed],inputs,evidence,checks:reports.map(r=>r.checks),baseline:reports[0].details,finalMotion:reports[1].details,scope:'Live camera movement, retained vegetation/proxies, close native models, original render/scenery lease and restored UI/feature fallback. Original sealed regional code/data/art retained. Timings are short desktop measurements, not a global streaming budget guarantee.',remaining:['Cold region initialization and shared fine ownership','Native picking/live contacts and final feature/publication gates','Additional regional movement coverage and OS lifecycle gates']};
fs.writeFileSync(output,JSON.stringify(receipt,null,2)+'\n');verify(receipt);
