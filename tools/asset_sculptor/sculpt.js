// Turns lists of soft shapes (ellipsoids and tapered capsules) into smooth meshes,
// and lists of hard parts (gold, eyes, weapons) into triangles.
//
// Every vertex carries: P position, N normal, K colour with baked shading,
// L = [leg, arm, tail(+)/wing(-), surface]. Surface: 1 fur, 0 skin, -0.5 cloth, -1 metal.
const THREE=require('three');
const clamp=(v,a,b)=>Math.max(a,Math.min(b,v)),none=[0,0,0],METAL=-1;
let seed=7;const rnd=(a,b)=>{seed=(seed*16807)%2147483647;return a+(b-a)*seed/2147483647};
const E=(x,y,z,rx,ry,rz,c,f=0,l=none)=>({x,y,z,rx,ry,rz,c,f,l,R:Math.max(rx,ry,rz)});
const C=(a,b,ra,rb,c,f=0,l=none)=>({C:1,ax:a[0],ay:a[1],az:a[2],bx:b[0],by:b[1],bz:b[2],ra,rb,c,f,l,x:(a[0]+b[0])/2,y:(a[1]+b[1])/2,z:(a[2]+b[2])/2,R:Math.hypot(b[0]-a[0],b[1]-a[1],b[2]-a[2])/2+Math.max(ra,rb)});
const pair=p=>[1,-1].map(s=>({...p,x:p.x*s,...(p.C?{ax:p.ax*s,bx:p.bx*s}:{}),l:[p.l[0]*s,p.l[1]*s,p.l[2]]}));
const chain=(pts,ra,rb,c,f,l)=>pts.slice(1).map((b,i)=>{const n=pts.length-1,r=k=>ra+(rb-ra)*k/n;return C(pts[i],b,r(i),r(i+1),c,f,l)});
const curve=(pts,n)=>new THREE.CatmullRomCurve3(pts.map(p=>new THREE.Vector3(...p))).getPoints(n).map(v=>[v.x,v.y,v.z]);
function dist(p,x,y,z){
  if(p.C){const bx=p.bx-p.ax,by=p.by-p.ay,bz=p.bz-p.az,qx=x-p.ax,qy=y-p.ay,qz=z-p.az,h=clamp((qx*bx+qy*by+qz*bz)/(bx*bx+by*by+bz*bz+1e-9),0,1);return Math.hypot(qx-bx*h,qy-by*h,qz-bz*h)-p.ra-(p.rb-p.ra)*h}
  const a=(x-p.x)/p.rx,b=(y-p.y)/p.ry,c=(z-p.z)/p.rz,k=Math.sqrt(a*a+b*b+c*c);if(k<1e-4)return -Math.min(p.rx,p.ry,p.rz);
  return k*(k-1)/Math.sqrt(a*a/p.rx/p.rx+b*b/p.ry/p.ry+c*c/p.rz/p.rz);
}
const hs=(i,j,k)=>{let n=Math.imul(i,374761393)^Math.imul(j,668265263)^Math.imul(k,1274126177);n=Math.imul(n^(n>>>13),1274126177);return((n^(n>>>16))>>>0)/4294967295};
function noise(x,y,z){const i=Math.floor(x),j=Math.floor(y),k=Math.floor(z);let a=x-i,b=y-j,c=z-k;a=a*a*(3-2*a);b=b*b*(3-2*b);c=c*c*(3-2*c);const L=(u,v,t)=>u+(v-u)*t;
  return L(L(L(hs(i,j,k),hs(i+1,j,k),a),L(hs(i,j+1,k),hs(i+1,j+1,k),a),b),L(L(hs(i,j,k+1),hs(i+1,j,k+1),a),L(hs(i,j+1,k+1),hs(i+1,j+1,k+1),a),b),c)}
