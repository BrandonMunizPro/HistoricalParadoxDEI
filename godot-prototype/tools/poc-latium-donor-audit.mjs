import fs from 'node:fs';
import path from 'node:path';
import crypto from 'node:crypto';

// Read-only audit of existing donor bytes. Never rebuild runtime manifests or
// interpret historical donor availability as original-POC regional publication.
const project=path.resolve('godot-prototype');
const resolve=file=>path.resolve(project,file.replace(/^res:\/\//,''));
const hash=file=>crypto.createHash('sha256').update(fs.readFileSync(resolve(file))).digest('hex');
const read=file=>JSON.parse(fs.readFileSync(resolve(file),'utf8'));
const groups=['native-regions/italy_central-v1','native-regions/ostia-native-coast-v2','italy-details/roma-v3','italy-details/ostia-v1','italy-details/aricia-v1','italy-environment/ostia-v1','italy-environment/aricia-v1'];
const records=[],inputs=new Map(),failures=[];
function bind(file,expected,kind){
 const exists=fs.existsSync(resolve(file));const actual=exists?hash(file):null;
 if(exists)inputs.set(file,actual);
 return {file,kind,exists,expectedSha256:expected??null,actualSha256:actual,matches:expected?actual===expected:exists};
}
const runtime='res://data/terrain3d/poc-sicily/v30/runtime.json';bind(runtime,null,'current-runtime');
const shared=read(runtime).frameOriginLonLat;
function projectPrecise([lon,lat]){
 const rad=Math.PI/180,phi=lat*rad,phi0=41.5*rad,dl=(lon-13.5)*rad;
 const c=Math.acos(Math.max(-1,Math.min(1,Math.sin(phi0)*Math.sin(phi)+Math.cos(phi0)*Math.cos(phi)*Math.cos(dl))));
 const k=c<1e-10?1:c/Math.sin(c);
 return [6371008.8*k*Math.cos(phi)*Math.sin(dl),-6371008.8*k*(Math.cos(phi0)*Math.sin(phi)-Math.sin(phi0)*Math.cos(phi)*Math.cos(dl))];
}
const sharedOrigin=projectPrecise(shared);
for(const group of groups){
 const file='res://data/terrain3d/'+group+'/manifest.json';bind(file,null,'donor-manifest');const m=read(file),resources=[],lineage=[];
 for(const [name,sha] of Object.entries(m.nativeHashes??{}))resources.push(bind(m.nativeDirectory+'/'+name,sha,'native-region'));
 if(m.actorScene)resources.push(bind(m.actorScene,m.actorSha256,'frozen-actors'));
 if(m.shoreType)resources.push(bind(m.shoreType,m.sources?.[m.shoreType],'shore-type'));
 if(m.detailManifest)resources.push(bind(m.detailManifest,m.detailManifestSha256,'detail-manifest'));
 for(const [source,sha] of Object.entries(m.sources??{}))lineage.push(bind(source,sha,'historical-source'));
 for(const item of resources)if(!item.matches)failures.push(group+': missing or changed donor payload '+item.file);
 const origin=projectPrecise(m.frameOriginLonLat),offset=origin.map((v,i)=>v-sharedOrigin[i]);
 records.push({group,manifest:file,manifestSha256:hash(file),status:m.status??'frozen-environment',scope:m.scope,frameOriginLonLat:m.frameOriginLonLat,metresPerRenderUnit:m.metresPerRenderUnit,spacingMetres:m.spacingMetres??m.effectiveSpacingMetres??null,sharedFrameOffsetMetres:offset,spacingAligned:m.spacingMetres?offset.every(v=>Math.abs(v/m.spacingMetres-Math.round(v/m.spacingMetres))<1e-6):false,resources,historicalSourceDrift:lineage.filter(x=>!x.matches),historicalSourceChecks:lineage.length,settlementId:m.settlementId??null,instances:m.instances??null,regionCutover:m.regionCutover});
}
bind('res://tools/poc-latium-donor-audit.mjs',null,'audit-tool');
const stamp=new Date().toISOString().slice(0,19).replaceAll(':','-');
const directory=resolve('res://evidence/terrain3d/poc-latium-donor-audit/'+stamp);
fs.mkdirSync(directory,{recursive:true});
const report={schemaVersion:1,passed:failures.length===0,failures,scope:'Existing donor payload integrity, historical source drift and frame/unit compatibility audit only. No rendered quality, current source parity, POC integration or regional approval claimed.',sharedRuntime:runtime,sharedFrameOriginLonLat:shared,records,inputs:[...inputs].map(([file,sha256])=>({file,sha256})),implementationComplete:false,userApproved:false,nextAction:'Use the original-POC baseline to validate source relief/coast. Regrid qualified donor ground into the shared metre frame under a new immutable derivative; do not translate Terrain3D nodes or copy frozen actors over original live settlements.'};
fs.writeFileSync(path.join(directory,'audit.json'),JSON.stringify(report,null,2)+'\n',{flag:'wx'});
console.log(JSON.stringify({report:path.relative(project,directory).replaceAll('\\','/')+'/audit.json',passed:report.passed,donors:records.length,inputs:inputs.size,sourceDrift:records.reduce((n,r)=>n+r.historicalSourceDrift.length,0),failures}));
if(failures.length)process.exitCode=1;
