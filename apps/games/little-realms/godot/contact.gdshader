shader_type spatial;
render_mode unshaded, depth_draw_never;
void fragment(){
 float radius=length(UV-.5)*2.;
 ALBEDO=vec3(.073,.042,.026);
 ALPHA=.53*(1.-smoothstep(.13,1.,radius));
}
