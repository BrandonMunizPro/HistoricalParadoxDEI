import {rasterLake} from './terrain3d-lake-raster.mjs';
import {lakeRecord,contains} from './terrain3d-lake-topology.mjs';
import fs from 'node:fs';
import crypto from 'node:crypto';
import {PNG} from 'pngjs';
const base='godot-prototype/',out=base+'data/terrain3d/native-regions/nubia-kush-parent-v2/',temp='.runtime/terrain3d/nubia-kush-parent-',read=p=>JSON.parse(fs.readFileSync(base+p));
const sha=b=>crypto.createHash('sha256').update(b).digest('hex'),sources={},bind=p=>sources['res://'+p]=sha(fs.readFileSync(base+p));
const old=read('data/terrain3d/native-regions/nubia_kush-v1/manifest.json'),balkans=read('data/balkans/manifest.json'),rollout=read('data/cartographic-rollout.json');
const bytes=fs.readFileSync(temp+'height.bin'),oldHeights=new Float32Array(bytes.buffer,bytes.byteOffset,bytes.length/4),heights=new Float32Array(4096*4096),oldControl=fs.readFileSync(temp+'control.bin'),control=Buffer.alloc(4096*4096*4),land=PNG.sync.read(fs.readFileSync(base+'data/balkans/land.png'));
const raw=fs.readFileSync(base+'data/balkans/source-metres.bin'),relief=new Float32Array(raw.buffer,raw.byteOffset,raw.length/4);
const rad=Math.PI/180,R=6371.0088,f0=41.5*rad;
function project(lon,lat){const f=lat*rad,dl=(lon-13.5)*rad,c=Math.acos(Math.max(-1,Math.min(1,Math.sin(f0)*Math.sin(f)+Math.cos(f0)*Math.cos(f)*Math.cos(dl)))),k=c<1e-10?1:c/Math.sin(c);return [R*k*Math.cos(f)*Math.sin(dl),-R*k*(Math.cos(f0)*Math.sin(f)-Math.sin(f0)*Math.cos(f)*Math.cos(dl))];}
const origin=project(32.5,18.2);
function geo(x,z){const east=origin[0]+x*.001,north=-origin[1]-z*.001,rho=Math.hypot(east,north),c=rho/R;return [(13.5*rad+Math.atan2(east*Math.sin(c),rho*Math.cos(f0)*Math.cos(c)-north*Math.sin(f0)*Math.sin(c)))/rad,Math.asin(Math.cos(c)*Math.sin(f0)+north*Math.sin(c)*Math.cos(f0)/rho)/rad];}
const smooth=(a,b,v)=>{const t=Math.max(0,Math.min(1,(v-a)/(b-a)));return t*t*(3-2*t);};

function weight(lon,lat){let result=0;for(const r of rollout.extensionRects)result=Math.max(result,smooth(r[0]-.2,r[0]+.2,lon)*(1-smooth(r[2]-.2,r[2]+.2,lon))*smooth(r[1]-.2,r[1]+.2,lat)*(1-smooth(r[3]-.2,r[3]+.2,lat)));for(const c of rollout.extensionCorridors){const a=[c[0]*.75,c[1]],b=[c[2]*.75,c[3]],d=[b[0]-a[0],b[1]-a[1]],p=[lon*.75,lat],t=Math.max(0,Math.min(1,((p[0]-a[0])*d[0]+(p[1]-a[1])*d[1])/(d[0]*d[0]+d[1]*d[1])));result=Math.max(result,1-smooth(c[4]-.15,c[4]+.15,Math.hypot(p[0]-a[0]-d[0]*t,p[1]-a[1]-d[1]*t)));}return result;}
function height(lon,lat){const x=Math.max(0,Math.min(balkans.width-1.0001,(lon-14)*128)),y=Math.max(0,Math.min(balkans.height-1.0001,(46-lat)*128)),i=Math.floor(x),j=Math.floor(y),u=x-i,v=y-j,w=balkans.width,a=relief[j*w+i],b=relief[j*w+i+1],c=relief[(j+1)*w+i],d=relief[(j+1)*w+i+1];return Math.max(1,(u+v<1?a+(b-a)*u+(c-a)*v:d+(c-d)*(1-u)+(b-d)*(1-v))*1.5);}

