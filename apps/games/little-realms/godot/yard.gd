extends Node3D

# The player is about 1.9 world units high. All distances here use the same frame.
const PORTS=[Vector2(-10,5),Vector2(9,4),Vector2(0,-4)]
const NAMES=["Chậu đất","Vườn cúc","Hồ sao"]
const TARGETS=[2,5,7]
const COLORS=["ff904e","ffcf40","72efca"]
const ENTRY=Vector2(0,11)
var boxes=[]
var groups={}
var materials={}
var tokens=[]
var flowers=[]
var rotor=Node3D.new()
var fountain=[]
var bugs=[]
var graph=AStarGrid2D.new()
var path=PackedVector2Array()
var goal=-1
var clock=0.

func mat(code,shine=false):
 var key=str(code)+str(shine)
 if materials.has(key):return materials[key]
 var m=StandardMaterial3D.new()
 m.albedo_color=Color(code)
 m.roughness=.84
 if shine:
  m.emission_enabled=true
  m.emission=Color(code)
  m.emission_energy_multiplier=1.55
 materials[key]=m
 return m

func instance(parent,mesh,pos,scale3,material=null):
 var n=MeshInstance3D.new()
 n.mesh=mesh
 n.position=pos
 n.scale=scale3
 if material:n.material_override=material
 parent.add_child(n)
 return n

func shape(key):
 if key=="box":return BoxMesh.new()
 if key=="sphere":
  var s=SphereMesh.new()
  s.radius=1.
  s.height=2.
  s.radial_segments=16
  s.rings=8
  return s
 var cylinder=CylinderMesh.new()
 cylinder.height=1.
 cylinder.bottom_radius=1.
 cylinder.top_radius=1. if key=="round" else .68
 cylinder.radial_segments=24
 return cylinder

func put(kind,pos,dimensions,col,rot=Vector3.ZERO):
 var id=kind+col
 if not groups.has(id):
  var mesh=shape(kind)
  mesh.material=mat(col)
  groups[id]=[mesh,[]]
 groups[id][1].append(Transform3D(Basis.from_euler(rot)*Basis.from_scale(dimensions),pos))

func block(pos,dimensions,col,rot=Vector3.ZERO):
 put("box",pos,dimensions,col,rot)

func oval(pos,dimensions,col):
 put("sphere",pos,dimensions,col)

func post(pos,r,h,col):
 put("round",pos,Vector3(r,h,r),col)

func bake():
 for pair in groups.values():
  var mm=MultiMesh.new()
  mm.transform_format=MultiMesh.TRANSFORM_3D
  mm.mesh=pair[0]
  mm.instance_count=pair[1].size()
  for i in pair[1].size():mm.set_instance_transform(i,pair[1][i])
  var n=MultiMeshInstance3D.new()
  n.multimesh=mm
  add_child(n)
 groups.clear()

func obstacle(x,z,rx,rz):
 boxes.append(Rect2(x-rx,z-rz,2*rx,2*rz))

func home():
 block(Vector3(0,2.55,-16),Vector3(17,5.1,6),"f7d09c")
 obstacle(0,-16,8.5,3.1)
 for s in [-1,1]:
  block(Vector3(0,5.85,-16+s*1.94),Vector3(18.6,.32,4.65),"a4402e",Vector3(s*.49,0,0))
  block(Vector3(s*5.35,2.45,-12.96),Vector3(3.1,2.6,.13),"417784")
  for dx in [-1.57,0.,1.57]:
   block(Vector3(s*5.35+dx,2.45,-12.81),Vector3(.14,2.8,.14),"fff2cf")
  for dy in [-1.33,0.,1.33]:
   block(Vector3(s*5.35,2.45+dy,-12.81),Vector3(3.4,.14,.14),"fff2cf")
  for j in 3:
   oval(Vector3(s*5.35+j-1,1.04,-12.42),Vector3(.73,.38,.42),"4e8343")
  post(Vector3(s*2.7,1.84,-11.31),.12,3.7,"e8b877")
 block(Vector3(0,1.67,-12.87),Vector3(2.58,3.34,.28),"236362")
 block(Vector3(0,3.82,-11.98),Vector3(6.2,.22,2.8),"88432b",Vector3(.12,0,0))
 oval(Vector3(.95,1.5,-12.64),Vector3.ONE*.115,"f6c35d")
 block(Vector3(0,.12,-11.95),Vector3(6,.25,2.21),"be8860")
 obstacle(0,-12,3,1.2)
 block(Vector3(5.2,6.1,-16),Vector3(1.3,4,1.25),"87523d")
 block(Vector3(5.2,8.16,-16),Vector3(1.6,.32,1.57),"d4ac88")

