"""Bake the directed duel. Render props with stage.py -- moon PROPS --props --duel,
then python duel.py PROPS. Frame and sound cues use the same clock (seconds)."""
import sys, math, subprocess, tempfile, wave
from pathlib import Path
import numpy as np
from PIL import Image,ImageDraw,ImageFilter,ImageOps
from scipy.ndimage import gaussian_filter
from encounter import Shot,ROOT,pose,fit,crop_prop
W,H,FPS=768,432,30
GROUND=347
END=34
rng=np.random.default_rng(128)
flecks=rng.random((150,6))
def smooth(x):
    q=max(0.,min(1.,x));return q*q*(3-2*q)
def track(t,keys):
    for (a,x),(b,y) in zip(keys,keys[1:]):
        if t<b:return x+(y-x)*smooth((t-a)/(b-a))
    return keys[-1][1]
def leap(t,a,b,h):
    q=(t-a)/(b-a);return 4*h*q*(1-q) if 0<q<1 else 0
def pulse(t,a,span):
    return math.sin(math.pi*(t-a)/span)**2 if a<t<a+span else 0.
hero_keys=[(0,122),(.7,142),(1.7,310),(2.1,349),(2.6,322),(3.0,360),(3.48,326),(4,190),(4.55,135),(5.42,210),(6.35,287),(7.12,392),(7.58,493),(8.25,521),(9.1,461),(9.6,427),(10.28,520),(10.8,571),(11.7,535),(12.5,437),(13.6,442),(14.4,534),(15.1,584),(16.4,505),(17.2,394),(17.8,307),(18.8,250),(19.7,281),(20.8,353),(21.55,309),(22.25,202),(23.1,169),(24.1,265),(24.8,370),(25.5,443),(26.3,506),(27.3,569),(28.05,531),(29.05,412),(29.9,361),(30.6,318),(31.3,291),(32.05,310),(33.99,306)]
boss_keys=[(0,674),(.58,634),(1.5,501),(1.91,422),(2.27,477),(2.69,556),(3.07,463),(3.71,301),(4.2,246),(4.63,367),(5.3,535),(5.87,494),(6.47,365),(6.9,275),(7.38,232),(8,193),(8.8,237),(9.4,318),(10.0,254),(10.64,330),(11.16,409),(11.78,349),(12.61,228),(13.28,191),(14.23,298),(14.83,379),(15.38,334),(16.12,256),(16.76,324),(17.38,473),(18.16,554),(18.95,617),(19.91,577),(20.65,477),(21.23,535),(21.89,615),(22.43,544),(23.14,477),(23.85,407),(24.5,292),(25.15,225),(25.98,337),(26.74,406),(27.44,349),(28.08,250),(28.8,328),(29.46,512),(30.13,587),(30.98,536),(31.65,560),(32.2,603),(33.99,611)]
hero_jumps=[(2.92,3.94,102),(6.52,7.54,118),(11.54,12.54,105),(14.0,15.02,119),(17.18,18.10,116),(23.72,24.78,117),(25.56,26.56,109),(28.7,29.8,134)]
boss_jumps=[(2.0,2.72,74),(4.17,5.35,100),(5.48,6.92,142),(9.36,10.20,81),(14.67,15.62,104),(16.66,18.12,145),(21.1,21.94,83),(23.08,24.54,134),(25.02,26.08,83),(28.05,29.51,155)]
def hero(t):return track(t,hero_keys),GROUND-sum(leap(t,*j) for j in hero_jumps)
def boss(t):return track(t,boss_keys),GROUND-8-sum(leap(t,*j) for j in boss_jumps)-4*math.sin(t*3)
def spline(a,b,c,u):
    return ((1-u)**2*a[0]+2*u*(1-u)*b[0]+u*u*c[0],(1-u)**2*a[1]+2*u*(1-u)*b[1]+u*u*c[1])
def stamp(im,sprite,x,y):
    im.paste(sprite,(round(x-sprite.width/2),round(y-sprite.height/2)),sprite)
def fade(im,k):
    if k>=.995:return im
    sub=im.copy();sub.putalpha(sub.getchannel('A').point(lambda a:int(a*max(0,k))));return sub
