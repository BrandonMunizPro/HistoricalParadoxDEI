uniform sampler2D egypt_native_arid:source_color,filter_linear_mipmap_anisotropic,repeat_enable;
uniform sampler2D egypt_native_alluvium:filter_linear,repeat_disable;
uniform sampler2D south_nubia_oases:filter_linear,repeat_disable;
uniform sampler2D central_west_oases:filter_linear,repeat_disable;
uniform sampler2D central_iberian_oases:filter_linear,repeat_disable;
float central_african_east_scope(vec2 g){return africa_maghreb_east_raw_scope(g)*(1.-smoothstep(.001,.01,africa_cyrenaica_raw_scope(g)))*(1.-smoothstep(.001,.01,africa_tripolitania_raw_scope(g)));}
float central_african_west_scope(vec2 g){return africa_maghreb_west_raw_scope(g)*(1.-smoothstep(.001,.01,africa_cyrenaica_raw_scope(g)))*(1.-smoothstep(.001,.01,africa_tripolitania_raw_scope(g)))*(1.-smoothstep(.001,.01,africa_maghreb_east_raw_scope(g)));}
float egypt_native_wet(vec2 geo){
 vec2 q=clamp(vec2((geo.x+12.)/87.,(62.-geo.y)/50.),vec2(0.),vec2(1.));vec2 size=vec2(textureSize(sicily_detail_ecology,0));vec3 c=texture(sicily_detail_ecology,(q*(size-1.)+.5)/size).rgb;
 float ew=central_african_east_scope(geo);if(ew>.001){q=clamp(vec2((geo.x+1.)/13.,(38.-geo.y)/11.),vec2(0.),vec2(1.));size=vec2(textureSize(south_nubia_oases,0));float oasis=texture(south_nubia_oases,(q*(size-1.)+.5)/size).r;float arid=c.g*(1.-smoothstep(.45,.75,c.b));c.g=mix(c.g,mix(arid,.78,oasis),ew);c.b=mix(c.b,mix(c.b,.30,oasis),ew);}
 float ww=central_african_west_scope(geo);if(ww>.001){q=clamp(vec2((geo.x+12.)/12.,(37.-geo.y)/10.),vec2(0.),vec2(1.));size=vec2(textureSize(central_west_oases,0));float oasis=texture(central_west_oases,(q*(size-1.)+.5)/size).r;float arid=c.g*(1.-smoothstep(.45,.75,c.b));c.g=mix(c.g,mix(arid,.78,oasis),ww);c.b=mix(c.b,mix(c.b,.30,oasis),ww);}
 float iw=hispania_scope(geo);if(iw>.001){q=clamp(vec2((geo.x+10.)/15.,(45.-geo.y)/10.),vec2(0.),vec2(1.));size=vec2(textureSize(central_iberian_oases,0));float oasis=texture(central_iberian_oases,(q*(size-1.)+.5)/size).r;float arid=c.g*(1.-smoothstep(.55,.85,c.b));vec4 next=hispania_climate(vec4(c.r,mix(arid,.78,oasis),mix(c.b,.30,oasis),0.),geo);c=mix(c,next.rgb,iw);}
 return clamp((c.g-.08)/.70,0.,1.);
}
vec3 egypt_campaign_ground(vec3 albedo,vec3 position,vec3 normal){
 vec2 geo=sicily_detail_geo(position.xz*.001+sicily_detail_origin_km);float wet=egypt_native_wet(geo);vec2 legacy=position.xz*.001+sicily_detail_origin_km;
 vec3 grain=mix(texture(egypt_native_arid,legacy/.012).rgb,texture(egypt_native_arid,legacy*8.).rgb,.55);vec3 sand=vec3(.43,.32,.20)*(.68+dot(grain,vec3(.333))*1.65);
 float exposure=clamp(smoothstep(.004,.09,1.-normal.y)*.75+smoothstep(.18,.9,position.y*.001)*.25,0.,1.);vec3 desert=mix(sand,albedo*vec3(.77,.73,.65),exposure*.65);
 return mix(desert,sicily_campaign_ground(albedo,position,normal),wet);
}
