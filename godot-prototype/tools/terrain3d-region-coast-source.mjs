import fs from 'node:fs/promises';
import crypto from 'node:crypto';
import {fromUrl} from 'geotiff';
const configPath=process.argv[2];if(!configPath)throw Error('Pass an explicit bounded build config');
const config=JSON.parse(await fs.readFile(configPath)),root=config.output.replace('res://','godot-prototype/')+'source/';
try{await fs.access(root+'manifest.json');throw Error('Retain completed source crops');}catch(e){if(e.code!=='ENOENT')throw e;}
await fs.mkdir(root,{recursive:true});
const sha=b=>crypto.createHash('sha256').update(b).digest('hex'),bounds=config.sourceBounds,layers=[];
for(let lat=Math.floor(bounds.south);lat<Math.ceil(bounds.north);lat++)for(let lon=Math.floor(bounds.west);lon<Math.ceil(bounds.east);lon++){
 const tile=`${lat>=0?'N':'S'}${String(Math.abs(lat)).padStart(2,'0')}_00_${lon>=0?'E':'W'}${String(Math.abs(lon)).padStart(3,'0')}_00`,name=`Copernicus_DSM_COG_10_${tile}_DEM`,url=`https://copernicus-dem-30m.s3.amazonaws.com/${name}/${name}.tif`;
 const image=await (await fromUrl(url)).getImage(),keys=image.getGeoKeys(),origin=image.getOrigin(),step=image.getResolution();
 if(keys.GeographicTypeGeoKey!==4326||keys.GTRasterTypeGeoKey!==2)throw Error('Expected original WGS84 point lattice');
 const window=[Math.max(0,Math.floor((bounds.west-origin[0])/step[0])),Math.max(0,Math.floor((bounds.north-origin[1])/step[1])),Math.min(image.getWidth(),Math.ceil((bounds.east-origin[0])/step[0])+1),Math.min(image.getHeight(),Math.ceil((bounds.south-origin[1])/step[1])+1)];
 const values=Float32Array.from(await image.readRasters({window,interleave:true}));
 if(values.some(v=>!Number.isFinite(v)||v< -1000||v>10000))throw Error('Invalid source samples');
 const bytes=Buffer.from(values.buffer),id=tile.replaceAll('_00','').replaceAll('_','');await fs.writeFile(root+id+'.bin',bytes);
 layers.push({id,url,path:config.output+'source/'+id+'.bin',sha256:sha(bytes),width:window[2]-window[0],height:window[3]-window[1],firstSampleLonLat:[origin[0]+window[0]*step[0],origin[1]+window[1]*step[1]],pixelStepLonLat:step.slice(0,2),window,sourceDimensions:[image.getWidth(),image.getHeight()],geoKeys:keys});
 console.log('REGION_SOURCE_CROPPED',config.id,id,bytes.length);
}
await fs.writeFile(root+'manifest.json',JSON.stringify({schemaVersion:1,accessedUTC:new Date().toISOString(),source:'Original Copernicus GLO-30 point samples, same dataset as original campaign',bounds,layers,configSha256:sha(await fs.readFile(configPath)),scope:'Modern DSM; native 8 m interpolation adds no measured detail. Authored shore/submerged grading is recorded separately.'},null,2)+'\n');
await fs.writeFile(root+'ATTRIBUTION.txt',(await fs.readFile('godot-prototype/data/terrain3d/sicily-native/taormina-v1/source/ATTRIBUTION.txt','utf8')).replace('Accessed 7 December 2026.','Source crop access timestamps are recorded in manifest.json.').replace('Sicily derivative',config.name+' derivative'));
