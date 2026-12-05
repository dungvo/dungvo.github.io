// World coordinates are shared with the hit tests in quality-slice.js.
function courtBackdrop() {
  const drift = (p.x + b.x - W) * .025;
  g.fillStyle = '#111223';
  g.fillRect(-12, -12, W+24, H+24);
  if (ready(I.hall)) g.drawImage(I.hall,-20-drift,0,1000,H);
  for (let i=0;i<33;i++) {
    const u=(clock*(4+i%4)+i*47)%W;
    const y=(clock*(3+i%3)+i*81)%(F-20);
    g.fillStyle=i%4?'#fcdfa354':'#f1c5ff95';
    g.beginPath(); g.ellipse(u+7*Math.sin(y*.04+i),y,i%4?1:2.5,1,i+clock*.5,0,TAU); g.fill();
  }
}
function bronzeGuardian() {
  if (!ready(I.shell) || !ready(I.clapper)) return;
  const tell=b.state==='tell'?cl(b.age/b.pattern.tell):0;
  const release=b.state==='strike'?Math.exp(-5*b.age):0;
  const recoil=b.flash>0?Math.sin((1-b.flash/.16)*Math.PI)*.12*Math.sign(b.x-p.x):0;
  const angle=recoil+b.face*(.13*tell-.31*release)+cl(b.velocity/1800,-.27,.27);
  g.save(); g.translate(b.x,b.y-8); g.rotate(angle);
  g.scale(1+.07*release,1-.07*release);
  // The two cloth seals hang from the shoulder of the bell. Their free
  // ends drag behind a vault, then overshoot as the bronze shell settles.
  for(const side of [-1,1]){
    const flutter=Math.sin(clock*4.3+side)*5;
    const drag=cl(-b.velocity*.10,-35,35)+flutter;
    g.save();g.translate(side*35,-121);g.scale(side,1);
    const tip=28+side*drag, lift=Math.abs(drag)*.55;
    g.beginPath();g.moveTo(0,0);g.bezierCurveTo(24,9,12,54,tip+17,79-lift);
    g.lineTo(tip+7,76-lift);g.lineTo(tip+4,86-lift);
    g.bezierCurveTo(12,67,15,25,-7,5);g.closePath();
    g.fillStyle=b.phase===2?'#9b424b':'#573b5b';g.fill();
    g.strokeStyle='#c6a16e';g.lineWidth=1.8;g.stroke();
    g.beginPath();g.moveTo(6,10);g.quadraticCurveTo(18,30,16,44);g.stroke();
    g.restore();
  }
  // The casting arm lifts a handbell before a strike. Its wrist trails
  // the shoulder on release; both use the same attack clock as the hit.
  g.save();g.scale(b.face,1);g.translate(44,-75);
  g.rotate(-.32-tell*.98+release*.95);
  g.fillStyle='#3a3045';g.strokeStyle='#242031';g.lineWidth=3;
  g.beginPath();g.moveTo(-12,-8);g.quadraticCurveTo(12,-18,28,-5);
  g.lineTo(52,-26);g.lineTo(59,-17);g.lineTo(32,12);
  g.quadraticCurveTo(13,16,-10,6);g.closePath();g.fill();g.stroke();
  g.translate(55,-23);g.rotate(.23+release*.37);
  g.fillStyle='#b78c69';g.fillRect(-3,-20,6,28);
  g.beginPath();g.moveTo(-7,0);g.quadraticCurveTo(-9,15,-18,20);
  g.quadraticCurveTo(0,29,18,20);g.quadraticCurveTo(8,12,7,0);
  g.closePath();g.fill();g.stroke();g.restore();
  const swing=.24*Math.sin(clock*4)+angle*1.8;
  g.save(); g.translate(0,-59); g.rotate(swing);
  g.drawImage(I.clapper,-15,-7,30,61); g.restore();
  g.drawImage(I.shell,-100,-155,200,176);
  if(b.phase===2 || tell>0 || b.flash>0){
    g.globalCompositeOperation='lighter';
    light(0,-32,50,b.flash>0?'#fff4d3b0':'#ff91356b',.28+tell*.72+(b.flash>0?.7:0));
  }
  g.restore();
}
function watchFighter() {
  const toBoss=Math.sign(b.x-p.x)||1, distance=Math.abs(b.x-p.x);
  const tell=b.state==='tell', strike=b.state==='strike', id=b.pattern.id;
  let direction=distance>108?toBoss:0;
  const rally=clock%9;
  if(rally>5 && rally<7.4){
    const edge=b.x>W/2?70:W-70;
    direction=Math.abs(edge-p.x)>24?Math.sign(edge-p.x):0;
    if(distance>130)act('fire');
  }
  if(distance>110 && b.state==='tell')act('tide');
  if(b.phase===2 && b.state==='recover')act('fusion');
  if(distance<380 && rally<.16)act('skill');
  if(distance<220 && b.phase===2)act('spirit');
  if(tell && id==='sweep' && distance<180) direction=-toBoss;
  if(tell && b.age>b.pattern.tell*.78 && ['slam','sweep','ultimate'].includes(id)) act('jump');
  if(shots.some(s=>Math.abs(s.x-p.x)<95 && (s.x-p.x)*s.vx<0)) act('jump');
  if(strike && distance<110 && p.dashCd<=0 && p.y<F-16){
    p.face=toBoss;act('dash');
  }
  keys.delete('left'); keys.delete('right');
  if(direction)keys.add(direction>0?'right':'left');
  if((b.state==="recover" || (clock%1.45)<.32) && distance<129 && Math.abs(p.y-b.y)<108 && !tell && !strike && p.dash<=0){
    if(p.attack<=0 && p.missRecovery<=0){p.face=toBoss;act('attack');}
  }
  if(id==='volley' && tell) act('spirit');
  if(b.state==='recover' && distance>180) act('skill');
}
function setWatch(value) {
  watching=value;keys.clear();
  $('watch').setAttribute('aria-pressed',String(value));
  $('watch').textContent=value?'Cầm kiếm chơi':'Xem tự đấu';
}

let courtAudio;
function courtTone(kind) {
  if (!courtAudio || courtAudio.state!=='running') return;
  const now=courtAudio.currentTime;
  const bell=kind==='bell', hit=kind==='contact';
  const base=bell?105:hit?510:850, length=bell?.85:hit?.12:.09;
  for(const ratio of (bell?[1,2.41,4.13]:[1,1.57])){
    const osc=courtAudio.createOscillator(), gain=courtAudio.createGain();
    osc.type=bell?'sine':'triangle';
    osc.frequency.setValueAtTime(base*ratio,now);
    osc.frequency.exponentialRampToValueAtTime(base*ratio*(bell?.98:.38),now+length);
    gain.gain.setValueAtTime(.001,now);
    gain.gain.exponentialRampToValueAtTime((bell?.10:.032)/ratio,now+.008);
    gain.gain.exponentialRampToValueAtTime(.0001,now+length);
    osc.connect(gain).connect(courtAudio.destination);osc.start(now);osc.stop(now+length);
  }
}
document.getElementById('sound').addEventListener('click',async event=>{
  const button=event.currentTarget;
  const Audio=window.AudioContext||window.webkitAudioContext;
  if(!Audio)return;
  if(!courtAudio)courtAudio=new Audio();
  if(button.getAttribute('aria-pressed')==='true') await courtAudio.suspend();
  else await courtAudio.resume();
  button.setAttribute('aria-pressed',String(courtAudio.state==='running'));
  button.textContent=courtAudio.state==='running'?'Tắt âm thanh':'Bật âm thanh';
});
