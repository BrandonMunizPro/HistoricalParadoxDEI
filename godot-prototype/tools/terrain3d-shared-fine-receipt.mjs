import fs from 'node:fs';
import path from 'node:path';
import crypto from 'node:crypto';
const output='godot-prototype/evidence/terrain3d/shared-fine-stream-v1/receipt.json';
const priorPath='godot-prototype/evidence/terrain3d/native-visual-owner-v1/receipt.json';
function fingerprint(p,encoding='raw') {
 const bytes=fs.readFileSync(p);
 return {sha256:crypto.createHash('sha256').update(encoding==='utf8-lf'?bytes.toString('utf8').replace(/\r\n/g,'\n'):bytes).digest('hex'),encoding};
}
function verify(receipt) {
 for(const group of ['inputs','evidence'])for(const [p,b] of Object.entries(receipt[group]))if(fingerprint(p,b.encoding).sha256!==b.sha256)throw Error('Shared fine '+group+' changed: '+p);
 console.log('SHARED_FINE_RECEIPT_VERIFIED',Object.keys(receipt.inputs).length,'inputs',Object.keys(receipt.evidence).length,'evidence');
}
if(process.argv.includes('--verify')){verify(JSON.parse(fs.readFileSync(output)));process.exit(0);}
if(fs.existsSync(output))throw Error('Retain completed receipt; use another revision');
const reports=process.argv.slice(2);
if(reports.length!==4)throw Error('Pass fine-stream, scenery-buffer, native-owner and actual-boot validation.json paths');
const parsed=reports.map(p=>JSON.parse(fs.readFileSync(p)));
if(parsed.some(r=>!r.passed||r.failures.length))throw Error('Every selected validation must pass');
const fine=parsed[0].details,orbit=parsed[2].details;
if(parsed[0].checks<58||fine.rendererSwitches!==0||fine.minimumVisibleInstances<=0||fine.raster.maximumSourceErrorMetres!==0||fine.stream.profile.maxResidentTiles>4||fine.stream.profile.publications<2||fine.finalStream.terrainId!==fine.stream.terrainId||fine.finalStream.activeSource===fine.stream.activeSource)throw Error('Complete bounded streaming, actual GPU ground and regional/detail source changes required');
if(parsed[1].checks<20036||orbit.angleBaseSwitches!==0||orbit.angleOriginalSwitches!==0||orbit.witnesses.length!==24||orbit.witnesses.some(w=>!w.native||w.legacyVisible||w.referenceCameraCurrent)||parsed[3].details.loading.releases[0].owner!=='native')throw Error('Buffer, native orbit and actual boot regressions required');
const prior=JSON.parse(fs.readFileSync(priorPath));const inputs={},evidence={};let unchanged=0;
const allowed=new Set(['godot-prototype/campaign_native_owner.gd','godot-prototype/campaign_continuous_scenery.gd','godot-prototype/tools/campaign-scenery-adaptation-validate.gd']);
for(const [p,b] of Object.entries(prior.inputs)){
 const current=fingerprint(p,b.encoding);
 if(current.sha256!==b.sha256&&!allowed.has(p))throw Error('Unexpected previous source change: '+p);
 if(current.sha256===b.sha256)unchanged++;
 inputs[p]=current;
}
for(const p of ['campaign_fine_stream.gd','campaign_fine_view.gd','campaign_fine_trees.gd','tools/campaign-fine-stream-validate.gd','tools/terrain3d-shared-fine-receipt.mjs'])inputs['godot-prototype/'+p]=fingerprint('godot-prototype/'+p,'utf8-lf');
inputs[priorPath]=fingerprint(priorPath);
for(const p of reports){
 const log=path.join(path.dirname(p),'gpu.txt').replaceAll('\\','/');
 if(/^(?:SCRIPT ERROR:|ERROR:|CrashHandlerException:)/m.test(fs.readFileSync(log,'utf8')))throw Error('Rendering/script errors in '+log);
 for(const name of fs.readdirSync(path.dirname(p)))if(name==='validation.json'||name==='gpu.txt'||name.endsWith('.png')){
  const file=path.join(path.dirname(p),name).replaceAll('\\','/');evidence[file]=fingerprint(file);
 }
}
const receipt={schemaVersion:1,status:'verified_private_bounded_shared_fine_terrain',regionCutover:false,priorInputsUnchanged:unchanged,permittedChangedPaths:[...allowed],inputs,evidence,checks:parsed.map(r=>r.checks),fine,scenery:parsed[1],orbit:parsed[2].details,actualBoot:parsed[3].details,scope:'One persistent host-owned fine Terrain3D node with a 2 by 2 source-native region window; exact source raster/control preservation and retained visible scenery realignment. Same camera/fine node across Strait to Sicily; regional render resources rebuilt safely on the same node. Coarse/scenery regional scene replacement remains. No whole-map RAM, seamless boundary, gameplay-contact or public region activation claim.',remaining:['Unify coarse terrain and scenery ownership across regional source changes','Measure and close fine/coarse and adjacent region height/coast/water seams','Reduce measured native map publication stalls and regional cold loading','Certify native picking, functional building placement/contact and remaining campaign gates']};
fs.mkdirSync(path.dirname(output),{recursive:true});fs.writeFileSync(output,JSON.stringify(receipt,null,2)+'\n');verify(receipt);
