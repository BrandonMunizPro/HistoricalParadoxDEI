import fs from 'node:fs';
import crypto from 'node:crypto';
import {execFileSync} from 'node:child_process';
const base='godot-prototype/',out=base+'evidence/terrain3d/native-south/';
if(fs.existsSync(out+'implementation-receipt.json'))throw Error('Retain completed receipts');
const sha=b=>crypto.createHash('sha256').update(b).digest('hex'),read=p=>JSON.parse(fs.readFileSync(p)),local=p=>p.replace(/^res:\/\//,base),inputs={};
function bind(p,encoding=/\.(gd|gdshader|gdshaderinc|mjs|json|tres|cmd)$/.test(p)?'utf8-lf':'raw'){
 const b=fs.readFileSync(p);inputs[p]={sha256:sha(encoding==='utf8-lf'?b.toString('utf8').replace(/\r\n/g,'\n'):b),encoding,bytes:b.length};return inputs[p].sha256;
}
for(const name of ['sicily-native/detail-v6','native-regions/italy-central-presentation-v4','native-regions/italy-south-presentation-v4']){
 const p=base+'data/terrain3d/'+name+'/manifest.json',m=read(p);bind(p);
 for(const [source,binding] of Object.entries(m.sources))if(bind(local(source),binding.encoding)!==binding.sha256)throw Error('Runtime source changed: '+source);
}
const nativeNames=['sicily-native/sicily-v2','sicily-native/taormina-v7','sicily-native/etna-v2','native-regions/italy_central-v1','native-regions/italy_south-v1','native-regions/italy_north-v1','native-regions/italy_adriatic-v1','native-regions/ostia-native-coast-v2','native-regions/calabria-strait-v2','native-regions/calabria-strait-v4'];
for(const name of nativeNames){
 const p=base+'data/terrain3d/'+name+'/manifest.json',m=read(p);bind(p);
 for(const [f,h] of Object.entries(m.nativeHashes))if(bind(local(m.nativeDirectory+'/'+f),'raw')!==h)throw Error('Native geometry changed: '+f);
 for(const [f,h] of Object.entries(m.sources))if(bind(local(f),'raw')!==h)throw Error('Native source changed: '+f);
 if(m.identicalStageReuse){const a=m.identicalStageReuse;if(bind(local(a.sourceStage),'raw')!==a.sourceStageSha256)throw Error('Original reused stage changed');const s=read(local(a.sourceStage));for(const [f,h] of Object.entries(m.nativeHashes))if(bind(local(s.nativeDirectory+'/'+f),'raw')!==h)throw Error('Identical native stage reuse changed');}
}
const cityPath=base+'data/terrain3d/native-regions/italy-central-details-v2/manifest.json',city=read(cityPath);bind(cityPath);
for(const [p,h] of Object.entries(city.sources))if(bind(local(p),'raw')!==h)throw Error('Original city source changed');
for(const patch of city.patches)for(const [p,h] of Object.entries(patch.nativeHashes))if(bind(local(patch.nativeDirectory+'/'+p),'raw')!==h)throw Error('Original city geometry changed');
for(const p of ['Open-Southern-Italy-Terrain3D.cmd','Open-Southern-Italy-Terrain3D-Fullscreen.cmd',base+'native_south.tscn',base+'ui/campaign_ui.gd',...['terrain3d-south-source.mjs','terrain3d-south-coast-mask.mjs','terrain3d-south-stage-reuse.mjs','terrain3d-build-south-coast.gd','terrain3d-south-pellaro.gd','terrain3d-south-finalize.mjs','native-south-binding-check.gd','terrain3d-south-manifest.mjs','terrain3d-south-receipt.mjs','native-south-review.gd','terrain3d-native-region-manifest.mjs','terrain-world-window-validate.gd','native-region-expansion-review.gd','terrain3d-build-native-workarea.gd'].map(p=>base+'tools/'+p)])bind(p);
const review=read(out+'review-2/validation.json'),regression=read(out+'central-regression/validation.json'),southWindow=read(out+'south-window-release.json'),centralWindow=read(out+'central-window.json'),binding=read(out+'binding-final.json');
if(!review.passed||review.checks!==334||review.closedCoast.samples!==7179||review.closedCoast.mismatches||review.originalPellaroBeach.samples!==334||review.originalPellaroBeach.mismatches||review.sceneryContacts.maximumErrorMetres>.03||review.nativeTreesAtBeach!==256||regression.failures.length||regression.checks!==1034||!southWindow.passed||!centralWindow.passed||southWindow.checks!==26||centralWindow.checks!==26)throw Error('Required southern/native regression checks did not pass');
if(review.originalComparisonSha256!=='7ca77983ae35ea9d2abd4684a9b9b9e1692d916454c9eaaa42fe8163be698bd7')throw Error('Actual original map comparison changed');
if(!binding.passed||!binding.nativeGeometryUnchanged||binding.checks!==5)throw Error('Final native metadata/runtime binding failed');
fs.mkdirSync(out+'logs',{recursive:true});
for(const name of ['native-south-review-2','south-central-regression','native-south-window-release','south-central-window','south-final-binding','south-native-coast-cold-v2','south-pellaro-profile-build','south-pellaro-profile-cold','italy_north-native-cold','italy_adriatic-native-cold']){
 const p='.runtime/terrain3d/'+name+'.log',text=fs.readFileSync(p,'utf8');if(/SCRIPT ERROR|SHADER ERROR|^ERROR:/m.test(text))throw Error('Final native log error: '+p);fs.copyFileSync(p,out+'logs/'+name+'.log');
}
const git=(...args)=>execFileSync('git',args),tag='water-sicily-original-2026-12-07',commit=git('rev-parse',tag+'^{}').toString().trim();
if(commit!=='3cc6bb983c9949001a744ed1fb61aa598ffeacd3')throw Error('Original water bookmark changed');
const previous=read(base+'evidence/terrain3d/native-expansion/implementation-receipt.json'),water={};
for(const p of Object.keys(previous.waterBookmark.unchangedFiles)){const expected=sha(git('show',tag+':'+p));if(sha(fs.readFileSync(p))!==expected)throw Error('Original water changed: '+p);water[p]=expected;}
const walk=p=>fs.readdirSync(p,{withFileTypes:true}).flatMap(e=>e.isDirectory()?walk(p+e.name+'/'):[p+e.name]);const evidence={};for(const p of walk(out))evidence[p]={sha256:sha(fs.readFileSync(p)),bytes:fs.statSync(p).size};
fs.writeFileSync(out+'implementation-receipt.json',JSON.stringify({status:'native_southern_window_and_first_strait_coast_verified',regionCutovers:[],verification:{southChecks:review.checks,originalClosedCoast:review.closedCoast,originalPellaroBeach:review.originalPellaroBeach,sceneryContacts:review.sceneryContacts,nativeTreesAtBeach:256,centralSicilyRegressionChecks:regression.checks,southWindowChecks:26,centralWindowChecks:26,finalNativeErrors:0},waterBookmark:{tag,commit,unchangedFiles:water},inputs,evidence,remaining:'Northern/Adriatic parent grids are verified data only; original-detail viewers and fine shores come next, followed by Greece, Anatolia and remaining inventory. Southern remaining fine coasts, river/harbor contacts and gameplay parity remain cutover gates.'},null,2)+'\n');
console.log('SOUTH_NATIVE_RECEIPT',Object.keys(inputs).length,'inputs',Object.keys(water).length,'unchanged original water files');
