// The princes who end a boss fight, the bosses added for levels 10 to 18, and their troops.
const S=require('./sculpt'),{warrior,mukut,halo,belt,collar,horns,bossArm,bald,stub}=require('./characters').kit;
const {THREE:T,E,C,pair,chain,curve,none,METAL,orb,dot,pip,tube,cup,spike,bead,box,arc,GD,LG,RD}=S,CLOTH=-.5,M={};
const mix=(a,b,t)=>a.map((q,i)=>q+(b[i]-q)*t);
const rope=(points,radius)=>new T.TubeGeometry(new T.CatmullRomCurve3(points.map(p=>new T.Vector3(...p))),28,radius,7);
const rod=(h,color,a,b,radius,metal=1)=>{const d=new T.Vector3().subVectors(new T.Vector3(...b),new T.Vector3(...a)),e=new T.Euler().setFromQuaternion(new T.Quaternion().setFromUnitVectors(new T.Vector3(0,1,0),d.clone().normalize()));h.push([tube,color,...mix(a,b,.5),radius,d.length(),radius,e.x,e.y,e.z,metal]);return e};

/* ---------- Ram and Lakshman, bow in hand ---------- */
// The bow points along AIM, so the figure has to be turned by its angle to face the target.
const BOW=[.2,1.6,-.62],DRAWN=[-.1,1.56,-.22];
// The warrior's heavy brow, nose and mouth make way for finer features and large, calm eyes.
function calmFace(p,h,y,o){
  const heavy=p.filter(q=>Math.abs(q.x)<.001&&q.z<-.09&&q.y>y-.08&&q.y<y+.06);for(const q of heavy)p.splice(p.indexOf(q),1);
  const old=h.filter(a=>Math.abs(a[2])<.06&&a[3]>y-.08&&a[3]<y+.04&&a[4]<-.09);for(const a of old)h.splice(h.indexOf(a),1);
  p.push({...E(0,y-.01,-.062,.074,.098,.062,o.skin),k:.03},{...C([0,y+.022,-.115],[0,y-.022,-.127],.0085,.0125,o.skin),k:.014},...pair({...E(.011,y-.026,-.122,.009,.008,.009,o.skin),k:.01}),{...E(0,y-.088,-.098,.026,.02,.02,o.skin),k:.025});
  h.push([orb,o.lip,0,y-.053,-.1185,.021,.0055,.009,0,0,0,0],[orb,o.lip,0,y-.0615,-.1175,.0165,.0065,.009,0,0,0,0]);
  for(const s of[1,-1]){h.push([orb,o.lip,s*.02,y-.052,-.1145,.007,.003,.005,0,0,s*.5,0],[orb,'#1a1014',s*.0335,y+.0125,-.1105,.0215,.0125,.0125,0,-s*.25,s*.08,0],[orb,'#fffaf0',s*.0335,y+.0115,-.1135,.0185,.0098,.0115,0,-s*.25,s*.08,0],[orb,'#3a2010',s*.0325,y+.012,-.1225,.0082,.0088,.0045,0,0,0,0],[orb,'#080404',s*.0325,y+.012,-.1258,.0042,.0046,.0025,0,0,0,0],[dot,'#ffffff',s*.0325+.003,y+.0155,-.1275,.0016,.0016,.0012,0,0,0,0]);
    h.push([rope([[s*.014,y+.0385,-.1215],[s*.036,y+.0455,-.1185],[s*.061,y+.035,-.1025]],.0032),'#1a1216',0,0,0,1,1,1,0,0,0,0])}}
