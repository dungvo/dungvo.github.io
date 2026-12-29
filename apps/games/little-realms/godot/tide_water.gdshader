shader_type spatial;
render_mode cull_disabled;
uniform float dusk = 0.0;
uniform float basin = 0.0;
uniform float near_view = 0.0;
uniform vec2 landing = vec2(0.0);
uniform float tide_time = 0.;
varying vec2 xz;
void vertex(){
 xz=(MODEL_MATRIX*vec4(VERTEX,1.)).xz;
}
void fragment(){
 vec2 p=xz*mix(.048,1.,near_view);
 float t=tide_time*.68;
 float a=sin(.8*p.x+p.y+sin(p.x+t)*1.22+t);
 float b=cos(p.y*4.+sin(p.x*2.+t+a)-t);
 float c=sin(p.y*2.6+sin(.66*p.x+t+sin(p.y*.88))+.42*b-t);
 float u=.5+.28*sin(.22*p.x+.4*cos(p.y+.5*t)+.2*a)+.11*b+.11*c;
 vec3 pool=mix(vec3(.008,.112,.22),vec3(.025,.65,.53),u);
 float plate=basin*(1.-smoothstep(13.4,14.4,distance(landing,xz)));
 pool=mix(pool,mix(vec3(.07,.26,.49),vec3(.24,.84,.95),u),plate);
 float foam=smoothstep(1.16,1.41,c+.24*a+.31*b);
 float spark=smoothstep(1.60,1.87,b+a)*smoothstep(.52,.99,c);
 vec3 ripple=mix(vec3(.47,.91,.82),vec3(1.,.82,.44),spark);
 vec3 base=mix(pool,vec3(.017,.042,.17)+pool*.28,dusk);
 ALBEDO=base+ripple*(foam*.5+spark)*.6;
 EMISSION=base*.19+ripple*(foam*.18+spark*.75);
 SPECULAR=.1;
 ROUGHNESS=.72;
}
