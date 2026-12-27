extends "res://hamlet.gd"
const TOP=Vector3(0,14,43)
const EXTENT=Vector2(11.5,15.)
const BEGIN=Vector3(-1,14,54)
const LOOK=Vector3(0,14,40)
const LOST=Vector3(14,12.6,30)
const POST=Vector3(7,14,37.8)
const PIECES=[Vector3(-6,14,44),Vector3(1,14,34)]
const LIP=Vector3(0,14,30.7)
const BEACH=Vector3(0,0,11)
const FINISH=Vector3(0,0,2.3)
const RINGS=[Vector3(-1.85,11.8,25.8),Vector3(2.12,8.28,21.),Vector3(-1.82,4.93,16.1)]
var van=preload("res://explorer.gd").new()
var sails=[]
var scraps=[]
var hoops=[]
var cord=[]
var anchor_line
var burr=Node3D.new()
var talon=Node3D.new()
var breeze=[]
var ribbons=[]
var petals_in_air=[]
var hook_tip=Node3D.new()
var rope_end=Node3D.new()
var flare=Node3D.new()

func plant_at(p):
 return p.z<23. or p.z>72. or p.x< -17. or p.x>23.

func blade(parent,p,w,h,angle,flutter=0.,mint=false):
 var shape=PlaneMesh.new()
 shape.size=Vector2(w,h)
 shape.subdivide_width=9
 shape.subdivide_depth=12
 var obj=MeshInstance3D.new()
 obj.mesh=shape
 var mat=ShaderMaterial.new()
 mat.shader=preload("res://veins.gdshader")
 mat.set_shader_parameter("flicker",flutter)
 if mint:
  mat.set_shader_parameter("jade",Color("067772"))
  mat.set_shader_parameter("lime",Color("b2ef72"))
 obj.material_override=mat
 obj.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 parent.add_child(obj)
 obj.position=p
 obj.rotation=angle
 return obj

func paraglider(index):
 var wing=Node3D.new()
 add_child(wing)
 var c=["ffbe4a","ff704b","82f4df"][index]
 for side in [-1,1]:
  blade(wing,Vector3(1.03*side,2.8,0),3.05,3.54,Vector3(.07,side*-.54,-.26*side),.48,index==2)
  for z in [-.68,.68]:
   rod(Vector3(.35*side,1.29,.1),Vector3(2.12*side,2.55,z),.045,c,wing)
  rod(Vector3(0,3.06,0),Vector3(side*2.23,2.56,.05),.071,c,wing)
 oval(Vector3(0,3.,.33),Vector3(.48,.46,.48),c,0.,wing)
 wing.visible=false
 sails.append(wing)

func hook(parent,scale_factor):
 for i in 7:
  var a=i*PI/6.
  var b=(i+1)*PI/6.
  rod(Vector3(sin(a),-cos(a),0)*scale_factor,Vector3(sin(b),-cos(b),0)*scale_factor,.31*scale_factor,"ffd478",parent)
 rod(Vector3(0,1,0)*scale_factor,Vector3(-1.75,1,0)*scale_factor,.31*scale_factor,"ffd478",parent)

