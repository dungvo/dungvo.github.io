shader_type spatial;
render_mode cull_disabled;
uniform vec4 base_color : source_color = vec4(.47,.59,.27,1.);
varying vec3 world_pos;
varying vec2 local_pos;
uniform bool paved=false;
uniform bool wood=false;
uniform bool mulch=false;
void vertex(){
 world_pos=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
 local_pos=VERTEX.xz;
}
float hash21(vec2 p){
 vec3 seed=fract(p.xyx*vec3(.1031,.1030,.0973));
 seed+=dot(seed,seed.yzx+33.33);
 return fract((seed.x+seed.y)*seed.z);
}
float noise21(vec2 p){vec2 i=floor(p),f=fract(p);f=f*f*(3.-2.*f);return mix(mix(hash21(i),hash21(i+vec2(1,0)),f.x),mix(hash21(i+vec2(0,1)),hash21(i+1.),f.x),f.y);}
void fragment(){
 vec2 p=world_pos.xz;
 float footprint=max(length(dFdx(p)),length(dFdy(p)));
 float patches=noise21(p*.034);
 float moss=mix(noise21(p*.21),.5,smoothstep(.30,2.6,footprint));
 float detail=1.-smoothstep(.038,.19,footprint);
 float grain=0.;
 float chips=0.;
 if(detail>0.){
  grain=(noise21(p*6.8)-.5)*detail;
  vec2 cell=p*11.;
  vec2 offset=fract(cell)-.5;
  float fleck=hash21(floor(cell));
  chips=(1.-smoothstep(.07,.29,length(offset)))*step(.72,fleck)*detail;
  grain+=(noise21(p*44.)-.5)*.54*(1.-smoothstep(.006,.035,footprint));
 }
 if(wood){
  vec2 plank=p/vec2(43.2,4.14);
  plank.x+=.46*mod(floor(plank.y),2.);
  float tint=hash21(floor(plank));
  float fiber=noise21(p*vec2(.19,5.)+moss*1.7);
  float rings=sin(p.y*10.+fiber*4.+patches*18.);
  vec2 edge=(.5-abs(fract(plank)-.5))*vec2(43.2,4.14);
  float seam=smoothstep(.0,max(.055,footprint),min(edge.x,edge.y));
  ALBEDO=COLOR.rgb*(.73+tint*.17+detail*((fiber-.5)*.27+rings*.04+grain*.095))*mix(.48,1.,seam);
 }else if(mulch){
  ALBEDO=COLOR.rgb*mix(.71,1.08,moss)*(1.+grain*.53+chips*.32);
 }else if(paved){
  float rim=.5-max(abs(local_pos.x),abs(local_pos.y));
  float wear=smoothstep(.0,.021,rim+.009*grain);
  vec3 clay=COLOR.rgb*mix(.63,.85,moss)*mix(.88,1.08,patches);
  ALBEDO=clay*(.78+.22*wear+grain*.26+chips*.25);
 }else{
  float earth=smoothstep(.51,.77,patches*.6+moss*.4+grain*.24);
  vec3 green=base_color.rgb*mix(.66,1.04,patches)*mix(.83,1.09,moss);
  vec3 loam=mix(vec3(.18,.105,.052),vec3(.42,.28,.145),moss);
  ALBEDO=mix(green,loam,earth*.72)*(1.+grain*.4+chips*.28);
 }
 ROUGHNESS=.94;
 SPECULAR=.17;
}
