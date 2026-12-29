import fs from 'node:fs';
import path from 'node:path';
import crypto from 'node:crypto';

const project=path.resolve('godot-prototype');
const base='evidence/terrain3d/sicily-coast-2026-12-28/final_v1/';
const prior='evidence/terrain3d/sicily-quality-2026-12-28/v1/';
const output=path.join(project,base);
const read=file=>JSON.parse(fs.readFileSync(path.join(project,file),'utf8'));
const hash=file=>crypto.createHash('sha256').update(fs.readFileSync(path.join(project,file))).digest('hex');
const receiptPath=base+'receipt.json';
if(process.argv.includes('--verify')){
  const receipt=read(receiptPath);
  const failures=Object.entries(receipt.inputs).filter(([file,digest])=>hash(file)!==digest).map(([file])=>file);
  console.log(JSON.stringify({passed:!failures.length,bindings:Object.keys(receipt.inputs).length,checks:receipt.checks,failures}));
  if(failures.length)process.exitCode=1;
}else{
  for(const file of ['capture-audit.json','review.html','receipt.json'])if(fs.existsSync(path.join(output,file)))throw Error('Keep completed evidence: '+file);
  const arg=name=>{const value=process.argv.find(a=>a.startsWith(`--${name}=`))?.slice(name.length+3);if(!value)throw Error('Supply --'+name+'=project-relative-report');return value;};
  const reports=[
    'evidence/terrain3d/sicily-island-coast-source/2026-12-28T12-38-16/validation.json',
    'evidence/terrain3d/sicily-coast-seams/2026-12-28T12-58-43/validation.json',
    'evidence/terrain3d/sicily-routing/2026-12-28T13-01-32/validation.json',
    arg('review'),arg('ui'),arg('perimeter'),arg('fine'),arg('launch'),
  ];
  const results=reports.map(read);
  if(results.some(r=>!r.passed || r.failures?.length))throw Error('Every final report must pass');
  const failures=[],inputs={};let checks=0;
  const check=(value,message)=>{checks++;if(!value)failures.push(message);};
  const bind=file=>{inputs[file]=hash(file);};
  const verifySources=hashes=>{for(const [file,digest] of Object.entries(hashes||{})){check(hash(file)===digest,'Current source matches tested revision: '+file);bind(file);}};
  for(let i=0;i<reports.length;i++){bind(reports[i]);verifySources(results[i].sourceHashes||results[i].details?.sourceHashes);}
  const review=results[3].details;
  check(review.witnesses.length===15,'All 15 original town records tested');
  check(review.witnesses.every(w=>w.contacts.houses>0 && w.contacts.invalid===0 && w.contacts.maximumCornerContactErrorMetres<.25),'Every placed town footprint and support is on actual native land');
  check(review.controller.fineStream.profile.maxResidentTiles<=4,'Final review retains four-tile bound');
  const core=read('data/terrain3d/sicily-native/island-coast-v2/manifest.json');
  check(core.coldChecks===2622 && Object.keys(core.nativeHashesByPath).length===69,'All 69 native regions cold-verified');
  check(hash('../data/geography/source-cache/gshhg.zip')===core.sourceArchiveSha256,'Exact original authorized coast archive');bind('../data/geography/source-cache/gshhg.zip');
  for(const [file,digest] of Object.entries({...core.sources,...core.nativeHashesByPath})){
    const name=file.replace(/^res:\/\//,'');check(hash(name)===digest,'Native/source binding: '+name);bind(name);
  }
  for(const name of ['manifest.json','stage.json','parent/manifest.json','taormina/manifest.json','etna/manifest.json','coast/manifest.json','water-shore-type.res','water-shore-type.r8','rings.json','GSHHG-LICENSE.TXT','GSHHG-COPYING.LESSERv3'])bind('data/terrain3d/sicily-native/island-coast-v2/'+name);
  const frozen=read(prior+'frozen-inputs.json');
  for(const [file,digest] of Object.entries(frozen.hashes)){check(hash(file)===digest,'Accepted original input preserved: '+file);bind(file);}
  const historical=read(prior+'receipt-v2.json');bind(prior+'receipt-v2.json');
  for(const [file,digest] of Object.entries(historical.inputs)){
    const actual=hash(file)===digest?file:prior+'published-substep-source/'+path.basename(file);
    check(hash(actual)===digest,'Historical first-pass binding retained: '+file);bind(actual);
  }
  for(const index of ['archived-log-bindings.json','archived-final-log-bindings.json']){
    const logArchive=read(base+index);bind(base+index);
    for(const [file,digest] of Object.entries(logArchive)){check(hash(base+file)===digest,'Retained positive/diagnostic console binding: '+file);bind(base+file);}
  }
  const captured=read(base+'native-ground/captures.json');verifySources(captured.sourceHashes);bind(base+'native-ground/captures.json');
  const catalog=read('data/terrain3d/review/sicily-quality-2026-12-28-v1.json');
  check(captured.records.length===catalog.records.length,'Eight final matched witnesses');
  const records=[];
  for(const record of catalog.records){
    const original=read(prior+'original/'+record.id+'.json');
    const after=read(base+'native-ground/'+record.id+'.json');
    check(after.id===record.id && JSON.stringify(after.pose)===JSON.stringify(record.pose) && after.settled,'Exact ready catalog pose: '+record.id);
    check(after.gpu===original.gpu && JSON.stringify(after.viewport)===JSON.stringify(original.viewport),'Matched GPU/viewport: '+record.id);
    check(Math.hypot(...after.camera.position.map((v,i)=>v-original.camera.position[i]))<1e-5,'Matched original eye: '+record.id);
    check(['pitch','yaw','distance','fov','near','far'].every(key=>Math.abs(after.camera[key]-original.camera[key])<1e-5),'Matched camera scalars: '+record.id);
    check(after.cameraMatch.positionErrorMetres<.1 && after.cameraMatch.basisError<1e-5 && after.cameraMatch.fovError<1e-5,'Native camera conversion: '+record.id);
    check(after.controller.presented && after.controller.area==='sicily' && !after.controller.referenceWorldVisible && !after.controller.referenceCameraCurrent,'Native-only Sicily: '+record.id);
    check(after.controller.campaignCameraUnchanged && after.controller.campaignPublicationUnchanged,'Original state services retained: '+record.id);
    check(after.controller.fineStream.profile.maxResidentTiles<=4,'Bounded fine ground: '+record.id);
    check(after.controller.sicilyContacts.sourceCatanaParts===747 && !after.controller.sicilyContacts.error,'Original Catana source geometry retained: '+record.id);
    for(const folder of [prior+'original/',prior+'native-before/',base+'native-ground/'])for(const ext of ['json','png'])bind(folder+record.id+'.'+ext);
    records.push({id:record.id,name:record.name,cameraMatch:after.cameraMatch,nativeSurface:after.nativeSurface});
  }
  check(new Set(captured.records.map(r=>r.controller.nativeCamera)).size===1 && new Set(captured.records.map(r=>r.controller.nativeWorld)).size===1,'Matched capture travel uses one camera/world');
  for(const report of [reports[3],reports[4],reports[5],reports[6],reports[7]]){
    const dir=path.dirname(report);
    for(const file of fs.readdirSync(path.join(project,dir)))if(/\.(png|json)$/.test(file))bind(dir+'/'+file);
  }
  const logs=arg('logs').split(',');const logResults=[];
  for(const file of logs){
    const text=fs.readFileSync(path.join(project,file),'utf8');bind(file);
    const errors=text.split(/\r?\n/).filter(line=>/^(?:ERROR:|SCRIPT ERROR:|SHADER ERROR:)/.test(line) && !line.includes('Failed to read the root certificate store.'));
    check(!errors.length && !/Leaked instance dependency|RIDs of type .* were leaked|Leaked .*buffer|ObjectDB instances leaked/.test(text),'Clean final console: '+file);
    logResults.push({file,errors,knownCertificateStartupError:text.includes('Failed to read the root certificate store.')});
  }
  const audit={passed:!failures.length,checks,failures,records,sourceOracleChecks:results[0].checks,seamProbes:results[1].details.edgeProbes,logResults,performance:review.performance,userApproved:false,regionCutover:false,scope:'Final source/native preservation, actual continuous map validation and matched GPU evidence. Visual approval is the user\'s separate decision. Authored shelf and interpolated 25 m coast are not new measured bathymetry/relief.'};
  fs.writeFileSync(path.join(output,'capture-audit.json'),JSON.stringify(audit,null,2)+'\n');
  if(failures.length)throw Error(JSON.stringify(failures));
  const esc=s=>String(s).replaceAll('&','&amp;').replaceAll('<','&lt;').replaceAll('"','&quot;');
  const relative=file=>path.relative(output,path.join(project,file)).replaceAll('\\','/');
  const figure=(label,file)=>`<figure><figcaption>${esc(label)}</figcaption><a href="${relative(file)}"><img loading="lazy" src="${relative(file)}" alt="${esc(label)}"></a></figure>`;
  const rows=catalog.records.map(r=>`<section id="${esc(r.id)}"><h2>${esc(r.name)}</h2><div class="views">${figure('Original POC',prior+'original/'+r.id+'.png')}${figure('Native before quality work',prior+'native-before/'+r.id+'.png')}${figure('Current native Sicily',base+'native-ground/'+r.id+'.png')}</div></section>`).join('\n');
  const towns=review.witnesses.map(r=>`<details><summary>${esc(r.key)} — ${r.contacts.houses} placed houses; max corner error ${(r.contacts.maximumCornerContactErrorMetres*100).toFixed(1)} cm</summary>${figure(r.key,path.dirname(reports[3])+'/'+r.key+'.png')}</details>`).join('\n');
  const extra=fs.readdirSync(path.join(project,path.dirname(reports[5]))).filter(f=>f.endsWith('.png')).map(file=>figure(file,path.dirname(reports[5])+'/'+file)).join('');
  const uiViews=['desktop.png','small.png','modal-small.png'].map(file=>figure(file,path.dirname(reports[4])+'/'+file)).join('');
  fs.writeFileSync(path.join(output,'review.html'),`<!doctype html><html lang="en"><meta charset="utf-8"><meta name="viewport" content="width=device-width"><title>Sicily review</title><style>body{font:16px system-ui;background:#171b1e;color:#eee;margin:24px}a{color:#9bd8ff}nav{position:sticky;top:0;background:#171b1ef5;padding:12px;display:flex;gap:12px;flex-wrap:wrap}.views{display:grid;grid-template-columns:repeat(3,1fr);gap:12px}figure{margin:0 0 20px}img{width:100%;height:auto}figcaption{margin:8px 0}section{scroll-margin-top:70px;margin:36px 0}details{margin:16px 0;max-width:1200px}summary{cursor:pointer}p{max-width:1150px}@media(max-width:1100px){.views{grid-template-columns:1fr}}</style><h1>Sicily — ready for visual review</h1><p>Original source geography and town identities, native Terrain3D shoreline/cliffs, accepted plugin water, protected Taormina/Etna detail and original campaign UI. Implementation checks and visual approval are separate. No user approval is recorded here.</p><p>Use the existing launcher with <code>.\\Open-Continuous-Campaign.cmd --view=etna</code> to start at the original Etna view, or <code>--view=catana</code> for Catana. F11 enters fullscreen; Escape returns. The POC's cyan inland water overlays are reference defects. Native colors/PBR and water/wind phases differ. Distant views use the existing lower-resolution terrain/water LOD; screenshots do not certify every subgrid outline.</p><p><a href="capture-audit.json">Final audit</a> · <a href="receipt.json">Immutable input/evidence receipt</a> · <a href="${relative(reports[3])}">All 15 towns, contacts, picking, water, camera, save and travel</a> · <a href="${relative(reports[4])}">UI/window regression</a> · <a href="${relative(reports[5])}">Islands/capes and actual GPU ground proof</a></p><p>Measured frame intervals (120 frames per pose, RTX 3060 D3D12): ${review.performance.map(r=>`${esc(r.pose)} median ${r.medianFrameMs.toFixed(2)} ms / p95 ${r.p95FrameMs.toFixed(2)} ms`).join('; ')}. Contact refreshes occur on terrain publication, not every frame; maximum ${review.controller.sicilyContacts.maxRefreshMs.toFixed(1)} ms. Cold scene initialization and publication hitches remain visible loading costs, not a 60 FPS guarantee.</p><nav>${catalog.records.map(r=>`<a href="#${r.id}">${esc(r.id)}</a>`).join('')}<a href="#towns">All towns</a><a href="#perimeter">Islands/capes</a><a href="#ui">Campaign UI</a></nav>${rows}<section id="towns"><h2>Every original Sicily presentation record</h2>${towns}</section><section id="perimeter"><h2>Additional native island/cape and strategic views</h2><div class="views">${extra}</div></section><section id="ui"><h2>Original campaign UI and window controls</h2><div class="views">${uiViews}</div></section></html>`);
  for(const file of ['capture-audit.json','review.html'])bind(base+file);
  for(const file of ['tools/campaign-sicily-coast-review.mjs','tools/terrain3d-sicily-island-coast-build-v2.mjs','tools/terrain3d-sicily-coast-native-v2.gd','tools/sicily-island-coast-source-validate.gd','tools/sicily-island-coast-seams-validate.gd','tools/campaign-sicily-routing-validate.gd','tools/campaign-sicily-review-validate.gd','tools/campaign-sicily-ui-validate.gd','tools/campaign-sicily-perimeter-validate.gd','tools/campaign-fine-stream-validate.gd','tools/sicily-gpu-run.mjs','campaign_continuous_boot.gd','campaign_native_owner.gd','campaign_native_features.gd','campaign_sicily_contacts.gd','campaign_sicily_labels.gd','campaign_fine_stream.gd','sicily_coastal_map.gd','sicily_coastal.tscn','campaign_sicily_ground.gd','campaign_sicily_lighting.gd','campaign_water_lod.gd','Open-Continuous-Campaign.cmd']){
    // Root launcher is outside the project, while all engine code is inside it.
    bind(file==='Open-Continuous-Campaign.cmd'?'../'+file:file);
  }
  const receipt={schemaVersion:1,status:'sicily_implemented_pending_user_review',wholeRegionImplemented:true,userApproved:false,regionCutover:false,reports,checks:results.map(r=>r.checks).concat(checks),inputs,scope:audit.scope};
  fs.writeFileSync(path.join(output,'receipt.json'),JSON.stringify(receipt,null,2)+'\n');
  console.log(JSON.stringify({passed:true,checks:receipt.checks,bindings:Object.keys(inputs).length,gallery:base+'review.html'}));
}
