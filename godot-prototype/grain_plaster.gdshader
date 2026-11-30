shader_type spatial;
render_mode cull_back;
uniform sampler2D wall_color : source_color, repeat_enable;
uniform sampler2D wall_normal : hint_normal, repeat_enable;
void fragment(){
 vec2 tex=UV*240.0;
 ALBEDO=mix(texture(wall_color,tex).rgb,vec3(.58,.47,.33),.77);
 NORMAL_MAP=texture(wall_normal,tex).rgb;NORMAL_MAP_DEPTH=.20;
 ROUGHNESS=.94;SPECULAR=.12;
}
