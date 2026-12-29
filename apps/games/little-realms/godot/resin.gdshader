shader_type spatial;
render_mode unshaded, cull_disabled;
uniform float cleared = -1.;
uniform float moment = 0.;
// UV.x runs around a tube. Integral harmonics meet at the longitudinal seam.
void fragment(){
 float u = UV.x * 6.2831853;
 float d = UV.y;
 float vein = u + .34 * sin(.15*d) + .064*sin(4.*u+.67*d);
 float bands = cos(13.*vein + d*.32);
 float lace = smoothstep(.86,1.,bands);
 float rib = smoothstep(.94,1.,cos(31.*vein - d*.06));
 float wave = cos(d*1.3 - moment*3.9 + 4.*u + 3.*sin(6.*u));
 float flood = 1. - smoothstep(cleared-2.,cleared+5.,d);
 float ray = max(0.,sin(u+.19)*.39+.37);
 float cracks = smoothstep(.93,1.,cos(6.*vein-.48*d+sin(d*.77)));
 vec3 wall = mix(vec3(.065,.065,.16),vec3(.015,.12,.19),flood);
 vec3 beam = mix(vec3(.77,.38,.18),vec3(.09,.83,.68),flood);
 wall += mix(vec3(.15,.042,.04),vec3(.02,.24,.22),flood) * (.59+ray+.24*bands);
 wall += (.18*lace + .08*rib + .16*cracks) * beam;
 wall += vec3(.06,.44,.41) * (.58+.42*wave) * (.22 + ray*.24 + lace*ray);
 wall += vec3(.15,.62,.57) * smoothstep(.77,1.,wave) * rib;
 ALBEDO = mix(wall,vec3(.035,.17,.24),smoothstep(10.,52.,length(VERTEX)*40.));
}