func setup(bank):
 super.setup(bank)
 blade(self,TOP,EXTENT.x*2.,EXTENT.y*2.,Vector3.ZERO)
 blade(self,LOST,8.,9.,Vector3.ZERO,.0,true)
 for j in 2:
  var p=LOST if j else TOP
  var bottom=Vector3(p.x+9,-3,p.z+6)
  rod(bottom,p-Vector3.UP*.39,1.2,"3e7647")
  for k in 5:
   var a=k*2.44
   var center=bottom.lerp(p,.2+.09*k)+Vector3(6.*cos(a),0,6.*sin(a))
   blade(self,center,8.,16.,Vector3(.2,a+1.57,.17),.6,j==0)
 for i in 34:
  var a=i*TAU/34.
  var p=TOP+Vector3(11.16*sin(a),.04,14.5*cos(a))
  if p.z<33. or p.distance_to(POST)<4.2:continue
  var h=.27+.18*sin(5.*a)
  oval(p,Vector3(.95,h,.92),"79b345")
  if i%3==0:blossom(p,.73,"ffba73" if i%2==0 else "ffe5d3")
 for side in [-1,1]:
  for i in 8:
   var tip=Vector3(side*(17.+rng.randf_range(1.,6.)),rng.randf_range(13.,27.),19.+i*5.3)
   var p=Vector3(tip.x,-2,tip.z)
   rod(p,tip,.49,"32987b")
   var s=3.4+sin(i*4.)
   for j in 10:
    var a=j*PI/5.
    add_form("seed",tip+Vector3(cos(a),.1,sin(a))*s,Vector3(2.1*s,.87,s*.91),["ffad71","fd7972","ffe7bb"][i%3],Vector3(0,-a,.23))
   oval(tip,Vector3(s*1.53,2.07,s*1.53),"ffc24a")
 for i in 6:
  blossom(LOST+Vector3(2.4,0,i*.8-2.),1.3,"ffc0dd")
 for p in [POST,LIP+Vector3(-2.6,0,0),LIP+Vector3(2.6,0,0)]:
  rod(p,p+Vector3.UP*3.65,.16,"783b20")
  oval(p+Vector3.UP*3.72,Vector3(.42,.51,.42),"ffcd4f")
  for j in 5:
   ribbons.append(add_form("box",p,Vector3(.082,.41-j*.047,.52),"ff713b" if j%2==0 else "fff5b5",Vector3.ZERO,self))
 for g in groups.values():batch(g[0],g[1],g[2])
 groups.clear()
 add_child(van)
 van.assemble(bank)
 oval(Vector3(0,1.96,0),Vector3(1.27,.14,1.14),"07c6b1",0.,van)
 oval(Vector3(0,2.13,0),Vector3(.81,.46,.82),"05a799",0.,van)
 oval(Vector3(.21,2.42,0),Vector3(.34,.31,.34),"fffbd8",0.,van)
 oval(Vector3(0,1.33,0),Vector3(.68,.43,.58),"13c9b2",0.,van)
 for i in 3:paraglider(i)
 for i in 2:
  var leaf=Node3D.new()
  add_child(leaf)
  leaf.position=PIECES[i]
  blade(leaf,Vector3.UP*.63,1.52,2.39,Vector3(.55,.43,.16),.62,true)
  rod(Vector3(0,.15,-.9),Vector3(0,1.21,1.),.072,"ffcd4f",leaf)
  torus(Vector3.UP*.064,1.,1.4,"ffeda4",leaf)
  scraps.append(leaf)
 for pos in RINGS:
  var hoop=torus(pos,1.28,1.65,"ffcd4f",self)
  hoop.rotation.x=PI/2.
  hoops.append(hoop)
 for i in 14:cord.append(add_form("box",Vector3.ZERO,Vector3.ONE,"ffe3a4",Vector3.ZERO,self))
 anchor_line=add_form("box",Vector3.ZERO,Vector3.ONE,"fb9d36",Vector3.ZERO,self)
 add_child(rope_end)
 hook(rope_end,.31)
 add_child(talon)
 hook(talon,.27)
 add_child(hook_tip)
 hook(hook_tip,.78)
 add_child(burr)
 oval(Vector3.ZERO,Vector3.ONE*1.86,"ad3f28",0.,burr)
 for i in 20:
  var y=1.-(i+.5)/10.
  var a=i*2.4
  var d=Vector3(sqrt(1.-y*y)*cos(a),y,sqrt(1.-y*y)*sin(a))
  rod(d*.82,d*1.41,.16,"e88e3e",burr)
  oval(d*1.39,Vector3.ONE*.21,"fff4b1",0.,burr)
 for i in 28:
  breeze.append(oval(Vector3.ZERO,Vector3(.045,.05,1.88),"c3fff1",0.,self))
 for i in 32:
  petals_in_air.append(oval(Vector3.ZERO,Vector3(.34,.09,.18),"ffad76" if i%2 else "ffefad",.63,self))
 add_child(flare)
 torus(Vector3.ZERO,.44,1.46,"fffbd8",flare)
 for s in prize:s.hide()

