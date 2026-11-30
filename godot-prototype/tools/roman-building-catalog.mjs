import fs from 'node:fs';

const DEST='res://assets/roman-buildings/';
const moduleDefinitions=[];
const layouts=[];
const gods=[
  ['jupiter','Jupiter',18,29,6,'f0dfb6'],['juno','Juno',15,25,6,'d8b9a0'],
  ['minerva','Minerva',16,25,6,'c8c5ad'],['mars','Mars',16,28,4,'bd7c65'],
  ['venus','Venus',13,23,6,'e5c3b7'],['neptune','Neptune',17,27,6,'a6c3bd'],
  ['apollo','Apollo',15,27,6,'e3d4ae'],['diana','Diana',14,24,4,'b6bea2'],
  ['mercury','Mercury',13,21,4,'cfb985'],['ceres','Ceres',15,24,4,'d8c38d'],
  ['vulcan','Vulcan',14,22,4,'c79875'],['vesta','Vesta',13,13,12,'e5d7c3'],
  ['janus','Janus',12,18,4,'c4b29e'],['saturn','Saturn',16,26,6,'d2c4a8'],
  ['dis_pater','Dis Pater',15,24,4,'a8a39a'],['liber','Liber / Bacchus',14,23,4,'ba9ba0'],
  ['fortuna','Fortuna',14,23,4,'d7c5a4'],['aesculapius','Aesculapius',15,25,6,'c4d0b6'],
];
const mod=(id,type,w,d,h=4,extra={})=>moduleDefinitions.push({id,type,w,d,h,...extra});
for(const [id,,w,d,columns,tint] of gods){
  mod(`temple_${id}` ,id==='vesta'?'rotunda':'temple',w,d,7,{columns,tint});
  mod(`shrine_${id}`,id==='vesta'?'rotunda':'temple',w*.52,d*.54,3.8,{columns:columns===6?4:2,tint});
}
for(const item of [
  ['shrine','temple',7,11,3.8,{columns:2}],['hall','hall',13,19,4.5,{}],
  ['school','hall',12,16,3.6,{}],['library','hall',16,22,5.5,{}],
  ['portico','portico',27,5,4,{}],['house','hall',9,12,3.4,{}],
  ['barrack','barrack',9,24,3.3,{}],['officers','hall',13,16,4.3,{}],
  ['allied','barrack',8,17,3.1,{}],['armorer','armorer',13,18,4,{}],
  ['siege','siege',16,22,5.5,{}],['masonry','masonry',14,19,4.2,{}],
  ['sculpture','sculpture',12,17,4.7,{}],['brick','brick',13,18,3.7,{}],
  ['gold','jeweller',11,16,4.2,{metal:6}],['silver','jeweller',12,16,4.2,{metal:7}],
  ['iron','foundry',14,19,5,{}],['lead','foundry',13,17,4,{}],
  ['bronze','foundry',15,20,5,{metal:6}],['kiln','kiln',7,9,5,{}],
  ['aqueduct','aqueduct',34,4,9,{}],['fountain','fountain',14,14,4.5,{}],
  ['latrine','latrine',16,19,3.8,{}],['tank','tank',21,25,4.5,{}],
  ['forum','forum',24,28,5.5,{}],['gymnasium','gymnasium',23,28,4.8,{}],
  ['theatre','theatre',32,29,8,{}],['games','arena',32,40,6,{}],
  ['wine','wine',14,19,4.2,{}],['inn','inn',16,21,6.5,{}],
  ['tower','tower',7,7,11,{}],['gate','gate',17,5,8,{}],['wall','wall',26,3,6,{}],
  ['wall_short','wall',31,3,6,{}],
  ['altar','altar',3,4,1.8,{}],['urns','urns',3,3,1.6,{}],
  ['bench','bench',5,1.4,.9,{}],['tree','tree',5,5,8,{}],
  ['stock','stock',7,7,2,{}],['training','training',6,6,2.5,{}],
  ['cart','cart',5,6,2.7,{}],['ballista','ballista',6,7,3,{}],
  ['shieldrack','shieldrack',7,3,2.5,{}],['stonework','stonework',9,8,3.5,{}],
  ['brickstack','brickstack',7,7,1.8,{}],['ingots','ingots',7,6,1.8,{}],
  ['crane','crane',8,8,7,{}],['sculptureyard','sculptureyard',8,8,4,{}],
  ['charcoal','charcoal',6,6,2,{}],['crucibles','crucibles',7,7,2.5,{}],
])mod(...item);

