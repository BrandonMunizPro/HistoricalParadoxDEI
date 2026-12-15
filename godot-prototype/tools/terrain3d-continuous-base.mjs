import fs from 'node:fs';
import crypto from 'node:crypto';
import {PNG} from 'pngjs';

// Additive, metre-native campaign substrate. Existing regional receipts are inputs,
// never rewritten. The sparse overview and close tiles use the same source policy.
const base='godot-prototype/',out=base+'data/terrain3d/continuous-base/v1/';
const read=p=>JSON.parse(fs.readFileSync(base+p));
const sha=p=>crypto.createHash('sha256').update(fs.readFileSync(base+p)).digest('hex');
if(fs.existsSync(out+'stage.json')||fs.existsSync(out+'manifest.json'))throw Error('Retain existing continuous base; use a new revision');
const sources={},bind=p=>{sources['res://'+p]=sha(p);return p;};
const layers=[];
function layer(m,p,multiplier){const b=fs.readFileSync(base+bind(p));layers.push({...m,values:new Float32Array(b.buffer,b.byteOffset,b.length/4),multiplier});}
const world=read(bind('data/world.json'));layer(world.tiles[0],world.tiles[0].heights,1.5);
const italy=read(bind('data/regional/manifest.json'));layer(italy,italy.heights,1000);
const inventory=read('../docs/terrain3d/migration-inventory.json');bind('../docs/terrain3d/migration-inventory.json');
// Match terrain_world_area_sources.catalog's established group/name ordering.
const names={hispania:'Spain and Portugal',gaul:'Gaul and France',britannia:'Britain and Ireland',alpine:'Alpine arc',balkans:'Balkans and Greece',europe_central:'Central Europe',europe_northwest:'Northwest Europe',europe_northeast:'Northeast Europe',mediterranean_islands:'Mediterranean islands',egypt:'Egypt and Nile delta',africa_maghreb_west:'Western Maghreb',africa_maghreb_east:'Eastern Maghreb and Carthage',africa_tripolitania:'Tripolitania',africa_cyrenaica:'Cyrenaica',africa_sahara_west:'Western Sahara',africa_sahara_central:'Central Sahara',africa_nubia:'Nubia and northeast Africa'};
const group=id=>id.startsWith('africa_')||id==='egypt'?1:(['hispania','gaul','britannia','alpine','balkans','europe_central','europe_northwest','europe_northeast','mediterranean_islands'].includes(id)?0:2);
const title=id=>names[id]??id.replaceAll('_',' ').replace(/\b\w/g,c=>c.toUpperCase());
const sections=inventory.physicalSections.map(s=>s.section).sort((a,b)=>group(a)-group(b)||title(a).localeCompare(title(b)));
for(const id of sections){const m=read(bind(`data/${id}/manifest.json`));layer(m,`data/${id}/source-metres.bin`,1.5);}
const land=PNG.sync.read(fs.readFileSync(base+bind('data/global/land.png')));
const italyLand=PNG.sync.read(fs.readFileSync(base+bind('data/regional/land.png')));
const eco=PNG.sync.read(fs.readFileSync(base+bind('data/global/ecology.png')));
bind('terrain_world_area_sources.gd');bind('campaign_continuous_sources.gd');bind('tools/terrain3d-continuous-base.mjs');
const contains=(b,lon,lat)=>lon>=b.west&&lon<=b.east&&lat>=b.south&&lat<=b.north;
function grid(l,lon,lat){const b=l.bounds,x=Math.max(0,Math.min(l.width-1.000001,(lon-b.west)/(b.east-b.west)*(l.width-1))),y=Math.max(0,Math.min(l.height-1.000001,(b.north-lat)/(b.north-b.south)*(l.height-1))),i=Math.floor(x),j=Math.floor(y),u=x-i,v=y-j,w=l.width,h=l.values;return ((h[j*w+i]*(1-u)+h[j*w+i+1]*u)*(1-v)+(h[(j+1)*w+i]*(1-u)+h[(j+1)*w+i+1]*u)*v)*l.multiplier;}
const smooth=v=>{const t=Math.max(0,Math.min(1,v/.25));return t*t*(3-2*t);};
function height(lon,lat){let h=grid(layers[0],lon,lat);for(let i=1;i<layers.length;i++){const l=layers[i],b=l.bounds;if(contains(b,lon,lat)){const t=smooth(Math.min(lon-b.west,b.east-lon,lat-b.south,b.north-lat));h+=(grid(l,lon,lat)-h)*t;}}return Math.max(1,h);}
function pixel(im,x,y){return im.data[(Math.max(0,Math.min(im.height-1,Math.round(y)))*im.width+Math.max(0,Math.min(im.width-1,Math.round(x))))*4];}
function isLand(lon,lat){if(!contains({west:-12,east:75,south:12,north:62},lon,lat))return false;if(contains({west:6,east:20,south:35,north:49},lon,lat))return pixel(italyLand,(lon-6)*512,(49-lat)*512)>127;return pixel(land,(lon+12)/87*(land.width-1),(62-lat)/50*(land.height-1))>127;}
const rad=Math.PI/180,R=6371008.8,f0=41.5*rad;
function project(lon,lat){const f=lat*rad,dl=(lon-13.5)*rad,c=Math.acos(Math.max(-1,Math.min(1,Math.sin(f0)*Math.sin(f)+Math.cos(f0)*Math.cos(f)*Math.cos(dl)))),k=c<1e-10?1:c/Math.sin(c);return [R*k*Math.cos(f)*Math.sin(dl),-R*k*(Math.cos(f0)*Math.sin(f)-Math.sin(f0)*Math.cos(f)*Math.cos(dl))];}
function geo(x,z){const n=-z,rho=Math.hypot(x,n);if(rho<1e-8)return [13.5,41.5];const c=rho/R;return [(13.5*rad+Math.atan2(x*Math.sin(c),rho*Math.cos(f0)*Math.cos(c)-n*Math.sin(f0)*Math.sin(c)))/rad,Math.asin(Math.cos(c)*Math.sin(f0)+n*Math.sin(c)*Math.cos(f0)/rho)/rad];}
const edge=[];for(let i=0;i<=128;i++){const f=i/128;for(const p of [[-12+87*f,12],[-12+87*f,62],[-12,12+50*f],[75,12+50*f]])edge.push(project(...p));}
const spacing=6400,start=edge[0].map((_,i)=>Math.floor(Math.min(...edge.map(p=>p[i]))/spacing)*spacing-spacing*2),end=edge[0].map((_,i)=>Math.ceil(Math.max(...edge.map(p=>p[i]))/spacing)*spacing+spacing*2);
const width=Math.round((end[0]-start[0])/spacing)+1,heightCount=Math.round((end[1]-start[1])/spacing)+1,heights=new Float32Array(width*heightCount),samples=[];
for(let y=0;y<heightCount;y++)for(let x=0;x<width;x++){const [lon,lat]=geo(start[0]+x*spacing,start[1]+y*spacing);const h=isLand(lon,lat)?height(lon,lat):-80;heights[y*width+x]=h;if(x%47===0&&y%47===0)samples.push([x,y,h,lon,lat]);}
fs.mkdirSync(out,{recursive:true});fs.writeFileSync(out+'overview-height.bin',Buffer.from(heights.buffer));
sources['res://data/terrain3d/continuous-base/v1/overview-height.bin']=sha('data/terrain3d/continuous-base/v1/overview-height.bin');
const records=read(bind('data/settlement-presentation.json')).records;
const stage={schemaVersion:1,id:'continuous-campaign-base-v1',metresPerRenderUnit:1,frameOriginLonLat:[13.5,41.5],bounds:{west:-12,east:75,south:12,north:62},overviewSpacingMetres:spacing,overviewStartMetres:start,overviewImageSize:[width,heightCount],nativeSpacingMetres:100,nativeRegionSize:256,nativeWindowNodes:512,sourceSections:sections,sources,verificationSamples:samples,settlementIdentities:records.map(r=>({id:r.id,lon:r.lon,lat:r.lat,approved:r.approved})),regionCutover:false,scope:'Whole-map visual substrate from original height sources and masks, shared metre grid and private authority. Sparse derived overview; bounded native 100 m close window. Fine regional scenes remain separate verified detail presentations pending shared ownership. No gameplay publication or shore/contact parity claim.'};
fs.writeFileSync(out+'stage.json',JSON.stringify(stage,null,2)+'\n');
console.log(JSON.stringify({overviewNodes:heights.length,imageSize:[width,heightCount],sections:sections.length,identities:records.length,samples:samples.length}));
