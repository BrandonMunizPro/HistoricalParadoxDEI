import fs from 'node:fs';
import path from 'node:path';
import crypto from 'node:crypto';
const root='godot-prototype/evidence/terrain3d/native-visual-owner-v1/',output=root+'receipt.json';
const priorPath='godot-prototype/evidence/terrain3d/continuous-scenery-adaptation-v1/receipt.json';
function fingerprint(p,encoding='raw'){
 const b=fs.readFileSync(p);return {sha256:crypto.createHash('sha256').update(encoding==='utf8-lf'?b.toString('utf8').replace(/\r\n/g,'\n'):b).digest('hex'),encoding};
}
function verify(r){
 for(const group of ['inputs','evidence'])for(const [p,b] of Object.entries(r[group]))if(fingerprint(p,b.encoding).sha256!==b.sha256)throw Error('Native owner '+group+' changed: '+p);
 console.log('NATIVE_OWNER_RECEIPT_VERIFIED',Object.keys(r.inputs).length,'inputs',Object.keys(r.evidence).length,'evidence');
}
if(process.argv.includes('--verify')){verify(JSON.parse(fs.readFileSync(output)));process.exit(0);}
if(fs.existsSync(output))throw Error('Retain completed receipt; use another revision');
const reports=process.argv.slice(2);if(reports.length!==3)throw Error('Pass baseline orbit, final orbit/modes/travel and actual boot validation.json paths');
const parsed=reports.map(p=>JSON.parse(fs.readFileSync(p)));
if(parsed.some(r=>!r.passed||r.failures.length))throw Error('All selected reports must pass');
if(!parsed[0].details.baseline||parsed[0].details.angleBaseSwitches===0)throw Error('Original angle-switch reproduction required');
const after=parsed[1].details;
if(after.baseline||after.angleBaseSwitches!==0||after.angleOriginalSwitches!==0||after.witnesses.length!==24||after.witnesses.some(w=>!w.native||w.legacyVisible||w.referenceCameraCurrent))throw Error('Complete native orbit ownership proof required');
if(after.controller.visualOwner!=='native-only'||parsed[2].details.controller.visualOwner!=='native-only'||parsed[2].details.loading.releases[0].owner!=='native')throw Error('Actual native launch/readiness required');
const prior=JSON.parse(fs.readFileSync(priorPath)),inputs={},evidence={};
const allowed=new Set(['godot-prototype/campaign_continuous_boot.gd']);let unchanged=0;
for(const [p,b] of Object.entries(prior.inputs)){
 const current=fingerprint(p,b.encoding);
 if(current.sha256!==b.sha256&&!allowed.has(p))throw Error('Unexpected previous source change: '+p);
 if(current.sha256===b.sha256)unchanged++;
 inputs[p]=current;
}
for(const p of ['campaign_native_owner.gd','campaign_native_background.gd','campaign_native_features.gd','campaign_native_loading.gd','tools/campaign-native-owner-validate.gd','tools/campaign-native-owner-boot-validate.gd','tools/terrain3d-native-owner-receipt.mjs'])inputs['godot-prototype/'+p]=fingerprint('godot-prototype/'+p,'utf8-lf');
inputs[priorPath]=fingerprint(priorPath);
for(const p of reports){evidence[p]=fingerprint(p);for(const name of fs.readdirSync(path.dirname(p)))if(name.endsWith('.png')){const file=path.join(path.dirname(p),name).replaceAll('\\','/');evidence[file]=fingerprint(file);}}
const receipt={schemaVersion:1,status:'verified_native_visual_owner_without_legacy_renderer_fallback',regionCutover:false,priorInputsUnchanged:unchanged,permittedChangedPaths:[...allowed],inputs,evidence,checks:parsed.map(r=>r.checks),before:parsed[0].details,after,actualBoot:parsed[2].details,scope:'One native campaign scene viewport, persistent map camera and private visual authority. Original campaign is a non-rendering reference/UI/state service. Regional fine terrain plus tile-mask-excluded distant geography share the native world; no angle/menu/research/political/static-water legacy fallback. Plugin picking/decal utility viewports are retained. Actual boot waits for native readiness. No completed unified fine-tile streaming, gameplay-contact or public region activation claim.',remaining:['Replace focus-driven regional scene replacement with shared fine-tile/scenery streaming and prove boundaries/coasts/water continuity','Complete native picking, functional building contact/placement parity and gameplay/publication gates','Further performance, all-region and OS lifecycle coverage']};
fs.mkdirSync(root,{recursive:true});fs.writeFileSync(output,JSON.stringify(receipt,null,2)+'\n');verify(receipt);
