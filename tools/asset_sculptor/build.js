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
(async()=>{
  const {MeshoptSimplifier:MS}=await import('meshoptimizer/meshopt_simplifier.module.js').catch(()=>import('./node_modules/meshoptimizer/meshopt_simplifier.module.js'));await MS.ready;MS.useExperimentalFeatures=true;let total=0;
  const save=(dir,name,surfaces)=>{fs.mkdirSync(path.join(out,dir),{recursive:true});writeGlb(path.join(out,dir,name+'.glb'),name,surfaces);const t=surfaces.reduce((a,s)=>a+s.I.length/3,0);total+=t;console.log(dir+'/'+name,t)};
  const want=n=>!only.length||only.includes(n);
  for(const [name,make] of Object.entries(require('./nature')))if(want(name)){const parts=make(),list=[];for(const [mat,m] of Object.entries(parts))list.push(m.p?surface(simplify(MS,S.sculpt(m.p,m.step,m.soft||.04,m),m.tri),mat):{...m,material:mat});save('nature',name,list)}
  for(const [name,make] of Object.entries(require('./props')))if(want(name))save('props',name,Object.entries(make()).map(([mat,s])=>({...s,material:mat})));
  console.log('triangles in total',total);
})();
