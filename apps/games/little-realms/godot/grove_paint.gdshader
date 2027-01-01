shader_type spatial;
render_mode unshaded, cull_disabled;
uniform int kind = 0;
uniform sampler2D grain : repeat_enable, filter_linear_mipmap;
varying vec3 world;
varying vec3 dye;
varying float haze;
varying float wood;
void vertex(){
 world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
 vec3 n=normalize(MODEL_NORMAL_MATRIX*NORMAL);
 vec3 view=normalize(CAMERA_POSITION_WORLD-world);
 float sun=clamp(dot(n,vec3(-.587,.784,-.20))*.72+.42,0.,1.);
 float edge=1.-abs(dot(n,view));
 float rim=edge*edge*edge*sun;
 vec2 proj=world.xz+world.y*vec2(.7,.26);
 float patch=smoothstep(.28,.69,textureLod(grain,proj*.082,0.).g);
 if(kind==3){patch=1.;}
 vec3 light=mix(vec3(.40,.51,.66),vec3(1.24,1.16,.94),sun*(.24+.76*patch));
 dye=COLOR.rgb*light+vec3(.21,.16,.075)*rim;
 wood=1.-step(.75,COLOR.a);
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
  vec2 q=p*vec2(.29,2.15)+vec2(TIME*.18,.0);
  float ripple=textureLod(grain,q+.09*textureLod(grain,q*.37+TIME*.06,0.).gg,0.).g;
  ripple=smoothstep(.24,.76,ripple);
  col=mix(vec3(.055,.32,.39),vec3(.36,.84,.77),ripple)+smoothstep(.76,.98,ripple)*vec3(.65,.54,.37);
  col*=mix(vec3(.29,.53,.59),vec3(1.),smoothstep(.43,.93,abs(p.x)));
  col*=1.-.45*smoothstep(.36,.72,abs(p.y-1.15-.42*sin(.96*p.x)));
 }else if(kind==0){
  if(wood>.5){
   vec3 bark=texture(grain,UV).rgb;
   col*=.29+.87*bark.r+.12*bark.b;
   col+=vec3(.075,.032,.008)*smoothstep(.83,.99,bark.r);
  }else{
   col*=.86+.24*texture(grain,p*.54).b;
  }
 }
 ALBEDO=mix(col,vec3(.62,.84,.76),haze*.94);
}
