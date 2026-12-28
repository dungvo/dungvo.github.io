extends "res://festival.gd"
# All coordinates are centimetres relative to the sign under the cassava.
# The same four centres and bridge widths constrain the guides, the player and the artwork.
const BANK=[Vector2(0,10),Vector2(-3,-5),Vector2(3,-20),Vector2(0,-36)]
const RAD=[5.4,6.,6.,7.25]
const HALF=2.26
const TRIBE=["e24732","393950","faa72c"]
const BAND=["ffde77","70e2f1","ff9977"]
const FLOWERS=["ff8352","ffb740","ff7992","f9efb0","fa6477"]
const PATHCOL=["da9343","b96130","d48336","ba5e36"]
const Water=preload("res://reed_water.gdshader")
var crossings=[]
var convoy=[]
var cavalry=[]
var trapped=[]
var opposition=[]
var perch=[]
var scatter=[]
var fire_arc=[]
var pennants=[]
var beacon_ring
var block_ring
var target_disc
var danger
var timer_ring
var incoming
var field
var halo
var laurel
var squad_lights=[]
var sparks_fx

static func point(p,y=0.):
 return Vector3(p.x,y,p.y)

static func supported(p,last):
 for i in range(last+1):
  if p.distance_squared_to(BANK[i])<=pow(RAD[i]-.48,2.):return true
  if i>0 and p.distance_to(Geometry2D.get_closest_point_to_segment(p,BANK[i-1],BANK[i]))<=HALF-.41:return true
 return false

static func stop_edge(p,last):
 if supported(p,last):return p
 var best=BANK[0]
 for i in range(last+1):
  var q=BANK[i]+(p-BANK[i]).limit_length(RAD[i]-.49)
  if q.distance_squared_to(p)<best.distance_squared_to(p):best=q
  if i==0:continue
  var projection=Geometry2D.get_closest_point_to_segment(p,BANK[i-1],BANK[i])
  q=projection+(p-projection).limit_length(HALF-.42)
  if q.distance_squared_to(p)<best.distance_squared_to(p):best=q
 return best

func island(i):
 var r=RAD[i]
 var center=BANK[i]
 var x=center.x
 var z=center.y
 jar(x,-1.09,z,r*2.,1.83,"683629")
 jar(x,-.43,z,r*2.06,.49,"b8653c")
 jar(x,-.13,z,r*2.,.31,["bdd653","8cc455","c1ca51","81b955"][i])
 jar(x,.019,z,r*1.65,.058,"a5bf4e" if i!=2 else "d7a253")
 for j in 39:
  var a=j*TAU/39.
  var pt=center+Vector2(cos(a),sin(a))*r
  var clear=false
  for other in [i-1,i+1]:
   if other<0 or other>=BANK.size():continue
   if pt.distance_to(Geometry2D.get_closest_point_to_segment(pt,center,BANK[other]))<HALF+.88:clear=true
  if clear:continue
  var col=["528d44","80bd43","9cca50"][j%3]
  var leaf=Vector3(.38,.16,1.56)
  add("orb",point(pt,.02),leaf,col,Vector3(.34,PI*.5-a,0))
  o(pt.x,-.68,pt.y,1.2,1.64,1.33,"995839" if j%2 else "804334")
  if j%4==0:
   flower(point(pt,.01),.34+.08*(j%3),j)
 for j in 29:
  var a=j*2.399
  var u=center+Vector2(sin(a),cos(a))*(sqrt((j+1.)/31.)*r*.81)
  o(u.x,.042,u.y,.46,.024,.19,"b2d55e" if i!=2 else "ebc678",Vector3(0,a,0))
 for j in 8:
  var a=j*PI/4.
  var q=center+Vector2(sin(a),cos(a))*2.43
  o(q.x,.061,q.y,.13,.021,.5,"ffdc76",Vector3(0,a,0))

func flower(p,r,j):
 rod(p,p+Vector3.UP*r*1.46,r*.085,"418e53")
 for k in 6:
  var a=k*PI/3.+.71*j
  var mid=Vector3(sin(a),.11,cos(a))*.46*r
  add("orb",p+Vector3.UP*r*1.53+mid,Vector3(.56,.23,.97)*r,FLOWERS[j%5],Vector3(.29,a,0))
 add("orb",p+Vector3.UP*1.75*r,Vector3(.63,.55,.63)*r,"ffc536")

