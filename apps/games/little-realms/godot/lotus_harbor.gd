extends "res://hamlet.gd"
const PIERS=[Vector3(0,.48,20),Vector3(0,.48,-20)]
const BUOYS=[.19,.39,.61,.82]
const LANE=[-1.,1.,1.,-1.]
const REST=Vector3(-1.7,.48,-19.4)
var raft=Node3D.new()
var canoe=Node3D.new()
var swimmers=[]
var lam
var rope
var splashes=[]
var rings=[]
var stars=[]
var foam=[]
var floaters=[]
var raft_oar
var anchor_node=Node3D.new()
var tether

# All movement, cable supports, light rings and safe positions share this curve.
static func trail(u,kind):
 u=clampf(u,0.,1.)
 if kind==2:
  if u<.28:
   return PIERS[0].lerp(Vector3(-5.,7.6,8.8),u/.28)
  var x=(u-.28)/.72
  return Vector3(-5.*(1.-x),lerpf(7.6,.48,x)-sin(x*PI)*1.06,20.-u*40.)
 if kind==3:return Vector3(-2.77*sin(u*TAU),-.93,lerpf(-20.,20.,u))
 return Vector3(2.91*sin(u*TAU)+.94*sin(u*TAU*2.),.32,20.-u*40.)

static func axis(u,kind):
 var dir=trail(u+.002,kind)-trail(u-.002,kind)
 return Vector3(-dir.z,0,dir.x).normalized()

static func ring_pos(i,kind):
 var f=BUOYS[i]
 return trail(f,kind)+axis(f,kind)*LANE[i]*(0. if kind==2 else 1.65)+Vector3.UP*(1.36 if kind==3 else 1.02)

func bloom(q,s):
 # Two crowns of open petals with a warm seed pod.
 for j in 2:
  for i in 10-j*3:
   var a=TAU*i/(10.-j*3.)+.36*j
   var outward=Vector3(cos(a),0,-sin(a))
   var r=q+outward*(.88-.33*j)*s+Vector3.UP*(.45+.34*j)*s
   add_form("seed",r,Vector3(2.13-.29*j,.41,.91)*s,"e45385" if j==0 else "ffd5dc",Vector3(0,a,.47+.51*j))
 oval(q+Vector3.UP*.94*s,Vector3(.92,.61,.92)*s,"ffca56")

func pad_at(q,s):
 oval(q,Vector3(4.6,.24,4.61)*s,"48a979")
 for i in 9:
  var a=i*TAU/9.
  rod(q+.118*s*Vector3.UP,q+Vector3(1.93*cos(a),.084,1.93*sin(a))*s,.034*s,"92d17a")

func hut(q,s):
 pad_at(q,1.49*s)
 for k in 8:
  var a=TAU*k/8.
  var side=Vector3(cos(a),0,-sin(a))
  var pole=q+side*1.87*s
  rod(pole,pole+Vector3.UP*2.78*s,.19*s,"954939")
  if k%2==0:lantern(pole+Vector3.UP*2.18*s,.69*s)
  for j in 2:
   var p=q+Vector3.UP*(3.47+.83*j)*s+side*(1.46-.55*j)*s
   add_form("seed",p,Vector3(3.17-j*.85,.62,1.87-j*.59)*s,["e95184","ff9ab2"][j],Vector3(0,a,-.51))
 oval(q+Vector3.UP*5.*s,Vector3(.87,1.46,.87)*s,"ffcd4f")
 oval(q+Vector3.UP*.94*s,Vector3(3.66,2.12,3.61)*s,"ffc980")
 oval(q+Vector3(0,.88,1.68)*s,Vector3(1.32,1.7,.43)*s,"693756")

func local_person(bank,col,at,parent):
 var n=preload("res://explorer.gd").new()
 parent.add_child(n)
 n.assemble(bank)
 n.position=at
 oval(Vector3(0,1.27,0),Vector3(.58,.51,.54),col,0.,n)
 oval(Vector3(0,1.97,0),Vector3(1.32,.23,1.37),col,0.,n)
 oval(Vector3(0,2.12,0),Vector3(.84,.42,.89),col,0.,n)
 for i in 4:
  var a=i*TAU/4.
  oval(Vector3(.29*cos(a),2.27,.29*sin(a)),Vector3(.39,.27,.39),"fff8d4",a,n)
 oval(Vector3(0,2.44,0),Vector3(.25,.35,.25),"ffcd4f",0.,n)
 swimmers.append(n)
 return n

