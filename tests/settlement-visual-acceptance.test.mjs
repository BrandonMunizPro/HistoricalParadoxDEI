import {describe,it} from 'node:test';
import assert from 'node:assert/strict';
import {evaluateAcceptance} from '../godot-prototype/tools/settlement-visual-acceptance.mjs';
import fs from 'node:fs';
const read=name=>JSON.parse(fs.readFileSync('godot-prototype/data/settlement-visuals/'+name,'utf8'));
const manifest=read('roman-assets.json'),fixtures=read('roman-fixtures.json');
describe('settlement acceptance evidence',()=>{
  it('does not promote passing integration to production acceptance',()=>{
    const result=evaluateAcceptance(manifest,fixtures,{passed:true,pipeline:{entries:{}},views:[]},()=>false);
    assert.equal(result.integrationPassed,true);assert.equal(result.productionQualityPassed,false);
    assert.equal(result.missingProduction.length,52);
    assert(result.cases.every(c=>c.failures.includes('No native settlement evidence')));
  });
  it('requires every zoom capture and rejects captures outside the evidence folder',()=>{
    const runtime={passed:true,pipeline:{entries:{}},views:[{case:'roma',distanceKm:.65,screenshot:'../unrelated.png'}]};
    const result=evaluateAcceptance(manifest,fixtures,runtime,()=>true);
    assert(result.cases[0].views.every(v=>v.capture===null));
  });
});
