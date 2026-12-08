import fs from 'node:fs';
import crypto from 'node:crypto';
import {PNG} from 'pngjs';
const base='godot-prototype/',out=base+'data/terrain3d/native-regions/aegean-parent-v2/',temp='.runtime/terrain3d/aegean-parent-',read=p=>JSON.parse(fs.readFileSync(base+p));
if(fs.existsSync(out+'manifest.json')||fs.existsSync(out+'stage.json'))throw Error('Retain completed Greek parent');fs.mkdirSync(out,{recursive:true});
const sha=b=>crypto.createHash('sha256').update(b).digest('hex'),sources={},bind=p=>sources['res://'+p]=sha(fs.readFileSync(base+p));
const old=read('data/terrain3d/native-regions/greece_east-v1/manifest.json'),balkans=read('data/balkans/manifest.json'),rollout=read('data/cartographic-rollout.json');
const bytes=fs.readFileSync(temp+'height.bin'),heights=new Float32Array(bytes.buffer,bytes.byteOffset,bytes.length/4),control=fs.readFileSync(temp+'control.bin'),land=PNG.sync.read(fs.readFileSync(base+'data/balkans/land.png'));
const raw=fs.readFileSync(base+'data/balkans/source-metres.bin'),relief=new Float32Array(raw.buffer,raw.byteOffset,raw.length/4);
const rad=Math.PI/180,R=6371.0088,f0=41.5*rad;
function project(lon,lat){const f=lat*rad,dl=(lon-13.5)*rad,c=Math.acos(Math.max(-1,Math.min(1,Math.sin(f0)*Math.sin(f)+Math.cos(f0)*Math.cos(f)*Math.cos(dl)))),k=c<1e-10?1:c/Math.sin(c);return [R*k*Math.cos(f)*Math.sin(dl),-R*k*(Math.cos(f0)*Math.sin(f)-Math.sin(f0)*Math.cos(f)*Math.cos(dl))];}
const origin=project(25,38.5);
function geo(x,z){const east=origin[0]+x*.001,north=-origin[1]-z*.001,rho=Math.hypot(east,north),c=rho/R;return [(13.5*rad+Math.atan2(east*Math.sin(c),rho*Math.cos(f0)*Math.cos(c)-north*Math.sin(f0)*Math.sin(c)))/rad,Math.asin(Math.cos(c)*Math.sin(f0)+north*Math.sin(c)*Math.cos(f0)/rho)/rad];}
const smooth=(a,b,v)=>{const t=Math.max(0,Math.min(1,(v-a)/(b-a)));return t*t*(3-2*t);};

function weight(lon,lat){let result=0;for(const r of rollout.extensionRects)result=Math.max(result,smooth(r[0]-.2,r[0]+.2,lon)*(1-smooth(r[2]-.2,r[2]+.2,lon))*smooth(r[1]-.2,r[1]+.2,lat)*(1-smooth(r[3]-.2,r[3]+.2,lat)));for(const c of rollout.extensionCorridors){const a=[c[0]*.75,c[1]],b=[c[2]*.75,c[3]],d=[b[0]-a[0],b[1]-a[1]],p=[lon*.75,lat],t=Math.max(0,Math.min(1,((p[0]-a[0])*d[0]+(p[1]-a[1])*d[1])/(d[0]*d[0]+d[1]*d[1])));result=Math.max(result,1-smooth(c[4]-.15,c[4]+.15,Math.hypot(p[0]-a[0]-d[0]*t,p[1]-a[1]-d[1]*t)));}return result;}
function height(lon,lat){const x=Math.max(0,Math.min(balkans.width-1.0001,(lon-14)*128)),y=Math.max(0,Math.min(balkans.height-1.0001,(46-lat)*128)),i=Math.floor(x),j=Math.floor(y),u=x-i,v=y-j,w=balkans.width,a=relief[j*w+i],b=relief[j*w+i+1],c=relief[(j+1)*w+i],d=relief[(j+1)*w+i+1];return Math.max(1,(u+v<1?a+(b-a)*u+(c-a)*v:d+(c-d)*(1-u)+(b-d)*(1-v))*1.5);}

