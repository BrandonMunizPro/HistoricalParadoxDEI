import fs from 'node:fs';
import crypto from 'node:crypto';
import {execFileSync} from 'node:child_process';
const base='godot-prototype/',out=base+'evidence/terrain3d/native-aegean/';
if(fs.existsSync(out+'implementation-receipt.json'))throw Error('Retain completed receipts');
const sha=b=>crypto.createHash('sha256').update(b).digest('hex'),read=p=>JSON.parse(fs.readFileSync(p)),local=p=>p.replace(/^res:\/\//,base),inputs={};
function bind(p,encoding=/\.(gd|gdshader|gdshaderinc|mjs|json|tres|cmd)$/.test(p)?'utf8-lf':'raw'){
 const b=fs.readFileSync(p);inputs[p]={sha256:sha(encoding==='utf8-lf'?b.toString('utf8').replace(/\r\n/g,'\n'):b),encoding,bytes:b.length};return inputs[p].sha256;
}
for(const name of ['sicily-native/detail-v6','native-regions/italy-central-presentation-v4','native-regions/italy-south-presentation-v4','native-regions/italy-north-presentation-v2','native-regions/italy-adriatic-presentation-v1','native-regions/greece-west-presentation-v2','native-regions/aegean-presentation-v1']){
 const p=base+'data/terrain3d/'+name+'/manifest.json',m=read(p);bind(p);
 for(const [source,binding] of Object.entries(m.sources))if(bind(local(source),binding.encoding)!==binding.sha256)throw Error('Runtime source changed: '+source);
}
for(const name of ['greece_east-v1','aegean-parent-v2','piraeus-attica-v1','anatolia_west-v1']){
 const p=base+'data/terrain3d/native-regions/'+name+'/manifest.json',m=read(p);bind(p);
 for(const [f,h] of Object.entries(m.nativeHashes))if(bind(local(m.nativeDirectory+'/'+f),'raw')!==h)throw Error('Native geometry changed: '+f);
 for(const [f,h] of Object.entries(m.sources))if(bind(local(f),'raw')!==h)throw Error('Native source changed: '+f);
}
for(const p of ['Open-Aegean-Terrain3D.cmd','Open-Aegean-Terrain3D-Fullscreen.cmd',base+'native_aegean.tscn',base+'ui/campaign_ui.gd',...['terrain3d-aegean-parent.gd','terrain3d-aegean-parent.mjs','terrain3d-aegean-manifest.mjs','terrain3d-aegean-receipt.mjs','native-aegean-review.gd','native-aegean-source-check.gd','native-aegean-bookmark-check.gd','terrain-world-window-validate.gd','terrain3d-build-native-workarea.gd','terrain3d-build-region-coast.gd','terrain3d-region-coast-source.mjs','terrain3d-region-coast-mask.mjs'].map(p=>base+'tools/'+p)])bind(p);
for(const name of ['GSHHG-LICENSE.TXT','GSHHG-COPYING.LESSERv3'])if(bind(base+'data/terrain3d/native-regions/piraeus-attica-v1/coast/'+name,'raw')!==sha(fs.readFileSync(base+'data/world-coasts/'+name)))throw Error('Original source license copy changed');
const review=read(out+'review-1/validation.json'),window=read(out+'aegean-window.json'),greece=read(out+'greece-window-regression.json'),source=read(out+'source-validation.json'),bookmarks=read(out+'bookmark-preflight.json'),next=read(base+'data/terrain3d/native-regions/anatolia_west-v1/manifest.json'),fine=read(base+'data/terrain3d/native-regions/piraeus-attica-v1/manifest.json');
if(!review.passed||review.checks<100||review.closedCoast.samples<6000||review.closedCoast.mismatches||review.sceneryContacts.samples<50||review.sceneryContacts.maximumErrorMetres>.03||!window.passed||!greece.passed||window.checks!==26||greece.checks!==26||!source.passed||source.maskSamples!==14763||source.maskMismatches.length||Object.values(source.maximumOriginalFunctionDifferenceMetres).some(v=>v>.2)||!bookmarks.passed||fine.importChecks!==6468||fine.maximumImportErrorMetres>.002||fine.sourceFallbacks!==0||next.importChecks!==4356||next.maximumImportErrorMetres>.002||next.regionCutover!==false)throw Error('Aegean release verification did not pass');
fs.mkdirSync(out+'logs',{recursive:true});
for(const name of ['aegean-parent-cold','aegean-source-check','piraeus-attica-cold','aegean-bookmark-check','aegean-window','aegean-greece-window-regression','anatolia-west-parent-cold']){
 const p='.runtime/terrain3d/'+name+'.log',text=fs.readFileSync(p,'utf8');if(/SCRIPT ERROR|SHADER ERROR|^ERROR:/m.test(text))throw Error('Final log error: '+p);fs.copyFileSync(p,out+'logs/'+name+'.log');
}
if(/SCRIPT ERROR|SHADER ERROR|^ERROR:/m.test(fs.readFileSync(out+'review-1/gpu.log','utf8')))throw Error('Final GPU error');
const git=(...args)=>execFileSync('git',args),tag='water-sicily-original-2026-12-07',commit=git('rev-parse',tag+'^{}').toString().trim();if(commit!=='3cc6bb983c9949001a744ed1fb61aa598ffeacd3')throw Error('Original water bookmark changed');
const previous=read(base+'evidence/terrain3d/native-greece/implementation-receipt-v2.json'),water={};for(const p of Object.keys(previous.waterBookmark.unchangedFiles)){const expected=sha(git('show',tag+':'+p));if(sha(fs.readFileSync(p))!==expected)throw Error('Original water changed: '+p);water[p]=expected;}
const walk=p=>fs.readdirSync(p,{withFileTypes:true}).flatMap(e=>e.isDirectory()?walk(p+e.name+'/'):[p+e.name]);const evidence={};for(const p of walk(out))evidence[p]={sha256:sha(fs.readFileSync(p)),bytes:fs.statSync(p).size};
fs.writeFileSync(out+'implementation-receipt.json',JSON.stringify({status:'native_aegean_window_piraeus_attic_coast_and_original_details_verified',regionCutovers:[],verification:{gpuChecks:review.checks,closedCoast:review.closedCoast,sceneryContacts:review.sceneryContacts,beachPose:review.beachPose,sourceJoin:fine.sourceJoin,originalSourceCheck:source,bookmarkPreflight:bookmarks,aegeanWindowChecks:26,greeceWindowRegressionChecks:26,finalNativeErrors:0},nextAreaPreparation:{id:'anatolia_west',status:'data_only_cold_verified',importChecks:next.importChecks,maximumImportErrorMetres:next.maximumImportErrorMetres,viewerImplemented:false,regionCutover:false},waterBookmark:{tag,commit,unchangedFiles:water},inputs,evidence,remaining:'Next: western-Anatolian original-detail view and original Ephesus/Kusadasi fine coast, then central/eastern Anatolia. Remaining fine shores, river/bank/harbor contacts, regional climate/material distinctions, building-session/gameplay parity and zoom-edge coverage remain campaign cutover gates.'},null,2)+'\n');
console.log('AEGEAN_NATIVE_RECEIPT',Object.keys(inputs).length,'inputs',Object.keys(water).length,'unchanged original water files');
