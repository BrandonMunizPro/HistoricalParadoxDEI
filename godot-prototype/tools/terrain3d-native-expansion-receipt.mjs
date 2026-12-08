import fs from 'node:fs';
import crypto from 'node:crypto';
import {execFileSync} from 'node:child_process';
const base='godot-prototype/',out=base+'evidence/terrain3d/native-expansion/';
if(fs.existsSync(out+'implementation-receipt.json'))throw Error('Retain completed receipt');
const sha=b=>crypto.createHash('sha256').update(b).digest('hex'),read=p=>JSON.parse(fs.readFileSync(p)),local=p=>p.replace(/^res:\/\//,base),inputs={};
function bind(p,encoding=/\.(gd|gdshader|gdshaderinc|mjs|json|tres|cmd)$/.test(p)?'utf8-lf':'raw'){
 const b=fs.readFileSync(p);inputs[p]={sha256:sha(encoding==='utf8-lf'?b.toString('utf8').replace(/\r\n/g,'\n'):b),encoding,bytes:b.length};return inputs[p].sha256;
}
for(const p of ['data/terrain3d/sicily-native/detail-v6/manifest.json','data/terrain3d/native-regions/italy-central-presentation-v3/manifest.json']){
 const manifest=read(base+p);bind(base+p);
 for(const [source,binding] of Object.entries(manifest.sources))if(bind(local(source),binding.encoding)!==binding.sha256)throw Error('Runtime binding changed: '+source);
}
const nativeManifests=['sicily-native/sicily-v2','sicily-native/taormina-v7','sicily-native/etna-v2','native-regions/italy_central-v1','native-regions/italy_south-v1','native-regions/ostia-native-coast-v2'];
for(const name of nativeManifests){
 const p=base+'data/terrain3d/'+name+'/manifest.json',m=read(p);bind(p);
 for(const [f,h] of Object.entries(m.nativeHashes))if(bind(local(m.nativeDirectory+'/'+f),'raw')!==h)throw Error('Native geometry changed: '+f);
 for(const [f,h] of Object.entries(m.sources))if(bind(local(f),'raw')!==h)throw Error('Native source changed: '+f);
}
const cityPath=base+'data/terrain3d/native-regions/italy-central-details-v2/manifest.json',city=read(cityPath);bind(cityPath);
for(const [p,h] of Object.entries(city.sources))if(bind(local(p),'raw')!==h)throw Error('City native source changed: '+p);
for(const patch of city.patches)for(const [p,h] of Object.entries(patch.nativeHashes))if(bind(local(patch.nativeDirectory+'/'+p),'raw')!==h)throw Error('City native bytes changed: '+p);
for(const p of ['Open-Italy-Terrain3D.cmd','Open-Italy-Terrain3D-Fullscreen.cmd',base+'native_region.tscn',base+'ui/campaign_ui.gd',...['native-region-expansion-review.gd','terrain-world-window-validate.gd','terrain3d-build-native-workarea.gd','terrain3d-build-native-italy-details.gd','terrain3d-build-native-ostia.gd','terrain3d-native-region-manifest.mjs','terrain3d-native-expansion-receipt.mjs','terrain3d-sicily-detail-manifest.mjs'].map(p=>base+'tools/'+p)])bind(p);
const review=read(out+'review-3/validation.json'),italy=read(out+'italy-window.json'),sicily=read(out+'sicily-window.json');
if(review.failures.length||review.checks!==1034||review.sicilyTrees.instances!==216||review.sicilyTrees.maximumRootErrorMetres>.02||!italy.passed||!sicily.passed||italy.checks!==26||sicily.checks!==26)throw Error('Required final native checks did not pass');
const logs=['native-expansion-review-3','native-italy-window','native-sicily-window-trees','italy-native-city-cold-v2','italy-south-native-cold','ostia-native-fine-cold-v2'];
fs.mkdirSync(out+'logs',{recursive:true});
for(const name of logs){const p='.runtime/terrain3d/'+name+'.log',text=fs.readFileSync(p,'utf8');if(/SCRIPT ERROR|SHADER ERROR|^ERROR:/m.test(text))throw Error('Final log error: '+p);fs.copyFileSync(p,out+'logs/'+name+'.log');}
const git=(...args)=>execFileSync('git',args),tag='water-sicily-original-2026-12-07',commit=git('rev-parse',tag+'^{}').toString().trim();
if(commit!=='3cc6bb983c9949001a744ed1fb61aa598ffeacd3')throw Error('Original water bookmark changed');
const previous=read(base+'evidence/terrain3d/sicily-native/details-v1/implementation-receipt.json'),water={};
for(const p of Object.keys(previous.waterBookmark.unchangedFiles)){const expected=sha(git('show',tag+':'+p));if(sha(fs.readFileSync(p))!==expected)throw Error('Original water changed: '+p);water[p]=expected;}
const walk=p=>fs.readdirSync(p,{withFileTypes:true}).flatMap(e=>e.isDirectory()?walk(p+e.name+'/'):[p+e.name]);
const evidence={};for(const p of walk(out))evidence[p]={sha256:sha(fs.readFileSync(p)),bytes:fs.statSync(p).size};
fs.writeFileSync(out+'implementation-receipt.json',JSON.stringify({status:'native_tree_upgrade_and_first_italian_workarea_verified',regionCutovers:[],verification:{gpuChecks:review.checks,italyWindowChecks:italy.checks,sicilyWindowChecks:sicily.checks,treeInstances:216,maximumTreeRootErrorMetres:review.sicilyTrees.maximumRootErrorMetres,cities:review.cities,finalScriptShaderRendererErrors:0},waterBookmark:{tag,commit,unchangedFiles:water},inputs,evidence,remaining:'Southern Italian parent is verified data only. Complete its detailed coast/presentation, northern/Adriatic Italy, Greece, Anatolia and remaining original inventory in authorized order. Fine coasts, banks/harbors and gameplay parity remain before any regional cutover.'},null,2)+'\n');
console.log('NATIVE_EXPANSION_RECEIPT',Object.keys(inputs).length,'inputs',Object.keys(water).length,'unchanged original water files');