function prince(o,released){
  const legs=[{k:[.16,.54,-.15],a:[.2,.1,-.13]},{k:[.17,.54,.08],a:[.24,.1,.24]}];
  const pull=released?{e:[.46,1.5,.0],h:[.5,1.66,-.2]}:{e:[.42,1.52,-.1],h:[-DRAWN[0],DRAWN[1],DRAWN[2]],grip:1};
  const[p,h,y]=warrior({fine:1,gold:1,mane:1,muscle:.94,muz:.62,fur:o.skin,light:o.light,skin:o.skin,lip:o.lip,hair:'#1a1216',beard:o.skin,brow:'#1a1216',iris:'#3a2010',cloth:o.cloth,tail:stub,legs,arms:[{e:[.25,1.54,-.28],h:BOW,grip:1},pull]});
  for(const q of p)if(q.f>0&&q.c!=='#1a1216')q.f=0;
  calmFace(p,h,y,o);
  // a long dhoti to the shins, with front pleats and a gold hem
  legs.forEach((g,i)=>{const s=i?-1:1,k=[g.k[0]*s,g.k[1],g.k[2]],a=[g.a[0]*s,g.a[1],g.a[2]];p.push({...C([.095*s,.9,0],k,.15,.128,o.cloth,CLOTH),k:.05},{...C(k,mix(k,a,.62),.125,.115,o.cloth,CLOTH),k:.05},{...C(mix(k,a,.62),mix(k,a,.68),.119,.117,GD,METAL),k:.01})});
  for(let i=-2;i<=2;i++)h.push([box,i%2?o.cloth:o.fold,i*.032,.74,-.175-Math.abs(i%2)*.012,.034,.58,.02,-.12,0,0,.5]);h.push([box,GD,0,.465,-.212,.17,.03,.026,-.12]);
  // a shawl across the chest and over the shoulder
  p.push({...C([.17,1.52,.0],[-.13,1.12,-.09],.05,.045,o.sash,CLOTH),k:.02},{...C([.17,1.52,.02],[.1,1.1,.15],.05,.05,o.sash,CLOTH),k:.02},{...C([.2,1.5,.06],[.3,.95,.2],.05,.03,o.sash,CLOTH),k:.02});
  // flower garland, forehead mark, earrings
  for(let i=0;i<30;i++){const u=i/29,a=(u-.5)*2;h.push([dot,['#ff8f1f','#fff2dc','#f4b52a'][i%3],a*.135,1.53-.47*(1-a*a)**.8,-.075-.085*Math.sin(Math.min(1,(1-Math.abs(a))*2.2)*1.57),.017,.017,.015,0,0,0,0])}
  h.push([box,'#fff0c8',.011,y+.062,-.117,.004,.036,.006,0,0,0,0],[box,'#fff0c8',-.011,y+.062,-.117,.004,.036,.006,0,0,0,0],[box,'#d8201c',0,y+.06,-.119,.005,.034,.006,0,0,0,0]);
  for(const s of[1,-1])h.push([arc,GD,s*.108,y-.055,-.01,.022,.026,.05,0,1.57,.8]);
  // quiver
  const low=[.04,1.18,.2],top=[-.17,1.6,.22],on=t=>mix(low,top,t);rod(h,'#8c3a18',low,top,.055,.5);for(const t of[.03,.5,.97])rod(h,GD,on(t-.03),on(t+.03),.06);
  for(const [a,b] of [[-.028,0],[0,.026],[.028,0],[0,-.026]]){const m=q=>[q[0]+a,q[1],q[2]+b];rod(h,'#f3e2b8',m(on(.9)),m(on(1.2)),.006,0);rod(h,'#e2701c',m(on(1.18)),m(on(1.36)),.014,0)}
  // the bow, its string and the arrow
  const d=new T.Vector3().subVectors(new T.Vector3(...BOW),new T.Vector3(...DRAWN)).normalize(),at=(up,along)=>[BOW[0]+d.x*along,BOW[1]+up+d.y*along,BOW[2]+d.z*along];
  const bend=released?0:.09,tips=[at(.82,-.24-bend),at(-.82,-.24-bend)];
  h.push([rope([tips[0],at(.74,-.32-bend),at(.5,-.1-bend*.6),at(.22,.0),at(0,.02),at(-.22,.0),at(-.5,-.1-bend*.6),at(-.74,-.32-bend),tips[1]],.0135),GD],[bead,LG,...at(.1,.01),.02,.02,.3,1.57],[bead,LG,...at(-.1,.01),.02,.02,.3,1.57],[orb,RD,...at(.3,-.02),.019,.026,.019,0,0,0,0],[orb,RD,...at(-.3,-.02),.019,.026,.019,0,0,0,0]);
  const nock=released?null:DRAWN;if(nock){rod(h,'#fff3d0',tips[0],nock,.0045,0);rod(h,'#fff3d0',tips[1],nock,.0045,0);
    const e=rod(h,'#ffe27a',nock,at(0,.2),.009,0),t=at(0,.26);h.push([spike,'#fff6c8',...t,.03,.12,.03,e.x,e.y,e.z,0],[orb,'#ffd24a',...t,.028,.028,.028,0,0,0,0])}
  else rod(h,'#fff3d0',tips[0],tips[1],.0045,0);
  mukut(h,y,o.crown);if(o.halo)halo(h,y);belt(h);collar(h);return{p,h,step:.0112,tri:26000}}
