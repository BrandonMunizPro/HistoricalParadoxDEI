import fs from 'node:fs/promises';
import path from 'node:path';
import crypto from 'node:crypto';
import {fromUrl} from 'geotiff';
const root=path.resolve('godot-prototype/data/terrain3d/landmarks/etna-v1/source');
const hash=b=>crypto.createHash('sha256').update(b).digest('hex');
await fs.mkdir(root,{recursive:true});
try{await fs.access(path.join(root,'manifest.json'));throw Error('Source manifest exists; retain it or use a new revision');}catch(e){if(e.code!=='ENOENT')throw e;}
const layers=[];
for(const longitude of [14,15]){
 const id=`N37E${longitude}`;
 const name=`Copernicus_DSM_COG_10_N37_00_E0${longitude}_00_DEM`;
 const url=`https://copernicus-dem-30m.s3.amazonaws.com/${name}/${name}.tif`;
 const tif=await fromUrl(url);const image=await tif.getImage(0);
 const keys=image.getGeoKeys(),origin=image.getOrigin(),resolution=image.getResolution();
 if(keys.GeographicTypeGeoKey!==4326)throw Error('Unexpected geographic CRS');
 const west=Math.max(longitude,14.84),east=Math.min(longitude+1,15.16),south=37.58,north=37.92;
 const x0=Math.max(0,Math.floor((west-origin[0])/resolution[0]));
 const x1=Math.min(image.getWidth(),Math.ceil((east-origin[0])/resolution[0])+1);
 const y0=Math.max(0,Math.floor((north-origin[1])/resolution[1]));
 const y1=Math.min(image.getHeight(),Math.ceil((south-origin[1])/resolution[1])+1);
 const raster=await image.readRasters({window:[x0,y0,x1,y1],interleave:true});
 const values=Float32Array.from(raster);
 for(const value of values)if(!Number.isFinite(value)||value< -1000||value>10000)throw Error('Invalid/nodata elevation in crop');
 const bytes=Buffer.from(values.buffer);
 await fs.writeFile(path.join(root,id+'.bin'),bytes);
 const centerOffset=keys.GTRasterTypeGeoKey===1?.5:0;
 layers.push({id,url,path:`res://data/terrain3d/landmarks/etna-v1/source/${id}.bin`,sha256:hash(bytes),width:x1-x0,height:y1-y0,
  firstSampleLonLat:[origin[0]+(x0+centerOffset)*resolution[0],origin[1]+(y0+centerOffset)*resolution[1]],
  pixelStepLonLat:resolution.slice(0,2),rasterTypeGeoKey:keys.GTRasterTypeGeoKey,window:[x0,y0,x1,y1],sourceDimensions:[image.getWidth(),image.getHeight()],geoKeys:keys});
 console.log(JSON.stringify({id,width:x1-x0,height:y1-y0,bytes:bytes.length,sha256:hash(bytes)}));
}
const manifest={schemaVersion:1,source:'Copernicus GLO-30 Public, original-resolution cropped samples; same dataset used by existing regional imports',accessedUTC:new Date().toISOString(),layers,heightUnits:'metres',horizontalCRS:'EPSG:4326',notice:'Modern DSM includes vegetation and structures; not an ancient bare-earth reconstruction. Raw samples retained; geographic render derivative applies the existing 1.5 height presentation and explicit parent-edge blend.',attribution:'Copernicus DEM GLO-30. © DLR e.V. 2010-2014 and © Airbus Defence and Space GmbH 2014-2018. Data accessed via the AWS Open Data registry.',licenseURL:'https://copernicus-dem-30m.s3.amazonaws.com/readme.html'};
await fs.writeFile(path.join(root,'manifest.json'),JSON.stringify(manifest,null,2)+'\n');
