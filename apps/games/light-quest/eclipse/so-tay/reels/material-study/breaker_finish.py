"""Finish the 3-D breaker: shoreline, reflected light, impact mist and receding foam.
python breaker_finish.py PLATE_DIR RENDER_DIR
"""
from pathlib import Path
import sys,subprocess
import numpy as np
from PIL import Image,ImageFilter,ImageDraw
from scipy.ndimage import gaussian_filter
from element_surges import X,Y,field,smooth,sample
ROOT=Path(__file__).resolve().parent.parent
# Smaller spray becomes an illuminated veil; larger drops keep an elongated
# profile on ascent and round up near the top of their trajectory.
spray=np.random.default_rng(402).uniform(size=(290,6))
def crest_spray(image,t):
    draw=ImageDraw.Draw(image,'RGBA')
    for seed,depth,forward,lift,size,delay in spray:
        birth=2.09+1.35*seed;age=t-birth
        if age<=0 or age>.33+.46*delay:continue
        swell=smooth(1.07,2.48,birth)*(1-smooth(2.96,4.42,birth))
        x0=346+194*smooth(1.18,3.15,birth)+swell*(37+23*depth)
        y0=351-153*swell*(.85+.17*depth)
        vx=(forward-.22)*156;vy=-(24+lift*130)
        x=x0+vx*age;y=y0+vy*age+184*age**2
        alpha=int(185*swell*(1-age/(.33+.46*delay)))
        r=.45+size**2*1.5
        draw.ellipse((x,y,x+2*r,y+r*(1.8+abs(vy+368*age)*.006)),fill=(177,224,228,alpha))
    return image
def frame(plates,renders,n):
    t=n/30
    base=np.float32(Image.open(plates/f'plate-{n:03}.png').convert('RGB'))
    if t<=1.07 or t>4.93:return Image.fromarray(base.astype('uint8'))
    rendered=Image.open(renders/f'{n:03}.png').convert('RGB')
    # Suppress isolated path-tracing noise inside the water. Use the original
    # plate for untouched areas, lettering-free backgrounds and the near pier.
    raw=np.float32(rendered)
    median=np.float32(rendered.filter(ImageFilter.MedianFilter(3)))
    diff=gaussian_filter(np.abs(raw-base).max(axis=2),1)
    change=smooth(3,12,diff)
    clean=median*.87+raw*.13
    travel=smooth(1.18,3.15,t)
    cx=346+194*travel
    vx=X-cx
    # The lower edge merges optically with the pool. The near stone stays dry.
    join=350+3*np.sin(X*.061+t*2)+1.5*np.sin(X*.18)
    submerged=1-smooth(join-6,join+12,Y)
    start=smooth(1.07,1.32,t)
    finish=1-smooth(4.06,4.48,t)
    water=change*start*finish*submerged
    water*=1-(1-smooth(360,385,X))*smooth(332,353,Y)
    # Preserve locally refracted architecture in the thin flank, tapering
    # away near the white lip. Thickness and the ray-traced highlights stay
    # visible where the sheet folds back on itself.
    thick=np.clip((clean[:,:,1]-clean[:,:,0])/102,0,1)
    band=np.sin((X-cx)*.038+(Y-285)*.044-3*t)
    transmitted=sample(base,X+15*band+4*np.sin(Y*.18+t*3),Y-11*thick+3*np.cos(X*.11))
    clarity=(.31*thick*(1-smooth(150,224,clean.max(axis=2))))[:,:,None]
    clean=clean*(1-clarity)+(transmitted*[.78,1.04,1.11])*clarity
    a=base+(clean-base)*water[:,:,None]
    # Rolling bands in shallow water sample the local cistern. Foam strands
    # are opened by stretch and shear as the surge travels away from contact.
    age=max(0,t-2.64);impact=smooth(2.56,2.91,t)
    drain=1-smooth(3.74,4.93,t)
    radius=np.hypot((X-559)*.74,(Y-350)*2.8)
    n1=field(X*.10+3*np.sin(Y*.12),Y*.23-t*11)
    n2=field(X*.25+n1*1.6,Y*.62-t*14)
    waterline=np.exp(-((Y-352-2*n1)/(6+9*impact))**2)*np.exp(-(vx/(65+140*travel))**4)
    wake=waterline*smooth(1.29,2.61,t)*drain
    boundary=np.exp(-((radius-age*98)/(8+9*age))**2)*impact*drain
    wash=boundary*np.clip(.55+.43*np.cos(radius*.51-age*15+n1),0,1)
    pool=(wake*.61+wash*.70)*smooth(360,391,X)
    refracted=sample(base,X+pool*5*n1,Y+pool*(3*n2+2))
    a+=pool[:,:,None]*(refracted-base)
    cells=np.exp(-((n1+.33*n2)/.24)**2)
    a+=(pool*(.19+.75*cells))[:,:,None]*[101,133,129]
    # Turbulence tears the descending lip into bright threads and pockets of
    # aerated water. Their motion follows gravity and then flattens into wash.
    fall=smooth(2.52,3.06,t)*(1-smooth(3.44,4.15,t))
    tx=X-553-52*min(age,1.0);ty=Y-(232+111*smooth(2.7,3.7,t))
    eddy=field(tx*.049+ty*.014,ty*.055-t*15)
    fil=field(tx*.20+3.7*eddy,ty*.11-t*30)
    plume=np.exp(-((tx+12*eddy)/(31+37*age))**2-((ty+7*eddy)/43)**2)*fall
    lace=np.exp(-((fil+.32*eddy)/.38)**2)
    foam=np.clip(plume*(.23+.54*lace+.18*eddy),0,.86)
    a=a*(1-foam[:,:,None])+np.array([198,228,225])*foam[:,:,None]
    # Fine airborne mist peaks after the lip hits. Moving impressions of the
    # metal remain visible behind the spray.
    veil=np.exp(-((X-565-age*21)/46)**2-((Y-267+age*14)/45)**2)
    mist=veil*impact*np.exp(-3*age)*np.clip(.50+.24*n1+.13*n2,0,1)
    a+=mist[:,:,None]*[64,70,67]
    return crest_spray(Image.fromarray(np.uint8(np.clip(a,0,255))),t)
if __name__=='__main__':
    plates,renders=map(Path,sys.argv[1:3])
    dest=ROOT/'tide-breaker.mp4'
    with subprocess.Popen(['ffmpeg','-v','error','-y','-f','rawvideo','-pix_fmt','rgb24','-s','768x432','-r','30','-i','-','-vf','hqdn3d=1.3:1.3:1.8:1.8','-c:v','libx264','-threads','2','-crf','19','-pix_fmt','yuv420p','-movflags','+faststart',str(dest)],stdin=subprocess.PIPE) as proc:
        for n in range(150):
            im=frame(plates,renders,n)
            if n==76:im.save(dest.with_suffix('.jpg'),quality=90)
            proc.stdin.write(im.tobytes())
        proc.stdin.close()
        if proc.wait():raise RuntimeError(dest)
