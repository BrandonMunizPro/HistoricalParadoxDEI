// Prepared ordinary N41E12 field. V51 does not include/activate this module.
uniform bool poc_aricia_active=false;
uniform vec4 poc_aricia_detail_rect=vec4(0.);
bool poc_aricia_contains(vec2 point){return poc_aricia_active&&all(greaterThanEqual(point,poc_aricia_detail_rect.xy))&&all(lessThan(point,poc_aricia_detail_rect.xy+poc_aricia_detail_rect.zw));}
float poc_aricia_height(vec2 point){return poc_italy_original_height_offset(poc_italy_frontier_offset(point));}
bool poc_aricia_source_land(vec2 point){
 vec2 offset=poc_italy_frontier_offset(point);
 vec2 q=(vec2((offset.x+7.5)*512.,(7.5-offset.y)*512.)+.5)/7169.;
 return texture(poc_italy_frontier_land,q).r>.5;
}
