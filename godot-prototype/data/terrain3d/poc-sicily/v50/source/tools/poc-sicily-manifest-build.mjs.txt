import fs from 'node:fs';
import path from 'node:path';
import crypto from 'node:crypto';
const project=path.resolve('godot-prototype');
const revision=process.argv[2]??'v1';
const reviewReady=process.argv[3]==='--review-ready';
const proofs=[];
if(reviewReady){
 const files=process.argv.slice(4);
 if(files.length!==4)throw Error('Review-ready requires regional, water, UI and absolute-camera reference reports.');
 for(const file of files){
  const absolute=path.resolve(file);const report=JSON.parse(fs.readFileSync(absolute));const details=report.details??report;
  if(!report.passed||report.failures?.length)throw Error('Unfinished/failed implementation evidence: '+file);
  const relative=path.relative(project,absolute).replaceAll('\\','/');
  const item={file:'res://'+relative,sha256:crypto.createHash('sha256').update(fs.readFileSync(absolute)).digest('hex'),checks:report.checks};
  const receipt=path.join(path.dirname(absolute),'receipt-v2/receipt.json');
  if(fs.existsSync(receipt)){
   const sealed=JSON.parse(fs.readFileSync(receipt));
   for(const input of sealed.inputs){const target=path.resolve(project,input.file);if(crypto.createHash('sha256').update(fs.readFileSync(target)).digest('hex')!==input.sha256)throw Error('Archived proof changed: '+input.file);}
   item.receipt='res://'+path.relative(project,receipt).replaceAll('\\','/');item.receiptSha256=crypto.createHash('sha256').update(fs.readFileSync(receipt)).digest('hex');
  }
  proofs.push(item);
 }
 const reports=files.map(file=>JSON.parse(fs.readFileSync(path.resolve(file))));
 if(reports[0].checks<1000||reports[0].details.settlementCensus.length!==15||reports[1].checks<400||reports[2].checks<100||!reports[3].details.absoluteNativeCameraMatched||reports[3].details.records.length!==5)throw Error('Missing regional/water/UI/absolute-camera coverage.');
 // Promotion changes only runtime selection and reported completion metadata.
 const previous=JSON.parse(fs.readFileSync(path.join(project,'data/terrain3d/poc-sicily/v20/runtime.json')));
 const normalize=code=>code.replace(/const RUNTIME="[^"]+"/,'const RUNTIME="VERSION"').replace('"regionComplete":runtime_manifest.regionalImplementationComplete','"regionComplete":false');
 const old=fs.readFileSync(path.join(project,previous.sourceSnapshots['res://poc_sicily_plugin.gd'].slice(6)),'utf8');
 if(normalize(old)!==normalize(fs.readFileSync(path.join(project,'poc_sicily_plugin.gd'),'utf8')))throw Error('Implementation changed after latest verification.');
 for(const [file,expected] of Object.entries(previous.bindings)){
  if(['res://poc_sicily_plugin.gd','res://tools/poc-sicily-manifest-build.mjs'].includes(file))continue;
  if(crypto.createHash('sha256').update(fs.readFileSync(path.join(project,file.slice(6)))).digest('hex')!==expected)throw Error('Verified runtime source changed: '+file);
 }
}
if(!/^v[1-9][0-9]*$/.test(revision))throw Error('Use a version such as v2.');
const destination=path.join(project,`data/terrain3d/poc-sicily/${revision}/runtime.json`);
if(fs.existsSync(destination))throw Error('Retain versioned runtime manifests; choose a new revision.');
const bindings={};
const bind=file=>{bindings['res://'+file]=crypto.createHash('sha256').update(fs.readFileSync(path.join(project,file))).digest('hex');};
for(const file of ['world.tscn','run.ps1','campaign_boot.gd','campaign_boot.tscn','world.gd','northern_italy_world.gd','poc_world.gd','poc_surface_authority.gd','poc_render_space.gd','poc_sicily_plugin.gd','poc_sicily_ownership.gdshaderinc','sicily_native_map.gd','sicily_native_ground_detail.gdshaderinc','campaign_fine_support.gd','terrain_campaign_materials.gd','terrain_surface_authority.gd','terrain_coordinate_frame.gd','terrain_campaign_ground_shader.gd','political_map.gdshaderinc','reference_borders.gdshaderinc','coast_baseline.gd','italy_sicily_surface.gd','coastal_beach.gdshader','addons/terrain_3d/extras/shaders/M_ocean.tres','addons/terrain_3d/extras/shaders/ocean_shader.gdshader','tools/poc-sicily-manifest-build.mjs'])bind(file);
const base='data/terrain3d/sicily-native/island-coast-v2/';
bind('poc_sicily_detail_policy.gd');
bind('poc_coast_view_cache.gd');
bind('poc_italy_roma_material.gd');
bind('poc_sicily_scenery_contacts.gd');
bind('poc_italy_ostia.gd');
bind('poc_italy_detail.gdshaderinc');
bind('poc_italy_frontier.gd');
// Complete original surface response used at Italy's fixed native frontier.
const shaderDependencies=new Set();
const bindShader=file=>{
 if(shaderDependencies.has(file))return;shaderDependencies.add(file);bind(file);
 for(const match of fs.readFileSync(path.join(project,file),'utf8').matchAll(new RegExp(String.raw`#include\s+"res://([^"]+)"`,'g')))bindShader(match[1]);
};
bindShader('terrain.gdshader');
for(const file of ['environment_rules.gd','cartography_rollout.gd','data/cartographic-rollout.json','data/foundation-settings.json','data/environment-presentation.json','data/visual-settings.json','data/surface.png','data/roma-landscape-mask.png','data/visual/relief.png','data/global/land.png','data/global/ecology.png','data/environment/river-corridors.png','assets/foundation/rocky-ground.jpg','assets/foundation/rocky-normal.jpg','assets/slice/limestone-scree.png','assets/slice/mediterranean-ground.png','assets/slice/mediterranean-mosaic.png','assets/environment/temperate-ground.png','assets/environment/arid-ground.png','assets/environment/alluvial-ground.png'])bind(file);

