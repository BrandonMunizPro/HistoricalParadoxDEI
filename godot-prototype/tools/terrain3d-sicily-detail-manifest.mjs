import fs from 'node:fs';
import crypto from 'node:crypto';
import {PNG} from 'pngjs';
const base='godot-prototype/',out=base+'data/terrain3d/sicily-native/detail-v6/manifest.json';
if(fs.existsSync(out))throw Error('Retain completed detail manifests; use a new revision');
const sources={},bind=p=>{if(sources['res://'+p])return;const bytes=fs.readFileSync(base+p),text=/\.(gd|gdshader|gdshaderinc|json|tres)$/.test(p);sources['res://'+p]={sha256:crypto.createHash('sha256').update(text?bytes.toString('utf8').replace(/\r\n/g,'\n'):bytes).digest('hex'),encoding:text?'utf8-lf':'raw'};};
for(const p of [
 'sicily_native_map.gd','sicily_native_detail_world.gd','sicily_native_surface.gd','sicily_native_ground_detail.gdshaderinc','native_region_trees.gd',
 'world.gd','regional_scenery.gd','environment_rules.gd','habitat.gd','habitat.gdshaderinc','canopy_assets.gd','vegetation_quality.gd','vegetation_quality.gdshader','vegetation_impostor.gdshader','foliage.gdshader','scenery_fade.gdshaderinc','neutral_settlement.gd',
 'terrain_coordinate_frame.gd','terrain_surface_authority.gd','terrain_placement_bridge.gd','terrain_campaign_materials.gd','terrain_shader_preparation.gd','terrain_campaign_owner_revision.gd','terrain_campaign_revision_set.gd','terrain_instance_source.gd','scenery_buffers.gd','inland_water.gdshader','political_map.gdshaderinc','river_geometry.gd',
 'data/terrain3d/actor-material-review.json','data/environment-presentation.json','data/foundation-settings.json','data/settlement-presentation.json','data/sites.json','data/world.json','data/regional/manifest.json','data/global/ecology.png','data/environment/river-corridors.png','data/egypt/alluvium.png','data/hydrology.json','data/visual/water-ripples.png',
 'data/terrain3d/sicily-native/sicily-original-land.png','data/terrain3d/sicily-native/sicily-v2/manifest.json','data/terrain3d/sicily-native/taormina-v7/manifest.json','data/terrain3d/sicily-native/etna-v2/manifest.json',
 'assets/slice/limestone-scree.png','assets/slice/mediterranean-mosaic.png','assets/environment/arid-ground.png','assets/terrain3d/terrain-assets.tres','demo/data/M_terrain.tres','addons/terrain_3d/extras/shaders/M_ocean.tres','addons/terrain_3d/extras/shaders/ocean_shader.gdshader'])bind(p);
for(const p of fs.readdirSync(base+'assets/terrain3d/').filter(p=>p.endsWith('.res')))bind('assets/terrain3d/'+p);
for(const root of ['assets/vegetation-quality/','assets/regional-vegetation/']){
 bind(root+'impostors.json');
 for(const entry of JSON.parse(fs.readFileSync(base+root+'impostors.json')))bind((entry.root?entry.root.replace('res://',''):root)+entry.name+'-atlas.res');
}
for(const name of ['oak','ash','pine','bark-Color','bark-NormalGL','bark-Roughness'])bind('assets/vegetation-quality/'+name+'.res');
for(const name of fs.readdirSync(base+'assets/vegetation-quality/').filter(p=>p.endsWith('.bin')))bind('assets/vegetation-quality/'+name);
for(const name of ['olive.glb','scots-pine.glb','ATTRIBUTION.md'])bind('assets/regional-vegetation/'+name);
const mask=PNG.sync.read(fs.readFileSync(base+'data/terrain3d/sicily-native/sicily-original-land.png'));
const settlements=JSON.parse(fs.readFileSync(base+'data/settlement-presentation.json')).records.filter(r=>{
 const x=Math.round((r.lon-11.8)*512),y=Math.round((38.6-r.lat)*512);if(x<0||y<0||x>=mask.width||y>=mask.height)return false;
 for(let dy=-2;dy<=2;dy++)for(let dx=-2;dx<=2;dx++){const px=Math.max(0,Math.min(mask.width-1,x+dx)),py=Math.max(0,Math.min(mask.height-1,y+dy));if(mask.data[(py*mask.width+px)*4]>127)return true;}return false;
});
if(settlements.length!==15)throw Error('Original Sicily identity census changed');
fs.mkdirSync(out.slice(0,out.lastIndexOf('/')),{recursive:true});
fs.writeFileSync(out,JSON.stringify({schemaVersion:1,status:'original_sicily_presentation_on_native_ground',regionCutover:false,frameOriginLonLat:[15.305,37.854],metresPerRenderUnit:1,actorLegacyKilometresToMetres:1000,settlements,sources,scope:'Original vegetation assets, habitat/seed/scattering rules, settlement identities and neutral XZ layouts, Catana generator, hydrology and ground geology. Native shared height/land placement with supported house foundations; unsuitable original house footprints omitted without moving site anchors. Native Taormina/Naxos 8 m interpolation and Etna 25 m source detail, parent elsewhere. Private presentation consumer, no campaign state adoption, gameplay parity, bank-contact or regional cutover certification.'},null,2)+'\n');
console.log('SICILY_DETAIL_MANIFEST',Object.keys(sources).length,'inputs',settlements.length,'original identities');
