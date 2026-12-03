"""Bake the two material studies. Requires Pillow, NumPy, SciPy and ffmpeg."""
from pathlib import Path
import subprocess
import sys

import numpy as np
from PIL import Image, ImageDraw, ImageFilter
from scipy.ndimage import map_coordinates, gaussian_filter

ROOT = Path(__file__).resolve().parent
MEDIA = ROOT.parent / "media"
W, H, FPS, SECONDS = 768, 432, 30, 6
Y, X = np.mgrid[:H,:W].astype(np.float32)
rng = np.random.default_rng(29)
# Periodic noise and periodic advection keep both ends of each film continuous.
grain = gaussian_filter(rng.normal(size=(128,128)), 2.0, mode="wrap").astype('f')
grain /= grain.std()
sparks = rng.random((72, 5))
def noise(x,y):
    return map_coordinates(grain,(y,x),order=1,mode="grid-wrap",prefilter=False)
def rgb(values):
    return np.array(values,dtype='f')
def grade(a):
    return np.uint8(np.clip(a,0,255))
def sample(bg,x,y):
    return np.stack([map_coordinates(bg[:,:,i],(y,x),order=1,mode="nearest",prefilter=False) for i in range(3)],axis=-1)
def blend(a,b,f):
    return a+(b-a)*np.clip(f,0,1)[:,:,None]
def scene(name):
    source=Image.open(MEDIA/name).convert("RGB")
    return np.asarray(source.resize((W,H),Image.Resampling.LANCZOS),dtype='f')
def motes(im,t,origin):
    draw=ImageDraw.Draw(im,'RGBA')
    for delay,dx,dy,vel,size in sparks:
        u=(t/SECONDS*(1+int(vel*3))+delay)%1
        x=origin[0]+(dx-.5)*86+(dx-.32)*96*u+np.sin(u*8+dy*9)*12*u
        y=origin[1]-(46+dy*180)*u
        alpha=int(210*np.sin(np.pi*u)**.65)
        draw.line((x,y,x+1.3*u,y+1.2+size*2),fill=(255,166+int(size*63),98,alpha),width=1+int(size>.9))
    return im
def forge(t,bg):
    phase=t/SECONDS*2*np.pi
    # The furnace mouth in the authored background sits at 88% width / 48% height.
    x0,y0=W*.878,H*.49
    dx=X-x0
    h=(y0-Y)/82
    gust=np.sin(phase*2+h*4)*4+np.sin(phase*3+h*6)*2
    n=noise(X*.19,Y*.19+t/SECONDS*128)
    warp=noise(X*.083+4*np.cos(phase),Y*.083+t/SECONDS*128)
    hot=np.exp(-(dx/86)**2-((Y-y0+58)/95)**2)
    a=sample(bg,X+hot*(warp*1.9+n*.65),Y+hot*warp*.7)
    # Individual fuel jets stretch and fold at different heights. Domain warp
    # keeps the hot ridges filamentary as pockets of cooler air enter the plume.
    shear=noise(X*.38+warp*2.8,Y*.17+t/SECONDS*128)
    fine=noise(X*.79+shear*2,Y*.48+t/SECONDS*256)
    heat=np.zeros_like(X)
    for j,(offset,height,width) in enumerate([(-31,.63,12),(-17,1.08,13),(-4,.78,14),(9,1.27,14),(24,.87,13),(35,.49,9)]):
        lift=height*(.85+.2*np.sin(phase*(2+j%2)+j))
        drift=offset+np.sin(h*7-phase*2+j)*h*9+(warp*8+shear*4)*np.maximum(0,h)
        taper=np.clip(1-h/(lift+.18),.04,1)
        body=np.exp(-((dx-drift)/(width*taper**.48+1))**2)*np.clip((lift-h)*2.8+.19*shear+.10*fine,0,1)
        heat=np.maximum(heat,body)
    heat=np.clip(heat*(.75+.20*shear+.12*fine),0,1)*np.clip((y0+3-Y)/7,0,1)
    smoke=np.clip((warp+.5)*.24,0,.45)*np.exp(-((dx-7)/49)**2-((h-1.05)/.75)**2)
    a=blend(a,rgb([40,36,43]),smoke)
    fire=np.stack([np.minimum(255,heat*590),np.minimum(252,heat**1.35*460),np.minimum(213,heat**2.8*310)],axis=-1)
    a=np.maximum(a,fire)+heat[:,:,None]*rgb([18,7,0])
    glow=gaussian_filter(heat,8)
    a+=glow[:,:,None]*rgb([72,27,5])
    # Reflected light falls across the stone rather than following the plume.
    a+=np.exp(-((dx+17)/112)**2-((Y-y0-91)/20)**2)[:,:,None]*rgb([18,7,1])*(1+.26*np.sin(phase*5))
    im=motes(Image.fromarray(grade(a)),t,(x0,y0-5))
    # Frame the furnace and anvil closely enough to read the material on a phone.
    return im.crop((365,50,765,275)).resize((W,H),Image.Resampling.LANCZOS)
