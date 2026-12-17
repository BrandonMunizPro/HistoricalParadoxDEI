import fs from 'node:fs';
import path from 'node:path';
import crypto from 'node:crypto';
const output='godot-prototype/evidence/terrain3d/retained-regions-v1/receipt.json';
const priorPath='godot-prototype/evidence/terrain3d/shared-fine-stream-v1/receipt.json';
function fingerprint(p,encoding='raw') {
 const bytes=fs.readFileSync(p);return {sha256:crypto.createHash('sha256').update(encoding==='utf8-lf'?bytes.toString('utf8').replace(/\r\n/g,'\n'):bytes).digest('hex'),encoding};
}
function verify(receipt) {
 for(const group of ['inputs','evidence'])for(const [p,b] of Object.entries(receipt[group]))if(fingerprint(p,b.encoding).sha256!==b.sha256)throw Error('Retained source '+group+' changed: '+p);
 console.log('RETAINED_REGION_RECEIPT_VERIFIED',Object.keys(receipt.inputs).length,'inputs',Object.keys(receipt.evidence).length,'evidence');
}
if(process.argv.includes('--verify')){verify(JSON.parse(fs.readFileSync(output)));process.exit(0);}
if(fs.existsSync(output))throw Error('Retain completed receipt; use another revision');
const reports=process.argv.slice(2);if(reports.length!==4)throw Error('Pass retained-region, scenery-buffer, native-owner and actual-launch validation.json paths');
const parsed=reports.map(p=>JSON.parse(fs.readFileSync(p)));
if(parsed.some(r=>!r.passed||r.failures.length))throw Error('All selected validations must pass');
const route=parsed[0].details,cache=route.controller.regionCache,orbit=parsed[2].details;
if(parsed[0].checks<147||cache.capacity!==2||cache.profile.peakEntries!==2||cache.profile.coldLoads!==3||cache.profile.reuses<2||cache.profile.evictions!==1||route.southCellsRetained<9||route.close.cacheEntries!==0||route.close.orphanMultiMeshes!==0||route.boundary.samples<1)throw Error('Retained identities, bounded cache, real perimeter and complete close proof required');
if(Object.values(cache.entries).some(e=>!e.active&&(!e.sourcePaused||e.producerBusy||e.ownerPending||e.pendingAlignments)))throw Error('Inactive sources must be drained');
if(parsed[1].checks<20037||parsed[2].checks<118||orbit.angleBaseSwitches!==0||orbit.angleOriginalSwitches!==0||orbit.witnesses.length!==24||orbit.witnesses.some(w=>!w.native||w.legacyVisible||w.referenceCameraCurrent)||parsed[3].checks<14||parsed[3].details.loading.releases[0].owner!=='native')throw Error('Scheduling, orbit/modes and actual native launch regressions required');
const prior=JSON.parse(fs.readFileSync(priorPath));const inputs={},evidence={};let unchanged=0;
const allowed=new Set(['godot-prototype/campaign_native_owner.gd','godot-prototype/campaign_fine_stream.gd','godot-prototype/campaign_continuous_scenery.gd','godot-prototype/tools/campaign-scenery-adaptation-validate.gd']);
for(const [p,b] of Object.entries(prior.inputs)){
 const current=fingerprint(p,b.encoding);
 if(current.sha256!==b.sha256&&!allowed.has(p))throw Error('Unexpected prior source change: '+p);
 if(current.sha256===b.sha256)unchanged++;
 inputs[p]=current;
}
for(const p of ['campaign_coarse_stream.gd','campaign_region_cache.gd','tools/campaign-retained-regions-validate.gd','tools/terrain3d-retained-regions-receipt.mjs'])inputs['godot-prototype/'+p]=fingerprint('godot-prototype/'+p,'utf8-lf');
inputs[priorPath]=fingerprint(priorPath);
for(const p of reports){
 const consolePath=path.join(path.dirname(p),'gpu-console.txt').replaceAll('\\','/');
 // Capture the entire process: resource/RID diagnostics can occur after the
 // Godot log file is closed. A passed JSON alone is insufficient.
 if(/SCRIPT ERROR|\bERROR:|CrashHandlerException|resources still in use|RIDs[^\n]*leaked|ObjectDB instances[^\n]*leaked/.test(fs.readFileSync(consolePath,'utf8')))throw Error('Engine, script or shutdown errors in '+consolePath);
 for(const name of fs.readdirSync(path.dirname(p)))if(name==='validation.json'||name==='gpu-console.txt'||name.endsWith('.png')){
  const file=path.join(path.dirname(p),name).replaceAll('\\','/');evidence[file]=fingerprint(file);
 }
}
const receipt={schemaVersion:1,status:'verified_private_shared_coarse_and_bounded_retained_scenery',regionCutover:false,priorInputsUnchanged:unchanged,permittedChangedPaths:[...allowed],inputs,evidence,checks:parsed.map(r=>r.checks),route,scenery:parsed[1],orbit,actualBoot:parsed[3].details,scope:'Persistent native camera/world, coarse and fine Terrain3D nodes; two-entry LRU cache of original regional scenery and immutable source raster/material state. Exact coarse images/uniforms, retained original cell identities, strategic revisit, inactive producer drain, eviction and complete reference/native shutdown. Native sources are still activated by geography; cold construction and GPU publication stalls remain. Measured boundary delta is an open blocker, not seam acceptance. No peak RAM or gameplay/public region activation claim.',remaining:['Correct measured fine ownership boundary/coarse height joins with consistent rendered and sampled geometry; preserve source coast/water contracts','Replace cold source-scene construction and reduce coarse/fine publication stalls','Extend coverage and prove adjacent regional coast/water continuity','Certify native picking, functional building placement/contact and remaining gameplay gates']};
fs.mkdirSync(path.dirname(output),{recursive:true});fs.writeFileSync(output,JSON.stringify(receipt,null,2)+'\n');verify(receipt);