const landBits=oldControl.readUInt32LE(oldHeights.findIndex(v=>v>=0)*4),seaBits=oldHeights.some(v=>v<0)?oldControl.readUInt32LE(oldHeights.findIndex(v=>v<0)*4):0;heights.fill(-80);heights.set(oldHeights);oldControl.copy(control);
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
function placement(name,lon,lat,blend){const e=extra[name],b=e.m.bounds,coarse=triangle(e.far,b,32,lon,lat,1000),near=triangle(e.near,b,128,lon,lat,1.5),fx=lon-Math.floor(lon),fy=lat-Math.floor(lat),edge=smooth(0,.08,Math.min(fx,1-fx,fy,1-fy));return Math.max(1,coarse+((name==='anatolia'?Math.max(1,near):near)-coarse)*edge*blend);}

const frontier=read('data/frontier-regions.json'),frontierNames=frontier.order.filter(name=>{const b=frontier.regions[name].bounds;return b.west<35&&b.east>29&&b.south<21&&b.north>15;});
for(const name of ['levant','egypt',...frontierNames]){if(extra[name])continue;const m=read('data/'+name+'/manifest.json');extra[name]={m};}
for(const name of frontierNames)if(!extra[name].coverage)extra[name].coverage=PNG.sync.read(fs.readFileSync(base+'data/'+name+'/coverage.png'));
function ensureLayer(name){const e=extra[name];if(e.near)return;for(const [key,file] of [['near','source-metres.bin'],['far','far-heights.bin']]){const buf=fs.readFileSync(base+'data/'+name+'/'+file);e[key]=new Float32Array(buf.buffer,buf.byteOffset,buf.length/4);}e.land=PNG.sync.read(fs.readFileSync(base+'data/'+name+'/land.png'));}
function frontierChoice(lon,lat){for(const name of frontierNames){const e=extra[name],b=e.m.bounds;if(lon<=b.west||lon>=b.east||lat<=b.south||lat>=b.north)continue;const w=bilinear(e.coverage,lon,lat,b);if(w>.001)return {name,w};}return null;}
function levantWeight(lon,lat){const b=extra.levant.m.bounds;if(lon<=b.west||lon>=b.east||lat<=b.south||lat>=b.north)return 0;return smooth(b.west,b.west+.25,lon)*(1-smooth(b.east-.25,b.east,lon))*smooth(b.south,b.south+.25,lat)*(1-smooth(b.north-.25,b.north,lat))*(1-smooth(.001,.01,anatoliaWeight(lon,lat)))*smooth(34.+.6*smooth(32.,33.,lat),34.25+.6*smooth(32.,33.,lat),lon);}

