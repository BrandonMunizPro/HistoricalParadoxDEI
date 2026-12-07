// Adapted from Terrain3D's MIT example ocean fragment: depth reconstruction,
// refraction guard, depth-colour fade, Fresnel and filtered wave normal response.
// Campaign coordinates are kilometres; all optical/wave distances below are metres.
if(political_blend<.01){
 vec2 rp=sea_position.xz*1000.;
 float dv=max(.25,length(fwidth(rp)));
 float wh=reference_wave_ocean_height(rp,3);
 float wu=reference_wave_ocean_height(rp+vec2(dv,0.),3);
 float wv=reference_wave_ocean_height(rp+vec2(0.,dv),3);
 vec3 wn=normalize(vec3(wh-wu,max(.1,camera_distance*1000./512.),wh-wv));
 NORMAL=normalize(mix(NORMAL,mat3(VIEW_MATRIX)*wn,reference_mix));
 float rd=textureLod(reference_depth,SCREEN_UV,0.).r;
 vec4 rv=INV_PROJECTION_MATRIX*vec4(SCREEN_UV*2.-1.,rd,1.);
 vec3 view_bed=rv.xyz/rv.w;
 vec4 rw=INV_VIEW_MATRIX*vec4(view_bed,1.);
 vec3 bed=rw.xyz/rw.w;
 float water_depth=max(0.,(sea_position.y-bed.y)*1000.);
 bool valid_bed=rd>0.&&bed.y<sea_position.y&&water_depth<256.;
 float shore=valid_bed?1.-smoothstep(0.,2.,water_depth):0.;
 vec2 offset=NORMAL.xz*.02*(1.-shore);
 offset*=1.-smoothstep(0.,max(.001,length(offset)*2.),1.-SCREEN_UV.y);
 vec2 refract_uv=clamp(SCREEN_UV+offset,vec2(.001),vec2(.999));
 float refract_depth=textureLod(reference_depth,refract_uv,0.).r;
 vec4 refract_view=INV_PROJECTION_MATRIX*vec4(refract_uv*2.-1.,refract_depth,1.);
 vec4 refract_world=INV_VIEW_MATRIX*vec4(refract_view.xyz/refract_view.w,1.);
 bool use_refracted=refract_depth>0.&&refract_world.y/refract_world.w<sea_position.y;
 vec3 background=textureLod(reference_screen,use_refracted?refract_uv:SCREEN_UV,0.).rgb;
 float fade=valid_bed?pow(clamp(max(20.,water_depth)/256.,0.,1.),.1):1.;
 // The old coast has only a bounded 180 m presentation strip, not an ocean
 // bathymetry mesh. Fade its colour before its outer edge becomes visible.
 float source_edge=smoothstep(40.,140.,max(0.,-coast_contact.r*1000.));
 fade=mix(fade,1.,source_edge);
 vec3 water=mix(background,reference_water_color,fade);
 float fresnel=clamp(.5*pow(1.-max(0.,dot(NORMAL,VIEW)),1.),0.,1.);
 ALBEDO=mix(ALBEDO,water,reference_mix);
 ROUGHNESS=mix(ROUGHNESS,max(.16,mix(.02,.8,fresnel)),reference_mix);
 SPECULAR=mix(SPECULAR,fresnel,reference_mix);
 BACKLIGHT=mix(BACKLIGHT,reference_water_color*.2,reference_mix);
 ALPHA=mix(1.,1.-shore,reference_mix);
}
