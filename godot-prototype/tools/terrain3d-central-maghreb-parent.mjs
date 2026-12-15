import fs from 'node:fs';
import crypto from 'node:crypto';
import {coordinates,westernSources} from './terrain3d-western-africa-sources.mjs';
const base='godot-prototype/',out=base+'data/terrain3d/native-regions/central-maghreb-parent-v1/',temp='.runtime/terrain3d/central-maghreb-parent-';
if(fs.existsSync(out+'manifest.json')||fs.existsSync(out+'stage.json'))throw Error('Retain completed central Maghreb parent');
const source=westernSources(),geo=coordinates([1.7,35.4]),size=4096,height=new Float32Array(size*size),control=Buffer.alloc(size*size*4),counts={},samples=[];
const bits=JSON.parse(fs.readFileSync(temp+'control-bits.json'));let land=0,minimum=Infinity,maximum=-Infinity;
for(let y=0;y<size;y++)for(let x=0;x<size;x++){
 const i=y*size+x,p=[-204800+x*100,-204800+y*100],[lon,lat]=geo(...p),s=source.sample(lon,lat);height[i]=s.height;counts[s.source]=(counts[s.source]??0)+1;
 if(!Number.isFinite(s.height))throw Error('Nonfinite source terrain');
 const c=s.land?((s.height>120?bits.rock:bits.sand)|bits.grassOverlay|(Math.round(source.wet(lon,lat)*255)*bits.blendUnit))>>>0:bits.rock;control.writeUInt32LE(c,i*4);if(s.land)land++;
 minimum=Math.min(minimum,s.height);maximum=Math.max(maximum,s.height);if(x%63===0&&y%63===0)samples.push([...p,height[i]]);
}
fs.mkdirSync(out,{recursive:true});fs.writeFileSync(out+'lakes.json',JSON.stringify({frameOriginLonLat:[1.7,35.4],lakes:[],scope:'Original western-coverage census contains no original lakes in this window; no lake is introduced.'},null,2)+'\n');
const censusPath=base+'evidence/terrain3d/native-central-maghreb/western-coverage-census-v1.json',census=JSON.parse(fs.readFileSync(censusPath)).candidates.find(c=>c.id==='central_maghreb');
if(census.records.length||census.sourceRivers.length||census.lakes.length)throw Error('Original empty central-window census changed');
for(const p of [censusPath,out+'lakes.json',base+'tools/terrain3d-central-maghreb-parent.mjs',base+'tools/terrain3d-central-maghreb-parent.gd'])source.sources['res://'+p.slice(base.length)]=crypto.createHash('sha256').update(fs.readFileSync(p)).digest('hex');
fs.writeFileSync(temp+'target.bin',Buffer.from(height.buffer));fs.writeFileSync(temp+'control.bin',control);
const stage={schemaVersion:1,id:'central_maghreb',frameOriginLonLat:[1.7,35.4],metresPerRenderUnit:1,spacingMetres:100,nativeRegionSize:1024,imageSize:[size,size],startMetres:[-204800,-204800],nativeDirectory:'res://data/terrain3d/native-regions/central-maghreb-parent-v1/regions',sources:source.sources,sourcePrecedence:['original_ordered_african_scopes','original_hispania_scope','original_global_mask_verified_water_only'],sourceCounts:counts,landPixels:land,heightRangeMetres:[minimum,maximum],verificationSamples:samples,auditedAfricaRegions:source.names.filter(n=>n.startsWith('africa_')),auditedHispania:true,lakeData:'res://data/terrain3d/native-regions/central-maghreb-parent-v1/lakes.json',regionCutover:false,scope:'Original scoped near/far triangular placement relief, degree-edge morph, original land masks and ordered African/Iberian habitat. Original global-mask water only outside active sources; no unverified source land fallback. Native 100 m regridding, no measured marine relief or campaign publication.'};
fs.writeFileSync(temp+'stage.json',JSON.stringify(stage,null,2)+'\n');console.log('CENTRAL_MAGHREB_PARENT_AUTHORED',counts,'land',land,'range',stage.heightRangeMetres);
