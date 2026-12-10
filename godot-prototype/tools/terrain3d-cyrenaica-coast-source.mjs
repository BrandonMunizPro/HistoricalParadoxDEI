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
 let image,keys,origin,step,padding=false;
 try{image=await (await fromUrl(url)).getImage();keys=image.getGeoKeys();origin=image.getOrigin();step=image.getResolution();}catch(error){
  if((await fetch(url,{method:'HEAD'})).status!==404)throw error;
  const mask=await fs.readFile(config.output.replace('res://','godot-prototype/')+'coast/land.r8');let landSamples=0;
  const rad=Math.PI/180,R=6371.0088,f0=41.5*rad;
  function project(lon,lat){const f=lat*rad,dl=(lon-13.5)*rad,c=Math.acos(Math.max(-1,Math.min(1,Math.sin(f0)*Math.sin(f)+Math.cos(f0)*Math.cos(f)*Math.cos(dl)))),k=c<1e-10?1:c/Math.sin(c);return [R*k*Math.cos(f)*Math.sin(dl),-R*k*(Math.cos(f0)*Math.sin(f)-Math.sin(f0)*Math.cos(f)*Math.cos(dl))];}
  const center=project(...config.frameOriginLonLat);
  for(let y=0;y<config.imageSize[1];y++)for(let x=0;x<config.imageSize[0];x++){if(mask[y*config.imageSize[0]+x]<128)continue;
   const east=center[0]+(config.startMetres[0]+x*8)*.001,north=-center[1]-(config.startMetres[1]+y*8)*.001,rho=Math.hypot(east,north),c=rho/R;
   const glon=(13.5*rad+Math.atan2(east*Math.sin(c),rho*Math.cos(f0)*Math.cos(c)-north*Math.sin(f0)*Math.sin(c)))/rad,glat=Math.asin(Math.cos(c)*Math.sin(f0)+north*Math.sin(c)*Math.cos(f0)/rho)/rad;
   if(glon>=lon&&glon<lon+1&&glat>=lat&&glat<lat+1)landSamples++;
  }
  if(landSamples)throw Error('Missing DEM tile contains original native land: '+tile);
  keys={GeographicTypeGeoKey:4326,GTRasterTypeGeoKey:2};origin=[lon,lat+1];step=[1/3600,-1/3600];padding=true;
  image={getWidth:()=>3600,getHeight:()=>3600,readRasters:async({window:w})=>new Float32Array((w[2]-w[0])*(w[3]-w[1]))};
  console.log('ORIGINAL_MASK_VERIFIED_WATER_ONLY_PADDING',tile,'landSamples=0');
 }
 if(keys.GeographicTypeGeoKey!==4326||keys.GTRasterTypeGeoKey!==2)throw Error('Expected original WGS84 point lattice');
 const window=[Math.max(0,Math.floor((bounds.west-origin[0])/step[0])),Math.max(0,Math.floor((bounds.north-origin[1])/step[1])),Math.min(image.getWidth(),Math.ceil((bounds.east-origin[0])/step[0])+1),Math.min(image.getHeight(),Math.ceil((bounds.south-origin[1])/step[1])+1)];
 const values=Float32Array.from(await image.readRasters({window,interleave:true}));
 if(values.some(v=>!Number.isFinite(v)||v< -1000||v>10000))throw Error('Invalid source samples');
 const bytes=Buffer.from(values.buffer),id=tile.replaceAll('_00','').replaceAll('_','');await fs.writeFile(root+id+'.bin',bytes);
 layers.push({id,url,path:config.output+'source/'+id+'.bin',sha256:sha(bytes),width:window[2]-window[0],height:window[3]-window[1],firstSampleLonLat:[origin[0]+window[0]*step[0],origin[1]+window[1]*step[1]],pixelStepLonLat:step.slice(0,2),window,sourceDimensions:[image.getWidth(),image.getHeight()],geoKeys:keys,...(padding?{waterOnlyPadding:true,httpStatus:404,originalMaskLandSamples:0,scope:"Zero raw placeholders only under original masked water; authored submerged grading, no measured marine elevation or source land fallback"}:{})});
 console.log('REGION_SOURCE_CROPPED',config.id,id,bytes.length);
}
await fs.writeFile(root+'manifest.json',JSON.stringify({schemaVersion:1,accessedUTC:new Date().toISOString(),source:'Original Copernicus GLO-30 point samples, same dataset as original campaign; explicitly recorded absent ocean tiles have original-mask-verified zero placeholders',bounds,layers,configSha256:sha(await fs.readFile(configPath)),scope:'Modern DSM; native 8 m interpolation adds no measured detail. Authored shore/submerged grading is recorded separately.'},null,2)+'\n');
await fs.writeFile(root+'ATTRIBUTION.txt',(await fs.readFile('godot-prototype/data/terrain3d/sicily-native/taormina-v1/source/ATTRIBUTION.txt','utf8')).replace('Accessed 7 December 2026.','Source crop access timestamps are recorded in manifest.json.').replace('Sicily derivative',config.name+' derivative'));
