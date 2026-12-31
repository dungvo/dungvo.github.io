shader_type spatial;
render_mode cull_disabled;
varying vec3 world_pos;
uniform bool close_blades=false;
uniform vec2 walker;
void vertex(){
 vec3 root = MODEL_MATRIX[3].xyz;
 if(close_blades){
  vec2 view_line=CAMERA_POSITION_WORLD.xz-walker;
  float along=clamp(dot(root.xz-walker,view_line)/max(.001,dot(view_line,view_line)),0.,1.);
  float room=smoothstep(.26,.76,distance(root.xz,walker+along*view_line));
  VERTEX.y*=mix(.045,1.,room);
 }
 float wave = sin(root.x*.5 + TIME*1.3 + root.z*.43) + .35*sin(TIME*2.5+root.z);
 VERTEX.x += wave * .041 * max(0.,VERTEX.y)*max(0.,VERTEX.y);
 world_pos=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
}
void fragment(){
 float light = .93+.12*sin(world_pos.x*.32 + world_pos.z*.59);
 ALBEDO=(close_blades && OUTPUT_IS_SRGB ? COLOR.rgb : pow(COLOR.rgb,vec3(2.2)))*light;
 ROUGHNESS=.89;
 if (!FRONT_FACING) NORMAL=-NORMAL;
 if(close_blades){
  NORMAL=normalize(NORMAL+(VIEW_MATRIX*vec4(0.,1.32,0.,0.)).xyz);
  BACKLIGHT=COLOR.rgb*.31;
 }
}
