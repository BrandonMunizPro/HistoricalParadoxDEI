import fs from 'node:fs';
import crypto from 'node:crypto';
import {unzipSync} from 'fflate';
import {open} from 'shapefile';
const configPath=process.argv[2];if(!configPath)throw Error('Pass a bounded build config');
const config=JSON.parse(fs.readFileSync(configPath)),root=config.output.replace('res://','godot-prototype/')+'coast/';
if(fs.existsSync(root+'manifest.json'))throw Error('Retain completed coast masks');
fs.mkdirSync(root,{recursive:true});
const sha=b=>crypto.createHash('sha256').update(b).digest('hex'),archive=fs.readFileSync('data/geography/source-cache/gshhg.zip'),catalog=JSON.parse(fs.readFileSync('godot-prototype/data/world-coasts/manifest.json'));
if(sha(archive)!==catalog.archiveSha256)throw Error('Original coast archive changed');
function project(lon,lat){const p=lat*Math.PI/180,p0=41.5*Math.PI/180,dl=(lon-13.5)*Math.PI/180,c=Math.acos(Math.max(-1,Math.min(1,Math.sin(p0)*Math.sin(p)+Math.cos(p0)*Math.cos(p)*Math.cos(dl)))),k=c<1e-10?1:c/Math.sin(c);return [6371.0088*k*Math.cos(p)*Math.sin(dl),-6371.0088*k*(Math.cos(p0)*Math.sin(p)-Math.sin(p0)*Math.cos(p)*Math.cos(dl))];}
function simplify(p,t=.018){if(p.length<3)return p;const a=p[0],b=p.at(-1),dx=b[0]-a[0],dy=b[1]-a[1];let best=0,k=0;for(let i=1;i<p.length-1;i++){const u=Math.max(0,Math.min(1,((p[i][0]-a[0])*dx+(p[i][1]-a[1])*dy)/(dx*dx+dy*dy||1))),d=Math.hypot(p[i][0]-a[0]-u*dx,p[i][1]-a[1]-u*dy);if(d>best){best=d;k=i;}}return best>t?[...simplify(p.slice(0,k+1),t).slice(0,-1),...simplify(p.slice(k),t)]:[a,b];}
function packRun(run){const p=simplify(run.map(p=>project(...p))),rounded=[p[0]];for(let i=1;i<p.length;i++){const a=p[i-1],b=p[i];rounded.push(a.map((v,j)=>v*.75+b[j]*.25),a.map((v,j)=>v*.25+b[j]*.75));}rounded.push(p.at(-1));return rounded;}
function originalPackedRing(ring){
 const result=[];let run=[];
 // Mainland runs leave the original campaign bounds. Use the identical run
 // endpoints before simplification; simplifying all Eurasia changes local points.
 for(let i=1;i<ring.length;i++){const a=ring[i-1],b=ring[i],valid=Math.max(a[0],b[0])>=-12&&Math.min(a[0],b[0])<=75&&Math.max(a[1],b[1])>=12&&Math.min(a[1],b[1])<=62&&Math.abs(a[0]-b[0])<2&&Math.abs(a[1]-b[1])<2;
  if(valid){if(!run.length)run.push(a);run.push(b);}else{if(run.length){for(const p of packRun(run))result.push(p);run=[];}result.push(project(...a),project(...b));}
 }if(run.length)for(const p of packRun(run))result.push(p);return result;
}
const origin=project(...config.frameOriginLonLat),start=config.startMetres,size=config.imageSize,spacing=config.spacingMetres,rings=[];
// Clip after the original simplification, rounding and float32 packing. The
// artificial closure is outside the native window and cannot become a coast.
function clip(points,axis,bound,greater){const out=[];for(let i=0,j=points.length-1;i<points.length;j=i++){const a=points[j],b=points[i],insideA=greater?a[axis]>=bound:a[axis]<=bound,insideB=greater?b[axis]>=bound:b[axis]<=bound;if(insideA!==insideB){const t=(bound-a[axis])/(b[axis]-a[axis]);out.push(a.map((v,k)=>v+(b[k]-v)*t));}if(insideB)out.push(b);}return out;}
const zip=unzipSync(archive,{filter:f=>/GSHHS_f_L1\.(shp|dbf)$/.test(f.name)}),source=await open(zip['GSHHS_shp/f/GSHHS_f_L1.shp'].buffer,zip['GSHHS_shp/f/GSHHS_f_L1.dbf'].buffer);
while(true){const row=await source.read();if(row.done)break;const g=row.value.geometry;if(!g)continue;for(const poly of g.type==='MultiPolygon'?g.coordinates:[g.coordinates])for(const ring of poly){let west=180,east=-180,south=90,north=-90;for(const p of ring){west=Math.min(west,p[0]);east=Math.max(east,p[0]);south=Math.min(south,p[1]);north=Math.max(north,p[1]);}if(east<config.sourceBounds.west-.2||west>config.sourceBounds.east+.2||north<config.sourceBounds.south-.2||south>config.sourceBounds.north+.2)continue;
 const rounded=originalPackedRing(ring);
 let local=rounded.map(p=>p.map((v,j)=>(Math.fround(v)-origin[j])*1000));
 for(const [axis,bound,greater] of [[0,start[0]-64,true],[0,start[0]+size[0]*spacing+64,false],[1,start[1]-64,true],[1,start[1]+size[1]*spacing+64,false]]){local=clip(local,axis,bound,greater);if(!local.length)break;}
 if(local.length>2)rings.push({sourceId:row.value.properties.id??row.value.properties.ID,sourceBounds:[west,south,east,north],points:local});
}}
if(!rings.length)throw Error('Original closed land rings required');
const mask=Buffer.alloc(size[0]*size[1]);
for(let y=0;y<size[1];y++){const z=start[1]+y*spacing;for(const ring of rings){const xs=[],p=ring.points;for(let i=0,j=p.length-1;i<p.length;j=i++){const a=p[j],b=p[i];if((a[1]>z)!==(b[1]>z))xs.push(a[0]+(z-a[1])*(b[0]-a[0])/(b[1]-a[1]));}xs.sort((a,b)=>a-b);for(let i=0;i+1<xs.length;i+=2){const first=Math.max(0,Math.ceil((xs[i]-start[0])/spacing)),last=Math.min(size[0],Math.ceil((xs[i+1]-start[0])/spacing));if(last>first)mask.fill(255,y*size[0]+first,y*size[0]+last);}}}
fs.writeFileSync(root+'rings.json',JSON.stringify({frameOriginLonLat:config.frameOriginLonLat,rings}));fs.writeFileSync(root+'land.r8',mask);
for(const name of ['GSHHG-LICENSE.TXT','GSHHG-COPYING.LESSERv3'])fs.copyFileSync('godot-prototype/data/world-coasts/'+name,root+name);
fs.writeFileSync(root+'manifest.json',JSON.stringify({schemaVersion:1,frameOriginLonLat:config.frameOriginLonLat,archiveSha256:sha(archive),catalogSha256:sha(fs.readFileSync('godot-prototype/data/world-coasts/manifest.json')),ringCount:rings.length,imageSize:size,spacingMetres:spacing,startMetres:start,maskSha256:sha(mask),ringsSha256:sha(fs.readFileSync(root+'rings.json')),scope:'Original GSHHG closed land rings with identical 18 m simplification, corner rounding and float32 global segment packing. Clip closures lie 64 m outside the native data window. Exact grid-node even-odd scan conversion, no half-pixel shift. Same original run-split source definition; no artificial campaign-edge coasts.'},null,2)+'\n');
console.log('REGION_CLOSED_COAST_MASK',config.id,rings.length,mask.length,sha(mask));
