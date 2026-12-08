import fs from 'node:fs';
import crypto from 'node:crypto';
const base='godot-prototype/',old='data/terrain3d/native-regions/calabria-strait-v1/',next='data/terrain3d/native-regions/calabria-strait-v2/';
const sha=b=>crypto.createHash('sha256').update(b).digest('hex'),hash=p=>sha(fs.readFileSync(p)),read=p=>JSON.parse(fs.readFileSync(p));
if(fs.existsSync(base+next+'manifest.json')||fs.existsSync(base+next+'stage.json'))throw Error('Retain completed/staged derivatives');
const a=read(base+old+'coast/manifest.json'),b=read(base+next+'coast/manifest.json');
if(a.maskSha256!==b.maskSha256||hash(base+old+'coast/land.r8')!==hash(base+next+'coast/land.r8'))throw Error('Cannot reuse geometry after a mask change');
const stage=read(base+old+'stage.json');
for(const [p,h] of Object.entries(stage.sources))if(hash(p.replace('res://',base))!==h)throw Error('Staged source changed: '+p);
fs.mkdirSync(base+next+'regions',{recursive:true});
for(const name of fs.readdirSync(base+old+'regions')){fs.copyFileSync(base+old+'regions/'+name,base+next+'regions/'+name,fs.constants.COPYFILE_EXCL);if(hash(base+old+'regions/'+name)!==hash(base+next+'regions/'+name))throw Error('Native copy changed');}
fs.copyFileSync(base+old+'shore-type.res',base+next+'shore-type.res',fs.constants.COPYFILE_EXCL);
stage.nativeDirectory='res://'+next+'regions';stage.shoreType='res://'+next+'shore-type.res';
for(const p of Object.keys(stage.sources))if(p.startsWith('res://'+old+'coast/')||p==='res://'+old+'shore-type.res'){delete stage.sources[p];const replacement=p.replace(old,next);stage.sources[replacement]=hash(replacement.replace('res://',base));}
stage.identicalStageReuse={sourceStage:'res://'+old+'stage.json',sourceStageSha256:hash(base+old+'stage.json'),maskSha256:a.maskSha256,reason:'Original mainland run audit yielded identical grid-node land classification. Same original DEM, parent and coastline catalog; reuse saved native geometry byte-for-byte and perform separate cold verification.'};
fs.writeFileSync(base+next+'stage.json',JSON.stringify(stage,null,2)+'\n');console.log('SOUTH_IDENTICAL_NATIVE_STAGE_REUSED',fs.readdirSync(base+next+'regions').length,'native files');
