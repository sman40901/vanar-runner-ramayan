// Every living character. Figures are 2 units tall and face -Z.
const S=require('./sculpt');
const {THREE,T,E,C,pair,chain,curve,none,METAL,orb,dot,pip,tube,cup,spike,bead,thin,box,arc,GD,LG,RD,MR}=S,CLOTH=-.5;
/* ---------- A tall warrior, 2 units high, facing -z ---------- */
function warrior(o){
  const f=o.fur,lt=o.light,sk=o.skin||'#b87a50',ha=o.hair||'#2e1c12',cl=o.cloth||MR,p=[],h=[],m=o.muscle||1,G=o.gold||0;
  const F=(x,y,z,rx,ry,rz,c=f,l)=>E(x,y,z,rx,ry,rz,c,1,l);
  p.push(C([0,.98,.005],[0,1.2,0],.13,.135,f,1),F(0,1.37,.015,.19,.19,.135),...pair(F(.17,1.33,.04,.07*m,.15,.075)),
    ...pair({...F(.088,1.425,-.098,.098*m,.07*m,.052*m,lt),k:.022}),...[1.265,1.195,1.125].flatMap((y,i)=>pair({...F(.043,y,-.118+i*.004,.038,.032,.024*m,lt),k:.012})),...pair(F(.135,1.15,-.02,.045,.1,.075)),
    ...pair(C([.03,1.62,.035],[.18,1.53,.02],.065,.055,f,1)),...pair(F(.09,1.42,.11,.08*m,.1,.04)),C([0,1.5,.01],[0,1.7,-.005],.08,.07,f,1));
  // arms and legs
  for(const s of[1,-1]){
    const A=o.arms?o.arms[s>0?0:1]:{e:[.39,1.2,.03],h:[.37,1.02,-.17]},l=o.arms?none:[0,s,0],S=[.245*s,1.485,.005],e=[A.e[0]*s,A.e[1],A.e[2]],w=[A.h[0]*s,A.h[1],A.h[2]],v=(a,b,t)=>a.map((q,i)=>q+(b[i]-q)*t);
    const d=(()=>{const q=w.map((a,i)=>a-e[i]),n=Math.hypot(...q);return q.map(a=>a/n)})(),up=(()=>{const q=e.map((a,i)=>a-S[i]),n=Math.hypot(...q);return q.map(a=>a/n)})();
    p.push(F(...S,.09*m,.088*m,.088*m,f,l),C(S,e,.07*m,.052,f,1,l));{const b=v(S,e,.5);p.push(F(b[0]+.008*s,b[1],b[2]-.03,.052*m,.08,.05*m,f,l),F(b[0],b[1]+.02,b[2]+.03,.05*m,.085,.045*m,f,l))}
    {const b=v(e,w,.28);p.push(C(e,b,.055,.062*m,f,1,l),C(b,w,.062*m,.036,f,1,l))}
    const a1=Math.abs(d[1])>.8?[1,0,0]:[0,1,0],sd=(()=>{const q=[d[1]*a1[2]-d[2]*a1[1],d[2]*a1[0]-d[0]*a1[2],d[0]*a1[1]-d[1]*a1[0]],n=Math.hypot(...q);return q.map(a=>a/n*(o.flip&&s<0?-1:1))})(),nr=[d[1]*sd[2]-d[2]*sd[1],d[2]*sd[0]-d[0]*sd[2],d[0]*sd[1]-d[1]*sd[0]],pt=(a,b,c)=>w.map((q,i)=>q+d[i]*a+sd[i]*b+nr[i]*c),hc=o.hand||sk;
    p.push(C(pt(.01,0,0),pt(.075,0,0),.036,.042,hc,.15,l));
    if(o.fine){const grip=A.grip?1:0;for(let i=-1.5;i<2;i++){const k=pt(.105,i*.024,0),t=grip?pt(.115,i*.024,-.055):pt(.165-Math.abs(i)*.008,i*.03,-.012);p.push({...C(k,t,.016,.013,hc,.1,l),k:.014});if(grip)p.push({...C(t,pt(.075,i*.022,-.06),.013,.012,hc,.1,l),k:.014})}p.push({...C(pt(.04,.035,-.01),pt(.09,.07,-.03),.018,.013,hc,.1,l),k:.02})}
    const bd=o.fine?bead:thin;if(G){const q=new T.Quaternion().setFromUnitVectors(new T.Vector3(0,0,1),new T.Vector3(...d)),r=new T.Euler().setFromQuaternion(q);for(const t of o.fine?[.86,.94,1.01]:[.92])h.push([bd,GD,...v(e,w,t),.05,.05,.13,r.x,r.y,r.z,1,l]);
      const q2=new T.Quaternion().setFromUnitVectors(new T.Vector3(0,0,1),new T.Vector3(...up)),r2=new T.Euler().setFromQuaternion(q2);if(o.fine)h.push([bead,GD,...v(S,e,.42),.088*m,.088*m,.13,r2.x,r2.y,r2.z,1,l])}
    const B=o.legs?o.legs[s>0?0:1]:{k:[.12,.52,-.035],a:[.125,.1,.03]},g=o.legs?none:[s,0,0],H=[.095*s,.93,0],kn=[B.k[0]*s,B.k[1],B.k[2]],an=[B.a[0]*s,B.a[1],B.a[2]];
    p.push(C(H,kn,.115*m,.068,f,1,g));{const b=v(H,kn,.45);p.push(F(b[0]+.02*s,b[1],b[2]-.045,.065*m,.14,.055*m,f,g),F(b[0],b[1]-.02,b[2]+.04,.065*m,.13,.055*m,f,g))}
    p.push(F(kn[0],kn[1],kn[2]-.02,.055,.055,.05,f,g),C(kn,an,.064,.04,f,1,g));{const b=v(kn,an,.3);p.push(F(b[0],b[1],b[2]+.04,.056*m,.11,.05*m,f,g))}
    const fy=an[1]-.065;p.push(C([an[0],fy+.01,an[2]+.03],[an[0]+.015*s,fy,an[2]-.13],.04,.034,sk,.4,g));if(o.fine)for(let i=-1.5;i<2;i++)p.push({...C([an[0]+.015*s+i*.022,fy,an[2]-.14],[an[0]+.015*s+i*.026,fy-.006,an[2]-.19],.016,.013,sk,0,g),k:.014});
    if(G&&o.fine)h.push([bead,GD,...v(kn,an,.93),.05,.05,.13,1.57,0,0,1,g]);
    // short wrapped dhoti with a gold hem
    const hem=v(H,kn,o.fine?.62:.6);p.push({...C(H,hem,.145*Math.max(1,m*.98),.128*Math.max(1,m*.98),cl,CLOTH,g.map(a=>a*.85)),k:.03});p.push({...C(v(H,kn,.61),v(H,kn,.65),.13*Math.max(1,m*.98),.127*Math.max(1,m*.98),GD,METAL,g.map(a=>a*.9)),k:.01});
  }
  p.push({...E(0,.985,.005,.178*Math.max(1,m*.96),.115,.152*Math.max(1,m*.96),cl,CLOTH),k:.03},{...E(0,1.065,0,.158,.032,.142,G?GD:cl,G?METAL:CLOTH),k:.008});
  // head
  const y=1.8;
  p.push(F(0,y+.045,.01,.098,.108,.112,ha),{...E(0,y-.005,-.045,.079,.098,.07,sk,.25),k:.02},...pair({...E(.05,y-.015,-.085,.034,.028,.026,sk,.2),k:.02}),{...C([-.055,y+.04,-.1],[.055,y+.04,-.1],.019,.019,o.brow||ha,.7),k:.015},
    {...C([0,y+.025,-.112],[0,y-.022,-.128],.015,.021,sk,.1),k:.015},{...E(0,y-.055,-.108,.05*(o.muz||1),.034*(o.muz||1),.038*(o.muz||1),o.lip||'#c98d64',.15),k:.018},...pair(E(.101*(o.ear?1.12:1),y+.0,-.005,.017*(o.ear||1),.036*(o.ear||1),.027*(o.ear||1),sk,.2)));if(o.ear)p.push(...pair({...F(.082,y-.03,-.045,.034,.07,.04,o.beard),k:.02}),...pair({...F(.05,y+.075,-.07,.05,.03,.045,o.beard),k:.02}));
  p.push(...pair({...C([.088,y+.0,-.012],[.062,y-.09,-.055],.03,.036,o.beard||ha,1),k:.02}),{...F(0,y-.118,-.078,.052,.04,.04,o.beard||ha),k:.025});
  if(o.mane)p.push(C([0,y+.03,.07],[0,y-.22,.1],.085,.06,ha,1),...pair(C([.075,y-.01,.04],[.11,y-.23,.045],.045,.028,ha,1)));
  const eye=(q,r)=>[1,-1].flatMap(s=>[[q,'#f7efe0',.033*s,y+.012,-.103,r,r*.75,r*.7,0,0,0,0],[q,o.iris||'#8a4a16',.033*s,y+.012,-.103-r*.42,r*.55,r*.55,r*.4,0,0,0,0],[q,'#100804',.033*s,y+.012,-.103-r*.66,r*.3,r*.3,r*.22,0,0,0,0]]);
  h.push(...(o.fine?eye(o.mid?dot:orb,.0165):[1,-1].map(s=>[pip,'#1a0d08',.034*s,y+.012,-.112,.014,.01,.01,0,0,0,0])));
  const mz=-(.038*((o.muz||1)-1));if(o.fine)h.push([orb,'#7c4030',0,y-.058,-.144+mz,.03,.0035,.006,0,0,0,0],[dot,'#3a1c12',.011,y-.03,-.146+mz,.005,.004,.004,0,0,0,0],[dot,'#3a1c12',-.011,y-.03,-.146+mz,.005,.004,.004,0,0,0,0]);
  p.push(...chain(curve(o.tail||[[0,1.0,.12],[.02,.86,.3],[.05,.84,.5],[.08,1.05,.66],[.06,1.32,.66],[0,1.5,.54],[-.02,1.56,.42]],o.fine?30:12),.042,.03,f,1,o.tail?none:[0,0,1]).map(q=>({...q,k:.006})));
  return[p,h,y];
}
function flap(h,w=.17,len=.42){ // flat pleated sash that hangs from the belt
  for(let i=-2;i<=2;i++)h.push([box,i%2?'#8c1a26':MR,i*w/5,1.03-len/2,-.158-Math.abs(i%2)*.006,w/5+.002,len,.012,-.04,0,0,.5]);
  h.push([box,GD,0,1.03-len,-.146,w+.008,.03,.018],...[1,-1].map(s=>[box,GD,s*w/2,1.03-len/2,-.158,.008,len,.016,-.04]));
}
// A wide pleated cape with a gold border. It hangs from the shoulders and flutters more towards its hem.
function cape(h,color,border=GD){
  const W=36,H=22,sheet=(u0,u1,v0,v1,lift)=>{const g=new T.PlaneGeometry(1,1,W,H),p=g.attributes.position;for(let i=0;i<p.count;i++){const u=u0+(p.getX(i)+.5)*(u1-u0),v=v0+(.5-p.getY(i))*(v1-v0),a=(u-.5)*2,wide=.205+.17*v**.8,pleat=Math.sin(u*Math.PI*11)*.017*(.25+v);
      p.setXYZ(i,a*wide,1.585-v*.93-.05*a*a*(1-v),.1+.135*Math.sin(Math.min(1,v*5)*1.57)+.13*v*v-.085*a*a*(1-v*.45)+pleat+lift)}g.computeVertexNormals();return g};
  const loose=(x,y)=>[0,0,Math.max(0,(1.5-y)/.85)*.55],back=g=>{const q=g.clone();q.index.array.reverse();q.attributes.normal.array.forEach((n,i,a)=>a[i]=-n);return q};
  for(const [g,c,k] of [[sheet(0,1,0,1,0),color,.5],[sheet(0,1,.93,1,.006),border,.9],[sheet(0,.05,0,1,.006),border,.9],[sheet(.95,1,0,1,.006),border,.9]]){h.push([g,c,0,0,0,1,1,1,0,0,0,k,loose],[back(g),c,0,0,-.004,1,1,1,0,0,0,k,loose])}
  for(const s of[1,-1])h.push([orb,GD,s*.2,1.565,.03,.04,.04,.03],[orb,RD,s*.2,1.565,.0,.018,.018,.012,0,0,0,0]);
}
function belt(h){h.push([bead,LG,0,1.095,0,.15,.134,.09,1.57],[bead,LG,0,1.035,0,.165,.148,.09,1.57],[orb,GD,0,1.065,-.146,.045,.04,.022],[orb,RD,0,1.065,-.164,.02,.018,.012,0,0,0,0],...[1,-1].flatMap(s=>[[orb,GD,s*.075,1.065,-.128,.02,.022,.014],[arc,GD,s*.09,1.0,-.135,.055,.05,.05,.1,-s*.5,-2.3]]))}
function mukut(h,y,s=1){
  h.push([cup,GD,0,y+.085,.002,.112,.055,.122],[bead,LG,0,y+.06,.0,.101,.112,.11,1.57],[bead,LG,0,y+.112,.002,.113,.123,.1,1.57],[orb,GD,0,y+.125,.005,.1,.085*s,.108],[bead,LG,0,y+.17,.005,.085,.09,.09,1.57],[orb,GD,0,y+.185,.005,.066,.055*s,.07],[bead,LG,0,y+.222,.005,.045,.048,.09,1.57],[orb,GD,0,y+.235,.005,.034,.036,.034],[spike,GD,0,y+.285,.005,.016,.06,.016],[orb,LG,0,y+.315,.005,.009]);
  for(let i=0;i<9;i++){const a=(i-4)*.36;h.push([orb,GD,Math.sin(a)*.115,y+.135,-Math.cos(a)*.122,.02,.034,.012,0,-a,0],[dot,i%2?'#1f8a5b':RD,Math.sin(a)*.118,y+.086,-Math.cos(a)*.128,.011,.013,.007,0,-a,0,0])}
  h.push([orb,GD,0,y+.15,-.12,.032,.05,.014],[orb,RD,0,y+.145,-.133,.014,.02,.009,0,0,0,0]);
}
function halo(h,y){h.push([arc,GD,0,y+.09,.1,.19,.19,.16,0,0,-.785],[arc,LG,0,y+.09,.1,.165,.165,.1,0,0,-.785]);for(let i=0;i<=18;i++){const a=-.72+i/18*4.58;h.push([orb,GD,Math.cos(a)*.213,y+.09+Math.sin(a)*.213,.1,.013,.022,.01,0,0,a-1.57])}}
function collar(h){h.push([bead,GD,0,1.56,-.03,.125,.095,.2,1.05],[bead,LG,0,1.545,-.04,.14,.112,.1,1.0],[orb,GD,0,1.462,-.152,.026,.03,.012],[orb,RD,0,1.462,-.163,.012,.014,.008,0,0,0,0]);
  for(let i=0;i<34;i++){const t=i/33,x=.16-t*.29,y=1.56-t*.48;h.push([pip,LG,x,y,-.105-.055*Math.sin(Math.min(1,t*1.5)*Math.PI*.8),.006,.006,.006,0,0,0,0])}}
