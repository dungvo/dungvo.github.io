
"use strict";
const $=id=>document.getElementById(id),cv=$("arena"),g=cv.getContext("2d"),W=960,H=540,F=443,TAU=Math.PI*2;
const reduce=matchMedia("(prefers-reduced-motion: reduce)").matches;
const I={};for(const [k,path] of Object.entries({bg:"media/moon-village.webp",hero:"media/heroes.webp",run:"media/hero-run.webp",states:"media/hero-states.webp",combo:"media/an-combo.webp",ink:"media/combat-ink.webp",bell:"quality-bell.svg",atlas:"moon-relics.svg"})){let im=new Image();im.src=path;I[k]=im}
const keys=new Set(),cl=(x,a=0,b=1)=>Math.max(a,Math.min(b,x)),ease=x=>1-(1-cl(x))**3,ready=im=>im?.complete&&im.naturalWidth>0;
let p,b,fx,particles,shots,clock,freeze,shake,paused,ended,last=0,acc=0,texture=true,frames=0,measure=0,fps=0;
let arsenal, slow=false;
function reset(){p={x:250,y:F,vy:0,vx:0,face:1,hp:100,attack:0,step:0,comboTimer:0,dash:0,dashCd:0,spiritCd:0,skillCd:0,inv:0,hit:false,skill:0,run:0};b={x:675,y:F-8,hp:160,phase:1,state:"idle",age:0,wait:1.15,index:0,pattern:bellMoves[0],target:250,face:-1,hit:false,flash:0};arsenal=new MoonArsenal(p);arsenal.spread=Number($("radius").value)/100;fx=[];particles=[];shots=[];clock=0;freeze=0;shake=0;paused=false;ended="";keys.clear();$("pause").textContent="Tạm dừng";last=0;acc=0;status()}
function status(){let s=ended||("Pha "+b.phase+" · "+(b.state==="tell"?"BOSS BÁO ĐÒN":b.state==="recover"?"CƠ HỘI PHẢN CÔNG":b.state==="strike"?"NÉ ĐÒN":"Đang đấu")+" · "+Math.round(p.hp)+" HP · Q "+(p.skillCd>0?p.skillCd.toFixed(1)+"s":"sẵn sàng"));$("status").textContent=s+" · "+fps+" FPS"}
function act(key){if(paused||ended)return;if(key==="jump"&&p.y>=F-.1){p.vy=-520;p.y=F-.5;emit(p.x,F,3,85,.5)}if(key==="dash"&&p.dashCd<=0){p.dash=.21;p.dashCd=.8;p.inv=Math.max(p.inv,.28);p.attack=0;p.skill=0;emit(p.x,p.y-45,3,120,.55)}if(key==="attack"&&p.attack<=0&&p.dash<=0&&p.skill<=0){p.step=p.comboTimer>0?(p.step+1)%3:0;p.attack=.32;p.comboTimer=.82;p.hit=false;impactInk(0,p.x+p.face*58,p.y-77,175+p.step*15,.32,[-.22,.2,-.45][p.step],p.face);
fx.at(-1).attached=true;
}
if(key==="skill" && p.skillCd<=0 && arsenal.launch(p,b,true))p.skillCd=2.8;
if(key==="spirit" && p.spiritCd<=0){arsenal.summon(p);p.spiritCd=6}
}
function emit(x,y,row,speed,life){for(let i=0;i<(reduce?9:24);i++){let a=i*2.39996,v=speed*(.3+(i%7)*.10);particles.push({x,y,vx:Math.cos(a)*v,vy:Math.sin(a)*v-45,age:0,life:life*(.7+(i%5)*.09),row,size:4+i%6})}if(particles.length>180)particles.splice(0,particles.length-180)}
function hitBoss(damage,x=b.x+b.face*58,y=b.y-115){if(ended)return;b.hp=Math.max(0,b.hp-damage);b.flash=.16;freeze=reduce?0:.065;shake=reduce?0:5;fx.push({row:1,x,y,face:p.face,age:0,duration:.24,w:150,tilt:0});emit(x,y,1,190,.5);if(b.hp<=0){ended="CHIẾN THẮNG — Chuông Tàn đã lặng";status();return}if(b.hp<=80&&b.phase===1){b.phase=2;b.state="awaken";b.age=0;shots=[];fx.push({row:2,x:b.x,y:b.y-110,face:1,age:0,duration:.8,w:280,tilt:0});emit(b.x,b.y-120,2,220,.85)}}
function hitPlayer(damage){if(p.inv>0||ended)return;p.hp=Math.max(0,p.hp-damage);p.inv=.85;p.attack=0;p.skill=0;p.vx=-p.face*140;freeze=reduce?0:.045;shake=reduce?0:6;emit(p.x,p.y-65,1,140,.5);if(p.hp<=0){ended="THẤT BẠI — Chơi lại để thử né đòn";status()}}
function step(dt){if(paused||ended)return;if(freeze>0){freeze=Math.max(0,freeze-dt);return}clock+=dt;shake=Math.max(0,shake-dt*18);for(let k of ["spiritCd","dashCd","skillCd","inv","comboTimer"])p[k]=Math.max(0,p[k]-dt);let move=(keys.has("right")?1:0)-(keys.has("left")?1:0);
if(move&&p.dash<=0&&p.attack<=0&&p.skill<=0)p.face=move;
if(p.dash>0){p.dash=Math.max(0,p.dash-dt);p.vx=p.face*620}else{let target=move*(p.attack>0||p.skill>0?80:240);p.vx+=(target-p.vx)*Math.min(1,dt*16)}
p.x=cl(p.x+p.vx*dt,48,912);p.vy+=1320*dt;let py=p.y;p.y=Math.min(F,p.y+p.vy*dt);if(p.y>=F){if(py<F-1&&p.vy>130)emit(p.x,F,3,70,.35);p.vy=0}
if(Math.abs(p.vx)>25&&p.y>=F-.1)p.run+=dt*Math.abs(p.vx)/20;else p.run=0;
if(p.attack>0){p.attack=Math.max(0,p.attack-dt);if(!p.hit&&p.attack<=.22){p.hit=true;let dx=(b.x-p.x)*p.face;if(dx>=-12&&dx<190&&Math.abs(p.y-b.y)<112)hitBoss([12,14,18][p.step])}}
arsenal.update(dt,p,b,shots,hitBoss);
if(ended)return;
b.flash=Math.max(0,b.flash-dt);
updateBell(dt);
updateBellShots(dt);
for(const e of fx)if(e.attached){e.x=p.x+p.face*58;e.y=p.y-77;e.face=p.face;}
for(let e of fx)e.age+=dt;fx=fx.filter(e=>e.age<e.duration);for(let q of particles){q.x+=q.vx*dt;q.y+=q.vy*dt;q.vy+=100*dt;q.age+=dt}particles=particles.filter(q=>q.age<q.life)}
function light(x,y,r,color,a){if(r<=0||a<=0)return;let q=g.createRadialGradient(x,y,0,x,y,r);q.addColorStop(0,color);q.addColorStop(.25,color);q.addColorStop(1,"transparent");g.save();g.globalAlpha=cl(a);g.fillStyle=q;g.fillRect(x-r,y-r,2*r,2*r);g.restore()}
function cell(im,frame,cw,ch,x,y,h,flip,alpha=1){if(!ready(im))return;let w=h*cw/ch;g.save();g.globalAlpha=alpha;g.translate(x,y);g.scale(flip?-1:1,1);g.drawImage(im,(frame%4)*cw,Math.floor(frame/4)*ch,cw,ch,-w/2,-h,w,h);g.restore()}
function drawHero(){let im=I.hero,frame=0,cw=192,h=142;if(p.dash>0){im=I.states;frame=1;for(let j=5;j>0;j--)cell(im,frame,192,168,p.x-p.face*j*18,p.y,h,p.face<0,.07*j)}else if(p.skill>0||p.attack>0){im=I.combo;cw=256;frame=p.step+(p.attack>0&&p.attack<.17?3:0)}else if(p.y<F-2){frame=2}else if(Math.abs(p.vx)>25){im=I.run;frame=Math.floor(p.run)%4}else if(p.inv>.4){im=I.states;frame=2}cell(im,frame,cw,168,p.x,p.y,h,p.face<0,p.inv>0&&Math.floor(clock*16)%2?.65:1)}
function flipbook(e){let t=cl(e.age/e.duration),f=Math.min(3,t*4),i=Math.floor(f),blend=ease((f-i-.28)/.72),fade=1-ease((t-.68)/.32),im=I.ink;if(!ready(im))return;let c=im.naturalWidth/4,w=e.w*(.94+t*.13),h=w*[.74,.82,.95,.47][e.row];g.save();g.translate(e.x,e.y);g.scale(e.face,1);g.rotate(e.tilt);g.globalAlpha=fade*(1-blend);g.drawImage(im,i*c,e.row*c,c,c,-w/2,-h/2,w,h);if(i<3&&blend>0){g.globalAlpha=fade*blend;g.drawImage(im,(i+1)*c,e.row*c,c,c,-w/2,-h/2,w,h)}g.restore();g.save();g.globalCompositeOperation="lighter";light(e.x,e.y,w*.55,e.row===1?"#ffe6a366":"#a6c6f44a",fade*.58);g.restore()}
function oldLine(e){let t=cl(e.age/e.duration),a=1-t;g.save();g.translate(e.x,e.y);g.scale(e.face,1);g.rotate(e.tilt);g.globalAlpha=a;g.strokeStyle=e.row===1?"#ffd48e":"#b5b7ff";g.lineWidth=5;g.beginPath();if(e.row===0)g.arc(0,0,e.w*.38,-1.5,-1.5+t*2.6);else g.ellipse(0,0,e.w*.3*(.3+t),e.w*.2*(.3+t),0,0,TAU);g.stroke();g.restore()}
function drawBoss(){let a=b.state==="tell"?-.12*Math.sin(Math.min(1,b.age/b.pattern.tell)*Math.PI/2):b.state==="strike"?b.face*.15:b.state==="recover"?Math.sin(b.age*6)*.075:Math.sin(clock*2)*.035;let hover=8+Math.sin(clock*2.6)*4;if(b.state==="strike"&&b.pattern.id==="slam")hover=-6;g.save();g.translate(b.x,b.y-hover);const wind=b.state==="tell"?cl(b.age/b.pattern.tell):0;
const recoil=b.state==="strike"?Math.exp(-b.age*7):0;
g.translate(0,-wind*13+recoil*9);
g.rotate(a-b.face*wind*wind*.14+b.face*recoil*.19);
g.scale(1+.045*recoil,1-.055*recoil);
if(b.phase===2){g.save();g.globalCompositeOperation="lighter";light(0,-115,155,"#ff8a4677",.85);g.restore()}
let im=I.bell;if(ready(im)){g.globalAlpha=b.flash>0?.78:1;g.drawImage(im,-148,-278,296,278);g.globalAlpha=1;
if(b.phase===2){
  const lift=6*Math.sin(clock*2.8);
  for(const dir of [-1,1]){
    g.save();g.translate(dir*89,-195+dir*lift);g.rotate(dir*(.38+.08*Math.sin(clock*3)));
    g.drawImage(im,16,148,59,48,-28,-24,56,48);g.restore();
  }
  g.save();g.globalCompositeOperation="lighter";
  g.strokeStyle="#ffc681";g.lineWidth=2.8;g.beginPath();g.moveTo(2,-177);g.lineTo(-7,-145);g.lineTo(2,-133);g.lineTo(-11,-108);g.lineTo(-8,-87);g.stroke();g.restore();
}}g.restore();light(b.x,b.y-141,105,b.phase===2?"#ff6e3e70":"#e8af5660",.5+Math.sin(clock*4)*.15);if(b.phase===2)light(b.x,b.y-80,130,"#eb603744",.7)}
function text(x,y,s,size=16,color="#f3e9d7",align="left"){g.fillStyle=color;g.textAlign=align;g.font="600 "+size+"px system-ui";g.fillText(s,x,y)}
function hp(x,y,w,ratio,color){g.fillStyle="#07131fdb";g.fillRect(x,y,w,10);g.fillStyle=color;g.fillRect(x,y,w*cl(ratio),10);g.strokeStyle="#c6d2cc55";g.strokeRect(x,y,w,10)}
function draw(){g.save();if(shake>0&&!reduce)g.translate(Math.sin(clock*100)*shake,Math.cos(clock*127)*shake*.6);g.fillStyle="#101d27";g.fillRect(-12,-12,W+24,H+24);if(ready(I.bg)){let im=I.bg,z=Math.max(W/im.naturalWidth,H/im.naturalHeight);g.globalAlpha=.85;g.drawImage(im,(W-im.naturalWidth*z)/2,(H-im.naturalHeight*z)/2,im.naturalWidth*z,im.naturalHeight*z);g.globalAlpha=1}let grad=g.createLinearGradient(0,0,0,H);grad.addColorStop(0,"#0b14203b");grad.addColorStop(.7,"#0b142022");grad.addColorStop(1,"#07131bec");g.fillStyle=grad;g.fillRect(0,0,W,H);let floor=g.createLinearGradient(0,F,0,H);floor.addColorStop(0,"#202e36c9");floor.addColorStop(.16,"#152a33aa");floor.addColorStop(1,"#101b23f2");g.fillStyle=floor;g.fillRect(0,F,W,H-F);g.fillStyle="#a8ac8155";g.fillRect(0,F,W,2);for(let i=0;i<15;i++){let x=(i*87+20)%W;g.fillStyle="#7d94821d";g.fillRect(x,F+12+(i%3)*16,60,2)}bellTell();g.fillStyle="#0007";for(let [x,w] of [[p.x,34],[b.x,106]]){g.beginPath();g.ellipse(x,F+3,w,8,0,0,TAU);g.fill()}drawBoss();arsenal.draw(g,I.atlas,false,texture);drawHero();arsenal.draw(g,I.atlas,true,texture);
for(let e of fx)texture?flipbook(e):oldLine(e);
for(let q of particles){let a=1-q.age/q.life;if(texture){light(q.x,q.y,q.size*2.4,q.row===1?"#ffd8a0a0":"#afc6fb80",a*.65);g.save();g.globalAlpha=a;g.fillStyle=q.row===1?"#fce3aa":"#d3e2ff";g.translate(q.x,q.y);g.rotate(q.age*5);g.fillRect(-q.size*.25,-q.size*.65,q.size*.5,q.size*1.3);g.restore()}else{g.save();g.globalAlpha=a;g.strokeStyle="#c6c8ff";g.beginPath();g.moveTo(q.x,q.y);g.lineTo(q.x-q.vx*.05,q.y-q.vy*.05);g.stroke();g.restore()}}
for(const s of shots)drawBellShot(s);
g.restore();text(25,32,"AN",17);hp(25,42,200,p.hp/100,"#9ddbc8");text(935,32,"VỆ BINH CHUÔNG TÀN · PHA "+b.phase,17,"#f3dab0","right");hp(735,42,200,b.hp/160,"#e6a66c");text(25,74,"Q "+(p.skillCd>0?p.skillCd.toFixed(1)+"s":"SẴN SÀNG"),13);text(935,74,b.state==="tell"?b.pattern.name.toUpperCase():b.state==="awaken"?"THỨC TỈNH":b.state==="recover"?"PHẢN CÔNG":b.state==="strike"?"TẤN CÔNG":"CHUẨN BỊ",13,"#e9d3ae","right");if(ended||paused){g.fillStyle="#07131ad9";g.fillRect(0,202,W,118);text(W/2,255,ended||"TẠM DỪNG",27,"#f4e6cb","center");text(W/2,287,ended?"Bấm Chơi lại để thử tiếp":"Bấm Tiếp tục",15,"#c7d8d1","center")}}
const map={a:"left",arrowleft:"left",d:"right",arrowright:"right"," ":"jump",k:"dash",j:"attack",q:"skill",e:"spirit"};
function down(k){if(!keys.has(k)){keys.add(k);act(k)}}function up(k){keys.delete(k)}
window.addEventListener("keydown",e=>{let k=map[e.key.toLowerCase()];if(k){e.preventDefault();down(k)}});window.addEventListener("keyup",e=>{let k=map[e.key.toLowerCase()];if(k){e.preventDefault();up(k)}});window.addEventListener("blur",()=>keys.clear());
document.querySelectorAll("[data-key]").forEach(el=>{let k=el.dataset.key;el.addEventListener("pointerdown",e=>{e.preventDefault();el.setPointerCapture?.(e.pointerId);down(k)});for(let name of ["pointerup","pointercancel","lostpointercapture"])el.addEventListener(name,()=>up(k))});
$("new").onclick=reset;$("pause").onclick=()=>{paused=!paused;keys.clear();$("pause").textContent=paused?"Tiếp tục":"Tạm dừng";draw()};$("texture").onclick=()=>setTexture(true);$("line").onclick=()=>setTexture(false);function setTexture(v){texture=v;$("texture").setAttribute("aria-pressed",String(v));$("line").setAttribute("aria-pressed",String(!v));draw()}
$("full").onclick=()=>{let e=$("playfield");if(document.fullscreenElement)document.exitFullscreen().catch(()=>{});else if(e.requestFullscreen)e.requestFullscreen().catch(()=>e.scrollIntoView());else e.scrollIntoView()};
function tick(now){requestAnimationFrame(tick);if(document.hidden){last=now;acc=0;return}let dt=last?Math.min(.05,(now-last)/1000):0;last=now;if(!paused&&!ended){acc+=dt*(slow?.4:1);while(acc>=1/120){step(1/120);acc-=1/120}}draw();frames++;if(now-measure>1000){fps=Math.round(frames*1000/(now-measure));frames=0;measure=now;status()}}
$("slow").onclick=()=>{slow=!slow;$("slow").setAttribute("aria-pressed",String(slow))};
$("radius").oninput=()=>{arsenal.spread=Number($("radius").value)/100};
const preference="eclipse.quality02.";
function saveReview(name,value){try{localStorage.setItem(preference+name,value)}catch{}}
try{
  $("review").value=localStorage.getItem(preference+"note")||"";
  $("favorite").setAttribute("aria-pressed",String(localStorage.getItem(preference+"favorite")==="true"));
}catch{}
$("review").oninput=()=>saveReview("note",$("review").value);
$("favorite").onclick=()=>{
  const next=String($("favorite").getAttribute("aria-pressed")!=="true");
  $("favorite").setAttribute("aria-pressed",next);saveReview("favorite",next);
};
reset();requestAnimationFrame(tick);
