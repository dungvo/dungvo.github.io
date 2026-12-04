"""Bake wide-angle studies. First run stage.py -- moon /tmp/props --props under Blender.
python encounter.py /tmp/props /path/to/ABOedit2015-Video-Fire.webm moon tide cinder
The fireplace plate is credited in the gallery and in fire-sword.py.
"""
from pathlib import Path
import math,subprocess,sys
import numpy as np
from scipy.ndimage import gaussian_filter,map_coordinates
from PIL import Image,ImageFilter,ImageDraw
from finish import ROOT
import element_surges
W,H,FPS=768,432,30
Y,X=np.mgrid[:H,:W].astype(np.float32)
FOOT=354
rng=np.random.default_rng(43)
seeds=rng.uniform(size=(74,5))
def smooth(x):
    x=np.clip(x,0,1);return x*x*(3-2*x)
def phase(t,a,b):return smooth((t-a)/(b-a))
def point(x,y):return np.array((x,y),dtype=float)
def curve(a,c,b,u):return (1-u)**2*a+2*(1-u)*u*c+u*u*b
def pixels(a):return Image.fromarray(np.uint8(np.clip(a,0,255)))
def image(name):return Image.open(ROOT.parent/'media'/name).convert('RGBA')
def fit(im,w):return im.resize((w,round(w*im.height/im.width)),Image.Resampling.LANCZOS)
def crop_prop(p):
    im=Image.open(p).convert('RGBA');return im.crop(im.getbbox())
def stamp(bg,im,x,y):
    bg.paste(im,(round(x-im.width/2),round(y-im.height/2)),im)
def warp(src,sx,sy):
    return np.stack([map_coordinates(src[:,:,i],(sy,sx),order=1,mode='nearest',prefilter=False) for i in range(3)],axis=-1)
def room(kind):
    name={'cinder':'forge-interior','moon':'moon-village','tide':'cistern-waterworks'}[kind]
    im=image(name+'.webp').convert('RGB')
    # Fill the frame without stretching the painted architecture.
    scale=max(W/im.width,H/im.height);im=im.resize((round(im.width*scale),round(im.height*scale)),Image.Resampling.LANCZOS)
    left=(im.width-W)//2;top=(im.height-H)//2
    room=im.crop((left,top,left+W,top+H))
    if kind in ('moon','tide'):
        ruins=image('ruins.webp')
        block=ruins.crop((483,101,717,236)) if kind=='moon' else ruins.crop((3,153,237,236))
        block=fit(block,389 if kind=='moon' else 379)
        for offset in ([-15,359,733] if kind=='moon' else [-8]):
            room.paste(block,(offset,FOOT-13),block)
    return np.float32(room)*.90