function gada(h,x,y,z,rx,rz,l=none){const m=new T.Matrix4().makeRotationFromEuler(new T.Euler(rx,0,rz)),q=(d,g,c,...s)=>{const v=new T.Vector3(0,d,0).applyMatrix4(m);h.push([g,c,x+v.x,y+v.y,z+v.z,...s,rx,0,rz,1,l])};q(.18,tube,GD,.017,.72,.017);q(-.2,orb,GD,.03,.03,.03);q(.05,orb,LG,.024,.02,.024);q(.66,orb,GD,.125,.13,.125);q(.55,orb,LG,.05,.04,.05);q(.8,spike,GD,.035,.08,.035);
  for(const k of[0,1,2,3]){const v=new T.Vector3(0,.66,0).applyMatrix4(m),e=new T.Euler().setFromQuaternion(new T.Quaternion().setFromEuler(new T.Euler(rx,0,rz)).multiply(new T.Quaternion().setFromAxisAngle(new T.Vector3(0,1,0),k*.785)));h.push([bead,LG,x+v.x,y+v.y,z+v.z,.124,.129,.05,e.x,e.y,e.z,1,l])}}
const HAN={fine:1,gold:1,muscle:1.12,mane:1,fur:'#e2b472',light:'#f3d199',skin:'#cf9468',hair:'#2b1810',beard:'#3a2114'};
const M={};
M.hanuman_standing=()=>{const[p,h,y]=warrior({...HAN,flip:1,arms:[{e:[.5,1.42,-.06],h:[.72,1.62,-.1]},{e:[.4,1.2,.05],h:[.41,.95,-.03]}],legs:[{k:[.23,.66,-.24],a:[.25,.26,-.2]},{k:[.14,.52,.0],a:[.16,.1,.05]}],tail:[[0,1.0,.12],[-.1,.76,.3],[-.34,.66,.4],[-.58,.8,.42],[-.62,1.1,.42],[-.5,1.36,.42],[-.46,1.56,.42],[-.52,1.7,.4]]});
  mukut(h,y,1.1);halo(h,y);belt(h);flap(h);collar(h);return{p,h,step:0.0105,tri:42000}};
