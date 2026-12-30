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
vec2 poc_italy_frontier_offset(vec2 point){
 vec2 p=point*.001+poc_italy_frontier_origin;
 float north=-p.y,r=max(length(p),.000001),c=r/6371.0088,q=c*c;
 // Fixed projection latitude, rounded once from double-precision constants.
 // Small-angle series also avoid metre-scale native sin/cos approximation.
 const float sa=.6626200482157375,ca=.7489557207890022;
 float sc=c*(1.+q*(-1./6.+q*(1./120.+q*(-1./5040.+q/362880.))));
 float cc=1.+q*(-1./2.+q*(1./24.+q*(-1./720.+q/40320.)));
 if(c>.25){sc=sin(c);cc=cos(c);}
 float n=north/r*sc;
 float x=ca*cc-sa*n,z=p.x/r*sc,h=sqrt(x*x+z*z);
 // h-x=z*z/(h+x), written without subtracting near-equal quantities.
 // This gives the latitude increment about 41.5 degrees directly.
 float d=z*z/max(h+x,.000001);
 float delta=poc_italy_precise_atan2(n-sa*d,cc+ca*d);
 return vec2(degrees(poc_italy_precise_atan2(z,x)),degrees(delta));
}
vec2 poc_italy_frontier_geographic(vec2 point){return vec2(13.5,41.5)+poc_italy_frontier_offset(point);}
float poc_italy_original_height_offset(vec2 offset){
 vec4 bounds=poc_italy_frontier_geo-vec4(13.5,41.5,13.5,41.5);
 vec2 q=clamp(vec2((offset.x-bounds.x)/(bounds.z-bounds.x),(bounds.w-offset.y)/(bounds.w-bounds.y))*128.,vec2(0.),vec2(127.99999));
 ivec2 p=ivec2(floor(q));vec2 f=fract(q);
 float a=texelFetch(poc_italy_frontier_heights,p,0).r,b=texelFetch(poc_italy_frontier_heights,p+ivec2(1,0),0).r;
 float c=texelFetch(poc_italy_frontier_heights,p+ivec2(0,1),0).r,d=texelFetch(poc_italy_frontier_heights,p+ivec2(1,1),0).r;
 return f.x+f.y<1.?a+(b-a)*f.x+(c-a)*f.y:d+(c-d)*(1.-f.x)+(b-d)*(1.-f.y);
}
float poc_italy_original_height(vec2 geo){return poc_italy_original_height_offset(geo-vec2(13.5,41.5));}
#include "res://poc_italy_roma.gdshaderinc"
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
	if(poc_roma_contains(point))return poc_roma_height(point);
 float h=poc_italy_raw_height(point);
 if(!poc_italy_frontier_active)return h;
 vec2 edge=min(point-poc_italy_frontier_rect.xy,poc_italy_frontier_rect.xy+poc_italy_frontier_rect.zw-point);
 float distance_to_edge=min(edge.x,edge.y);
 if(distance_to_edge>=poc_italy_frontier_band)return h;
 vec2 offset=poc_italy_frontier_offset(point);
 vec2 land_uv=(vec2((offset.x+7.5)*512.,(7.5-offset.y)*512.)+.5)/7169.;
 bool land=texture(poc_italy_frontier_land,land_uv).r>.5;
 float target=land?poc_italy_original_height_offset(offset):min(h,-.1);
 return mix(target,h,smoothstep(0.,poc_italy_frontier_band,distance_to_edge));
}
vec3 poc_italy_normal(vec2 point){
 float h=poc_italy_height(point);
 return normalize(vec3(h-poc_italy_height(point+vec2(8.,0.)),8.,h-poc_italy_height(point+vec2(0.,8.))));
}