def pose(name,index,w,h):
    im=image(name+'.webp');x=(index%4)*w;y=(index//4)*h
    return im.crop((x,y,x+w,y+h))
class Shot:
    def __init__(self,kind,props,footage):
        self.kind=kind;self.room=room(kind)
        self.bell=fit(crop_prop(props/'bell.png'),174)
        self.blades=[fit(crop_prop(props/f'blade-{i:02}.png'),76) for i in range(16)]
        self.idle=pose('heroes',0,192,168);self.run=[pose('hero-run',i,192,168) for i in range(4)]
        self.combo=[pose('an-combo',i,256,168) for i in range(6)]
        self.jump=pose('hero-states',0,192,168)
        self.plate=footage
        self.strikes={'moon':[2.02,2.42,2.82],'tide':[2.64],'cinder':[2.50]}[kind]
        self.target=point(505,248 if kind!='tide' else 264)
    def actor(self,t):
        x=145+109*phase(t,.18,1.06)+57*phase(t,1.67,2.06)-70*phase(t,3.15,3.8)
        lift=0
        if self.kind=='moon':lift=80*math.sin(math.pi*float(np.clip((t-2.87)/.9,0,1)))
        return point(x,FOOT-lift)
    def hero(self,t):
        x,y=self.actor(t)
        if self.kind=='moon' and 2.9<t<3.75:return self.jump,x-99,y-161
        if .22<t<1.00 or 3.24<t<3.73:
            return self.run[int((x-145)/21)%4],x-98,y-163
        stages=[(1.04,0),(1.25,1),(1.67,2),(1.82,3),(2.26,4),(2.69,5),(3.02,0)]
        if 1.04<=t<3.19:
            a,idx=next(s for s in reversed(stages) if s[0]<=t)
            im=self.combo[idx]
            if idx and t<a+.055:
                prev=self.combo[idx-1]
                im=Image.blend(prev,im,float(phase(t,a,a+.055)))
            return im,x-120,y-164+2*math.sin((t-1.04)*6)
        return self.idle,x-94,y-163+1.1*math.sin(t*3)
    def moon(self,im,t,j,behind):
        x,y=self.actor(t);a=t*2.5+j*2*math.pi/3;home=point(x+72*math.cos(a),y-99+30*math.sin(a))
        hit=self.strikes[j];start=hit-.62;end=hit+.74
        flying=start<=t<=end
        if behind != (not flying and math.sin(a)<0):return
        def flight(k):
            ax,ay=self.actor(k);theta=k*2.5+j*2*math.pi/3
            orbit=point(ax+72*math.cos(theta),ay-99+30*math.sin(theta))
            dest=self.target+point(3*j,-12*j)
            if k<start or k>end:return orbit
            if k<hit:
                hs=self.actor(start);th=start*2.5+j*2*math.pi/3
                base=hs+point(72*math.cos(th),-99+30*math.sin(th))
                return curve(base,base+point(78,-107+j*12),dest,phase(k,start,hit))
            return curve(dest,dest+point(34,64+j*8),orbit,phase(k,hit,end))
        loc=flight(t);d=flight(t+.012)-flight(t-.012)
        angle=-math.degrees(math.atan2(d[1],d[0]))
        blade=self.blades[int(t*9+j*3)%16]
        blade=blade.rotate(angle,Image.Resampling.BICUBIC,expand=True)
        # The sharpened tip meets the marked point at the instant of contact.
        offset=d/(np.linalg.norm(d)+.001)*24 if flying else point(0,0)
        stamp(im,blade,*(loc-offset))
    def draw(self,t, *, clean_plate=False):
        room=self.room

        im=pixels(room)
        ground=self.actor(t)[0];shadow=Image.new('RGBA',(W,H));d=ImageDraw.Draw(shadow)
        d.ellipse((ground-48,FOOT-3,ground+39,FOOT+6),fill=(8,13,21,98))
        d.ellipse((487,FOOT+1,636,FOOT+13),fill=(9,15,20,88));shadow=shadow.filter(ImageFilter.GaussianBlur(3));im.paste(shadow,mask=shadow.getchannel('A'))
        # Pivot the hanging bell about its suspension instead of sliding its base.
        wobble=sum(10*math.sin(17*max(0,t-h))*math.exp(-4*max(0,t-h)) for h in self.strikes)
        x,y=562,FOOT-8-self.bell.height
        # Draw the chain back to the roof.
        draw=ImageDraw.Draw(im)
        for yy in range(-4,round(y+5),9):
            draw.ellipse((x-2,yy,x+2,yy+11),outline=(87,81,66),width=2)
        panel=Image.new('RGBA',(260,320));panel.alpha_composite(self.bell,(130-self.bell.width//2,5))
        panel=panel.rotate(wobble,Image.Resampling.BICUBIC,center=(130,5));im.paste(panel,(x-130,y-5),panel)
        if self.kind=='moon':
            for j in range(3):self.moon(im,t,j,True)
        if self.kind=='tide' and not clean_plate:im=pixels(element_surges.water(np.float32(im),t))
        actor,hx,hy=self.hero(t);im.paste(actor,(round(hx),round(hy)),actor)
        if self.kind=='cinder' and not clean_plate:im=pixels(element_surges.fire(np.float32(im),t,self.actor,self.plate))
        if self.kind=='moon':
            for j in range(3):self.moon(im,t,j,False)
        if clean_plate:return im
        draw=ImageDraw.Draw(im,'RGBA')
        for j,hit in enumerate(self.strikes):
            age=t-hit
            if not 0<=age<.9:continue
            src=self.target+point(3*j,-12*j)
            if self.kind=='tide':src=point(504,306)
            for a,b,c,d,e in seeds[:40]:
                k=age-d*.13
                if not 0<k<.24+c*.5:continue
                vx=(a-.57)*(163 if self.kind=='tide' else 210);vy=-65-135*b
                px=src[0]+k*vx;py=src[1]+vy*k+215*k*k
                alpha=round(215*max(0,1-k/(.24+c*.5)))
                if self.kind=='tide':
                    draw.ellipse((px,py,px+2+e*3,py+3+e*3),fill=(99,169,177,alpha),outline=(214,245,234,alpha))
                else:draw.line((px-vx*.014,py-(vy+430*k)*.014,px,py),fill=(255,164+int(62*e),100,alpha),width=1+(e>.75))
        return im
def bake(shot):
    dest=ROOT/(shot.kind+('-surge' if shot.kind in ('tide','cinder') else '-wide')+'.mp4')
    cmd=['ffmpeg','-loglevel','error','-y','-f','rawvideo','-pix_fmt','rgb24','-s','768x432','-r','30','-i','-','-c:v','libx264','-threads','2','-crf','19','-pix_fmt','yuv420p','-movflags','+faststart',str(dest)]
    with subprocess.Popen(cmd,stdin=subprocess.PIPE) as proc:
        for n in range(150):
            im=shot.draw(n/FPS)
            if n=={'moon':64,'cinder':77,'tide':76}[shot.kind]:im.save(dest.with_suffix('.jpg'),quality=89)
            proc.stdin.write(im.tobytes())
        proc.stdin.close()
        if proc.wait():raise RuntimeError(dest)
if __name__=='__main__':
    props=Path(sys.argv[1]);footage=None
    for kind in sys.argv[3:]:
        if kind=='cinder':
            data=subprocess.check_output(['ffmpeg','-v','error','-i',sys.argv[2],'-vf','fps=30,scale=320:320','-frames:v','120','-f','rawvideo','-pix_fmt','rgb24','-'])
            footage=np.frombuffer(data,np.uint8).reshape(-1,320,320,3).astype('f')
        bake(Shot(kind,props,footage))
