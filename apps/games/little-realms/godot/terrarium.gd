extends "res://homestead.gd"
# One unit in this local frame is one centimetre. Only the visited habitat is built.
var figures=[]
var prizes=[]
var enemy
var flash
var path_ring
var gate
var kind=0
var troop=[]
var bubble=[]
var queen
var fin
var beacon
var worker
var firefly
var shell_paint
const SOIL="753c2a"
const JADE="29b5a1"
const SUN="ffc34f"
const SKY="83f4fa"
const LIGHT="fffebb"
const ROSE="eb655a"
const IRIS="5a5584"
const INSECT=["982d21","362c40","ca6c1b","9a2f3a","088895","7d3c66","225050","ff9761"]
const FIELDS=["","Mặt bàn","Thành Kiến","Lòng ổi hồng","Thủy cung Súng","Cống cuối vườn"]
const BOUNDS=[Vector2.ZERO,Vector2.ZERO,Vector2(10.7,10.7),Vector2(6.7,6.7),Vector2(11.,11.),Vector2(2.95,12.)]
const POINTS=[[],[],[Vector2(-3.75,1.7),Vector2(1.06,-3.11),Vector2(-2.7,-4.8),Vector2(0,-8.)],[Vector2(-3.,.5),Vector2(3.4,-1.2),Vector2(-.4,-4.4)],[Vector2(1,4.1),Vector2(-5.,-1.7),Vector2(4.2,-5.8),Vector2(0.,-8.3)],[Vector2(0,-10.4)]]

func setup(home):
 shapes=home.shapes
 finishes=home.finishes
 scale=Vector3.ONE*Plan.TINY
 rng.seed=1804

func node(base,at=Vector3.ZERO):
 var n=Node3D.new()
 base.add_child(n)
 n.position=at
 return n

func circle(base,at,r,color,vertical=false):
 var mesh=TorusMesh.new()
 mesh.inner_radius=r*.91
 mesh.outer_radius=r
 mesh.rings=18
 mesh.ring_segments=6
 var inst=MeshInstance3D.new()
 inst.mesh=mesh
 inst.material_override=paint(color)
 inst.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 inst.position=at
 if vertical:inst.rotation.x=PI/2
 base.add_child(inst)
 return inst

func bug(base,id,at=Vector3.ZERO,size=1.):
 var body=node(base,at)
 body.scale=Vector3.ONE*size
 var tint=INSECT[id]
 var wings=[]
 var legs=[]
 var tail=null
 # Six jointed legs, elbowed feelers and mandibles for the four colony roles.
 if id<=3:
  o(0,.82,.81,1.19,1.04,1.51,tint,Vector3(.2,0,0),body)
  o(0,.742,0,.88,.82,1.159,tint,Vector3.ZERO,body)
  o(0,.847,-.83,1.09,.975,1.028,tint,Vector3.ZERO,body)
  for side in [-1.,1.]:
   rod(Vector3(side*.24,1.18,-1.),Vector3(side*.49,1.65,-1.2),.061,tint,body)
   rod(Vector3(side*.49,1.65,-1.2),Vector3(side*.82,1.64,-1.53),.059,tint,body)
   o(side*.82,1.64,-1.53,.143,.143,.143,SUN,Vector3.ZERO,body)
   rod(Vector3(side*.33,.721,-1.08),Vector3(side*.22,.586,-1.53),.093,"fdc78c",body)
  if id>=2:
   jar(0,1.313,-.85,1.016,.203,SUN,body)
   for i in 5:
    b(.412*sin(i*TAU/5.),1.49,-.85+.412*cos(i*TAU/5.),.143,.366,.128,SUN,Vector3(0,i*TAU/5.,.24),body)
   o(0,1.406,-1.32,.226,.251,.171,SKY,Vector3.ZERO,body)
 elif id==7:
  o(0,.57,0,.976,1.154,2.55,tint,Vector3.ZERO,body)
  o(0,.52,-.39,.995,1.149,.58,CREAM,Vector3.ZERO,body)
  o(0,.52,.52,.831,1.022,.39,WHITE,Vector3.ZERO,body)
  tail=node(body,Vector3(0,.62,1.))
  for s in [-1.,1.]:
   o(0,s*.246,.46,.144,.55,1.051,"e85632",Vector3(-s*.55,0,0),tail)
   o(.57*s,.36,0,.61,.14,.72,SUN,Vector3(0,-s*.75,s*.3),body)
 else:
  o(0,.6,-.63,1.012,.936,.952,tint,Vector3.ZERO,body)
  o(0,.57,.03,.89,.864,1.431,tint,Vector3.ZERO,body)
  if id==4:
   for j in 9:
    var d=.393-j*.017
    o(0,.56+.086*sin(.47*j),.72+.313*j,d,d,.453,JADE if j%2 else "145880",Vector3.ZERO,body)
  elif id==5:
   rod(Vector3(0,.58,-.93),Vector3(0,.06,-2.04),.064,DARK,body)
   o(0,.73,.91,.65,.57,1.63,ROSE,Vector3(-.19,0,0),body)
  else:
   o(0,.61,.61,1.13,1.13,1.59,"216256",Vector3.ZERO,body)
   for i in 3:o(0,.633,.26+.26*i,1.145,1.146,.25,INK,Vector3.ZERO,body)
  for side in [-1.,1.]:
   for j in (2 if id==4 else 1):
    var hinge=node(body,Vector3(side*.171,.81,.58*j))
    var length=2.8 if id==4 else 1.68
    var angle=-side*(.29 if j else -.16)
    o(side*length*.53,0,0,length,.091,.65 if id==4 else .93,"8be5d9" if j else "c4f5ef",Vector3(0,angle,0),hinge)
    rod(Vector3.ZERO,Vector3(side*length*.93,.044,-sin(angle)*side*length*.93),.033,"32898b",hinge)
    wings.append([hinge,side])
 for s in [-1.,1.]:
  var d=.43 if id in [4,5,6] else .214
  var x=.355*s
  o(x,.936 if id<=3 else .698,-1.126 if id<=3 else -.955,d,d*1.18,d,"b92148" if id in [5,6] else INK,Vector3.ZERO,body)
  o(x,.979 if id<=3 else .745,-(1.126 if id<=3 else .955)-d*.43,.083,.089,.07,WHITE,Vector3.ZERO,body)
  if id==7:continue
  for j in 3:
   var joint=node(body,Vector3(s*.25,.65,.39*(j-1)))
   var knee=Vector3(s*.518,.092,.35*(j-1))
   rod(Vector3.ZERO,knee,.08,INK,joint)
   rod(knee,Vector3(s*.793,-.65,.63*(j-1)),.07,INK,joint)
   legs.append([joint,s*(1 if j%2 else -1)])
 batch_shell(body)
 figures.append([body,wings,legs,tail])
 return body

