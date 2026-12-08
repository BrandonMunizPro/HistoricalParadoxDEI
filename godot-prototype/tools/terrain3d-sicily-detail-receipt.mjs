import fs from 'node:fs';
import crypto from 'node:crypto';
import {execFileSync} from 'node:child_process';
const base='godot-prototype/',out=base+'evidence/terrain3d/sicily-native/details-v1/';
if(fs.existsSync(out+'implementation-receipt.json'))throw Error('Retain completed receipts');
const sha=b=>crypto.createHash('sha256').update(b).digest('hex'),read=p=>JSON.parse(fs.readFileSync(p));
const walk=p=>fs.readdirSync(p,{withFileTypes:true}).flatMap(e=>e.isDirectory()?walk(p+e.name+'/'):[p+e.name]);
const local=p=>p.replace(/^res:\/\//,base),inputs={};
function bind(p,encoding=/\.(gd|gdshader|gdshaderinc|mjs|json|tres|cmd)$/.test(p)?'utf8-lf':'raw'){
 const b=fs.readFileSync(p);inputs[p]={sha256:sha(encoding==='utf8-lf'?b.toString('utf8').replace(/\r\n/g,'\n'):b),encoding,bytes:b.length};
}
const manifestPath=base+'data/terrain3d/sicily-native/detail-v2/manifest.json',manifest=read(manifestPath);
for(const [p,s] of Object.entries(manifest.sources)){bind(local(p),s.encoding);if(inputs[local(p)].sha256!==s.sha256)throw Error('Runtime detail source changed: '+p);}
bind(manifestPath);
for(const name of ['sicily-v2','taormina-v7','etna-v2']){
 const p=base+'data/terrain3d/sicily-native/'+name+'/manifest.json',m=read(p);bind(p);
 for(const [f,h] of Object.entries(m.nativeHashes)){const path=local(m.nativeDirectory+'/'+f);bind(path,'raw');if(inputs[path].sha256!==h)throw Error('Native geometry changed: '+path);}
 for(const [f,h] of Object.entries(m.sources)){const path=local(f);bind(path,'raw');if(inputs[path].sha256!==h)throw Error('Native geometry source changed: '+path);}
}
const detail=read(out+'review-3/validation.json'),coast=read(out+'coast-regression/validation.json'),window=read(out+'window-release.json'),standalone=read(out+'standalone-fullscreen.json');
if(!detail.passed||detail.checks!==1074||detail.sceneryContacts.maximumHeightErrorMetres>.02||!coast.passed||coast.checks!==467||coast.originalRingMismatches!==0||!window.passed||window.checks!==26||!standalone.passed||standalone.checks!==7)throw Error('Required final verification did not pass');
for(const p of ['Open-Sicily-Terrain3D.cmd','Open-Sicily-Terrain3D-Fullscreen.cmd',base+'ui/campaign_ui.gd',base+'tools/sicily-native-detail-review.gd',base+'tools/sicily-native-standalone-validate.gd',base+'tools/sicily-native-review.gd',base+'tools/terrain-world-window-validate.gd',base+'tools/terrain3d-build-sicily-etna.gd',base+'tools/terrain3d-sicily-detail-manifest.mjs',base+'tools/terrain3d-sicily-detail-receipt.mjs'])bind(p);
const git=(...a)=>execFileSync('git',a),tag='water-sicily-original-2026-12-07',water={};
const target=git('rev-parse',tag+'^{}').toString().trim();if(target!=='3cc6bb983c9949001a744ed1fb61aa598ffeacd3')throw Error('Water bookmark changed');
for(const p of git('ls-tree','-r','--name-only',tag,'--',base+'ocean',base+'world_coast.gd',base+'coastal_focus.gd',base+'coastal_beach.gdshader',base+'coastal_surf.gdshader').toString().trim().split('\n')){const expected=sha(git('show',tag+':'+p)),actual=sha(fs.readFileSync(p));if(actual!==expected)throw Error('Original water changed: '+p);water[p]=actual;}
fs.mkdirSync(out+'logs',{recursive:true});
for(const name of ['sicily-details-review-3','sicily-details-coast-regression','sicily-details-window-release','sicily-details-standalone','sicily-details-editor-final','sicily-native-etna-v2-cold']){
 const p='.runtime/terrain3d/'+name+'.log',text=fs.readFileSync(p,'utf8');if(/SCRIPT ERROR|SHADER ERROR|^ERROR:/m.test(text))throw Error('Final log contains errors: '+p);fs.copyFileSync(p,out+'logs/'+name+'.log');
}
const evidence={};for(const p of walk(out))evidence[p]={sha256:sha(fs.readFileSync(p)),bytes:fs.statSync(p).size};
const receipt={status:'original_sicily_visual_detail_and_fullscreen_implemented',runtimeManifest:manifestPath,regionCutovers:[],verification:{detailChecks:detail.checks,coastChecks:coast.checks,originalRingSamples:coast.originalRingSamples,originalRingMismatches:0,windowChecks:window.checks,standaloneChecks:standalone.checks,sceneryContacts:detail.sceneryContacts,sourceLayouts:detail.settlementLayouts,finalNativeExits:0,finalScriptShaderRendererErrors:0},waterBookmark:{tag,commit:target,unchangedFiles:water},inputs,evidence,scope:'Original Sicily presentation detail, native Etna source terrain, actual OS fullscreen/minimize/maximize and safe producer shutdown. Accepted coastline/ocean retained. Remaining Sicily fine terrain, bank/footprint contacts, gameplay integration and regional cutover remain separate gates. Earlier candidates and failed records retained.'};
fs.writeFileSync(out+'implementation-receipt.json',JSON.stringify(receipt,null,2)+'\n');console.log('SICILY_DETAIL_RECEIPT',Object.keys(inputs).length,'inputs',Object.keys(water).length,'unchanged water files');
