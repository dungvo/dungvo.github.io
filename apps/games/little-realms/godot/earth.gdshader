shader_type spatial;
render_mode cull_disabled;
varying vec2 ground_uv;
void vertex(){
 ground_uv=(MODEL_MATRIX*vec4(VERTEX,1.)).xz;
}
float hash2(vec2 p){
 vec3 v=fract(vec3(p.xyx)*vec3(.1031,.103,.0973));
 v+=dot(v,v.yzx+33.33);
 return fract((v.x+v.y)*v.z);
}
float value_at(vec2 p){
 vec2 i=floor(p),f=fract(p);
 f=f*f*(3.-2.*f);
 return mix(mix(hash2(i),hash2(i+vec2(1.,0.)),f.x),mix(hash2(i+vec2(0.,1.)),hash2(i+vec2(1.)),f.x),f.y);
}
void fragment(){
 float broad=value_at(ground_uv*.39);
 float dust=value_at(ground_uv*10.);
 float g=sin(.043*ground_uv.y)*7.+sin(ground_uv.y*.071)*1.9;
 float distance_x=abs(mod(ground_uv.x-g+42.,84.)-42.);
 float lane=smoothstep(1.45,4.55,distance_x+1.6*(broad-.5)+.45*(dust-.5));
 vec3 moss=mix(vec3(.095,.218,.042),vec3(.28,.416,.093),broad);
 vec3 clay=mix(vec3(.35,.17,.056),vec3(.64,.423,.19),broad);
 ALBEDO=mix(clay,moss,lane)*(.88+.24*dust);
 ROUGHNESS=.95;
}
