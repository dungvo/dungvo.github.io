shader_type spatial;
render_mode cull_disabled;
varying vec3 world_pos;
void vertex(){
 vec3 root = MODEL_MATRIX[3].xyz;
 float wave = sin(root.x*.5 + TIME*1.3 + root.z*.43) + .35*sin(TIME*2.5+root.z);
 VERTEX.x += wave * .041 * max(0.,VERTEX.y)*max(0.,VERTEX.y);
 world_pos=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
}
void fragment(){
 float light = .93+.12*sin(world_pos.x*.32 + world_pos.z*.59);
 ALBEDO=pow(COLOR.rgb,vec3(2.2))*light;
 ROUGHNESS=.89;
 if (!FRONT_FACING) NORMAL=-NORMAL;
}
