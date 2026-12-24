// Trees, plants and rocks. Bark and rock are sculpted; leaves are flat cards that a shader cuts out and sways.
const S=require('./sculpt'),{E,C,chain,curve,rnd,clamp}=S,THREE=S.THREE,M={};
const surf=()=>({P:[],N:[],K:[],U:[],V:[],I:[]}),hex=h=>{const c=new THREE.Color(h);return[c.r,c.g,c.b]};
/* One card: centre, outward direction, half size. V.x = how much the wind moves it. */
function card(s,c,dir,size,col,shade,wind,normal,tw=rnd(0,6.28)){
  const z=new THREE.Vector3(...dir).normalize(),x=new THREE.Vector3(Math.cos(tw),Math.sin(tw)*.4,Math.sin(tw)).cross(z).normalize(),y=z.clone().cross(x),b=s.P.length/3,k=rnd(.85,1.12)*shade;
  for(const [u,v] of [[0,0],[1,0],[1,1],[0,1]]){const p=new THREE.Vector3(...c).addScaledVector(x,(u-.5)*2*size).addScaledVector(y,(v-.5)*2*size);s.P.push(p.x,p.y,p.z);s.N.push(...normal);s.K.push(col[0]*k,col[1]*k,col[2]*k);s.U.push(u,1-v);s.V.push(wind,0)}
  s.I.push(b,b+1,b+2,b,b+2,b+3)}
function crown(blobs,cards,size,cols,wind=1){const s=surf(),low=Math.min(...blobs.map(b=>b[1]-b[4])),hi=Math.max(...blobs.map(b=>b[1]+b[4]));
  for(const [x,y,z,r,ry] of blobs)for(let i=0;i<cards;i++){const t=rnd(0,6.283),u=rnd(-.75,1),q=Math.sqrt(1-u*u),n=[Math.cos(t)*q,u,Math.sin(t)*q],d=rnd(.72,1.02),p=[x+n[0]*r*d,y+n[1]*ry*d,z+n[2]*r*d],up=new THREE.Vector3(n[0],n[1]+.55,n[2]).normalize();
    const shade=clamp(.42+.62*(p[1]-low)/(hi-low)+(d-.9)*.8,.3,1.1);card(s,p,[n[0]+rnd(-.5,.5),n[1]+rnd(-.2,.7),n[2]+rnd(-.5,.5)],size*rnd(.8,1.2),hex(cols[i%cols.length]),shade,wind*(.4+.6*(p[1]-low)/(hi-low)),[up.x,up.y,up.z])}
  return s}
M.banyan=()=>{const b='#8a6a4c',p=[...chain([[0,-.4,0],[.12,1,.05],[-.08,2.1,-.05],[.05,3.1,0]],.36,.2,b)],blobs=[[0,4.9,0,1.25,.8]];
  for(let i=0;i<8;i++){const a=i*.785+.3,l=rnd(.7,1.1);p.push(C([Math.cos(a)*.18,.55,Math.sin(a)*.18],[Math.cos(a)*l,-.28,Math.sin(a)*l],.13,.05,b))}
  for(let i=0;i<6;i++){const a=i*1.047,e=[Math.cos(a)*1.45,3.75+rnd(-.2,.35),Math.sin(a)*1.45];p.push(...chain(curve([[0,2.3+i*.12,0],[Math.cos(a)*.7,2.95,Math.sin(a)*.7],e],4),.13,.05,b));blobs.push([e[0]*1.12,e[1]+.35,e[2]*1.12,rnd(.85,1.1),rnd(.55,.75)]);
    p.push(C([e[0]*.8,e[1]-.35,e[2]*.8],[e[0]*.82,rnd(.9,2),e[2]*.82],.025,.018,b))}
  return{bark:{p,step:.055,tri:1700,soft:.12,ao:.6,bump:[.07,5]},leaf:crown(blobs,34,.46,['#6f9a3a','#86ad45','#5a8433','#9bbd55'])}};