func bridge(i):
 var start=BANK[i].move_toward(BANK[i+1],RAD[i]-.77)
 var end=BANK[i+1].move_toward(BANK[i],RAD[i+1]-.77)
 var axis=end-start
 var base=node(self,point(start))
 base.rotation.y=atan2(-axis.x,-axis.y)
 var d=axis.length()
 for j in 10:
  var z=-d*(j+.5)/10.
  b(0,-.039,z,2.*HALF+.11,.22,d*.099,PATHCOL[j%4],Vector3(0,0,.006*sin(j)),base)
  for s in [-1.,1.]:
   if j%3==0:jar(s*HALF,.25,z,.23,1.05,"6f3929",base)
   jar(s*(HALF-.27),.073,z,.097,.04,"ffcd73",base)
 for s in [-1.,1.]:
  var x=s*HALF
  b(x,.58,-.5*d,.1,.11,d,"ffc164",Vector3.ZERO,base)
  b(x,.24,-.5*d,.063,.056,d,"ffe1a3",Vector3.ZERO,base)
  for z in [-.13,.13-d]:
   o(x,.9,z,.32,.43,.32,"fffebb",Vector3.ZERO,base)
 batch_shell(base)
 crossings.append(base)

func forest():
 var r=RandomNumberGenerator.new()
 r.seed=200406
 var pond=MeshInstance3D.new()
 var plane=PlaneMesh.new()
 plane.size=Vector2(149,142)
 pond.mesh=plane
 var water_mat=ShaderMaterial.new()
 water_mat.shader=Water
 pond.material_override=water_mat
 pond.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 pond.position=Vector3(0,-1.01,-13)
 add_child(pond)
 for s in [-1.,1.]:
  for i in range(46):
   var x=s*r.randf_range(13.7,29.)
   var z=r.randf_range(-65.,27.)
   var h=r.randf_range(6.,25.)
   var end=Vector3(x+r.randf_range(-2.,2.),h,z)
   rod(Vector3(x,-1.6,z),end,.28+r.randf()*.31,"40744c")
   for j in 6:
    var a=j*1.047+i*.74
    var p=end+Vector3(cos(a)*2.91,-1.8,sin(a)*2.91)
    add("orb",p,Vector3(2.37,.55,8.94),["58ae4e","8fc541","296955","418f5e"][i%4],Vector3(-.53,PI*.5-a,0))
   if i%2==0:flower(Vector3(x-.63*s,0,z),1.+r.randf()*3.,i)
  for i in 36:
   var x=s*r.randf_range(9.62,19.)
   var z=r.randf_range(-55.,25.)
   var h=.49+2.*r.randf()
   var bottom=Vector3(x,-.81,z)
   o(x,-.926,z,h*2.3,.28,h*1.6,"31835b" if i%2 else "488b4a")
   if i%4==1:flower(bottom,h*.71,i)
   else:
    for m in 4:
     var a=r.randf()*6.28
     add("orb",bottom+Vector3(.36*sin(a),.51,.36*cos(a))*h,Vector3(.42,.15,1.94)*h,"4d9a55" if i%2 else "93be43",Vector3(-1.0,a,0))
  for j in 7:
   var a=r.randf_range(5.,9.)
   var x=s*(9.9+r.randf()*2.)
   var z=-j*9.+4.3
   var h=1.+.27*(j%3)
   jar(x,-.81,z,a*.62,2.11,"63392a")
   cottage(x,.21,z,h,"e5583e" if j%2 else "ffae26")
 for i in 115:
  var p=Vector3(r.randf_range(-15.,15.),r.randf_range(.9,9.),r.randf_range(-54.,19.))
  sparks.append([p,.13+.35*r.randf(),"fff6ae"])
 for i in 7:
  var p=Vector3((i-3)*3.76,0,-46.-abs(3-i)*.54)
  jar(p.x,-.54,p.z,5.,2.65,"834638")
  cottage(p.x,.67,p.z,2.69 if i==3 else 1.51+.44*(i%2),"d4313d" if i%2 else "eb7a28")
 for s in [-1.,1.]:
  jar(3.64*s,2.15,-41.4,.61,5.16,"873f32")
  jar(3.64*s,4.21,-41.4,.92,.33,"ffb533")
  o(3.64*s,3.46,-41.4,1.11,1.37,1.11,"ff6d31")
 b(0,4.76,-41.4,8.67,.58,.69,"c7342d")
 b(0,5.29,-41.4,9.5,.38,1.49,"165c4c")
 for j in 3:jar(0,5.68+.23*j,-41.4,1.36-.3*j,.43,"ffc25a")

func banner(at,s,i):
 var p=point(at)
 rod(p,p+Vector3.UP*3.69,.122,WOOD)
 o(p.x,3.74,p.z,.26,.32,.26,SUN)
 var cloth=node(self,p+Vector3.UP*3.5)
 b(s*.64,-.6,0,1.32,1.2,.05,TRIBE[i],Vector3.ZERO,cloth)
 b(s*.64,-1.12,0,1.36,.17,.06,BAND[i],Vector3.ZERO,cloth)
 for j in 3:o(s*(.37+.271*j),-.466,.04,.26,.31,.085,BAND[i],Vector3.ZERO,cloth)
 batch_shell(cloth)
 pennants.append(cloth)

