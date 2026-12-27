shader_type spatial;
render_mode cull_disabled;
uniform float push=0.;
uniform float phase=0.;
void vertex(){
 vec3 p=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
 float wave=sin(p.z*.54+phase*2.3)+.3*sin(p.x+phase*3.);
 float lean=.039*wave+push*.28;
 p.x+=lean*max(0.,p.y)*smoothstep(.0,3.,p.y);
 VERTEX=(inverse(MODEL_MATRIX)*vec4(p,1.)).xyz;
}
void fragment(){
 ALBEDO=pow(COLOR.rgb,vec3(2.05));
 ROUGHNESS=.91;
 if(!FRONT_FACING)NORMAL=-NORMAL;
}