const p=(mesh,x=0,z=0,yaw=0)=>({mesh:'roman_'+mesh,offsetM:[x,z],yawDegrees:yaw});
const rect=(x,z,w,d,kind='paving')=>({centerM:[x,z],sizeM:[w,d],kind});
const romans=['I','II','III','IV'];
function composition(kind,tier,variant=''){
  const parts=[],surfaces=[rect(0,0,86,86,'earth'),rect(0,23,7,38,'paving')];
  const add=(...args)=>parts.push(p(...args));
  if(kind==='temple'){
    const godIndex=gods.findIndex(g=>g[0]===variant);
    add(tier===1?`shrine_${variant}`:`temple_${variant}`,0,-9,tier===1?(godIndex%3-1)*4:0);
    add('altar',0,14);add('urns',-8,12);add('urns',8,12);
    surfaces.push(rect(0,-4,tier===1?19:29,tier===1?30:41));
    if(tier>=2){add('bench',-16,17,90);add('bench',16,17,90);}
    if(tier>=3){add('portico',-27,-8,90);add('tree',38,6);add('tree',38,-23);}
    if(tier>=4){add('portico',27,-8,90);add('hall',-24,28,90);add('shrine',25,29);surfaces.push(rect(0,19,59,13));}
    // Distinct precinct programs, not just a dedication label.
    if(['neptune','venus','aesculapius'].includes(variant)&&tier>=2)add('fountain',0,29);
    if(['ceres','saturn'].includes(variant)&&tier>=2)add('stock',-38,29);
    if(['mars','minerva'].includes(variant)&&tier>=2)add('training',38,29);
    if(['vesta','janus','fortuna'].includes(variant)&&tier>=2)add('tree',-38,20);
    if(['vulcan','dis_pater'].includes(variant)&&tier>=2)add('altar',38,29);
    if(['apollo','diana','liber'].includes(variant)&&tier>=2){add('tree',-38,28);add('tree',38,28);}
    if(['mercury','juno','jupiter'].includes(variant)&&tier>=2)add('urns',-38,29);
  }else if(['fountain','latrine','tank','aqueduct'].includes(kind)){
    add('aqueduct',0,-32);
    surfaces.push(rect(0,-23,5,15,'water'));
    if(kind!=='aqueduct'){
      add(kind,0,0);surfaces.push(rect(0,0,kind==='tank'?29:24,kind==='tank'?33:28));
      if(tier>=3){add('portico',-27,0,90);add('hall',25,-13,90);}
      if(tier>=4){add('portico',27,18,90);add(kind,0,29);add('tree',-29,29);}
    }
  }else if(kind==='core'){
    const type=['farming','minor_base'].includes(variant)?'house':variant==='city_base'?'hall':variant==='industrial'?'masonry':'forum';
    add(type,0,-11);add('house',-26,8,90);add('house',26,8,-90);
    surfaces.push(rect(0,6,17,58));
    if(tier>=3){add('hall',-25,-25);add('house',25,-25);add('bench',-9,24);}
    else if(variant==='metropolis')add('hall',-25,-25);
    if(tier>=4){add('portico',0,31);add('house',-28,28);add('house',28,28);}
    if(variant==='fortified'){
      surfaces[0]=rect(0,0,94,94,'earth');
      add('gate',0,40);add('wall_short',-24,40);add('wall_short',24,40);
      for(const x of [-40,40]){
        for(const z of [-40,40])add('tower',x,z);
        for(const z of [-26,0,26])add('wall',x,z,90);
      }
      for(const x of [-26,0,26])add('wall',x,-40);
    }
    if(variant==='farming'){add('stock',-25,30);surfaces.push(rect(24,30,14,17,'garden'));}
    if(variant==='industrial')add('kiln',24,29);
    if(variant==='friend')add('tree',0,20);
    if(variant==='metropolis')add('fountain',0,19);
  }else if(['barrack','allied'].includes(kind)){
    add(kind,-18,-7);add('training',6,1);add('training',18,5);
    surfaces.push(rect(12,1,29,28,'sand'));
    if(tier>=2){add(kind,27,-7);add('stock',-25,25);}
    if(tier>=3){add('officers',0,-28);add('gate',0,36);}
    if(tier>=4){add('portico',0,27);add(kind,-30,-24,90);add('tree',30,29);}
  }else if(['armorer','siege','masonry','sculpture','brick','gold','silver','iron','lead','bronze'].includes(kind)){
    const equipment={armorer:'shieldrack',siege:'ballista',masonry:'stonework',sculpture:'sculptureyard',brick:'brickstack',gold:'urns',silver:'ingots',iron:'charcoal',lead:'ingots',bronze:'crucibles'}[kind];
    add(kind,-9,-11);add(equipment,15,10);add('cart',-9,17);
    surfaces.push(rect(0,4,47,43,'sand'));
    if(tier>=2){add('portico',-25,9,90);add(equipment,16,-15);}
    if(tier>=3){
      add(['gold','silver'].includes(kind)?'house':'hall',25,-23,90);
      add(['brick','iron','lead','bronze'].includes(kind)?'kiln':['masonry','sculpture','siege'].includes(kind)?'crane':'armorer',-28,-23);
    }
    if(tier>=4){
      add(kind==='brick'?'kiln':['gold','silver'].includes(kind)?'fountain':kind,15,27,90);
      add('portico',-21,28);add(equipment,30,8);
      if(['siege','brick','iron','bronze'].includes(kind))add(equipment,37,29);
    }
    if(kind==='brick'&&tier>=2)add('kiln',-28,28);
    if(kind==='masonry'&&tier>=2)add('crane',14,28);
    if(kind==='sculpture'&&tier>=2)add('sculptureyard',14,28);
  }else{
    const mesh={school:'school',library:'library',gymnasium:'gymnasium',forum:'forum',games:'games',theatre:'theatre',wine:'wine',inn:'inn'}[kind];
    add(mesh,0,-7);surfaces.push(rect(0,10,43,41));
    if(tier>=2){add('tree',-26,17);add('bench',-16,20);add('bench',16,20);}
    if(tier>=3){add('portico',-29,-7,90);add(kind==='wine'?'urns':'house',26,24);}
    if(tier>=4){add('portico',29,-7,90);add('hall',-23,26);add('fountain',0,28);}
    if(kind==='inn'&&tier>=2)add('cart',-37,16);
    if(kind==='wine'){add('urns',-17,17);add('urns',17,17);}
  }
  return {parts,surfaces};
}

