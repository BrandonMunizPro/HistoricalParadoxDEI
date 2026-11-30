shader_type spatial;
render_mode cull_back, depth_prepass_alpha;
uniform sampler2D soil_color : source_color, repeat_enable;
uniform sampler2D soil_normal : hint_normal, repeat_enable;
uniform vec2 half_size=vec2(10.0);
uniform int surface_kind=0;
void fragment(){
 vec3 earth=texture(soil_color,UV*.25).rgb;
 float variation=sin(UV.x*2.7+sin(UV.y*.13))*.5+.5;
 vec3 base=mix(earth,vec3(.39,.29,.15),.45);
 if(surface_kind==-1){base=mix(earth,vec3(.23,.25,.12),.72);}
 if(surface_kind==1){float row=smoothstep(.18,.65,sin(UV.x*7.0)*.5+.5);base=mix(base,vec3(.34,.24,.08),.60+row*.20);}
 if(surface_kind==2){float rings=sin(length(UV)*5.0)*.5+.5;base=mix(vec3(.26,.17,.08),vec3(.42,.30,.14),rings*.35);}
 ALBEDO=base*(.92+variation*.08);ROUGHNESS=.98;SPECULAR=.08;
 NORMAL_MAP=texture(soil_normal,UV*.25).rgb;NORMAL_MAP_DEPTH=.12;
 float edge=min(half_size.x-abs(UV.x),half_size.y-abs(UV.y));
 if(surface_kind==2){edge=half_size.x-length(UV);}
 ALPHA=smoothstep(0.0,.8,edge);ALPHA_SCISSOR_THRESHOLD=.2;
}