func build_route(home):
 setup(home)
 area="reed"
 forest()
 for i in 4:
  island(i)
  if i<3:bridge(i)
  for s in [-1.,1.]:
   banner(BANK[i]+Vector2(s*(RAD[i]-.24),-.75),s,i%3)
 for j in 3:
  var car=bug(self,j,Vector3.ZERO,1.13)
  b(0,1.162,.026,.99,.21,.83,WOOD,Vector3.ZERO,car)
  b(0,1.215,.047,1.09,.13,.745,BAND[j],Vector3.ZERO,car)
  cavalry.append(car)
  for s in [-1.,1.]:
   o(s*.5,.853,-.01,.36,.67,.691,BAND[j],Vector3.ZERO,car)
  var e=bug(self,6 if j==1 else 5,Vector3.ZERO,[1.07,1.35,1.78][j])
  e.rotation.y=PI
  opposition.append(e)
  var leaf=node(self)
  for k in 7:
   var a=k*TAU/7.
   o(.37*cos(a),.284,.4*sin(a),.347,.239,1.12,"ffc03d",Vector3(-.51,PI*.5-a,0),leaf)
  batch_shell(leaf)
  perch.append(leaf)
  if j<2:
   var refugee=bug(self,1+j,Vector3.ZERO,.81)
   convoy.append(refugee)
   var net=node(self)
   for k in 4:circle(net,Vector3(0,.18+.28*k,0),1.07-.082*k,CREAM)
   trapped.append(net)
  else:
   for k in 5:
    var a=k*TAU/5.
    b(.43*cos(a),1.32,-.69+.45*sin(a),.177,.56,.21,"ffdf75",Vector3(0,-a,-.21),e)
   jar(0,1.17,-.69,1.05,.2,"ef9633",e)
   o(0,1.23,-1.19,.28,.28,.28,"83f4fa",Vector3.ZERO,e)
 flush()
 sparks_fx=halos(self,sparks,.5)
 halo=halos(self,lamps)
 field=node(self)
 beacon_ring=circle(field,Vector3.ZERO,1.55,"ffdf75")
 danger=circle(field,Vector3.ZERO,1.,"f73040")
 timer_ring=circle(field,Vector3.ZERO,1.,"ffdf75")
 target_disc=circle(field,Vector3.ZERO,1.18,"ffc255")
 block_ring=node(field)
 for q in 3:
  var ring=circle(block_ring,Vector3.ZERO,1.78,"83f4fa",true)
  ring.rotation.y=q*PI/3.
  ring.rotation.z=.48
 incoming=node(field)
 for i in 3:o(0,0,.26*i,.47-.1*i,.47-.1*i,.47-.1*i,"ffdf75",Vector3.ZERO,incoming)
 for i in 14:
  var part=b(0,0,0,.155,.42,.15,"fffebb" if i%2 else "ffc125",Vector3.ZERO,field)
  scatter.append(part)
 for i in 11:fire_arc.append(o(0,0,0,.327,.24,.31,"83f4fa" if i%3 else "fffebb",Vector3.ZERO,field))
 for i in 3:
  var orb=o(0,0,0,.3,.26,.28,"ffdf75",Vector3.ZERO,field)
  squad_lights.append(orb)
 laurel=node(self,point(BANK[3],.2))
 for i in 19:
  var a=i*TAU/19.
  var x=4.*sin(a)
  var v=4.*cos(a)
  o(x,0,v,.68,.53,.52,FLOWERS[i%5],Vector3.ZERO,laurel)
  o(x,.38,v,.31,.36,.31,"fffebb",Vector3.ZERO,laurel)
 return crossings.size()==3 and cavalry.size()==3 and opposition.size()==3 and convoy.size()==2