# A shell has many coloured parts but only three primitive meshes.
# Leave the wing hinges, legs and fins independent for animation.
func batch_shell(body):
 var groups={}
 for part in body.get_children():
  if part is MeshInstance3D:
   var shape=part.mesh
   if not groups.has(shape):groups[shape]=[]
   groups[shape].append([part.transform,part.material_override.albedo_color])
   part.free()
 if not shell_paint:
  shell_paint=StandardMaterial3D.new()
  shell_paint.vertex_color_use_as_albedo=true
  shell_paint.vertex_color_is_srgb=true
  shell_paint.roughness=.85
 for shape in groups:
  var pieces=groups[shape]
  var batch=MultiMesh.new()
  batch.transform_format=MultiMesh.TRANSFORM_3D
  batch.use_colors=true
  batch.mesh=shape
  batch.instance_count=pieces.size()
  for i in pieces.size():
   batch.set_instance_transform(i,pieces[i][0])
   batch.set_instance_color(i,pieces[i][1])
  var skin=MultiMeshInstance3D.new()
  skin.multimesh=batch
  skin.material_override=shell_paint
  skin.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
  body.add_child(skin)

func pulse(t,step):
 for f in figures:
  if not f[0].is_visible_in_tree():continue
  for wing in f[1]:wing[0].rotation.z=wing[1]*(.17+.45*sin(34*t))
  for leg in f[2]:leg[0].rotation.x=leg[1]*sin(14*t)*step*.41
  if f[3]:f[3].rotation.y=sin(t*7.)*.62

func build_zone(index,home):
 setup(home)
 kind=index
 area="near"
 rng.seed=18974+index
 if kind==2:colony()
 if kind==3:guava()
 if kind==4:waterworld()
 if kind==5:culvert()
 flush()
 path_ring=circle(self,Vector3.ZERO,1.,LIGHT)
 beacon=node(self)
 for j in 2:
  b((j-.5)*.29,0,0,.456,.106,.1,SUN,Vector3(0,0,(j-.5)*1.35),beacon)
 for j in 19:
  var v=Vector3(rng.randf_range(-9,9),rng.randf_range(.3,6.),rng.randf_range(-10,10))
  bubble.append(o(v.x,v.y,v.z,.069,.069,.069,SKY if index in [4,5] else LIGHT,Vector3.ZERO,self))
 for p in POINTS[index]:
  var target=node(self,Vector3(p.x,0,p.y))
  prizes.append(target)
  if kind==3 or (kind==4 and prizes.size() in [2,3]):
   o(0,.78,0,.644,.981,.644,"ffde65" if kind==3 else SKY,Vector3.ZERO,target)
   o(.097,.999,.27,.164,.192,.134,WHITE,Vector3.ZERO,target)
   circle(target,Vector3(0,.24,0),.62,SUN)
   if kind==4:
    for j in 4:o(.44*cos(j*1.57),.34,.44*sin(j*1.57),.574,.163,.741,"c0a2ec",Vector3(.65,j*1.57,0),target)