M.hanuman_flying=()=>{const[p,h,y]=warrior({...HAN,flip:1,arms:[{e:[.42,1.6,-.08],h:[.44,1.86,-.18],grip:1},{e:[.42,1.42,-.18],h:[.36,1.5,-.44]}],legs:[{k:[.15,.56,.16],a:[.15,.2,.4]},{k:[.13,.6,-.12],a:[.14,.24,.14]}],tail:[[0,1.0,.12],[.05,.8,.34],[.1,.78,.62],[.06,1.0,.86],[-.04,1.3,.9],[-.06,1.52,.76],[-.02,1.6,.6]]});
  mukut(h,y,1.1);halo(h,y);belt(h);flap(h);collar(h);gada(h,.445,1.98,-.27,.1,.08);return{p,h,step:0.0115,tri:26000}};
M.captain=()=>{const[p,h,y]=warrior({fine:1,gold:1,muscle:1.05,fur:'#a9713f',light:'#d3a26a',skin:'#c4855a',hair:'#4a2c18',beard:'#d8ab70',lip:'#d9a27a',muz:1.12,ear:1.3,cloth:'#c2571a'});
  h.push([cup,GD,0,y+.09,.0,.108,.045,.12],[bead,LG,0,y+.07,0,.1,.112,.1,1.57],[orb,GD,0,y+.14,-.118,.03,.05,.012],[orb,RD,0,y+.13,-.13,.013,.018,.008,0,0,0,0]);for(const s of[1,-1])h.push([orb,GD,s*.05,y+.125,-.108,.02,.034,.012]);
  p.push({...C([-.2,1.545,.07],[.2,1.545,.07],.062,.062,'#d8201c',CLOTH),k:.03});cape(h,'#c81a1c');belt(h);collar(h);return{p,h,step:0.012,tri:20000}};