func draw_encounter(q,t):
 var phase=q.phase
 var stage=q.stage
 var p=point(q.tour.local,.113)
 var pick=phase=="pick"
 var fighting=phase=="battle"
 laurel.visible=phase=="won"
 for i in 3:
  var unit=cavalry[i]
  unit.visible=pick or i==q.clan
  if pick:
   unit.position=point(BANK[0],.112)+Vector3((i-1)*3.09,.063*sin(t*3.+i),-1.1)
   unit.rotation.y=PI+(i-1)*.27+.07*sin(t*2.4+i)
  elif unit.visible:
   unit.position=p+Vector3.UP*.044*sin(t*10.)
   unit.rotation.y=q.g.hero.rotation.y
  var plank=crossings[i]
  plank.position.y=lerpf(-1.81,0.,smoothstep(i-.99,float(i),q.rail))
  plank.visible=q.rail>i-1.
  var enemy=opposition[i]
  enemy.visible=i==stage and not pick and phase!="safe"
  target_disc.visible=fighting
  if enemy.visible:
   enemy.position=q.foe_pos()
   var v=q.tour.local-q.foe_center()
   enemy.rotation.y=atan2(-v.x,-v.y)
   enemy.rotation.x=-q.flash*1.89
   target_disc.position=Vector3(enemy.position.x,.143,enemy.position.z)
   target_disc.scale=Vector3.ONE*(1.+q.flash)
  perch[i].position=point(BANK[i+1]+Vector2(-2.63,-1.),.03)
  if i<2:
   var n=convoy[i]
   var in_net=i>=stage
   trapped[i].visible=in_net
   trapped[i].position=perch[i].position+Vector3.UP*.19
   if in_net:
    n.position=trapped[i].position
    n.rotation.y=PI+.19*sin(t*4.1)
   else:
    n.position=point(q.troop[i],.114)
    n.rotation.y=q.g.hero.rotation.y+.137*sin(t*2.11+i)
   if phase=="won":
    n.position=point(BANK[3]+Vector2((i-.5)*4.7,-.8),.134+.52*absf(sin(t*4.+i)))
    n.rotation.y=PI
 for i in pennants.size():
  var pennant=pennants[i]
  pennant.rotation.y=.19*sin(2.6*t+i)
  pennant.visible=pennant.position.z<q.tour.local.y+1.52
 for f in range(0,opposition.size()):
  var a=opposition[f]
  if a.visible and q.stage==2:a.rotation.z=.124*cos(t*2.)
 var threatened=fighting and q.attack in ["mark","dive"]
 danger.visible=threatened
 timer_ring.visible=threatened
 if threatened:
  danger.position=point(q.strike_at,.138)
  danger.scale=Vector3.ONE*q.RED
  timer_ring.position=danger.position+Vector3.UP*.043
  timer_ring.scale=Vector3.ONE*maxf(.06,q.RED*q.clock/q.WARN) if q.attack=="mark" else Vector3.ONE*.66
 block_ring.visible=q.shield>0.
 if block_ring.visible:
  block_ring.position=p+Vector3.UP*1.71
  block_ring.rotation.y=t*3.
 beacon_ring.visible=phase in ["trail","safe"]
 if beacon_ring.visible:
  var target=perch[stage].position if phase=="safe" else point(BANK[stage+1])
  if stage==2 and phase=="safe":target=point(BANK[3])
  beacon_ring.position=target+Vector3.UP*.16
  beacon_ring.scale=Vector3.ONE*(1.15+.14*sin(t*4.))
 incoming.visible=q.arrow>0.
 if incoming.visible:
  var d=1.-q.arrow/.39
  incoming.position=q.origin.lerp(q.foe_pos(),d)+Vector3.UP*(1.1*sin(PI*d))
 for i in fire_arc.size():
  var fx=fire_arc[i]
  fx.visible=q.arrow>.05
  if fx.visible:
   var u=maxf(.0,1.-q.arrow/.39-i*.031)
   fx.position=q.origin.lerp(q.foe_pos(),u)+Vector3.UP*(1.1*sin(PI*u))
   fx.scale=Vector3.ONE*(.21-.012*i)
 for i in scatter.size():
  var s=scatter[i]
  s.visible=q.burst>0. or phase=="won"
  if not s.visible:continue
  var a=i*2.39
  var r=1.-q.burst/.47
  if phase=="won":
   s.position=point(BANK[3])+Vector3(3.4*cos(a+t*.7),fmod(1.5*t+i*.42,5.),3.4*sin(a+t*.7))
   s.rotation=Vector3(t*2.,t,a)
   s.scale=Vector3(.18,.32,.09)
  else:
   s.position=q.impact+Vector3(cos(a)*r*1.92,(.5+.31*(i%4))*sin(PI*r),sin(a)*r*1.92)
   s.rotation=Vector3(a,t,r*6.)
   s.scale=Vector3(.167,.41,.153)*(1.-r)
 for i in 3:
  var coin=squad_lights[i]
  coin.visible=fighting and q.attack=="low" and q.clock>1.97 and i<stage and q.bonus>0
  if coin.visible:
   var u=clampf(1.-(q.clock-1.97)/.61,0.,1.)
   coin.position=convoy[i].position.lerp(q.foe_pos(),u)+Vector3.UP*(1.+sin(PI*u))
 sparks_fx.set_shader_parameter("clock_time",t)
 halo.set_shader_parameter("clock_time",t)
 pulse(t,.88 if q.last_move else .147)