func setup(bank):
 # The hamlet's land-based props are not used in this water scene.
 wick.free()
 pack.free()
 rng.seed=2308
 var water=MeshInstance3D.new()
 water.mesh=PlaneMesh.new()
 water.mesh.size=Vector2(220,230)
 var m=ShaderMaterial.new()
 m.shader=preload("res://silk_water.gdshader")
 water.material_override=m
 add_child(water)
 glow("e79a51","ff8d36",.74)
 glow("ffc980","ffb943",.115)
 glow("ffd5dc","ff9caa",.11)
 for i in 135:
  var side=1. if i%2 else -1.
  var q=Vector3(side*rng.randf_range(12.4,49.),.02,rng.randf_range(-50,51))
  var h=rng.randf_range(4.,24.)
  var head=q+Vector3(.85,h,1.38)
  rod(q-Vector3.UP,head,.18,"337e68")
  oval(head,Vector3(10.5,.63,9.3),"38986b",rng.randf_range(-.4,.4))
  if i%4==1:bloom(head,1.48)
  if i%3==0:
   oval(q,Vector3(8.,6.7,7.),"367764")
   oval(q+Vector3.UP*2.74,Vector3(7.61,2.12,6.5),"72b862")
 for i in 22:
  var side=1. if i%2 else -1.
  var q=Vector3(side*rng.randf_range(8.9,11.4),.025,23.-i*2.22)
  pad_at(q,1.26)
  if i%3!=0:bloom(q,1.14 if i%2 else 1.51)
  else:
   for j in 7:
    var p=q+Vector3(1.61*cos(j),0,1.61*sin(j))
    var at=p+Vector3(.36,rng.randf_range(1.9,5.1),.16)
    rod(p,at,.088,"529658")
    oval(at,Vector3(.42,1.39,.42),"ac5e3a",-.15)
 for i in 7:
  var a=(i-3)*.5
  var q=PIERS[1]+Vector3(12.7*sin(a),-.39,-10.5*cos(a))
  hut(q,.82+.18*cos(i*4.))
 for i in 2:
  var p=PIERS[i]
  var sign_z=1. if i==0 else -1.
  for j in 9:
   add_form("box",p+Vector3(0,-.16,sign_z*(j*.68-.2)),Vector3(8.6,.31,.65),"b17240" if j%2 else "cc8a4e")
  for x in [-3.86,3.86]:
   var post=p+Vector3(x,0,sign_z*.4)
   rod(post-Vector3.UP*.6,post+Vector3.UP*4.8,.21,"915139")
   lantern(post+Vector3.UP*4.,.91)
  arch(p+Vector3(-3.86,4.8,sign_z*.4),p+Vector3(3.86,4.8,sign_z*.4),.43)
  for j in 3:
   local_person(bank,["38bcd0","b864d2","f2873f"][j],p+Vector3((j-1)*2.63,0,sign_z*(2.78+sin(j))),self)
 # Walkable twig, steps, and copper pulley cable.
 for i in 14:
  var a=trail(.28*i/14.,2)
  var b=trail(.28*(i+1)/14.,2)
  rod(a-Vector3.UP*.73,b-Vector3.UP*.73,1.3,"774630")
  add_form("box",b-Vector3.UP*.19,Vector3(1.87,.39,.99),"bf8541",Vector3(0,.39,0))
  if i%2==0:oval(a-Vector3(1.12,.52,0),Vector3(3.15,.26,1.51),"7bad3e",-.56)
 for i in 2:
  var p=trail([.28,1.][i],2)
  rod(p+Vector3(-.7,0,0),p+Vector3(-.7,3.16,0),.23,"824331")
  rod(p+Vector3(-1.,2.72,0),p+Vector3(.55,2.72,0),.19,"ffd275")
 for i in 32:
  rod(trail(.28+.72*i/32.,2)+Vector3.UP*2.72,trail(.28+.72*(i+1)/32.,2)+Vector3.UP*2.72,.062,"663929")
 for g in groups.values():batch(g[0],g[1],g[2])
 groups.clear()
 add_child(raft)
 for i in 7:
  oval(Vector3((i-3)*.409,-.18,0),Vector3(.48,.43,4.26),"e4a755" if i%2 else "ad703e",0.,raft)
 for z in [-1.39,1.39]:add_form("box",Vector3(0,-.024,z),Vector3(3.02,.14,.19),"753d2a",Vector3.ZERO,raft)
 raft_oar=rod(Vector3(.72,1.,-.83),Vector3(1.99,-.63,1.35),.13,"713320",raft)
 rod(Vector3(-1.17,0,1.4),Vector3(-1.17,2.64,1.4),.11,"974d34",raft)
 oval(Vector3(-1.17,2.39,1.4),Vector3(.47,.64,.47),"ffcd4f",0.,raft)
 add_child(canoe)
 oval(Vector3(0,.11,0),Vector3(4.32,.71,1.85),"85492d",0.,canoe)
 oval(Vector3(0,.38,0),Vector3(4.32,.37,1.87),"ffc264",0.,canoe)
 for s in [-1.,1.]:
  oval(Vector3(1.8*s,.61,0),Vector3(1.46,.41,1.79),"d75943",s*.49,canoe)
 lam=local_person(bank,"39cedc",Vector3(0,.57,0),canoe)
 lam.rotation.y=PI
 for i in 3:
  oval(Vector3(0,.17,0),Vector3(1.1+i*.54,.16,1.2),"509945",i*.3,anchor_node)
 add_child(anchor_node)
 rope=add_form("box",Vector3.ZERO,Vector3.ONE,"fce8a6",Vector3.ZERO,self)
 for i in 4:
  var ring=add_form("ring",Vector3.ZERO,Vector3(1.55,1.2,1.55),"ffcd4f",Vector3(PI*.5,0,0),self)
  rings.append(ring)
  stars.append(oval(Vector3.ZERO,Vector3(.42,.65,.42),"fffbd8",.26,self))
 for i in 12:foam.append(oval(Vector3.ZERO,Vector3(.38,.053,.16),"cbfff1",0,self))
 for i in 28:
  var p=Vector3(rng.randf_range(-7.,7.),.07,rng.randf_range(-20.,20.))
  floaters.append([oval(p,Vector3(.15,.091,.43),"ffb7c6",i,self),p])
 add_child(take_line())
 for i in 2:
  var o=add_form("ring",Vector3.ZERO,Vector3(1.17,1.,1.17),"93ffdc",Vector3.ZERO,self)
  splashes.append(o)