const van=(tri,step,extra)=>()=>{const[p,h]=warrior({...extra,muscle:1.08,fur:'#e0a86c',light:'#f2dcb4',skin:'#d49a78',lip:'#e3b08c',hair:'#7d5230',beard:'#f6e2bd',brow:'#7d5230',muz:1.3,ear:1.45,cloth:'#9c2a1c'});p.push({...C([-.17,1.55,.06],[.17,1.55,.06],.06,.06,'#ef8a1d',CLOTH),k:.03});return{p,h,step,tri}};
M.vanara_near=van(5200,.0175,{fine:1,mid:1});M.vanara_far=van(1500,.024);
M.rakshasa=()=>{const D={muscle:1.2,fur:'#5d5480',light:'#76699a',skin:'#5a4c7c',hair:'#120c18',beard:'#1a1020',brow:'#1a1020',lip:'#4c3f6c',cloth:'#4a1020',gold:1,iris:'#c81e10',hand:'#483c66'};const[p,h,y]=warrior({...D,tail:[[0,1,.05],[0,1,.06],[0,1,.07]]});for(const q of p)if(q.f>0&&!['#120c18','#1a1020'].includes(q.c))q.f=0;
  for(const s of[1,-1])h.push([spike,'#e8d8b4',s*.1,y+.2,0,.03,.2,.03,0,0,-s*.5,0],[spike,'#fff4d8',s*.022,y-.05,-.148,.007,.03,.007,0,0,0,0],[pip,'#ffb020',s*.034,y+.012,-.114,.017,.012,.01,0,0,0,0]);
  const l=[0,1,0];h.push([tube,'#4a3020',.37,1.25,-.26,.016,.62,.016,.1,0,0,0,l],[orb,'#8a8f98',.37,1.56,-.29,.075,.08,.075,0,0,0,1,l]);return{p,h,step:0.018,tri:3800}};