func line_piece(obj,a,b):
 var d=b-a
 if d.length()<.01:
  obj.hide()
  return
 obj.show()
 obj.transform=Transform3D(Basis(Quaternion(Vector3.UP,d.normalized()))*Basis.from_scale(Vector3(.14,d.length(),.14)),(a+b)*.5)

func draw_rescue(g):
 var rope=g.anim=="rope"
 var flying=g.anim=="glide"
 var send=g.anim=="leaf"
 var t=g.elapsed
 var f=clampf(g.timer/1.13,0.,1.)
 var a=POST+Vector3.UP*2.78
 var b=LOST+Vector3.UP*2.27
 for i in cord.size():
  if not rope:
   cord[i].hide()
   continue
  var u=f*float(i)/cord.size()
  var v=f*float(i+1)/cord.size()
  line_piece(cord[i],a.lerp(b,u)-Vector3.UP*.52*sin(PI*u),a.lerp(b,v)-Vector3.UP*.52*sin(PI*v))
 anchor_line.visible=rope
 if rope:line_piece(anchor_line,villagers[0].position+Vector3.UP*1.52,a)
 rope_end.visible=rope
 rope_end.position=a.lerp(b,f)-Vector3.UP*.52*sin(PI*f)
 for j in 3:
  var s=sails[j]
  s.scale=Vector3(1.,1.,.8) if flying else Vector3.ONE
  s.visible=flying or (j==2 and send)
  if not s.visible:continue
  var at=[g.hero,villagers[0],van][j].position
  if send and f<1.:at=POST.lerp(LOST,f)+Vector3.UP*2.*sin(PI*f)
  s.position=at
  s.rotation=Vector3(-.08,-.79 if send else 0.,.065*sin(3.*t+j)-.15*g.steer)
 for i in 2:
  scraps[i].visible=g.stage==2 and g.route==2 and i>=g.scraps
 for i in hoops.size():
  var hoop=hoops[i]
  hoop.visible=g.stage==3 and g.rescued and g.flight()<.26+i*.24 and (g.stars&(1<<i))==0
  hoop.rotation.z=t*.7
 flare.visible=g.flash>0.
 flare.position=g.hero.position+Vector3.UP*1.13
 flare.scale=Vector3.ONE*maxf(.01,(.51-g.flash)*4.)
 talon.position=g.hero.position+Vector3(.61,1.14,.05).rotated(Vector3.UP,g.hero.rotation.y)
 talon.rotation.y=g.hero.rotation.y
 talon.visible=not flying and not rope and g.shield<=0.
 hook_tip.visible=g.shield>0.
 hook_tip.position=g.hero.position+Vector3(1.,1.17,-.5)
 hook_tip.rotation.y=t*8.
 burr.visible=g.stage==0 and not g.blocked
 burr.position=g.burr_pos()
 burr.rotation.z=t*3.5
 for i in ribbons.size():
  var j=i%5
  var p=[POST,LIP+Vector3(-2.6,0,0),LIP+Vector3(2.6,0,0)][int(i/5)]
  var strength=g.wind()
  ribbons[i].position=p+Vector3(.15*sin(t*6.-.88*j),3.26-.39*(1.-strength)*j+.17*sin(t*7.-j),-(.24+j*.465)*(.26+.74*strength))
 for i in breeze.size():
  var p=breeze[i]
  p.visible=g.stage==3 and (g.wind()>.42 or flying)
  p.position=Vector3(sin(i*14.1)*9.,15.+sin(i)*2.1,33.-fposmod(t*6.7+i*2.72,24.))
  p.position.y-=(31.-p.position.z)*.68
 for i in petals_in_air.size():
  var p=petals_in_air[i]
  p.position=Vector3(16.*cos(i*2.4+t*.23),17.+sin(i*7.5+t*.95)*3.2,54.-fposmod(t*2.66+i*3.17,38.))
  p.rotation.y=t*1.87+i

func present(g,dt):
 super.present(g,dt)
 for token in prize:token.hide()
 shadow.visible=g.anim!="glide"
 var show_path=g.stage!=1 and g.anim=="" and g.stage<5
 mark.visible=show_path
 for d in path:
  if not show_path:d.hide()
 draw_rescue(g)
