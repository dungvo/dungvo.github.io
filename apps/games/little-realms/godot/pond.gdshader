shader_type spatial;
render_mode cull_disabled;
varying vec2 p;
void vertex(){p=(MODEL_MATRIX*vec4(VERTEX,1.)).xz;}
float hash(vec2 u){vec3 a=fract(vec3(u.xyx)*vec3(.1031,.103,.0973));a+=dot(a,a.yzx+33.33);return fract((a.x+a.y)*a.z);}
float noise(vec2 u){vec2 a=floor(u),f=fract(u);f=f*f*(3.-2.*f);return mix(mix(hash(a),hash(a+vec2(1.,0.)),f.x),mix(hash(a+vec2(0.,1.)),hash(a+1.),f.x),f.y);}
void fragment(){
 float bank=length(max(abs(p+vec2(0.,1.4))-vec2(3.75,.92),vec2(0.)))-1.65-.107*sin(3.1*p.x+p.y)-.059*cos(4.6*p.y-1.3*p.x);
 float n=noise(p*3.),s=noise(p*31.);
 float ripple=noise(p*vec2(3.,19.)+vec2(.6,.22)*TIME);
 vec3 water=mix(vec3(.007,.115,.155),vec3(.025,.48,.43),.27*n+.45*ripple+.48*smoothstep(-1.,0.,bank));
 water+=vec3(.33,.51,.46)*smoothstep(.81,.93,ripple)*smoothstep(.48,.86,n);
 water+=vec3(.49,.67,.48)*(.47+.28*sin(10.*n+TIME))*smoothstep(-.1,0.,bank);
 vec3 earth=mix(vec3(.17,.063,.025),vec3(.63,.32,.125),.66*n+.34*s);
 earth=mix(earth,vec3(.22,.39,.065)*(.4+n),smoothstep(1.1,2.,bank+1.05*n));
 ALBEDO=bank>=0.?earth:water;
 ROUGHNESS=bank>=0.?.94:.3;
}
