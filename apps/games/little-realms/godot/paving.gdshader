shader_type spatial;
render_mode cull_disabled;
varying vec2 p;
void vertex(){p=(MODEL_MATRIX*vec4(VERTEX,1.)).xz;}
float h(vec2 u){vec3 a=fract(vec3(u.xyx)*vec3(.1031,.103,.0973));a+=dot(a,a.yzx+33.33);return fract((a.x+a.y)*a.z);}
float noise(vec2 u){vec2 a=floor(u),f=fract(u);f=f*f*(3.-2.*f);return mix(mix(h(a),h(a+vec2(1.,0.)),f.x),mix(h(a+vec2(0.,1.)),h(a+1.),f.x),f.y);}
void fragment(){
 float d=-p.y;
 float n=noise(p*.54),g=noise(p*4.),v=noise(p*.12);
 float yard=max(abs(d-92.)-55.,abs(p.x-9.)-24.);
 vec2 uv=p/vec2(15.2,9.);
 uv.x+=.5*mod(floor(uv.y),2.);
 vec2 edge=abs(fract(uv)-.5);
 float joint=max(edge.x,edge.y);
 vec3 brick=mix(vec3(.47,.153,.072),vec3(.76,.358,.161),h(floor(uv)))*(.77+.19*n+.12*g);
 brick*=1.+.19*smoothstep(.472,.485,joint);
 brick=mix(brick,vec3(.155,.102,.057)*(.52+g),smoothstep(.484,.496,joint+.003*g));
 float path=abs(p.x-(2.8*sin(.12*d)+1.1*sin(.37*d)));
 if(d>32.&&d<152.)path=abs(p.x+24.+3.*sin(d*.10));
 vec3 soil=mix(vec3(.19,.075,.025),vec3(.66,.37,.14),.62*n+.38*g);
 vec3 moss=mix(vec3(.044,.135,.044),vec3(.34,.49,.073),.68*v+.32*n);
 vec3 ground=mix(soil,moss,smoothstep(1.7,4.8,path+.8*n));
 float shadow=1.-smoothstep(-20.,-12.,p.x+2.5*v+2.*n);
 float dappling=smoothstep(.31,.78,n*.42+v*.58);
 ground=mix(ground,brick,1.-smoothstep(-.22,.23,yard+.24*g));
 ALBEDO=ground*mix(vec3(.97,.97,.94),vec3(.37,.61,.74)+.42*dappling,shadow);
 ROUGHNESS=.88;
}
