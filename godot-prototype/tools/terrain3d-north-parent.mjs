import fs from 'node:fs';
import crypto from 'node:crypto';
const base='godot-prototype/',out=base+'data/terrain3d/native-regions/italy-north-parent-v4/',temp='.runtime/terrain3d/north-parent-',read=p=>JSON.parse(fs.readFileSync(base+p));
if(fs.existsSync(out+'manifest.json')||fs.existsSync(out+'stage.json'))throw Error('Retain completed northern parent');
fs.mkdirSync(out,{recursive:true});
const sha=b=>crypto.createHash('sha256').update(b).digest('hex'),sources={},bind=p=>sources['res://'+p]=sha(fs.readFileSync(base+p));
const original=read('data/terrain3d/native-regions/italy_north-v1/manifest.json'),alpine=read('data/alpine/manifest.json');
const bytes=fs.readFileSync(temp+'height.bin'),originalHeights=new Float32Array(bytes.buffer,bytes.byteOffset,bytes.length/4),heights=new Float32Array(4096*6144),raw=fs.readFileSync(base+'data/alpine/source-metres.bin'),relief=new Float32Array(raw.buffer,raw.byteOffset,raw.length/4),rad=Math.PI/180,R=6371.0088,f0=41.5*rad;
heights.set(originalHeights,4096*2048);
function project(lon,lat){const f=lat*rad,dl=(lon-13.5)*rad,c=Math.acos(Math.max(-1,Math.min(1,Math.sin(f0)*Math.sin(f)+Math.cos(f0)*Math.cos(f)*Math.cos(dl)))),k=c<1e-10?1:c/Math.sin(c);return [R*k*Math.cos(f)*Math.sin(dl),-R*k*(Math.cos(f0)*Math.sin(f)-Math.sin(f0)*Math.cos(f)*Math.cos(dl))];}
const origin=project(10.5,44.5);
function geo(x,z){const east=origin[0]+x*.001,north=-origin[1]-z*.001,rho=Math.hypot(east,north),c=rho/R;return [(13.5*rad+Math.atan2(east*Math.sin(c),rho*Math.cos(f0)*Math.cos(c)-north*Math.sin(f0)*Math.sin(c)))/rad,Math.asin(Math.cos(c)*Math.sin(f0)+north*Math.sin(c)*Math.cos(f0)/rho)/rad];}
const regional=read('data/regional/manifest.json'),regionalBytes=fs.readFileSync(base+regional.heights),regionalHeight=new Float32Array(regionalBytes.buffer,regionalBytes.byteOffset,regionalBytes.length/4);
function contextHeight(lon,lat){const b=regional.bounds,x=Math.max(0,Math.min(regional.width-1.000001,(lon-b.west)/(b.east-b.west)*(regional.width-1))),y=Math.max(0,Math.min(regional.height-1.000001,(b.north-lat)/(b.north-b.south)*(regional.height-1))),i=Math.floor(x),j=Math.floor(y),u=x-i,v=y-j,w=regional.width;return Math.max(1,((regionalHeight[j*w+i]*(1-u)+regionalHeight[j*w+i+1]*u)*(1-v)+(regionalHeight[(j+1)*w+i]*(1-u)+regionalHeight[(j+1)*w+i+1]*u)*v)*1000);}
for(let y=0;y<2048;y++)for(let x=0;x<4096;x++){const p=geo(-204800+x*100,-409600+y*100);heights[y*4096+x]=contextHeight(...p);}
if(!fs.existsSync(temp+'control-base.bin'))fs.copyFileSync(temp+'control.bin',temp+'control-base.bin');const baseControl=fs.readFileSync(temp+'control-base.bin'),control=Buffer.alloc(4096*6144*4);control.fill(baseControl.subarray(0,4),0,4096*2048*4);baseControl.copy(control,4096*2048*4);fs.writeFileSync(temp+'control.bin',control);
const smooth=(a,b,v)=>{const t=Math.max(0,Math.min(1,(v-a)/(b-a)));return t*t*(3-2*t);};
const local=p=>[(p[0]-origin[0])*1000,(p[2]-origin[1])*1000];
const all=read('data/lakes.json'),levels=read('data/regional/lake-levels.json'),corrected=read('data/northern-italy-reference/lake-rings.json'),lakes=[];
for(const lake of all){const vertices=lake.vertices.map(local),xs=vertices.map(p=>p[0]),zs=vertices.map(p=>p[1]),bounds=[Math.min(...xs),Math.min(...zs),Math.max(...xs),Math.max(...zs)];if(bounds[2]<-204800||bounds[0]>204800||bounds[3]<-204800||bounds[1]>204800)continue;
 const fix=corrected.find(r=>r.id===lake.id),rings=fix?fix.rings.map(r=>r.map(p=>{const q=project(...p);return [(q[0]-origin[0])*1000,(q[1]-origin[1])*1000];})):[vertices];
 const water=1000*(levels[lake.id]??lake.vertices[0][1]);
 const render=fix&&fix.rings.length===1?{vertices:fix.rings[0].slice(0,-1).map(p=>{const q=project(...p);return [q[0],water*.001,q[1]];}),indices:null}:{vertices:lake.vertices.map(p=>[p[0],water*.001,p[2]]),indices:lake.indices};
 lakes.push({id:lake.id,waterLevelMetres:water,ringsMetres:rings,boundsMetres:[Math.min(...rings.flat().map(p=>p[0])),Math.min(...rings.flat().map(p=>p[1])),Math.max(...rings.flat().map(p=>p[0])),Math.max(...rings.flat().map(p=>p[1]))],render});
}
function inside(p,r){let v=false;for(let i=0,j=r.length-1;i<r.length;j=i++)if((r[i][1]>p[1])!==(r[j][1]>p[1])&&p[0]<(r[j][0]-r[i][0])*(p[1]-r[i][1])/(r[j][1]-r[i][1])+r[i][0])v=!v;return v;}
function distance(p,r){let best=Infinity;for(let i=0,j=r.length-1;i<r.length;j=i++){const a=r[j],b=r[i],dx=b[0]-a[0],dy=b[1]-a[1],t=Math.max(0,Math.min(1,((p[0]-a[0])*dx+(p[1]-a[1])*dy)/(dx*dx+dy*dy||1)));best=Math.min(best,Math.hypot(p[0]-a[0]-t*dx,p[1]-a[1]-t*dy));}return best;}
function height(lon,lat){const x=Math.max(0,Math.min(alpine.width-1.000001,(lon-6)*128)),y=Math.max(0,Math.min(alpine.height-1.000001,(48-lat)*128)),i=Math.floor(x),j=Math.floor(y),u=x-i,v=y-j,w=alpine.width,a=relief[j*w+i],b=relief[j*w+i+1],c=relief[(j+1)*w+i],d=relief[(j+1)*w+i+1];return (u+v<1?a+(b-a)*u+(c-a)*v:d+(c-d)*(1-u)+(b-d)*(1-v))*1.5;}
let alpineCount=0,bedCount=0;
for(let y=0;y<6144;y++)for(let x=0;x<4096;x++){const i=y*4096+x,p=[-204800+x*100,-409600+y*100];if(heights[i]>=0){const [lon,lat]=geo(...p),weight=smooth(0,.15,Math.min(lon-6,16-lon,lat-44,48-lat));if(weight>0){heights[i]+=weight*(Math.max(1,height(lon,lat))-heights[i]);alpineCount++;}}
 for(const lake of lakes){const b=lake.boundsMetres;if(p[0]<b[0]-150||p[0]>b[2]+150||p[1]<b[1]-150||p[1]>b[3]+150)continue;const landHole=lake.ringsMetres.slice(1).some(r=>inside(p,r));if(landHole)continue;const inWater=inside(p,lake.ringsMetres[0]),d=distance(p,lake.ringsMetres[0]);if(inWater){heights[i]=lake.waterLevelMetres-25*smooth(0,100,d);bedCount++;}else if(d<150){heights[i]=Math.max(lake.waterLevelMetres+.15,lake.waterLevelMetres+.15+(heights[i]-lake.waterLevelMetres-.15)*smooth(0,150,d));bedCount++;}}
}
const samples=[];for(let y=0;y<6144;y+=63)for(let x=0;x<4096;x+=63)samples.push([-204800+x*100,-409600+y*100,heights[y*4096+x]]);
fs.writeFileSync(temp+'target.bin',Buffer.from(heights.buffer,heights.byteOffset,heights.byteLength));
for(const p of ['data/terrain3d/native-regions/italy_north-v1/manifest.json','data/alpine/manifest.json','data/alpine/source-metres.bin','alpine_surface.gd','data/lakes.json','data/regional/lake-levels.json','data/northern-italy-reference/lake-rings.json'])bind(p);
bind('data/regional/manifest.json');bind(regional.heights);
for(const [name,h] of Object.entries(original.nativeHashes))sources[original.nativeDirectory+'/'+name]=h;
const lakePath='data/terrain3d/native-regions/italy-north-parent-v4/lakes.json';fs.writeFileSync(base+lakePath,JSON.stringify({frameOriginLonLat:[10.5,44.5],lakes,scope:'Original lake identities, corrected original rings, unchanged hole topology and original regional water levels. Render water triangles retain original topology where holes are present.'},null,2)+'\n');bind(lakePath);
const stage={schemaVersion:1,id:'italy_north',frameOriginLonLat:[10.5,44.5],metresPerRenderUnit:1,spacingMetres:100,nativeRegionSize:1024,imageSize:[4096,6144],startMetres:[-204800,-409600],nativeDirectory:'res://data/terrain3d/native-regions/italy-north-parent-v4/regions',sources,verificationSamples:samples,lakeData:'res://'+lakePath,alpineVertices:alpineCount,authoredLakeBedVertices:bedCount,northernGuardMetres:204800,regionCutover:false,scope:'Original verified primary window plus a sourced 204.8 km northern terrain guard so the Alpine horizon does not turn into a false sea. Original Alpine triangle relief/1.5 presentation and primary-window lake levels/rings. Authored 25 m beds and 150 m banks; no bathymetry measurements or campaign cutover. The guard adds terrain coverage, not settlement or gameplay identities.'};
fs.writeFileSync(temp+'stage.json',JSON.stringify(stage,null,2)+'\n');console.log('NORTH_ORIGINAL_RELIEF_AND_LAKES',alpineCount,bedCount,lakes.length,'lakes');
