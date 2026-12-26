extends Node3D
const SIZE = 48
const RADIUS = 3
const GRASS = preload("res://grass.gdshader")
const EARTH = preload("res://earth.gdshader")
var library={}
var clearance: Callable
var tiles={}
var pending=[]
var center=Vector2i(100000,100000)
var soil_material=ShaderMaterial.new()
var grass_material=ShaderMaterial.new()
var player_pos=Vector3.ZERO

func configure(lib):
 library=lib
 soil_material.shader=EARTH
 grass_material.shader=GRASS

static func elevation(x,z):
 var k = smoothstep(145.,265.,maxf(absf(x),absf(z)))
 return 4.+32.*exp(-(pow(x/60.,2.)+pow((z-214.)/43.,2.)))+1.55*sin(x*.046)*cos(z*.053)+1.3*cos(.032*x+.045*z)+.51*sin(.132*z+.073*x)+k*(7.+6.*sin(.015*x+.016*z)*cos(z*.027)+4.*cos(.023*x-.019*z))

static func lane(z):
 return sin(.043*z)*7.+sin(z*.071)*1.9

func refresh(pos):
 player_pos=pos
 var cell=Vector2i(floori(pos.x/SIZE),floori(pos.z/SIZE))
 if center != cell:
  center=cell
  pending.clear()
  for key in tiles.keys():
   if max(abs(key.x-cell.x),abs(key.y-cell.y))>RADIUS:
    tiles[key].queue_free()
    tiles.erase(key)
  for i in range(-RADIUS,RADIUS+1):
   for j in range(-RADIUS,RADIUS+1):
    var q=cell+Vector2i(i,j)
    if not tiles.has(q):
     pending.append(q)
  pending.sort_custom(func(a,b):return (a-center).length_squared()>(b-center).length_squared())
 var budget=2
 while not pending.is_empty() and (budget>0 or (pending.back()-center).length_squared()<=2):
  var id=pending.pop_back()
  tiles[id]=make_tile(id)
  budget-=1

func batch(parent,key,transforms):
 if transforms.is_empty():return
 var mm=MultiMesh.new()
 mm.transform_format=MultiMesh.TRANSFORM_3D
 mm.mesh=library[key]
 mm.instance_count=transforms.size()
 for i in transforms.size():
  mm.set_instance_transform(i,transforms[i])
 var n=MultiMeshInstance3D.new()
 n.multimesh=mm
 if key=="grassFan":
  n.material_override=grass_material
 if key in ["grassFan","meadowBloom"]:
  n.visibility_range_end=78.
  n.visibility_range_end_margin=6.
  n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 parent.add_child(n)

func make_tile(id):
 var chunk=Node3D.new()
 chunk.position=Vector3(id.x*SIZE,0,id.y*SIZE)
 add_child(chunk)
 var verts=PackedVector3Array()
 var norms=PackedVector3Array()
 var indices=PackedInt32Array()
 const RES=24
 for j in RES+1:
  for i in RES+1:
   var u=i*2.
   var v=j*2.
   var x=u+chunk.position.x
   var z=v+chunk.position.z
   verts.append(Vector3(u,elevation(x,z),v))
   norms.append(Vector3(elevation(x-.5,z)-elevation(x+.5,z),1,elevation(x,z-.5)-elevation(x,z+.5)).normalized())
   if i>0 and j>0:
    var n=verts.size()-1
    indices.append_array(PackedInt32Array([n-RES-2,n-RES-1,n,n-RES-2,n,n-1]))
 var data=[]
 data.resize(Mesh.ARRAY_MAX)
 data[Mesh.ARRAY_VERTEX]=verts
 data[Mesh.ARRAY_NORMAL]=norms
 data[Mesh.ARRAY_INDEX]=indices
 var ground=MeshInstance3D.new()
 var shape=ArrayMesh.new()
 shape.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,data)
 ground.mesh=shape
 ground.material_override=soil_material
 ground.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 chunk.add_child(ground)
 var rng=RandomNumberGenerator.new()
 rng.seed=hash(id)^87107
 var groups={"grassFan":[],"meadowBloom":[],"canopy":[],"highFlower":[],"antHut":[]}
 var kind=posmod(hash(Vector2i(floori(id.x/3.),floori(id.y/3.))),4)
 for i in 295:
  var x=rng.randf_range(.1,47.9)
  var z=rng.randf_range(.1,47.9)
  var u=x+chunk.position.x
  var v=z+chunk.position.z
  var edge=absf(fposmod(u-lane(v)+42.,84.)-42.)
  var key="grassFan"
  var size=rng.randf_range(.34,1.32)
  if i<2 and edge>17.:
   key="canopy" if kind==0 or rng.randf()<.28 else "highFlower"
   size=rng.randf_range(.34,.94)
  elif i<15 and edge>12.:
   size=rng.randf_range(3.,10.)
  elif i%9==0 and edge>4.:
   key="meadowBloom"
   size=rng.randf_range(.28,1.08 if kind==1 else .52)
  if edge<2.3 or (edge<4. and size>1.):continue
  if absf(u)<13 and absf(v-210)<18:continue
  if size>2. and not clearance.call(Vector2(u,v)):continue
  var rotation_basis=Basis(Vector3.UP,rng.randf()*TAU).scaled(Vector3.ONE*size)
  groups[key].append(Transform3D(rotation_basis,Vector3(x,elevation(u,v)-.05,z)))
 if kind==2 and clearance.call(Vector2(chunk.position.x+24,chunk.position.z+16)):
  for i in 4:
   var x=16.+i*5
   var z=16.+sin(i)*6
   groups.antHut.append(Transform3D(Basis.IDENTITY,Vector3(x,elevation(x+chunk.position.x,z+chunk.position.z),z)))
 for key in groups:batch(chunk,key,groups[key])
 return chunk
