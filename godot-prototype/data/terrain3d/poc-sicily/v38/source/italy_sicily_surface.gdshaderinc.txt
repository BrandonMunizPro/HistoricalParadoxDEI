// Demo's existing CC0 packed textures on the original campaign ground.
// No vertex displacement, land-mask edit, height/query change or new coastline.
uniform bool italy_surface_enabled=false;
uniform vec4 italy_surface_rects[2];
uniform vec4 italy_surface_corridors[4];
uniform float italy_surface_widths[4];
uniform sampler2D italy_grass_color:source_color,filter_linear_mipmap_anisotropic,repeat_enable;
uniform sampler2D italy_grass_normal_roughness:filter_linear_mipmap_anisotropic,repeat_enable;
uniform sampler2D italy_soil_color:source_color,filter_linear_mipmap_anisotropic,repeat_enable;
uniform sampler2D italy_soil_normal_roughness:filter_linear_mipmap_anisotropic,repeat_enable;
uniform sampler2D italy_cliff_color:source_color,filter_linear_mipmap_anisotropic,repeat_enable;
uniform sampler2D italy_cliff_normal_roughness:filter_linear_mipmap_anisotropic,repeat_enable;
uniform sampler2D italy_meso:source_color,filter_linear_mipmap_anisotropic,repeat_enable;
float italy_surface_scope(vec2 geo){
 if(!italy_surface_enabled)return 0.;
 float weight=0.;
 for(int i=0;i<2;i++){
  vec4 r=italy_surface_rects[i];vec2 edge=min(geo-r.xy,r.zw-geo);
  weight=max(weight,smoothstep(-.2,.2,min(edge.x,edge.y)));
 }
 for(int i=0;i<4;i++){
  vec4 c=italy_surface_corridors[i];vec2 a=c.xy*vec2(.75,1.),b=c.zw*vec2(.75,1.),p=geo*vec2(.75,1.);
  vec2 d=b-a;float t=clamp(dot(p-a,d)/dot(d,d),0.,1.);
  weight=max(weight,1.-smoothstep(italy_surface_widths[i]-.15,italy_surface_widths[i]+.15,length(p-a-d*t)));
 }
 return weight;
}
float italy_surface_weight(vec2 geo,float camera_km){
 // Metre-scale PBR replaces close ground. Retain the original regional habitat
 // and relief treatment when these photographs would collapse to flat colour.
 return italy_surface_scope(geo)*(1.-smoothstep(8.,35.,camera_km));
}
void italy_reference_surface(vec3 p,vec3 n,vec4 ecology,float forest,float volcanic,float snow,float shore,
 out vec3 color,out vec3 surface_normal,out float roughness){
 vec3 m=p*1000.;vec2 uv=m.xz/2.;
 // Two fixed world-space orientations reduce repetition without procedural grain.
 mat2 rotation=mat2(vec2(.8,.6),vec2(-.6,.8));
 vec2 rotated=rotation*uv*.73+vec2(.31,.77);
 vec4 grass=mix(texture(italy_grass_color,uv),texture(italy_grass_color,rotated),.45);
 vec4 soil=texture(italy_soil_color,m.xz/5.);
 vec3 w=pow(abs(n),vec3(4.));w/=max(dot(w,vec3(1.)),.001);
 vec4 cliff=texture(italy_cliff_color,m.zy/24.)*w.x+texture(italy_cliff_color,m.xz/24.)*w.y+texture(italy_cliff_color,m.xy/24.)*w.z;
 float slope=1.-clamp(n.y,0.,1.);
 float rock=max(smoothstep(.07,.38,slope),volcanic);
 float dry=smoothstep(.35,.8,ecology.b);
 float soil_weight=clamp(dry*.65+shore*.8,0.,1.);
 // Geographic ecology supplies broad variation. No enlarged grass photograph,
 // artificial canopy bumps, albedo-derived normals or high-frequency mosaic.
 vec3 grass_tint=mix(vec3(.48,.63,.44),vec3(.79,.72,.49),dry);
 color=mix(grass.rgb*grass_tint,soil.rgb*vec3(.85,.80,.70),soil_weight);
 vec3 meso=mix(texture(italy_meso,m.xz/90.).rgb,texture(italy_meso,rotation*m.xz/137.+vec2(.31,.77)).rgb,.5);
 color*=mix(vec3(1.),clamp(meso/vec3(.12,.15,.075),vec3(.55),vec3(1.4)),.62);
 // Use the same geographic cover at the coast join and on its parent mesh.
 float woodland=smoothstep(.25,.70,ecology.g);
 color*=mix(vec3(1.),vec3(.52,.64,.46),woodland*.7);
 color=mix(color,cliff.rgb*mix(vec3(.78,.77,.72),vec3(.24,.25,.26),volcanic),rock);
 color=mix(color,vec3(.67,.70,.70),snow*.92);
 vec4 gn=texture(italy_grass_normal_roughness,uv);
 vec4 rn=texture(italy_grass_normal_roughness,rotated);
 vec2 gxy=gn.rg*2.-1.;vec2 rxy=transpose(rotation)*(rn.rg*2.-1.);
 vec4 sn=texture(italy_soil_normal_roughness,m.xz/5.);
 vec4 cn=texture(italy_cliff_normal_roughness,m.xz/24.);
 vec2 detail=mix(mix(gxy,rxy,.45),sn.rg*2.-1.,soil_weight);
 detail=mix(detail,cn.rg*2.-1.,rock);
 vec3 tangent=normalize(vec3(max(.001,n.y),-n.x,0.));vec3 binormal=normalize(cross(n,tangent));
 float filtered=1.-smoothstep(.15,1.5,length(fwidth(uv)));
 surface_normal=normalize(n+(tangent*detail.x-binormal*detail.y)*filtered*.45);
 roughness=mix(mix(mix(gn.a,rn.a,.45),sn.a,soil_weight),cn.a,rock);
 roughness=clamp(roughness,.55,.96);
}
