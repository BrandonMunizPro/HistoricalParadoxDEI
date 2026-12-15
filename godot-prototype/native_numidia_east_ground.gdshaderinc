uniform sampler2D east_tripolitania_oases:filter_linear,repeat_disable;
uniform sampler2D punic_island_oases:filter_linear,repeat_disable;
uniform sampler2D egypt_native_arid:source_color,filter_linear_mipmap_anisotropic,repeat_enable;
uniform sampler2D egypt_native_alluvium:filter_linear,repeat_disable;
uniform sampler2D south_nubia_oases:filter_linear,repeat_disable;
float south_egypt_scope(vec2 g){return smoothstep(27.,28.3,g.x)*(1.-smoothstep(34.75,35.,g.x))*smoothstep(24.,24.25,g.y)*(1.-smoothstep(32.75,33.,g.y));}
float south_nubia_scope(vec2 g){return africa_maghreb_east_raw_scope(g)*(1.-smoothstep(.001,.01,south_egypt_scope(g)))*(1.-smoothstep(.001,.01,africa_cyrenaica_raw_scope(g)))*(1.-smoothstep(.001,.01,africa_tripolitania_raw_scope(g)));}
float egypt_native_wet(vec2 geo){
 vec2 q=clamp(vec2((geo.x-27.)/8.,(33.-geo.y)/9.),vec2(0.),vec2(1.));vec2 size=vec2(textureSize(egypt_native_alluvium,0));float flood=texture(egypt_native_alluvium,(q*(size-1.)+.5)/size).r;
 q=clamp(vec2((geo.x+12.)/87.,(62.-geo.y)/50.),vec2(0.),vec2(1.));size=vec2(textureSize(sicily_detail_ecology,0));vec3 c=texture(sicily_detail_ecology,(q*(size-1.)+.5)/size).rgb;
 float ew=south_egypt_scope(geo);c.g=mix(c.g,mix(.08,.78,flood),ew);c.b=mix(c.b,mix(.92,.28,flood),ew);
 float tw=africa_tripolitania_raw_scope(geo)*(1.-smoothstep(.001,.01,south_egypt_scope(geo)))*(1.-smoothstep(.001,.01,africa_cyrenaica_raw_scope(geo)));if(tw>.001){q=clamp(vec2((geo.x-9.)/9.,(34.-geo.y)/11.),vec2(0.),vec2(1.));size=vec2(textureSize(east_tripolitania_oases,0));float oasis=texture(east_tripolitania_oases,(q*(size-1.)+.5)/size).r;float arid=c.g*(1.-smoothstep(.45,.75,c.b));c.g=mix(c.g,mix(arid,.78,oasis),tw);c.b=mix(c.b,mix(c.b,.30,oasis),tw);}
 float nw=south_nubia_scope(geo);if(nw>.001){q=clamp(vec2((geo.x+1.)/13.,(38.-geo.y)/11.),vec2(0.),vec2(1.));size=vec2(textureSize(south_nubia_oases,0));float oasis=texture(south_nubia_oases,(q*(size-1.)+.5)/size).r;float arid=c.g*(1.-smoothstep(.45,.75,c.b));c.g=mix(c.g,mix(arid,.78,oasis),nw);c.b=mix(c.b,mix(c.b,.30,oasis),nw);}
 float iw=mediterranean_islands_scope(geo);if(iw>.001){q=clamp(vec2((geo.x-6.)/29.,(44.-geo.y)/14.),vec2(0.),vec2(1.));size=vec2(textureSize(punic_island_oases,0));float oasis=texture(punic_island_oases,(q*(size-1.)+.5)/size).r;float arid=c.g*(1.-smoothstep(.55,.85,c.b));c.g=mix(c.g,mix(arid,.78,oasis),iw);c.b=mix(c.b,mix(c.b,.30,oasis),iw);}
 return clamp((c.g-.08)/.70,0.,1.);
}
vec3 egypt_campaign_ground(vec3 albedo,vec3 position,vec3 normal){
 vec2 geo=sicily_detail_geo(position.xz*.001+sicily_detail_origin_km);
 float wet=egypt_native_wet(geo);
 // Retain native sand/rock PBR in dry areas. The original alluvium field
 // bounds the existing agricultural mosaic to the actual fertile footprint.
 vec2 legacy=position.xz*.001+sicily_detail_origin_km;
 vec3 grain=mix(texture(egypt_native_arid,legacy/.012).rgb,texture(egypt_native_arid,legacy*8.).rgb,.55);
 vec3 sand=vec3(.43,.32,.20)*(.68+dot(grain,vec3(.333))*1.65);
 float exposure=clamp(smoothstep(.004,.09,1.-normal.y)*.75+smoothstep(.18,.9,position.y*.001)*.25,0.,1.);
 vec3 desert=mix(sand,albedo*vec3(.77,.73,.65),exposure*.65);
 return mix(desert,sicily_campaign_ground(albedo,position,normal),wet);
}