const DE={hair:'#120c18',beard:'#1a1020',brow:'#1a1020'},bald=p=>{for(const q of p)if(q.f>0&&!['#120c18','#1a1020'].includes(q.c))q.f=0},stub=[[0,1,.05],[0,1,.06],[0,1,.07]];
const horns=(h,y,w=.03,l=.2,t=.5)=>{for(const s of[1,-1])h.push([spike,'#e8d8b4',s*.1,y+.2,0,w,l,w,0,0,-s*t,0],[spike,'#fff4d8',s*.022,y-.05,-.148,.007,.03,.007,0,0,0,0],[pip,'#ffb020',s*.034,y+.012,-.114,.017,.012,.01,0,0,0,0])};
// giant guard: armour, spiked shoulders and a heavy club
M.giant=()=>{const[p,h,y]=warrior({...DE,muscle:1.4,fur:'#8f3b34',light:'#a8544a',skin:'#8a3a34',lip:'#6e2c2a',hand:'#74302c',cloth:'#2c2630',gold:1,tail:stub});bald(p);horns(h,y,.04,.17,1.1);const l=[0,1,0];
  p.push({...E(0,1.3,-.03,.215,.17,.165,'#5a5560'),k:.02},...pair({...E(.27,1.55,0,.13,.09,.13,'#5a5560',0,l),k:.02}),{...E(0,1.2,-.05,.19,.14,.15,'#6b6470'),k:.02});
  for(const s of[1,-1])h.push([spike,'#d8c9a0',s*.3,1.67,0,.035,.16,.035,0,0,-s*.4,0,[0,s,0]]);h.push([orb,GD,0,1.36,-.2,.06,.06,.02],[cup,'#5a5560',0,y+.1,0,.112,.05,.124],[bead,GD,0,y+.075,0,.104,.116,.1,1.57],
    [tube,'#4a3020',.39,1.3,-.27,.022,.7,.022,.1,0,0,0,l],[orb,'#6d6f78',.39,1.7,-.31,.12,.16,.12,0,0,0,1,l]);for(let i=0;i<6;i++){const a=i*1.047;h.push([spike,'#d8dade',.39+Math.cos(a)*.13,1.7,-.31+Math.sin(a)*.13,.03,.09,.03,Math.sin(a)*1.57,0,-Math.cos(a)*1.57,1,l])}return{p,h,step:0.018,tri:7000}};
