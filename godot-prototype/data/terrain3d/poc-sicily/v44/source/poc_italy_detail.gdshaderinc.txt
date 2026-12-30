uniform bool poc_italy_detail_active=false;
uniform sampler2D poc_italy_height_map:filter_nearest,repeat_disable;
uniform vec4 poc_italy_height_rect=vec4(0.);
uniform vec2 poc_italy_grid_shift=vec2(0.);
uniform bool poc_italy_frontier_active=false;
uniform sampler2D poc_italy_frontier_heights:filter_nearest,repeat_disable;
uniform sampler2D poc_italy_frontier_land:filter_nearest,repeat_disable;
uniform vec4 poc_italy_frontier_geo=vec4(12.,41.,13.,42.);
uniform vec4 poc_italy_frontier_rect=vec4(0.);
uniform vec2 poc_italy_frontier_origin=vec2(0.);
uniform float poc_italy_frontier_band=512.;
// Small-angle series avoids absolute asin precision loss at Italian latitudes.
float poc_italy_precise_atan2(float y,float x){
 if(x>0.&&abs(y)<=.25*x){
  float t=y/x,q=t*t;
  return t*(1.+q*(-1./3.+q*(1./5.+q*(-1./7.+q*(1./9.+q*(-1./11.))))));
 }
 float a=atan(y,x);return a+(y*cos(a)-x*sin(a))/(x*cos(a)+y*sin(a));
}
vec2 poc_italy_frontier_geographic(vec2 point){
 vec2 p=point*.001+poc_italy_frontier_origin;
 float north=-p.y,r=max(length(p),.000001),c=r/6371.0088,a=radians(41.5);
 float sc=sin(c),cc=cos(c),sa=sin(a),ca=cos(a),n=north/r*sc;
 float x=ca*cc-sa*n,z=p.x/r*sc,h=sqrt(x*x+z*z);
 // h-x=z*z/(h+x), written without subtracting near-equal quantities.
 // This gives the latitude increment about 41.5 degrees directly.
 float d=z*z/max(h+x,.000001);
 float delta=poc_italy_precise_atan2(n-sa*d,cc+ca*d);
 return vec2(13.5+degrees(poc_italy_precise_atan2(z,x)),41.5+degrees(delta));
}
float poc_italy_original_height(vec2 geo){
 vec2 q=clamp(vec2((geo.x-poc_italy_frontier_geo.x)/(poc_italy_frontier_geo.z-poc_italy_frontier_geo.x),(poc_italy_frontier_geo.w-geo.y)/(poc_italy_frontier_geo.w-poc_italy_frontier_geo.y))*128.,vec2(0.),vec2(127.99999));
 ivec2 p=ivec2(floor(q));vec2 f=fract(q);
 float a=texelFetch(poc_italy_frontier_heights,p,0).r,b=texelFetch(poc_italy_frontier_heights,p+ivec2(1,0),0).r;
 float c=texelFetch(poc_italy_frontier_heights,p+ivec2(0,1),0).r,d=texelFetch(poc_italy_frontier_heights,p+ivec2(1,1),0).r;
 return f.x+f.y<1.?a+(b-a)*f.x+(c-a)*f.y:d+(c-d)*(1.-f.x)+(b-d)*(1.-f.y);
}
float poc_italy_raw_height(vec2 point){
 vec2 q=clamp((point-poc_italy_height_rect.xy)/8.,vec2(0.),vec2(2046.999));
 ivec2 p=ivec2(floor(q));vec2 f=fract(q);
 float a=texelFetch(poc_italy_height_map,p,0).r;
 float b=texelFetch(poc_italy_height_map,p+ivec2(1,0),0).r;
 float c=texelFetch(poc_italy_height_map,p+ivec2(0,1),0).r;
 float d=texelFetch(poc_italy_height_map,p+ivec2(1,1),0).r;
 return mix(mix(a,b,f.x),mix(c,d,f.x),f.y);
}
float poc_italy_height(vec2 point){
 float h=poc_italy_raw_height(point);
 if(!poc_italy_frontier_active)return h;
 vec2 edge=min(point-poc_italy_frontier_rect.xy,poc_italy_frontier_rect.xy+poc_italy_frontier_rect.zw-point);
 float distance_to_edge=min(edge.x,edge.y);
 if(distance_to_edge>=poc_italy_frontier_band)return h;
 vec2 geo=poc_italy_frontier_geographic(point);
 vec2 land_uv=(vec2((geo.x-6.)*512.,(49.-geo.y)*512.)+.5)/7169.;
 bool land=texture(poc_italy_frontier_land,land_uv).r>.5;
 float target=land?poc_italy_original_height(geo):min(h,-.1);
 return mix(target,h,smoothstep(0.,poc_italy_frontier_band,distance_to_edge));
}
vec3 poc_italy_normal(vec2 point){
 float h=poc_italy_height(point);
 return normalize(vec3(h-poc_italy_height(point+vec2(8.,0.)),8.,h-poc_italy_height(point+vec2(0.,8.))));
}