for(const file of ['poc_italy_frontier_material.gd','poc_italy_frontier_material.gdshaderinc'])bind(file);
const shadingPath='data/terrain3d/poc-italy/ostia-frontier-shading-v1/manifest.json';bind(shadingPath);
const shading=JSON.parse(fs.readFileSync(path.join(project,shadingPath),'utf8'));
if(!shading.coldBytesEqual||shading.vertexCount!==16641)throw Error('Original frontier shading normals must be retained.');
for(const [file,expected] of Object.entries(shading.sources)){
 bind(file.slice(6));if(bindings[file]!==expected)throw Error('Italy shading source changed: '+file);
}
for(const file of ['reference-0-albedo-height.res','reference-0-normal-roughness.res','reference-1-albedo-height.res','reference-1-normal-roughness.res','soil-albedo-height.res','soil-normal-roughness.res'])bind('assets/terrain3d/'+file);
bind('assets/landscape-quality/meso.res');
const frontierPath='data/terrain3d/poc-italy/ostia-frontier-v1/manifest.json';bind(frontierPath);
const frontier=JSON.parse(fs.readFileSync(path.join(project,frontierPath),'utf8'));
if(frontier.status!=='cold_verified_original_poc_frontier_source'||frontier.bandMetres!==512||frontier.sourceTile.id!=='N41E12')throw Error('Italy frontier needs its qualified original POC source.');
for(const [file,expected] of Object.entries(frontier.sources)){
 bind(file.slice(6));if(bindings[file]!==expected)throw Error('Italy frontier source changed: '+file);
}
const italyDetailPath='data/terrain3d/poc-italy/ostia-detail-v1/manifest.json';bind(italyDetailPath);
const italyDetail=JSON.parse(fs.readFileSync(path.join(project,italyDetailPath),'utf8'));
if(!italyDetail.coldBytesEqual||italyDetail.copiedVertices!==4194304)throw Error('Italy detail must preserve the complete native 8 m source field.');
for(const [file,expected] of Object.entries(italyDetail.sources)){
 bind(file.slice(6));if(bindings[file]!==expected)throw Error('Italy detail input changed: '+file);
}
const italyPath='data/terrain3d/poc-italy/ostia-shared-v2/manifest.json';bind(italyPath);
const italy=JSON.parse(fs.readFileSync(path.join(project,italyPath),'utf8'));
if(italy.status!=='cold_verified_original_poc_shared_frame'||italy.nativeRegionCount<1||italy.nativeRegionCount>4||italy.maximumImportErrorMetres>=.002)throw Error('Italy witness requires a completed bounded cold-verified derivative.');
for(const [file,expected] of Object.entries(italy.sources)){
 bind(file.slice(6));if(bindings[file]!==expected)throw Error('Italy derivative source changed: '+file);
}
for(const [name,expected] of Object.entries(italy.nativeHashes)){
 const file=italy.nativeDirectory+'/'+name;bind(file.slice(6));if(bindings[file]!==expected)throw Error('Italy derivative region changed: '+file);
}
for(const file of ['poc_italy_roma.gd','poc_italy_roma.gdshaderinc','poc_italy_local_source.gd','poc_italy_tiber_atlas.gd'])bind(file);
const romaSourcePath='data/terrain3d/poc-italy/roma-source-v1/manifest.json';
const romaSource=JSON.parse(fs.readFileSync(path.join(project,romaSourcePath),'utf8'));
if(romaSource.status!=='cold_verified_original_poc_local_source'||!romaSource.coldBytesEqual||romaSource.vertexCount!==16641)throw Error('Roma needs its complete original qualified vertex/morph field.');
for(const relative of [romaSourcePath,'data/terrain3d/poc-italy/roma-shared-v1/manifest.json','data/terrain3d/poc-italy/tiber-shared-v1/manifest.json']){
 bind(relative);const prepared=JSON.parse(fs.readFileSync(path.join(project,relative),'utf8'));
 for(const [file,expected] of Object.entries(prepared.sources)){
  bind(file.slice(6));if(bindings[file]!==expected)throw Error('Original Tiber source changed: '+file);
 }
 for(const [name,expected] of Object.entries(prepared.nativeHashes??{})){
  const file=prepared.nativeDirectory+'/'+name;bind(file.slice(6));if(bindings[file]!==expected)throw Error('Shared Tiber map changed: '+file);
 }
 if(relative.includes('tiber-shared')&&(prepared.status!=='cold_verified_shared_source_composition'||prepared.nativeRegionCount!==2||prepared.windowShape[0]!==2||prepared.windowShape[1]!==1||prepared.maximumImportErrorMetres>=.00001))throw Error('Shared atlas must retain its cold-verified two-cell composition.');
}
for(const file of ['poc_sicily_vegetation.gd','regional_scenery.gd','vegetation_quality.gd','vegetation_quality.gdshader','vegetation_impostor.gdshader','scenery_fade.gdshaderinc','terrain_instance_source.gd','assets/regional-vegetation/SOURCES.json','assets/vegetation-quality/impostors.json','assets/regional-vegetation/impostors.json','assets/terrain3d/campaign-trees-v1/20.res','assets/terrain3d/campaign-trees-v1/24.res'])bind(file);
for(const file of fs.readdirSync(path.join(project,'assets/vegetation-quality')))if(/\.(bin|res)$/.test(file))bind('assets/vegetation-quality/'+file);
for(const file of fs.readdirSync(path.join(project,'assets/regional-vegetation')))if(/-atlas\.res$/.test(file))bind('assets/regional-vegetation/'+file);
bind('campaign_water_lod.gd');
bind('world_coast.gd');
for(const file of ['ocean/ocean_surface.gdshader','ocean/strategic_water.gdshaderinc','shoreline.gdshaderinc','ocean/coastal_contact.gdshaderinc'])bind(file);
for(const file of ['manifest.json','water-shore-type.res'])bind(base+file);
bind('data/terrain3d/sicily-native/sicily-original-land.png');
for(const group of ['parent','taormina','etna','coast']){
 const file=base+group+'/manifest.json';bind(file);
 const manifest=JSON.parse(fs.readFileSync(path.join(project,file),'utf8'));
 for(const [name,expected] of Object.entries(manifest.nativeHashes)){
  const resource=manifest.nativeDirectory.replace('res://','')+'/'+name;bind(resource);
  if(bindings['res://'+resource]!==expected)throw Error('Donor native resource changed: '+resource);
 }
}
const result={schemaVersion:1,id:'sicily-poc-in-place-'+revision,mode:'development_candidate',entry:'res://campaign_boot.tscn',world:'res://world.tscn',providerId:'poc-sicily-candidate-v1',bounds:{west:12,south:36.4,east:15.8,north:38.35},frameOriginLonLat:[15.305,37.854],metresPerNativeRenderUnit:1,metresPerGameplayUnit:1000,sharedAuthority:'original world.terrain_surface_authority',maximumFineResident:4,donorRoot:'res://'+base+'manifest.json',bindings,regionalImplementationComplete:false,userApproved:false,approvedRegionPublication:false,scope:'Native Sicily ground/coast/cliffs/ocean development candidate inside the actual original POC. The original scene, camera, actors, state, UI and unmigrated regions remain. Technical/visual regional completion gates and explicit user approval remain open; donor evidence does not certify POC integration.'};
result.additionalCandidates=[{id:italy.id,providerId:'poc-italy-ostia-candidate-v1',manifest:'res://'+italyPath,bounds:italy.bounds,wholeItalyImplemented:false,userApproved:false}];
result.additionalCandidates.push({id:romaSource.id,providerId:'poc-italy-roma-candidate-v1',manifest:'res://'+romaSourcePath,bounds:romaSource.bounds,wholeItalyImplemented:false,userApproved:false});
result.scope='Original POC with Sicily retained and original-source Ostia/Roma witnesses sharing the same bounded fine owner and two-cell Tiber atlas. Separate original height fields and disjoint authority footprints; original camera, live actors/state and unmigrated terrain remain. Roma original-boot feature/contact/material/travel qualification is required; whole mainland Italy stays incomplete and unapproved.';
if(reviewReady){
 result.regionalImplementationComplete=true;result.verifiedEvidence=proofs;
 result.scope='Sicily implementation ready for review inside the actual original POC. Linked regional, zoom/water, UI and matched original-camera evidence verify the integration. Explicit user approval and approved registry publication remain open; measured FPS parity is not claimed.';
 for(const proof of proofs){bind(proof.file.slice(6));if(proof.receipt)bind(proof.receipt.slice(6));}
}
result.sourceSnapshots={};
for(const file of Object.keys(bindings)){
 if(!/\.(gd|gdshader|gdshaderinc|ps1|tscn|mjs|tres)$/.test(file))continue;
 const relative=`data/terrain3d/poc-sicily/${revision}/source/${file.slice(6)}.txt`;
 const snapshot=path.join(project,relative);fs.mkdirSync(path.dirname(snapshot),{recursive:true});
 fs.copyFileSync(path.join(project,file.slice(6)),snapshot,fs.constants.COPYFILE_EXCL);
 result.sourceSnapshots[file]='res://'+relative;
}
fs.mkdirSync(path.dirname(destination),{recursive:true});fs.writeFileSync(destination,JSON.stringify(result,null,2)+'\n');
console.log(JSON.stringify({manifest:path.relative(project,destination),bindings:Object.keys(bindings).length,regionalImplementationComplete:result.regionalImplementationComplete,userApproved:false}));
