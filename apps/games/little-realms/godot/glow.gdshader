shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, fog_disabled;
// Camera-facing discs, with one batch for all seeds in a habitat.
uniform float strength=1.0;
uniform float drift=0.0;
uniform float clock_time=0.0;
varying vec3 hue;
void vertex(){
 float phase=INSTANCE_CUSTOM.w;
 float t=clock_time*.92+phase;
 vec3 m=MODEL_MATRIX[3].xyz;
 m+=drift*vec3(sin(t),.63*sin(t*1.41),cos(t*.51));
 float size=length(MODEL_MATRIX[0].xyz);
 POSITION=PROJECTION_MATRIX*(VIEW_MATRIX*vec4(m,1.0)+vec4(VERTEX.xy*size,0.,0.));
 hue=INSTANCE_CUSTOM.rgb*(.82+.18*cos(t*2.1));
}
void fragment(){
 vec2 uv=UV*2.-1.;
 float r=dot(uv,uv);
 float fade=max(0.,1.-r);
 ALBEDO=hue;
 ALPHA=strength*(.25*fade*fade*fade+.37*exp(-28.*r)+.86*(1.-smoothstep(.0008,.007,r)));
}
