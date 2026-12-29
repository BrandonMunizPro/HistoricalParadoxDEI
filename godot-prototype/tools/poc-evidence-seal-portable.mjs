import fs from 'node:fs';
import path from 'node:path';
import crypto from 'node:crypto';

// Seal a completed, scoped actual-POC run without rewriting its report or older
// source revisions. Historical source snapshots, rather than today's code,
// establish what the GPU process verified.
const project=path.resolve('godot-prototype');
const [reportArg,logArg,action='seal']=process.argv.slice(2);
if(!reportArg||!logArg||!['seal','verify'].includes(action))throw Error('Usage: node poc-evidence-seal-portable.mjs REPORT CONSOLE_LOG [seal|verify]');
const reportPath=path.resolve(reportArg), logPath=path.resolve(logArg);
const destination=path.join(path.dirname(reportPath),'receipt-v2');
const receiptPath=path.join(destination,'receipt.json');
const hash=file=>crypto.createHash('sha256').update(fs.readFileSync(file)).digest('hex');
const relative=file=>path.relative(project,file).replaceAll('\\','/');
const resolve=file=>path.resolve(project,file.replace(/^res:\/\//,''));
if(action==='verify'){
 const receipt=JSON.parse(fs.readFileSync(receiptPath));
 for(const input of receipt.inputs)if(hash(resolve(input.file))!==input.sha256)throw Error('Evidence changed: '+input.file);
 console.log(JSON.stringify({verified:true,inputs:receipt.inputs.length,scope:receipt.scope,wholeRegionImplemented:receipt.wholeRegionImplemented,userApproved:false}));
 process.exit(0);
}
if(fs.existsSync(destination))throw Error('Retain completed receipt; refusing overwrite.');
const report=JSON.parse(fs.readFileSync(reportPath));
if(report.passed!==true||!Array.isArray(report.failures)||report.failures.length)throw Error('Only completed zero-failure reports can be sealed.');
const details=report.details??report;
const manifestPath=resolve(details.runtimeManifest);
const manifest=JSON.parse(fs.readFileSync(manifestPath));
if(manifest.entry!=='res://campaign_boot.tscn'||manifest.world!=='res://world.tscn'||manifest.mode!=='development_candidate'||manifest.userApproved!==false)throw Error('Unexpected original-POC development manifest contract.');
if(manifest.regionalImplementationComplete&&(!Array.isArray(manifest.verifiedEvidence)||manifest.verifiedEvidence.length<4))throw Error('Review-ready manifests require linked completed evidence.');
const log=fs.readFileSync(logPath,'utf8');
const errors=log.split(/\r?\n/).filter(line=>/SCRIPT ERROR:|SHADER ERROR:|ERROR:|WARNING:.*(?:leak|RefCounted|RID)/i.test(line)&&line.trim()!=='ERROR: Failed to read the root certificate store.');
if(errors.length)throw Error('Unresolved console errors: '+errors.join('\n'));
if(!/CAMPAIGN_UI_VALIDATION PASS|NATIVE_OWNER_VALIDATION.*"passed":true/.test(log))throw Error('Missing completed passing GPU console marker.');
const inputs=[];const seen=new Set();
function bind(file,expected,source){
 const absolute=resolve(file);const actual=hash(absolute);
 if(expected&&actual!==expected)throw Error('Binding differs: '+file);
 if(!seen.has(absolute)){inputs.push({file:relative(absolute),sha256:actual,...(source?{source}: {})});seen.add(absolute);}
}
bind(relative(reportPath));bind(relative(manifestPath));
fs.mkdirSync(destination);
const archivedConsole=path.join(destination,'console.txt');
fs.copyFileSync(logPath,archivedConsole,fs.constants.COPYFILE_EXCL);bind(relative(archivedConsole));
for(const proof of manifest.verifiedEvidence??[]){
 bind(proof.file,proof.sha256);
 if(proof.receipt){
  bind(proof.receipt,proof.receiptSha256);
  const child=JSON.parse(fs.readFileSync(resolve(proof.receipt)));
  for(const input of child.inputs)bind(input.file,input.sha256,input.source);
 }
}
for(const [source,expected] of Object.entries(manifest.bindings)){
 const snapshot=manifest.sourceSnapshots?.[source];
 bind(snapshot??source,expected,source);
}
const pending=[];
for(const [file,expected] of Object.entries(details.sourceHashes??{})){
 const source='res://'+file.replace(/^res:\/\//,'');
 const snapshot=manifest.sourceSnapshots?.[source];
 if(snapshot){bind(snapshot,expected,source);continue;}
 if(hash(resolve(source))!==expected){
  const candidates=[path.join(path.dirname(reportPath),'receipt-v1/source',source.slice(6)+'.txt'),path.join(path.dirname(reportPath),'source',source.slice(6)+'.txt')];
  const archived=candidates.find(file=>fs.existsSync(file)&&hash(file)===expected);
  if(!archived)throw Error('Report source has no matching archive: '+source);
  bind(relative(archived),expected,source);continue;
 }
 if(/\.(gd|ps1|tscn)$/.test(file))pending.push({source,expected});else bind(source,expected);
}
for(const file of fs.readdirSync(path.dirname(reportPath)))if(file.endsWith('.png'))bind(relative(path.join(path.dirname(reportPath),file)));
for(const item of pending){
 const target=path.join(destination,'source',item.source.slice(6)+'.txt');
 fs.mkdirSync(path.dirname(target),{recursive:true});fs.copyFileSync(resolve(item.source),target,fs.constants.COPYFILE_EXCL);
 bind(relative(target),item.expected,item.source);
}
bind('res://tools/poc-evidence-seal-portable.mjs');
const receipt={schemaVersion:2,kind:'actual-original-poc-scoped-gpu-evidence',scope:details.scope,report:relative(reportPath),runtimeManifest:details.runtimeManifest,checks:report.checks,passed:true,inputs,wholeRegionImplemented:manifest.regionalImplementationComplete,userApproved:false,limitations:'Only this report\'s recorded views and assertions are verified. Technical checks do not establish whole-island visual quality, final performance parity, regional publication or user approval.'};
if(manifest.regionalImplementationComplete)receipt.limitations='Technical integration is backed by the linked regional, water, UI and matched-reference evidence. User approval and final FPS parity are not claimed.';
fs.writeFileSync(receiptPath,JSON.stringify(receipt,null,2)+'\n',{flag:'wx'});
console.log(JSON.stringify({sealed:relative(receiptPath),inputs:inputs.length,checks:report.checks,wholeRegionImplemented:manifest.regionalImplementationComplete,userApproved:false}));
