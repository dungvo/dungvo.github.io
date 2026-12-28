shader_type spatial;
render_mode cull_disabled;
varying vec2 river;
void vertex() {
 river = VERTEX.xz;
}
void fragment(){
 vec2 p=river;
 float flow=TIME*.96;
 float bend=sin(p.y*.76+flow*.47)*.28+sin(p.x*.6-flow*.38)*.21;
 float wav=sin(p.y*4.+flow+p.x*.82+bend*6.)+.76*cos(p.y*7.+p.x*1.4+flow*1.51)+.24*cos(p.x*5.+bend);
 float shade=.44+.28*sin(p.x*.48+bend*2.)+.18*sin(p.y*.92+flow*.5)+.081*wav;
 vec3 ink=mix(vec3(.004,.105,.17),vec3(.024,.56,.51),shade);
 vec3 glint=vec3(.75,.99,.78)*smoothstep(1.67,1.98,wav);
 ALBEDO=ink+glint;
 EMISSION=.08*ink+.22*glint;
 ROUGHNESS=.51;
}
