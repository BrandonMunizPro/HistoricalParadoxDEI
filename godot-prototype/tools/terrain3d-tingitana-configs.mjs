import fs from 'node:fs';
import {coordinates} from './terrain3d-western-africa-sources.mjs';
const base='godot-prototype/',audit=JSON.parse(fs.readFileSync(base+'evidence/terrain3d/native-tingitana/data-audit-v1.json')),geo=coordinates([-5.8,34.7]);
for(const [name,id] of [['Malaca','tingitana-malaca-coast'],['Tingis','tingitana-tingis-coast'],['Lixus','tingitana-lixus-coast'],['Volubilis','tingitana-volubilis-relief']]){
 const r=audit.identities.find(r=>r.record.name===name);if(!r?.originalPopulationEligible)throw Error('Original eligible record required');
 const start=r.localMetres.map(v=>Math.max(-204800,Math.min(163840,Math.round(v/16384)*16384-16384))),dir=base+'data/terrain3d/native-regions/'+id+'-v1/',path=dir+'build-config.json',corners=[];
 if(fs.existsSync(path))throw Error('Retain completed fine configuration');
 for(const x of [start[0],start[0]+32768])for(const z of [start[1],start[1]+32768])corners.push(geo(x,z));
 const config={id:id.replaceAll('-','_'),name:name+' original '+(name==='Volubilis'?'relief':'coast'),output:'res://data/terrain3d/native-regions/'+id+'-v1/',frameOriginLonLat:[-5.8,34.7],startMetres:start,imageSize:[4096,4096],spacingMetres:8,nativeRegionSize:2048,parentManifest:'res://data/terrain3d/native-regions/tingitana-parent-v1/manifest.json',sourceBounds:{west:Math.min(...corners.map(p=>p[0]))-.015,east:Math.max(...corners.map(p=>p[0]))+.015,south:Math.min(...corners.map(p=>p[1]))-.015,north:Math.max(...corners.map(p=>p[1]))+.015},originalSettlementId:r.record.id,scope:'Bounded original eligible record; Malaca north edge stays inside cold parent. Partial native regions are counted explicitly; no Carteia relocation or land creation.'};
 fs.mkdirSync(dir,{recursive:true});fs.writeFileSync(path,JSON.stringify(config,null,2)+'\n');console.log('TINGITANA_FINE_CONFIG',id,start);
}
