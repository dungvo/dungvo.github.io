"""Room-scale elemental passes. Coordinates use the 768 x 432 encounter camera."""
import math
import numpy as np
from scipy.ndimage import gaussian_filter, map_coordinates
from PIL import Image, ImageDraw, ImageFilter

Y,X=np.mgrid[:432,:768].astype('f')
rng=np.random.default_rng(917)
noise=rng.normal(size=(256,256)).astype('f')
noise=gaussian_filter(noise,1.6,mode='wrap')
noise/=noise.std()
drops=rng.uniform(size=(260,6))
def field(x,y):
    return map_coordinates(noise,(y,x),order=1,mode='grid-wrap',prefilter=False)
def smooth(a,b,x):
    v=np.clip((x-a)/(b-a),0,1)
    return v*v*(3-2*v)
def sample(a,x,y):
    return np.stack([map_coordinates(a[:,:,i],(y,x),order=1,mode='nearest') for i in range(3)],axis=-1)
def pic(a):return Image.fromarray(np.uint8(np.clip(a,0,255)))
def fire(bg,t,actor,plates):
    if t<.9 or t>4.48:return bg
    burst=smooth(1.65,2.28,t);impact=smooth(2.22,2.59,t)
    fade=1-smooth(3.04,4.48,t)
    # Follow the lifted blade during gathering. The sustained jet then feeds
    # a rising plume at the bell; these have independent directions of flow.
    origin=actor(min(t,1.86))
    x0=origin[0]+13+47*burst;y0=origin[1]-111-25*math.sin(math.pi*smooth(1.02,1.78,t))
    head=x0+43+burst*(563-x0-43)
    u=(X-x0)/max(24,head-x0)
    n=field(X*.084-t*21,Y*.105+t*8)
    twist=field(X*.19-t*51+2*n,Y*.20+t*13)
    fine=field(X*.45-t*93+3*twist,Y*.42+t*29)
    center=y0-38*np.sin(np.pi*np.clip(u,0,1))+11*n*burst
    along=smooth(-.07,.08,u)*(1-smooth(.85,1.13,u))
    height=(20+39*np.clip(u,0,1)+18*burst)*(.75+.25*fade)
    jet=(1-abs(Y-center)/(height+1)+.27*n+.14*twist+.05*fine)*along
    jet=np.maximum(0,jet)*smooth(.9,1.64,t)*(1-smooth(2.93,3.65,t))
    rise=(285-Y)/157
    eddy=field(X*.116+2*np.sin(rise*7),Y*.079+t*32)
    detail=field(X*.32+eddy*3,Y*.19+t*63)
    drift=552+rise*(20+10*eddy)+18*np.sin(rise*4+t*3)
    plume=(1-abs(X-drift)/(70-26*np.clip(rise,0,1.2))-.68*rise+.29*eddy+.13*detail)
    plume=np.maximum(0,plume)*smooth(-.38,-.03,rise)*(1-smooth(.89,1.48,rise))*impact*fade
    # Break the hot core into folds of cooler gas; preserve thin amber rims.
    folds=np.exp(-((twist+.58*n+.33*fine)/.35)**2)
    heat=np.clip(np.maximum(jet,plume)*(1-.28*folds),0,1.25)
    # Photographed microstructure is modulated by the flowing field, not
    # stretched into a sprite with a visible rectangular border.
    px=119+19*np.sin(u*7+rise*2.4+t*4)+4*twist
    py=205-41*np.clip((center-Y)/height,-.3,1.1)+detail*4
    plate=sample(plates[int(t*30)%len(plates)],px,py)
    heat=np.clip(heat*(.82+.24*plate[:,:,0]/255),0,1.15)
    mask=smooth(.03,.30,heat)
    color=np.stack((np.clip(heat*670,0,255),np.clip(heat**1.35*368,0,252),np.clip(heat**2.9*243,0,223)),axis=-1)
    glow=gaussian_filter(heat,11)
    result=sample(bg,X+glow*(twist+np.sin(Y*.3+t*14))*2.4,Y+glow*n)
    smoke=np.exp(-((X-565-18*eddy)/70)**2-((Y-124+20*detail)/83)**2)*impact*fade*np.clip(.33+.16*eddy,0,.6)
    result=result*(1-smoke[:,:,None])+np.array([59,44,43])*smoke[:,:,None]
    result=result*(1-mask[:,:,None])+np.maximum(color,result)*mask[:,:,None]+glow[:,:,None]*[75,27,3]
    ground=np.exp(-((X-486)/155)**2-((Y-363)/21)**2)*burst*fade
    result+=ground[:,:,None]*[39,13,2]
    im=pic(result);d=ImageDraw.Draw(im,'RGBA')
    for seed,side,vel,life,sz,off in drops[:110]:
        k=(t*(.7+vel*.8)+seed)%1
        if impact*fade<.02:break
        x=550+(side-.47)*(65+145*k)+13*math.sin(k*6+off*8);y=257-k*(70+135*life)
        alpha=int(230*impact*fade*math.sin(k*math.pi))
        d.line((x,y,x-(side-.5)*4,y+2+sz*3),fill=(255,159+int(71*sz),81,alpha),width=1+int(sz>.65))
    return np.asarray(im)
