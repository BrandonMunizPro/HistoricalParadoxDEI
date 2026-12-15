import fs from 'node:fs';
import crypto from 'node:crypto';
import {coordinates,westernSources} from './terrain3d-western-africa-sources.mjs';
const c=JSON.parse(fs.readFileSync(process.argv[2])),source=westernSources(),geo=coordinates(c.frameOriginLonLat),bytes=Buffer.alloc(c.imageSize[0]*c.imageSize[1]);
for(let y=0;y<c.imageSize[1];y++)for(let x=0;x<c.imageSize[0];x++)bytes[y*c.imageSize[0]+x]=Math.round(source.wet(...geo(c.startMetres[0]+x*8,c.startMetres[1]+y*8))*255);
fs.writeFileSync('.runtime/terrain3d/'+c.id+'-wet.r8',bytes);console.log('ORIGINAL_WESTERN_AFRICA_FINE_HABITAT',c.id,bytes.length,crypto.createHash('sha256').update(bytes).digest('hex'));
