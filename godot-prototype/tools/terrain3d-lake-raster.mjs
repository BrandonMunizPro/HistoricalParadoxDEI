// Exact even-odd source coverage plus bounded point/segment bank distances.
// Only the authored 150 m transition needs a distance; deep water is flat bed.
export function rasterLake(lake,width,height,start,spacing,limit=150){
 const mask=new Uint8Array(width*height),distances=new Map();
 for(let y=0;y<height;y++){
  const z=start[1]+y*spacing,xs=[];
  for(const ring of lake.ringsMetres)for(let i=0,j=ring.length-1;i<ring.length;j=i++){const a=ring[j],b=ring[i];if((a[1]>z)!==(b[1]>z))xs.push(a[0]+(z-a[1])*(b[0]-a[0])/(b[1]-a[1]));}
  xs.sort((a,b)=>a-b);if(xs.length%2)throw Error('Original lake row has an open boundary');
  for(let i=0;i<xs.length;i+=2){const a=Math.max(0,Math.ceil((xs[i]-start[0])/spacing)),b=Math.min(width,Math.ceil((xs[i+1]-start[0])/spacing));if(b>a)mask.fill(255,y*width+a,y*width+b);}
 }
 for(const ring of lake.ringsMetres)for(let i=0,j=ring.length-1;i<ring.length;j=i++){
  const a=ring[j],b=ring[i],dx=b[0]-a[0],dz=b[1]-a[1],den=dx*dx+dz*dz;
  const x0=Math.max(0,Math.ceil((Math.min(a[0],b[0])-limit-start[0])/spacing)),x1=Math.min(width-1,Math.floor((Math.max(a[0],b[0])+limit-start[0])/spacing)),y0=Math.max(0,Math.ceil((Math.min(a[1],b[1])-limit-start[1])/spacing)),y1=Math.min(height-1,Math.floor((Math.max(a[1],b[1])+limit-start[1])/spacing));
  for(let y=y0;y<=y1;y++)for(let x=x0;x<=x1;x++){const px=start[0]+x*spacing,pz=start[1]+y*spacing,t=Math.max(0,Math.min(1,((px-a[0])*dx+(pz-a[1])*dz)/(den||1))),d=Math.hypot(px-a[0]-t*dx,pz-a[1]-t*dz),k=y*width+x;if(d<limit&&d<(distances.get(k)??limit))distances.set(k,d);}
 }
 return {mask,distances};
}