func colony():
 jar(0,-.164,0,34.,.33,"a66139")
 for j in 39:
  var a=j*2.4
  var d=2.+j*.29
  o(sin(a)*d,0,cos(a)*d,1.3+.066*j,.076,.84+.074*j,"be7547" if j%3 else "874330")
 for j in 30:
  var a=j*TAU/30.
  var x=12.73*sin(a)
  var z=12.73*cos(a)
  o(x,1.05,z,4.74,5.4+sin(j)*1.94,4.11,"743928" if j%2 else "84422f")
  jar(x,4.,z,.744,9.+sin(j)*2.,"53823c")
  o(x,8.52,z,8.,2.,7.7,"478541" if j%3 else "80a83a",Vector3(0,a,.27),null)
  if j%2 or j==0:continue
  tower(x*.86,z*.86,2.75+sin(j),a)
 for i in 2:
  var s=1.-2.*i
  tower(s*2.8,-9.34,5.,PI)
  for j in 4:
   var ant=bug(self,1 if j%2 else 2,Vector3(s*(6.31+.3*j),0,2.9-1.9*j),.67)
   ant.rotation.y=s*1.51
   troop.append(ant)
  for j in 8:
   o(s*1.88,.067,-8.51+j*.97,.42,.221,.45,SUN)
 b(0,4.,-9.7,5.4,.41,.49,DARK)
 for j in 5:b(-1.86+j*.93,3.49,-9.7,.807,1.08,.083,CLAY if j%2 else BRASS)
 b(0,.074,-8.66,4.82,.18,2.53,"be402a")
 queen=bug(self,3,Vector3(0,.19,-9.45),1.24)
 queen.rotation.y=PI
 worker=bug(self,1,Vector3(-3.75,.15,1.7),.7)
 worker.rotation.y=-2.42
 for j in 3:circle(worker,Vector3(0,.5+j*.39,0),1.38,"f7ca6d")
 enemy=bug(self,5,Vector3(1.8,1.,-5.1),1.)
 flash=circle(self,Vector3.ZERO,1.24,"ff6847")
 firefly=bug(self,6,Vector3(0,0,0),1.02)
 firefly.hide()

func tower(x,z,h,angle):
 jar(x,h*.49,z,2.08,h,"ca7841")
 for j in 3:jar(x,h*j/3.+.19,z,2.24,.151,"854227")
 o(x,h,z,2.91,1.456,2.87,"a73526" if int(h)%2 else "e7a32c")
 jar(x,h+.761,z,.179,.74,WOOD)
 for s in [-.43,.43]:
  var a=angle+s
  o(x-sin(a),h*.66,z-cos(a),.36,.7,.357,SUN)
  o(x-sin(a),h*.66,z-cos(a),.234,.48,.235,LIGHT)
 o(x-.86*sin(angle),.693,z-.86*cos(angle),.87,1.59,.885,DARK)
 o(x-.925*sin(angle),.693,z-.925*cos(angle),.624,1.27,.62,TEAL)

func guava():
 jar(0,-.236,0,18.,.48,"ea8166")
 for j in 36:
  var a=j*2.4
  var r=2.+j*.137
  o(r*sin(a),0,r*cos(a),1.57,.067,1.52,"f09875" if j%2 else "ffb68c")
 for j in 29:
  var a=j*TAU/29.
  var x=sin(a)
  var z=cos(a)
  o(8.36*x,3.,8.36*z,3.03,8.61,3.65,"e47367" if j%3 else "ed8567")
  o(6.54*x,6.04,6.54*z,5.,3.6,5.,"ffb67e")
  for i in 4:
   add("orb",Vector3(x*(6.92-.38*sin(i)),.34+1.12*i,z*(6.92-.38*sin(i))),Vector3(.644,1.23,.661),"ffdf92" if i%3 else "ffb440",Vector3(.06,a,.51))
  if j%3==0:
   for i in 5:
    var t=i*.97+j
    o(x*6.13+.392*sin(t),.55,z*6.14+.392*cos(t),.494,1.583,.433,"fc6961",Vector3(.25,t,.46))
 o(0,8.83,0,18,4.,18.,"fbb261")
 for j in 7:
  var a=j*2.4
  o(4.*cos(a),5.74+.41*sin(a),4.*sin(a),.466,1.63,.58,"ffdf75",Vector3.ZERO,self)
  rod(Vector3(4.*cos(a),5.92,4.*sin(a)),Vector3(4.*cos(a),7.7,4.*sin(a)),.075,BRASS)

