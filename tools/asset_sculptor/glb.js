// Writes one GLB file. Each surface has its own named material, so Godot can assign shaders by surface.
// TEXCOORD_0 and TEXCOORD_1 hold custom data (see sculpt.js), not only texture coordinates.
const fs=require('fs');
module.exports=function writeGlb(file,name,surfaces){
  const views=[],accessors=[],chunks=[];let size=0;
  const add=(arr,type,comp,target,minmax)=>{const b=Buffer.from(arr.buffer,arr.byteOffset,arr.byteLength),pad=(4-b.length%4)%4;views.push({buffer:0,byteOffset:size,byteLength:b.length,target});chunks.push(b,Buffer.alloc(pad));size+=b.length+pad;
    const n={SCALAR:1,VEC2:2,VEC3:3,VEC4:4}[type],a={bufferView:views.length-1,componentType:comp,count:arr.length/n,type};if(minmax){a.min=[1/0,1/0,1/0];a.max=[-1/0,-1/0,-1/0];for(let i=0;i<arr.length;i++){a.min[i%3]=Math.min(a.min[i%3],arr[i]);a.max[i%3]=Math.max(a.max[i%3],arr[i])}}accessors.push(a);return accessors.length-1};
  const primitives=surfaces.map((s,i)=>({material:i,attributes:{POSITION:add(new Float32Array(s.P),'VEC3',5126,34962,true),NORMAL:add(new Float32Array(s.N),'VEC3',5126,34962),COLOR_0:add(new Float32Array(s.K),s.K.length/s.P.length>1.1?'VEC4':'VEC3',5126,34962),TEXCOORD_0:add(new Float32Array(s.U),'VEC2',5126,34962),TEXCOORD_1:add(new Float32Array(s.V),'VEC2',5126,34962)},indices:add(new Uint32Array(s.I),'SCALAR',5125,34963)}));
  const json={asset:{version:'2.0',generator:'vanara asset sculptor'},scene:0,scenes:[{nodes:[0]}],nodes:[{mesh:0,name}],meshes:[{name,primitives}],materials:surfaces.map(s=>({name:s.material,doubleSided:true})),accessors,bufferViews:views,buffers:[{byteLength:size}]};
  let j=Buffer.from(JSON.stringify(json));j=Buffer.concat([j,Buffer.alloc((4-j.length%4)%4,32)]);const bin=Buffer.concat(chunks),h=Buffer.alloc(12),a=Buffer.alloc(8),b=Buffer.alloc(8);
  h.writeUInt32LE(0x46546C67,0);h.writeUInt32LE(2,4);h.writeUInt32LE(28+j.length+bin.length,8);a.writeUInt32LE(j.length,0);a.writeUInt32LE(0x4E4F534A,4);b.writeUInt32LE(bin.length,0);b.writeUInt32LE(0x004E4942,4);
  fs.writeFileSync(file,Buffer.concat([h,a,j,b,bin]));
};
