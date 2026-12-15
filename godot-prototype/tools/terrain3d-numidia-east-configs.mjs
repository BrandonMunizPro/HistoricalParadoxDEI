import fs from 'node:fs';
const base='godot-prototype/data/terrain3d/native-regions/';
const rad=Math.PI/180,R=6371.0088,f0=41.5*rad;
function project(lon,lat){const f=lat*rad,dl=(lon-13.5)*rad,c=Math.acos(Math.max(-1,Math.min(1,Math.sin(f0)*Math.sin(f)+Math.cos(f0)*Math.cos(f)*Math.cos(dl)))),k=c<1e-10?1:c/Math.sin(c);return [R*k*Math.cos(f)*Math.sin(dl),-R*k*(Math.cos(f0)*Math.sin(f)-Math.sin(f0)*Math.cos(f)*Math.cos(dl))];}
const origin=project(7.6,35.7);
function geo(x,z){const east=origin[0]+x*.001,north=-origin[1]-z*.001,rho=Math.hypot(east,north),c=rho/R;return [(13.5*rad+Math.atan2(east*Math.sin(c),rho*Math.cos(f0)*Math.cos(c)-north*Math.sin(f0)*Math.sin(c)))/rad,Math.asin(Math.cos(c)*Math.sin(f0)+north*Math.sin(c)*Math.cos(f0)/rho)/rad];}
for(const [id,name,start,size,regionSize] of [
 ['calama-relief','Calama original relief',[-32768,-98304],[4096,4096],2048],
 ['thubursicum-relief','Thubursicum Numidarum original relief',[0,-65536],[4096,4096],2048],
 ['hippo-regius-coast','Hippo Regius original coast',[0,-147456],[4096,4096],2048],
 ['numidia-east-lake','Original northern lake and coast',[163840,-163840],[5120,4096],1024],
]){
 const dir=base+id+'-v1/',path=dir+'build-config.json';
 if(fs.existsSync(path))throw Error('Retain completed configuration: '+path);
 const corners=[];for(const x of [start[0],start[0]+size[0]*8])for(const z of [start[1],start[1]+size[1]*8])corners.push(geo(x,z));
 const config={id:id.replaceAll('-','_'),name,output:'res://data/terrain3d/native-regions/'+id+'-v1/',frameOriginLonLat:[7.6,35.7],startMetres:start,imageSize:size,spacingMetres:8,nativeRegionSize:regionSize,parentManifest:'res://data/terrain3d/native-regions/numidia-east-parent-v3/manifest.json',sourceBounds:{west:Math.min(...corners.map(p=>p[0]))-.015,east:Math.max(...corners.map(p=>p[0]))+.015,south:Math.min(...corners.map(p=>p[1]))-.015,north:Math.max(...corners.map(p=>p[1]))+.015}};
 fs.mkdirSync(dir,{recursive:true});fs.writeFileSync(path,JSON.stringify(config,null,2)+'\n');console.log('EASTERN_NUMIDIA_FINE_CONFIG',id,config.sourceBounds);
}