function egyptWeight(lon,lat){const b=extra.egypt.m.bounds;if(lon<=b.west||lon>=b.east||lat<=b.south||lat>=b.north)return 0;return smooth(b.west,b.west+1.3,lon)*(1-smooth(b.east-.25,b.east,lon))*smooth(b.south,b.south+.25,lat)*(1-smooth(b.north-.25,b.north,lat))*(1-smooth(.001,.01,levantWeight(lon,lat)));}
const alluvium=PNG.sync.read(fs.readFileSync(base+'data/egypt/alluvium.png')),controlBits=JSON.parse(fs.readFileSync(temp+'control-bits.json'));bind('data/egypt/alluvium.png');bind('data/egypt/alluvium-rules.json');
const africa=read('data/africa-regions.json'),africaNames=africa.order.filter(name=>{const b=africa.regions[name].bounds;return b.west<35&&b.east>29&&b.south<21&&b.north>15;});
for(const name of africaNames){extra[name]={m:read('data/'+name+'/manifest.json'),oases:PNG.sync.read(fs.readFileSync(base+'data/'+name+'/oases.png'))};}
function limit(points,x){for(let i=1;i<points.length;i++)if(x<=points[i][0]){const a=points[i-1],b=points[i],t=Math.max(0,Math.min(1,(x-a[0])/(b[0]-a[0])));return a[1]+(b[1]-a[1])*t;}return points.at(-1)[1];}
function africaRaw(name,lon,lat){const b=africa.regions[name].bounds;if(lon<=b.west||lon>=b.east||lat<=b.south||lat>=b.north)return 0;return smooth(b.west,b.west+.25,lon)*(1-smooth(b.east-.25,b.east,lon))*smooth(b.south,b.south+.25,lat)*(1-smooth(b.north-.25,b.north,lat))*(1-smooth(limit(africa.northMarineLimit,lon)-.05,limit(africa.northMarineLimit,lon)+.05,lat))*(1-smooth(limit(africa.eastMarineLimit,lat)-.05,limit(africa.eastMarineLimit,lat)+.05,lon));}
function africaWeight(name,lon,lat){let w=africaRaw(name,lon,lat);if(w<=.001)return 0;w*=1-smooth(.001,.01,egyptWeight(lon,lat));for(const earlier of africa.order){if(earlier===name)break;w*=1-smooth(.001,.01,africaRaw(earlier,lon,lat));}return w;}
function africaChoice(lon,lat){for(const name of africaNames){const w=africaWeight(name,lon,lat);if(w>.001)return {name,w};}return null;}
function channel(image,lon,lat,b,key){const px=Math.max(0,Math.min(image.width-1.000001,(lon-b.west)/(b.east-b.west)*(image.width-1))),py=Math.max(0,Math.min(image.height-1.000001,(b.north-lat)/(b.north-b.south)*(image.height-1))),x=Math.floor(px),y=Math.floor(py),u=px-x,v=py-y,c=(i,j)=>image.data[(j*image.width+i)*4+key];return ((c(x,y)*(1-u)+c(x+1,y)*u)*(1-v)+(c(x,y+1)*(1-u)+c(x+1,y+1)*u)*v)/255;}
const ecology=PNG.sync.read(fs.readFileSync(base+'data/global/ecology.png'));
function habitatWet(lon,lat){const b={west:-12,east:75,south:12,north:62};let g=channel(ecology,lon,lat,b,1),dry=channel(ecology,lon,lat,b,2),ew=egyptWeight(lon,lat),wet=bilinear(alluvium,lon,lat,extra.egypt.m.bounds);g+=(.08+.70*wet-g)*ew;dry+=(.92-.64*wet-dry)*ew;for(const name of africaNames){const w=africaWeight(name,lon,lat);if(w<=.001)continue;const oasis=bilinear(extra[name].oases,lon,lat,extra[name].m.bounds),arid=g*(1-smooth(...africa.dryFertilityRules,dry));g+=(arid+(.78-arid)*oasis-g)*w;dry+=((.30-dry)*oasis)*w;}return Math.max(0,Math.min(1,(g-.08)/.70));}

const configPath=process.argv[2],config=JSON.parse(fs.readFileSync(configPath));
const result=Buffer.alloc(config.imageSize[0]*config.imageSize[1]*4);
for(let y=0;y<config.imageSize[1];y++)for(let x=0;x<config.imageSize[0];x++){
 const [lon,lat]=geo(config.startMetres[0]+x*8,config.startMetres[1]+y*8),wet=habitatWet(lon,lat),bits=(controlBits.rock|controlBits.grassOverlay|(Math.round(wet*255)*controlBits.blendUnit))>>>0;result.writeUInt32LE(bits,(y*config.imageSize[0]+x)*4);
}
const parent=JSON.parse(fs.readFileSync(base+config.parentManifest.slice(6)));if(parent.heightRangeMetres&&parent.heightRangeMetres[0]<=120)throw Error('Fast rock control requires parent above 120 m');
const crop=JSON.parse(fs.readFileSync(base+config.output.slice(6)+'source/manifest.json'));for(const layer of crop.layers){const raw=fs.readFileSync(base+layer.path.slice(6)),v=new Float32Array(raw.buffer,raw.byteOffset,raw.length/4);if(v.some(h=>h*1.5<=120))throw Error('Fast rock control requires original fine relief above 120 m');}
fs.writeFileSync('.runtime/terrain3d/'+config.id+'-controls.bin',result);console.log('NUBIA_FINE_HABITAT',config.id,result.length,sha(result));
