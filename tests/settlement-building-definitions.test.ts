import {describe,it,expect} from 'vitest';
import {readFileSync,existsSync} from 'node:fs';
import {createHash} from 'node:crypto';
interface Part {mesh:string;offsetM:[number,number];yawDegrees:number}
interface Building {id:string;family:string;tier:number;from:string[];cost:number;turns:number;context:string;display:Part[];scene?:string;landscape?:{fields:{sizeM:[number,number]}[]}}
const read=<T>(file:string):T=>JSON.parse(readFileSync(file,'utf8').replace(/^\uFEFF/,'')) as T;
const definition=read<{nodes:Building[];settlements:{id:string;major:boolean;plotSizeM:[number,number];plotAnchorsM:[number,number][];initial:{slot:number;node:string}[];capacity:number;unlocked:number}[]}>('godot-prototype/data/settlement-building-chains.json');
const art='godot-prototype/assets/settlement-buildings/';
const grain=read<{modules:{name:string;near:string;far:string}[]}>('godot-prototype/assets/grain-farms/manifest.json');
const roman=read<{modules:{name:string;near:string;far:string}[]}>('godot-prototype/assets/roman-buildings/manifest.json');
describe('live settlement chain definitions and authored art',()=>{
  it('defines explicit, acyclic same-family upgrades instead of free level switching',()=>{
    const ids=new Set(definition.nodes.map(n=>n.id));expect(ids.size).toBe(definition.nodes.length);
    for(const node of definition.nodes){
      expect(node.cost).toBeGreaterThanOrEqual(0);expect(Number.isInteger(node.cost)).toBe(true);
      for(const id of node.from){const previous=definition.nodes.find(n=>n.id===id)!;expect(previous).toBeDefined();expect(previous.family).toBe(node.family);expect(previous.tier).toBe(node.tier-1);}
      if(node.tier>1)expect(node.from.length).toBeGreaterThan(0);
    }
  });
  it('makes branch silhouettes different through authored composition',()=>{
    for(const [a,b] of [['grain_2','livestock_2'],['metalwork_2','craft_2'],['port_trade_2','port_naval_2'],['agrarian_sanctuary_2','martial_sanctuary_2']]){
      expect(definition.nodes.find(n=>n.id===a)!.display).not.toEqual(definition.nodes.find(n=>n.id===b)!.display);
    }
    for(const node of definition.nodes)for(const part of node.display){const module=[...grain.modules,...roman.modules].find(m=>m.name===part.mesh);expect(existsSync(module?module.near.replace('res://','godot-prototype/'):art+part.mesh+'.res')).toBe(true);expect(part).not.toHaveProperty('scale');}
  });
  it('uses existing anchors and keeps new economic starts separate from historical data',()=>{
    const sites=read<{id:string}[]>('godot-prototype/data/sites.json');
    expect(definition.settlements).toHaveLength(6);
    for(const settlement of definition.settlements){expect(sites.some(s=>s.id===settlement.id)).toBe(true);expect(settlement.unlocked).toBeLessThan(settlement.capacity);expect(settlement.initial).toEqual([{slot:0,node:'hub_1'}]);}
  });
  it('retains pinned licensed source bytes and attribution for all imported facilities',()=>{
    const manifest=read<{revision:string;license:string;files:{path:string;sha256:string;source:string}[]}>(art+'source/manifest.json');
    expect(manifest.license).toBe('CC-BY-SA-3.0');expect(manifest.revision).toMatch(/^[0-9a-f]{40}$/);
    expect(manifest.files.some(f=>f.path==='LICENSE.txt')).toBe(true);
    for(const file of manifest.files){expect(createHash('sha256').update(readFileSync(art+'source/'+file.path)).digest('hex')).toBe(file.sha256);expect(file.source).toContain('/'+manifest.revision+'/');}
    expect(readFileSync(art+'PROVENANCE.md','utf8')).toContain('Wildfire Games');
  });
  it('assigns fixed plot space to all four minor/eight city slots',()=>{
    for(const settlement of definition.settlements){
      expect(settlement.capacity).toBe(settlement.major?8:4);expect(settlement.plotSizeM).toEqual([100,100]);
      expect(settlement.plotAnchorsM).toHaveLength(settlement.capacity);
      expect(new Set(settlement.plotAnchorsM.map(p=>p.join(','))).size).toBe(settlement.capacity);
    }
  });
  it('has four separate grain scenes with increasing asymmetrical facilities and crop area',()=>{
    let count=0,area=0;
    for(const id of ['agriculture_1','grain_2','grain_3','grain_4']){
      const node=definition.nodes.find(n=>n.id===id)!;
      expect(existsSync(node.scene!.replace('res://','godot-prototype/'))).toBe(true);
      expect(node.display.length).toBeGreaterThan(count);count=node.display.length;
      const cropArea=node.landscape!.fields.reduce((sum,f)=>sum+f.sizeM[0]*f.sizeM[1],0);
      expect(cropArea).toBeGreaterThan(area);area=cropArea;
      expect(node.display.some(p=>p.offsetM[0]!==0||p.offsetM[1]!==0)).toBe(true);
    }
  });
  it('starts at the former farmyard size and ends in a new eight-module estate complex',()=>{
    const stages=['agriculture_1','grain_2','grain_3','grain_4'].map(id=>definition.nodes.find(n=>n.id===id)!);
    expect(stages.map(n=>n.display.length)).toEqual([4,5,6,8]);
    expect(stages.map(n=>n.landscape!.fields.length)).toEqual([3,4,5,6]);
    expect(stages[3]!.display.filter(p=>p.mesh==='grain_small_store')).toHaveLength(1);
    expect(stages[3]!.display.some(p=>p.mesh==='grain_long_granary')).toBe(true);
  });
});
