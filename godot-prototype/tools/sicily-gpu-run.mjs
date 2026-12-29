import fs from 'node:fs';
import path from 'node:path';
import {spawn} from 'node:child_process';
// Local evidence runner: isolate test saves and shader cache from user data.
const [name,script,...args]=process.argv.slice(2);
const dummyAudio=args.includes('--test-audio-dummy');
const userArgs=args.filter(arg=>arg!=='--test-audio-dummy');
if(!name || !/^[a-z0-9_-]+$/i.test(name) || !script)throw Error('Use: name script [user arguments]');
const data=path.resolve('.runtime/gd');fs.mkdirSync(data,{recursive:true});
const logs=path.resolve('.runtime/terrain3d/sicily-island-coast-v2');fs.mkdirSync(logs,{recursive:true});
const log=fs.createWriteStream(path.join(logs,`${name}-console.log`),{flags:'wx'});
const child=spawn('C:/Users/brand/tools/godot/4.7.2-stable/Godot_v4.7.2-stable_win64_console.exe',[
  ...(dummyAudio?['--audio-driver','Dummy']:[]),
  '--rendering-driver','d3d12','--gpu-index','0','--path','godot-prototype',
  '--log-file',path.join(logs,`${name}.log`),'--script',`res://tools/${script}`,
  '--','--building-test-no-save',...userArgs
],{env:{...process.env,APPDATA:data,LOCALAPPDATA:data},stdio:['ignore','pipe','pipe']});
for(const stream of [child.stdout,child.stderr])stream.on('data',chunk=>{process.stdout.write(chunk);log.write(chunk);});
child.on('close',status=>log.end(()=>{process.exitCode=status??1;}));
