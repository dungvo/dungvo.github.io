"""Bake Hỏa tức. Usage: python fire-sword.py /path/to/ABOedit2015-Video-Fire.webm
Source plate: BrillLyle, CC0, https://commons.wikimedia.org/wiki/File:ABOedit2015-Video-Fire.webm
"""
import subprocess,sys
from PIL import Image
import numpy as np
from render import W,H,X,Y,ROOT,MEDIA,scene,grade,rgb,sample,blend,render,gaussian_filter
# Keep the moving flame and suppress static stonework with a warm luminance key.
raw=subprocess.check_output(['ffmpeg','-v','error','-i',sys.argv[1],'-vf','fps=30,scale=320:320','-pix_fmt','rgb24','-f','rawvideo','-'])
plates=np.frombuffer(raw,dtype=np.uint8).reshape(-1,320,320,3)
atlas=Image.open(MEDIA/'an-combo.webp').convert('RGBA')
poses=[atlas.crop((i*256,0,(i+1)*256,168)).resize((219,144),Image.Resampling.LANCZOS) for i in range(4)]
def cast(t,bg):
    # Gather at the blade, release the tongue outward, then let embers decay.
    f=t/6
    power=np.sin(np.pi*f)**1.1
    u=np.clip((f-.18)/.71,0,1)
    flight=u*u*(3-2*u)
    tip=226+flight*395
    width=45+flight*150
    z=(X-tip)/width
    crest=240-54*np.sin(flight*np.pi)-16*z+24*z*z
    height=28+64*power*(1+.4*np.sin(3*z))
    v=(crest-Y)/height
    mask=np.exp(-((z+.46)/.71)**4)*np.clip(1.05-np.maximum(0,-v)*6,0,1)*np.clip(1.58-v,0,1)*power
    sx=116+19*np.sin(z*2.7+v*.8)+4*np.sin(6*v+8*f+z*5)
    sy=203-v*59+z*8
    plate=sample(plates[min(round(t*30),len(plates)-1)].astype('f'),sx,sy)
    glow=np.clip((plate[:,:,0]-129)/105,0,1)*mask
    a=sample(bg,X+glow*np.sin(Y*.24+8*t)*3,Y-glow*2)
    # A continuous hot edge connects pockets of photographed flame along the
    # sweep. Cross sections narrow to both ends of the curved blade.
    along=(X-tip)/(width*.94)
    taper=np.maximum(0,1-along**2)
    axis=crest-19-23*taper
    cross=(Y-axis)/(1+12*taper)
    ribbon=np.exp(-cross**2*1.6)*taper*power
    flux=.42+.58*np.clip((plate[:,:,0]-65)/155,0,1)
    glow=np.maximum(glow,ribbon*.48)
    a+=gaussian_filter(glow,9)[:,:,None]*rgb([130,55,10])
    a+=ribbon[:,:,None]*flux[:,:,None]*rgb([242,119,35])
    a+=np.exp(-cross**2*12)[:,:,None]*(taper*power*flux)[:,:,None]*rgb([110,94,47])
    a=blend(a,np.maximum(a,plate*rgb([1.17,.96,.71])),glow)
    reflection=np.exp(-((X-tip+20)/(78+width*.36))**2-((Y-314)/16)**2)*power
    a+=reflection[:,:,None]*rgb([33,12,2])
    im=Image.fromarray(grade(a))
    # Pose timing follows charge, swing, extension, recovery.
    stage=0 if f<.09 or f>.93 else 1 if f<.20 or f>.85 else 2 if f<.31 or f>.77 else 3
    sprite=poses[stage]
    im.paste(sprite,(37,181),sprite)
    return im
render('cinder',cast,scene('forge-interior.webp')*.82)
