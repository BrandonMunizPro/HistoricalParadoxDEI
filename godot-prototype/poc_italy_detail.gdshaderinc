uniform bool poc_italy_detail_active=false;
uniform sampler2D poc_italy_height_map:filter_nearest,repeat_disable;
uniform vec4 poc_italy_height_rect=vec4(0.);
uniform vec2 poc_italy_grid_shift=vec2(0.);
float poc_italy_height(vec2 point){
 vec2 q=clamp((point-poc_italy_height_rect.xy)/8.,vec2(0.),vec2(2046.999));
 ivec2 p=ivec2(floor(q));vec2 f=fract(q);
 float a=texelFetch(poc_italy_height_map,p,0).r;
 float b=texelFetch(poc_italy_height_map,p+ivec2(1,0),0).r;
 float c=texelFetch(poc_italy_height_map,p+ivec2(0,1),0).r;
 float d=texelFetch(poc_italy_height_map,p+ivec2(1,1),0).r;
 return mix(mix(a,b,f.x),mix(c,d,f.x),f.y);
}
vec3 poc_italy_normal(vec2 point){
 float h=poc_italy_height(point);
 return normalize(vec3(h-poc_italy_height(point+vec2(8.,0.)),8.,h-poc_italy_height(point+vec2(0.,8.))));
}