def crop_frame(im,x,y,w,h):return im.crop((x,y,x+w,y+h))
def read_layers(kind,props):
    name='breaker' if kind=='tide' else 'surge'
    raw=subprocess.check_output(['ffmpeg','-v','error','-i',str(ROOT/(kind+'-'+name+'.mp4')),'-pix_fmt','rgb24','-f','rawvideo','-'])
    rgb=np.frombuffer(raw,np.uint8).reshape(-1,H,W,3)
    base=Shot(kind,props,None);out=[]
    bounds=(273,82,705,396);x,y,r,b=bounds
    for n in range(36,132,2):
        ref=np.float32(base.draw(n/30,clean_plate=True))[y:b,x:r]
        fg=np.float32(rgb[n,y:b,x:r])
        delta=abs(fg-ref).max(axis=2)
        alpha=np.clip((delta-14)/50,0,1)
        foreground=np.clip(ref+(fg-ref)/np.maximum(.025,alpha[:,:,None]),0,255)
        out.append(Image.fromarray(np.uint8(np.dstack((foreground,255*alpha)))))
    return out
class Arena:
    def __init__(self,props):
        self.fx={k:read_layers(k,props) for k in ('cinder','tide')}
        self.shell=fit(crop_prop(props/'shell.png'),152)
        self.clapper=fit(crop_prop(props/'clapper.png'),33)
        self.blade=[fit(crop_prop(props/f'blade-{i:02}.png'),52) for i in range(16)]
        self.run=[pose('hero-run',i,192,168) for i in range(4)]
        self.idle=pose('heroes',0,192,168);self.dash=pose('hero-states',1,192,168)
        self.air=pose('hero-states',0,192,168)
        self.combo=[pose('an-combo',i,256,168) for i in range(6)]
        self.ink=[[pose('combat-ink',j*4+i,192,192) for i in range(4)] for j in range(4)]
        self.background=ImageOps.fit(Image.open(ROOT.parent/'media/cistern-waterworks.webp').convert('RGB'),(W,H))
        bridge=fit(pose('ruins',0,720,480).crop((483,101,717,236)),395)
        for x in [-17,367,750]:self.background.paste(bridge,(x,GROUND-14),bridge)
    def layer(self,im,kind,age,duration,source,target,opacity=1):
        if not 0<age<duration:return
        seq=self.fx[kind];k=(len(seq)-1)*age/duration;j=int(k)
        frame=Image.blend(seq[j],seq[min(j+1,len(seq)-1)],k-j)
        scale=max(.65,min(1.85,abs(target-source)/205))
        surf=frame.resize((int(432*scale),int(314*min(1.15,scale))),Image.Resampling.BILINEAR)
        if target<source:surf=ImageOps.mirror(surf)
        left=source-77*scale if target>=source else source-(432-77)*scale
        top=GROUND-(354-82)*min(1.15,scale)
        surf=fade(surf,opacity);im.paste(surf,(round(left),round(top)),surf)
    def ink_fx(self,im,row,x,y,size,u,face=1):
        if not 0<=u<1:return
        v=u*3;i=int(v);s=Image.blend(self.ink[row][i],self.ink[row][min(3,i+1)],v-i)
        s=fit(s,size)
        if face<0:s=ImageOps.mirror(s)
        stamp(im,fade(s,min(1,(1-u)*4)),x,y)
    def moons(self,im,t):
        if not 7.05<t<11.3:return
        for j in range(3):
            hit=8.62+j*.43
            def path(k):
                x,y=hero(k);a=k*3+j*2.094;orbit=(x+63*math.cos(a),y-79+27*math.sin(a))
                bx,by=boss(hit);end=(bx+49,by-54-j*7)
                if hit-.60<=k<hit:
                    sx,sy=hero(hit-.60);return spline((sx,sy-78),(sx-40,sy-213),end,smooth((k-hit+.6)/.6))
                if hit<=k<hit+.73:return spline(end,(bx-85,by+5),orbit,smooth((k-hit)/.73))
                return orbit
            x,y=path(t);xx,yy=path(t-.018);a=-math.degrees(math.atan2(y-yy,x-xx))
            sprite=self.blade[int(15*t+j*4)%16].rotate(a,Image.Resampling.BICUBIC,expand=True)
            for d in [3,2,1,0]:
                stamp(im,fade(sprite,(.08 if d else 1)*min(1,(11.3-t)*4,(t-7.05)*4)),*path(t-.025*d))
            self.ink_fx(im,1,*path(hit),87,(t-hit)/.27)
    def hero_body(self,im,t):
        x,y=hero(t);bx,_=boss(t);face=1 if bx>x else -1
        moving=abs(hero(t+.02)[0]-hero(t-.02)[0])>1.5
        dash=any(a<t<b for a,b in [(3.52,3.98),(7.14,7.57),(10.1,10.59),(21.7,22.24),(27.48,28.03)])
        casting=next((s for s in [1.66,2.28,2.74,7.35,10.93,13.15,18.40,29.90,31.24] if 0<t-s<.78),None)
        if casting is not None:
            u=(t-casting)/.78;s=self.combo[min(5,int(u*6))]
        elif dash:s=self.dash
        elif y<GROUND-3:s=self.air
        elif moving:s=self.run[int(x/16)%4]
        else:s=self.idle
        if face<0:s=ImageOps.mirror(s)
        s=fit(s,round(s.width*.79))
        if dash:
            for i in [3,2,1]:
                px,py=hero(t-i*.031);stamp(im,fade(s,.07+i*.025),px,py-63)
        stamp(im,s,x,y-64)
        for j,start in enumerate((1.78,2.39,2.85)):
            self.ink_fx(im,0,x+face*50,y-65,115+j*17,(t-start)/.29,face)
    def bell(self,im,t):
        x,y=boss(t);vx=(boss(t+.03)[0]-boss(t-.03)[0])/.06
        sweep=math.sin((t-3.05)*6)*pulse(t,2.85,1.03)
        strike=sum(math.sin((t-k)*19)*math.exp(-4*(t-k)) for k in IMPACTS if 0<t-k<1.3)
        tilt=13*np.clip(vx/380,-1,1)+19*sweep+8*strike
        armed=t>=15.48
        wind=sum(pulse(t,h-.75,.9) for h in [6.92,24.54,26.08,29.51])
        clapper=self.clapper.rotate(tilt*1.6+wind*58,expand=True)
        stamp(im,clapper,x-tilt*.46-wind*18,y-10+2*math.cos(t*7))
        if armed:
            for j in range(3):
                a=t*2.5+j*2.094
                shard=self.blade[(int(t*9)+5*j)%16].resize((27,14)).rotate(-math.degrees(a)+85,expand=True)
                stamp(im,shard,x+76*math.cos(a),y-93+48*math.sin(a))
        s=self.shell.rotate(tilt,Image.Resampling.BICUBIC,expand=True)
        stamp(im,s,x,y-73)
        if armed:
            self.ink_fx(im,1,x,y-66,42,.20+.075*math.sin(t*5))
    def burst(self,im,t,h,x,y,count,color,force=1):
        age=t-h
        if not 0<=age<1.2:return
        draw=ImageDraw.Draw(im,'RGBA')
        for a,b,c,d,e,f in flecks[:count]:
            k=age-.08*d;life=.22+.68*c
            if not 0<k<life:continue
            vx=(a-.5)*300*force;vy=-(65+135*b)*force
            px=x+vx*k;py=y+vy*k+218*k*k
            draw.line((px-vx*.017,py-(vy+436*k)*.017,px,py),fill=(*color,int(210*(1-k/life))),width=1+int(2*e))
    def seismic(self,im,t,h,power=1):
        age=t-h
        if not 0<=age<1.7:return
        bx,_=boss(h)
        self.burst(im,t,h,bx,GROUND,65,(222,183,119),power)
        self.ink_fx(im,3,bx,GROUND-10,round(225*power),age/.72)
        for side in [-1,1]:
            x=bx+side*age*(290+60*power)
            self.ink_fx(im,3,x,GROUND-12,round(132*power),(.12+age*.48),side)
            if power>1.1:self.ink_fx(im,2,x,GROUND-26,112,.15+age*.44,side)
    def volley(self,im,t):
        for i in range(5):
            start=10.45+i*.23
            u=(t-start)/((11.63-start) if i==1 else 1.22)
            if not 0<u<1:continue
            bx,by=boss(start);hx,hy=hero(start+.88);src=(bx+32,by-73)
            end=(hx-24+i*10,GROUND-42-i*5)
            if i==1:
                gx,gy=hero(11.63);end=(gx-45,gy-70)
            for k in (3,2,1,0):
                pt=spline(src,((bx+hx)/2,GROUND-225+i*14),end,max(0,u-k*.028))
                self.ink_fx(im,1,*pt,53 if not k else 25,.24+.12*u)
    def spirit(self,im,t):
        if not 10.99<t<14.93:return
        x,y=hero(t);bx,by=boss(t);u=pulse(t,12.55,1.30)
        px=(x-50)*(1-u)+(bx+39)*u;py=(y-127+9*math.sin(t*8))*(1-u)+(by-65)*u
        if 11.16<t<11.94:px=x-45;py=y-70
        s=fit(self.blade[int(t*10)%16],82).rotate(153-85*u,Image.Resampling.BICUBIC,expand=True)
        stamp(im,fade(s,.89),px,py);self.ink_fx(im,1,px,py,43,(t-11.63)/.38)
    def frame(self,t):
        im=self.background.copy();hx,hy=hero(t);bx,by=boss(t)
        shadows=Image.new('RGBA',im.size);d=ImageDraw.Draw(shadows)
        for x,y,w in [(hx,hy,36),(bx,by,56)]:
            w=w*(1-min(.6,(GROUND-y)/280));d.ellipse((x-w,GROUND-3,x+w,GROUND+6),fill=(0,8,15,95))
        shadows=shadows.filter(ImageFilter.GaussianBlur(3));im.paste(shadows,mask=shadows.getchannel('A'))
        self.bell(im,t)
        for hit in (22.4,31.94):
            age=t-hit
            if 0<age<2.05:
                d=ImageDraw.Draw(im,'RGBA')
                for a,b,c,_,_,_ in flecks[:27]:
                    drop=age-c*.9
                    if 0<drop<1.12:
                        px=bx+(a-.5)*61;py=by-57+b*20+drop*drop*80
                        d.line((px,py-3-drop*2,px,py),fill=(166,216,219,int(150*(1-drop/1.12))))
                if hit>30:
                    self.ink_fx(im,1,bx-33,by-39,37,.36+.23*age)

        self.ink_fx(im,0,bx-72,by-47,215,(t-3.18)/.59,-1)
        for h in [6.92,14.40,15.06,18.12,24.54,26.08,29.51]:
            self.seismic(im,t,h,{24.54:1.15,26.08:1.44,29.51:1.90}.get(h,1))
        if 15.15<t<16.31:self.ink_fx(im,2,bx,by-69,201,(t-15.15)/1.16)
        if 17.95<t<21.25:self.layer(im,'cinder',t-17.95,3.30,hero(18.8)[0]+42,boss(20.2)[0])
        if 20.6<t<23.90:self.layer(im,'tide',t-20.6,3.30,hero(21.3)[0]+19,boss(22.4)[0])
        self.hero_body(im,t);self.moons(im,t);self.volley(im,t);self.spirit(im,t)
        # Three separate tells and grounded impacts. The final lift hangs in
        # the air before the landing, opening the player's counter window.
        for h in [6.92,24.54,26.08,29.51]:
            land=boss(h)[0]
            if h-.73<t<h:
                d=ImageDraw.Draw(im,'RGBA');q=(t-h+.73)/.73
                w=25+55*q;d.ellipse((land-w,GROUND-6,land+w,GROUND+6),fill=(255,171,86,int(75*q)),outline=(255,202,125,int(115*q)))
        if t>29.9:
            self.layer(im,'tide',t-29.90,3.63,hx+30,boss(31.9)[0])
            self.layer(im,'cinder',t-30.28,3.30,hx+57,boss(31.9)[0],.92)
            self.steam(im,t)
        for h in IMPACTS:
            x,y=boss(h);self.burst(im,t,h,x+(36 if hero(h)[0]>x else -36),y-58,26,(255,194,109))
        # Damp the camera impulse independently of playback and choreography.
        kick=sum(math.exp(-13*(t-h))*3 for h in [6.92,18.12,24.54,26.08,29.51,31.94] if 0<t-h<.5)
        z=1.024+.032*pulse(t,29.58,4.1)
        ww=W/z;hh=H/z;cx=W/2+kick*math.sin(t*81);cy=H/2+kick*math.cos(t*97)
        return im.resize((W,H),Image.Resampling.BICUBIC,box=(cx-ww/2,cy-hh/2,cx+ww/2,cy+hh/2))
    def steam(self,im,t):
        age=t-31.55
        if not 0<age<2.35:return
        pos=boss(31.94)[0];cloud=Image.new('RGBA',im.size);d=ImageDraw.Draw(cloud)
        for a,b,c,k,e,f in flecks[:58]:
            u=age-.54*k
            if not 0<u<1.65:continue
            x=pos+(a-.52)*(47+91*u);y=GROUND-54-u*(28+63*b)
            r=5+u*(9+16*c);alpha=int(70*math.sin(u/1.65*math.pi)*(1-.3*e))
            d.ellipse((x-r,y-r,x+r,y+r),fill=(226,235,225,alpha))
        cloud=cloud.filter(ImageFilter.GaussianBlur(8));im.paste(cloud,mask=cloud.getchannel('A'))
