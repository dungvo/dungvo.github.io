shader_type spatial;
render_mode cull_disabled;
varying vec3 pos;
void vertex(){pos=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;}
float h(vec2 p){vec3 v=fract(vec3(p.xyx)*vec3(.1031,.103,.0973));v+=dot(v,v.yzx+33.33);return fract((v.x+v.y)*v.z);}
float n(vec2 p){vec2 a=floor(p),f=fract(p);f=f*f*(3.-2.*f);return mix(mix(h(a),h(a+vec2(1,0)),f.x),mix(h(a+vec2(0,1)),h(a+1.),f.x),f.y);}
void fragment(){
 vec2 p=pos.xz;
 float d=abs(p.x-4.5*sin(p.y*.099)-1.3*sin(p.y*.17));
 float v=n(p*.8),g=n(p*7.),light=n(p*.18);
 float moss=smoothstep(1.45,3.45,d+v*.94+g*.24);
 vec3 soil=mix(vec3(.22,.099,.046),vec3(.55,.325,.141),.6*v+.4*g);
 vec3 leaf=mix(vec3(.048,.104,.037),vec3(.235,.34,.064),v);
 ALBEDO=mix(soil,leaf,moss)*(.45+.73*light)*(.91+.18*g);
 float edge=max(abs(p.x)-21.,abs(p.y+57.5)-69.5)+v*.65;
 float water=smoothstep(-.45,.03,edge);
 ALBEDO=mix(ALBEDO,mix(vec3(.09,.54,.56),vec3(.02,.12,.17),smoothstep(.0,2.,edge))+.06*sin(p.y*6.+v*6.+TIME),water);
 ROUGHNESS=mix(mix(.44,.98,moss),.23,water);
}
