import fs from 'node:fs';
import crypto from 'node:crypto';
const base='godot-prototype/',out=base+'data/terrain3d/native-regions/italy-central-presentation-v4/manifest.json';
if(fs.existsSync(out))throw Error('Retain completed presentation manifests; use another revision');
const sources={},bind=p=>{const bytes=fs.readFileSync(base+p),text=/\.(gd|gdshader|gdshaderinc|json|tres)$/.test(p);sources['res://'+p]={sha256:crypto.createHash('sha256').update(text?bytes.toString('utf8').replace(/\r\n/g,'\n'):bytes).digest('hex'),encoding:text?'utf8-lf':'raw'};};
for(const p of Object.keys(JSON.parse(fs.readFileSync(base+'data/terrain3d/sicily-native/detail-v4/manifest.json')).sources))bind(p.replace('res://',''));
for(const p of ['native_region_map.gd','native_region_details.gd','native_region_city.gd','terrain_world_roma_detail.gd','data/terrain3d/native-regions/italy_central-v1/manifest.json','data/terrain3d/native-regions/italy-central-details-v2/manifest.json','data/terrain3d/native-regions/ostia-native-coast-v2/manifest.json'])bind(p);
for(const name of ['roma-v3','ostia-v1','aricia-v1']){const p='data/terrain3d/italy-details/'+name+'/manifest.json',m=JSON.parse(fs.readFileSync(base+p));bind(p);bind(m.actorScene.replace('res://',''));}
const rad=Math.PI/180,phi0=41.5*rad;
const settlements=JSON.parse(fs.readFileSync(base+'data/settlement-presentation.json')).records.filter(r=>{
 const phi=r.lat*rad,dl=(r.lon-13.5)*rad,c=Math.acos(Math.max(-1,Math.min(1,Math.sin(phi0)*Math.sin(phi)+Math.cos(phi0)*Math.cos(phi)*Math.cos(dl)))),k=c<1e-10?1:c/Math.sin(c);
 const x=6371008.8*k*Math.cos(phi)*Math.sin(dl),z=-6371008.8*k*(Math.cos(phi0)*Math.sin(phi)-Math.sin(phi0)*Math.cos(phi)*Math.cos(dl));return x>=-204800&&x<204800&&z>=-204800&&z<204800;
});
fs.mkdirSync(out.slice(0,out.lastIndexOf('/')),{recursive:true});
fs.writeFileSync(out,JSON.stringify({schemaVersion:1,status:'native_regional_presentation',regionCutover:false,frameOriginLonLat:[13.5,41.5],metresPerRenderUnit:1,settlements,sources,scope:'Central Italian native rendering window; canonical original identities, neutral layouts, frozen original Roma/Ostia/Aricia actors, original scenery/hydrology, source relief and native plugin ground/ocean. Local 25 m derivatives use recorded source coverage; parent elsewhere. No gameplay state fork or regional-live certification.'},null,2)+'\n');
console.log('NATIVE_REGION_PRESENTATION',settlements.length,'identities',Object.keys(sources).length,'bindings');
