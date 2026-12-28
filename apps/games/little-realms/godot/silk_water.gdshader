shader_type spatial;
render_mode cull_disabled;
varying vec2 coord;
void vertex(){
 coord=(MODEL_MATRIX*vec4(VERTEX,1.)).xz;
 VERTEX.y+=.034*sin(coord.x*2.4+TIME*2.7)+.022*sin(coord.y*2.-TIME*2.);
}
void fragment(){
 vec2 p=coord;
 float u=TIME*.77;
 float a=sin(p.y*2.4+sin(p.x*.7+u)+.42*sin(p.x*2.7+p.y+u)-u);
 float b=sin(p.y*4.7+sin(p.x*2.+u)+u*.87);
 float c=sin(p.y*.76+p.x*.6-u*.8);
 float wave=.8*a+.26*b+.54*c;
 float flow=.45+.23*sin(p.x*.31+sin(.38*p.y))+.083*wave;
 vec3 pool=mix(vec3(.008,.112,.19),vec3(.024,.53,.51),flow);
 vec3 foam=vec3(.39,.87,.77)*smoothstep(1.26,1.56,wave);
 ALBEDO=pool+foam;
 EMISSION=.11*pool+.24*foam;
 ROUGHNESS=.49;
 SPECULAR=.26;
}
