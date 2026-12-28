extends "res://hamlet.gd"

# The old island in festival dress. Memories correspond to the three lanterns.
const HUES7=["fcaa51","3edeb8","e799ff"]
const WELCOME=Vector3(-1,0,12)
const CIRCLE=Vector3(0,0,5.5)
var floating=[]
var lights7=[]
var crew=[]
var garlands=[]
var guest

func person(bank,at,hue,k):
 var n=preload("res://explorer.gd").new()
 add_child(n)
 n.assemble(bank)
 n.position=at
 n.scale=Vector3.ONE*(.86 if k%3==0 else 1.)
 oval(Vector3(0,1.96,0),Vector3(1.2,.18,1.17),hue,.08,n)
 oval(Vector3(0,2.09,0),Vector3(.83,.51,.83),hue,.08,n)
 oval(Vector3(.36,2.31,0),Vector3(.62,.17,.3),"c0e95b",.62,n)
 oval(Vector3(0,1.26,0),Vector3(.6,.5,.49),hue,0,n)
 crew.append(n)
 return n

func setup(bank):
 super.setup(bank)
 for obj in prize:obj.hide()
 villagers[0].position=CIRCLE+Vector3(1.55,0,-.15)
 villagers[1].position=Vector3(-3.76,0,8.2)
 villagers[2].position=Vector3(4.,0,9.)
 guest=person(bank,Vector3(1.5,0,19.7),"f286ab",1)
 for i in 10:
  var s=-1. if i%2 else 1.
  person(bank,Vector3(s*(4.65+1.52*sin(i*.72)),0,2.35+1.35*i),["e2954a","e66051","75bdb2","c794ed"][i%4],i)
 for i in 3:
  var p=Vector3((i-1)*2.92,1.5,1.55-absf(i-1)*.52)
  var n=Node3D.new()
  add_child(n)
  n.position=p
  rod(p-Vector3.UP*1.5,p-Vector3.UP*.23,.12,"834b37")
  torus(p-Vector3.UP*1.38,.89,1.15,"f6ad46")
  var m=glow(HUES7[i],HUES7[i],.18)
  oval(Vector3.ZERO,Vector3(1.16,1.42,1.16),HUES7[i],0.,n)
  for s in [-1.,1.]:
   oval(Vector3.UP*.65*s,Vector3(.68,.19,.68),"853c26",0,n)
   torus(Vector3.UP*.45*s,.45,.82,"ffe07a",n)
  for j in 6:
   var a=j*TAU/6.
   oval(Vector3(.548*sin(a),0,.548*cos(a)),Vector3(.059,.92,.059),"fff4c7",0,n)
  lights7.append([n,m,p])
 for i in 24:
  var n=Node3D.new()
  add_child(n)
  var a=TAU*i/24.
  n.position=Vector3(sin(a)*(9.+i%3),1.12+i%2,cos(a)*6.-4.5)
  oval(Vector3.ZERO,Vector3(.76,1.06,.76),"ffcd4f" if i%3 else "e79a51",0.,n)
  oval(Vector3.DOWN*.39,Vector3(.56,.14,.56),"d1532d",0.,n)
  floating.append([n,n.position])
 for i in 48:
  garlands.append(oval(Vector3.ZERO,Vector3(.105,.18,.18),["ffcd4f","93ffdc","fffbd8","ff98bf"][i%4],0.,self))
 for g in groups.values():batch(g[0],g[1],g[2])
 groups.clear()
 sun_level=1.

func festival(g,dt):
 present(g,dt)
 var t=g.elapsed
 mark.visible=g.stage<2
 for dot in path:
  if g.stage>=2:dot.hide()
 for obj in prize:obj.hide()
 var dest=g.hero.position+Vector3(-1.3,0,.78) if g.stage<=1 else CIRCLE+Vector3(-1.56,0,-.29)
 var prev=guest.position
 guest.position=guest.position.move_toward(dest,dt*6.35)
 for n in crew:
  var v=(n.position-prev)/maxf(.001,dt) if n==guest else Vector3.ZERO
  if v.length()<.1:n.rotation.y=atan2(n.position.x-g.hero.position.x,n.position.z-g.hero.position.z)
  n.animate(dt,v,true)
  if n!=guest:
   var a=sin(t*4.+n.position.z)
   n.parts[1][3].rotation.z=2.05+.45*a
   if g.stage>=4:n.position.y=maxf(0,a)*.24
 for i in 3:
  var f=lights7[i]
  var active=g.order.slice(0,g.notes).has(i)
  var pulse=g.stage==2 and g.blink==i
  f[0].position=f[2]+Vector3.UP*((.38 if active else 0.)+.12*sin(2.*t+i))
  f[0].scale=Vector3.ONE*(1.22 if pulse else 1.)
  f[1].emission_energy_multiplier=1.52 if pulse else (.68 if active else .04)
 for i in floating.size():
  var a=floating[i]
  var up=maxf(0.,g.released-.07*(i%12))*(1.3+.34*(i%5))
  a[0].visible=up>0.
  a[0].position=a[1]+Vector3(sin(t*.53+i)*.62,up+.3*sin(i+t),-up*.22)
 for i in garlands.size():
  var a=i*2.4+t*.49
  var r=1.6+i%6
  var p=garlands[i]
  p.visible=g.stage>=3
  p.position=CIRCLE+Vector3(cos(a)*r,1.+fposmod(i*1.9+t*1.35,6.2),sin(a)*r-3.)
  p.rotation=Vector3(a*1.1,a,.72*a)