def tide(t,bg):
    phase=t/SECONDS*2*np.pi
    u=t/SECONDS
    travel=np.clip((u-.15)/.68,0,1)
    ease=travel*travel*(3-2*travel)
    cx=W*(.24+.47*ease)
    cy=H*(.55-.16*np.sin(ease*np.pi))
    dx=X-cx;dy=Y-cy
    ang=np.arctan2(dy,dx);r=np.hypot(dx,dy)
    pulse=np.sin(np.pi*u)**.78
    radius=(52+18*np.cos(ang-phase)+12*np.sin(ang*2+phase))* (.48+.52*pulse)
    wiggle=noise(X*.18+3*np.cos(phase),Y*.18+4*np.sin(phase))
    distance=r-radius-wiggle*3.4
    arc=np.clip((.55+.55*np.cos(ang+.9-phase))**2,0,1)
    mass=np.exp(-(distance/(4+17*arc))**2)*pulse*arc
    skirt=np.exp(-((distance+10)/23)**2)*arc*pulse
    nx=dx/(r+1);ny=dy/(r+1)
    a=sample(bg,X+(nx*13-ny*8)*mass,Y+(ny*12+nx*8)*mass)
    a=blend(a,rgb([10,70,83]),skirt*.62)
    glint=np.exp(-((distance+2)/1.45)**2)*(.3+.7*arc)*pulse
    foam=np.exp(-((distance-2)/4.5)**2)*np.clip(wiggle*.62+.36,0,1)*pulse
    a+=(mass*.32+glint*arc*.78+foam*arc*.85)[:,:,None]*rgb([142,214,219])
    # Refract a tapered sheet of water trailing the twisting head.
    back=(cx-X)/max(1,155*pulse)
    in_sheet=np.clip(back*14,0,1)*np.clip((1-back)*7,0,1)*pulse
    spine=cy+19+40*np.sin(back*4.5-phase*.55)*np.sin(np.pi*np.clip(back,0,1))
    thickness=5+17*(1-np.clip(back,0,1))
    cross=(Y-spine-wiggle*2.4)/thickness
    membrane=np.exp(-cross**4)*in_sheet
    behind=sample(bg,X+12*np.sin(cross*2+back*5),Y+cross*9+wiggle*3)
    a=blend(a,behind*rgb([.77,1.05,1.14]),membrane*.88)
    folded=np.exp(-((np.abs(cross)-.86)/.17)**2)*in_sheet
    a+=folded[:,:,None]*rgb([100,171,177])*(.52+.22*np.cos(back*15+phase*3))[:,:,None]
    # A second rippled caustic is projected onto the cistern water beneath the cast.
    rip=np.sin((Y-cy)*1.6+wiggle*3+phase*4)
    caustic=np.exp(-((X-cx)/80)**2-((Y-H*.8)/20)**2)*np.maximum(0,rip)**4*pulse
    a+=caustic[:,:,None]*rgb([23,58,65])
    im=Image.fromarray(grade(a))
    draw=ImageDraw.Draw(im,'RGBA')
    for delay,spread,dist,vel,size in sparks[:52]:
        k=(u*3+delay)%1
        theta=phase+spread*4.8
        radius=(57+dist*30+40*k)*pulse
        px=cx+np.cos(theta)*radius;py=cy+np.sin(theta)*radius+17*k*k
        al=int(195*pulse*np.sin(np.pi*k))
        draw.ellipse((px,py,px+1+size*2,py+2+size*2),fill=(166,232,232,al))
    # Character is anchored to a fixed projected footline throughout casting.
    cast=0 if u<.12 or u>.90 else 1 if u<.25 else 2 if u<.36 else 3
    sprite=hero_frames[cast]
    im.paste(sprite,(6,207),sprite)
    return im
def render(name,fn,bg):
    with subprocess.Popen(['ffmpeg','-loglevel','error','-y','-f','rawvideo','-pix_fmt','rgb24','-s',f'{W}x{H}','-r',str(FPS),'-i','-','-an','-c:v','libx264','-threads','2','-preset','fast','-crf','20','-pix_fmt','yuv420p','-movflags','+faststart',str(ROOT/(name+'.mp4'))],stdin=subprocess.PIPE) as proc:
        for i in range(FPS*SECONDS):
            frame=fn(i/FPS,bg)
            if i==72:frame.save(ROOT/(name+'.jpg'),quality=88)
            proc.stdin.write(frame.tobytes())
        proc.stdin.close()
        if proc.wait():raise RuntimeError(name)
if __name__=='__main__':
    atlas=Image.open(MEDIA/'an-combo.webp').convert('RGBA')
    hero_frames=[atlas.crop((i*256,0,(i+1)*256,168)).resize((171,112),Image.Resampling.LANCZOS) for i in range(4)]
    if 'forge' in sys.argv:render('forge',forge,scene('forge-interior.webp'))
    if 'tide' in sys.argv:render('tide',tide,scene('cistern-waterworks.webp'))
