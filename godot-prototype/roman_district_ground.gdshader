shader_type spatial;
render_mode cull_disabled;
uniform sampler2D soil_color : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D soil_normal : hint_normal, filter_linear_mipmap, repeat_enable;
uniform vec4 tint : source_color = vec4(.7,.65,.52,1.);
uniform bool paved = false;
uniform bool water = false;
varying vec3 local_position;
void vertex(){local_position=VERTEX;}
void fragment(){
  vec2 p=UV;
  vec3 source=texture(soil_color,p*.18).rgb;
  vec3 color=mix(tint.rgb,source*tint.rgb*1.65,.30);
  if(paved){
    vec2 tile=p/1.35;
    tile.x+=mod(floor(tile.y),2.)*.5;
    vec2 edges=min(fract(tile),1.-fract(tile));
    float seam=1.-smoothstep(.009,.025,min(edges.x,edges.y));
    float variation=fract(sin(dot(floor(tile),vec2(12.9898,78.233)))*43758.5453);
    color*=mix(.91,1.07,variation);
    color=mix(color,color*.58,seam*.7);
  }
  ALBEDO=color;
  ROUGHNESS=water?.24:.94;
  NORMAL_MAP=texture(soil_normal,p*.18).rgb;
  NORMAL_MAP_DEPTH=water?.015:.22;
}
