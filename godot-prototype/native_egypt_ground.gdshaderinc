uniform sampler2D egypt_native_alluvium:filter_linear,repeat_disable;
float egypt_native_wet(vec2 geo){
 vec2 q=clamp(vec2((geo.x-27.)/8.,(33.-geo.y)/9.),vec2(0.),vec2(1.));
 vec2 size=vec2(textureSize(egypt_native_alluvium,0));
 return texture(egypt_native_alluvium,(q*(size-1.)+.5)/size).r;
}
vec3 egypt_campaign_ground(vec3 albedo,vec3 position,vec3 normal){
 vec2 geo=sicily_detail_geo(position.xz*.001+sicily_detail_origin_km);
 float wet=egypt_native_wet(geo);
 // Retain native sand/rock PBR in dry areas. The original alluvium field
 // bounds the existing agricultural mosaic to the actual fertile footprint.
 return mix(albedo,sicily_campaign_ground(albedo,position,normal),wet);
}
