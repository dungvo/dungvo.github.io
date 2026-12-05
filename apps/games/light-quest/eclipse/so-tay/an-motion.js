function advanceAn(dt,previousY){
  const m=p.motion;
  const speed=Math.abs(p.vx);
  if(m.intent!==p.face && p.y>=F-1 && !p.dash){
    m.pivot=.20;
    m.anchor=p.x+(m.intent||p.face)*12;
  }
  m.intent=p.face;
  m.pivot=Math.max(0,m.pivot-dt);
  m.stride+=dt*speed/17;
  m.gait+=(cl(speed/170)*(p.y>=F-.1 && !p.attack && !p.dash?1:0)-m.gait)*(1-Math.exp(-dt*18));
  m.facing+=(p.face-m.facing)*(1-Math.exp(-dt*24));
  const wind=cl(-p.vx*p.face/290,-1.5,1.5);
  m.cloth+=(wind-m.cloth)*(1-Math.exp(-dt*6));
  m.land=Math.max(0,m.land-dt*5);
  if(previousY<F-1 && p.y===F)m.land=1;
}
function bodyOffset(hero){
  const m=hero.motion;
  return 7*Math.sin(Math.PI*m.pivot/.20)+6*m.land+Math.abs(Math.sin(m.stride))*2*m.gait+
    (hero.dash>0?9:0)+1.3*Math.sin(clock*3);
}
// Painted poses share a boot baseline. Sword-tip landmarks are in atlas pixels.
const comboTips=[[23,72],[166,7],[202,99],[252,53],[199,4],[199,119]];
const cuts=[[0,1,3,2],[2,5,4,0],[0,2,3,5]];
function paintedPose(hero){
  const m=hero.motion;
  let sheet=I.hero, frame=0, width=192;
  if(hero.dash>0){sheet=I.states;frame=1;}
  else if(hero.attack>0){
    const time=1-hero.attack/.32;
    sheet=I.combo;width=256;
    frame=cuts[hero.step][time<.13?0:time<.38?1:time<.77?2:3];
  }else if(hero.y<F-2){sheet=I.states;frame=0;}
  else if(hero.missRecovery>0 || m.pivot>.075){sheet=I.combo;width=256;frame=2;}
  else if(m.gait>.18){sheet=I.run;frame=Math.floor(m.stride*2/Math.PI)%4;}
  const facing=hero.attack>0?hero.face:(Math.sign(m.facing)||hero.face);
  const sx=.92*facing*(1-.14*Math.sin(Math.PI*m.pivot/.20));
  const sy=.92-bodyOffset(hero)/163;
  const lean=-.045*m.cloth+(hero.attack>0?.055*Math.sin(Math.PI*(1-hero.attack/.32)):0);
  return {sheet,frame,width,sx,sy,lean};
}
function anTip(hero){
  const pose=paintedPose(hero), tip=comboTips[pose.frame];
  const y=tip[1]-163;
  return {x:hero.x+pose.sx*(tip[0]-pose.width/2-pose.lean*y), y:hero.y+pose.sy*y};
}
function drawHero(){
  const {sheet,frame,width,sx,sy,lean}=paintedPose(p);
  if(!ready(sheet))return;
  const top=sheet===I.combo && frame===5?20:0;
  g.save();g.translate(p.x,p.y);g.scale(sx,sy);g.transform(1,0,-lean,1,0,0);
  g.drawImage(sheet,(frame%4)*width,Math.floor(frame/4)*168+top,width,168-top,-width/2,top-163,width,168-top);
  g.restore();
}