// eslint-disable-next-line @typescript-eslint/explicit-module-boundary-types -- Offline JavaScript authoring consumes and emits the native JSON catalog.
export function appendRomanCatalog(nodes){
  function make(id,name,family,tier,from,kind,variant='',requirements={},extra={}){
    const layout=composition(kind,tier,variant);
    const record={id,name,family,tier,from,cost:[0,250,650,1100,1800][tier],turns:tier,
      effects:{},context:'land',culture:'roman_italic',fromBce:400,toBce:-100,
      requirements,display:layout.parts,scene:DEST+id+'.tscn',district:{surfaces:layout.surfaces},
      plotSizeM:[100,100],catalog:'rome',artStatus:'visual_study',balanceStatus:'perks_pending',
      // Broader historical admission is deliberately separate from asset readiness.
      historicalReview:'pending',...extra};
    nodes.push(record);layouts.push({id,name,tier,kind,variant,...layout});return record;
  }
  for(const [id,name] of gods){
    for(let tier=1;tier<=4;tier++)make(`rome_temple_${id}_${tier}`,`${name} · ${['Shrine','Temple','Temple precinct','Great sanctuary'][tier-1]} ${romans[tier-1]}`,
      'religion',tier,tier===1?[]:[`rome_temple_${id}_${tier-1}`],'temple',id,{}, {exclusiveGroup:`religion:${id}`,deity:id});
  }
  for(const [id,name,major] of [['minor_base','Minor settlement core',false],['city_base','City core',true]]){
    make(`rome_core_${id}_1`,`${name} I`,'settlement',1,[],'core',id,{}, {eligibleClass:major?'major':'minor',coreProfile:id});
  }
  for(const [id,name,major] of [['civic','Civic colony',false],['farming','Farming colony',false],['industrial','Industrial colony',false],['friend','Friend of Rome',true],['metropolis','Roman metropolis',true],['fortified','Fortified city',true]]){
    for(let tier=2;tier<=4;tier++)make(`rome_core_${id}_${tier}`,`${name} ${romans[tier-1]}`,'settlement',tier,
      tier===2?['hub_1']:[`rome_core_${id}_${tier-1}`],'core',id,{},
      {eligibleClass:major?'major':'minor',...(id==='friend'?{allowedPoliticalStatuses:['friend_of_rome','allied']}:{}),coreProfile:id});
  }
  make('rome_aqueduct_1','Aqueduct I','sanitation',1,[],'aqueduct');
  for(const [id,names] of [['fountain',['Fountain','Fountain court','Monumental fountain precinct']],['latrine',['Public latrines','Latrines and drains','Sanitation district']],['tank',['Water tank','Cistern complex','Reservoir and distribution works']]]){
    for(let tier=2;tier<=4;tier++)make(`rome_${id}_${tier}`,`${names[tier-2]} ${romans[tier-1]}`,'sanitation',tier,
      tier===2?['rome_aqueduct_1']:[`rome_${id}_${tier-1}`],id);
  }
  const chains=[
    ['barracks','Provincial barracks','recruitment','barrack',{}],
    ['allied','Allied muster','recruitment','allied',{}, {recruitmentSource:'allied'}],
    ['armorer','Armorer','armorer','armorer',{}],['siege','Siege workshop','siege','siege',{}],
    ['masonry','Masonry workshop','masonry','masonry',{}],['sculpture','Sculpture workshop','sculpture','sculpture',{}],
    ['brick','Brickworks','brickmaking','brick',{}],['gold','Goldsmith / jeweller','goldsmith','gold',{resources:['gold']}],
    ['silver','Silversmith','silversmith','silver',{resources:['silver']}],['iron','Ironworks','ironworks','iron',{resources:['iron']}],
    ['lead','Leadworking','leadworks','lead',{resources:['lead']}],['bronze','Bronze foundry','bronzeworks','bronze',{resources:['copper','tin']}],
    ['forum','Forum','forum','forum',{}],['school','School','school','school',{}],['library','Library','library','library',{}],
    ['gymnasium','Gymnasium','gymnasium','gymnasium',{}],['games','Games ground / amphitheatre','games','games',{}],
    ['theatre','Theatre','theatre','theatre',{}],['wine','Wine market','wine_market','wine',{}],['inn','Inn','inn','inn',{}],
  ];
  for(const [id,name,family,kind,requirements,extra={}] of chains){
    for(let tier=1;tier<=4;tier++)make(`rome_${id}_${tier}`,`${id==='inn'&&tier===4?'Prestige inn':name} ${romans[tier-1]}`,family,tier,
      tier===1?[]:[`rome_${id}_${tier-1}`],kind,'',requirements,extra);
  }
  fs.mkdirSync('godot-prototype/assets/roman-buildings',{recursive:true});
  fs.writeFileSync('godot-prototype/assets/roman-buildings/recipes.json',JSON.stringify({version:1,moduleDefinitions,layouts},null,2)+'\n');
  return layouts.length;
}
