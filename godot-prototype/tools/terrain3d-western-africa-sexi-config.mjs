import fs from 'node:fs';
import {coordinates} from './terrain3d-western-africa-sources.mjs';
const b='godot-prototype/',id='hispania-south-sexi-coast',dir=b+'data/terrain3d/native-regions/'+id+'-v1/',path=dir+'build-config.json';
if(fs.existsSync(path))throw Error('Retain completed fine config');
const proof=JSON.parse(fs.readFileSync(b+'evidence/terrain3d/native-hispania-south/source-validation-v1.json')),record=proof.settlementWitnesses.find(w=>w.record.name==='Sexi');
if(!record.originalLand||record.nativeParentInterpolatedHeightMetres>=0)throw Error('Original Sexi shore witness required');
const start=record.localMetres.map(v=>Math.max(-204800,Math.min(163840,Math.round(v/16384)*16384-16384))),geo=coordinates([-4.8,38.2]),corners=[];
for(const x of [start[0],start[0]+32768])for(const z of [start[1],start[1]+32768])corners.push(geo(x,z));
const c={id:id.replaceAll('-','_'),name:'Sexi original coast',output:'res://data/terrain3d/native-regions/'+id+'-v1/',frameOriginLonLat:[-4.8,38.2],startMetres:start,imageSize:[4096,4096],spacingMetres:8,nativeRegionSize:2048,parentManifest:'res://data/terrain3d/native-regions/hispania-south-parent-v1/manifest.json',originalSettlementId:record.record.id,sourceBounds:{west:Math.min(...corners.map(p=>p[0]))-.015,east:Math.max(...corners.map(p=>p[0]))+.015,south:Math.min(...corners.map(p=>p[1]))-.015,north:Math.max(...corners.map(p=>p[1]))+.015},scope:'Original canonical Sexi coordinate; bounded source geometry, no relocation or manufactured shore.'};fs.mkdirSync(dir,{recursive:true});fs.writeFileSync(path,JSON.stringify(c,null,2)+'\n');console.log('SEXI_FINE_CONFIG',start,c.sourceBounds);
