shader_type spatial;
render_mode cull_disabled;
varying vec2 p;
void vertex(){p=VERTEX.xz;}
void fragment(){
 float x=abs(p.x);
 float side=fract((p.y+.51*x+.19*x*x)*4.);
 float vein=1.-smoothstep(.003,.025+fwidth(side),min(side,1.-side));
 float rib=1.-smoothstep(.006,.024+fwidth(x),x);
 float fleck=sin(p.y*124.+x*82.)*sin(p.y*56.-x*201.);
 vec3 leaf=mix(vec3(.018,.215,.093),vec3(.38,.68,.057),clamp(x*.54+.24+.21*sin(p.y*3.+x*6.)+.042*fleck,0.,1.));
 ALBEDO=mix(leaf,vec3(.69,.87,.21),max(rib*.95,vein*.47));
 ROUGHNESS=.57;
}
