extends Node3D
var groups={}
var mats={}
var rng=RandomNumberGenerator.new()
var shapes={}
var insects=[]
var yard
var pads=[]
var house
var lamp
var beacon
var light
const PRINTS=[-22.,-51.,-81.,-112.,0.]
static func lane(z):
 return 4.5*sin(z*.099)+1.3*sin(z*.17)
static func point(z):
 return Vector3(lane(z),0,z)
func tint(c):
 if not mats.has(c):
  var m=StandardMaterial3D.new()
  m.albedo_color=Color(c)
  m.roughness=.8
  if c in ["ffcd4f","ffeda4","93ffdc","fffbd8"]:
   m.emission_enabled=true
   m.emission=Color(c)
   m.emission_energy_multiplier=1.5
  mats[c]=m
 return mats[c]

func form(kind):
 if not shapes.has(kind):
  var mesh
  if kind=="box":mesh=BoxMesh.new()
  elif kind=="ring":
   mesh=TorusMesh.new()
   mesh.inner_radius=.92
   mesh.outer_radius=1.
   mesh.ring_segments=6
   mesh.rings=40
  else:
   mesh=SphereMesh.new()
   mesh.radial_segments=12
   mesh.rings=5
  shapes[kind]=mesh
 return shapes[kind]

func add_form(kind,p,size,c,rot=Vector3.ZERO,parent=null):
 var x=Transform3D(Basis.from_euler(rot)*Basis.from_scale(size),p)
 if parent:
  var obj=MeshInstance3D.new()
  obj.mesh=form(kind)
  obj.material_override=tint(c)
  parent.add_child(obj)
  obj.transform=x
  return obj
 var k=kind+c
 if not groups.has(k):groups[k]=[form(kind),tint(c),[]]
 groups[k][2].append(x)
 return null

func oval(pos,size,c,angle=0.,parent=null):
 return add_form("seed",pos,size,c,Vector3(0,0,angle),parent)