func take_line():
 tether=Node3D.new()
 add_form("box",Vector3(0,1.96,0),Vector3(.095,1.53,.095),"87482c",Vector3.ZERO,tether)
 add_form("ring",Vector3(0,2.7,0),Vector3(.27,.8,.27),"ffcd4f",Vector3(PI*.5,0,0),tether)
 return tether

func present_water(g,dt):
 var t=g.elapsed
 var k=g.mode()
 var p=g.hero.position
 var travel=g.stage in [1,4]
 var bob=sin(t*3.)*.05
 raft.visible=g.stage==0 or (k==1 and g.stage==1)
 raft.position=p-Vector3.UP*.04 if travel else Vector3(1.85,.32+bob,17.36)
 raft.rotation=Vector3(.016*sin(t*1.7),g.hero.rotation.y,.028*sin(t*2.36))
 raft_oar.rotation.x=-.95+.29*sin(t*4.87)
 tether.visible=k==2 and g.stage==1 and g.u>=.28
 tether.position=p
 var home=Vector3(1.83,.05,-18.05)
 var stuck=Vector3(2.57,.05,-12.8)
 anchor_node.position=stuck+Vector3(0,0,.91)
 anchor_node.visible=g.stage<=2
 canoe.position=stuck.lerp(home,g.tow)
 canoe.position.y+=bob
 canoe.rotation.z=.053*sin(t*2.04)+.21*(1.-g.tow)
 rope.visible=g.stage==2 and (g.casting>0. or g.tow>0.)
 if rope.visible:
  var start=p+Vector3.UP*1.13
  var end=stuck+Vector3(g.aim*4.,.48,0.)
  if g.hooked:end=canoe.position+Vector3.UP*.48
  var d=(end-start)*minf(1.,(1.01-g.casting)*4.5)
  rope.position=start+d*.5
  rope.basis=Basis(Quaternion(Vector3.UP,d.normalized()))*Basis.from_scale(Vector3(.062,d.length(),.062))
 for i in rings.size():
  var pos=ring_pos(i,k)
  rings[i].visible=travel and g.u<BUOYS[i]+.024
  stars[i].visible=rings[i].visible
  rings[i].position=pos
  stars[i].position=pos+Vector3.UP*sin(t*3.+i)*.18
  rings[i].rotation.y=atan2(-axis(BUOYS[i],k).z,axis(BUOYS[i],k).x)
 for i in swimmers.size():
  var n=swimmers[i]
  if n!=lam:n.rotation.y=atan2(n.position.x-p.x,n.position.z-p.z)
  else:n.rotation.y=atan2(canoe.position.x-p.x,canoe.position.z-p.z)
  n.animate(dt,Vector3.ZERO,true)
  if n==lam and g.stage<3:n.parts[1][3].rotation.z=2.48+.51*sin(t*6.)
 for i in foam.size():
  var q=foam[i]
  q.visible=travel and k!=2 and g.moving
  var z=fposmod(t*2.+i*.99,2.7)
  q.position=p+Vector3((.53+z*.45)*(1 if i%2 else -1),0,z*(1. if k==1 else -1.))
  q.position.y=.061
 for arr in floaters:arr[0].position=arr[1]+Vector3(.4*sin(t*.46),bob,.68*sin(t*.83+arr[1].x))
 for i in splashes.size():
  var r=splashes[i]
  r.visible=g.stage==2 or g.stage==4
  r.position=canoe.position if g.stage==2 else p
  r.position.y=.079
  r.scale=Vector3.ONE*(.32+fposmod(i*.91+t*1.22,1.84))
