import fs from 'node:fs';
import crypto from 'node:crypto';

const base='godot-prototype/';
const out=base+'evidence/terrain3d/native-numidia-east/';
const receiptPath=out+'parent-data-receipt-v1.json';
const priorPath=base+'evidence/terrain3d/native-numidia/implementation-receipt.json';
const parentPath=base+'data/terrain3d/native-regions/numidia-east-parent-v3/';
const sha=bytes=>crypto.createHash('sha256').update(bytes).digest('hex');
const read=path=>JSON.parse(fs.readFileSync(path));
const local=path=>path.replace(/^res:\/\//,base);
const inputs={};
function bind(path,expected){
  const bytes=fs.readFileSync(path),hash=sha(bytes);
  if(expected&&hash!==expected)throw Error('Bound file changed: '+path);
  inputs[path]={sha256:hash,encoding:'raw',bytes:bytes.length};
  return hash;
}
function verifyBindings(bindings){
  for(const [path,binding] of Object.entries(bindings)){
    const bytes=fs.readFileSync(path);
    const actual=sha(binding.encoding==='utf8-lf'?bytes.toString('utf8').replace(/\r\n/g,'\n'):bytes);
    if(actual!==binding.sha256)throw Error('Receipt binding changed: '+path);
  }
}
if(process.argv.includes('--verify')){
  const receipt=read(receiptPath);
  verifyBindings(receipt.inputs);verifyBindings(receipt.evidence);
  const prior=read(priorPath);
  verifyBindings(prior.inputs);verifyBindings(prior.evidence);
  for(const [path,expected] of Object.entries(receipt.waterBookmark.unchangedFiles)){
    if(sha(fs.readFileSync(path))!==expected)throw Error('Bookmarked original water changed: '+path);
  }
  console.log('NUMIDIA_EAST_DATA_RECEIPT_VERIFIED',Object.keys(receipt.inputs).length,'inputs',Object.keys(receipt.evidence).length,'evidence',Object.keys(prior.inputs).length,'prior inputs',Object.keys(prior.evidence).length,'prior evidence');
  process.exit(0);
}
if(fs.existsSync(receiptPath))throw Error('Retain completed receipt; use --verify or a new revision');
const prior=read(priorPath);
verifyBindings(prior.inputs);verifyBindings(prior.evidence);bind(priorPath);
const parent=read(parentPath+'manifest.json');bind(parentPath+'manifest.json');bind(parentPath+'stage.json');
if(parent.regionCutover!==false||parent.frameOriginLonLat.join(',')!=='7.6,35.7'||parent.importChecks!==4356||parent.maximumImportErrorMetres>.002||Object.keys(parent.nativeHashes).length!==16||parent.originalScopedVertices!==16777216||parent.sourceCounts.original_parent!==0||parent.authoredLakeBedVertices!==8011)throw Error('Cold original-source parent proof differs');
for(const [path,expected] of Object.entries(parent.sources))bind(local(path),expected);
for(const [name,expected] of Object.entries(parent.nativeHashes))bind(local(parent.nativeDirectory+'/'+name),expected);
const proof=read(out+'source-validation-v1.json');
if(!proof.passed||proof.failures.length||proof.maskSamples!==14748||proof.maskMismatches.length||proof.landReliefSamplesBySource.africa_maghreb_east!==12409||proof.landReliefSamplesBySource.africa_tripolitania!==38||proof.maximumOriginalFunctionDifferenceMetres.africa_maghreb_east>.25||proof.maximumOriginalFunctionDifferenceMetres.africa_tripolitania>.01||proof.alluviumControls.samples!==8931||proof.alluviumControls.maximumBlendDifference>1/255||proof.alluviumControls.maximumOriginalClimateDifference!==0||proof.alluviumControls.maximumOriginalScopeDifference!==0||proof.originalLakeRecords!==1||proof.originalWaterTriangles!==19||proof.originalHoleRings!==0)throw Error('Independent original source/habitat/topology proof failed');
const audit=read(out+'data-audit-v1.json');
for(const [path,expected] of Object.entries(audit.inputs))bind(local(path),expected);
if(!audit.passed||audit.checks!==245||audit.failures.length||audit.identities.length!==20||audit.identities.some(r=>r.originalApproved)||!['Calama','Thubursicum Numidarum'].every(name=>audit.identities.some(r=>r.name===name))||audit.rivers.completeOriginalFeatures!==3||audit.rivers.sourceVertices!==127||audit.rivers.coveredInsetVertices!==113||audit.rivers.outsideInsetVertices!==14||audit.rivers.contiguousCoveredSegments!==110||audit.lake.originalRecords!==1||audit.lake.originalTriangles!==19||audit.lake.waterLevelMetres!==2||audit.lake.topologySamples!==2500||audit.lake.classificationMismatches||audit.lake.deepBedSamples!==1330||audit.lake.deepBedErrors||audit.lake.maximumAuthoredBedErrorMetres>.002||audit.lake.nearBankSamplesNotCertified!==227||audit.viewerImplemented!==false||audit.regionCutover!==false)throw Error('Cold data/identity/hydrology audit failed');
for(const name of ['terrain3d-numidia-east-parent.mjs','terrain3d-numidia-east-parent.gd','native-numidia-east-source-check.gd','native-numidia-east-data-audit.gd','terrain3d-numidia-east-data-receipt.mjs','native-aegean-source-check.gd','terrain3d-lake-topology.mjs','terrain3d-lake-raster.mjs'])bind(base+'tools/'+name);
for(const path of ['native_numidia_habitat.gd','native_punic_africa_habitat.gd','native_africa_habitat.gd','native_punic_africa_frontier_habitat.gd','native_south_details.gd','sicily_native_detail_world.gd','terrain_coordinate_frame.gd'])bind(base+path);
const water=prior.waterBookmark.unchangedFiles;
if(Object.keys(water).length!==43)throw Error('Original water bookmark census changed');
for(const [path,expected] of Object.entries(water))bind(path,expected);
const logNames=['numidia-east-parent-export','numidia-east-parent-import-v3','numidia-east-parent-cold-v3','numidia-east-source-v1','numidia-east-data-audit-v1'];
const markers=['NUMIDIA_EAST_PARENT_SOURCE_EXPORTED','NUMIDIA_EAST_PARENT_STAGED','NUMIDIA_EAST_PARENT_COLD checks=4356','NUMIDIA_EAST_SOURCE_CHECK','NUMIDIA_EAST_DATA_AUDIT passed=true'];
fs.mkdirSync(out+'logs',{recursive:true});
const logDiagnostics=[];
for(let i=0;i<logNames.length;i++){
  const path='.runtime/terrain3d/'+logNames[i]+'.log',bytes=fs.readFileSync(path),text=bytes.toString('utf8');
  const errors=text.split(/\r?\n/).filter(line=>/^(?:ERROR:|SCRIPT ERROR:|SHADER ERROR:)/.test(line));
  if(!text.includes(markers[i])||errors.some(line=>line!=='ERROR: Failed to read the root certificate store.'))throw Error('Godot log has unexpected diagnostics or missing completion marker: '+path);
  fs.writeFileSync(out+'logs/'+logNames[i]+'.log',bytes);
  logDiagnostics.push({name:logNames[i],rootCertificateStoreDiagnostics:errors.length,unexpectedErrors:0});
}
const evidence={};
for(const path of [out+'source-validation-v1.json',out+'data-audit-v1.json',...logNames.map(name=>out+'logs/'+name+'.log')]){
  const bytes=fs.readFileSync(path);evidence[path]={sha256:sha(bytes),encoding:'raw',bytes:bytes.length};
}
const result={schemaVersion:1,status:'eastern_numidia_cold_original_source_parent_and_data_audit_verified',viewerImplemented:false,regionCutovers:[],frameOriginLonLat:[7.6,35.7],verification:{coldChecks:parent.importChecks,maximumColdErrorMetres:parent.maximumImportErrorMetres,originalSourceProof:proof,dataAudit:{checks:audit.checks,originalIdentities:audit.identities.length,rivers:audit.rivers,lake:audit.lake},logDiagnostics},preservation:{priorReceipt:priorPath,verifiedPriorInputs:Object.keys(prior.inputs).length,verifiedPriorEvidence:Object.keys(prior.evidence).length,scope:'Current files match the previously sealed Numidia receipt, including completed regional runtime bindings and both eastern Numidia preparations. Prior GPU/window evidence is preserved; these are not new GPU/window results.'},waterBookmark:prior.waterBookmark,inputs,evidence,remaining:'Build original-source fine Calama/Thubursicum relief and coast/lake detail, then versioned private presentation and shared-authority scenery/actors/river/lake water. Preserve the original Tripolitanian source/climate overlap and full lake bounds. Actual original-renderer comparisons, GPU/window proof, banks/harbors/materials/zoom and gameplay parity remain outstanding. No detailed viewer, visible-water certification or campaign publication.'};
fs.writeFileSync(receiptPath,JSON.stringify(result,null,2)+'\n');
console.log('NUMIDIA_EAST_DATA_RECEIPT',Object.keys(inputs).length,'inputs',Object.keys(evidence).length,'evidence',Object.keys(prior.inputs).length,'unchanged prior inputs',Object.keys(prior.evidence).length,'unchanged prior evidence',Object.keys(water).length,'unchanged water files');
