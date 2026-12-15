import fs from 'node:fs';
import {coordinates} from './terrain3d-western-africa-sources.mjs';
const base='godot-prototype/',seeds=JSON.parse(fs.readFileSync(base+'evidence/terrain3d/native-central-maghreb/original-coast-seeds-v1.json')),geo=coordinates(seeds.frameOriginLonLat);
for(let i=0;i<2;i++){
 const id=['central-maghreb-west-coast','central-maghreb-east-coast'][i],dir=base+'data/terrain3d/native-regions/'+id+'-v1/',path=dir+'build-config.json';
 if(fs.existsSync(path))throw Error('Retain completed bounded fine configs');
 const start=seeds.records[i].nativeMetres.map(v=>Math.round(v/16384)*16384-16384),corners=[];for(const x of [start[0],start[0]+32768])for(const z of [start[1],start[1]+32768])corners.push(geo(x,z));
 const c={id:id.replaceAll('-','_'),name:['Central Maghreb original western rocky coast','Central Maghreb original eastern sandy coast'][i],output:'res://data/terrain3d/native-regions/'+id+'-v1/',frameOriginLonLat:[1.7,35.4],startMetres:start,imageSize:[4096,4096],spacingMetres:8,nativeRegionSize:2048,parentManifest:'res://data/terrain3d/native-regions/central-maghreb-parent-v1/manifest.json',sourceBounds:{west:Math.min(...corners.map(p=>p[0]))-.015,east:Math.max(...corners.map(p=>p[0]))+.015,south:Math.min(...corners.map(p=>p[1]))-.015,north:Math.max(...corners.map(p=>p[1]))+.015}};
 fs.mkdirSync(dir,{recursive:true});fs.writeFileSync(path,JSON.stringify(c,null,2)+'\n');console.log('CENTRAL_MAGHREB_FINE_CONFIG',c.id,start,c.sourceBounds);
}