def bezier(a,b,c,d):
    u=np.linspace(0,1,26)[:,None];return (1-u)**3*a+3*(1-u)**2*u*b+3*(1-u)*u*u*c+u**3*d
# Side silhouette of a plunging breaker. The hollow under the lip is part
# of the silhouette, so backgrounds and the bell remain visible through it.
def water(bg,t):
    if not 1.03<t<4.65:return bg
    build=smooth(1.03,2.33,t);hit=smooth(2.47,2.92,t);fall=smooth(2.82,4.17,t)
    amp=build*(1-fall)
    travel=smooth(1.32,2.89,t);cx=330+220*travel
    height=15+144*amp;width=44+162*build
    u=(X-cx)/width;v=(351-Y)/height
    curves=[
        [(-1.24,0),(-.83,.06),(-.67,.32),(-.44,.61)],
        [(-.44,.61),(-.19,1.02),(.14,1.26),(.39,1.03)],
        [(.39,1.03),(.55,.89),(.54,.58),(.42,.53)],
        [(.42,.53),(.50,.83),(.22,.92),(.13,.69)],
        [(.13,.69),(-.02,.42),(.19,.10),(.72,.03)],
        [(.72,.03),(.53,-.13),(-.52,-.14),(-1.24,0)]]
    contour=np.concatenate([bezier(*np.array(seg)) for seg in curves])
    px=cx+contour[:,0]*width;py=351-contour[:,1]*height
    crown=np.clip(contour[:,1],0,1)
    px+=np.sin(contour[:,1]*15+t*5)*3*amp
    py+=amp*crown*(2.7*np.sin(px*.19+t*8)+1.4*np.sin(px*.41-t*7))
    silhouette=Image.new('L',(768,432));ImageDraw.Draw(silhouette).polygon(list(zip(px,py)),fill=255)
    mask=np.asarray(silhouette.filter(ImageFilter.GaussianBlur(1.1)),dtype='f')/255
    mask*=float(build*(1-smooth(3.78,4.37,t)))
    # Coordinates tangent to the overturning crest carry striations, bubbles
    # and the reflection upwards instead of sliding the texture horizontally.
    flow=u+.56*v-.24*v*v
    n=field(flow*33-t*13,v*12+t*4);fine=field(flow*88+3*n-t*25,v*29+t*6)
    curl=np.arctan2(v-.79,u-.23)
    normal=np.sin(flow*30+n*1.3+2*curl)
    refract=sample(bg,X+(13*normal+9*n)*mask,Y+(17*np.cos(curl)+10*fine)*mask)
    flank=np.exp(-((flow+.14)/.42)**2)
    skin=np.clip(.28+.50*v+.11*n+.10*normal,0,1)
    liquid=np.stack((12+69*skin,71+109*skin,89+117*skin),axis=-1)
    liquid=.66*liquid+.34*refract
    vein=np.exp(-((np.sin(flow*43+2*n+curl*1.7))/.25)**2)*(.28+.72*skin)*flank
    liquid+=vein[:,:,None]*[35,45,42]
    result=bg*(1-mask[:,:,None])+liquid*mask[:,:,None]
    # Fractured foam rim, entrained whitewater, then expanding wash.
    core=mask-gaussian_filter(mask,4)
    foam=np.clip(core*2.8,0,1)*np.clip(.62+.25*fine,0,1)*smooth(.03,.55,v)
    foam+=mask*np.clip((v-.75)*2.9+.27*n+.10*fine,0,.85)
    result+=foam[:,:,None]*[116,126,119]
    age=max(0,t-2.64)
    rr=np.hypot((X-553)*.71,(Y-351)*2.9)
    wash=(.5+.5*np.cos(rr*.33-age*22+n))**3*np.exp(-((rr-age*76)/(13+age*9))**2)*math.exp(-age*.96)*hit
    wake=np.exp(-((Y-354-3*n)/8.5)**2-((X-cx+18)/(width*.86))**4)*build*(1-smooth(3.45,4.52,t))
    lace=np.exp(-((fine+.38*n)/.31)**2)
    result+=wash[:,:,None]*[63,98,92]+(wake*(.18+.68*lace))[:,:,None]*[93,124,120]
    im=pic(result);d=ImageDraw.Draw(im,'RGBA')
    for seed,side,vel,life,sz,off in drops:
        birth=1.49+seed*1.76;k=t-birth
        if not 0<k<.37+.49*life:continue
        b=float(smooth(1.03,2.33,birth)*(1-smooth(2.82,4.17,birth)))
        ox=330+220*smooth(1.32,2.89,birth)+(.19+.26*off)*(44+162*smooth(1.03,2.33,birth))
        oy=351-(15+144*b)*(.90+.18*side)
        x=ox+(22+156*vel)*k;y=oy-(37+136*life)*k+208*k*k
        radius=.65+1.95*sz;alpha=int(200*b*(1-k/(.37+.49*life)))
        d.ellipse((x,y,x+radius*1.6,y+radius*2.4),fill=(171,225,221,alpha),outline=(230,246,234,alpha))
    return np.asarray(im)
