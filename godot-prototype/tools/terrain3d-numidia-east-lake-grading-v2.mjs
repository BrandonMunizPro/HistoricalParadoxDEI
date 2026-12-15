import fs from 'node:fs';
import {rasterLake} from './terrain3d-lake-raster.mjs';
const b='godot-prototype/',m=JSON.parse(fs.readFileSync(b+'data/terrain3d/native-regions/numidia-east-parent-v3/lakes.json')),c=JSON.parse(fs.readFileSync(b+'data/terrain3d/native-regions/numidia-east-lake-v2/build-config.json'));
if(m.lakes.length!==1||m.lakes[0].waterLevelMetres!==2)throw Error('Original lake identity/level changed');
const a=new Float32Array(c.imageSize[0]*c.imageSize[1]),r=rasterLake(m.lakes[0],...c.imageSize,c.startMetres,8);let water=0,bank=0;
for(let i=0;i<a.length;i++){const d=r.distances.get(i)??150;if(r.mask[i]){a[i]=d+1;water++;}else if(d<150){a[i]=-d-1;bank++;}}
fs.writeFileSync('.runtime/terrain3d/numidia-east-lake-grading-v2.rf',Buffer.from(a.buffer));console.log('ORIGINAL_EASTERN_NUMIDIA_LAKE_GRADING',water,bank);
