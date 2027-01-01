shader_type spatial;
render_mode unshaded, cull_disabled;
uniform int kind = 0;
varying vec3 world;
varying vec3 dye;
varying float haze;
float hash(vec2 p){
 vec3 v=fract(p.xyx*vec3(.1031,.1030,.0973));
 v+=dot(v,v.yzx+33.33);
 return fract((v.x+v.y)*v.z);
}
float noise(vec2 p){
 vec2 f=smoothstep(vec2(0.),vec2(1.),fract(p)), i=floor(p);
 return mix(mix(hash(i),hash(i+vec2(1,0)),f.x),mix(hash(i+vec2(0,1)),hash(i+1.),f.x),f.y);
}
void vertex(){
 world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
 vec3 n=normalize(MODEL_NORMAL_MATRIX*NORMAL);
 vec3 view=normalize(CAMERA_POSITION_WORLD-world);
 float sun=clamp(dot(n,normalize(vec3(-.65,.87,-.22)))*.72+.42,0.,1.);
 float rim=pow(1.-abs(dot(n,view)),3.)*sun;
 vec2 proj=world.xz+world.y*vec2(.7,.26);
 float patch=smoothstep(.25,.68,noise(proj*1.45)+.24*noise(proj*5.)-.11);
 if(kind==3){patch=1.;}
 vec3 light=mix(vec3(.38,.48,.61),vec3(1.24,1.16,.94),sun*(.24+.76*patch));
 dye=COLOR.rgb*light+vec3(.19,.15,.07)*rim;
 if(kind==0){
  vec2 ground=world.xz;
  float base=min(length(ground-vec2(-1.5,-3.)),length(ground-vec2(2.65,-2.2))+.5);
  float ao=mix(.51,1.,smoothstep(.92,2.31,base));
  float canopy=.68+.32*smoothstep(-.5,1.6,ground.x+cos(ground.y*2.1)+.82);
  dye*=mix(vec3(.68,.84,.93)*ao*canopy,vec3(1.),smoothstep(.0,.68,world.y));
 }
 if(kind==2){dye=COLOR.rgb;}
 haze=smoothstep(6.,17.,distance(world,CAMERA_POSITION_WORLD));
}
void fragment(){
 vec3 col=dye;
 vec2 p=world.xz+world.y*vec2(.51,.77);
 if(kind==1){
  vec2 q=p*vec2(3.,24.)+vec2(TIME*1.4,.0);
  float ripple=noise(q+noise(q*.41+TIME*.4)*2.);
  col=mix(vec3(.065,.38,.43),vec3(.39,.84,.78),ripple)+smoothstep(.76,.86,ripple)*vec3(.6,.44,.30);
  col*=mix(vec3(.32,.55,.64),vec3(1.),smoothstep(.43,.93,abs(p.x)));
  col*=1.-.45*smoothstep(.36,.72,abs(p.y-1.15-.42*sin(.96*p.x)));
 }else if(kind==0){
  col*=.93+.12*noise(p*22.);
 }
 ALBEDO=mix(col,vec3(.60,.80,.73),haze*.94);
}