const RAM={skin:'#8db4de',light:'#9cc1e8',lip:'#c4788e',cloth:'#f3b01c',fold:'#ffd05a',sash:'#e8641c',crown:1.3,halo:1},LAKSHMAN={skin:'#efbe94',light:'#f7cda6',lip:'#c4705e',cloth:'#c93a24',fold:'#e8603c',sash:'#f0a020',crown:1.05};
M.ram_aiming=()=>prince(RAM,0);M.ram_released=()=>prince(RAM,1);M.lakshman_aiming=()=>prince(LAKSHMAN,0);M.lakshman_released=()=>prince(LAKSHMAN,1);

/* ---------- Bosses. Their arms are separate models, because they swing. ---------- */
function champion(o){
  const hidden={e:[.25,1.47,.002],h:[.25,1.46,0]},[p0,h0,y]=warrior({fine:1,gold:1,muscle:o.muscle||1.28,fur:o.skin,light:o.light,skin:o.skin,hair:'#140d1a',beard:o.beard||'#1c1222',brow:'#140d1a',lip:o.lip,muz:o.muz||.95,cloth:o.cloth,iris:o.iris||'#e01808',arms:[hidden,hidden],tail:stub});
  const p=p0.filter(a=>!(Math.abs(a.x)>.21&&a.y>1.3&&a.y<1.56&&a.R<.08)),h=h0.filter(a=>!(a[2]&&Math.abs(a[2])>.2&&a[3]>1.3&&a[3]<1.6));
  for(const q of p)if(q.f>0&&!['#140d1a','#1c1222'].includes(q.c))q.f=0;
  h.push(...[1,-1].map(s=>[spike,'#fff4d8',s*.024,y-.045,-.145,.008,.04,.008,0,0,0,0]));
  if(o.beard)for(const s of[1,-1])h.push([rope([[s*.006,y-.034,-.148],[s*.05,y-.04,-.135],[s*.092,y-.012,-.118],[s*.104,y+.016,-.105]],.0075),'#140d1a',0,0,0,1,1,1,0,0,0,0]);
  if(o.crown)mukut(h,y,o.crown);belt(h);collar(h);o.dress(p,h,y);return{p,h,step:.0125,tri:24000}}
const plate=(p,c)=>p.push({...E(0,1.34,-.03,.222,.17,.168,c,METAL),k:.02},{...E(0,1.17,-.03,.18,.12,.15,c,METAL),k:.02});
// Atikaya: vast, in golden armour with a great sunburst on his back
M.atikaya=()=>champion({skin:'#7d6f4c',light:'#93835a',lip:'#63573a',cloth:'#1d4f78',beard:'#7d6f4c',crown:1.45,muscle:1.42,dress(p,h){plate(p,'#d79a2c');
  for(const s of[1,-1]){p.push({...E(s*.245,1.55,0,.135,.07,.13,'#e2a838',METAL),k:.01});h.push([bead,LG,s*.245,1.52,0,.135,.13,.1,1.57]);for(let i=0;i<3;i++)h.push([spike,LG,s*(.2+i*.055),1.64-i*.02,0,.02,.1,.02,0,0,-s*(.1+i*.25)])}
  h.push([orb,RD,0,1.36,-.2,.045,.045,.02,0,0,0,0],[bead,LG,0,1.36,-.195,.06,.06,.12]);for(let i=0;i<15;i++){const a=-.5+i/14*4.14;h.push([spike,i%2?LG:GD,Math.cos(a)*.46,1.5+Math.sin(a)*.46,.2,.035,i%2?.2:.28,.012,0,0,a-1.57])}h.push([arc,GD,0,1.5,.2,.36,.36,.3,0,0,-.785])}});
M.atikaya_arm=()=>{const a=bossArm('#7d6f4c','#63573a');a.p.push({...C([0,-.42,0],[0,-.58,0],.1,.075,'#d79a2c',METAL),k:.01});return a};
// Makaraksha: a crocodile's snout, eyes and back ridge
M.makaraksha=()=>champion({skin:'#4b7a55',light:'#8aa06a',lip:'#3c6244',cloth:'#7a4214',iris:'#ffd21a',muz:.8,dress(p,h,y){
  p.push({...C([0,y-.045,-.08],[0,y-.085,-.31],.068,.043,'#4b7a55'),k:.03},{...C([0,y-.09,-.08],[0,y-.12,-.29],.055,.034,'#8aa06a'),k:.015},...pair({...E(.024,y-.045,-.33,.018,.016,.02,'#3c6244'),k:.015}),...pair({...E(.045,y+.055,-.09,.036,.03,.036,'#4b7a55'),k:.02}));
  for(const s of[1,-1])for(let i=0;i<7;i++)h.push([spike,'#fff4d8',s*(.058-i*.003),y-.1-i*.004,-.13-i*.028,.007,.028,.007,3.14,0,0,0]);
  for(let i=0;i<9;i++)h.push([spike,'#355c3e',0,y+.12-i*.09,.1+Math.sin(i*.4)*.08,.026,.11,.045,1.1+i*.06,0,0,0]);
  for(const s of[1,-1])for(let i=0;i<4;i++)h.push([spike,'#355c3e',s*(.14+i*.045),1.585-i*.012,.02,.024,.075,.03,0,0,-s*.3,0]);
  h.push([cup,GD,0,y+.1,.02,.1,.05,.11],[spike,GD,0,y+.2,.02,.03,.16,.03],[orb,RD,0,y+.11,-.092,.018,.022,.01,0,0,0,0])}});
