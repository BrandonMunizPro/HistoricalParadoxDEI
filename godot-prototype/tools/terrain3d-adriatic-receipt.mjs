import fs from 'node:fs';
import crypto from 'node:crypto';
import {execFileSync} from 'node:child_process';
const base='godot-prototype/',out=base+'evidence/terrain3d/native-adriatic/';
if(fs.existsSync(out+'implementation-receipt.json'))throw Error('Retain completed receipts');
const sha=b=>crypto.createHash('sha256').update(b).digest('hex'),read=p=>JSON.parse(fs.readFileSync(p)),local=p=>p.replace(/^res:\/\//,base),inputs={};
function bind(p,encoding=/\.(gd|gdshader|gdshaderinc|mjs|json|tres|cmd)$/.test(p)?'utf8-lf':'raw'){
 const b=fs.readFileSync(p);inputs[p]={sha256:sha(encoding==='utf8-lf'?b.toString('utf8').replace(/\r\n/g,'\n'):b),encoding,bytes:b.length};return inputs[p].sha256;
}
for(const name of ['sicily-native/detail-v6','native-regions/italy-central-presentation-v4','native-regions/italy-south-presentation-v4','native-regions/italy-north-presentation-v2','native-regions/italy-adriatic-presentation-v1']){
 const p=base+'data/terrain3d/'+name+'/manifest.json',m=read(p);bind(p);
 for(const [source,binding] of Object.entries(m.sources))if(bind(local(source),binding.encoding)!==binding.sha256)throw Error('Runtime source changed: '+source);
}
for(const name of ['italy_adriatic-v1','italy-adriatic-parent-v2','adriatic-conero-v1','greece_west-v1']){
 const p=base+'data/terrain3d/native-regions/'+name+'/manifest.json',m=read(p);bind(p);
 for(const [f,h] of Object.entries(m.nativeHashes))if(bind(local(m.nativeDirectory+'/'+f),'raw')!==h)throw Error('Native geometry changed: '+f);
 for(const [f,h] of Object.entries(m.sources))if(bind(local(f),'raw')!==h)throw Error('Native source changed: '+f);
}
for(const p of ['Open-Adriatic-Terrain3D.cmd','Open-Adriatic-Terrain3D-Fullscreen.cmd',base+'native_adriatic.tscn',base+'ui/campaign_ui.gd',...['terrain3d-adriatic-parent.gd','terrain3d-adriatic-parent.mjs','terrain3d-adriatic-manifest.mjs','terrain3d-adriatic-receipt.mjs','native-adriatic-review.gd','native-adriatic-source-check.gd','terrain-world-window-validate.gd','terrain3d-build-native-workarea.gd'].map(p=>base+'tools/'+p)])bind(p);
const review=read(out+'review-1/validation.json'),window=read(out+'adriatic-window.json'),north=read(out+'north-window-regression.json'),source=read(out+'source-validation.json'),greek=read(base+'data/terrain3d/native-regions/greece_west-v1/manifest.json');
if(!review.passed||review.checks<200||review.closedCoast.samples!==4735||review.closedCoast.mismatches||review.lakes.lakes!==4||review.lakes.maximumLevelErrorMetres!==0||review.lakes.exposedBedSamples!==0||review.sceneryContacts.maximumErrorMetres>.03||review.terrainGuard.maximumParentDifferenceMetres>.002||!window.passed||!north.passed||window.checks!==26||north.checks!==26||!source.passed||source.originalReliefSamples<3000||source.maximumReliefErrorMetres>.003||source.originalWaterTriangles!==68||greek.importChecks!==4356||greek.maximumImportErrorMetres>.002||greek.regionCutover!==false)throw Error('Adriatic release verification did not pass');
fs.mkdirSync(out+'logs',{recursive:true});
for(const name of ['adriatic-parent-cold','adriatic-source-check','adriatic-window','adriatic-north-window-regression','greece-west-parent-cold']){
 const p='.runtime/terrain3d/'+name+'.log',text=fs.readFileSync(p,'utf8');if(/SCRIPT ERROR|SHADER ERROR|^ERROR:/m.test(text))throw Error('Final log error: '+p);fs.copyFileSync(p,out+'logs/'+name+'.log');
}
if(/SCRIPT ERROR|SHADER ERROR|^ERROR:/m.test(fs.readFileSync(out+'review-1/gpu.log','utf8')))throw Error('GPU error');
const git=(...args)=>execFileSync('git',args),tag='water-sicily-original-2026-12-07',commit=git('rev-parse',tag+'^{}').toString().trim();if(commit!=='3cc6bb983c9949001a744ed1fb61aa598ffeacd3')throw Error('Original water bookmark changed');
const previous=read(base+'evidence/terrain3d/native-north/implementation-receipt.json'),water={};for(const p of Object.keys(previous.waterBookmark.unchangedFiles)){const expected=sha(git('show',tag+':'+p));if(sha(fs.readFileSync(p))!==expected)throw Error('Original water changed: '+p);water[p]=expected;}
const walk=p=>fs.readdirSync(p,{withFileTypes:true}).flatMap(e=>e.isDirectory()?walk(p+e.name+'/'):[p+e.name]);const evidence={};for(const p of walk(out))evidence[p]={sha256:sha(fs.readFileSync(p)),bytes:fs.statSync(p).size};
fs.writeFileSync(out+'implementation-receipt.json',JSON.stringify({status:'native_adriatic_window_conero_coast_and_original_details_verified',regionCutovers:[],verification:{gpuChecks:review.checks,closedCoast:review.closedCoast,lakes:review.lakes,sceneryContacts:review.sceneryContacts,terrainGuard:review.terrainGuard,originalSourceCheck:source,adriaticWindowChecks:26,northWindowRegressionChecks:26,finalNativeErrors:0},nextAreaPreparation:{id:'greece_west',status:'data_only_cold_verified',importChecks:greek.importChecks,maximumImportErrorMetres:greek.maximumImportErrorMetres,viewerImplemented:false,regionCutover:false},waterBookmark:{tag,commit,unchangedFiles:water},inputs,evidence,remaining:'Next: original western-Greek fine coast around Patrae, original-detail viewer and GPU comparison, then Aegean Greece and Anatolia. Remaining fine shores, lake/river bank contacts, building-session/gameplay parity and zoom-edge coverage remain campaign cutover gates.'},null,2)+'\n');
console.log('ADRIATIC_NATIVE_RECEIPT',Object.keys(inputs).length,'inputs',Object.keys(water).length,'unchanged original water files');
