import fs from 'node:fs';
import crypto from 'node:crypto';
const base='godot-prototype/',out=base+'data/terrain3d/continuous-base/detail-catalog-v1.json';
if(fs.existsSync(out))throw Error('Retain completed detail catalog');
const read=p=>JSON.parse(fs.readFileSync(base+p));
const sources={},bind=p=>sources['res://'+p]=crypto.createHash('sha256').update(fs.readFileSync(base+p)).digest('hex');
const rad=Math.PI/180,R=6371.0088,f0=41.5*rad;
function project(lon,lat){const f=lat*rad,dl=(lon-13.5)*rad,c=Math.acos(Math.max(-1,Math.min(1,Math.sin(f0)*Math.sin(f)+Math.cos(f0)*Math.cos(f)*Math.cos(dl)))),k=c<1e-10?1:c/Math.sin(c);return [R*k*Math.cos(f)*Math.sin(dl),-R*k*(Math.cos(f0)*Math.sin(f)-Math.sin(f0)*Math.cos(f)*Math.cos(dl))];}
function geo(x,z){const n=-z,rho=Math.hypot(x,n),c=rho/R;if(rho<1e-8)return [13.5,41.5];return [(13.5*rad+Math.atan2(x*Math.sin(c),rho*Math.cos(f0)*Math.cos(c)-n*Math.sin(f0)*Math.sin(c)))/rad,Math.asin(Math.cos(c)*Math.sin(f0)+n*Math.sin(c)*Math.cos(f0)/rho)/rad];}
const records=[];
for(const file of fs.readdirSync(base).filter(n=>/^native_.*_map\.gd$/.test(n)&&n!=='native_region_map.gd').sort()){
 const code=fs.readFileSync(base+file,'utf8'),path=code.match(/func area_manifest_path\(\):return "res:\/\/([^"]+)"/)?.[1];
 if(!path)continue;
 const m=read(path),origin=project(...m.frameOriginLonLat),start=m.startMetres,size=m.imageSize,spacing=m.spacingMetres;
 const points=[];for(let i=0;i<=32;i++){const f=i/32;for(const p of [[start[0]+size[0]*spacing*f,start[1]],[start[0]+size[0]*spacing*f,start[1]+size[1]*spacing],[start[0],start[1]+size[1]*spacing*f],[start[0]+size[0]*spacing,start[1]+size[1]*spacing*f]])points.push(geo(origin[0]+p[0]/1000,origin[1]+p[1]/1000));}
 const scene=file.replace('_map.gd','.tscn');if(!fs.existsSync(base+scene))throw Error('Missing prepared detail scene '+scene);
 const id=file.slice(7,-7);bind(file);bind(path);bind(scene);
 const west=Math.min(...points.map(p=>p[0])),east=Math.max(...points.map(p=>p[0])),south=Math.min(...points.map(p=>p[1])),north=Math.max(...points.map(p=>p[1]));
 records.push({id,scene:'res://'+scene,parentManifest:'res://'+path,originLonLat:m.frameOriginLonLat,bounds:[west,south,east-west,north-south]});
}
bind('tools/terrain3d-continuous-catalog.mjs');
fs.writeFileSync(out,JSON.stringify({schemaVersion:1,regionCutover:false,records,sources,scope:'Routes already prepared detail scenes under the one campaign camera. Geographic bounds are broad parent envelopes; actual whole-frustum data guards still apply, with continuous substrate underneath. This catalog does not certify detail-window joins or publish campaign terrain.'},null,2)+'\n');
console.log('CONTINUOUS_DETAIL_CATALOG',records.length,'prepared scenes');
