// Sculpts every model and writes it to assets/models. Pass names to rebuild only those: node build.js captain temple
const path=require('path'),fs=require('fs'),S=require('./sculpt'),writeGlb=require('./glb');
const out=path.join(__dirname,'../../assets/models'),only=process.argv.slice(2);
// Weights that say what the simplifier must keep: normals, colour, limb and surface data.
const KEEP=[.25,.25,.25,.6,.6,.6,.5,.5,.5,.5];
function simplify(MS,g,want){
  const n=g.P.length/3,at=new Float32Array(n*10);for(let i=0;i<n;i++){for(let k=0;k<3;k++){at[i*10+k]=g.N[i*3+k];at[i*10+3+k]=g.K[i*3+k]}for(let k=0;k<4;k++)at[i*10+6+k]=g.L[i*4+k]}
  const [idx]=MS.simplifyWithAttributes(new Uint32Array(g.I),new Float32Array(g.P),3,at,10,KEEP,null,Math.min(g.I.length,Math.round(want)*3),1);
  const map=new Map(),r={P:[],N:[],K:[],L:[],I:[]};for(const i of idx){if(!map.has(i)){map.set(i,map.size);r.P.push(...g.P.slice(i*3,i*3+3));r.N.push(...g.N.slice(i*3,i*3+3));r.K.push(...g.K.slice(i*3,i*3+3));r.L.push(...g.L.slice(i*4,i*4+4))}r.I.push(map.get(i))}return r}
const surface=(g,material)=>{const n=g.P.length/3,U=[],V=[];for(let i=0;i<n;i++){U.push(g.L[i*4],g.L[i*4+1]);V.push(g.L[i*4+2],g.L[i*4+3])}return{...g,U,V,material}};
// Heroes seen up close get real fur: their hairy triangles become a surface of their own, drawn again in thin layers.
const FURRY=new Set(['captain','hanuman_standing','hanuman_flying']);
function splitFur(s){const fur=[],body=[];for(let i=0;i<s.I.length;i+=3){const t=[s.I[i],s.I[i+1],s.I[i+2]];(t.some(v=>s.V[v*2+1]>.3)?fur:body).push(...t)}
  return[['character',body],['fur',fur]].map(([material,list])=>{const at=new Map(),r={P:[],N:[],K:[],U:[],V:[],I:[],material};for(const v of list){if(!at.has(v)){at.set(v,at.size);for(const [k,n] of [['P',3],['N',3],['K',3],['U',2],['V',2]])r[k].push(...s[k].slice(v*n,v*n+n))}r.I.push(at.get(v))}return r})}
(async()=>{
  const {MeshoptSimplifier:MS}=await import('meshoptimizer/meshopt_simplifier.module.js').catch(()=>import('./node_modules/meshoptimizer/meshopt_simplifier.module.js'));await MS.ready;MS.useExperimentalFeatures=true;let total=0;
  const save=(dir,name,surfaces)=>{fs.mkdirSync(path.join(out,dir),{recursive:true});writeGlb(path.join(out,dir,name+'.glb'),name,surfaces);const t=surfaces.reduce((a,s)=>a+s.I.length/3,0);total+=t;console.log(dir+'/'+name,t)};
  const want=n=>!only.length||only.includes(n);
  for(const [name,make] of Object.entries({...require('./characters').models,...require('./champions')}))if(want(name)){const m=make(),body=simplify(MS,S.sculpt(m.p,m.step,m.soft||.04,m),m.tri),hard=S.parts(m.h);const s=surface(S.join(body,hard),'character');save('characters',name,FURRY.has(name)?splitFur(s):[s])}
  for(const [name,make] of Object.entries(require('./nature')))if(want(name)){const parts=make(),list=[];for(const [mat,m] of Object.entries(parts))list.push(m.p?surface(simplify(MS,S.sculpt(m.p,m.step,m.soft||.04,m),m.tri),mat):{...m,material:mat});save('nature',name,list)}
  for(const [name,make] of Object.entries(require('./props')))if(want(name))save('props',name,Object.entries(make()).map(([mat,s])=>({...s,material:mat})));
  console.log('triangles in total',total);
})();
