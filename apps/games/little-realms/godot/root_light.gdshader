shader_type canvas_item;
render_mode unshaded;
uniform float progress : hint_range(0.,1.) = 0.;
uniform bool returning = false;

// The sunlit end of the path is a little above the centre of the screen.
// Feather the opening across the frame, closing it inward on the walk back.
void fragment() {
 vec2 offset=(UV-vec2(.5,.43))*vec2(1.12,.93);
 float radius=length(offset);
 float t=smoothstep(0.,1.,progress);
 float edge=mix(-.30,1.09,returning ? 1.-t : t);
 float d=(radius-edge)*(returning ? -1. : 1.);
 float opacity=smoothstep(-.28,.28,d);
 float light=(1.-smoothstep(.0,.24,abs(d)))*.15;
 vec4 previous=texture(TEXTURE,UV);
 COLOR=vec4(mix(previous.rgb,vec3(1.,.87,.58),light),opacity);
}
