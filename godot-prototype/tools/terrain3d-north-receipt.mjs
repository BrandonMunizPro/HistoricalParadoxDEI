import fs from 'node:fs';
import crypto from 'node:crypto';
import {execFileSync} from 'node:child_process';
const base='godot-prototype/',out=base+'evidence/terrain3d/native-north/';
if(fs.existsSync(out+'implementation-receipt.json'))throw Error('Retain completed receipts');
const sha=b=>crypto.createHash('sha256').update(b).digest('hex'),read=p=>JSON.parse(fs.readFileSync(p)),local=p=>p.replace(/^res:\/\//,base),inputs={};
function bind(p,encoding=/\.(gd|gdshader|gdshaderinc|mjs|json|tres|cmd)$/.test(p)?'utf8-lf':'raw'){
 const b=fs.readFileSync(p);inputs[p]={sha256:sha(encoding==='utf8-lf'?b.toString('utf8').replace(/\r\n/g,'\n'):b),encoding,bytes:b.length};return inputs[p].sha256;
}
for(const name of ['sicily-native/detail-v6','native-regions/italy-central-presentation-v4','native-regions/italy-south-presentation-v4','native-regions/italy-north-presentation-v2']){
 const p=base+'data/terrain3d/'+name+'/manifest.json',m=read(p);bind(p);
 for(const [source,binding] of Object.entries(m.sources))if(bind(local(source),binding.encoding)!==binding.sha256)throw Error('Runtime source changed: '+source);
}
for(const name of ['native-regions/italy_north-v1','native-regions/italy-north-parent-v2','native-regions/italy-north-parent-v4','native-regions/liguria-v1','native-regions/italy_adriatic-v1','native-regions/adriatic-conero-v1']){
 const p=base+'data/terrain3d/'+name+'/manifest.json',m=read(p);bind(p);
 for(const [f,h] of Object.entries(m.nativeHashes))if(bind(local(m.nativeDirectory+'/'+f),'raw')!==h)throw Error('Native geometry changed: '+f);
 for(const [f,h] of Object.entries(m.sources))if(bind(local(f),'raw')!==h)throw Error('Native source changed: '+f);
}
for(const p of ['Open-Northern-Italy-Terrain3D.cmd','Open-Northern-Italy-Terrain3D-Fullscreen.cmd',base+'native_north.tscn',base+'ui/campaign_ui.gd',...['terrain3d-region-coast-source.mjs','terrain3d-region-coast-mask.mjs','terrain3d-build-region-coast.gd','terrain3d-build-sicily-native.gd','terrain3d-north-parent.gd','terrain3d-north-parent.mjs','terrain3d-north-manifest.mjs','terrain3d-north-receipt.mjs','native-north-review.gd','terrain-world-window-validate.gd'].map(p=>base+'tools/'+p)])bind(p);
const review=read(out+'review-3/validation.json'),window=read(out+'north-window.json'),south=read(out+'south-window-regression.json');
if(!review.passed||review.checks<400||review.closedCoast.samples!==7231||review.closedCoast.mismatches||review.lakes.lakes!==18||review.lakes.holeSamples!==1||review.lakes.maximumLevelErrorMetres!==0||review.lakes.exposedBedSamples!==0||review.sceneryContacts.maximumErrorMetres>.03||review.terrainGuard.maximumParentDifferenceMetres>.002||!window.passed||!south.passed||window.checks!==26||south.checks!==26)throw Error('Northern release verification did not pass');
fs.mkdirSync(out+'logs',{recursive:true});
for(const name of ['native-north-review-3','native-north-window','north-south-window-regression','north-parent-cold-v4','liguria-native-cold','adriatic-conero-native-cold']){
 const p='.runtime/terrain3d/'+name+'.log',text=fs.readFileSync(p,'utf8');if(/SCRIPT ERROR|SHADER ERROR|^ERROR:/m.test(text))throw Error('Final log error: '+p);fs.copyFileSync(p,out+'logs/'+name+'.log');
}
const git=(...args)=>execFileSync('git',args),tag='water-sicily-original-2026-12-07',commit=git('rev-parse',tag+'^{}').toString().trim();if(commit!=='3cc6bb983c9949001a744ed1fb61aa598ffeacd3')throw Error('Original water bookmark changed');
const previous=read(base+'evidence/terrain3d/native-south/implementation-receipt.json'),water={};for(const p of Object.keys(previous.waterBookmark.unchangedFiles)){const expected=sha(git('show',tag+':'+p));if(sha(fs.readFileSync(p))!==expected)throw Error('Original water changed: '+p);water[p]=expected;}
const walk=p=>fs.readdirSync(p,{withFileTypes:true}).flatMap(e=>e.isDirectory()?walk(p+e.name+'/'):[p+e.name]);const evidence={};for(const p of walk(out))evidence[p]={sha256:sha(fs.readFileSync(p)),bytes:fs.statSync(p).size};
fs.writeFileSync(out+'implementation-receipt.json',JSON.stringify({status:'native_northern_window_ligurian_coast_and_original_lakes_verified',regionCutovers:[],verification:{gpuChecks:review.checks,closedCoast:review.closedCoast,lakes:review.lakes,sceneryContacts:review.sceneryContacts,terrainGuard:review.terrainGuard,northWindowChecks:26,southWindowRegressionChecks:26,finalNativeErrors:0},waterBookmark:{tag,commit,unchangedFiles:water},inputs,evidence,remaining:'Adriatic Ancona/Conero fine coast and parent are verified data preparation only; original-detail viewer and GPU integration come next, then Greece and Anatolia. Northern remaining fine shores, lake/river bank contacts and gameplay parity remain cutover gates.'},null,2)+'\n');
console.log('NORTH_NATIVE_RECEIPT',Object.keys(inputs).length,'inputs',Object.keys(water).length,'unchanged original water files');