function sculpt(prims,step,soft,o={}){
  const base=(x,y,z)=>{let d=9e3;for(const p of prims){const far=Math.sqrt((x-p.x)**2+(y-p.y)**2+(z-p.z)**2)-p.R;if(far>d+soft)continue;const e=dist(p,x,y,z),s=p.k||soft,h=Math.max(s-Math.abs(d-e),0)/s;d=Math.min(d,e)-h*h*s*.25}return d};
  const f=o.bump?(x,y,z)=>{const d=base(x,y,z);return Math.abs(d)<o.bump[0]*3?d-o.bump[0]*((noise(x*o.bump[1],y*o.bump[1],z*o.bump[1])-.5)*1.3+(noise(x*o.bump[1]*2.3,y*o.bump[1]*2.3,z*o.bump[1]*2.3)-.5)*.7):d}:base;
  const lo=[9e3,9e3,9e3],hi=[-9e3,-9e3,-9e3],pad=step*3+(o.bump?o.bump[0]:0);for(const p of prims)['x','y','z'].forEach((k,i)=>{lo[i]=Math.min(lo[i],p[k]-p.R-pad);hi[i]=Math.max(hi[i],p[k]+p.R+pad)});
  const [nx,ny,nz]=[0,1,2].map(i=>Math.ceil((hi[i]-lo[i])/step)+1),V=new Float32Array(nx*ny*nz),id=(i,j,k)=>i+nx*(j+ny*k);
  for(let k=0;k<nz;k+=4)for(let j=0;j<ny;j+=4)for(let i=0;i<nx;i+=4){const mid=base(lo[0]+(i+1.5)*step,lo[1]+(j+1.5)*step,lo[2]+(k+1.5)*step),skip=Math.abs(mid)>step*7+(o.bump?o.bump[0]*2:0);
    for(let c=k;c<Math.min(k+4,nz);c++)for(let b=j;b<Math.min(j+4,ny);b++)for(let a=i;a<Math.min(i+4,nx);a++)V[id(a,b,c)]=skip?mid:f(lo[0]+a*step,lo[1]+b*step,lo[2]+c*step)}
  const at=new Int32Array(V.length).fill(-1),P=[],N=[],K=[],L=[],I=[],col=new THREE.Color(),rgb=prims.map(p=>{col.set(p.c);return[col.r,col.g,col.b]}),e=step*.4;
  const grad=(x,y,z)=>{const a=f(x+e,y,z)-f(x-e,y,z),b=f(x,y+e,z)-f(x,y-e,z),c=f(x,y,z+e)-f(x,y,z-e),n=Math.hypot(a,b,c)||1;return[a/n,b/n,c/n]};
  const S=o.ao||.12;
  for(let k=0;k<nz-1;k++)for(let j=0;j<ny-1;j++)for(let i=0;i<nx-1;i++){
    let sx=0,sy=0,sz=0,n=0;const q0=V[id(i,j,k)]<0;if([1,2,3,4,5,6,7].every(b=>(V[id(i+(b&1),j+(b>>1&1),k+(b>>2))]<0)===q0))continue;
    const cut=(a,b,c,d,e,g)=>{const u=V[id(i+a,j+b,k+c)],v=V[id(i+d,j+e,k+g)];if((u<0)!==(v<0)){const t=u/(u-v);sx+=a+(d-a)*t;sy+=b+(e-b)*t;sz+=c+(g-c)*t;n++}};
    for(const a of[0,1])for(const b of[0,1]){cut(0,a,b,1,a,b);cut(a,0,b,a,1,b);cut(a,b,0,a,b,1)}
    let x=lo[0]+(i+sx/n)*step,y=lo[1]+(j+sy/n)*step,z=lo[2]+(k+sz/n)*step,g;
    for(let r=0;r<2;r++){g=grad(x,y,z);const d=clamp(f(x,y,z),-step*.5,step*.5);x-=g[0]*d;y-=g[1]*d;z-=g[2]*d}g=grad(x,y,z);
    const ds=prims.map(p=>dist(p,x,y,z)),m=Math.min(...ds);let W=0,c=[0,0,0],l=[0,0,0,0];
    ds.forEach((d,q)=>{const w=Math.exp((m-d)/(o.blend||step*.3));if(w<.01)return;W+=w;for(let a=0;a<3;a++){c[a]+=w*rgb[q][a];l[a]+=w*prims[q].l[a]}l[3]+=w*prims[q].f});
    let oc=0;[.12,.3,.6,1].forEach((t,q)=>oc+=Math.max(0,t*S-f(x+g[0]*t*S,y+g[1]*t*S,z+g[2]*t*S))/(t*S)*[.3,.3,.25,.15][q]);
    const ao=clamp(1-oc*(o.bump?.55:.95),.25,1);
    at[id(i,j,k)]=P.length/3;P.push(x,y,z);N.push(...g);K.push(...c.map(v=>v/W*ao));L.push(...l.map(v=>v/W));
  }
  const quad=(a,b,c,d,s)=>{if(a<0||b<0||c<0||d<0)return;s?I.push(a,b,c,a,c,d):I.push(a,c,b,a,d,c)};
  for(let k=1;k<nz-1;k++)for(let j=1;j<ny-1;j++)for(let i=1;i<nx-1;i++){const s=V[id(i,j,k)]<0;
    if(s!==V[id(i+1,j,k)]<0)quad(at[id(i,j-1,k-1)],at[id(i,j,k-1)],at[id(i,j,k)],at[id(i,j-1,k)],s);
    if(s!==V[id(i,j+1,k)]<0)quad(at[id(i-1,j,k-1)],at[id(i,j,k-1)],at[id(i,j,k)],at[id(i-1,j,k)],!s);
    if(s!==V[id(i,j,k+1)]<0)quad(at[id(i-1,j-1,k)],at[id(i,j-1,k)],at[id(i,j,k)],at[id(i-1,j,k)],s)}
  return{P,N,K,L,I};
}
/* Hard parts such as gold and eyes: [geometry, colour, x,y,z, sx,sy,sz, rx,ry,rz, metal, limb]. limb may be a function of x,y,z, for cloth that hangs loose. */
function parts(list){const r={P:[],N:[],K:[],L:[],I:[]},m=new THREE.Matrix4(),q=new THREE.Quaternion(),e=new THREE.Euler(),col=new THREE.Color();
  for(const [g0,k,x=0,y=0,z=0,sx=1,sy=sx,sz=sx,rx=0,ry=0,rz=0,metal=1,l=none] of list){const g=g0.clone();m.compose(new THREE.Vector3(x,y,z),q.setFromEuler(e.set(rx,ry,rz)),new THREE.Vector3(sx,sy,sz));g.applyMatrix4(m);col.set(k);const b=r.P.length/3,a=g.attributes;
    for(let i=0;i<a.position.count;i++){r.P.push(a.position.getX(i),a.position.getY(i),a.position.getZ(i));r.N.push(a.normal.getX(i),a.normal.getY(i),a.normal.getZ(i));r.K.push(col.r,col.g,col.b);const limb=typeof l==='function'?l(a.position.getX(i),a.position.getY(i),a.position.getZ(i)):l;r.L.push(...limb,metal===1?METAL:-metal)}
    for(let i=0;i<g.index.count;i++)r.I.push(b+g.index.getX(i))}
  return r}
const join=(a,b)=>{const n=a.P.length/3;return{P:[...a.P,...b.P],N:[...a.N,...b.N],K:[...a.K,...b.K],L:[...a.L,...b.L],I:[...a.I,...b.I.map(i=>i+n)]}};
const T=THREE,orb=new T.SphereGeometry(1,18,12),dot=new T.SphereGeometry(1,8,6),pip=new T.SphereGeometry(1,6,4),tube=new T.CylinderGeometry(1,1,1,24),cup=new T.CylinderGeometry(1,.86,1,24),spike=new T.ConeGeometry(1,1,10),bead=new T.TorusGeometry(1,.09,6,26),thin=new T.TorusGeometry(1,.12,4,10),box=new T.BoxGeometry(1,1,1),arc=new T.TorusGeometry(1,.07,6,30,Math.PI*1.5);
const GD='#f0b43a',LG='#ffe29a',RD='#a3161c',MR='#7a1420';


module.exports={THREE,T,E,C,pair,chain,curve,clamp,none,METAL,rnd,sculpt,parts,join,orb,dot,pip,tube,cup,spike,bead,thin,box,arc,GD,LG,RD,MR};
