import fs from 'node:fs';
import path from 'node:path';
import crypto from 'node:crypto';
// Resource-only proof: deliberately distinct from actual original-boot GPU proof.
const project=path.resolve('godot-prototype');
const [reportArg,logArg,runtimeArg,action='seal']=process.argv.slice(2);
if(!reportArg||!logArg||!runtimeArg||!['seal','verify'].includes(action))throw Error('Use REPORT CONSOLE_LOG RUNTIME [seal|verify]');
const reportPath=path.resolve(reportArg),directory=path.join(path.dirname(reportPath),'receipt-resource-v1');
const resolve=file=>path.resolve(project,file.replace(/^res:\/\//,''));
const relative=file=>path.relative(project,file).replaceAll('\\','/');
const hash=file=>crypto.createHash('sha256').update(fs.readFileSync(file)).digest('hex');
if(action==='verify'){
 const receipt=JSON.parse(fs.readFileSync(path.join(directory,'receipt.json')));
 for(const input of receipt.inputs)if(hash(resolve(input.file))!==input.sha256)throw Error('Resource evidence changed: '+input.file);
 console.log(JSON.stringify({verified:true,kind:receipt.kind,checks:receipt.checks,inputs:receipt.inputs.length}));process.exit(0);
}
if(fs.existsSync(directory))throw Error('Retain completed resource receipt.');
const report=JSON.parse(fs.readFileSync(reportPath)),details=report.details;
if(report.passed!==true||report.failures.length||!details.entry?.startsWith('resource-only'))throw Error('Requires passing explicitly resource-only report.');
const log=fs.readFileSync(path.resolve(logArg),'utf8');
const errors=log.split(/\r?\n/).filter(line=>/ERROR:|WARNING:.*(?:leak|RID|RefCounted)/i.test(line)&&line.trim()!=='ERROR: Failed to read the root certificate store.');
if(errors.length)throw Error(errors.join('\n'));
if(!log.includes('NATIVE_OWNER_VALIDATION')||!log.includes('"passed":true'))throw Error('No completed passing resource marker.');
const runtimePath=path.resolve(runtimeArg),runtime=JSON.parse(fs.readFileSync(runtimePath));
fs.mkdirSync(directory);const inputs=[],seen=new Set();
function bind(file,expected,source){
 const actual=hash(file);if(expected&&actual!==expected)throw Error('Resource input changed: '+file);
 if(!seen.has(file)){seen.add(file);inputs.push({file:relative(file),sha256:actual,...(source?{source}:{})});}
}
function source(file,expected){
 const snapshot=runtime.sourceSnapshots?.[file];
 if(snapshot&&hash(resolve(snapshot))===expected){bind(resolve(snapshot),expected,file);return;}
 const original=resolve(file);if(hash(original)!==expected)throw Error('Source changed before sealing: '+file);
 if(/\.(gd|gdshader|gdshaderinc|mjs)$/.test(file)){
  const target=path.join(directory,'source',file.slice(6)+'.txt');fs.mkdirSync(path.dirname(target),{recursive:true});fs.copyFileSync(original,target,fs.constants.COPYFILE_EXCL);bind(target,expected,file);
 }else bind(original,expected);
}
bind(reportPath);bind(runtimePath);
for(const [file,sha] of Object.entries(runtime.bindings))source(file,sha);
for(const [file,sha] of Object.entries(details.sourceHashes))source(file,sha);
const consolePath=path.join(directory,'logs/console.txt');fs.mkdirSync(path.dirname(consolePath));fs.copyFileSync(path.resolve(logArg),consolePath);bind(consolePath);
const tool='res://tools/poc-resource-evidence-seal.mjs';source(tool,hash(resolve(tool)));
const receipt={schemaVersion:1,kind:'resource-only-native-surface-qualification',entry:details.entry,scope:details.scope,checks:report.checks,inputs,passed:true,wholeRegionImplemented:false,userApproved:false};
fs.writeFileSync(path.join(directory,'receipt.json'),JSON.stringify(receipt,null,2)+'\n',{flag:'wx'});
console.log(JSON.stringify({sealed:relative(path.join(directory,'receipt.json')),kind:receipt.kind,checks:receipt.checks,inputs:inputs.length}));
