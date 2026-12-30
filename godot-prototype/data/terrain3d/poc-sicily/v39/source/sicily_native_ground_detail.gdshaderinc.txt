// Original campaign habitat/ecology and Etna presentation in the native frame.
// Colour only: native PBR normals and every terrain/query height stay intact.
#include "res://habitat.gdshaderinc"
uniform sampler2D sicily_detail_ecology:filter_linear,repeat_disable;
uniform sampler2D sicily_detail_mosaic:source_color,filter_linear_mipmap_anisotropic,repeat_enable;
uniform vec2 sicily_detail_origin_km;
uniform vec4 sicily_volcanic_area=vec4(15.,37.75,.43,.55);
uniform float sicily_volcanic_full_height=1.9;
vec2 sicily_detail_geo(vec2 p){
 float north=-p.y;float rho=max(.000001,length(p));float c=rho/6371.0088;
 float phi0=radians(41.5);
 float lat=asin(clamp(cos(c)*sin(phi0)+north*sin(c)*cos(phi0)/rho,-1.,1.));
 float lon=radians(13.5)+atan(p.x*sin(c),rho*cos(phi0)*cos(c)-north*sin(phi0)*sin(c));
 return degrees(vec2(lon,lat));
}
vec3 sicily_campaign_ground(vec3 albedo,vec3 position,vec3 normal){
 vec2 legacy=position.xz*.001+sicily_detail_origin_km;
 vec2 geo=sicily_detail_geo(legacy);
 vec3 ecology=texture(sicily_detail_ecology,vec2((geo.x+12.)/87.,(62.-geo.y)/50.)).rgb;
 float woodland=habitat_cover(legacy,ecology.g,ecology.b,position.y*.001/1.5);
 float plains=smoothstep(.78,.96,normal.y)*(1.-smoothstep(350.,850.,position.y));
 float mosaic=(1.-woodland)*plains*smoothstep(8.,45.,position.y)*.24;
 vec3 field=texture(sicily_detail_mosaic,legacy/.09).rgb;
 albedo=mix(albedo,field,mosaic);
 float volcanic=(1.-smoothstep(sicily_volcanic_area.z*.65,sicily_volcanic_area.z,distance(geo,sicily_volcanic_area.xy)))
  *smoothstep(sicily_volcanic_area.w,sicily_volcanic_full_height,position.y*.001);
 return albedo*mix(vec3(1.),vec3(.29,.27,.25),volcanic);
}
