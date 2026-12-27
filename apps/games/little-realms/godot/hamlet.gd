extends "res://grove.gd"
const START=Vector3(0,0,19)
const AT=[Vector3(-3,0,7),Vector3(-13,0,-3),Vector3(13,0,-6)]
const NAMES=["Mộc","Hạ","Sim"]
const HUES=["ec6844","2bab8e","a480ed"]
const BOTTLE=Vector3(-7,0,16)
const SEED=Vector3(-13,0,6)
const BLOOMS=[Vector3(11,0,10),Vector3(16,0,1)]
const TOWER=Vector3(0,0,-4.7)
const BASE=Vector3(0,0,-1.4)
var villagers=[]
var prize=[]
var path=[]
var houses=[]
var fire=[]
var wick=Node3D.new()
var mark
var shadow
var sun_level=0.
var flames
var door_light
var pack=Node3D.new()
var motes=[]

func rod(a,b,r,c,base=null):
 var d=b-a
 return add_form("box",(a+b)*.5,Vector3(r,d.length(),r),c,Basis(Quaternion(Vector3.UP,d.normalized())).get_euler(),base)

func torus(p,r,t,c,parent=null):
 return add_form("ring",p,Vector3(r,t,r),c,Vector3.ZERO,parent)

func glow(c,hue,energy):
 var m=tint(c)
 m.emission_enabled=true
 m.emission=Color(hue)
 m.emission_energy_multiplier=energy
 return m

func lantern(at,s):
 rod(at+Vector3.UP*.7*s,at+Vector3.UP*1.42*s,.045*s,"65332a")
 oval(at,Vector3(.92,1.31,.92)*s,"e79a51")
 for side in [-1,1]:
  oval(at+Vector3.UP*.62*s*side,Vector3(.58,.16,.58)*s,"772d24")
 rod(at-Vector3.UP*.63*s,at-Vector3.UP*1.14*s,.088*s,"e85c34")

func arch(a,b,drop):
 var last=a
 for j in 12:
  var t=(j+1)/12.
  var k=a.lerp(b,t)-Vector3.UP*sin(t*PI)*drop
  rod(last,k,.043,"794932")
  if j%3==1:lantern(k-Vector3.UP*.74,.54)
  last=k

func blossom(p,s,c,base=null):
 rod(p,p+Vector3.UP*s,.09*s,"589847",base)
 for i in 8:
  var a=TAU*i/8.
  var q=p+Vector3(.43*cos(a),1.,.43*sin(a))*s
  add_form("seed",q,Vector3(.95,.18,.45)*s,c,Vector3(0,-a,.45),base)
 oval(p+Vector3.UP*1.17*s,Vector3(.51,.27,.51)*s,"fec95b",0.,base)

func cottage(p,s,k):
 var a=atan2(-p.x,-p.z)
 var face=Vector3(sin(a),0,cos(a))
 var right=Vector3(face.z,0,-face.x)
 var color=["d34739","ba4b37","84488e","12937c"][k%4]
 oval(p+Vector3.UP*2.*s,Vector3(6.,6.2,6.)*s,"c78957")
 for tier in 2:
  for j in 12:
   var t=j*TAU/12.+.28*tier
   var r=(2.32-1.22*tier)*s
   var q=p+Vector3(cos(t)*r,(4.48+tier*1.12)*s,sin(t)*r)
   add_form("seed",q,Vector3(3.91-tier,.64,2.16)*s,color if j%2 else Color(color).lightened(.16).to_html(false),Vector3(0,-t,-.47-tier*.19))
 oval(p+Vector3.UP*6.29*s,Vector3(.86,1.34,.86)*s,"f6ad46")
 rod(p+Vector3.UP*6.2*s,p+Vector3(.38,7.34,.14)*s,.17,"71983b")
 oval(p+Vector3(1.06,7.19,.12)*s,Vector3(2.3,.36,1.18)*s,"7cb442",.38)
 for size in [1.,.79]:
  var at=p+(face*(2.91+.28*(1.-size))+Vector3.UP*.81)*s
  add_form("seed",at,Vector3(2.42*size,3.63*size,.49)*s,"663623" if size==1. else "18665c",Vector3(0,a,0))
 oval(p+(face*3.34+Vector3.UP+right*.48)*s,Vector3(.21,.21,.21)*s,"ffcd4f")
 for side in [-1,1]:
  var at=p+(face*2.48+right*side*1.72+Vector3.UP*2.46)*s
  oval(at,Vector3(1.07,1.27,1.07)*s,"ffcb72")
  rod(at+face*.52*s-Vector3.UP*.58*s,at+face*.52*s+Vector3.UP*.58*s,.072*s,"794129")
  rod(at+face*.55*s-right*.54*s,at+face*.55*s+right*.54*s,.068*s,"794129")
 houses.append(p)