func pond():
 post(Vector3(0,.19,-8.25),2.65,.38,"d4bea1")
 post(Vector3(0,.394,-8.25),2.41,.065,"38899b")
 obstacle(0,-8.25,2.62,2.62)
 for i in 11:
  var a=i*2.4
  var r=.71+.143*float(i)
  var p=Vector3(r*cos(a),.451,-8.25+r*sin(a))
  post(p,.32,.032,"499556")
  if i%3==0:
   for j in 7:
    var angle=j*TAU/7.
    oval(p+Vector3(.1*cos(angle),.12,.1*sin(angle)),Vector3(.08,.115,.08),"ffa5b9")
 for i in 20:
  fountain.append(instance(self,shape("sphere"),Vector3.ZERO,Vector3(.047,.075,.047),mat("95e5ec",true)))

func garden(lib):
 block(Vector3(0,-.19,0),Vector3(80,.36,85),"87ad5e")
 var rng=RandomNumberGenerator.new()
 rng.seed=6318
 for i in range(-4,12):
  for x in [-.58,.58]:
   block(Vector3(x,.008,i),Vector3(1.1,.03,.92),"dbc597",Vector3(0,rng.randf_range(-.04,.04),0))
 for x in range(-10,11):
  if abs(x)>1:block(Vector3(x,.012,4.5),Vector3(.93,.04,1.51),"dfcaa3")
 for side in [-1,1]:
  for j in range(-21,22):
   block(Vector3(18.6*side,.83,j*.82),Vector3(.13,1.65,.67),"f5dea8")
   block(Vector3(j*.88,.83,16.9*side),Vector3(.72,1.65,.13),"f5dea8")
  for y in [.38,1.19]:
   block(Vector3(18.6*side,y,0),Vector3(.2,.18,34.5),"ab734c")
   block(Vector3(0,y,16.9*side),Vector3(37.4,.18,.2),"ab734c")
  for j in 7:
   var x=side*rng.randf_range(19.5,26.)
   var z=-23+j*7
   instance(self,lib.canopy,Vector3(x,-.4,z),Vector3.ONE*rng.randf_range(.13,.28))
  for j in 20:
   oval(Vector3(side*17.7,.51,-15+j*1.6),Vector3(1.05,rng.randf_range(.6,1.52),1.44),"4a8044")
 for j in 46:
  var u=8.+rng.randf_range(-2.,4.)
  var v=rng.randf_range(-.5,2.6)
  instance(self,lib.meadowBloom,Vector3(u,0,v),Vector3.ONE*rng.randf_range(.15,.47))
 for n in 3:
  var p=Vector3(-12.+n*1.48,0,2.2)
  put("cone",p+Vector3.UP*.67,Vector3(.78,1.32,.78),"bd5733",Vector3(PI,0,0))
  post(p+Vector3.UP*1.27,.84,.19,"db7b51")
  post(p+Vector3.UP*1.37,.753,.033,"562e20")
  instance(self,lib.meadowBloom,p+Vector3.UP*1.36,Vector3.ONE*(.4+n*.16))
 obstacle(-10.5,2.2,2.4,.9)
 # A wooden bench facing the flowerbed.
 for i in 4:
  block(Vector3(-9,.63,-6+i*.2),Vector3(4,.115,.177),"99562e")
 for i in 3:
  block(Vector3(-9,.89+i*.24,-6.11),Vector3(4,.19,.14),"b16d39")
 for side in [-1,1]:
  block(Vector3(-9+side*1.62,.32,-5.7),Vector3(.18,.64,.8),"365752")
 obstacle(-9,-5.75,2.1,.5)
 post(Vector3(13,2,-8),.18,4.,"946544")
 obstacle(13,-8,.5,.5)
 rotor.position=Vector3(13,4,-7.7)
 add_child(rotor)
 for j in 6:
  var a=j*TAU/6.
  var leaf=instance(rotor,shape("sphere"),Vector3(cos(a),sin(a),0),Vector3(.92,.34,.098),mat(["ef7842","ffdf72","55b69d"][j%3]))
  leaf.rotation.z=a+.18
 for i in 3:
  var pos=point(i)
  var hoop=TorusMesh.new()
  hoop.inner_radius=1.29
  hoop.outer_radius=1.41
  instance(self,hoop,pos+Vector3.UP*.085,Vector3.ONE,mat(COLORS[i],true))
  tokens.append(instance(self,lib.gem,pos+Vector3.UP*1.23,Vector3.ONE*1.8,mat(COLORS[i],true)))
  flowers.append(instance(self,lib.meadowBloom,pos+Vector3(1.34,.04,-.55),Vector3.ONE*.46))
 for j in 6:
  bugs.append(instance(self,lib.insect,Vector3.ZERO,Vector3.ONE*.34))

