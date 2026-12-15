import fs from 'node:fs';
import path from 'node:path';
import crypto from 'node:crypto';

const base='godot-prototype/',out=base+'evidence/terrain3d/continuous-coverage-v1/receipt.json';
const textFile=p=>/\.(gd|gdshader|gdshaderinc|json|mjs|ps1|cmd|tscn|tres|godot|cfg|gdextension)$/.test(p);
function fingerprint(p,encoding=textFile(p)?'utf8-lf':'raw'){
 const bytes=fs.readFileSync(p);return {sha256:crypto.createHash('sha256').update(encoding==='utf8-lf'?bytes.toString('utf8').replace(/\r\n/g,'\n'):bytes).digest('hex'),encoding};
}
function verify(receipt){
 for(const [p,binding] of Object.entries(receipt.inputs))if(fingerprint(p,binding.encoding).sha256!==binding.sha256)throw Error('Coverage input changed: '+p);
 for(const [p,binding] of Object.entries(receipt.evidence))if(fingerprint(p,binding.encoding).sha256!==binding.sha256)throw Error('Coverage evidence changed: '+p);
 console.log('CONTINUOUS_COVERAGE_RECEIPT_VERIFIED',Object.keys(receipt.inputs).length,'inputs',Object.keys(receipt.evidence).length,'evidence');
}
if(process.argv.includes('--verify')){verify(JSON.parse(fs.readFileSync(out)));process.exit(0);}
if(fs.existsSync(out))throw Error('Retain completed coverage receipt; use a new revision');
const bootPath=process.argv[2];if(!bootPath)throw Error('Pass the exact successful full-boot validation.json path');
const reports=[base+'evidence/terrain3d/continuous-base/2026-12-14T16-35-58/validation.json',base+'evidence/terrain3d/continuous-campaign/2026-12-14T16-54-46/validation.json',bootPath];
const parsed=reports.map(p=>JSON.parse(fs.readFileSync(p)));
for(let i=0;i<parsed.length;i++)if(!parsed[i].passed||parsed[i].failures.length)throw Error('Validation did not pass: '+reports[i]);
const campaign=parsed[1].details;
if(!parsed[2].mapModeChecks||!parsed[2].nativeStartupRequired)throw Error('Full native-start and Settings-mode proof missing');
if(!campaign.liveSimulation||!campaign.controller.campaignCameraUnchanged||!campaign.controller.campaignPublicationUnchanged)throw Error('Live campaign/frame preservation proof missing');
if(new Set(campaign.controller.transitions.map(t=>t.area)).size!==23)throw Error('Not all 23 prepared landscapes were visited');
const inputs={},queue=[];
function enqueue(candidate){
 const absolute=path.resolve(candidate),relative=path.relative(process.cwd(),absolute).replaceAll('\\','/');
 if(relative.startsWith('../')||path.isAbsolute(relative)||inputs[relative]||!fs.existsSync(absolute)||!fs.statSync(absolute).isFile())return;
 inputs[relative]=fingerprint(relative);queue.push(relative);
}
function resource(value){
 if(typeof value!=='string')return;
 if(value.startsWith('res://'))enqueue(base+value.slice(6));
 else if(value.startsWith('data/'))enqueue(base+value);
}
function walk(value){
 if(typeof value==='string'){resource(value);return;}
 if(!value||typeof value!=='object')return;
 if(value.nativeDirectory&&value.nativeHashes)for(const name of Object.keys(value.nativeHashes))resource(value.nativeDirectory+'/'+name);
 if(value.dataDirectory&&value.nativeRegionHashes)for(const name of Object.keys(value.nativeRegionHashes))resource(value.dataDirectory+'/'+name);
 for(const [key,child] of Object.entries(value)){resource(key);walk(child);}
}
for(const p of ['project.godot','run.ps1','campaign_continuous_boot.tscn','campaign_continuous_base.gd','campaign_continuous_terrain.gd','campaign_continuous_catalog.gd','campaign_continuous_sources.gd','campaign_window_controls.gd','campaign_coast_cache_guard.gd','tools/campaign-continuous-validate.gd','tools/campaign-continuous-base-validate.gd','tools/campaign-continuous-boot-validate.gd','tools/terrain3d-continuous-base.mjs','tools/terrain3d-continuous-base-build.gd','tools/terrain3d-continuous-catalog.mjs','tools/terrain3d-continuous-coverage-receipt.mjs','data/terrain3d/continuous-base/v1/manifest.json','data/terrain3d/continuous-base/detail-catalog-v1.json','addons/terrain_3d/installation-manifest.json','addons/terrain_3d/terrain.gdextension'])enqueue(base+p);
enqueue('Open-Continuous-Campaign.cmd');
for(const revision of ['sicily-v2','taormina-v7','etna-v2','detail-v6'])enqueue(base+'data/terrain3d/sicily-native/'+revision+'/manifest.json');
for(let i=0;i<queue.length;i++){
 const p=queue[i];if(!textFile(p))continue;
 const content=fs.readFileSync(p,'utf8');
 if(p.endsWith('.json')){try{walk(JSON.parse(content.replace(/^\uFEFF/,'')));}catch(error){throw Error('Invalid bound JSON '+p+': '+error.message);}}
 else for(const match of content.matchAll(/["']((?:res:\/\/|data\/)[^"'\r\n]+)["']/g))resource(match[1]);
}
const evidence={};for(const p of reports)evidence[p]=fingerprint(p);
const receipt={schemaVersion:1,status:'verified_visual_coverage_stage',regionCutover:false,metresPerRenderUnit:1,preparedLandscapes:23,inputs,evidence,checks:parsed.map(r=>r.checks),scope:'Whole-map private visual substrate and geographic integration of prepared landscapes under the actual campaign camera/UI/model. This fingerprint snapshot is not a gameplay publication certificate.',remaining:['Shared fine regional ground/water ownership and continuous fine seams','Actual native picking and live building contacts on one certified authority','Interactive initialization/publication budgets','OS close delivery, minimization, reopen and default activation gates']};
fs.mkdirSync(path.dirname(out),{recursive:true});fs.writeFileSync(out,JSON.stringify(receipt,null,2)+'\n');verify(receipt);