// archer: lean, hooded, bow drawn
M.archer=()=>{const[p,h,y]=warrior({...DE,muscle:.95,fur:'#3f6b5c',light:'#548374',skin:'#3d6658',lip:'#315447',hand:'#31564a',cloth:'#5a3a18',tail:stub,arms:[{e:[.38,1.45,-.2],h:[.34,1.47,-.46]},{e:[.46,1.47,.04],h:[.2,1.49,-.17]}]});bald(p);horns(h,y,.018,.11,.9);
  p.push({...E(0,y+.05,.03,.12,.115,.12,'#8c2a1c',CLOTH),k:.02},{...C([0,y-.08,.09],[0,1.35,.13],.1,.13,'#8c2a1c',CLOTH),k:.03});
  const bow=new T.TorusGeometry(1,.035,5,18,2.2);h.push([bow,'#d9a441',.34,1.48,-.05,.5,.5,.5,0,1.57,-1.1,0],[tube,'#f3ead2',.34,1.48,-.46+.0,.004,.02,.004,0,0,0,0]);h.push([tube,'#e8d8b4',.27,1.49,-.42,.008,.62,.008,1.57,0,.0,0],[spike,'#d8dade',.27,1.49,-.76,.022,.07,.022,-1.57,0,0,0],[tube,'#6b3a1c',-.1,1.45,.2,.06,.42,.06,0,0,-.4,0]);for(const k of[-.03,0,.03])h.push([tube,'#e8d8b4',-.02+k,1.69,.2+k,.006,.16,.006,0,0,-.4,0]);return{p,h,step:0.018,tri:3800}};
// winged night hunter
M.flyer=()=>{const[p,h,y]=warrior({...DE,muscle:1.05,fur:'#4a3a66',light:'#5e4c80',skin:'#46365f',lip:'#3a2c50',hand:'#2e2340',cloth:'#6a1420',tail:[[0,1,.12],[0,.8,.3],[0,.6,.42],[0,.42,.4],[0,.3,.5]],arms:[{e:[.42,1.28,-.12],h:[.36,1.12,-.36]},{e:[.42,1.28,-.12],h:[.36,1.12,-.36]}],legs:[{k:[.14,.58,-.12],a:[.13,.26,.14]},{k:[.12,.56,-.02],a:[.12,.2,.2]}]});bald(p);horns(h,y,.03,.2,.3);
  const pts=[[.06,.0],[.45,.42],[1.05,.55],[1.5,.2],[1.18,.12],[1.08,-.28],[.8,-.02],[.62,-.42],[.4,-.12],[.1,-.34]];for(const s of[1,-1]){const q=new T.Shape(pts.map(a=>new T.Vector2(a[0]*s,a[1])));for(const back of[0,1]){const g=new T.ShapeGeometry(q);if(back){const n=g.attributes.normal;for(let i=0;i<n.count;i++)n.setXYZ(i,0,0,-1);const a=g.index.array;for(let i=0;i<a.length;i+=3){const t=a[i];a[i]=a[i+1];a[i+1]=t}}h.push([g,back?'#a83248':'#7c2036',0,1.42,.17,1,1,1,0,0,0,0,[0,0,-1]])}
    for(const [a,b] of [[0,1],[1,2],[2,3],[1,5],[1,7]]){const A=pts[a],B=pts[b],L=Math.hypot(B[0]-A[0],B[1]-A[1]);h.push([tube,'#2e2038',s*(A[0]+B[0])/2,1.42+(A[1]+B[1])/2,.17,.02,L,.02,0,0,-s*Math.atan2(B[0]-A[0],B[1]-A[1]),0,[0,0,-1]])}}return{p,h,step:0.018,tri:3600}};
