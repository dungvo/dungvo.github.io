/* Canvas atlas cells face right. Physics positions and history are in world space. */
class MoonArsenal {
  constructor(hero) {
    this.clock = 0;
    this.spread=1;
    this.cooldown = 1;
    this.center = {x:hero.x, y:hero.y-92};
    this.blades = Array.from({length:3}, (_, i) => ({
      ...this.orbit(i), mode:'orbit', angle:0, time:0, history:[]
    }));
    this.spirit = {...this.center, angle:-0.7, history:[], life:0};
    this.edge = {history:[]};
  }
  orbit(i) {
    const t = this.clock * (1.9 + i*.14) + i*2.094;
    return {x:this.center.x + Math.cos(t)*(60+i*9)*this.spread,
      y:this.center.y - i*10 + Math.sin(t*1.01)*(19+i*6) + Math.cos(t)*12};
  }
  launch(hero, boss, focus) {
    if (Math.abs(hero.x-boss.x) > (focus ? 410 : 290) ||
        this.blades.some(blade => blade.mode !== 'orbit')) return false;
    this.blades.forEach((blade,i) => {
      blade.mode = 'wind';
      blade.time = -i*.16;
    });
    this.cooldown = focus ? 2.8 : 3.9;
    return true;
  }
  summon(hero) {
    Object.assign(this.spirit,{x:hero.x-hero.face*40,y:hero.y-116,life:4,history:[],guard:true});
  }
  update(dt, hero, boss, shots, impact) {
    this.clock += dt;
    this.cooldown -= dt;
    const follow = 1-Math.exp(-dt*10);
    this.center.x += (hero.x-this.center.x)*follow;
    this.center.y += (hero.y-92-this.center.y)*follow;
    if(this.cooldown<=0) this.launch(hero,boss,false);
    const move = (actor,x,y) => {
      const dx=x-actor.x, dy=y-actor.y;
      if(Math.hypot(dx,dy)>.015) actor.angle=Math.atan2(dy,dx);
      actor.x=x; actor.y=y;
    };
    this.blades.forEach((blade,i) => {
      const home=this.orbit(i);
      blade.time+=dt;
      if(blade.mode==='orbit' || blade.mode==='wind') {
        const pull=blade.mode==='wind'? Math.max(0,blade.time)/.22 : 0;
        move(blade, home.x-Math.sign(boss.x-hero.x)*pull*22, home.y-pull*18);
        if(pull>=1) {
          blade.mode='strike'; blade.time=0;
          blade.start={x:blade.x,y:blade.y};
          blade.bend={x:blade.x+(boss.x-blade.x)*.35,y:Math.min(blade.y,boss.y-125)-80-i*20};
        }
      } else {
        const striking=blade.mode==='strike';
        const t=Math.min(1,blade.time/(striking?.40:.64));
        const u=striking?t*t*(3-2*t):Math.sin(t*Math.PI/2);
        const target=striking?{x:boss.x+(i-1)*22,y:boss.y-116+i*9}:home;
        const curve=axis=>(1-u)**2*blade.start[axis]+2*(1-u)*u*blade.bend[axis]+u*u*target[axis];
        move(blade,curve('x'),curve('y'));
        if(t===1) {
          if(striking) {
            impact(4,blade.x,blade.y);
            blade.start={x:blade.x,y:blade.y};
            blade.bend={x:blade.x+Math.sign(blade.x-home.x)*65,y:blade.y+95-i*16};
          }
          blade.mode=striking?'return':'orbit'; blade.time=0;
        }
      }
      this.trace(blade,dt);
    });
    const spirit=this.spirit;
    if(spirit.life>0) {
      spirit.life-=dt;
      const missile=spirit.guard && shots.find(s=>Math.hypot(s.x-hero.x,s.y-hero.y+90)<135);
      const assisting=hero.attack>0 && Math.abs(hero.x-boss.x)<200;
      const x=missile?missile.x:assisting?boss.x:hero.x-hero.face*46;
      const y=missile?missile.y:assisting?boss.y-108:hero.y-134+Math.sin(this.clock*3)*8;
      move(spirit,spirit.x+(x-spirit.x)*follow,spirit.y+(y-spirit.y)*follow);
      if(missile && Math.hypot(x-spirit.x,y-spirit.y)<24) {
        missile.life=0; spirit.guard=false; emit(x,y,1,100,.35);
      }
      if(assisting && !spirit.assisted && Math.abs(spirit.x-x)<40) {
        spirit.assisted=true; impact(3,spirit.x,spirit.y);
      }
      if(!assisting) spirit.assisted=false;
      this.trace(spirit,dt);
    }
    if(hero.attack>0) {
      const swing=(1-hero.attack/.32)*2.65-1.5;
      this.edge.x=hero.x+hero.face*(22+Math.cos(swing)*75);
      this.edge.y=hero.y-81+Math.sin(swing)*46;
      this.trace(this.edge,dt);
    } else this.ageTrace(this.edge,dt);
  }
  ageTrace(actor,dt) {
    for(const mark of actor.history) mark.age+=dt;
    while(actor.history.length && actor.history[0].age>.19) actor.history.shift();
  }
  trace(actor,dt) {
    this.ageTrace(actor,dt);
    const last=actor.history.at(-1);
    if(!last || last.age>=.015) actor.history.push({x:actor.x,y:actor.y,age:0});
  }
  draw(ctx,atlas,front,paint) {
    if(!atlas.complete || !atlas.naturalWidth) return;
    const stamp=(cell,x,y,angle,w,h,alpha)=>{
      ctx.save(); ctx.translate(x,y); ctx.rotate(angle); ctx.globalAlpha=alpha;
      ctx.drawImage(atlas,cell*128,0,128,144,-w/2,-h/2,w,h); ctx.restore();
    };
    const ribbon=(actor,width)=>{
      if(!paint)return;
      ctx.save(); ctx.globalCompositeOperation='lighter';
      const marks=actor.history;
      if(marks.length>=3){
        const sides=[[],[]];
        for(let j=0;j<marks.length;j++){
          const m=marks[j], prev=marks[Math.max(0,j-1)], next=marks[Math.min(marks.length-1,j+1)];
          const dx=next.x-prev.x,dy=next.y-prev.y,len=Math.hypot(dx,dy)||1;
          const radius=width*.068*Math.max(0,1-m.age/.19)*Math.sin((j+.4)/marks.length*2.45);
          sides[0].push([m.x-dy/len*radius,m.y+dx/len*radius]);
          sides[1].push([m.x+dy/len*radius,m.y-dx/len*radius]);
        }
        const first=marks[0],last=marks.at(-1);
        const color=ctx.createLinearGradient(first.x,first.y,last.x+.01,last.y);
        color.addColorStop(0,'#668eac00');color.addColorStop(.55,'#81c4de58');color.addColorStop(1,'#dafff3c4');
        ctx.fillStyle=color;ctx.beginPath();ctx.moveTo(...sides[0][0]);
        for(const pt of sides[0])ctx.lineTo(...pt);
        for(const pt of sides[1].reverse())ctx.lineTo(...pt);
        ctx.closePath();ctx.fill();
        const tail=marks[Math.max(0,marks.length-4)];
        stamp(2,(last.x+tail.x)/2,(last.y+tail.y)/2,Math.atan2(last.y-tail.y,last.x-tail.x),
          Math.hypot(last.x-tail.x,last.y-tail.y)+3,width*.6,.55);
      }
      ctx.restore();
    };
    for(const blade of this.blades) {
      if((blade.mode!=='orbit' || blade.y>this.center.y-10)!==front)continue;
      ribbon(blade,64);
      stamp(0,blade.x,blade.y,blade.angle,62,65,front?1:.8);
    }
    if(front){
      ribbon(this.edge,100);
      if(this.spirit.life>0){
        ribbon(this.spirit,70);
        stamp(1,this.spirit.x,this.spirit.y,this.spirit.angle,98,88,Math.min(1,this.spirit.life*3));
      }
    }
  }
}
