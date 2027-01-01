shader_type spatial;
render_mode unshaded, cull_disabled;
varying vec3 color;
void vertex(){
 vec3 N = normalize(MODEL_NORMAL_MATRIX*NORMAL);
 vec3 V = normalize(CAMERA_POSITION_WORLD-(MODEL_MATRIX*vec4(VERTEX,1.)).xyz);
 vec3 L = normalize(vec3(-0.48,0.75,0.57));
 float key = clamp(0.42+0.58*dot(N,L),0.,1.);
 float edge=pow(1.-clamp(dot(N,V),0.,1.),3.);
 float rim=max(dot(N,normalize(vec3(.6,.5,-.65))),0.);
 vec3 lit=COLOR.rgb*(vec3(.44,.49,.56)+vec3(.91,.80,.67)*key);
 lit+=edge*rim*vec3(.29,.18,.065)+.017*pow(max(dot(N,normalize(L+V)),0.),24.);
 color=OUTPUT_IS_SRGB ? max(1.055*pow(lit,vec3(1./2.4))-.055,vec3(0.)) : lit;
}
void fragment(){ALBEDO=color;}