M.makaraksha_arm=()=>{const a=bossArm('#4b7a55','#8aa06a');for(let i=0;i<6;i++)a.h.push([spike,'#355c3e',0,-.05-i*.09,.1-i*.006,.022,.07,.03,1.4,0,0,0]);return a};
// Indrajit: the storm-dark sorcerer prince under a serpent's hood
M.indrajit=()=>champion({skin:'#41639c',light:'#5377b0',lip:'#6a4a78',cloth:'#c78a16',iris:'#7fe8ff',beard:'#41639c',crown:1.3,muscle:1.18,dress(p,h,y){
  const g='#1f7a68';p.push(...chain(curve([[0,1.1,.2],[.05,1.45,.26],[0,1.75,.24],[0,y+.2,.2]],12),.06,.07,g,.0,none));
  for(let i=-2;i<=2;i++){const a=i*.36,x=Math.sin(a)*.36,z=y+.1+Math.cos(a)*.34;p.push({...C([Math.sin(a)*.1,y+.08,.2],[x*.85,z-.05,.17],.05,.045,g),k:.04},{...E(x,z,.13,.075,.1,.035,'#2a9a80'),k:.03},{...E(x,z+.035,.08,.035,.03,.06,g),k:.02});h.push([dot,'#ffe23a',x-.016,z+.05,.03,.009,.009,.007,0,0,0,0],[dot,'#ffe23a',x+.016,z+.05,.03,.009,.009,.007,0,0,0,0],[orb,LG,x,z-.02,.09,.022,.03,.008])}
  for(const s of[1,-1])h.push([bead,LG,s*.245,1.5,0,.13,.12,.1,1.57]);for(let i=0;i<9;i++)h.push([tube,'#d8ecff',-.16+i*.04,1.62+Math.abs(i-4)*-.02,.3,.008,.5,.008,.1,0,(i-4)*-.09,0])}});
M.indrajit_arm=()=>bossArm('#41639c','#35528a');
// Mahiravan: the sorcerer king of Patala, crowned with flame-shaped horns
M.mahiravan=()=>champion({skin:'#4a2f56',light:'#5f3f6c',lip:'#3a2244',cloth:'#5a0c12',beard:'#4a2f56',iris:'#ff5a10',dress(p,h,y){
  for(const s of[1,-1]){h.push([rope([[s*.07,y+.1,0],[s*.2,y+.2,.02],[s*.22,y+.36,.0],[s*.12,y+.5,-.03]],.026),'#d8c39a',0,0,0,1,1,1,0,0,0,0]);p.push({...E(s*.25,1.56,0,.12,.06,.12,'#2a1420'),k:.02});for(let i=0;i<3;i++)h.push([spike,'#d8c39a',s*(.2+i*.055),1.63,0,.02,.1,.02,0,0,-s*(.15+i*.3),0])}
  for(let i=0;i<7;i++){const a=(i-3)*.33;h.push([spike,i%2?'#ff7a1c':'#ffb02a',Math.sin(a)*.11,y+.19-Math.abs(i-3)*.012,-.02-Math.cos(a)*.08,.022,.17,.016,-.1,0,-a*.5,0])}h.push([bead,GD,0,y+.095,0,.106,.118,.16,1.57],[orb,'#ff5a10',0,y+.12,-.125,.022,.03,.012,0,0,0,0]);
  for(let i=0;i<9;i++){const a=(i-4)/4,x=a*.17,Y=1.52-.3*(1-a*a),z=-.12-.06*(1-a*a);h.push([dot,'#e9dcc0',x,Y,z,.032,.036,.03,0,0,0,0],[pip,'#1a0c0c',x-.011,Y+.004,z-.028,.009,.01,.006,0,0,0,0],[pip,'#1a0c0c',x+.011,Y+.004,z-.028,.009,.01,.006,0,0,0,0],[box,'#e9dcc0',x,Y-.034,z-.004,.03,.018,.03,0,0,0,0])}
  for(const k of[0,1,2])h.push([box,'#d8d2cc',0,y+.05+k*.014,-.118,.085-k*.012,.005,.006,0,0,0,0])}});