const landBits=control.readUInt32LE(heights.findIndex(v=>v>=0)*4),seaBits=control.readUInt32LE(heights.findIndex(v=>v<0)*4);
function landAt(lon,lat){const px=Math.max(0,Math.min(land.width-1.00001,(lon-14)/11*(land.width-1))),py=Math.max(0,Math.min(land.height-1.00001,(46-lat)/10*(land.height-1))),x=Math.floor(px),y=Math.floor(py),u=px-x,v=py-y,c=(i,j)=>land.data[(j*land.width+i)*4];return ((c(x,y)*(1-u)+c(x+1,y)*u)*(1-v)+(c(x,y+1)*(1-u)+c(x+1,y+1)*u)*v)>127.5;}

const extra={};
for(const name of ['anatolia','mediterranean_islands']){
 const m=read('data/'+name+'/manifest.json'),near=fs.readFileSync(base+'data/'+name+'/source-metres.bin'),far=fs.readFileSync(base+'data/'+name+'/far-heights.bin');
 extra[name]={m,near:new Float32Array(near.buffer,near.byteOffset,near.length/4),far:new Float32Array(far.buffer,far.byteOffset,far.length/4),land:PNG.sync.read(fs.readFileSync(base+'data/'+name+'/land.png'))};
}
extra.mediterranean_islands.coverage=PNG.sync.read(fs.readFileSync(base+'data/mediterranean_islands/coverage.png'));
function bilinear(image,lon,lat,b){const px=Math.max(0,Math.min(image.width-1.000001,(lon-b.west)/(b.east-b.west)*(image.width-1))),py=Math.max(0,Math.min(image.height-1.000001,(b.north-lat)/(b.north-b.south)*(image.height-1))),x=Math.floor(px),y=Math.floor(py),u=px-x,v=py-y,c=(i,j)=>image.data[(j*image.width+i)*4];return ((c(x,y)*(1-u)+c(x+1,y)*u)*(1-v)+(c(x,y+1)*(1-u)+c(x+1,y+1)*u)*v)/255;}
function nearest(image,lon,lat,b){const x=Math.max(0,Math.min(image.width-1,Math.round((lon-b.west)/(b.east-b.west)*(image.width-1)))),y=Math.max(0,Math.min(image.height-1,Math.round((b.north-lat)/(b.north-b.south)*(image.height-1))));return image.data[(y*image.width+x)*4]>127;}
function triangle(values,b,rate,lon,lat,multiplier){const width=Math.round((b.east-b.west)*rate)+1,height=Math.round((b.north-b.south)*rate)+1,x=Math.max(0,Math.min(width-1.0001,(lon-b.west)*rate)),y=Math.max(0,Math.min(height-1.0001,(b.north-lat)*rate)),i=Math.floor(x),j=Math.floor(y),u=x-i,v=y-j,a=values[j*width+i],bb=values[j*width+i+1],c=values[(j+1)*width+i],d=values[(j+1)*width+i+1];return (u+v<1?a+(bb-a)*u+(c-a)*v:d+(c-d)*(1-u)+(bb-d)*(1-v))*multiplier;}
function anatoliaWeight(lon,lat){if(!rollout.anatoliaActive)return 0;const south=35.8+1.5*smooth(35.8,39.5,lon),north=40.4+1.5*smooth(28.6,29.2,lon);return smooth(25.8,26.2,lon)*(1-smooth(42.2,42.6,lon))*smooth(south-.2,south+.2,lat)*(1-smooth(north-.2,north+.2,lat));}
function islandWeight(lon,lat){const e=extra.mediterranean_islands,b=e.m.bounds;if(lon<=b.west||lon>=b.east||lat<=b.south||lat>=b.north)return 0;return bilinear(e.coverage,lon,lat,b);}
function placement(name,lon,lat,blend){const e=extra[name],b=e.m.bounds,coarse=triangle(e.far,b,32,lon,lat,1000),near=triangle(e.near,b,128,lon,lat,1.5),fx=lon-Math.floor(lon),fy=lat-Math.floor(lat),edge=smooth(0,.08,Math.min(fx,1-fx,fy,1-fy));return Math.max(1,coarse+(Math.max(1,near)-coarse)*edge*blend);}
let modified=0,maskChanged=0;const sourceCounts={mediterranean_islands:0,anatolia:0,balkans:0,original_parent:0};
for(let y=0;y<4096;y++)for(let x=0;x<4096;x++){
 const i=y*4096+x,[lon,lat]=geo(-204800+x*100,-204800+y*100),iw=islandWeight(lon,lat),aw=anatoliaWeight(lon,lat),bw=weight(lon,lat),wasDry=heights[i]>=0;let dry=wasDry,h=heights[i],source='original_parent';
 if(iw>.001){source='mediterranean_islands';dry=nearest(extra[source].land,lon,lat,extra[source].m.bounds);h=dry?placement(source,lon,lat,iw):-80;}
 else if(aw>.001){source='anatolia';dry=nearest(extra[source].land,lon,lat,extra[source].m.bounds);h=dry?placement(source,lon,lat,aw):-80;}
 else if(bw>.001){source='balkans';dry=landAt(lon,lat);h=dry?Math.max(1,wasDry?heights[i]+bw*(height(lon,lat)-heights[i]):height(lon,lat)):-80;}
 sourceCounts[source]++;if(source==='original_parent')continue;if(dry!==wasDry)maskChanged++;heights[i]=h;control.writeUInt32LE(dry?landBits:seaBits,i*4);modified++;
}
const samples=[];for(let y=0;y<4096;y+=63)for(let x=0;x<4096;x+=63)samples.push([-204800+x*100,-204800+y*100,heights[y*4096+x]]);fs.writeFileSync(temp+'target.bin',Buffer.from(heights.buffer,heights.byteOffset,heights.byteLength));fs.writeFileSync(temp+'control.bin',control);
for(const p of ['data/frontier-regions.json','frontier_regions.gd','eastern_surface.gd','environment_rules.gd','anatolia_surface.gd','cartography_rollout.gd','anatolia_scope.gdshaderinc',...['anatolia','mediterranean_islands'].flatMap(name=>['manifest.json','source-metres.bin','far-heights.bin','land.png'].map(file=>'data/'+name+'/'+file)),'data/mediterranean_islands/coverage.png','data/terrain3d/native-regions/greece_east-v1/manifest.json','data/balkans/manifest.json','data/balkans/source-metres.bin','data/balkans/land.png','balkans_surface.gd','balkans_surface.gdshaderinc','data/cartographic-rollout.json'])bind(p);for(const [name,h] of Object.entries(old.nativeHashes))sources[old.nativeDirectory+'/'+name]=h;
fs.writeFileSync(temp+'stage.json',JSON.stringify({schemaVersion:1,id:'greece_east',frameOriginLonLat:[25,38.5],metresPerRenderUnit:1,spacingMetres:100,nativeRegionSize:1024,imageSize:[4096,4096],startMetres:[-204800,-204800],nativeDirectory:'res://data/terrain3d/native-regions/aegean-parent-v2/regions',sources,verificationSamples:samples,sourcePrecedence:["original_mediterranean_coverage","original_anatolia_scope","original_balkan_scope","retained_prepared_parent"],sourceCounts,originalScopedVertices:modified,sourceMaskChangedVertices:maskChanged,regionCutover:false,scope:'Bounded Aegean native source terrain. Original Mediterranean coverage takes precedence, then original Anatolian scope and Balkan scope. Original source land masks, triangular near/far physical relief and original degree-edge placement morph are baked into native geometry. Original parent retained outside these scopes. No campaign publication or measured 100 m detail.'},null,2)+'\n');console.log('AEGEAN_ORIGINAL_SOURCE_PARENT',modified,maskChanged);
