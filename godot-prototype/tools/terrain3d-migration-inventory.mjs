import fs from 'node:fs';
import path from 'node:path';
import {createHash} from 'node:crypto';

const inputs={sites:'godot-prototype/data/sites.json',presentation:'godot-prototype/data/settlement-presentation.json',research:'godot-prototype/data/research-locations.json',atlas:'public/data/settlement-atlas.json',approvedExpansion:'public/data/approved-settlements.json',buildings:'godot-prototype/data/settlement-building-chains.json'};
const loaded={};const sources=[];
for(const [key,file] of Object.entries(inputs)){
  const bytes=fs.readFileSync(file);loaded[key]=JSON.parse(bytes.toString('utf8').replace(/^\uFEFF/,''));
  sources.push({path:file,sha256:createHash('sha256').update(bytes).digest('hex')});
}
const pilot=new Set(['roma','ostia','aricia']);
const latium=new Set(['tibur','praeneste','norba','tarracina','antium','lanuvium','anagnia','fregellae','arpinum','setia','formiae','minturnae','diana-nemi','tusculum','velitrae']);
const campania=new Set(['capua','cumae','neapolis','nola','pompeii','maleventum','poseidonia']);
const central=new Set(['tarquinii','caere','arretium','populonia','volaterrae','iguvium','ancona','alba-fucens']);
const sicily=new Set(['akragas','catana']);
const proposedWave=key=>pilot.has(key)?'01-tiber-pilot':latium.has(key)?'02-latium':campania.has(key)?'03-campania':central.has(key)?'04-central-italy':sicily.has(key)?'06-sicily':null;
const approvedSites=loaded.sites.map(site=>({id:site.id,locationId:site.locationId,key:site.key,name:site.name,coordinates:{lon:site.lon,lat:site.lat},proposedWave:proposedWave(site.key),migrationStatus:'pending'}));
if(approvedSites.some(site=>!site.proposedWave))throw new Error('Approved site missing from proposed rollout');
const sitesById=new Map(approvedSites.map(site=>[site.id,site]));
const presentation=loaded.presentation.records.map(record=>({id:record.id,name:record.name,coordinates:{lon:record.lon,lat:record.lat},approved:record.approved,referenceIds:record.referenceIds??[],proposedWave:sitesById.get(record.id)?.proposedWave??null,migrationStatus:'pending',policy:'Preserve current visibility, identity and approval rules; do not promote during renderer migration'}));
for(const site of approvedSites)if(!presentation.some(record=>record.id===site.id))throw new Error('Approved site absent from presentation inventory');
const referenceRecords=loaded.research.records.map((record,index)=>({sourceIndex:index,id:record.proposedId,name:record.historicalName,coordinates:record.coordinates??null,locationConfidence:record.locationConfidence??null,presence278Bce:record.presence278Bce??null,identityConfidence:record.identityConfidence??null,proposedWave:null,migrationStatus:'retain_reference_status'}));
const physicalSections=[];
for(const entry of fs.readdirSync('godot-prototype/data',{withFileTypes:true})){
  if(!entry.isDirectory())continue;
  const directory=path.posix.join('godot-prototype/data',entry.name);
  if(!fs.existsSync(path.posix.join(directory,'source-metres.bin')))continue;
  const manifestPath=path.posix.join(directory,'manifest.json');
  const manifest=fs.existsSync(manifestPath)?JSON.parse(fs.readFileSync(manifestPath,'utf8')):{};
  physicalSections.push({section:entry.name,sourceHeightPath:path.posix.join(directory,'source-metres.bin'),manifest:fs.existsSync(manifestPath)?manifestPath:null,bounds:manifest.bounds??null,width:manifest.width??null,height:manifest.height??null,migrationStatus:'pending'});
}
const inventory={
  status:'Planning baseline only; no renderer cutover has been performed',
  coordinatePolicy:'Preserve source lon/lat and IDs. Proposed waves are presentation work areas, not political ownership or historical administrative regions.',
  sources,
  counts:{approvedSites:approvedSites.length,presentationRecords:presentation.length,presentationApproved:presentation.filter(record=>record.approved).length,presentationOther:presentation.filter(record=>!record.approved).length,researchReferences:referenceRecords.length,atlasRecords:loaded.atlas.records.length,approvedExpansionRecords:loaded.approvedExpansion.records.length,configuredBuildingSettlements:loaded.buildings.settlements.length,physicalSourceSections:physicalSections.length},
  approvedWaveCounts:Object.fromEntries([...new Set(approvedSites.map(site=>site.proposedWave))].sort().map(wave=>[wave,approvedSites.filter(site=>site.proposedWave===wave).length])),
  approvedSites,presentation,referenceRecords,
  atlasRecords:loaded.atlas.records.map(record=>({id:record.id,key:record.key,selection:record.selection,coordinates:record.coordinates??null,migrationStatus:'retain_existing_status'})),
  approvedExpansionRecords:loaded.approvedExpansion.records.map(record=>({id:record.atlas.id,locationId:record.atlas.locationId,key:record.atlas.key,coordinates:record.atlas.coordinates,migrationStatus:'retain_approved_identity'})),
  configuredBuildingSettlements:loaded.buildings.settlements.map(record=>({id:record.id,key:record.key,capacity:record.capacity,plotAnchorsM:record.plotAnchorsM,plotYawDegrees:record.plotYawDegrees,migrationStatus:'preserve_layout_and_live_saved_state'})),
  presentationExclusions:{pipelineExcluded:loaded.presentation.pipelineExcluded,visualExcluded:loaded.presentation.visualExcluded,exactDuplicates:loaded.presentation.exactDuplicates,possibleDuplicates:loaded.presentation.possibleDuplicates},
  physicalSections,
  unresolved:'Assign research/presentation-only records to geographic work areas during each wave census. Records with missing coordinates remain in the ledger; no coordinates, sovereignty or promotion are invented.'
};
fs.mkdirSync('docs/terrain3d',{recursive:true});
fs.writeFileSync('docs/terrain3d/migration-inventory.json',JSON.stringify(inventory,null,2)+'\n');
console.log('TERRAIN3D_MIGRATION_INVENTORY',JSON.stringify(inventory.counts),JSON.stringify(inventory.approvedWaveCounts));
