import fs from 'node:fs';
import crypto from 'node:crypto';
import {unzipSync} from 'fflate';
import {open} from 'shapefile';
const root='godot-prototype/data/terrain3d/sicily-native/source-coast-v1/';
if(fs.existsSync(root+'manifest.json'))throw Error('Retain completed source coast masks');
fs.mkdirSync(root,{recursive:true});
const archive=fs.readFileSync('data/geography/source-cache/gshhg.zip');
const sha=b=>crypto.createHash('sha256').update(b).digest('hex');
const catalog=JSON.parse(fs.readFileSync('godot-prototype/data/world-coasts/manifest.json'));
if(sha(archive)!==catalog.archiveSha256)throw Error('Original coastline archive changed');
const zip=unzipSync(archive,{filter:f=>/GSHHS_f_L1\.(shp|dbf)$/.test(f.name)});
function project(lon,lat){const p=lat*Math.PI/180,p0=41.5*Math.PI/180,dl=(lon-13.5)*Math.PI/180,c=Math.acos(Math.max(-1,Math.min(1,Math.sin(p0)*Math.sin(p)+Math.cos(p0)*Math.cos(p)*Math.cos(dl)))),k=c<1e-10?1:c/Math.sin(c);return [6371.0088*k*Math.cos(p)*Math.sin(dl),-6371.0088*k*(Math.cos(p0)*Math.sin(p)-Math.sin(p0)*Math.cos(p)*Math.cos(dl))];}
function simplify(p,t=.018){if(p.length<3)return p;const a=p[0],b=p.at(-1),dx=b[0]-a[0],dy=b[1]-a[1];let best=0,k=0;for(let i=1;i<p.length-1;i++){const u=Math.max(0,Math.min(1,((p[i][0]-a[0])*dx+(p[i][1]-a[1])*dy)/(dx*dx+dy*dy||1))),d=Math.hypot(p[i][0]-a[0]-u*dx,p[i][1]-a[1]-u*dy);if(d>best){best=d;k=i;}}return best>t?[...simplify(p.slice(0,k+1),t).slice(0,-1),...simplify(p.slice(k),t)]:[a,b];}
const origin=project(15.305,37.854),rings=[];
const source=await open(zip['GSHHS_shp/f/GSHHS_f_L1.shp'].buffer,zip['GSHHS_shp/f/GSHHS_f_L1.dbf'].buffer);
while(true){const row=await source.read();if(row.done)break;const g=row.value.geometry;if(!g)continue;for(const poly of g.type==='MultiPolygon'?g.coordinates:[g.coordinates])for(const ring of poly){let west=180,east=-180,south=90,north=-90;for(const p of ring){west=Math.min(west,p[0]);east=Math.max(east,p[0]);south=Math.min(south,p[1]);north=Math.max(north,p[1]);}if(west<11||east>16||south<36||north>39)continue;
 const p=simplify(ring.map(p=>project(...p))),rounded=[p[0]];for(let i=1;i<p.length;i++){const a=p[i-1],b=p[i];rounded.push(a.map((v,j)=>v*.75+b[j]*.25),a.map((v,j)=>v*.25+b[j]*.75));}rounded.push(p.at(-1));
 const local=rounded.map(p=>p.map((v,j)=>(Math.fround(v)-origin[j])*1000));
 if(!local.some(p=>p[0]>-12000&&p[0]<12000&&p[1]>-12000&&p[1]<12000))continue;
 rings.push({sourceId:row.value.properties.id??row.value.properties.ID,sourceBounds:[west,south,east,north],points:local});
}}
if(!rings.some(r=>r.sourceBounds[0]<13&&r.sourceBounds[2]>15))throw Error('Original Sicily ring missing');
const size=2048,spacing=8,start=-8192,mask=Buffer.alloc(size*size);
for(let y=0;y<size;y++){const z=start+y*spacing;for(const ring of rings){const xs=[],p=ring.points;for(let i=0,j=p.length-1;i<p.length;j=i++){const a=p[j],b=p[i];if((a[1]>z)!==(b[1]>z))xs.push(a[0]+(z-a[1])*(b[0]-a[0])/(b[1]-a[1]));}xs.sort((a,b)=>a-b);for(let i=0;i+1<xs.length;i+=2){const first=Math.max(0,Math.ceil((xs[i]-start)/spacing)),last=Math.min(size,Math.ceil((xs[i+1]-start)/spacing));if(last>first)mask.fill(255,y*size+first,y*size+last);}}}
fs.writeFileSync(root+'rings.json',JSON.stringify({originLonLat:[15.305,37.854],rings}));fs.writeFileSync(root+'land.r8',mask);
for(const name of ['GSHHG-LICENSE.TXT','GSHHG-COPYING.LESSERv3'])fs.copyFileSync('godot-prototype/data/world-coasts/'+name,root+name);
fs.writeFileSync(root+'manifest.json',JSON.stringify({archiveSha256:sha(archive),catalogSha256:sha(fs.readFileSync('godot-prototype/data/world-coasts/manifest.json')),ringCount:rings.length,width:size,height:size,spacingMetres:spacing,startMetres:[start,start],maskSha256:sha(mask),ringsSha256:sha(fs.readFileSync(root+'rings.json')),scope:'Original GSHHG coastline archive and identical 18 m simplification / corner rounding / float32 segment points. Closed-ring even-odd scan conversion prevents endpoint-normal wedges. Includes original nearby Sicily islets. Grid nodes, no half-pixel shift.'},null,2));console.log('SICILY_SOURCE_COAST_MASK',rings.length,sha(mask));
