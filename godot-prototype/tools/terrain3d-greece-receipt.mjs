import fs from 'node:fs';
import crypto from 'node:crypto';
import {execFileSync} from 'node:child_process';
const base='godot-prototype/',out=base+'evidence/terrain3d/native-greece/';
const receipt=out+'implementation-receipt-v2.json';
if(fs.existsSync(receipt))throw Error('Retain completed receipts');
const sha=b=>crypto.createHash('sha256').update(b).digest('hex'),read=p=>JSON.parse(fs.readFileSync(p)),local=p=>p.replace(/^res:\/\//,base),inputs={};
function bind(p,encoding=/\.(gd|gdshader|gdshaderinc|mjs|json|tres|cmd)$/.test(p)?'utf8-lf':'raw'){
 const b=fs.readFileSync(p);inputs[p]={sha256:sha(encoding==='utf8-lf'?b.toString('utf8').replace(/\r\n/g,'\n'):b),encoding,bytes:b.length};return inputs[p].sha256;
}
for(const name of ['sicily-native/detail-v6','native-regions/italy-central-presentation-v4','native-regions/italy-south-presentation-v4','native-regions/italy-north-presentation-v2','native-regions/italy-adriatic-presentation-v1','native-regions/greece-west-presentation-v2']){
 const p=base+'data/terrain3d/'+name+'/manifest.json',m=read(p);bind(p);
 for(const [source,binding] of Object.entries(m.sources))if(bind(local(source),binding.encoding)!==binding.sha256)throw Error('Runtime source changed: '+source);
}
for(const name of ['greece_west-v1','greece-west-parent-v2','patraic-gulf-v1','greece_east-v1']){
 const p=base+'data/terrain3d/native-regions/'+name+'/manifest.json',m=read(p);bind(p);
 for(const [f,h] of Object.entries(m.nativeHashes))if(bind(local(m.nativeDirectory+'/'+f),'raw')!==h)throw Error('Native geometry changed: '+f);
 for(const [f,h] of Object.entries(m.sources))if(bind(local(f),'raw')!==h)throw Error('Native source changed: '+f);
}
for(const p of ['Open-Western-Greece-Terrain3D.cmd','Open-Western-Greece-Terrain3D-Fullscreen.cmd',base+'native_greece.tscn',base+'ui/campaign_ui.gd',...['terrain3d-greece-parent.gd','terrain3d-greece-parent.mjs','terrain3d-greece-manifest.mjs','terrain3d-greece-receipt.mjs','native-greece-review.gd','native-greece-source-check.gd','native-greece-coast-diagnose.gd','terrain-world-window-validate.gd','terrain3d-build-native-workarea.gd','terrain3d-build-region-coast.gd','terrain3d-region-coast-source.mjs','terrain3d-region-coast-mask.mjs'].map(p=>base+'tools/'+p)])bind(p);
const candidate=base+'data/terrain3d/native-regions/greece-west-presentation-v1/manifest.json';bind(candidate);
for(const p of ['native_greece_map.gd','native_greece_details.gd'])if(bind(out+'review-1/source/'+p)!==read(candidate).sources['res://'+p].sha256)throw Error('Retained failed candidate snapshot changed');
for(const name of ['GSHHG-LICENSE.TXT','GSHHG-COPYING.LESSERv3']){
 const p=base+'data/terrain3d/native-regions/patraic-gulf-v1/coast/'+name;
 if(bind(p,'raw')!==sha(fs.readFileSync(base+'data/world-coasts/'+name)))throw Error('Original source license copy changed');
}
bind(out+'implementation-receipt.json','raw');
for(const name of ['native-greece-review.gd','terrain3d-greece-receipt.mjs'])if(bind(out+'review-2/source/'+name)!==read(out+'implementation-receipt.json').inputs[base+'tools/'+name].sha256)throw Error('Retained executed review source changed');
const review=read(out+'review-2/validation.json'),window=read(out+'greece-window.json'),adriatic=read(out+'adriatic-window-regression.json'),source=read(out+'source-validation.json'),east=read(base+'data/terrain3d/native-regions/greece_east-v1/manifest.json'),fine=read(base+'data/terrain3d/native-regions/patraic-gulf-v1/manifest.json');
if(!review.passed||review.checks<100||review.closedCoast.samples!==7252||review.closedCoast.mismatches||review.sceneryContacts.samples<50||review.sceneryContacts.maximumErrorMetres>.03||!window.passed||!adriatic.passed||window.checks!==26||adriatic.checks!==26||!source.passed||source.originalReliefSamples!==7229||source.maximumReliefErrorMetres>.003||source.maskMismatches||source.originalLakeRenderRecords!==0||fine.importChecks!==6468||fine.maximumImportErrorMetres>.002||fine.sourceFallbacks!==0||east.importChecks!==4356||east.maximumImportErrorMetres>.002||east.regionCutover!==false)throw Error('Western Greek release verification did not pass');
fs.mkdirSync(out+'logs',{recursive:true});
for(const name of ['greece-parent-cold-v2','greece-source-check','patraic-gulf-cold','greece-window','greece-adriatic-window-regression','greece-east-parent-cold']){
 const p='.runtime/terrain3d/'+name+'.log',text=fs.readFileSync(p,'utf8');if(/SCRIPT ERROR|SHADER ERROR|^ERROR:/m.test(text))throw Error('Final log error: '+p);fs.copyFileSync(p,out+'logs/'+name+'.log');
}
fs.copyFileSync('.runtime/terrain3d/greece-coast-diagnose-double.log',out+'logs/coast-precision-diagnosis.log');
if(/SCRIPT ERROR|SHADER ERROR|^ERROR:/m.test(fs.readFileSync(out+'review-2/gpu.log','utf8')))throw Error('Final GPU error');
const git=(...args)=>execFileSync('git',args),tag='water-sicily-original-2026-12-07',commit=git('rev-parse',tag+'^{}').toString().trim();if(commit!=='3cc6bb983c9949001a744ed1fb61aa598ffeacd3')throw Error('Original water bookmark changed');
const previous=read(base+'evidence/terrain3d/native-adriatic/implementation-receipt.json'),water={};for(const p of Object.keys(previous.waterBookmark.unchangedFiles)){const expected=sha(git('show',tag+':'+p));if(sha(fs.readFileSync(p))!==expected)throw Error('Original water changed: '+p);water[p]=expected;}
const walk=p=>fs.readdirSync(p,{withFileTypes:true}).flatMap(e=>e.isDirectory()?walk(p+e.name+'/'):[p+e.name]);const evidence={};for(const p of walk(out))evidence[p]={sha256:sha(fs.readFileSync(p)),bytes:fs.statSync(p).size};
fs.writeFileSync(receipt,JSON.stringify({precisionFollowup:read(out+'coast-precision-followup.json'),status:'native_western_greek_window_patraic_coast_and_original_details_verified',regionCutovers:[],verification:{gpuChecks:review.checks,closedCoast:review.closedCoast,sceneryContacts:review.sceneryContacts,beachPose:review.beachPose,sourceJoin:fine.sourceJoin,originalSourceCheck:source,greeceWindowChecks:26,adriaticWindowRegressionChecks:26,finalNativeErrors:0},nextAreaPreparation:{id:'greece_east',status:'data_only_cold_verified',importChecks:east.importChecks,maximumImportErrorMetres:east.maximumImportErrorMetres,viewerImplemented:false,regionCutover:false},waterBookmark:{tag,commit,unchangedFiles:water},inputs,evidence,remaining:'Next: Aegean original-detail view and bounded original Attic coast around Piraeus, then Anatolia. Remaining fine shores, river/bank/harbor contacts, building-session/gameplay parity and zoom-edge coverage remain campaign cutover gates.'},null,2)+'\n');
console.log('GREECE_NATIVE_RECEIPT',Object.keys(inputs).length,'inputs',Object.keys(water).length,'unchanged original water files');
