shader_type spatial;
uniform vec3 walker;
uniform float body_size;
uniform bool foliage=false;
varying vec3 world;
varying vec2 grain;
void vertex(){
 world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
 grain=UV*vec2(3.14159*length(MODEL_MATRIX[0].xyz),length(MODEL_MATRIX[1].xyz));
}
void fragment(){
 vec3 line=walker-CAMERA_POSITION_WORLD;
 float along=clamp(dot(world-CAMERA_POSITION_WORLD,line)/max(.001,dot(line,line)),0.,1.);
 float gap=length(world-CAMERA_POSITION_WORLD-along*line);
 float width=body_size*mix(.18,1.32,along);
 float pattern=fract(dot(floor(FRAGCOORD.xy),vec2(.75488,.56984)));
 if(along<1. && pattern>smoothstep(width*.65,width,gap))discard;
 float ridge=grain.x*10.+1.2*sin(grain.y*1.6+grain.x)+.5*sin(grain.y*4.);
 float detail=1.-smoothstep(.04,.37,length(fwidth(grain)));
 float split=pow(.5+.5*cos(ridge),5.);
 float grain_wave=ridge*3.3+sin(grain.y*3.7+ridge*.71)+.24*cos(grain.y*5.7);
 float grooves=pow(.5+.5*sin(grain_wave),12.);
 float fine=1.-smoothstep(.012,.062,length(fwidth(grain)));
 float fiber=(sin(grain_wave*3.+sin(grain.y*11.))*.065-grooves*.32)*fine;
 vec3 timber=mix(vec3(.23,.105,.064),vec3(.56,.302,.155),.52+.18*sin(ridge*.4)+detail*(fiber-split*.46));
 vec3 moss=vec3(.21,.30,.09);
 vec3 color=mix(moss,timber,smoothstep(.0,.52,world.y+sin(ridge*.35)*.13));
 ALBEDO=foliage?COLOR.rgb:(OUTPUT_IS_SRGB?color:pow(color,vec3(2.2)));
 ROUGHNESS=.94;
}