IMPACTS=[1.95,8.62,9.05,9.48,13.20,20.06,22.40,31.94]
def audio(path):
    rate=24000;mix=np.zeros(rate*END)
    gen=np.random.default_rng(83)
    def tone(start,duration,freq,gain,metal=True):
        ix=int(rate*start);n=min(int(duration*rate),len(mix)-ix);t=np.arange(n)/rate
        sig=sum(np.sin(2*math.pi*freq*h*t)*np.exp(-t*(1.6+v))/max(1,h*.6) for v,h in enumerate((1,2.41,3.76,5.13)))
        if not metal:sig=gen.normal(size=n)*np.exp(-t*8)+.6*np.sin(2*math.pi*freq*t)*np.exp(-t*4)
        mix[ix:ix+n]+=gain*sig*np.minimum(1,t*160)
    for h in IMPACTS:tone(h,.8,389,.10)
    for h in [3.18,6.92,14.40,15.06,18.12,24.54,26.08,29.51]:
        tone(h,2.3,100 if h<24 else 79,.24);tone(h,.65,54,.12,False)
    for h in [10.45,10.68,10.91,11.14,11.37,15.4]:tone(h,.50,617,.053)
    tone(31.94,1.75,63,.22,False)
    with wave.open(str(path),'wb') as w:
        w.setnchannels(1);w.setsampwidth(2);w.setframerate(rate);w.writeframes((np.tanh(mix)*24000).astype('<i2').tobytes())
if __name__=='__main__':
    arena=Arena(Path(sys.argv[1]))
    with tempfile.TemporaryDirectory() as tmp:
        wav=Path(tmp)/'duel.wav';audio(wav)
        dest=ROOT/'song-dau.mp4'
        cmd=['ffmpeg','-y','-v','error','-f','rawvideo','-pix_fmt','rgb24','-s','768x432','-r','30','-i','-','-i',str(wav),'-c:v','libx264','-preset','fast','-threads','2','-crf','21','-pix_fmt','yuv420p','-c:a','aac','-b:a','64k','-movflags','+faststart',str(dest)]
        with subprocess.Popen(cmd,stdin=subprocess.PIPE) as proc:
            for n in range(END*FPS):
                im=arena.frame(n/FPS)
                if n==951:im.save(dest.with_suffix('.jpg'),quality=90)
                proc.stdin.write(im.tobytes())
            proc.stdin.close()
            if proc.wait():raise RuntimeError('duel encode')