func build_tower():
 var foot=TOWER
 for i in 3:
  oval(foot+Vector3.UP*(.22+i*.23),Vector3(5.6-i*.65,.59,5.6-i*.65),"845134" if i!=1 else "fcaf56")
 for i in 10:
  var a=TAU*i/10.
  var d=Vector3(cos(a),0,sin(a))
  add_form("seed",foot+d*1.62+Vector3.UP*1.27,Vector3(2.71,.37,1.23),"dd6046" if i%2 else "ffac54",Vector3(0,-a,.69))
  rod(foot+d*1.18+Vector3.UP,foot+d*1.18+Vector3.UP*5.25,.087,"9f5f35")
  add_form("seed",foot+d*1.32+Vector3.UP*5.65,Vector3(3.08,.42,1.51),"20846d" if i%2 else "418555",Vector3(0,-a,-.47))
 for y in [1.54,2.,4.96,5.25]:torus(foot+Vector3.UP*y,1.4,2.54,"e48c43")
 oval(foot+Vector3.UP*6.47,Vector3(.94,1.72,.94),"f6ad46")
 add_child(wick)
 wick.position=foot+Vector3.UP*3.28
 oval(Vector3.ZERO,Vector3(2.23,3.39,2.23),"ffe07a",0.,wick)
 oval(Vector3(.24,1.38,0),Vector3(.97,1.49,.9),"ffe07a",.32,wick)
 for i in 18:
  var spark=oval(Vector3.ZERO,Vector3(.11,.2,.11),"fffbd8",0.,self)
  fire.append(spark)
 light=OmniLight3D.new()
 light.light_color=Color("ffae51")
 light.omni_range=15.
 light.position=foot+Vector3(0,3.24,2.32)
 light.shadow_enabled=false
 add_child(light)

func around_lamp(p,q,radius=2.87):
 var to=q-p
 if p.length()>16.5 and p.normalized().dot(q.normalized())<.966:return p.normalized()*14.
 if to.length_squared()<.02:return q
 var a=TOWER-p
 var foot=p+to*clampf(a.dot(to)/to.length_squared(),0.,1.)
 if foot.distance_to(TOWER)<radius:
  var r=p-TOWER
  var theta=r.signed_angle_to(q-TOWER,Vector3.UP)
  if r.length()<radius+.08:return TOWER+r.normalized()*(radius+.93)
  return TOWER+r.normalized().rotated(Vector3.UP,clampf(theta,-.72,.72))*(radius+1.33)
 return q

func plant_at(_p):
 return true

