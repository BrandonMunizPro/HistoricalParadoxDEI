import fs from 'node:fs';
import crypto from 'node:crypto';
import {PNG} from 'pngjs';
const base='godot-prototype/';
export const read=p=>JSON.parse(fs.readFileSync(base+p));
export const smooth=(a,b,x)=>{const t=Math.max(0,Math.min(1,(x-a)/(b-a)));return t*t*(3-2*t);};
const rad=Math.PI/180,R=6371.0088,f0=41.5*rad;
export function project(lon,lat){const f=lat*rad,dl=(lon-13.5)*rad,c=Math.acos(Math.max(-1,Math.min(1,Math.sin(f0)*Math.sin(f)+Math.cos(f0)*Math.cos(f)*Math.cos(dl)))),k=c<1e-10?1:c/Math.sin(c);return [R*k*Math.cos(f)*Math.sin(dl),-R*k*(Math.cos(f0)*Math.sin(f)-Math.sin(f0)*Math.cos(f)*Math.cos(dl))];}
export function coordinates(frame){const origin=project(...frame);return (x,z)=>{const east=origin[0]+x*.001,north=-origin[1]-z*.001,rho=Math.hypot(east,north),c=rho/R;return [(13.5*rad+Math.atan2(east*Math.sin(c),rho*Math.cos(f0)*Math.cos(c)-north*Math.sin(f0)*Math.sin(c)))/rad,Math.asin(Math.cos(c)*Math.sin(f0)+north*Math.sin(c)*Math.cos(f0)/rho)/rad];};}
export function westernSources(){
 const sources={},bind=p=>{const bytes=fs.readFileSync(base+p);sources['res://'+p]=crypto.createHash('sha256').update(bytes).digest('hex');return bytes;};
 const json=p=>JSON.parse(bind(p)),png=p=>PNG.sync.read(bind(p)),floats=p=>{const bytes=bind(p);return new Float32Array(bytes.buffer,bytes.byteOffset,bytes.length/4);};
 const africa=json('data/africa-regions.json'),hispania=json('data/hispania-region.json'),layers={};
 const names=['africa_maghreb_east','africa_maghreb_west','hispania'];
 for(const name of names){const path='data/'+name+'/';layers[name]={manifest:json(path+'manifest.json'),near:floats(path+'source-metres.bin'),far:floats(path+'far-heights.bin'),land:png(path+'land.png'),oases:png(path+'oases.png')};}
 const ecology=png('data/global/ecology.png'),globalLand=png('data/global/land.png'),worldBounds={west:-12,east:75,south:12,north:62};
 for(const p of ['africa_regions.gd','hispania_regions.gd','eastern_surface.gd','environment_rules.gd','terrain_coordinate_frame.gd','tools/terrain3d-western-africa-sources.mjs'])bind(p);
 function limit(points,x){for(let i=1;i<points.length;i++)if(x<=points[i][0]){const a=points[i-1],b=points[i],t=Math.max(0,Math.min(1,(x-a[0])/(b[0]-a[0])));return a[1]+(b[1]-a[1])*t;}return points.at(-1)[1];}
 function within(b,lon,lat){return lon>b.west&&lon<b.east&&lat>b.south&&lat<b.north;}
 function africanRaw(name,lon,lat){const b=africa.regions[name].bounds;if(!within(b,lon,lat))return 0;return smooth(b.west,b.west+.25,lon)*(1-smooth(b.east-.25,b.east,lon))*smooth(b.south,b.south+.25,lat)*(1-smooth(b.north-.25,b.north,lat))*(1-smooth(limit(africa.northMarineLimit,lon)-.05,limit(africa.northMarineLimit,lon)+.05,lat))*(1-smooth(limit(africa.eastMarineLimit,lat)-.05,limit(africa.eastMarineLimit,lat)+.05,lon));}
 function weight(name,lon,lat){
  if(name==='hispania'){const b=hispania.bounds;if(!within(b,lon,lat))return 0;const n=limit(hispania.northLimit,lon),s=limit(hispania.southLimit,lon);return smooth(b.west,b.west+.25,lon)*(1-smooth(b.east-.25,b.east,lon))*smooth(b.south,b.south+.25,lat)*(1-smooth(b.north-.25,b.north,lat))*(1-smooth(n-.15,n+.15,lat))*smooth(s-.05,s+.05,lat);}
  let w=africanRaw(name,lon,lat);if(w<=.001)return 0;
  // Egypt is outside all western work windows; earlier African scopes still
  // suppress overlaps in their original order, including inactive regions.
  for(const earlier of africa.order){if(earlier===name)break;w*=1-smooth(.001,.01,africanRaw(earlier,lon,lat));}return w;
 }
 function pixel(image,b,lon,lat,channel=0,nearest=false){const px=Math.max(0,Math.min(image.width-1.000001,(lon-b.west)/(b.east-b.west)*(image.width-1))),py=Math.max(0,Math.min(image.height-1.000001,(b.north-lat)/(b.north-b.south)*(image.height-1))),value=(x,y)=>image.data[(y*image.width+x)*4+channel]/255;if(nearest)return value(Math.round(px),Math.round(py));const x=Math.floor(px),y=Math.floor(py),u=px-x,v=py-y;return (value(x,y)*(1-u)+value(x+1,y)*u)*(1-v)+(value(x,y+1)*(1-u)+value(x+1,y+1)*u)*v;}
 function triangle(values,b,rate,lon,lat,multiplier){const w=Math.round((b.east-b.west)*rate)+1,h=Math.round((b.north-b.south)*rate)+1;if(values.length!==w*h)throw Error('Original relief dimensions differ');const px=Math.max(0,Math.min(w-1.00001,(lon-b.west)*rate)),py=Math.max(0,Math.min(h-1.00001,(b.north-lat)*rate)),x=Math.floor(px),y=Math.floor(py),u=px-x,v=py-y,a=values[y*w+x],bb=values[y*w+x+1],c=values[(y+1)*w+x],d=values[(y+1)*w+x+1];return (u+v<1?a+(bb-a)*u+(c-a)*v:d+(c-d)*(1-u)+(bb-d)*(1-v))*multiplier;}
 function sample(lon,lat){
  for(const name of names){const w=weight(name,lon,lat);if(w<=.001)continue;const e=layers[name],b=e.manifest.bounds,dry=pixel(e.land,b,lon,lat,0,true)>.5;if(!dry)return {source:name,land:false,height:-80};const far=triangle(e.far,b,32,lon,lat,1000),near=triangle(e.near,b,128,lon,lat,1.5),fx=lon-Math.floor(lon),fy=lat-Math.floor(lat),edge=smooth(0,.08,Math.min(fx,1-fx,fy,1-fy));return {source:name,land:true,height:Math.max(1,far+(near-far)*edge*w)};}
  if(pixel(globalLand,worldBounds,lon,lat,0,true)>.5)throw Error('Original source land outside audited western scopes: '+[lon,lat]);
  return {source:'original_global_mask_water_only',land:false,height:-80};
 }
 function wet(lon,lat){let g=pixel(ecology,worldBounds,lon,lat,1),dry=pixel(ecology,worldBounds,lon,lat,2);for(const name of names){const w=weight(name,lon,lat);if(w<=.001)continue;const e=layers[name],oasis=pixel(e.oases,e.manifest.bounds,lon,lat),rules=name==='hispania'?hispania:africa,arid=g*(1-smooth(...rules.dryFertilityRules,dry));let nextG=arid+(.78-arid)*oasis,nextDry=dry+(.30-dry)*oasis;if(name==='hispania')for(const zone of hispania.climateZones??[]){const t=1-smooth(.3,1,Math.hypot((lon-zone.center[0])/zone.radiusDegrees[0],(lat-zone.center[1])/zone.radiusDegrees[1]));nextG*=1+(zone.fertilityMultiplier-1)*t;nextDry=Math.max(nextDry,zone.minimumAridity*t);}g+=(nextG-g)*w;dry+=(nextDry-dry)*w;}return Math.max(0,Math.min(1,(g-.08)/.70));}
 return {sources,names,layers,weight,sample,wet};
}
