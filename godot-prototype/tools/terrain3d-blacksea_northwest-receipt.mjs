import fs from 'node:fs';
import crypto from 'node:crypto';
const base='godot-prototype/',out=base+'evidence/terrain3d/blacksea_northwest-coverage-v1/receipt.json';
const hash=(path,encoding='raw')=>{const b=fs.readFileSync(base+path.replace('res://',''));return crypto.createHash('sha256').update(encoding==='utf8-lf'?b.toString('utf8').replace(/\r\n/g,'\n'):b).digest('hex');};
const verify=r=>{let count=0;for(const [p,b] of Object.entries(r.inputs)){if(hash(p,b.encoding)!==b.sha256)throw Error('Changed input '+p);count++;}for(const p of r.reports){const report=JSON.parse(fs.readFileSync(base+p.replace('res://','')));if(!report.passed||report.failures.length)throw Error('Rejected report '+p);}console.log('BLACKSEA_NORTHWEST_RECEIPT_OK',count,'inputs',r.reports.length,'reports');};
if(process.argv.includes('--verify')){verify(JSON.parse(fs.readFileSync(out)));process.exit(0);}
if(fs.existsSync(out))throw Error('Retain completed receipt');
const inputs={},bind=(p,encoding='raw')=>inputs[p]={sha256:hash(p,encoding),encoding};
const read=p=>JSON.parse(fs.readFileSync(base+p.replace('res://','')));
const parent='res://data/terrain3d/native-regions/blacksea_northwest-v1/manifest.json',presentation='res://data/terrain3d/native-regions/blacksea_northwest-presentation-v1/manifest.json',additions='res://data/terrain3d/continuous-base/detail-blacksea_northwest-v1.json';
for(const p of [parent,presentation,additions])bind(p);
for(const [p,b] of Object.entries(read(presentation).sources)){if(hash(p,b.encoding)!==b.sha256)throw Error('Presentation input changed '+p);inputs[p]=b;}
const m=read(parent);if(m.status!=='cold_verified_native_parent'||m.imageSize[0]!==4096||m.imageSize[1]!==4096||Object.keys(m.nativeHashes).length!==16||m.importChecks!==4356||m.maximumImportErrorMetres>=.002)throw Error('Cold proof incomplete');
for(const [p,h] of Object.entries(m.sources)){if(hash(p)!==h)throw Error('Parent source changed '+p);bind(p);}
for(const [name,h] of Object.entries(m.nativeHashes)){const p=m.nativeDirectory+'/'+name;if(hash(p)!==h)throw Error('Native region changed '+p);bind(p);}
for(const p of ['campaign_continuous_catalog.gd','campaign_continuous_terrain.gd','campaign_native_owner.gd','campaign_coarse_stream.gd','campaign_fine_stream.gd','campaign_region_cache.gd','campaign_native_features.gd','campaign_water_lod.gd','tools/campaign-blacksea_northwest-validate.gd','tools/campaign-coverage-audit.gd','tools/terrain3d-blacksea_northwest-receipt.mjs'])bind('res://'+p);
for(const p of ['tools/campaign-sardinia-validate.gd','tools/campaign-native-owner-validate.gd','data/terrain3d/continuous-base/detail-catalog-v1.json','data/terrain3d/continuous-base/detail-additions-v2.json'])bind('res://'+p);
bind('res://tools/blacksea_northwest-original-source-validate.gd');
bind('res://tools/terrain3d-staged-integrity.mjs');
const latest=(folder)=>{const root=base+'evidence/terrain3d/'+folder+'/';for(const d of fs.readdirSync(root).sort().reverse()){const p=root+d+'/validation.json';if(fs.existsSync(p)&&JSON.parse(fs.readFileSync(p)).passed)return 'res://'+p.slice(base.length);}throw Error('No passing report '+folder);};
const reports=[latest('blacksea_northwest-coverage'),latest('coverage-audit'),latest('blacksea_northwest-source')];for(const p of reports)bind(p);
const captureFolder=reports[0].replace('validation.json','');
for(const name of fs.readdirSync(base+captureFolder.replace('res://','')))if(name.endsWith('.png'))bind(captureFolder+name);
for(const name of ['cold.log','gpu.log','routing.log','source.log','manifest.log'])bind('res://evidence/terrain3d/blacksea_northwest-coverage-v1/'+name);
const receipt={schemaVersion:1,regionCutover:false,inputs,reports,scope:'New Northwestern Black Sea regional parent/presentation and additive route, original sources and passing private campaign evidence. No fine-shore, lakebed/visibility/contact, gameplay or full migration certificate.'};
verify(receipt);fs.mkdirSync(out.slice(0,out.lastIndexOf('/')),{recursive:true});fs.writeFileSync(out,JSON.stringify(receipt,null,2)+'\n');
