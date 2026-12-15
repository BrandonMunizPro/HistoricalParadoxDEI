import fs from 'node:fs';
import crypto from 'node:crypto';
const base='godot-prototype/',out=base+'evidence/terrain3d/native-numidia-east/',receiptPath=out+'viewer-receipt-v1.json';
const sha=b=>crypto.createHash('sha256').update(b).digest('hex'),read=p=>JSON.parse(fs.readFileSync(p)),local=p=>p.replace(/^res:\/\//,base),inputs={};
const bind=(path,encoding='raw',expected)=>{const bytes=fs.readFileSync(path),hash=sha(encoding==='utf8-lf'?bytes.toString('utf8').replace(/\r\n/g,'\n'):bytes);if(expected&&hash!==expected)throw Error('Bound input changed: '+path);inputs[path]={sha256:hash,encoding,bytes:bytes.length};return hash;};
const verify=bindings=>{for(const [path,b] of Object.entries(bindings))bind(path,b.encoding??'raw',b.sha256);};
if(process.argv.includes('--verify')){
 const r=read(receiptPath);verify(r.inputs);verify(r.evidence);console.log('NUMIDIA_EAST_VIEWER_RECEIPT_VERIFIED',Object.keys(r.inputs).length,'inputs',Object.keys(r.evidence).length,'evidence');process.exit(0);
}
if(fs.existsSync(receiptPath))throw Error('Retain completed receipt; use --verify or a new revision');
const priorPath=base+'evidence/terrain3d/native-numidia/implementation-receipt.json',prior=read(priorPath);bind(priorPath);
const ui=base+'ui/campaign_ui.gd';
for(const [path,binding] of Object.entries(prior.inputs))if(path!==ui)bind(path,binding.encoding,binding.sha256);
verify(prior.evidence);
// Prove that the sole changed prior input is exactly additive routing. Keep
// the historic receipt intact instead of silently changing its expected hash.
const uiText=fs.readFileSync(ui,'utf8').replace(/\r\n/g,'\n');
const oldUi=uiText.replace(/\n\tbutton\(modal_box,"Eastern Numidia - native Terrain3D landscape",show_terrain3d_map.bind\("res:\/\/native_numidia_east.tscn"\)\)/g,'').replace(/,"res:\/\/native_numidia_east.tscn"/g,'').replace(/\n\tif scene_path=="res:\/\/native_numidia_east.tscn":terrain_map_window.title="Eastern Numidia - native Terrain3D landscape"/g,'');
if(sha(oldUi)!==prior.inputs[ui].sha256||uiText.match(/button\(modal_box,"Eastern Numidia/g)?.length!==2)throw Error('Campaign UI differs beyond the exact additive eastern Numidia routing');
const newUiHash=bind(ui,'utf8-lf');
const parentData=read(out+'parent-data-receipt-v1.json');verify(parentData.inputs);verify(parentData.evidence);bind(out+'parent-data-receipt-v1.json');
// Preserve the exact selected runtime revisions of the last verified receipt;
// superseded historical candidates intentionally retain their original hashes.
const runtimePaths=Object.keys(prior.inputs).filter(p=>/\/(?:[^/]+-presentation-v\d+|detail-v6)\/manifest\.json$/.test(p));
const currentPresentation=base+'data/terrain3d/native-regions/numidia-east-presentation-v1/manifest.json';
if(fs.existsSync(currentPresentation))runtimePaths.push(currentPresentation);
const runtimeInputs=new Set();
for(const path of runtimePaths){const m=read(path);bind(path);for(const [p,b] of Object.entries(m.sources)){bind(local(p),typeof b==='string'?'raw':b.encoding,typeof b==='string'?b:b.sha256);runtimeInputs.add(p);}}
if(process.argv.includes('--preflight')){console.log('NUMIDIA_EAST_PRESERVATION_PREFLIGHT',Object.keys(prior.inputs).length-1,'unchanged prior inputs',Object.keys(prior.evidence).length,'unchanged prior evidence','exact additive UI delta',runtimeInputs.size,'unique runtime bindings');process.exit(0);}
const fine=['calama-relief-v1','thubursicum-relief-v1','hippo-regius-coast-v1','numidia-east-lake-v2'];
for(const name of ['numidia-east-parent-v3',...fine]){
 const dir=base+'data/terrain3d/native-regions/'+name+'/',m=read(dir+'manifest.json');bind(dir+'manifest.json');bind(dir+'stage.json');
 if(m.regionCutover!==false||m.frameOriginLonLat.join(',')!=='7.6,35.7'||m.maximumImportErrorMetres>.002||m.importChecks!==(name==='numidia-east-lake-v2'?6468:4356)||m.sourceFallbacks>0)throw Error('Cold native proof differs: '+name);
 for(const [p,h] of Object.entries(m.sources))bind(local(p),'raw',h);
 for(const [n,h] of Object.entries(m.nativeHashes))bind(local(m.nativeDirectory+'/'+n),'raw',h);
 if(name==='numidia-east-parent-v3')continue;
 for(const file of ['build-config.json','source/manifest.json','source/ATTRIBUTION.txt','coast/manifest.json','coast/rings.json','coast/land.r8','shore-type.res'])bind(dir+file);
 for(const file of ['GSHHG-LICENSE.TXT','GSHHG-COPYING.LESSERv3'])bind(dir+'coast/'+file,'raw',sha(fs.readFileSync(base+'data/world-coasts/'+file)));
 if(fs.readFileSync(dir+'coast/land.r8').some(v=>v!==0&&v!==255))throw Error('Coast mask must have binary source classification');
}
const presentation=read(base+'data/terrain3d/native-regions/numidia-east-presentation-v1/manifest.json'),census=read(base+'evidence/terrain3d/native-numidia/next-numidia-east-census-v2.json');
if(JSON.stringify(presentation.settlements)!==JSON.stringify(census.records))throw Error('Complete original settlement census changed');
const oceanDir=base+'data/terrain3d/native-regions/numidia-east-ocean-mask-v1/',ocean=read(oceanDir+'manifest.json');
bind(oceanDir+'manifest.json');bind(oceanDir+'land.r8','raw',ocean.maskSha256);bind(local(ocean.parentManifest),'raw',ocean.parentManifestSha256);
if(fs.readFileSync(oceanDir+'land.r8').some(v=>v!==0&&v!==255))throw Error('Ocean mask must have binary source classification');
const reviewDir=process.argv.find(a=>a.startsWith('--review='))?.slice(9)??'review-1';
const review=read(out+reviewDir+'/validation.json'),window=read(out+'numidia-east-window.json'),regression=read(out+'numidia-window-regression.json');
const punicRegression=read(out+'punic-africa-window-regression.json');
if(!punicRegression.passed||punicRegression.checks!==26||review.fineHabitatControls.maximumAuthoredControlDifference>.000001||review.fineHabitatControls.authoredCoastalSamplesSeparate!==49)throw Error('Punic window or independent authored-shore proof differs');
if(!review.passed||review.failures.length||review.coverage.length!==4||review.coverage.some(c=>c.samples<4000||c.mismatches)||review.inlandRelief.length!==2||review.inlandRelief.some(r=>r.samples<4000||r.maximumDifferenceMetres>.002)||review.fineHabitatControls.samples<12000||review.fineHabitatControls.maximumBlendDifference>1/255||review.regionalOceanLandMask.samples!==14763||review.regionalOceanLandMask.mismatches||review.lakes.topologySamples!==2500||review.lakes.mismatches||review.lakes.deepBedExposedSamples||review.lakes.renderedTriangles!==19||review.lakes.maximumLevelErrorMetres>.0001||review.lakes.maximumRenderedLevelErrorMetres>.001||review.lakes.fineBedSamples<1000||review.lakes.maximumFineBedDifferenceFromDeepMetres>.002||review.sceneryContacts.samples<50||review.sceneryContacts.maximumErrorMetres>.03||review.sourceRivers!==3||review.riverTriangles<=0||review.nativeTreeInstances>256||!window.passed||window.checks!==26||!regression.passed||regression.checks!==26)throw Error('Actual GPU/water/window proof differs');
for(const [name,hash] of Object.entries(review.originalReferences))bind(out+reviewDir+'/original-'+name+'-reference.png','raw',hash);
for(const name of ['terrain3d-numidia-east-configs.mjs','terrain3d-numidia-east-fine-habitat.mjs','terrain3d-build-numidia-east-coast.gd','terrain3d-build-numidia-east-coast-v2.gd','terrain3d-numidia-east-lake-grading.mjs','terrain3d-numidia-east-lake-grading-v2.mjs','terrain3d-numidia-east-ocean-mask.cjs','terrain3d-numidia-east-manifest.mjs','native-numidia-east-review.gd','terrain-world-numidia-east-window-validate.gd','terrain3d-numidia-east-receipt.mjs'])bind(base+'tools/'+name);
for(const name of ['native-numidia-east-shore-controls.gd','native-numidia-east-shore-witness.gd','native-numidia-east-habitat-diagnostic.gd'])bind(base+'tools/'+name);
for(const path of ['Open-Eastern-Numidia-Terrain3D.cmd','Open-Eastern-Numidia-Terrain3D-Fullscreen.cmd',base+'native_numidia_east.tscn','.gitattributes'])bind(path);
const logNames=[...fine.flatMap(n=>[n+'-build',n+'-cold']),'numidia-east-review-final','numidia-east-window','numidia-east-numidia-window-regression','numidia-east-punic-africa-window-regression'];
fs.mkdirSync(out+'logs',{recursive:true});
for(const name of logNames){const bytes=fs.readFileSync('.runtime/terrain3d/'+name+'.log'),text=bytes.toString('utf8');if(/SCRIPT ERROR|SHADER ERROR|^ERROR:(?! Failed to read the root certificate store\.)/m.test(text))throw Error('Final process diagnostic: '+name);fs.writeFileSync(out+'logs/'+name+'.log',bytes);}
// Failed lake-v1 is retained explicitly, without a native validation manifest.
const failedDir=base+'data/terrain3d/native-regions/numidia-east-lake-v1/';
if(fs.existsSync(failedDir+'manifest.json'))throw Error('Failed lake candidate must not claim cold validation');
for(const file of ['build-config.json','stage.json','shore-type.res','source/manifest.json','coast/manifest.json','coast/rings.json','coast/land.r8'])bind(failedDir+file);
for(const layer of read(failedDir+'source/manifest.json').layers)bind(local(layer.path),'raw',layer.sha256);
for(const file of ['source/ATTRIBUTION.txt','coast/GSHHG-LICENSE.TXT','coast/GSHHG-COPYING.LESSERv3'])bind(failedDir+file);
const failedLog=fs.readFileSync('.runtime/terrain3d/numidia-east-lake-v1-build.log');fs.writeFileSync(out+'logs/numidia-east-lake-v1-failed-build.log',failedLog);
for(const [path,expected] of Object.entries(prior.waterBookmark.unchangedFiles))bind(path,'raw',expected);
const walk=path=>fs.readdirSync(path,{withFileTypes:true}).flatMap(e=>e.isDirectory()?walk(path+e.name+'/'):[path+e.name]);
const failedReview=read(out+'review-1/validation.json');
if(failedReview.passed||failedReview.failures.join('|')!=='Imported coastal habitat agrees with independent original GDScript climate|All three original source river records remain and produce covered ribbon geometry')throw Error('Retained failed GPU candidate differs');
for(const [name,hash] of Object.entries(failedReview.originalReferences))bind(out+'review-1/original-'+name+'-reference.png','raw',hash);
if(review.originalReferenceReuse?.sha256!==sha(fs.readFileSync(out+'review-1/validation.json')))throw Error('Original reference reuse proof is not bound');
const serializationCandidate=read(out+'review-2/validation.json');
if(serializationCandidate.passed||serializationCandidate.failures.join('|')!=='Original source references retain identical geographic poses and original/native climate probes')throw Error('Retained serialization-link candidate differs');
for(const name of ['numidia-east-habitat-diagnostic','numidia-east-shore-witness'])fs.copyFileSync('.runtime/terrain3d/'+name+'.log',out+'logs/'+name+'.log');
const evidence={};for(const path of [...walk(out+reviewDir+'/'),...walk(out+'review-1/'),...walk(out+'review-2/'),out+'habitat-diagnostic-v1.json',out+'shore-control-witness-v1.json',out+'numidia-east-window.json',out+'numidia-window-regression.json',out+'punic-africa-window-regression.json',...logNames.map(n=>out+'logs/'+n+'.log'),out+'logs/numidia-east-lake-v1-failed-build.log',out+'logs/numidia-east-review-1-failed.log',out+'logs/numidia-east-review-2-failed.log',out+'logs/numidia-east-habitat-diagnostic.log',out+'logs/numidia-east-shore-witness.log']){const b=fs.readFileSync(path);evidence[path]={sha256:sha(b),encoding:'raw',bytes:b.length};}
const receipt={schemaVersion:1,status:'native_eastern_numidia_original_relief_coast_lake_rivers_and_details_verified',regionCutovers:[],verification:{reviewDirectory:reviewDir,gpu:review,windowChecks:window.checks,numidiaWindowRegressionChecks:regression.checks,runtimeBindingUniqueInputs:runtimeInputs.size},preservation:{priorReceipt:priorPath,unchangedPriorInputs:Object.keys(prior.inputs).length-1,unchangedPriorEvidence:Object.keys(prior.evidence).length,intentionalPriorInputChange:{path:ui,oldSha256:prior.inputs[ui].sha256,newSha256:newUiHash,proof:'Removing exactly two new menu/settings buttons, two native-window path-list additions and one title assignment reconstructs the entire previous normalized UI byte sequence.'}},failedCandidate:{id:'numidia-east-lake-v1',reason:'Native 1024-node region coordinate budget rejects far-east import; last parent node also lacks full interpolation stencil. No cold manifest. V2 preserves lake/geography and uses six 2048-node regions, complete-parent-cell clamp and finite/import-count guards; no tolerance change.'},waterBookmark:prior.waterBookmark,inputs,evidence,remaining:'Private regional viewer only. Shore/bank/harbor contacts, materials/zoom edges and full building-session/gameplay parity remain campaign cutover gates. No campaign publication. Continue original western coverage after eastern Numidia.'};
receipt.verification.punicAfricaWindowRegressionChecks=punicRegression.checks;
receipt.failedGpuCandidates=[{directory:'review-1',failures:failedReview.failures,diagnosis:'Smoothed shore texture used instead of original authored-control predicate; river geometry inspected beyond original draw radius.'},{directory:'review-2',failures:serializationCandidate.failures,diagnosis:'Native checks passed; reference-link serialized-string equality rejected decimal JSON round-trip differences. Final numeric proof records geographic difference 1.776e-15 degrees and climate difference 2.776e-17, zero angle/range error.'}];
fs.writeFileSync(receiptPath,JSON.stringify(receipt,null,2)+'\n');console.log('NUMIDIA_EAST_VIEWER_RECEIPT',Object.keys(inputs).length,'inputs',Object.keys(evidence).length,'evidence',runtimeInputs.size,'unique runtime bindings',Object.keys(prior.waterBookmark.unchangedFiles).length,'unchanged original water files');
