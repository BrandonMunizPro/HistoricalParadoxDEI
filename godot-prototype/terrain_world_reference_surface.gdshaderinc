// Native demo PBR above; geographic masks and broad climate composition below.
vec3 world_pos=vec3(v_vertex.x*area_km_per_render_unit+area_surface_origin_km.x,v_vertex.y*area_km_per_render_unit,v_vertex.z*area_km_per_render_unit+area_surface_origin_km.y);
vec2 area_geo=coast_geographic(world_pos.xz);
vec2 area_uv=vec2((area_geo.x+12.)/87.,(62.-area_geo.y)/50.);
vec2 area_region=vec2((area_geo.x-6.)/14.,(49.-area_geo.y)/14.);
bool area_local=all(greaterThanEqual(area_region,vec2(0.)))&&all(lessThanEqual(area_region,vec2(1.)));
float area_land=area_local?coast_coverage(regional_land,(area_region*7168.+.5)/7169.):coast_coverage(global_land,(area_uv*vec2(11136.,6400.)+.5)/vec2(11137.,6401.));
area_land=focus_coast_terrain_land(world_pos.xz,area_land);
bool area_in_world=all(greaterThanEqual(area_geo,vec2(-12.,12.)))&&all(lessThanEqual(area_geo,vec2(75.,62.)));
if(area_land>=.5&&area_in_world){
 vec4 area_climate=textureLod(global_ecology,area_uv,1.5);
 area_climate.a=texture(river_corridors,area_uv).r;
 vec4 area_family=environment_weights(area_geo.y,area_climate);
 // Broad climate variation replaces the old high-frequency mosaic/canopy noise.
 float area_dry=area_family.z;
 float area_forest=smoothstep(.28,.75,area_climate.g)*(1.-area_dry);
 float area_rock=smoothstep(.08,.38,1.-clamp(w_normal.y,0.,1.));
 float area_height=world_pos.y/1.5;
 float area_snow=smoothstep(2.8,3.8,area_height)*(1.-smoothstep(.18,.55,1.-w_normal.y));
 float area_volcanic=0.;
 for(int i=0;i<8;i++){
  if(i>=geology_count)break;
  vec4 field=geology_fields[i];
  float radius=length((area_geo-field.xy)*vec2(cos(radians(field.y)),1.));
  area_volcanic=max(area_volcanic,(1.-smoothstep(field.z*.23,field.z,radius))*smoothstep(field.w,geology_full_elevation[i],area_height));
 }
 vec3 area_grass=ALBEDO*mix(vec3(.88,.97,.78),vec3(.72,.85,.69),area_family.y);
 area_grass*=mix(vec3(1.),vec3(.55,.68,.51),area_forest*.7);
 vec3 area_sand=vec3(.38,.285,.165)*mix(.90,1.08,area_climate.r);
 ALBEDO=mix(area_grass,area_sand,area_dry*(1.-area_rock*.6));
 ALBEDO=mix(ALBEDO,vec3(.10,.17,.065),area_family.w*.7*(1.-area_rock));
 vec3 area_lava=texture(_texture_array_albedo,vec3(v_vertex.xz*100.*_texture_uv_scale_array[0],0.)).rgb*vec3(.27,.29,.30);
 ALBEDO=mix(ALBEDO,area_lava,area_volcanic);
 ALBEDO=mix(ALBEDO,vec3(.72,.76,.77),area_snow*.9);
 NORMAL_MAP_DEPTH*=1.-smoothstep(.02,.35,length(fwidth(v_vertex.xz))*100.);
 ROUGHNESS=mix(ROUGHNESS,.88,area_dry);
 if(political_blend>0.)ALBEDO=mix(ALBEDO,political_land_color(area_geo,world_pos.xz),political_blend);
}else{
 // Same upstream wave function, filtered to the pixel footprint. Normal-only
 // presentation leaves the native sea bed and geographic height queries intact.
 vec2 area_water_uv=world_pos.xz*1000.;
 float area_dv=max(.25,length(fwidth(area_water_uv)));
 float area_h=area_wave_ocean_height(area_water_uv,3);
 float area_u=area_wave_ocean_height(area_water_uv+vec2(area_dv,0.),3);
 float area_v=area_wave_ocean_height(area_water_uv+vec2(0.,area_dv),3);
 float area_wave_fade=1.-smoothstep(20.,150.,area_dv);
 vec3 area_water_normal=normalize(vec3((area_h-area_u)*area_wave_fade,area_dv,(area_h-area_v)*area_wave_fade));
 NORMAL=normalize(mat3(VIEW_MATRIX)*area_water_normal);
 NORMAL_MAP=vec3(.5,.5,1.);NORMAL_MAP_DEPTH=0.;
 float area_fresnel=pow(1.-max(0.,dot(NORMAL,VIEW)),3.);
 ALBEDO=mix(vec3(.009,.033,.048),vec3(.045,.080,.100),area_fresnel);
 ROUGHNESS=.16;SPECULAR=.75;AO=1.;AO_LIGHT_AFFECT=0.;
}
