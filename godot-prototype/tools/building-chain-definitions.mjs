import fs from 'node:fs';
import {appendRomanCatalog} from './roman-building-catalog.mjs';
const nodes=[];
function node(id,name,family,tier,from,cost,turns,effects,display,context='land'){
  nodes.push({id,name,family,tier,from,cost,turns,effects,display,context,culture:'roman_italic',fromBce:400,toBce:200});
}
const part=(mesh,x=0,z=0,yaw=0)=>({mesh,offsetM:[x,z],yawDegrees:yaw});
const grain=JSON.parse(fs.readFileSync('godot-prototype/assets/grain-farms/manifest.json','utf8'));
const grainDisplay=level=>grain.levels.find(l=>l.level===level).buildings;
node('hub_1','Settlement centre','settlement',1,[],0,0,{growth:2,civic:1},[]);
node('hub_2','Organized civic centre','settlement',2,['hub_1'],800,3,{growth:4,civic:2},[part('civic_centre')]);
node('hub_3','Regional civic centre','settlement',3,['hub_2'],1600,4,{growth:6,civic:4},[part('civic_centre'),part('market',45,0)]);
node('agriculture_1','Grain farm I · smallholding','agriculture',1,[],200,1,{food:3,income:15},grainDisplay(1));
node('grain_2','Grain farm II · farmyard','agriculture',2,['agriculture_1'],450,2,{food:7,income:25},grainDisplay(2));
node('grain_3','Grain farm III · production farm','agriculture',3,['grain_2'],900,3,{food:12,income:40},grainDisplay(3));
node('grain_4','Grain farm IV · estate','agriculture',4,['grain_3'],1600,4,{food:18,income:65},grainDisplay(4));
for(const [i,id] of ['agriculture_1','grain_2','grain_3','grain_4'].entries()){
  const node=nodes.find(n=>n.id===id),layout=grain.levels[i];
  node.landscape=layout;node.scene=`res://assets/grain-farms/level-${i+1}.tscn`;node.plotSizeM=[100,100];
}
node('livestock_2','Livestock holding','agriculture',2,['agriculture_1'],400,2,{food:5,income:45},[part('farmstead'),part('corral',32,0)]);
node('livestock_3','Livestock estate','agriculture',3,['livestock_2'],850,3,{food:8,income:75},[part('farmstead'),part('corral',32,0),part('corral',32,26)]);
node('industry_1','Artisan workshop','industry',1,[],250,1,{income:35,industry:1,food:-1},[part('blacksmith')]);
node('metalwork_2','Metalworking compound','industry',2,['industry_1'],600,2,{income:65,industry:3,food:-2},[part('blacksmith'),part('storehouse',30,0)]);
node('metalwork_3','Metalworkers quarter','industry',3,['metalwork_2'],1100,3,{income:110,industry:5,food:-3},[part('blacksmith'),part('blacksmith',30,0,90),part('storehouse',0,30)]);
node('craft_2','Artisan trading compound','industry',2,['industry_1'],550,2,{income:75,industry:2,commerce:1,food:-1},[part('blacksmith'),part('market',36,0)]);
node('craft_3','Artisan trading quarter','industry',3,['craft_2'],1050,3,{income:125,industry:3,commerce:3,food:-2},[part('blacksmith'),part('market',36,0),part('storehouse',0,34)]);
node('religion_1','Sanctuary','religion',1,[],300,2,{publicOrder:2,religion:1,food:-1},[part('temple')]);
node('religion_2','Sanctuary precinct','religion',2,['religion_1'],650,3,{publicOrder:4,religion:3,food:-2},[part('temple'),part('storehouse',32,0)]);
node('religion_3','Major sanctuary precinct','religion',3,['religion_2'],1200,4,{publicOrder:6,religion:5,food:-3},[part('temple'),part('storehouse',32,0),part('market',0,42)]);
node('agrarian_sanctuary_2','Agrarian sanctuary','religion',2,['religion_1'],650,3,{publicOrder:3,religion:3,food:2},[part('temple'),part('farmstead',32,0)]);
node('agrarian_sanctuary_3','Agrarian sanctuary estate','religion',3,['agrarian_sanctuary_2'],1200,4,{publicOrder:5,religion:5,food:4},[part('temple'),part('farmstead',32,0),part('storehouse',32,30)]);
node('martial_sanctuary_2','Martial sanctuary','religion',2,['religion_1'],700,3,{publicOrder:3,religion:3,military:2,food:-2},[part('temple'),part('blacksmith',32,0)]);
node('martial_sanctuary_3','Martial sanctuary precinct','religion',3,['martial_sanctuary_2'],1300,4,{publicOrder:5,religion:5,military:4,food:-3},[part('temple'),part('blacksmith',32,0),part('storehouse',32,30)]);
node('commerce_1','Market','commerce',1,[],250,1,{income:30,commerce:1},[part('market')]);
node('commerce_2','Market and warehouses','commerce',2,['commerce_1'],550,2,{income:65,commerce:3},[part('market'),part('storehouse',40,0)]);
node('commerce_3','Commercial quarter','commerce',3,['commerce_2'],1050,3,{income:105,commerce:5},[part('market'),part('storehouse',40,0),part('storehouse',40,28)]);
node('port_1','Harbor facilities','port',1,[],450,2,{income:25,commerce:1,food:1},[part('dock')],'shore');
node('port_trade_2','Trading harbor','port',2,['port_1'],800,3,{income:85,commerce:4,food:1},[part('dock'),part('storehouse',-40,-55)],'shore');
node('port_trade_3','Warehouse harbor','port',3,['port_trade_2'],1400,4,{income:140,commerce:6,food:1},[part('dock'),part('storehouse',-40,-55),part('storehouse',-65,-55)],'shore');
node('port_naval_2','Naval harbor','port',2,['port_1'],850,3,{income:35,naval:3,food:-1},[part('dock'),part('blacksmith',-40,-55)],'shore');
node('port_naval_3','Naval supply harbor','port',3,['port_naval_2'],1500,4,{income:55,naval:5,food:-2},[part('dock'),part('blacksmith',-40,-55),part('storehouse',-65,-55)],'shore');
const sites=JSON.parse(fs.readFileSync('godot-prototype/data/sites.json','utf8'));
const fixtures=JSON.parse(fs.readFileSync('godot-prototype/data/settlement-visuals/roman-fixtures.json','utf8'));
const records=fixtures.cases.map(f=>{
  const site=sites.find(s=>s.id===f.siteId),major=['roma','capua'].includes(site.key);
  return {id:site.id,key:site.key,province:['capua','formiae','minturnae'].includes(site.key)?'campania':'latium',
    culture:'roman_italic',major,coastal:f.input.coastal,cultivable:true,capacity:major?8:4,plotSizeM:[100,100],
    plotAnchorsM:major?[[-90,-350],[100,380],[-330,130],[-300,-130],[100,-350],[340,-100],[320,130],[-130,340]]:[[0,-190],[140,150],[-140,130],[200,-40]],
    plotYawDegrees:major?[5,-8,3,-5,10,-7,2,-9]:[4,-6,9,-3],
    unlocked:major?3:2,initial:[{slot:0,node:'hub_1'}],
    notice:'Gameplay development configuration, not a claim of attested building locations or population. No controller assignment.'};
});
const romanCount=appendRomanCatalog(nodes);
const definition={version:1,notice:'Prototype balance and local development turns; not the authoritative campaign economy. Roman catalog visuals are studies; new perks and historical admission are pending.',
  startingTreasury:5000,growthThreshold:20,expansionCosts:[0,0,1,2,3,4,5,6],nodes,settlements:records};
fs.writeFileSync('godot-prototype/data/settlement-building-chains.json',JSON.stringify(definition,null,2)+'\n');
console.log('BUILDING_CHAIN_DEFINITIONS',nodes.length,'nodes',records.length,'settlements',romanCount,'new Roman compositions');