func batch(mesh,material,poses):
 if poses.size()>60:
  var bins={}
  for pose in poses:
   var key=floori(pose.origin.z/18.)
   if not bins.has(key):bins[key]=[]
   bins[key].append(pose)
  if bins.size()>1:
   for part in bins.values():batch(mesh,material,part)
   return
 var mm=MultiMesh.new()
 mm.transform_format=MultiMesh.TRANSFORM_3D
 mm.mesh=mesh
 mm.instance_count=poses.size()
 for i in poses.size():mm.set_instance_transform(i,poses[i])
 var item=MultiMeshInstance3D.new()
 add_child(item)
 item.multimesh=mm
 item.visibility_range_end=61.
 item.visibility_range_end_margin=3.
 if material:item.material_override=material
 item.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func setup(bank):
 rng.seed=83577
 var floor_mesh=MeshInstance3D.new()
 floor_mesh.mesh=PlaneMesh.new()
 floor_mesh.mesh.size=Vector2(340,380)
 var soil=ShaderMaterial.new()
 soil.shader=preload("res://rain_path.gdshader")
 floor_mesh.material_override=soil
 floor_mesh.position.z=-50.
 add_child(floor_mesh)
 var grass=[]
 var flowers=[]
 var trees=[]
 for i in 2300:
  var z=rng.randf_range(-151,36)
  var s=1 if i%2==0 else -1
  var d=rng.randf_range(3.,27.)
  var p=point(z)+Vector3.RIGHT*d*s
  var h=rng.randf_range(1.4,8.8) if d>5.8 else rng.randf_range(.28,1.25)
  if absf(p.x)>21. or z>12. or z< -128. or (absf(p.x)<7. and z> -1.8 and z<6.):continue
  if d>11 and i%11==0:
   trees.append(Transform3D(Basis(Vector3.UP,z)*rng.randf_range(.16,.48),p))
  elif i%7==0:
   flowers.append(Transform3D(Basis(Vector3.UP,z)*rng.randf_range(.25,1.25),p))
  else:grass.append(Transform3D(Basis(Vector3.UP,z)*h,p))
  if i%3==0:
   p=point(z)+Vector3.RIGHT*rng.randf_range(1.45,4.1)*s
   if z> -1.4:continue
   oval(p,Vector3(.12,.025,.089)*rng.randf_range(.55,3.),["d4bc8f","bb8a55","6c503b"][i%5%3])
 var wind=ShaderMaterial.new()
 wind.shader=preload("res://grass.gdshader")
 batch(bank.grassFan,wind,grass)
 batch(bank.meadowBloom,null,flowers)
 batch(bank.canopy,null,trees)
 for i in 96:
  var z=rng.randf_range(-125,11)
  var side=1 if i%2 else -1
  var p=point(z)+Vector3.RIGHT*side*rng.randf_range(5.,13.)
  var h=rng.randf_range(.7,3.4)
  if i%3==0:
   oval(p+Vector3.UP*h*.46,Vector3(.38,.53,.38)*h,"ffe4ac")
   oval(p+Vector3.UP*h,Vector3(1.9,.34,1.9)*h,"bc4029")
   for j in 8:
    oval(p+Vector3(cos(j*2.4)*.57,1.25,sin(j*2.4)*.57)*h,Vector3(.18,.04,.19)*h,"ffdd9c")
  else:
   oval(p,Vector3(1.7,.62,1.3)*h,["607054","546453","849445"][i%3])
 for j in 3:
  var p=point(PRINTS[j])
  for i in 4:
   var x=p+Vector3(.18 if i%2 else -.18,0.024,(i-2)*.48)
   oval(x,Vector3(.23,.014,.38),"492e21")
   for k in 3:oval(x+Vector3(.085*(k-1),0,-.24),Vector3(.076,.018,.089),"573322")
  var pad=Node3D.new()
  add_child(pad)
  pad.position=p
  pads.append(add_form("ring",Vector3.UP*.06,Vector3.ONE*1.3,"ffcd4f",Vector3.ZERO,pad))
 var start=Vector3(0,0,4)
 for i in 14:
  add_form("box",Vector3(i*.8-5.2,.027,2),Vector3(.78,.105,6),["a86b40","c38953","ab704b"][i%3])
 for side in [-1,1]:
  add_form("box",start+Vector3(4*side,2.4,0),Vector3(.43,5,.43),"805335")
  oval(start+Vector3(4*side,4,.35),Vector3(.54,.42,.54),"ffcd4f")
 add_form("box",start+Vector3(0,4.9,0),Vector3(10,.32,2.2),"8d5030")
 for i in 20:
  var p=point(-119)+Vector3(rng.randf_range(-10,10),0,rng.randf_range(-3,1))
  oval(p,Vector3(3,.9,4)*rng.randf_range(1.,2.),"546453")
 for i in 30:
  var z=-i*4.
  var base=point(z)+Vector3.RIGHT*(5.6 if i%2==0 else -5.6)
  var h=rng.randf_range(3.,8.)
  oval(base+Vector3.UP*h*.5,Vector3(.14,h*.59,.14),"5f862a")
  var center=base+Vector3.UP*h
  for j in 9:
   var a=TAU*j/9.
   add_form("seed",center+Vector3(cos(a),.14,sin(a))*.92,Vector3(1.72,.17,.5),"fff2bf" if i%3 else "ff9b73",Vector3(0,-a,.22))
  oval(center,Vector3(1.45,.37,1.45),"ffb31f")
 for g in groups.values():batch(g[0],g[1],g[2])
 groups.clear()
 if get_parent().get("journey"):
  for patch in get_children():
   if patch is MultiMeshInstance3D and patch.multimesh.mesh in [bank.grassFan,bank.meadowBloom,bank.canopy]:
    patch.visibility_range_end=44.
 lamp=Node3D.new()
 add_child(lamp)
 oval(Vector3.ZERO,Vector3(.59,.39,.59),"ffeda4",0.,lamp)
 for y in [-.36,.35]:oval(Vector3.UP*y,Vector3(.68,.12,.68),"7c4429",0.,lamp)
 add_form("ring",Vector3.UP*.54,Vector3.ONE*.25,"a7662d",Vector3(PI/2,0,0),lamp)
 light=OmniLight3D.new()
 lamp.add_child(light)
 light.light_color=Color("ffab41")
 light.light_energy=2.3
 light.omni_range=3.
 beacon=Node3D.new()
 add_child(beacon)
 for i in [-1,1]:add_form("box",Vector3(i*.25,0,0),Vector3(.65,.16,.18),"ffcd4f",Vector3(0,0,i*.59),beacon)
 for i in 10:
  var bug=MeshInstance3D.new()
  bug.mesh=bank.insect
  add_child(bug)
  insects.append(bug)

var last_stage=-1
func update_marks(stage):
 for i in 3:
  pads[i].visible=i<=stage
  pads[i].material_override=tint("93ffdc" if i<stage else "ffcd4f")
 last_stage=stage
 beacon.visible=stage<5

func animate(t,hero,stage):
 if stage!=last_stage:update_marks(stage)
 if stage<5:
  beacon.position=point(PRINTS[stage])+Vector3.UP*(1.94+.16*sin(t*3.))
  beacon.rotation.y=t*.85
 lamp.position=point(-112)+Vector3.UP*(.96+.09*sin(3*t))
 if stage==4:lamp.position=hero.position+Vector3.UP*1.1+hero.basis.x*.53
 if stage==5:lamp.position=Vector3(0,2,3.55)
 for i in insects.size():
  var z=-i*11.+sin(t*.32+i)*3.
  insects[i].position=point(z)+Vector3(sin(t*.71+i)*3.,2.6+.64*sin(i+t*1.1),0)
  insects[i].rotation.y=t*.71+i
