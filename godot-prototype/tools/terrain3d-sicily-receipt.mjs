import fs from 'node:fs';
import crypto from 'node:crypto';
import {execFileSync} from 'node:child_process';
const base='godot-prototype/',out=base+'evidence/terrain3d/sicily-native/release-v7/';
if(fs.existsSync(out+'implementation-receipt.json'))throw Error('Retain completed receipts');
const sha=b=>crypto.createHash('sha256').update(b).digest('hex');
const read=p=>JSON.parse(fs.readFileSync(p));
const walk=p=>fs.readdirSync(p,{withFileTypes:true}).flatMap(e=>e.isDirectory()?walk(p+e.name+'/'):[p+e.name]);
const local=p=>p.replace(/^res:\/\//,base);
const review=read(out+'validation.json'),window=read(out+'window-validation.json');
if(!review.passed||review.checks!==467||review.originalRingMismatches!==0||review.originalRingSamples!==12100||!window.passed||window.checks!==12)throw Error('Required actual native checks did not pass');
const tag='water-sicily-original-2026-12-07',git=(...a)=>execFileSync('git',a);
const target=git('rev-parse',tag+'^{}').toString().trim();
if(target!=='3cc6bb983c9949001a744ed1fb61aa598ffeacd3')throw Error('Original water bookmark changed');
const originalWater={};
for(const p of git('ls-tree','-r','--name-only',tag,'--',base+'ocean',base+'world_coast.gd',base+'coastal_focus.gd',base+'coastal_beach.gdshader',base+'coastal_surf.gdshader').toString().trim().split('\n')){
 const before=sha(git('show',tag+':'+p)),now=sha(fs.readFileSync(p));if(before!==now)throw Error('Original water changed: '+p);originalWater[p]=now;
}
const inputs={};
function bind(p){const b=fs.readFileSync(p);inputs[p]={sha256:sha(b),bytes:b.length};}
for(const p of walk(base+'data/terrain3d/sicily-native/'))bind(p);
for(const p of walk(base+'data/terrain3d/sicily-native/').filter(p=>p.endsWith('/manifest.json'))){const m=read(p);if(!m.nativeHashes)continue;for(const [name,h] of Object.entries(m.nativeHashes))if(sha(fs.readFileSync(local(m.nativeDirectory+'/'+name)))!==h)throw Error('Native bytes changed: '+p);for(const [name,h] of Object.entries(m.sources))if(sha(fs.readFileSync(local(name)))!==h)throw Error('Native source changed: '+name);}
for(const p of [
 'Open-Sicily-Terrain3D.cmd','.gitattributes',base+'sicily_native.tscn',base+'sicily_native_map.gd',base+'sicily_native_surface.gd',base+'terrain_coordinate_frame.gd',base+'terrain_surface_authority.gd',base+'coast_catalog.gd',base+'ui/campaign_ui.gd',base+'tools/sicily-native-review.gd',base+'tools/terrain-world-window-validate.gd',base+'tools/terrain3d-build-sicily-native.gd',base+'tools/terrain3d-import-sicily-coast.mjs',base+'tools/terrain3d-sicily-coast-mask.mjs',base+'tools/terrain3d-sicily-receipt.mjs',base+'assets/environment/arid-ground.png',base+'addons/terrain_3d/bin/libterrain.windows.debug.x86_64.dll',
 ...walk(base+'assets/terrain3d/').filter(p=>p.endsWith('.res'))])bind(p);
const textAssets={};
for(const p of [base+'demo/data/M_terrain.tres',base+'addons/terrain_3d/extras/shaders/M_ocean.tres',base+'addons/terrain_3d/extras/shaders/ocean_shader.gdshader',base+'assets/terrain3d/terrain-assets.tres'])textAssets[p]={sha256:sha(fs.readFileSync(p,'utf8').replace(/\r\n/g,'\n')),encoding:'UTF-8, LF-normalized; existing upstream text asset left unchanged'};
fs.mkdirSync(out+'logs',{recursive:true});
for(const name of ['sicily-fine-v7-cold','sicily-native-release-v7','sicily-native-window-release-v7','sicily-native-editor-final']){
 const source='.runtime/terrain3d/'+name+'.log',s=fs.readFileSync(source,'utf8');if(/SCRIPT ERROR|SHADER ERROR|^ERROR:/m.test(s))throw Error('Final log contains errors: '+source);fs.copyFileSync(source,out+'logs/'+name+'.log');
}
const evidence={};for(const p of walk(out))evidence[p]={sha256:sha(fs.readFileSync(p)),bytes:fs.statSync(p).size};
const receipt={status:'implemented_native_sicily_visual_review_candidate',regionCutovers:[],bookmark:{tag,commit:target,tagObject:git('rev-parse',tag).toString().trim(),originalWaterUnchanged:true,files:originalWater},verification:{gpuChecks:review.checks,originalRingSamples:review.originalRingSamples,originalRingMismatches:0,maximumSharedHeightErrorMetres:review.maximumSharedHeightErrorMetres,windowChecks:window.checks,editorExit:0,coldExit:0,gpuExit:0,windowExit:0,finalScriptShaderRendererErrors:0},inputs,textAssets,evidence,scope:'Actual native Sicily ground/ocean; fine Taormina/Naxos only, remaining Sicily coarser. Source coast rings preserved. Authored coast/undersea presentation, not measured 8 m relief/bathymetry. Nominal sea queries, no wave contact certification. Original campaign owns gameplay; actor/feature parity and regional cutover remain incomplete. Visual quality is for user review, not certified by technical checks.'};
fs.writeFileSync(out+'implementation-receipt.json',JSON.stringify(receipt,null,2)+'\n');console.log('SICILY_IMPLEMENTATION_RECEIPT',Object.keys(inputs).length,'inputs',Object.keys(originalWater).length,'unchanged water files',review.checks,'GPU checks');
