shader_type spatial;
render_mode cull_disabled;
uniform vec3 jade : source_color = vec3(.035,.39,.25);
uniform vec3 lime : source_color = vec3(.68,.83,.27);
uniform float flicker = 0.0;
void vertex(){
 vec2 q=UV*2.-1.;
 VERTEX.y += flicker*(.11*sin(TIME*2.+q.y*6.)+.38*q.x*q.x);
}
void fragment(){
 vec2 p=UV*2.-1.;
 float x=abs(p.x),z=p.y;
 float u=length(p);
 float edge=1.-.072*abs(z)*x+.011*sin(z*87.);
 if(u>edge)discard;
 float vein=abs(fract((z-.47*x-.14*x*x)*5.1+.5)-.5);
 float fiber=abs(fract((z-.84*x)*46.)-.5);
 float v=(1.-smoothstep(.0,.044,vein))*(1.-x);
 float rib=1.-smoothstep(.004,.032,x);
 float stain=sin(z*31.+x*23.)*cos(z*21.-x*15.);
 float grain=.065*stain+.05*(1.-smoothstep(.0,.35,fiber));
 float rim=smoothstep(edge-.055,edge,u);
 float color=clamp(.12+.19*z+.37*x+v*.27+grain+rib*.63+rim*.45,0.,1.);
 ALBEDO=mix(jade,lime,color);
 ROUGHNESS=.74;
 EMISSION=lime*rim*.12;
}
