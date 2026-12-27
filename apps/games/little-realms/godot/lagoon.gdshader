shader_type spatial;
render_mode cull_disabled;
varying vec3 world;
void vertex(){
 world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
}
void fragment(){
 vec2 p=world.xz;
 float u=TIME*.64;
 float ripple=sin(.52*p.x+u+sin(p.y*.32))+cos(1.7*p.y+.18*p.x+u)+sin(2.47*p.y-.25*p.x-u);
 vec3 deep=vec3(.013,.115,.14);
 vec3 jade=vec3(.057,.425,.394);
 float light=.45+.25*sin(.084*p.y+.05*p.x)+.078*ripple;
 vec3 water=mix(deep,jade,light);
 ALBEDO=water+vec3(.9,.86,.53)*smoothstep(2.34,2.89,ripple);
 ROUGHNESS=.75;
}