func setup(bank):
 rng.seed=775
 var leaf=MeshInstance3D.new()
 leaf.mesh=PlaneMesh.new()
 leaf.mesh.size=Vector2(52,52)
 var material=ShaderMaterial.new()
 material.shader=preload("res://lotus.gdshader")
 leaf.material_override=material
 add_child(leaf)
 var water=MeshInstance3D.new()
 water.mesh=PlaneMesh.new()
 water.mesh.size=Vector2(410,410)
 water.position.y=-2.
 material=ShaderMaterial.new()
 material.shader=preload("res://lagoon.gdshader")
 water.material_override=material
 add_child(water)
 flames=glow("e79a51","ff932f",.03)
 door_light=glow("ffcb72","ffd683",.28)
 glow("ffe07a","ffab24",3.7)
 glow("fec95b","ffa535",.78)
 glow("f6ad46","ffb94d",.42)
 glow("ec6844","db4522",.16)
 for i in 86:
  var a=i*TAU/86.
  var p=Vector3(cos(a),0,sin(a))
  var pos=p*22.8
  oval(pos,Vector3(2.55,1.06,2.55),"368059")
  if i%3==0 and (absf(pos.x)>3. or pos.z<0.):blossom(pos,1.24,"ff9875" if i%2 else "ffcf83")
  for j in 2:
   var q=p*rng.randf_range(29.,66.)
   var h=rng.randf_range(9.,33.)
   var r=rng.randf_range(2.5,6.4)
   if not plant_at(q):continue
   if j==0:
    rod(q-Vector3.UP*2.,q+Vector3.UP*h,.62,"23584c")
    oval(q+Vector3.UP*h,Vector3(r*3,.65,r*2.2),"2a655c",.27)
   else:
    oval(q-Vector3.UP*1.96,Vector3(r*1.6,.19,r*1.8),"477d59")
    if i%4==0:blossom(q-Vector3.UP*1.9,r*.41,"efa7bb")
 for j in 8:
  var angle=(j-3.5)*.536
  var p=Vector3(20.6*sin(angle),0,-20.6*cos(angle))
  cottage(p,.97+.17*sin(j*2.),j)
 for s in [-1,1]:
  cottage(Vector3(s*15.3,0,13.8),.83,2 if s<0 else 3)
  for z in [15.,5.,-7.,-15.]:
   var q=Vector3(s*(9 if absf(z)==15. else 15),0,z)
   rod(q,q+Vector3.UP*7.55,.17,"89432a")
   oval(q+Vector3.UP*7.59,Vector3(.48,.69,.48),"f6ad46")
   lantern(q+Vector3.UP*4.8,.77)
   if z!=15.:
    var last_z={5.:15.,-7.:5.,-15.:-7.}[z]
    arch(q+Vector3.UP*7.2,Vector3(s*(9 if last_z==15. else 15),7.2,last_z),1.34)
 for z in [15,-15]:arch(Vector3(-9,7.4,z),Vector3(9,7.4,z),1.18)
 for i in 110:
  var a=i*2.4
  var p=Vector3(cos(a),0,sin(a))*rng.randf_range(17.8,22.)
  if absf(p.x)<3.15 and p.z>16.:continue
  blossom(p,rng.randf_range(.41,1.58),["ef7285","fff2c9","e0a6fa"][i%3])
 for i in 80:
  var a=i*TAU/80.
  var pos=Vector3(cos(a),0,sin(a))*13.83
  oval(pos,Vector3(.44,.15,.32),"c49158")
 for i in 3:
  var n=preload("res://explorer.gd").new()
  n.position=AT[i]+Vector3(-1.21,0,-.49)
  add_child(n)
  n.assemble(bank)
  var hue=HUES[i]
  oval(Vector3(0,2.,0),Vector3(1.26,.17,1.18),hue,0.,n)
  oval(Vector3(0,2.14,0),Vector3(.79,.47,.81),hue,0.,n)
  oval(Vector3(.3,2.22,0),Vector3(.49,.1,.21),"bade54",.69,n)
  oval(Vector3(0,1.28,0),Vector3(.56,.51,.46),hue,0.,n)
  villagers.append(n)
 for k in range(3):
  for i in range(3-k):
   var at=AT[1]+Vector3(-2.74,.53+k,1.17+i+.5*k)
   add_form("box",at,Vector3(1.4,.92,.95),"ad5b33")
   for y in [-.33,.33]:add_form("box",at+Vector3(0,y,0),Vector3(1.48,.13,1.),"edb866")
 for i in 6:
  var p=AT[2]+Vector3(1.52,0,-2.+i*.7)
  blossom(p,1.7,"ff98bf")
 build_tower()
 for g in groups.values():batch(g[0],g[1],g[2])
 groups.clear()
 for i in 4:
  var token=Node3D.new()
  add_child(token)
  token.position=[SEED,BLOOMS[0],BLOOMS[1],BOTTLE][i]
  if i in [1,2]:blossom(Vector3.ZERO,1.36,"ffcd4f",token)
  elif i==0:
   oval(Vector3(0,1.,0),Vector3(.86,1.12,.86),"ffcd4f",.42,token)
   oval(Vector3(.34,1.43,0),Vector3(.87,.1,.3),"9cdb58",.44,token)
  else:
   oval(Vector3(0,.59,0),Vector3(.89,1.09,.89),"ffac54",0.,token)
   add_form("box",Vector3(0,1.13,0),Vector3(.33,.42,.33),"f6ad46",Vector3.ZERO,token)
   oval(Vector3(0,1.37,0),Vector3(.48,.26,.48),"92432e",0.,token)
  torus(Vector3.UP*.14,.92,1.1,"ffcd4f",token)
  prize.append(token)
 for i in 28:motes.append(oval(Vector3.ZERO,Vector3(.07,.08,.07),"ffeda4",0.,self))
 for i in 9:path.append(oval(Vector3.ZERO,Vector3(.15,.06,.15),"ffeda4",0.,self))
 add_child(pack)
 add_form("box",Vector3(0,1.18,.28),Vector3(.53,.61,.25),"893f25",Vector3.ZERO,pack)
 add_form("box",Vector3(0,1.34,.39),Vector3(.59,.21,.16),"d2853e",Vector3.ZERO,pack)
 add_form("box",Vector3(0,1.28,.48),Vector3(.115,.15,.056),"ffcd4f",Vector3.ZERO,pack)
 mark=torus(Vector3.ZERO,1.3,1.5,"ffcd4f",self)
 shadow=oval(Vector3.ZERO,Vector3(1.1,.021,.67),"20343e",0.,self)

