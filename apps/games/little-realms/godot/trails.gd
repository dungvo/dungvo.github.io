extends Node3D

const LIB=preload("res://trails.res")
const NAMES=["Cổng Rễ","Đồi Bồ Công Anh","Tổ Kiến Đỏ","Rừng Nấm","Lưới Sương","Đồi Hoa Dại","Vòm Ốc Sên","Bãi Đom Đóm","Trại Hạt Dẻ","Gốc Cổ Thụ"]
const PLACES=[Vector2(0,123),Vector2(-98,128),Vector2(-164,38),Vector2(-143,-88),Vector2(-64,-139),Vector2(48,-140),Vector2(152,-77),Vector2(160,49),Vector2(86,132),Vector2.ZERO]
const NOTES=[
 "Rễ đa vươn thành vòm. Lối giữa hai thân cây dẫn về đồi.",
 "Hạt bồ công anh nhẹ như những chiếc dù. Đứng dưới tán và nhìn lên.",
 "Khi trời sáng, đàn kiến đi thành hàng trước cửa tổ.",
 "Đếm những chấm trắng dưới tán nấm màu cam.",
 "Sợi tơ giữ những giọt nước như chuỗi ngọc.",
 "Bên kia lưng đồi, những cánh hoa đón nắng sớm.",
 "Chiếc vỏ rỗng cuộn thành một đường xoắn khổng lồ.",
 "Đom đóm tụ về giữa những ngọn lau khi trời tối.",
 "Mũ hạt dẻ trở thành mái nhà của người tí hon.",
 "Hai thân cây ở giữa đồng là mốc tìm đường về."
]
const HILL=Vector2(0,210)
const Field=preload("res://terrain.gd")
var blocks=[]
var grid=AStarGrid2D.new()
var ants=[]
var sparks=[]
var pins=[]
var paths=[]
var sites=[]

static func world(v):
 return Vector3(v.x,Field.elevation(v.x,v.y),v.y)

static func flat(v):
 return Vector2(v.x,v.z)

static func clear_of_site(v):
 for a in PLACES:
  if v.distance_squared_to(a+Vector2(0,-7))<22*22:return false
 return true

func obstacle(c,w,h):
 blocks.append(Rect2(c-Vector2(w,h),Vector2(2*w,2*h)))

func setup(meshes):
 for i in PLACES.size():
  var a=PLACES[i]
  var item=MeshInstance3D.new()
  item.name="Stop_"+str(i)
  item.mesh=LIB.get_item_mesh(LIB.find_item_by_name("stop"+str(i)))
  item.visibility_range_end=195
  item.visibility_range_end_margin=8
  # The baked positions are already in world coordinates.
  add_child(item)
  sites.append(item)
  var pin=MeshInstance3D.new()
  pin.mesh=meshes.gem
  pin.position=world(a)+Vector3.UP*1.8
  add_child(pin)
  pins.append(pin)
  if i in [0,9]:
   for s in [-1,1]:obstacle(a+Vector2(s*6,-9),3.6 if i==9 else 2.,3.)
  if i==2:obstacle(a+Vector2(0,-13),8.6,8.6)
  if i in [3,8]:
   for j in range(-3,4):obstacle(a+Vector2(j*5,-9-abs(j%2)*7),1.62,1.62)
  if i==6:obstacle(a+Vector2(0,-9),7,1.8)
 grid.region=Rect2i(-220,-220,441,461)
 grid.diagonal_mode=AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
 grid.default_compute_heuristic=AStarGrid2D.HEURISTIC_OCTILE
 grid.default_estimate_heuristic=AStarGrid2D.HEURISTIC_OCTILE
 grid.jumping_enabled=true
 grid.update()
 for b in blocks:
  var zone=b.grow(1.35)
  grid.fill_solid_region(Rect2i(Vector2i(zone.position.floor()),Vector2i(zone.size.ceil())+Vector2i.ONE))
 for i in 12:
  var ant=MeshInstance3D.new()
  ant.mesh=meshes.worker
  add_child(ant)
  ants.append(ant)
 var glow=StandardMaterial3D.new()
 glow.emission_enabled=true
 glow.emission=Color("ffda54")
 glow.emission_energy_multiplier=3.
 var sphere=SphereMesh.new()
 sphere.radius=.085
 sphere.height=.17
 sphere.radial_segments=8
 sphere.rings=4
 sphere.material=glow
 for i in 34:
  var dot=MeshInstance3D.new()
  dot.mesh=sphere
  add_child(dot)
  sparks.append(dot)
 for i in 8:
  var bead=MeshInstance3D.new()
  bead.mesh=sphere
  add_child(bead)
  paths.append(bead)

func blocked(at):
 for b in blocks:
  if b.grow(.27).has_point(at):return true
 return false

func route(start,finish):
 var entry=start.clamp(Vector2(-215,-215),Vector2(215,235))
 # From outside the atlas, intersect its perimeter before navigating the core.
 if entry!=start:
  var d=start-finish
  var factor=1.
  if d.x!=0:factor=minf(factor,((215. if d.x>0 else -215.)-finish.x)/d.x)
  if d.y!=0:factor=minf(factor,((235. if d.y>0 else -215.)-finish.y)/d.y)
  entry=finish+d*factor
 var begin=Vector2i(entry.round())
 var path=grid.get_point_path(begin,Vector2i(finish.round()),true)
 if path.is_empty():
  for delta in [Vector2i(0,3),Vector2i(3,0),Vector2i(0,-3),Vector2i(-3,0)]:
   if not grid.is_point_solid(begin+delta):
    path=grid.get_point_path(begin+delta,Vector2i(finish.round()))
    if not path.is_empty():break
 if path.is_empty():return PackedVector2Array([finish])
 return path

func animate(t,light,seen,pos,goal):
 for i in pins.size():
  var pin=pins[i]
  pin.visible=(seen&(1<<i))==0 and pin.position.distance_squared_to(pos)<4900
  pin.position.y=world(PLACES[i]).y+1.7+.17*sin(2.3*t+i)
  pin.rotation.y=t
 for i in ants.size():
  var a=ants[i]
  a.visible=light>.35 and flat(pos).distance_to(PLACES[2])<55.
  if a.visible:
   var x=fposmod(i*2.+t*2.3,24.)-12.
   a.position=world(PLACES[2]+Vector2(x,2.+sin(x*.7)))+Vector3.UP*.04
   a.rotation.y=-PI/2
 for i in sparks.size():
  var dot=sparks[i]
  dot.visible=light<.52 and flat(pos).distance_to(PLACES[7])<58.
  if dot.visible:
   dot.position=world(PLACES[7]+Vector2(10*cos(t*.27+i*2.4),9*sin(i*3.3+t*.29)))+Vector3.UP*(2.6+1.55*sin(i+t))
   dot.scale=Vector3.ONE*(.88+.58*sin(i+3*t))
 for i in paths.size():
  var x=flat(pos)
  var d=1.7+i*1.63+fposmod(t*1.4,1.63)
  paths[i].visible=goal!=null and x.distance_to(goal)>d
  if paths[i].visible:paths[i].position=world(x.move_toward(goal,d))+Vector3.UP*.32
