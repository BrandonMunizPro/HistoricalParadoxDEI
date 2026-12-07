// Demo cliff packed PBR response on existing source-classified rocky shore faces.
// The original beach mesh and all source heights remain unchanged.
if(reference_water_active){
 float rock_weight=clamp(style.y*(1.-style.x),0.,1.);
 if(rock_weight>.001){
  vec3 n=normalize(beach_normal),w=pow(abs(n),vec3(4.));w/=max(dot(w,vec3(1.)),.001);
  vec3 p=point*1000./24.;
  vec3 mineral=texture(italy_cliff_color,p.zy).rgb*w.x+texture(italy_cliff_color,p.xz).rgb*w.y+texture(italy_cliff_color,p.xy).rgb*w.z;
  vec4 nx=texture(italy_cliff_normal_roughness,p.zy),ny=texture(italy_cliff_normal_roughness,p.xz),nz=texture(italy_cliff_normal_roughness,p.xy);
  vec3 x=nx.rgb*2.-1.,y=ny.rgb*2.-1.,z=nz.rgb*2.-1.;
  vec3 detail=normalize(vec3(x.z*sign(n.x),x.y,x.x)*w.x+vec3(y.x,y.z*sign(n.y),y.y)*w.y+vec3(z.x,z.y,z.z*sign(n.z))*w.z);
  vec3 normal_world=normalize(mix(n,detail,.55));
  float wet_face=1.-smoothstep(0.,3.,shore*1000.);
  ALBEDO=mix(ALBEDO,mineral*mix(.80,.42,wet_face),rock_weight);
  ROUGHNESS=mix(ROUGHNESS,clamp(dot(vec3(nx.a,ny.a,nz.a),w),.38,.95),rock_weight);
  NORMAL=normalize(mix(NORMAL,mat3(VIEW_MATRIX)*normal_world,rock_weight));
 }
}