M.bush=()=>{const blobs=[];for(let i=0;i<5;i++){const a=i*1.257;blobs.push([Math.cos(a)*.38,rnd(.25,.45),Math.sin(a)*.38,rnd(.34,.46),rnd(.28,.4)])}return{leaf:crown(blobs,17,.24,['#7aa344','#5f8a36','#93b552'],.5)}};
M.golden_tree=()=>{const b='#c08a35',p=[...chain([[0,-.3,0],[.1,.9,0],[-.05,1.8,.05]],.17,.1,b)],blobs=[[0,2.9,0,.85,.6]];for(let i=0;i<4;i++){const a=i*1.57+.4,e=[Math.cos(a)*.7,2.4+rnd(0,.3),Math.sin(a)*.7];p.push(...chain([[0,1.6,0],[e[0]*.5,2.1,e[2]*.5],e],.08,.04,b));blobs.push([e[0],e[1]+.15,e[2],.55,.42])}return{bark:{p,step:.045,tri:700,soft:.08,ao:.4,bump:[.04,6]},leaf:crown(blobs,26,.3,['#ffd45a','#ffbe3a','#ffe58a'])}};
M.palm=()=>{const b='#a5805a',pts=curve([[0,-.3,0],[.12,1.2,0],[.42,2.9,0],[.6,4.4,0]],16),p=chain(pts,.2,.12,b);pts.forEach((q,i)=>i%1===0&&p.push({...E(q[0],q[1],q[2],.215-i*.005,.05,.215-i*.005,'#8a6642'),k:.02}));for(let i=0;i<4;i++)p.push({...E(.6+Math.cos(i*1.6)*.17,4.25,Math.sin(i*1.6)*.17,.13,.15,.13,'#7a5028'),k:.01});
  const s=surf(),A=['#7fae4a','#6a9a3e','#95bd58'];for(let f=0;f<13;f++){const t=f*2.399,len=rnd(1.9,2.5),lift=rnd(.15,.95),c=hex(A[f%3]),dx=Math.cos(t),dz=Math.sin(t),sg=9;let y=0,r=0,a=lift;const b0=s.P.length/3;
    for(let i=0;i<=sg;i++){const u=i/sg,w=.42*Math.sin(Math.min(1,u*1.25+.12)*Math.PI*.82)+.04;for(const k of[-1,0,1]){const px=.6+dx*r-dz*w*k,pz=dz*r+dx*w*k,py=4.42+y-Math.abs(k)*w*.42;s.P.push(px,py,pz);const n=new THREE.Vector3(-dz*k*.4+dx*.2,1,dx*k*.4+dz*.2).normalize();s.N.push(n.x,n.y,n.z);const q=(.55+.5*u)*(k?1:.9);s.K.push(c[0]*q,c[1]*q,c[2]*q);s.U.push((k+1)/2,1-u);s.V.push(u*1.1,0)}
      r+=Math.cos(a)*len/sg;y+=Math.sin(a)*len/sg;a-=lift>.6?.25:.2}
    for(let i=0;i<sg;i++)for(const k of[0,1]){const q=b0+i*3+k;s.I.push(q,q+1,q+4,q,q+4,q+3)}}
  return{bark:{p,step:.05,tri:1500,soft:.05,ao:.3},frond:s}};
M.grass=()=>{const s=surf();for(let i=0;i<11;i++){const a=i*2.399,r=.05+.17*Math.sqrt(i/11),x=Math.cos(a)*r,z=Math.sin(a)*r,h=rnd(.28,.55),l=rnd(.08,.24),w=rnd(.018,.03),c=hex(['#86ab4a','#a3bd5c','#6c9340'][i%3]),b=s.P.length/3,px=-Math.sin(a),pz=Math.cos(a);
    for(let k=0;k<3;k++){const u=k/2,o=l*u*u,ww=w*(1-u*.55);for(const q of[-1,1]){s.P.push(x+Math.cos(a)*o+px*ww*q,h*u*.86,z+Math.sin(a)*o+pz*ww*q);s.N.push(Math.cos(a)*.35,.9,Math.sin(a)*.35);const d=.45+.65*u;s.K.push(c[0]*d,c[1]*d,c[2]*d);s.U.push(0,0);s.V.push(u*u*.5,0)}}
    s.P.push(x+Math.cos(a)*l*1.5,h,z+Math.sin(a)*l*1.5);s.N.push(Math.cos(a)*.35,.9,Math.sin(a)*.35);s.K.push(c[0]*1.2,c[1]*1.2,c[2]*1.2);s.U.push(0,0);s.V.push(.6,0);s.I.push(b,b+1,b+3,b,b+3,b+2,b+2,b+3,b+5,b+2,b+5,b+4,b+4,b+5,b+6)}return{blade:s}};
