shader_type sky;
uniform float dusk=0.;
void sky(){
 vec3 v=EYEDIR;
 float y=smoothstep(-.10,.67,v.y);
 vec3 day=mix(vec3(.99,.9,.68),vec3(.28,.68,.87),y);
 vec3 eve=mix(vec3(.65,.34,.41),vec3(.14,.20,.42),smoothstep(-.07,.26,v.y));
 eve=mix(eve,vec3(.024,.036,.15),y);
 vec2 st = v.xz*105./(v.y+1.07);
 vec2 p = floor(st);
 float rnd=fract(sin(dot(p,vec2(127.1,311.7)))*43758.545);
 float star=step(.965,rnd)*(1.-smoothstep(.013,.125,length(fract(st)-.5)));
 eve+=vec3(.84,.94,1.)*star*smoothstep(.06,.39,v.y);
 float d=distance(v,normalize(vec3(.38,.33,-1.)));
 eve+=vec3(.56,.42,.31)*exp(-10.*d);
 eve=mix(eve,vec3(1.,.97,.82),1.-smoothstep(.065,.068,d));
 COLOR=mix(day,eve,dusk);
}
