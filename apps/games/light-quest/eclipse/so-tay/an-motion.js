// Keyed sword angle, hand reach, hand height and weight shift. Positive y is down.
const swordGestures = [
  [[0,-.52,14,-64,0],[.26,-2.45,-8,-85,-7],[.49,-.20,40,-72,8],[.68,.77,32,-58,11],[1,-.52,14,-64,0]],
  [[0,-.52,14,-64,0],[.25,1.91,-5,-53,-6],[.53,-.38,39,-63,9],[.72,-1.26,25,-88,6],[1,-.52,14,-64,0]],
  [[0,-.52,14,-64,0],[.30,-.06,-19,-67,-11],[.49,-.09,49,-69,15],[.74,-.14,44,-68,12],[1,-.52,14,-64,0]]
];
function swordPose(hero){
  const u=hero.attack>0?1-hero.attack/.32:0;
  const keys=swordGestures[hero.step];
  let n=1;
  while(n<keys.length-1 && u>keys[n][0])n++;
  const a=keys[n-1],b=keys[n],t=cl((u-a[0])/(b[0]-a[0]));
  const blend=t*t*(3-2*t);
  return a.slice(1).map((v,i)=>v+(b[i+1]-v)*blend);
}
const anPaths=new Map();
function paintAn(d,fill,outline){
  let path=anPaths.get(d);
  if(!path){path=new Path2D(d);anPaths.set(d,path);}
  g.fillStyle=fill;g.fill(path);
  if(outline){g.lineWidth=1.4;g.strokeStyle=outline;g.stroke(path);}
}
function jointLine(x,y,tx,ty,length,bend,thickness,color){
  const dx=tx-x,dy=ty-y,dist=Math.hypot(dx,dy)||1;
  const h=Math.sqrt(Math.max(0,length*length-dist*dist/4))*bend;
  const mx=(x+tx)/2-dy/dist*h,my=(y+ty)/2+dx/dist*h;
  g.beginPath();g.moveTo(x,y);g.lineTo(mx,my);g.lineTo(tx,ty);
  g.lineJoin='round';g.lineCap='round';
  g.lineWidth=thickness+3;g.strokeStyle='#121327';g.stroke();
  g.lineWidth=thickness;g.strokeStyle=color;g.stroke();
  g.beginPath();g.moveTo(mx,my);g.lineTo(tx,ty);g.lineWidth=thickness*.50;
  g.strokeStyle='#657088';g.stroke();
}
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
function anTip(hero){
  const [a,x,y]=swordPose(hero);
  return {x:hero.x+hero.face*(x+Math.cos(a)*69),y:hero.y+bodyOffset(hero)+y+Math.sin(a)*69};
}
function drawHero(){
  const m=p.motion,air=cl((F-p.y)/45),dash=p.dash>0;
  const [angle,handX,handY,shift]=swordPose(p);
  const bob=bodyOffset(p), lean=shift+(dash?14:0)+m.gait*6;
  const wave=Math.sin(clock*7)*3, skirt=m.cloth*12+wave;
  g.save();g.translate(p.x,p.y);
  const facing=Math.sign(m.facing)||p.face;
  g.scale(facing*(.61+.39*Math.abs(m.facing)),1);
  for(const side of [-1,1]){
    const phase=m.stride+(side>0?Math.PI:0);
    let foot=side*(13+Math.abs(shift)*.38)+Math.sin(phase)*21*m.gait+side*air*9;
    if(side<0 && m.pivot>0){
      const planted=cl((m.anchor-p.x)/facing,-29,29);
      foot+=(planted-foot)*Math.sin(Math.PI*m.pivot/.20);
    }
    const height=-3-Math.max(0,Math.cos(phase))*13*m.gait-air*(side>0?26:9);
    jointLine(lean*.4,-40+bob,foot,height-4,23,-1,side>0?8:7,side>0?'#48516f':'#262b47');
    g.save();g.translate(foot,height);
    paintAn('M-5 -8 L2 -8 Q4 -3 10 -2 L12 1 L-6 1Z','#22263c','#b28d69');g.restore();
  }
  g.translate(0,bob);
  g.save();g.translate(lean,-73);
  // The trailing hem responds more slowly than the shoulder.
  g.beginPath();g.moveTo(1,-2);g.bezierCurveTo(-19,0,-29,21,-47+skirt,19-wave);
  g.bezierCurveTo(-37+skirt,32,-55+skirt,42,-64+skirt,40);
  g.bezierCurveTo(-43+skirt,58,-14,39,2,25);g.closePath();
  const cape=g.createLinearGradient(-55,40,2,0);cape.addColorStop(0,'#30275c');cape.addColorStop(.45,'#6652a2');cape.addColorStop(1,'#c5aedc');
  g.fillStyle=cape;g.fill();g.strokeStyle='#e2bc8c';g.lineWidth=1.4;g.stroke();
  paintAn('M-3 0 Q-12 14 -34 27 Q-17 24 -6 18 Q-12 31 -29 39 Q-13 36 1 26Z','#453966');
  paintAn('M-6 -8 Q5 -13 12 -2 L8 22 L18 40 L1 34 L-7 44 L-17 36 L-9 14Z','#23344c','#b5b4cc');
  paintAn('M-5 -5 L7 1 L-3 20 L-8 17Z','#658b95');
  paintAn('M-10 16 L9 12 L10 17 L-11 21Z','#dcaa70');
  // Face, swept hair, collar and crescent clasp.
  g.save();g.translate(4,-12);g.scale(1-.24*Math.sin(Math.PI*m.pivot/.20),1);g.translate(-4,12);
  paintAn('M-7 -25 Q-6 -37 6 -35 Q18 -33 16 -22 L19 -18 L15 -17 Q12 -5 4 -6 L-3 -11Z','#e8bc9e','#392d43');
  paintAn('M-11 -15 Q-21 -19 -20 -31 L-14 -28 Q-16 -42 -4 -43 L-6 -47 Q10 -47 17 -36 L21 -32 Q15 -30 10 -33 Q6 -25 -2 -21 L1 -28 Q-4 -24 -5 -13Z','#28243b','#b69da5');
  paintAn('M-12 -31 Q-7 -43 9 -39 Q0 -39 -9 -30Z','#75617c');
  paintAn('M8 -23 L15 -24 L12 -21Z','#34273e');
  g.restore();
  paintAn('M-11 -9 Q-2 -5 12 -12 L13 -6 L4 2 L-9 -2Z','#ffa979');
  paintAn('M-8 -3 Q-12 7 -4 7 Q1 7 2 4 Q-1 13 -9 10 Q-16 6 -8 -3Z','#f7ce80');
  g.restore();
  jointLine(lean+4,-72,handX,handY,24,1,7,'#485269');
  g.save();g.translate(handX,handY);g.rotate(angle);
  paintAn('M-10 -2 L7 -2 L7 2 L-10 2Z','#80593e','#e3c18e');
  paintAn('M6 -4 Q32 -4 69 -1 Q48 3 9 4Z','#bfdadf','#426575');
  paintAn('M8 -3 Q36 -4 69 -1 L9 0Z','#f5f8e3');
  paintAn('M4 -7 Q7 -8 10 -4 L8 6 L4 8 L5 2Z','#f2c783');g.restore();g.restore();
}
