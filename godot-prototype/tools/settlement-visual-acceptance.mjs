import fs from 'node:fs';
import path from 'node:path';
import {pathToFileURL} from 'node:url';
import {resolveVisualAsset} from '../../src/presentation/settlement-visual-state.ts';

/** Evidence inventory, not an automated aesthetic judgment. No asset generation. */
// eslint-disable-next-line @typescript-eslint/explicit-module-boundary-types -- Native evidence is untyped JSON in this standalone Node CLI.
export function evaluateAcceptance(manifest, fixtures, runtime, exists) {
  const missingProduction=manifest.assets.filter(asset=>resolveVisualAsset(manifest,asset.id,3,exists).status!=='production').map(asset=>({id:asset.id,role:asset.role}));
  const cases=fixtures.cases.map(fixture=>{
    const entry=Object.values(runtime.pipeline?.entries??{}).find(e=>e.state.settlementId===fixture.input.settlementId);
    const failures=[];
    if(!entry)failures.push('No native settlement evidence');
    else {
      if(!entry.baselineReady)failures.push('Baseline unavailable');
      if(entry.plan.acceptedPieces===0)failures.push('No accepted building parcels');
      if(entry.state.fortificationLevel>0&&entry.plan.walls)failures.push('Enclosure: '+entry.plan.walls);
      if(entry.state.portLevel>0&&entry.plan.harbor)failures.push('Harbor: '+entry.plan.harbor);
      if(entry.render.development)failures.push('Development art only');
      if(entry.render.missing?.length)failures.push('Missing rendered asset roles');
    }
    const views=[.65,4,35,500].map(distance=>{
      const matches=runtime.views?.filter(v=>v.case===fixture.caseId&&v.distanceKm===distance)??[];
      const view=matches[0];
      // Evidence filenames must remain inside the selected report directory.
      const capture=view?.screenshot;
      const valid=matches.length===1&&typeof capture==='string'&&path.basename(capture)===capture&&exists(capture);
      if(!valid)failures.push('Missing/ambiguous capture at '+distance+' km');
      return {distanceKm:distance,capture:valid?capture:null,frames:view?.frames??null,drawCalls:view?.drawCalls??null};
    });
    return {caseId:fixture.caseId,acceptedParcels:entry?.plan.acceptedPieces??null,failures,views};
  });
  return {version:1,integrationPassed:runtime.passed===true,productionAssetsReady:missingProduction.length===0,
    productionQualityPassed:false,visualReview:'Required: rank, culture, specialization, infrastructure, period and material quality at gameplay zoom',
    missingProduction,cases,limitations:['Captured routes alone do not establish cold-start readiness, slope coverage, rapid-pan behavior or isolated CPU/GPU timings.',
      'Production acceptance requires reviewed authored assets and visual inspection. Unit tests and successful rendering cannot grant it.']};
}

if(process.argv[1]&&import.meta.url===pathToFileURL(path.resolve(process.argv[1])).href){
  const directory=process.argv[2];
  if(!directory)throw Error('Usage: node godot-prototype/tools/settlement-visual-acceptance.mjs <runtime-evidence-directory>');
  const read=file=>JSON.parse(fs.readFileSync(file,'utf8'));
  const root='godot-prototype/data/settlement-visuals';
  const exists=file=>fs.existsSync(file.startsWith('res://')?'godot-prototype/'+file.slice(6):path.join(directory,file));
  const result=evaluateAcceptance(read(root+'/roman-assets.json'),read(root+'/roman-fixtures.json'),read(path.join(directory,'runtime.json')),exists);
  fs.writeFileSync(path.join(directory,'acceptance.json'),JSON.stringify(result,null,2)+'\n');
  console.log(JSON.stringify({integrationPassed:result.integrationPassed,productionQualityPassed:result.productionQualityPassed,missingProductionAssets:result.missingProduction.length,placementFailures:result.cases.filter(c=>c.acceptedParcels===0).map(c=>c.caseId)}));
}