func waterworld():
 jar(0,-.165,0,38.,.35,"27748a")
 for j in 66:
  var a=j*2.4
  var r=1.71+.159*j
  o(r*cos(a),0,r*sin(a),3.28,.135,1.76,"468a91" if j%2 else "4aa398")
  if j<41:continue
  var v=Vector3(11.76*cos(a),0,11.76*sin(a))
  add("orb",v,Vector3(3.9,2.76+sin(a)*1.24,3.96),"25637a")
  var top=v+Vector3(1.62*sin(j),8.+sin(a)*2.,1.64*cos(j))
  rod(v,top,.229,"187263")
  add("orb",top,Vector3(7.46,.41,7.46),"55974a",Vector3(0,a,.113))
  for i in 4:
   var color=["ef6860","e9ae57","40cec0","8d80de"][(i+j)%4]
   var x=v.x*.84+cos(i)*.54
   var z=v.z*.84+sin(i)*.54
   var h=1.76+.85*sin(i+j)
   o(x,h*.48,z,.416,h,.413,color,Vector3(.17,i+j,.35))
   o(x,h,z,.243,.371,.264,"97ede3")
 for i in 5:
  var fish=bug(self,7,Vector3(0,1.,0),.36+.078*i)
  troop.append(fish)
 for i in 2:
  var side=1.-2.*i
  var p=Vector3(side*5.1,0,-7.65)
  for j in 8:
   add("orb",p+Vector3.ZERO.lerp(Vector3(0,1.,0),.84),Vector3(1.11,3.54,.79),"8358ab" if j%2 else "ac95da",Vector3(.183,0,side*(.295*j-.91)))
  add("orb",p+Vector3.UP*.72,Vector3.ONE*1.28,SKY,Vector3.ZERO,self)
 fin=bug(self,7,Vector3(1.7,.741,3.3),1.16)
 fin.rotation.y=2.8
 for j in 6:
  var a=j*TAU/6.
  o(1.4*cos(a),.24,-9.+1.45*sin(a),1.91,.54,1.3,"ae95d3",Vector3(0,a,.15))
 o(0,.69,-9.,1.4,1.4,1.4,SKY,Vector3.ZERO,self)

func culvert():
 # The outfall faces a slice of daylight beyond the locked bars.
 b(0,-.16,0,7.9,.32,31.,"366873")
 for j in 23:
  var a=TAU*j/23.
  b(sin(a)*4.,2.75+cos(a)*4.,0,1.16,.39,31.,"395c62" if j%2 else "466a6c",Vector3(0,0,-a))
 for i in 6:
  var z=10.-4.*i
  circle(self,Vector3(0,2.75,z),3.98,"8e624a",true)
  for s in [-1.,1.]:
   jar(2.83*s,.67,z,.39,1.39,INK)
   o(2.83*s,1.53,z,.42,.646,.42,SKY,Vector3.ZERO,self)
 for i in 17:b(0,.036,10.95-1.36*i,2.3,.071,1.17,"619899" if i%2 else "507d83")
 for i in 11:b((i-5)*.734,2.91,-11.62,.187,7.54,.28,"253e47")
 for h in [1.17,3.84,5.94]:b(0,h,-11.57,7.98,.21,.23,"a05332")
 gate=node(self,Vector3(0,1.57,-11.21))
 circle(gate,Vector3(0,.566,0),.589,BRASS,true)
 b(0,0,0,1.48,1.237,.48,"ee9d36",Vector3.ZERO,gate)
 o(0,.13,.241,.338,.338,.11,DARK,Vector3.ZERO,gate)
 b(0,-.111,.252,.157,.42,.111,DARK,Vector3.ZERO,gate)
 b(0,2.,-17.,12.,12.,.24,"a9e2e6")
 for i in 9:o(-4.+i,.236,-15.3,2.31,2.+2.*sin(i*.84),1.16,"99bd4a")

func animate_zone(t):
 pulse(t,.39)
 for i in bubble.size():
  bubble[i].position.y=fposmod(.751*i+t*.51,6.)
 for i in troop.size():
  var n=troop[i]
  if kind==4:
   var a=t*.489+i*2.43
   n.position=Vector3(7.1*cos(a),3.+.631*sin(t+i),6.8*sin(a))
   n.rotation.y=-a
  else:n.position.y=.016+.019*sin(t*3.+i)
 if fin:fin.position.y=.74+.18*sin(t*2.)
 if gate:gate.rotation.z=.021*sin(t*1.1)
