// Timings are simulation seconds. All ground hazards use the same coordinates as their tells.
const bellMoves = [
  {id:'sweep',name:'Quét vành đồng',tell:.82,active:.36,recover:1.05},
  {id:'slam',name:'Chuông giáng',tell:1.05,active:.45,recover:1.35},
  {id:'volley',name:'Hồn đăng',tell:.9,active:.42,recover:1.15},
  {id:'resonance',name:'Dư chấn',tell:.95,active:1.25,recover:1.25},
  {id:'ultimate',name:'Tam hồi đoạn âm',tell:1.22,active:1.55,recover:2},
  {id:'cascade',name:'Chuông đuổi bóng',tell:.96,active:1.68,recover:1.45}
];
function bellColumns(boss) {
  return [-210,0,210].map(offset=>boss.target+offset);
}
function impactInk(row,x,y,w,duration,tilt=0,face=1) {
  fx.push({row,x,y,w,duration,tilt,face,age:0});
}
function ringWave(dir,fast) {
  shots.push({wave:true,x:b.x,y:F-18,vx:dir*(fast?420:300),vy:0,life:3});
}
function bellBeat(beat) {
  courtTone("bell");
  const id=b.pattern.id;
  if(id==='sweep') {
    impactInk(0,b.x+b.face*104,b.y-82,284,.43,.23,b.face);
    emit(b.x+b.face*130,F-24,1,146,.48);
    ringWave(b.face,false);
  }
  if(id==='cascade'){
    const x=b.target+(beat-1)*115*b.face; impactInk(2,x,F-60,145,.43);
    if(Math.abs(p.x-x)<58 && p.y>F-96)hitPlayer(13);
    if(beat===2)ringWave(b.face,true);
  }
  if(id==='slam' || id==='ultimate') {
    const x=id==='slam'?b.target:bellColumns(b)[[1,0,2][beat]];
    impactInk(3,x,F-7,id==='slam'?290:205,.65);
    impactInk(2,x,F-84,155,.55);
    emit(x,F-5,3,210,.65);
    shake=reduce?0:5;
    if(Math.abs(p.x-x)<(id==='slam'?117:64) && p.y>F-84)hitPlayer(id==='slam'?22:20);
  }
  if(id==='slam' && b.phase===2){ringWave(-1,false);ringWave(1,false);}
  if(id==='volley'){
    for(let i=-1;i<=1;i++)shots.push({x:b.x+b.face*56,y:b.y-128,vx:b.face*(230+25*i),vy:i*104-35,age:0,life:3,seed:i});
  }
  if(id==='resonance' || (id==='ultimate' && beat===2)){
    ringWave(-1,beat>0); ringWave(1,beat>0);
    impactInk(2,b.x,b.y-95,190,.5);
  }
}
function updateBell(dt) {
  const oldX=b.x;
  b.age+=dt;
  const id=b.pattern.id;
  const speed=b.phase===2?1.12:1;
  if(b.state==='awaken'){
    if(b.age>=1.1){b.state='idle';b.wait=.42;b.age=0;b.index=4;}
  } else if(b.state==='vault'){
    const t=cl(b.age/.77);
    b.x=b.from+(b.goal-b.from)*t*t*(3-2*t);
    b.y=F-8-104*4*t*(1-t);
    if(t===1){b.state='idle';b.age=0;b.wait=.27;emit(b.x,F,3,72,.3);}
  } else if(b.state==='idle'){
    b.face=p.x<b.x?-1:1;
    b.evade=Math.max(0,b.evade-dt);
    if(p.attack>.18 && Math.abs(p.x-b.x)<155 && b.evade<=0){
      b.from=b.x;b.goal=cl(p.x+b.face*200,90,870);
      b.evade=1.8;b.state='vault';b.age=0;return;
    }
    if(Math.abs(p.x-b.x)>126)b.x=cl(b.x+b.face*168*speed*dt,90,870);
    if(b.age>=b.wait) {
      b.pattern=bellMoves[b.index++%(b.phase===2?bellMoves.length:4)];
      b.state='tell'; b.age=0; b.target=cl(p.x,70,890); b.beat=0;
      b.from=b.x;
      b.goal=cl(b.target+b.face*64,85,875);
    }
  } else if(b.state==='tell'){
    const t=cl(b.age*speed/b.pattern.tell);
    if(id==='slam'){
      const u=cl((t-.2)/.8);
      b.x=b.from+(b.target-b.from)*u*u*(3-2*u);
      b.y=F-8-158*4*u*(1-u);
    }
    if(id==='sweep') b.x=cl(b.from-b.face*23*t*t,70,890);
    if(t>=1){b.state='strike';b.age=0;b.from=b.x;}
  } else if(b.state==='strike'){
    if(id==='sweep'){
      const t=cl(b.age/.27);
      b.x=b.from+(b.goal-b.from)*(1-(1-t)**2);
      const gap=(p.x-b.x)*b.face;
      if(gap>=-22 && gap<100 && Math.abs(p.y-b.y)<84)hitPlayer(16);
    }
    const count=(id==='ultimate'||id==='cascade')?3:id==='resonance'?2:1;
    if(b.beat<count && b.age>=b.beat*(id==='resonance'?.66:.46)+.035){
      bellBeat(b.beat++);

    }
    if(b.age>=b.pattern.active){b.state='recover';b.age=0;}
  } else if(b.age>=b.pattern.recover/speed){
    b.state='idle'; b.age=0;b.wait=b.phase===2?.65:1;
  }
  b.velocity += ((b.x-oldX)/dt-b.velocity)*Math.min(1,dt*13);
}
function updateBellShots(dt) {
  for(const s of shots){
    if(s.life<=0) continue;
    if(!s.wave){
      s.age+=dt;
      const aim=cl((p.y-76-s.y)*2,-88,88);
      const steer=s.age<1.15?aim:0;
      s.vy+=(steer+Math.sin(s.age*5+s.seed)*65-s.vy)*dt*2;
    }
    s.x+=s.vx*dt;s.y+=s.vy*dt;s.life-=dt;
    if(Math.abs(s.x-p.x)<(s.wave?17:24) && (s.wave?p.y>F-36:Math.abs(s.y-p.y+65)<38)){
      hitPlayer(s.wave?10:12);s.life=0;
    }
  }
  shots=shots.filter(s=>s.life>0&&s.x>-40&&s.x<W+40&&s.y>0&&s.y<H);
}
function drawBellShot(s) {
  const wave=s.wave, size=wave?86:59;
  g.save();g.translate(s.x,s.y);g.scale(Math.sign(s.vx),1);
  if(!wave)g.rotate(Math.atan2(s.vy,Math.abs(s.vx)));
  light(0,0,size*.59,wave?'#edb57764':'#ef9d9878',.8);
  if(ready(I.ink)){
    const c=I.ink.naturalWidth/4, frame=Math.floor(clock*10)%4;
    g.globalCompositeOperation='lighter';
    g.drawImage(I.ink,frame*c,(wave?3:2)*c,c,c,-size*.62,-size*.55,size,size*(wave?.72:.85));
  }
  g.restore();
}
function bellTell(){
  if(b.state!=='tell')return;
  const id=b.pattern.id;
  const width=id==='cascade'?116:id==='slam'?234:id==='ultimate'?128:id==='sweep'?250:66;
  const xs=id==='cascade'?[-115,0,115].map(d=>b.target+d):id==='ultimate'?bellColumns(b):[id==='slam'?b.target:id==='sweep'?b.x+b.face*200:b.x];
  g.save();g.fillStyle='#ef885d';g.globalAlpha=.45+.22*Math.sin(clock*15);
  for(const x of xs){g.fillRect(x-width/2,F-7,width,5);g.fillRect(x-width/2,F-14,3,9);g.fillRect(x+width/2-3,F-14,3,9);}
  g.restore();
  if(id==='volley'||id==='resonance')light(b.x,b.y-120,70*cl(b.age/b.pattern.tell), '#ffcc825a',1);
}
