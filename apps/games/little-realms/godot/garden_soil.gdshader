shader_type spatial;
render_mode cull_disabled;
uniform vec4 base_color : source_color = vec4(.47,.59,.27,1.);
varying vec3 world_pos;
void vertex(){world_pos=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;}
float hash21(vec2 p){return fract(sin(dot(p,vec2(127.1,311.7)))*43758.5453);}
float noise21(vec2 p){vec2 i=floor(p),f=fract(p);f=f*f*(3.-2.*f);return mix(mix(hash21(i),hash21(i+vec2(1,0)),f.x),mix(hash21(i+vec2(0,1)),hash21(i+1.),f.x),f.y);}
void fragment(){
 vec2 p=world_pos.xz;
 float footprint=max(length(dFdx(p)),length(dFdy(p)));
 float patches=noise21(p*.024),moss=mix(noise21(p*.17),.5,smoothstep(.30,2.6,footprint)),grain=noise21(p*7.);
 float detail=1.-smoothstep(.035,.22,footprint);
 float earth=smoothstep(.57,.86,patches*.68+moss*.32);
 vec3 green=base_color.rgb*mix(.83,1.10,patches)*mix(.94,1.06,moss);
 vec3 loam=mix(vec3(.17,.095,.044),vec3(.35,.22,.106),moss);
 ALBEDO=mix(green,loam,earth*.42)*(1.+(grain-.5)*.14*detail);
 ROUGHNESS=.94;
}