func present(g,dt):
 var t=g.elapsed
 var p=g.hero.position
 pack.transform=g.hero.transform
 shadow.position=p+Vector3.UP*.03
 var at=g.goal()
 var toward=g.waypoint() if p.distance_to(at)>1.4 else at
 mark.position=at+Vector3.UP*.073
 mark.visible=g.stage<5 and g.stage!=1
 for i in path.size():
  var d=(i+fposmod(t*1.76,1.))*1.25
  path[i].visible=mark.visible and d<p.distance_to(toward)-.5
  path[i].position=p+p.direction_to(toward)*d+Vector3.UP*.117
 for n in villagers:
  n.rotation.y=atan2(n.position.x-p.x,n.position.z-p.z)
  n.animate(dt,Vector3.ZERO,true)
 for i in motes.size():
  motes[i].position=Vector3(18.*sin(8.*i+t*.07),1.68+1.28*cos(i+t*.92),17.*cos(5.*i+t*.061))
 prize[0].visible=not g.found and not g.lit
 prize[1].visible=g.flowers<1 and not g.lit
 prize[2].visible=g.flowers<2 and not g.lit
 prize[3].visible=g.stage==0 and not g.oil
 sun_level=move_toward(sun_level,1. if g.lit else 0.,dt*1.36)
 wick.visible=g.lit
 wick.scale=Vector3.ONE*sun_level*(1.+.05*sin(6.*t))
 light.light_energy=sun_level*(5.2+.33*sin(6.*t))
 flames.emission_energy_multiplier=.06+sun_level*3.1
 door_light.emission_energy_multiplier=.28+sun_level*1.78
 for i in fire.size():
  var a=i*2.4+t*.83
  fire[i].visible=g.lit
  fire[i].position=TOWER+Vector3(cos(a)*1.78,2.+6.*fposmod(t*.25+i*.31,1.),sin(a)*1.78)
