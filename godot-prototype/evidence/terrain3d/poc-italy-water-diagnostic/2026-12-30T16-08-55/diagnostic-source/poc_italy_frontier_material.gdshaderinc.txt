uniform bool poc_italy_material_active=false;
uniform float poc_italy_material_camera_km=1000.;
uniform sampler2D poc_italy_original_normals:filter_nearest,repeat_disable;
vec3 poc_italy_original_normal(vec2 geo){
 vec2 q=clamp(vec2((geo.x-poc_italy_frontier_geo.x)/(poc_italy_frontier_geo.z-poc_italy_frontier_geo.x),(poc_italy_frontier_geo.w-geo.y)/(poc_italy_frontier_geo.w-poc_italy_frontier_geo.y))*128.,vec2(0.),vec2(127.99999));
 ivec2 p=ivec2(floor(q));vec2 f=fract(q);
 vec3 a=texelFetch(poc_italy_original_normals,p,0).rgb,b=texelFetch(poc_italy_original_normals,p+ivec2(1,0),0).rgb;
 vec3 c=texelFetch(poc_italy_original_normals,p+ivec2(0,1),0).rgb,d=texelFetch(poc_italy_original_normals,p+ivec2(1,1),0).rgb;
 return normalize(f.x+f.y<1.?a+(b-a)*f.x+(c-a)*f.y:d+(c-d)*(1.-f.x)+(b-d)*(1.-f.y));
}
