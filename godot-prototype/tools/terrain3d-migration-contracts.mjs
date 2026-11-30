import fs from 'node:fs';
import {createHash} from 'node:crypto';
const directory='docs/terrain3d/';
const inventory=JSON.parse(fs.readFileSync(directory+'migration-inventory.json','utf8'));
const definitions=[
  ['ui.chrome','Campaign header, command bar, rail, theme, retract/expand and resize',['ui/campaign_ui.gd','ui/campaign_theme.gd'],'implemented'],
  ['ui.menu','Campaign menu, continue, settings, artwork/licenses and disabled-action reasons',['ui/campaign_ui.gd'],'mixed'],
  ['ui.navigation','All navigation sections, tabs and present availability states',['ui/campaign_ui.gd'],'mixed'],
  ['ui.factions','Faction grouping/search, emblems, detail/article tabs, sources and reading view',['ui/faction_browser.gd','ui/faction_article.gd'],'implemented'],
  ['ui.provinces','Region presets, settlement search/list and development entry points',['ui/campaign_ui.gd','navigation.gd'],'implemented'],
  ['ui.settlement','Geographic records, source information, relationships and existing panel tabs',['ui/campaign_ui.gd'],'mixed'],
  ['ui.records','Geographic counts, notices, chronicle and unavailable-statistics explanations',['ui/campaign_ui.gd'],'mixed'],
  ['ui.settings','Reduced motion, animated/static water, research toggle and reference preview tools',['ui/campaign_ui.gd'],'implemented'],
  ['ui.focus','Escape, Tab, scrolling, focus return and modal camera blocking',['ui/campaign_ui.gd'],'implemented'],
  ['camera.controls','Pan, rotate, orbit, zoom, overview/Home and inspection return',['world.gd','strategic_camera.gd'],'implemented'],
  ['camera.presets','Every current named geographic preset and destination readiness',['navigation.gd','detail_loading.gd'],'implemented'],
  ['map.selection','Picking, labels, search selection and camera focus use stable site IDs',['world.gd'],'implemented'],
  ['map.political','Existing ownership colors, boundaries, emblems and zoom transitions',['political_map.gd'],'implemented'],
  ['map.references','Research markers and current approval/exclusion rules',['world.gd'],'implemented'],
  ['map.settlements','Existing town/rural/hero architecture and terrain contact',['settlement_population.gd','settlement_visual_renderer.gd'],'implemented'],
  ['map.vegetation','Existing biome/foliage sets, placement, visibility and detail transitions',['regional_scenery.gd'],'implemented'],
  ['map.water','Ocean, coast, rivers, lakes, shore approach and animation toggle',['world.gd','world_coast.gd'],'implemented'],
  ['map.streets','Existing settlement streets/paths and any currently rendered road segments',['settlement_visual_composition.gd'],'mixed'],
  ['buildings.management','Slots, construction/upgrades, cancel/refund, demolish, expansion and development turns',['ui/settlement_buildings.gd','settlement_building_model.gd','settlement_building_system.gd'],'implemented'],
  ['buildings.persistence','Existing development save identity, counters, plots and queued work',['settlement_building_model.gd','settlement_building_system.gd'],'implemented'],
  ['buildings.inspection','Live slot scene, orbit/zoom/reset, previous/next, footprints and return',['ui/slot_inspection.gd','ui/settlement_buildings.gd'],'implemented'],
  ['buildings.catalog','182 Roman visual studies and preserved preview-only admission status',['ui/slot_inspection.gd'],'implemented'],
  ['boot.readiness','Startup cover, warmup, bounded loading, fallbacks and error reporting',['campaign_boot.gd','startup_preparation.gd','detail_loading.gd'],'implemented'],
  ['tools.diagnostics','Existing launch/navigation/capture/validation routes and comparable measurements',['world.gd','navigation.gd'],'implemented'],
];
const features=definitions.map(([id,behavior,sources,availability])=>({id,baselineBehavior:behavior,currentAvailability:availability,sourceModules:sources.map(file=>'godot-prototype/'+file),requiredForCutover:true,migrationStatus:'pending',validation:{status:'not_run',evidence:[],reason:null}}));
for(const feature of features)for(const file of feature.sourceModules)if(!fs.existsSync(file))throw new Error('Missing baseline module '+file);
const baselineSourceHashes=Object.fromEntries([...new Set(features.flatMap(feature=>feature.sourceModules))].map(file=>[file,createHash('sha256').update(fs.readFileSync(file)).digest('hex')]));
fs.writeFileSync(directory+'feature-parity.json',JSON.stringify({schemaVersion:1,revision:1,status:'Planning baseline; parity has not been verified on the migrated campaign',policy:'Preserve implemented behavior and the disabled/placeholder state of future systems. A renderer migration does not implement new campaign gameplay.',baselineSourceHashes,features},null,2)+'\n');
const extent={west:12.2,south:41.65,east:12.75,north:42.0};
const within=point=>point&&Number.isFinite(point.lon)&&Number.isFinite(point.lat)&&point.lon>=extent.west&&point.lon<=extent.east&&point.lat>=extent.south&&point.lat<=extent.north;
const focus=inventory.approvedSites.filter(site=>site.proposedWave==='01-tiber-pilot').map(site=>site.id);
const approved=inventory.approvedSites.filter(site=>within(site.coordinates)).map(site=>site.id);
const presentation=inventory.presentation.filter(site=>within(site.coordinates)).map(site=>site.id);
const research=inventory.referenceRecords.filter(site=>within(site.coordinates)).map(site=>site.id);
const requiredChecks=['source_identity','shared_surface_authority','terrain_contact','terrain_edit_invalidation','origin_rebase','neighbor_seams','water_and_harbors','settlement_coverage','menu_and_feature_parity','save_roundtrip','normal_campaign_route','cold_warm_loading','gpu_cpu_memory','visual_review','rollback'];
const freshResult=()=>({status:'not_run',evidence:[],reason:null});
const fixturePath='godot-prototype/data/terrain3d/roma/manifest.json';
const manifest={
  $schema:'./region-migration.schema.json',schemaVersion:1,regionId:'01-tiber-pilot',name:'Roma–Ostia–Aricia pilot',revision:1,migrationStatus:'planned',
  geographicExtent:{crs:'WGS84',bounds:extent,coverageMask:null,extentStatus:'proposed_work_area_not_political_boundary'},
  renderingFrame:{units:'metres',originLonLat:[12.491258174554883,41.8899769864849],originRevision:0,heightPresentationScale:1.5},
  terrainAuthority:{contract:'TERRAIN-AUTHORITY.md',version:1,publishedTerrainRevision:null,provider:'legacy',status:'planned'},
  settlements:{focusIds:focus,approvedIds:approved,presentationIds:presentation,researchIds:research,censusStatus:'baseline_only',policy:'All records intersecting active coverage must carry through, including neighboring-wave sites. Focus IDs do not limit coverage obligations.'},
  inventory:{path:'migration-inventory.json',sha256:createHash('sha256').update(fs.readFileSync(directory+'migration-inventory.json')).digest('hex')},
  terrainAssets:[{id:'roma-import-fixture',role:'existing_local_fixture',path:fixturePath,sha256:createHash('sha256').update(fs.readFileSync(fixturePath)).digest('hex'),status:'available',coversFullExtent:false},{id:'tiber-corridor-region-set',role:'planned_campaign_surface',path:null,sha256:null,status:'planned',coversFullExtent:false}],
  dependencies:[['00-coordinate-origin-adapter','coordinate and origin frame'],['00-shared-surface-authority','shared height/water query contract'],['00-campaign-feature-facade','existing menu/read-model bindings'],['00-region-streaming','staged loading and cache'],['00-save-baseline','existing development save round-trip']].map(([id,description])=>({id,description,status:'planned',required:true})),
  featureParity:{checklist:'feature-parity.json',checklistRevision:1,checklistSha256:createHash('sha256').update(fs.readFileSync(directory+'feature-parity.json')).digest('hex'),requiredFeatureIds:features.map(feature=>feature.id),validation:freshResult()},
  validation:{overall:freshResult(),checks:requiredChecks.map(id=>({id,...freshResult()}))},
  cutover:{eligible:false,published:false,activeBackend:'legacy',blockers:['Foundation contracts not implemented','Corridor terrain/water and settlement transfer incomplete','Required feature parity not verified','Visual/performance/rollback review not complete']},
  rollback:{previousManifestPath:null,previousBackend:'legacy',saveSnapshotPath:null,uiStateSnapshotPath:null,restoreCampaignState:true,restoreUiState:true,verified:false},
};
fs.writeFileSync(directory+'01-tiber-pilot.manifest.json',JSON.stringify(manifest,null,2)+'\n');
const validationResult={type:'object',additionalProperties:false,required:['status','evidence','reason'],properties:{status:{enum:['not_run','pass','fail','not_applicable']},evidence:{type:'array',items:{type:'string'}},reason:{type:['string','null']}},allOf:[{if:{properties:{status:{const:'pass'}}},then:{properties:{evidence:{minItems:1}}}},{if:{properties:{status:{const:'not_applicable'}}},then:{properties:{reason:{type:'string',minLength:1}}}}]};
const schema={
  $schema:'https://json-schema.org/draft/2020-12/schema',$id:'urn:historicalgame:terrain3d:region-migration:1',title:'Regional terrain migration manifest',type:'object',additionalProperties:false,
  required:['schemaVersion','regionId','name','revision','migrationStatus','geographicExtent','renderingFrame','terrainAuthority','settlements','inventory','terrainAssets','dependencies','featureParity','validation','cutover','rollback'],
  properties:{
    $schema:{type:'string'},schemaVersion:{const:1},regionId:{type:'string',minLength:1},name:{type:'string'},revision:{type:'integer',minimum:1},migrationStatus:{enum:['planned','imported','technically_migrated','visually_reviewed','live','blocked','rolled_back','retired']},
    geographicExtent:{type:'object',required:['crs','bounds','coverageMask','extentStatus'],properties:{crs:{const:'WGS84'},bounds:{type:'object',required:['west','south','east','north'],additionalProperties:false,properties:{west:{type:'number',minimum:-180,maximum:180},east:{type:'number',minimum:-180,maximum:180},south:{type:'number',minimum:-90,maximum:90},north:{type:'number',minimum:-90,maximum:90}}},coverageMask:{type:['string','null']},extentStatus:{type:'string'}}},
    renderingFrame:{type:'object',required:['units','originLonLat','originRevision','heightPresentationScale'],properties:{units:{const:'metres'},originLonLat:{type:'array',minItems:2,maxItems:2,items:{type:'number'}},originRevision:{type:'integer',minimum:0},heightPresentationScale:{type:'number',exclusiveMinimum:0}}},
    terrainAuthority:{type:'object',required:['contract','version','publishedTerrainRevision','provider','status'],properties:{contract:{type:'string'},version:{const:1},publishedTerrainRevision:{type:['integer','null']},provider:{enum:['legacy','terrain3d']},status:{enum:['planned','implemented','validated']}}},
    settlements:{type:'object',required:['focusIds','approvedIds','presentationIds','researchIds','censusStatus','policy'],properties:Object.fromEntries(['focusIds','approvedIds','presentationIds','researchIds'].map(key=>[key,{type:'array',uniqueItems:true,items:{type:'string'}}]).concat([['censusStatus',{enum:['baseline_only','reconciled']}],['policy',{type:'string'}]]))},
    inventory:{type:'object',required:['path','sha256'],properties:{path:{type:'string'},sha256:{type:'string',pattern:'^[0-9a-f]{64}$'}}},
    terrainAssets:{type:'array',minItems:1,items:{type:'object',required:['id','role','path','sha256','status','coversFullExtent'],properties:{id:{type:'string'},role:{type:'string'},path:{type:['string','null']},sha256:{type:['string','null'],pattern:'^[0-9a-f]{64}$'},status:{enum:['planned','available','validated','retired']},coversFullExtent:{type:'boolean'}}}},
    dependencies:{type:'array',items:{type:'object',required:['id','description','status','required'],properties:{id:{type:'string'},description:{type:'string'},status:{enum:['planned','ready','blocked']},required:{type:'boolean'}}}},
    featureParity:{type:'object',required:['checklist','checklistRevision','checklistSha256','requiredFeatureIds','validation'],properties:{checklist:{type:'string'},checklistRevision:{type:'integer',minimum:1},checklistSha256:{type:'string',pattern:'^[0-9a-f]{64}$'},requiredFeatureIds:{type:'array',minItems:features.length,uniqueItems:true,items:{enum:features.map(feature=>feature.id)}},validation:validationResult}},
    validation:{type:'object',required:['overall','checks'],properties:{overall:validationResult,checks:{type:'array',items:{type:'object',required:['id','status','evidence','reason'],properties:{id:{type:'string'},status:{enum:['not_run','pass','fail','not_applicable']},evidence:{type:'array',items:{type:'string'}},reason:{type:['string','null']}}}}}},
    cutover:{type:'object',required:['eligible','published','activeBackend','blockers'],properties:{eligible:{type:'boolean'},published:{type:'boolean'},activeBackend:{enum:['legacy','terrain3d']},blockers:{type:'array',items:{type:'string'}}}},
    rollback:{type:'object',required:['previousManifestPath','previousBackend','saveSnapshotPath','uiStateSnapshotPath','restoreCampaignState','restoreUiState','verified'],properties:{previousManifestPath:{type:['string','null']},previousBackend:{enum:['legacy','terrain3d']},saveSnapshotPath:{type:['string','null']},uiStateSnapshotPath:{type:['string','null']},restoreCampaignState:{const:true},restoreUiState:{const:true},verified:{type:'boolean'}}},
  },
  allOf:[{if:{properties:{migrationStatus:{const:'live'}}},then:{properties:{cutover:{properties:{eligible:{const:true},published:{const:true},activeBackend:{const:'terrain3d'},blockers:{maxItems:0}}},terrainAuthority:{properties:{provider:{const:'terrain3d'},status:{const:'validated'},publishedTerrainRevision:{type:'integer'}}},settlements:{properties:{censusStatus:{const:'reconciled'}}},featureParity:{properties:{validation:{properties:{status:{const:'pass'}}}}},validation:{properties:{overall:{properties:{status:{const:'pass'}}}}},rollback:{properties:{verified:{const:true}}}}}}],
};
const live=schema.allOf[0].then.properties;
live.dependencies={items:{if:{properties:{required:{const:true}}},then:{properties:{status:{const:'ready'}}}}};
live.terrainAssets={contains:{type:'object',required:['role','status','coversFullExtent','path','sha256'],properties:{role:{const:'planned_campaign_surface'},status:{const:'validated'},coversFullExtent:{const:true},path:{type:'string',minLength:1},sha256:{type:'string',pattern:'^[0-9a-f]{64}$'}}}};
live.validation.properties.checks={minItems:requiredChecks.length,items:{properties:{status:{enum:['pass','not_applicable']}},allOf:[{if:{properties:{status:{const:'pass'}}},then:{properties:{evidence:{minItems:1}}}},{if:{properties:{status:{const:'not_applicable'}}},then:{properties:{reason:{type:'string',minLength:1}}}}]}};
fs.writeFileSync(directory+'region-migration.schema.json',JSON.stringify(schema,null,2)+'\n');
console.log('TERRAIN3D_PLANNING_CONTRACTS',JSON.stringify({features:features.length,pilotFocusIds:focus.length,approvedWithinProposedExtent:approved.length,presentationWithinProposedExtent:presentation.length,checks:requiredChecks.length,status:'planned; not wired into runtime'}));