// charging war boar
M.boar=()=>{const a='#4c3a3a',b='#6a5048',m='#1c1216',p=[E(0,1.0,.25,.3,.33,.5,a,.6),E(0,1.12,-.25,.35,.38,.42,a,.6),E(0,1.02,-.68,.24,.27,.3,b,.5),C([0,.98,-.8],[0,.86,-1.08],.17,.115,b,.3),{...E(0,.86,-1.17,.12,.1,.05,'#a06a62'),k:.02},...chain(curve([[0,1.32,-.75],[0,1.49,-.35],[0,1.42,.1],[0,1.3,.5]],6),.07,.05,m,1,none),...pair(C([.17,1.24,-.62],[.29,1.42,-.55],.07,.02,a,.4)),...chain(curve([[0,1.12,.72],[.05,1.2,.9],[0,1.05,1.0]],4),.035,.02,m,.6,none)];
  for(const s of[1,-1])for(const z of[-.42,.5]){const l=[(z<0?s:-s)*.36,0,0];p.push(C([.19*s,.95,z],[.2*s,.5,z+.03],.14,.085,a,.5,l),C([.2*s,.5,z+.03],[.2*s,.1,z],.075,.055,b,.2,l),{...E(.2*s,.06,z-.03,.075,.07,.09,m,0,l),k:.02})}
  const h=[[bead,GD,0,1.08,-.02,.37,.4,.3,0]];for(const s of[1,-1])h.push([spike,'#fff0cc',s*.14,.92,-1.1,.035,.24,.035,-.5,0,-s*.7,0],[pip,'#ff5a1a',s*.13,1.12,-.9,.035,.03,.025,0,0,0,0]);h.push([orb,'#7a1420',0,1.36,.12,.24,.07,.3,0,0,0,0],[orb,GD,0,1.24,-.93,.07,.08,.03,-.4]);return{p,h,step:0.022,tri:4600,soft:.09}};
M.kumbhakarna=()=>{const D={fine:1,gold:1,muscle:1.35,fur:'#6d5a86',light:'#86719e',skin:'#665280',hair:'#140d1a',beard:'#1c1222',brow:'#1c1222',lip:'#55446e',cloth:'#7a1420',iris:'#e01808'};const[p,h,y]=warrior({...D,arms:[{e:[.25,1.47,.002],h:[.25,1.46,.0]},{e:[.25,1.47,.002],h:[.25,1.46,.0]}],tail:[[0,1,.05],[0,1,.06],[0,1,.07]]});
  const q=p.filter(a=>!(Math.abs(a.x)>.21&&a.y>1.3&&a.y<1.56&&a.R<.08));for(const a of q)if(a.f>0&&!['#140d1a','#1c1222'].includes(a.c))a.f=0;q.push({...E(0,1.21,-.04,.2,.17,.16,'#7c6894'),k:.03});for(const s of[1,-1])h.push([spike,'#e8d8b4',s*.115,y+.19,0,.035,.24,.035,0,0,-s*.6,0],[spike,'#fff4d8',s*.024,y-.045,-.15,.009,.045,.009,0,0,0,0]);
  const hh=h.filter(a=>!(a[2]&&Math.abs(a[2])>.2&&a[3]>1.3&&a[3]<1.6));mukut(hh,y,1);belt(hh);collar(hh);return{p:q,h:hh,step:0.0125,tri:24000}};
const bossArm=(s,s2)=>{const p=[E(0,0,0,.12,.115,.12,s),C([0,0,0],[0,-.32,0],.095,.07,s),E(0,-.15,-.04,.075,.11,.06,s),E(0,-.13,.04,.07,.11,.055,s),C([0,-.32,0],[0,-.42,0],.072,.082,s),C([0,-.42,0],[0,-.62,.0],.082,.05,s),E(0,-.7,.0,.08,.075,.085,s2),...[-1.5,-.5,.5,1.5].map(i=>({...C([i*.036,-.7,.07],[i*.036,-.76,.05],.024,.022,s2),k:.012}))];
  return{p,h:[[bead,GD,0,-.17,0,.112,.112,.2,1.57],[bead,GD,0,-.56,0,.075,.075,.14,1.57],[bead,GD,0,-.6,0,.07,.07,.14,1.57]],step:.0125,tri:5000}};
