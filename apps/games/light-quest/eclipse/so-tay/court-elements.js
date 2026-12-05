// A cast locks the target point. The wave and flame keep travelling if the boss vaults.
const castSpec={fire:{cd:4.8,damage:11},tide:{cd:6.2,damage:14},fusion:{cd:11,damage:22}};
function castElement(kind){
  if(p.cooldowns[kind]>0 || (kind==='fusion'&&p.charges!==3))return;
  if(kind==='fusion')p.charges=0;
  else p.charges|=kind==='fire'?1:2;
  p.cooldowns[kind]=castSpec[kind].cd;
  const face=Math.sign(b.x-p.x)||p.face;
  p.casts.push({kind,face,x:p.x+face*26,y:p.y-76,target:b.x+face*50,age:0,hit:false});
  courtTone('sword');
}
function castPoint(c,u){
  const t=cl(u),x=c.x+(c.target-c.x)*t;
  const arc=Math.sin(Math.PI*t);
  const y=c.kind==='tide'?c.y+(F-36-c.y)*t-22*arc:
    c.y+(F-70-c.y)*t-(c.kind==='fusion'?103:58)*arc;
  return {x,y};
}
function updateElements(dt){
  for(const kind of Object.keys(castSpec))p.cooldowns[kind]=Math.max(0,p.cooldowns[kind]-dt);
  for(const c of p.casts){
    c.age+=dt;const pos=castPoint(c,c.age/.78);
    if(!c.hit && Math.abs(pos.x-b.x)<64 && Math.abs(pos.y-(b.y-67))<76){
      c.hit=true;hitBoss(castSpec[c.kind].damage,pos.x,pos.y);
      impactInk(c.kind==='tide'?3:2,pos.x,pos.y,c.kind==='fusion'?205:126,.42);
    }
  }
  p.casts=p.casts.filter(c=>c.age<.94);
}
const elementTextures=new Map();
function elementTexture(kind){
  if(!ready(I.ink))return null;
  if(elementTextures.has(kind))return elementTextures.get(kind);
  const c=document.createElement('canvas');c.width=384;c.height=96;
  const ctx=c.getContext('2d'),size=I.ink.naturalWidth/4;
  ctx.drawImage(I.ink,0,(kind==='tide'?3:2)*size,size*4,size,0,0,384,96);
  ctx.globalCompositeOperation='source-in';
  const grad=ctx.createLinearGradient(0,0,0,96);
  grad.addColorStop(0,'#fff8dc');grad.addColorStop(.4,kind==='fire'?'#ffcb51':'#afeef3');
  grad.addColorStop(1,kind==='fire'?'#fa532a':'#3686bf');
  ctx.fillStyle=grad;ctx.fillRect(0,0,384,96);elementTextures.set(kind,c);return c;
}
function drawElements(){
  for(const c of p.casts){
    g.save();
    for(let j=5;j>=0;j--){
      const t=(c.age-j*.025)/.78;if(t<0||t>1)continue;
      const pos=castPoint(c,t),water=c.kind==='tide'||(c.kind==='fusion'&&j%2);
      const tex=elementTexture(water?'tide':'fire');if(!tex)continue;
      const w=(water?115:85)*(1-j*.09);
      g.globalAlpha=1-j*.15;
      g.drawImage(tex,(Math.floor(t*12)%4)*96,0,96,96,pos.x-w/2,pos.y-w*.48,w,w*.86);
    }
    g.restore();
  }
}
