uniform sampler2D poc_sicily_island:filter_nearest,repeat_disable;
uniform sampler2D poc_legacy_land:filter_nearest,repeat_disable;
uniform vec2 poc_origin_km;
uniform vec4 poc_italy_rect=vec4(0.);
uniform vec4 poc_roma_rect=vec4(0.);
vec2 poc_geo(vec2 p){
 float n=-p.y,r=max(length(p),.000001),c=r/6371.0088,a=radians(41.5);
 return degrees(vec2(radians(13.5)+atan(p.x*sin(c),r*cos(a)*cos(c)-n*sin(a)*sin(c)),asin(clamp(cos(c)*sin(a)+n*sin(c)*cos(a)/r,-1.,1.))));
}
bool poc_sicily_owns(vec2 legacy){
 vec2 g=poc_geo(legacy);
 if(g.x<12.||g.x>=15.8||g.y<36.4||g.y>=38.35)return false;
 if(g.x<15.3||g.y<37.9)return true;
 vec2 q=vec2((g.x-11.8)/4.,(38.6-g.y)/2.2),d=1./vec2(textureSize(poc_sicily_island,0));
 float island=0.;
 for(int y=-2;y<=2;y++)for(int x=-2;x<=2;x++)island=max(island,texture(poc_sicily_island,q+vec2(float(x),float(y))*d).r);
 return island>.5||texture(poc_legacy_land,vec2((g.x-6.)/14.,(49.-g.y)/14.)).r<.5;
}
bool poc_migrated_owns(vec2 legacy){
 vec2 p=(legacy-poc_origin_km)*1000.;
 bool italy=poc_italy_rect.z>0.&&all(greaterThanEqual(p,poc_italy_rect.xy))&&all(lessThan(p,poc_italy_rect.xy+poc_italy_rect.zw));
 bool roma=poc_roma_rect.z>0.&&all(greaterThanEqual(p,poc_roma_rect.xy))&&all(lessThan(p,poc_roma_rect.xy+poc_roma_rect.zw));
 return italy||roma||poc_sicily_owns(legacy);
}