M.kumbhakarna_arm=()=>bossArm('#6d5a86','#5a4872');M.ravan_arm=()=>bossArm('#8a5f48','#754c39');
// Ravan: ten crowned heads and a fan of arms holding weapons
M.ravan=()=>{const D={fine:1,gold:1,muscle:1.22,fur:'#8a5f48',light:'#9c6f55',skin:'#94664c',hair:'#120c10',beard:'#170f12',brow:'#120c10',lip:'#8a5644',muz:.78,cloth:'#8a1420',iris:'#a01810',tail:stub};const[p0,h0,y]=warrior({...D,arms:[{e:[.25,1.47,.002],h:[.25,1.46,.0]},{e:[.25,1.47,.002],h:[.25,1.46,.0]}]});bald(p0);
  const p=p0.filter(a=>!(Math.abs(a.x)>.21&&a.y>1.3&&a.y<1.56&&a.R<.08)),h=h0.filter(a=>!(a[2]&&Math.abs(a[2])>.2&&a[3]>1.3&&a[3]<1.6)),hp=p.filter(a=>a.y>y-.14&&!a.f0),hh=h.filter(a=>a[3]>y-.09);
  for(let i=1;i<=9;i++){const s=i%2?1:-1,n=Math.ceil(i/2),k=.84-n*.03,dx=s*(.075+n*.118),dy=-n*.012,dz=.02+n*.028,mv=(x,b,o)=>b+(x-b)*k+o;
    for(const a of hp)p.push(a.C?{...a,ax:mv(a.ax,0,dx),bx:mv(a.bx,0,dx),x:mv(a.x,0,dx),ay:mv(a.ay,y,dy),by:mv(a.by,y,dy),y:mv(a.y,y,dy),az:mv(a.az,0,dz),bz:mv(a.bz,0,dz),z:mv(a.z,0,dz),ra:a.ra*k,rb:a.rb*k,R:a.R*k,k:.012}:{...a,x:mv(a.x,0,dx),y:mv(a.y,y,dy),z:mv(a.z,0,dz),rx:a.rx*k,ry:a.ry*k,rz:a.rz*k,R:a.R*k,k:.012});
    for(const a of hh){const b=[...a];b[2]=mv(a[2],0,dx);b[3]=mv(a[3],y,dy);b[4]=mv(a[4],0,dz);b[5]=a[5]*k;b[6]=(a[6]===undefined?a[5]:a[6])*k;b[7]=(a[7]===undefined?a[5]:a[7])*k;b[0]=a[0]===orb?dot:a[0];h.push(b)}
    const Y=y+dy;h.push([cup,GD,dx,Y+.075,dz,.09*k,.05,.1*k],[thin,LG,dx,Y+.055,dz,.088*k,.098*k,.1,1.57],[dot,GD,dx,Y+.115,dz,.08*k,.07,.088*k],[dot,GD,dx,Y+.17,dz,.045*k,.045,.045*k],[spike,GD,dx,Y+.22,dz,.012,.06,.012],[dot,RD,dx,Y+.085,dz-.095*k,.014,.018,.008,0,0,0,0])}
  // extra arms
  for(const s of[1,-1])for(let i=0;i<4;i++){const a=-.55+i*.36,S=[s*.2,1.42-.02*i,.12],e=[s*(.2+.34*Math.cos(a)),1.42+.3*Math.sin(a),.24],a2=a+.45,w=[e[0]+s*.32*Math.cos(a2),e[1]+.27*Math.sin(a2),.24];
    p.push(C(S,e,.075,.058,D.fur),C(e,w,.058,.038,D.fur),E(w[0],w[1],w[2]-.01,.045,.045,.045,D.skin));h.push([thin,GD,(e[0]+w[0]*2)/3,(e[1]+w[1]*2)/3,.24,.055,.055,.12,0,1.57,0]);
    const L=.42;if(i%2)h.push([tube,'#6b4a2a',w[0],w[1]+.12,w[2]-.03,.012,.6,.012],[spike,'#d8dade',w[0],w[1]+.5,w[2]-.03,.035,.16,.012]);else h.push([box,'#d8dade',w[0],w[1]+.27,w[2]-.03,.05,L,.012],[spike,'#d8dade',w[0],w[1]+.53,w[2]-.03,.035,.1,.012],[box,GD,w[0],w[1]+.05,w[2]-.03,.14,.03,.03])}
  mukut(h,y,1.15);halo(h,y+.02);belt(h);collar(h);return{p,h,step:0.0125,tri:34000}};

module.exports={models:M,kit:{warrior,mukut,halo,belt,collar,cape,horns,bossArm,bald,stub}};