const flower=(petal,heart)=>()=>{const s=surf(),P=hex(petal),H=hex(heart),G=hex('#6d9440');const tri=(a,b,c,n,col,w)=>{const i=s.P.length/3;for(const v of[a,b,c]){s.P.push(...v);s.N.push(...n);s.K.push(...col);s.U.push(0,0);s.V.push(w*Math.max(0,v[1]),0)}s.I.push(i,i+1,i+2)};
  for(let f=0;f<5;f++){const a=f*2.4,x=Math.cos(a)*.09*f**.6*1.4,z=Math.sin(a)*.09*f**.6*1.4,h=.28+f*.05,r=.085;tri([x-.012,0,z],[x+.012,0,z],[x,h,z],[0,1,0],G.map(v=>v*.8),.7);tri([x,.05,z],[x+Math.cos(a)*.13,.16,z+Math.sin(a)*.13],[x+Math.cos(a+.5)*.07,.17,z+Math.sin(a+.5)*.07],[0,1,0],G,.7);
    for(let k=0;k<7;k++){const t=k*.8976+f,u=t+.36,v=t-.36;tri([x,h-.012,z],[x+Math.cos(v)*r*.8,h+.03,z+Math.sin(v)*r*.8],[x+Math.cos(t)*r*1.25,h+.022,z+Math.sin(t)*r*1.25],[0,1,0],P,.7);tri([x,h-.012,z],[x+Math.cos(t)*r*1.25,h+.022,z+Math.sin(t)*r*1.25],[x+Math.cos(u)*r*.8,h+.03,z+Math.sin(u)*r*.8],[0,1,0],P.map(q=>q*.86),.7)}
    for(let k=0;k<5;k++){const t=k*1.2566;tri([x,h+.045,z],[x+Math.cos(t)*.028,h+.018,z+Math.sin(t)*.028],[x+Math.cos(t+1.2566)*.028,h+.018,z+Math.sin(t+1.2566)*.028],[0,1,0],H,.7)}}return{blade:s}};
M.flower_pink=flower('#ff6f96','#ffe27a');M.flower_marigold=flower('#ff9f1f','#b8480c');M.flower_white=flower('#fff6ea','#ffc53d');M.flower_violet=flower('#b779ea','#ffe27a');
M.vine=()=>{const s=surf(),c=['#7fa648','#668f3a','#94b657'];for(let i=0;i<7;i++){const a=i*2.4,x=Math.cos(a)*1.25,z=Math.sin(a)*1.25,h=1.1+(i%4)*.5;for(let k=0;k<7;k++){const y=3.8-h*k/6;card(s,[x+Math.sin(k+i)*.05,y,z+Math.cos(k*1.3)*.05],[Math.cos(a+k),.2,Math.sin(a+k)],.13,hex(c[(i+k)%3]),1-.05*k,.3+.12*k,[Math.cos(a)*.6,.7,Math.sin(a)*.6])}}return{leaf:s}};
const stone=(n,f,o)=>()=>({rock:{p:f(),...o}});
M.cliff=stone(0,()=>{const p=[];for(let i=0;i<30;i++)p.push({...E(rnd(-1.6,1.6),i*.38-.6,rnd(-1.4,1.4),rnd(.9,1.8),rnd(.6,1.4),rnd(.9,1.8),['#a99a83','#b8a88f','#95866f'][i%3]),k:.16});return p},{step:.12,tri:5200,soft:.2,ao:1.6,bump:[.42,1.1]});
M.rock=stone(0,()=>{const p=[];for(let i=0;i<7;i++)p.push({...E(rnd(-.5,.5),rnd(0,.3),rnd(-.4,.4),rnd(.3,.58),rnd(.22,.45),rnd(.3,.58),i%2?'#b3a68f':'#9c8f79'),k:.05});return p},{step:.034,tri:900,soft:.07,ao:.4,bump:[.13,3]});
M.boulder=stone(0,()=>{const p=[E(0,0,0,.82,.8,.84,'#a89a82')];for(let i=0;i<9;i++){const t=i*2.4,u=rnd(-.8,.8),q=Math.sqrt(1-u*u);p.push({...E(Math.cos(t)*q*.5,u*.5,Math.sin(t)*q*.5,.5,.5,.5,'#9a8c75'),k:.04})}return p},{step:.045,tri:1500,soft:.05,ao:.5,bump:[.16,2.6]});
M.kerb=stone(0,()=>[{...C([0,-.05,-.78],[0,-.05,.78],.2,.21,'#b0a188'),k:.05},E(.03,.02,-.3,.2,.2,.45,'#a5967d'),E(-.03,.02,.4,.21,.19,.4,'#b8a98f')],{step:.035,tri:260,soft:.06,ao:.25,bump:[.06,4]});
M.stalagmite=stone(0,()=>[C([0,-.2,0],[.05,2.6,.05],.5,.06,'#8fa3ab'),C([.5,-.2,.2],[.55,1.4,.2],.3,.05,'#8296a0'),C([-.4,-.2,-.25],[-.42,1.0,-.2],.26,.05,'#9ab0b8')],{step:.05,tri:800,soft:.18,ao:.5,bump:[.12,3]});
module.exports=M;
