shader_type spatial;
render_mode unshaded, cull_disabled, depth_prepass_alpha;
uniform sampler2D wheat : source_color, filter_linear_mipmap_anisotropic;
void fragment(){
 vec4 color=texture(wheat,UV);
 ALBEDO=clamp(color.rgb/max(color.a,.10),vec3(0.0),vec3(1.0))*vec3(.76,.69,.49);
 ALPHA=color.a;ALPHA_SCISSOR_THRESHOLD=.20;
}
