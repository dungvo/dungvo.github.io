"""python finish.py cinder /tmp/cinder /tmp/fire.webm. Tide and moon omit the source plate."""
from pathlib import Path
import numpy as np
from PIL import Image,ImageFilter,ImageDraw
from scipy.ndimage import gaussian_filter,map_coordinates
import subprocess,sys,json
ROOT=Path(__file__).resolve().parent.parent
W,H=704,396;Y,X=np.mgrid[:H,:W].astype('f')
seeds=np.random.default_rng(79).uniform(size=(70,5))
def background(kind):
    ref='cistern-waterworks.webp' if kind=='tide' else 'forge-interior.webp'
    im=Image.open(ROOT.parent/'media'/ref).convert('RGB');w,h=im.size
    crop={'cinder':(.44,.18,.99,.73),'moon':(.02,.05,.75,.78),'tide':(.22,.18,.81,.77)}[kind]
    im=im.crop(tuple(int(v*s) for v,s in zip(crop,(w,h,w,h)))).resize((W,H),Image.Resampling.LANCZOS)
    return np.float32(im.filter(ImageFilter.GaussianBlur(3.7)))*.80
def fire(bg,front,anchors,t,plate):
    start,tip=np.array(anchors)[[1,-1]];delta=tip-start
    along=((X-start[0])*delta[0]+(Y-start[1])*delta[1])/np.dot(delta,delta)
    lift=start[1]+(X-start[0])*delta[1]/delta[0]-Y
    strength=.54+.46*np.sin(np.pi*t/4)**2
    envelope=np.sin(np.pi*np.clip(along,0,1)).clip(0,1)**.48
    tongues=.61+.23*np.sin(along*31-7*t)+.14*np.sin(along*63+9*t)+.11*np.cos(along*22+4*t)
    v=lift/(1+(38+58*strength)*envelope*tongues)

    emission=np.zeros_like(bg);alpha=np.zeros_like(X)
    for j in range(3):
        u=along*3-j;sx=98+np.clip(u,-.4,1.4)*35+6*np.sin(4*v+2*t+j)+v*5;sy=213-np.clip(v,-.4,1.4)*63
        color=np.stack([map_coordinates(plate[:,:,i],(sy,sx),order=1,mode='nearest') for i in range(3)],axis=-1)
        key=np.clip((color[:,:,0]-108)/114,0,1)*np.clip((.77-abs(u-.5))*4,0,1)
        key*=np.clip((1.16-v)*2.5,0,1)**1.6*np.clip((v+.08)*12,0,1)*envelope
        emission=np.maximum(emission,color*key[:,:,None]);alpha=np.maximum(alpha,key)
    haze=gaussian_filter(alpha,6);sx=X+haze*np.sin(Y*.29+t*12)*3
    bg=np.stack([map_coordinates(bg[:,:,i],(Y,sx),order=1,mode='nearest') for i in range(3)],axis=-1)
    bg+=haze[:,:,None]*[116,41,5]+emission*[1.12,.84,.48]
    hot=np.exp(-((lift-2)/6)**2)*np.clip(along*4,0,1)*np.clip((1-along)*10,0,1)
    return bg,front+hot[:,:,None]*[124,41,3]+haze[:,:,None]*[42,12,1]
def sparks(im,pos,age,particles):
    draw=ImageDraw.Draw(im,'RGBA')
    for a,b,c,d,e in particles:
        k=age-d*.055
        if not 0<k<.23+b*.32:continue
        vx=(a-.60)*245;vy=-45-c*160;x=pos[0]+vx*k;y=pos[1]+vy*k+225*k*k
        draw.line((x-vx*.013,y-(vy+450*k)*.013,x,y),fill=(255,166+int(66*e),102,int(220*(1-k/(.23+b*.32)))),width=1+int(e>.78))
def compose(kind,n,folder,base,plates):
    def anchor(frame):return json.loads((folder/f'{frame:03}.json').read_text())
    model=np.float32(Image.open(folder/f'{n:03}.png').convert('RGBA'))
    front=model[:,:,:3];alpha=model[:,:,3:4]/255;bg=base
    # Prefer local surface color to isolated Monte Carlo fireflies; leave
    # partially covered silhouette pixels intact to retain the thin bevel.
    clean=np.float32(Image.fromarray(np.uint8(front)).filter(ImageFilter.MedianFilter(3)))
    front=front+(clean-front)*(.82*alpha)
    if kind=='cinder':bg,front=fire(bg,front,anchor(n),n/30,plates[n])
    if kind=='tide':
        # A reflected image of the same arched room supplies the broad, dark
        # shapes on the water. Preserve steel, spray and the specular crests
        # already rendered in 3D. Only tint the teal midtones below the waterline.
        depth=np.clip((Y-142)/(H-142),0,1)
        phase=n/30
        waves=np.sin(Y*.14+X*.019+phase*1.8)+.47*np.sin(Y*.37-X*.027-phase*1.3)
        ry=np.clip(140-depth*198+waves*(3+depth*9),0,H-1)
        rx=X+waves*(4+8*depth)
        reflection=np.stack([map_coordinates(base[:,:,c],(ry,rx),order=1,mode='nearest') for c in range(3)],axis=-1)
        surface=np.clip((front[:,:,1]-front[:,:,0]-5)/23,0,1)*np.clip((Y-139)/24,0,1)
        surface*=np.clip((211-front.max(axis=2))/49,0,1)
        factor=surface[:,:,None]*.73
        front=front*(1-factor)+(.41*front+.88*reflection)*factor
    vignette=1-.12*((X-W*.5)**2/(W*.65)**2+(Y-H*.5)**2/(H*.8)**2)
    im=Image.fromarray(np.uint8(np.clip((front*alpha+bg*(1-alpha))*vignette[:,:,None],0,255)))
    if kind=='moon':
        for j in range(3):
            hit=round((1.31+j*.57)*30)
            if 0<=n-hit<18:sparks(im,anchor(hit)[j],(n-hit)/30,seeds[j*18:j*18+18])
    if kind=='cinder':
        for j,f in enumerate([16,48,74,101]):
            if 0<=n-f<18:sparks(im,anchor(f)[2],(n-f)/30,seeds[7*j:7*j+7])
    return im
if __name__=='__main__':
    kind=sys.argv[1];folder=Path(sys.argv[2]);base=background(kind);plates=None
    if kind=='cinder':
        raw=subprocess.check_output(['ffmpeg','-v','error','-i',sys.argv[3],'-vf','fps=30,scale=320:320','-frames:v','120','-f','rawvideo','-pix_fmt','rgb24','-'])
        plates=np.frombuffer(raw,np.uint8).reshape(120,320,320,3)
    dest=ROOT/(kind+'-study.mp4')
    with subprocess.Popen(['ffmpeg','-v','error','-y','-f','rawvideo','-pix_fmt','rgb24','-s','704x396','-r','30','-i','-','-vf','hqdn3d=1.7:1.4:2:2','-c:v','libx264','-threads','2','-crf','20','-pix_fmt','yuv420p','-movflags','+faststart',str(dest)],stdin=subprocess.PIPE) as proc:
        for n in range(120):
            im=compose(kind,n,folder,base,plates)
            if n=={'cinder':43,'moon':40,'tide':54}[kind]:im.save(dest.with_suffix('.jpg'),quality=89)
            proc.stdin.write(im.tobytes())
        proc.stdin.close()
        if proc.wait():raise RuntimeError(dest)
