// Static COLLADA conversion only. Preserves authored topology/UVs; creates no architecture.
// Derivative art remains CC-BY-SA-3.0, Wildfire Games and contributors.
import fs from 'node:fs';
import assert from 'node:assert/strict';
import {Matrix3,Matrix4,Vector3} from 'three';
const base='godot-prototype/assets/settlement-buildings/';
const attributes=s=>Object.fromEntries([...s.matchAll(/([\w:]+)="([^"]*)"/g)].map(m=>[m[1],m[2]]));
function parse(xml){
  const root={name:'root',children:[],text:''},stack=[root];
  for(const token of xml.match(/<[^>]*>|[^<]+/g)){
    if(token.startsWith('<?')||token.startsWith('<!'))continue;
    if(token.startsWith('</')){stack.pop();continue;}
    if(token.startsWith('<')){const name=/^<([\w:]+)/.exec(token)[1];const node={name,a:attributes(token),children:[],text:''};stack.at(-1).children.push(node);if(!token.endsWith('/>'))stack.push(node);}
    else stack.at(-1).text+=token;
  }
  assert.equal(stack.length,1);return root;
}
const children=(node,name)=>node.children.filter(n=>n.name===name);
const descendants=(node,name)=>node.children.flatMap(n=>[...(n.name===name?[n]:[]),...descendants(n,name)]);
const numbers=s=>s.trim().split(/\s+/).map(Number);
const all=[];
for(const name of ['farmstead','blacksmith','temple','storehouse','dock','corral','market','civic_centre']){
  const actor=parse(fs.readFileSync(base+'source/actors/structures/romans/'+name+'.xml','utf8'));
  const source=descendants(actor,'mesh')[0].text.trim();
  const xml=parse(fs.readFileSync(base+'source/meshes/'+source,'utf8'));
  assert(!descendants(xml,'controller').length,'Skinned geometry requires a separate importer');
  const geometries=new Map(descendants(xml,'geometry').map(n=>[n.a.id,n]));
  const zUp=descendants(xml,'up_axis')[0]?.text.trim()==='Z_UP';
  const positions=[],normals=[],uv=[],uv2=[];
  function geometry(node,transform){
    const sources=new Map(descendants(node,'source').map(n=>[n.a.id,{data:numbers(descendants(n,'float_array')[0].text),stride:Number(descendants(n,'accessor')[0].a.stride??1)}]));
    const vertices=new Map(descendants(node,'vertices').map(n=>[n.a.id,children(n,'input').find(i=>i.a.semantic==='POSITION').a.source.slice(1)]));
    const normalMatrix=new Matrix3().getNormalMatrix(transform);
    for(const primitive of [...descendants(node,'triangles'),...descendants(node,'polylist')]){
      const inputs=children(primitive,'input').map(n=>n.a),stride=Math.max(...inputs.map(n=>Number(n.offset)))+1;
      const p=numbers(children(primitive,'p')[0].text),vcount=children(primitive,'vcount')[0];
      const counts=vcount?numbers(vcount.text):Array(Number(primitive.a.count)).fill(3);let cursor=0;
      function emit(index){
        for(const input of inputs){
          let id=input.source.slice(1);if(input.semantic==='VERTEX')id=vertices.get(id);
          const row=sources.get(id),start=p[index*stride+Number(input.offset)]*row.stride,v=row.data.slice(start,start+row.stride);
          if(input.semantic==='VERTEX'||input.semantic==='NORMAL'){
            const q=new Vector3(...v);if(input.semantic==='VERTEX')q.applyMatrix4(transform);else q.applyMatrix3(normalMatrix).normalize();
            (input.semantic==='VERTEX'?positions:normals).push(q.x,zUp?q.z:q.y,zUp?-q.y:q.z);
          }else if(input.semantic==='TEXCOORD')(Number(input.set??0)===1?uv2:uv).push(v[0],1-v[1]);
        }
      }
      for(const count of counts){for(let j=1;j<count-1;j++){emit(cursor);emit(cursor+j+1);emit(cursor+j);}cursor+=count;}
      assert.equal(cursor*stride,p.length);
    }
  }
  function visit(node,parent){
    const transform=parent.clone();
    for(const child of node.children){
      const v=numbers(child.text||'0'),m=new Matrix4();
      if(child.name==='matrix')m.set(...v);
      else if(child.name==='translate')m.makeTranslation(...v);
      else if(child.name==='scale')m.makeScale(...v);
      else if(child.name==='rotate')m.makeRotationAxis(new Vector3(...v.slice(0,3)),v[3]*Math.PI/180);
      else continue;
      transform.multiply(m);
    }
    for(const instance of children(node,'instance_geometry'))geometry(geometries.get(instance.a.url.slice(1)),transform);
    for(const child of children(node,'node'))visit(child,transform);
  }
  const scene=descendants(xml,'visual_scene')[0];for(const node of children(scene,'node'))visit(node,new Matrix4());
  assert(positions.length>0);assert.equal(positions.length,normals.length);assert.equal(positions.length/3,uv.length/2);
  const texture=Object.fromEntries(descendants(actor,'texture').map(n=>[n.a.name,n.a.file]));
  const model={name,source,positions,normals,uv,uv2,texture,triangles:positions.length/9,
    license:'CC-BY-SA-3.0',scaleConvention:'Authoring coordinates mapped to metres for gameplay, not a surveyed reconstruction',
    omitted:'Secondary actor props, particles and attachment equipment are not imported; avoids later Roman equipment props.'};
  fs.writeFileSync(base+name+'.json',JSON.stringify(model));all.push({name,source,triangles:model.triangles});
}
fs.writeFileSync(base+'conversion.json',JSON.stringify(all,null,2)+'\n');console.log(all);
