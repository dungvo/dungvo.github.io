shader_type spatial;
render_mode cull_disabled;
varying vec2 p;
void vertex(){p=(MODEL_MATRIX*vec4(VERTEX,1.)).xz;}
float h(vec2 u){vec3 a=fract(vec3(u.xyx)*vec3(.1031,.103,.0973));a+=dot(a,a.yzx+33.33);return fract((a.x+a.y)*a.z);}
float grain(vec2 u){vec2 a=floor(u),f=fract(u);f=f*f*(3.-2.*f);return mix(mix(h(a),h(a+vec2(1.,0.)),f.x),mix(h(a+vec2(0.,1.)),h(a+1.),f.x),f.y);}
void fragment(){
 float ang=atan(p.y,p.x), d=length(p);
 float n=grain(p*.57), g=grain(p*4.);
 float radial=abs(sin(ang*7.+d*.043));
 float rim=d+radial*.98+.47*n;
 if(rim>24.7)discard;
 vec3 leaf=mix(vec3(.018,.096,.12),vec3(.084,.314,.168),n*.5+g*.28);
 leaf+=.04*(1.-smoothstep(0.,.051,radial));
 float ring=abs(d-13.);
 float street=min(min(abs(p.x-.42*sin(p.y*.64)),abs(p.y+.17*p.x+3.3)),min(abs(p.x+p.y*.85-2.1),ring));
 float space=min(street,d-5.2);
 vec2 u=p*vec2(1.25,1.65);
 u.x+=.5*mod(floor(u.y),2.);
 vec2 tile=abs(fract(u)-.5);
 float edge=smoothstep(.41,.49,max(tile.x,tile.y)+.015*g);
 vec3 road=mix(vec3(.13,.134,.119),vec3(.43,.287,.167),h(floor(u)))*(.74+.27*n+.23*g);
 road*=1.-.48*edge;
 ALBEDO=mix(road,leaf,smoothstep(1.12,1.92,space+.45*n));
 ROUGHNESS=.96;
}