M.mahiravan_arm=()=>bossArm('#4a2f56','#3a2244');

/* ---------- Troops ---------- */
// War elephant with armour and a gold cloth. It walks on the same leg data as the boar.
M.elephant=()=>{const a='#5e5a66',b='#6f6a76',p=[E(0,1.12,.12,.46,.46,.68,a),E(0,1.3,-.1,.4,.34,.5,a),E(0,1.38,-.72,.29,.33,.3,b),E(0,1.58,-.66,.2,.17,.2,b),...chain(curve([[0,1.32,-.92],[0,1.05,-1.13],[0,.66,-1.14],[.04,.36,-1.05],[.06,.24,-1.16]],14),.125,.05,b,0,none),...pair({...E(.35,1.42,-.56,.19,.27,.045,'#716873'),k:.03}),...chain(curve([[0,1.35,.76],[0,1.0,.92],[0,.72,.9]],5),.03,.018,a,0,none)];
  for(const s of[1,-1])for(const z of[-.42,.52]){const l=[(z<0?s:-s)*.26,0,0];p.push(C([.25*s,1.0,z],[.26*s,.48,z],.18,.14,a,0,l),C([.26*s,.48,z],[.26*s,.12,z],.14,.135,a,0,l),{...E(.26*s,.07,z-.02,.15,.07,.16,b,0,l),k:.02})}
  p.push({...E(0,1.24,.1,.5,.36,.46,'#a81c26',CLOTH),k:.02});const h=[[bead,GD,0,1.22,.1,.482,.43,.35,1.57],[box,GD,0,1.62,-.86,.2,.24,.03,-.5],[orb,RD,0,1.62,-.89,.05,.06,.03,0,0,0,0],[box,'#5a2a18',0,1.6,.1,.56,.2,.62,0,0,0,0],[box,GD,0,1.7,.1,.62,.05,.68],[box,'#b3201b',0,2.24,.1,.7,.07,.78,0,0,0,.5],[box,GD,0,2.29,.1,.5,.05,.56],[cup,GD,0,2.36,.1,.12,.1,.12]];
  for(const s of[1,-1]){h.push([rope([[s*.13,1.22,-.92],[s*.2,1.0,-1.18],[s*.2,.98,-1.45],[s*.14,1.12,-1.62]],.034),'#fff0cc',0,0,0,1,1,1,0,0,0,0],[spike,'#d8dade',s*.135,1.14,-1.65,.03,.12,.03,-1.1,0,0],[pip,'#ff5a1a',s*.225,1.46,-.88,.03,.028,.02,0,0,0,0]);for(const z of[-.15,.35])h.push([tube,GD,s*.28,1.95,z,.018,.56,.018])}return{p,h,step:.024,tri:5200,soft:.09}};
// Guard of Patala: serpent hood, scales and a trident
M.naga=()=>{const g='#2f6a5a',[p,h,y]=warrior({muscle:1.12,fur:g,light:'#4a8a70',skin:g,hair:'#0f1a18',beard:g,brow:'#0f1a18',lip:'#275648',cloth:'#5a1030',gold:1,iris:'#ffd21a',tail:[[0,1,.12],[.05,.78,.3],[-.05,.52,.5],[.1,.34,.75],[-.1,.3,1.0]]});bald(p);
  p.push({...E(0,y+.02,.06,.24,.26,.05,'#3a7f6a'),k:.05},{...E(0,1.6,.08,.16,.2,.06,'#3a7f6a'),k:.05});for(const s of[1,-1])h.push([orb,LG,s*.14,y+.04,.012,.035,.05,.01],[pip,'#ffd21a',s*.034,y+.012,-.114,.018,.013,.01,0,0,0,0],[spike,'#fff4d8',s*.022,y-.06,-.146,.006,.034,.006,3.14,0,0,0]);
  const l=[0,1,0];h.push([tube,GD,.37,1.35,-.26,.015,.95,.015,.1,0,0,1,l]);for(const k of[-1,0,1])h.push([spike,'#d8dade',.37+k*.07,1.93+(k?0:.04),-.315,.02,.2,.02,.1,0,0,1,l]);h.push([box,GD,.37,1.83,-.307,.17,.025,.025,.1,0,0,1,l]);return{p,h,step:.018,tri:4200}};
module.exports=M;
