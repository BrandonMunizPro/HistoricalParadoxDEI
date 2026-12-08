import fs from 'node:fs';
import crypto from 'node:crypto';
const root='godot-prototype/data/terrain3d/native-regions/',out=root+'calabria-strait-v4/manifest.json',source=root+'calabria-strait-v3/manifest.json';
if(fs.existsSync(out))throw Error('Retain completed metadata revisions');
const m=JSON.parse(fs.readFileSync(source));
// The byte-identical stage reuse belongs to the v2 base. V3's local beach is
// an explicit geometry edit; keep the ancestry separate from current geometry.
m.baseStageReuse=m.identicalStageReuse;delete m.identicalStageReuse;
m.previousManifest='res://data/terrain3d/native-regions/calabria-strait-v3/manifest.json';
m.sources[m.previousManifest]=crypto.createHash('sha256').update(fs.readFileSync(source)).digest('hex');
m.metadataRevision=4;m.geometryRevision=3;m.metadataNotice='Metadata-only provenance clarification: stage reuse describes the v2 base; the original Pellaro beach is a v3 native edit. All current native directories, hashes, source heights and cold verification remain unchanged.';
fs.mkdirSync(root+'calabria-strait-v4',{recursive:true});fs.writeFileSync(out,JSON.stringify(m,null,2)+'\n');console.log('SOUTH_FINAL_METADATA native geometry unchanged, revision 3');