func setup(lib):
 home()
 pond()
 garden(lib)
 bake()
 graph.region=Rect2i(-36,-32,73,65)
 graph.cell_size=Vector2(.5,.5)
 graph.diagonal_mode=AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
 graph.update()
 for i in range(-36,37):
  for j in range(-32,33):
   if blocked(Vector2(i,j)*.5,.45):graph.set_point_solid(Vector2i(i,j))

func point(i):
 return Vector3(PORTS[i].x,0,PORTS[i].y)

func blocked(v,margin=.29):
 if absf(v.x)>18.3-margin or absf(v.y)>16.7-margin:return true
 for rect in boxes:
  if rect.grow(margin).has_point(v):return true
 return false

func move(old,proposed):
 var next=old
 if not blocked(Vector2(proposed.x,old.z)):next.x=proposed.x
 if not blocked(Vector2(next.x,proposed.z)):next.z=proposed.z
 return next

func nearby(pos):
 for i in 3:
  if Vector2(pos.x,pos.z).distance_to(PORTS[i])<=1.6:return i
 return -1

func guide(pos,i):
 cancel()
 var start=Vector2i((Vector2(pos.x,pos.z)*2).round())
 if not graph.is_in_boundsv(start) or graph.is_point_solid(start):
  var best=INF
  for x in range(start.x-2,start.x+3):
   for z in range(start.y-2,start.y+3):
    var q=Vector2i(x,z)
    if graph.is_in_boundsv(q) and not graph.is_point_solid(q):
     var d=Vector2(pos.x,pos.z).distance_to(Vector2(q)*.5)
     if d<best:
      best=d
      start=q
 path=graph.get_point_path(start,Vector2i(PORTS[i]*2))
 if not path.is_empty():goal=i

func cancel():
 path.clear()
 goal=-1

func steer(pos):
 if goal<0:return Vector3.ZERO
 if nearby(pos)==goal:
  cancel()
  return Vector3.ZERO
 var current=Vector2(pos.x,pos.z)
 while path.size()>1 and current.distance_to(path[0])<.25:path.remove_at(0)
 var direction=current.direction_to(path[0])
 return Vector3(direction.x,0,direction.y)

func update_yard(dt,progress,_elapsed):
 clock+=dt
 rotor.rotation.z+=dt*(1.3+.45*sin(clock))
 for i in 3:
  var earned=bool(progress&(1<<i))
  tokens[i].visible=not earned
  tokens[i].position.y=1.25+.18*sin(clock*2.+i)
  tokens[i].rotation.y=clock
  flowers[i].visible=earned
 for i in fountain.size():
  var s=fposmod(clock*.76+i*.2,1.)
  var a=int(i/5)*PI*.5
  fountain[i].position=Vector3(1.43*cos(a)*s,.45+6*s*(1.-s),-8.25+1.43*sin(a)*s)
 for i in bugs.size():
  bugs[i].position=Vector3(8+2.8*sin(clock*.57+i),1.71+.4*sin(clock*1.32+i),1.+cos(clock*.62+i))
  bugs[i].rotation.y=clock+i
