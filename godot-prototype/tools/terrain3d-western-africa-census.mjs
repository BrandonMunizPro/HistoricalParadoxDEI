import fs from 'node:fs';
import crypto from 'node:crypto';
import {lakeRecord} from './terrain3d-lake-topology.mjs';
const base='godot-prototype/',out=base+'evidence/terrain3d/native-central-maghreb/western-coverage-census-v1.json';
if(fs.existsSync(out))throw Error('Retain completed census; use a new revision');
const read=p=>JSON.parse(fs.readFileSync(base+p)),sha=p=>crypto.createHash('sha256').update(fs.readFileSync(base+p)).digest('hex');
const rad=Math.PI/180,R=6371.0088,f0=41.5*rad;
function project(lon,lat){const f=lat*rad,dl=(lon-13.5)*rad,c=Math.acos(Math.max(-1,Math.min(1,Math.sin(f0)*Math.sin(f)+Math.cos(f0)*Math.cos(f)*Math.cos(dl)))),k=c<1e-10?1:c/Math.sin(c);return [R*k*Math.cos(f)*Math.sin(dl),-R*k*(Math.cos(f0)*Math.sin(f)-Math.sin(f0)*Math.cos(f)*Math.cos(dl))];}
const records=read('data/settlement-presentation.json').records,originalLakes=read('data/lakes.json'),levels=read('data/regional/lake-levels.json'),rivers=read('data/hydrology.json').rivers;
const candidates=[];
for(const [id,frame] of [['central_maghreb',[1.7,35.4]],['western_maghreb',[-1.5,35]],['tingitana',[-5.8,34.7]]]){
 const origin=project(...frame),local=(lon,lat)=>project(lon,lat).map((v,i)=>(v-origin[i])*1000),inside=p=>p.every(v=>v>=-204800&&v<204800);
 const settlements=records.filter(r=>inside(local(r.lon,r.lat))),selectedRivers=rivers.filter(r=>(r.geometry.type==='MultiLineString'?r.geometry.coordinates:[r.geometry.coordinates]).some(line=>line.some(p=>inside(local(...p))))),lakes=[];
 for(const original of originalLakes){const xs=original.vertices.map(p=>(p[0]-origin[0])*1000),zs=original.vertices.map(p=>(p[2]-origin[1])*1000);if(Math.max(...xs)<-204800||Math.min(...xs)>=204800||Math.max(...zs)<-204800||Math.min(...zs)>=204800)continue;lakes.push(lakeRecord(original,origin,1000*(levels[original.id]??original.vertices[0][1])));}
 candidates.push({id,frameOriginLonLat:frame,originProjectedKm:origin,records:settlements,sourceRivers:selectedRivers,lakes,fullOriginalLakeBoundsCovered:lakes.every(l=>l.boundsMetres.every((v,i)=>v>=-204800&&v<204700)),regionCutover:false,viewerImplemented:false});
 console.log('WESTERN_ORIGINAL_CENSUS',id,'records',settlements.map(r=>r.name).join('|')||'(none)','rivers',selectedRivers.length,'lakes',lakes.map(l=>l.id).join('|')||'(none)');
}
const inputs={};for(const p of ['data/settlement-presentation.json','data/hydrology.json','data/lakes.json','data/regional/lake-levels.json','tools/terrain3d-lake-topology.mjs','tools/terrain3d-western-africa-census.mjs'])inputs['res://'+p]=sha(p);
fs.mkdirSync(out.slice(0,out.lastIndexOf('/')),{recursive:true});fs.writeFileSync(out,JSON.stringify({schemaVersion:1,status:'original_census_only',selectedNextArea:'central_maghreb',candidates,inputs,scope:'Original records and source water only, using the original native detail window predicate. No missing settlement is invented. Alternative local rendering windows retain canonical IDs and approval statuses; no campaign state duplication. Census alone does not establish original source precedence, detailed native geometry, rendered water or coverage between windows.'},null,2)+'\n');
