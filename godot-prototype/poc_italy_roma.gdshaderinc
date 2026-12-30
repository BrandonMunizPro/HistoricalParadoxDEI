// Same immutable original Roma vertex/morph field used by shared CPU queries.
uniform bool poc_roma_active=false;
uniform vec4 poc_roma_detail_rect=vec4(0.);
uniform vec4 poc_roma_geo=vec4(0.);
uniform vec4 poc_roma_geo_offset=vec4(0.);
uniform sampler2D poc_roma_heights:filter_nearest,repeat_disable;
uniform sampler2D poc_roma_normals:filter_nearest,repeat_disable;
bool poc_roma_contains(vec2 point){return poc_roma_active&&all(greaterThanEqual(point,poc_roma_detail_rect.xy))&&all(lessThan(point,poc_roma_detail_rect.xy+poc_roma_detail_rect.zw));}
vec2 poc_roma_sample_position(vec2 offset){return clamp(vec2((offset.x-poc_roma_geo_offset.x)/(poc_roma_geo_offset.z-poc_roma_geo_offset.x),(poc_roma_geo_offset.w-offset.y)/(poc_roma_geo_offset.w-poc_roma_geo_offset.y))*128.,vec2(0.),vec2(127.99999));}
bool poc_roma_local_geo(vec2 offset){return all(greaterThanEqual(offset,poc_roma_geo_offset.xy))&&all(lessThanEqual(offset,poc_roma_geo_offset.zw));}
float poc_roma_height(vec2 point){
 vec2 offset=poc_italy_frontier_offset(point);
 if(!poc_roma_local_geo(offset))return poc_italy_original_height_offset(offset);
 vec2 q=poc_roma_sample_position(offset);ivec2 p=ivec2(floor(q));vec2 f=fract(q);
 float a=texelFetch(poc_roma_heights,p,0).r,b=texelFetch(poc_roma_heights,p+ivec2(1,0),0).r,c=texelFetch(poc_roma_heights,p+ivec2(0,1),0).r,d=texelFetch(poc_roma_heights,p+ivec2(1,1),0).r;
 return f.x+f.y<1.?a+(b-a)*f.x+(c-a)*f.y:d+(c-d)*(1.-f.x)+(b-d)*(1.-f.y);
}
vec3 poc_roma_original_normal(vec2 offset,vec3 parent_normal){
 if(!poc_roma_local_geo(offset))return parent_normal;
 vec2 q=poc_roma_sample_position(offset);ivec2 p=ivec2(floor(q));vec2 f=fract(q);
 vec3 a=texelFetch(poc_roma_normals,p,0).rgb,b=texelFetch(poc_roma_normals,p+ivec2(1,0),0).rgb,c=texelFetch(poc_roma_normals,p+ivec2(0,1),0).rgb,d=texelFetch(poc_roma_normals,p+ivec2(1,1),0).rgb;
 return normalize(f.x+f.y<1.?a+(b-a)*f.x+(c-a)*f.y:d+(c-d)*(1.-f.x)+(b-d)*(1.-f.y));
}
