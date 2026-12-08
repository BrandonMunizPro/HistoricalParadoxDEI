import fs from 'node:fs/promises';
import crypto from 'node:crypto';
import {fromUrl} from 'geotiff';
const root='godot-prototype/data/terrain3d/native-regions/calabria-strait-v1/source/';
try{await fs.access(root+'manifest.json');throw Error('Retain completed source crops');}catch(e){if(e.code!=='ENOENT')throw e;}
await fs.mkdir(root,{recursive:true});
const sha=b=>crypto.createHash('sha256').update(b).digest('hex'),bounds={west:15.35,east:15.95,south:37.85,north:38.4},layers=[];
for(const lat of [37,38]){
 const name=`Copernicus_DSM_COG_10_N${lat}_00_E015_00_DEM`,url=`https://copernicus-dem-30m.s3.amazonaws.com/${name}/${name}.tif`;
 const image=await (await fromUrl(url)).getImage(),keys=image.getGeoKeys(),origin=image.getOrigin(),step=image.getResolution();
 if(keys.GeographicTypeGeoKey!==4326||keys.GTRasterTypeGeoKey!==2)throw Error('Expected original WGS84 point lattice');
 const window=[Math.max(0,Math.floor((bounds.west-origin[0])/step[0])),Math.max(0,Math.floor((bounds.north-origin[1])/step[1])),Math.min(image.getWidth(),Math.ceil((bounds.east-origin[0])/step[0])+1),Math.min(image.getHeight(),Math.ceil((bounds.south-origin[1])/step[1])+1)];
 const values=Float32Array.from(await image.readRasters({window,interleave:true}));
 if(values.some(v=>!Number.isFinite(v)||v< -1000||v>10000))throw Error('Invalid DEM samples');
 const bytes=Buffer.from(values.buffer),id=`N${lat}E15`;await fs.writeFile(root+id+'.bin',bytes);
 layers.push({id,url,path:'res://'+root.replace('godot-prototype/','')+id+'.bin',sha256:sha(bytes),width:window[2]-window[0],height:window[3]-window[1],firstSampleLonLat:[origin[0]+window[0]*step[0],origin[1]+window[1]*step[1]],pixelStepLonLat:step.slice(0,2),window,sourceDimensions:[image.getWidth(),image.getHeight()],geoKeys:keys});
 console.log('SOUTH_SOURCE_CROPPED',id,bytes.length);
}
await fs.writeFile(root+'manifest.json',JSON.stringify({schemaVersion:1,accessedUTC:new Date().toISOString(),source:'Original Copernicus GLO-30 point samples, same dataset as the original campaign',bounds,layers,scope:'Modern DSM source crops. Native 8 m interpolation does not add measured source detail; authored shoreline/bathymetric presentation is recorded separately.'},null,2)+'\n');
const attribution=await fs.readFile('godot-prototype/data/terrain3d/sicily-native/taormina-v1/source/ATTRIBUTION.txt','utf8');
await fs.writeFile(root+'ATTRIBUTION.txt',attribution.replace('Accessed 7 December 2026.','Source crop access timestamps are recorded in manifest.json.').replace('Sicily derivative','Calabria Strait derivative'));
