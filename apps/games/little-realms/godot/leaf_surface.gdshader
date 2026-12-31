shader_type spatial;
render_mode unshaded,cull_disabled;
varying vec3 p;
void vertex(){p=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;}
float h(vec2 v){vec3 q=fract(vec3(v.xyx)*.1031);q+=dot(q,q.yzx+33.33);return fract((q.x+q.y)*q.z);}
float n(vec2 v){vec2 i=floor(v),f=fract(v);f=f*f*(3.-2.*f);return mix(mix(h(i),h(i+vec2(1,0)),f.x),mix(h(i+vec2(0,1)),h(i+1.),f.x),f.y);}
void fragment(){
 vec2 q=p.xz;
 float pixel=max(length(dFdx(q)),length(dFdy(q)));
 float detail=1.-smoothstep(.025,.26,pixel);
 float broad=n(q*.42);
 float fibers=n(vec2(q.x*3.7,q.y*.85));
 float fine=n(q*8.2);
 ALBEDO=COLOR.rgb*(.88+.18*broad+(.11*(fibers-.5)+.09*(fine-.5))*detail);
}
