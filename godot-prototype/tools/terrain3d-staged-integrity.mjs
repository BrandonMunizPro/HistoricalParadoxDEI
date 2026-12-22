import {execFileSync} from 'node:child_process';
import {createHash} from 'node:crypto';

// Check the actual Git index, including raw bytes, before publishing terrain.
const receiptPath=process.argv[2];
if(!receiptPath)throw Error('Pass the current receipt path relative to the repository');
const local=p=>p.startsWith('res://')?'godot-prototype/'+p.slice(6):p;
const blob=p=>execFileSync('git',['show',':'+local(p)],{maxBuffer:128*1024*1024});
const read=p=>JSON.parse(blob(p));
const verified=new Set();
function check(p,b){
  const encoding=typeof b==='string'?'raw':b.encoding;
  const expected=typeof b==='string'?b:b.sha256;
  const key=local(p)+'|'+encoding+'|'+expected;
  if(verified.has(key))return;
  let bytes=blob(p);
  if(encoding==='utf8-lf')bytes=bytes.toString('utf8').replace(/\r\n/g,'\n');
  if(createHash('sha256').update(bytes).digest('hex')!==expected)throw Error('Staged bytes differ: '+p);
  verified.add(key);
}
const receipt=read(receiptPath);
for(const [p,b] of Object.entries(receipt.inputs))check(p,b);
for(const p of receipt.reports){const r=read(p);if(!r.passed||r.failures.length)throw Error('Rejected staged report '+p);}
const code=blob('res://campaign_continuous_catalog.gd').toString('utf8');
let catalogs=[...new Set(code.match(/res:\/\/data\/terrain3d\/continuous-base\/detail[^"\s]*\.json/g))];
if(catalogs.some(p=>p.endsWith('detail-additions-v2.json')))catalogs=catalogs.filter(p=>!p.endsWith('detail-additions-v1.json'));
let parents=0;
for(const path of catalogs){
  const catalog=read(path);
  for(const [p,b] of Object.entries(catalog.sources))check(p,b);
  for(const record of catalog.records){
    if(!record.parentManifest)continue;
    const parent=read(record.parentManifest);parents++;
    for(const [p,b] of Object.entries(parent.sources))check(p,b);
    for(const [name,h] of Object.entries(parent.nativeHashes))check(parent.nativeDirectory+'/'+name,h);
  }
}
console.log('STAGED_TERRAIN_INTEGRITY_OK',verified.size,'bindings',catalogs.length,'active catalogs',parents,'parent entries',receipt.reports.length,'passing reports');
