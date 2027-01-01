shader_type spatial;
render_mode unshaded,cull_disabled;
uniform sampler2D grain: repeat_enable,filter_linear_mipmap;
varying vec3 pos;
varying vec3 normal;
varying vec3 tint;
void vertex(){
 pos=VERTEX;
 normal=NORMAL;
 tint=COLOR.rgb;
}
void fragment(){
 vec3 n=normalize(normal);
 float sun=clamp(dot(n,normalize(vec3(-.46,.81,-.35))),0.,1.);
 vec3 light=vec3(.52,.58,.67)+sun*vec3(.79,.69,.43);
 vec2 uv=vec2(pos.x*.36,pos.z*4.+.29*sin(pos.x*3.));
 float wave=texture(grain,uv*.42).g;
 if(pos.y<.002){
  float x=pos.x+.47*pos.z;
  float w=smoothstep(.022,.081,abs(fract((x+.26)/.71)-.5));
  float d=abs(x-.13);
  float beam=(1.-smoothstep(1.18,1.5,d))*w;
  float shade=smoothstep(.11,.67,distance(pos.xz,vec2(-1.25,-.68)))*smoothstep(.08,.53,distance(pos.xz,vec2(1.47,-1.18)));
  light*=mix(vec3(.4,.48,.56),vec3(1.26,1.16,.87),beam)*(.37+.63*shade)*(.78+.38*wave);
 }
 if(pos.z< -2.46 && pos.y>.88 && abs(pos.x-.13)<1.42)light=vec3(1.7,1.55,1.29);
 vec3 c=light*tint;
 ALBEDO=OUTPUT_IS_SRGB?max(1.055*pow(c,vec3(1./2.4))-.055,vec3(0.)):c;
}