extends "res://ravine.gd"
const Map=preload("res://basin.gd")
var home=preload("res://orchard.gd").new()
var havens=preload("res://havens.gd").new()
var pearl=Node3D.new()
var wheel=Node3D.new()
var path_lilies=Node3D.new()
var lamp_flame=Node3D.new()
var cache=[]
var motes=[]
var host=preload("res://explorer.gd").new()
var beacons=[]
var wake=[]
var shine
var bark=ShaderMaterial.new()
var limbs=[]

func timber(start,end,width):
 var direction=end-start
 var basis=Basis(Quaternion(Vector3.UP,direction.normalized()))
 limbs.append(Transform3D(basis*Basis.from_scale(Vector3(width,direction.length(),width)),(start+end)*.5))

func build_timber():
 var log_mesh=CylinderMesh.new()
 log_mesh.height=1.
 log_mesh.bottom_radius=.5
 log_mesh.top_radius=.32
 log_mesh.radial_segments=16
 var wood=MultiMesh.new()
 wood.transform_format=MultiMesh.TRANSFORM_3D
 wood.mesh=log_mesh
 wood.instance_count=limbs.size()
 for index in limbs.size():wood.set_instance_transform(index,limbs[index])
 var layer=MultiMeshInstance3D.new()
 layer.multimesh=wood
 bark.shader=preload("res://bark.gdshader")
 layer.material_override=bark
 add_child(layer)
# A bounded, visual-only near-field LOD. Cells are keyed in world coordinates.
var near_grass: MultiMeshInstance3D
var grit=MultiMeshInstance3D.new()
var sprouts=MultiMeshInstance3D.new()
var clover=MultiMeshInstance3D.new()
var last_grass_cell=Vector2i(2147483647,2147483647)
const GRASS_CELL=1.15
const GRASS_RADIUS=12

func fine_blades():
 var surface=SurfaceTool.new()
 surface.begin(Mesh.PRIMITIVE_TRIANGLES)
 for blade in 5:
  var angle=blade*2.39996
  var side=Vector3(cos(angle),0,sin(angle))
  var forward=side.cross(Vector3.UP)
  var root=side*(.07+blade*.021)
  var height=.48+.19*blade
  for segment in 5:
   var t=segment/5.
   var u=(segment+1)/5.
   var a=root+Vector3.UP*height*t+forward*t*t*.39
   var b=root+Vector3.UP*height*u+forward*u*u*.39
   var w=.049*(1.-t)*(.75+.25*sin(t*PI))
   var v=.049*(1.-u)*(.75+.25*sin(u*PI))
   var points=[a-side*w,a+side*w,b+side*v,a-side*w,b+side*v,b-side*v]
   for k in 6:
    var top=k in [2,4,5]
    var tone=Color("244524").lerp(Color("c9da61") if blade%2 else Color("91c95a"),u if top else t)
    if k in [0,3,5]:tone=tone.darkened(.19)
    surface.set_color(tone)
    surface.set_normal((forward+Vector3.UP*.42).normalized())
    surface.add_vertex(points[k])
 return surface.commit()

func clover_mesh():
 var surface=SurfaceTool.new()
 surface.begin(Mesh.PRIMITIVE_TRIANGLES)
 for index in 9:
  var petal=index>=4
  var angle=(index-4)*TAU/5. if petal else index*PI*.5
  var stem=Vector3.UP*(.31 if petal else .028)
  var ray=Vector3(cos(angle),0,sin(angle))
  var tip=stem+ray*(.116 if petal else .255)+Vector3.UP*(.043 if petal else .112)
  var crown=stem.lerp(tip,.67)
  var wing=ray.cross(Vector3.UP)*(.057 if petal else .097)
  var base=Color("ffad25") if petal else Color("26532f")
  var edge=Color("fff3c5") if petal else Color("99c949")
  for vertex in [stem,crown-wing,tip,stem,tip,crown+wing]:
   surface.set_normal(Vector3.UP)
   surface.set_color(base if vertex==stem else edge)
   surface.add_vertex(vertex)
 for side in [Vector3.RIGHT,Vector3.BACK]:
  var width=side*.012
  var end=Vector3.UP*.324
  for vertex in [-width,width,end+width,-width,end+width,end-width]:
   surface.set_normal(Vector3.UP)
   surface.set_color(Color("659033"))
   surface.add_vertex(vertex)
 return surface.commit()

func make_near_grass():
 near_grass=MultiMeshInstance3D.new()
 near_grass.name="TinyFineGrassLOD"
 var mm=MultiMesh.new()
 mm.transform_format=MultiMesh.TRANSFORM_3D
 mm.mesh=fine_blades()
 mm.instance_count=(2*GRASS_RADIUS+1)*(2*GRASS_RADIUS+1)
 mm.visible_instance_count=0
 mm.custom_aabb=AABB(Vector3(-17,-.2,-17),Vector3(34,4,34))
 near_grass.multimesh=mm
 var wind=ShaderMaterial.new()
 wind.shader=preload("res://grass.gdshader")
 wind.set_shader_parameter("close_blades",true)
 near_grass.material_override=wind
 near_grass.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 near_grass.visible=false
 add_child(near_grass)
 for layer in [grit,sprouts,clover]:
  near_grass.add_child(layer)
  var batch_mesh=MultiMesh.new()
  batch_mesh.transform_format=MultiMesh.TRANSFORM_3D
  batch_mesh.instance_count=mm.instance_count
  batch_mesh.visible_instance_count=0
  batch_mesh.custom_aabb=mm.custom_aabb
  layer.multimesh=batch_mesh
 sprouts.multimesh.mesh=mm.mesh
 sprouts.material_override=wind
 clover.multimesh.mesh=clover_mesh()
 clover.material_override=wind
 var pebble=SphereMesh.new()
 pebble.radial_segments=7
 pebble.rings=3
 grit.multimesh.mesh=pebble
 grit.material_override=tint("b4784e")

func joint_at(loc):
 var tile=Map.Home.TILE*Map.Home.U
 var offset=loc-Map.Home.DRIVE*Map.Home.U
 var seam=offset.snapped(tile)-offset
 var across=roundf(offset.y/tile.y-.5)*tile.y+tile.y*.5-offset.y
 var joint=loc+(Vector2(seam.x,0.) if absf(seam.x)<absf(across) else Vector2(0.,across))
 return joint if joint.distance_squared_to(loc)<.36 else Vector2.INF

func lawn_at(q):
 if Map.Home.DECK.has_point(q/Map.Home.U):return false
 if Map.little(q):
  if Map.stream(q) or Map.WALL.grow(7.).has_point(q) or Map.district(q)>=0:return false
  if on_bank(Map.xyz(q)) or absf(q.x)<14. or absf(q.x-60.)<9.:return false
  for site in Map.SITES:
   if q.distance_squared_to(site)<81.:return false
  return true
 var p=q/Map.Home.U
 # Only explicit lawn/orchard patches; no pavement, rooms or water.
 return (Rect2(-19,8,7,11).has_point(p) or Rect2(-3.4,9,10.8,10).has_point(p) or Rect2(-19,-28,11,7).has_point(p) or Rect2(3,-28,6,7).has_point(p)) and not Map.Home.ray_blocked(p,0.,.05)

func update_near_grass(c):
 var q=Map.flat(c.hero.position)
 near_grass.visible=c.factor<Map.Home.TINY*3.1 and not Map.inside(q)
 if not near_grass.visible:return
 near_grass.material_override.set_shader_parameter("walker",q)
 var cell=Vector2i((q/(GRASS_CELL*4.)).floor())*4
 if cell==last_grass_cell:return
 last_grass_cell=cell
 var center=Vector2(cell)*GRASS_CELL
 near_grass.position=Map.xyz(center)
 var rand=RandomNumberGenerator.new()
 var k=0
 var stones=0
 var shoots=0
 var blooms=0
 for z in range(-GRASS_RADIUS,GRASS_RADIUS+1):
  for x in range(-GRASS_RADIUS,GRASS_RADIUS+1):
   var at=cell+Vector2i(x,z)
   rand.seed=hash(Vector3i(at.x,27021,at.y))
   var loc=Vector2(at)*GRASS_CELL+Vector2(rand.randf_range(-.46,.46),rand.randf_range(-.46,.46))
   if Map.Home.DECK.has_point(loc/Map.Home.U):continue
   var lawn=lawn_at(loc)
   if not lawn and not Map.Home.paved(loc/Map.Home.U):continue
   if rand.randf()<.32:
    var radius=rand.randf_range(.028,.118)
    var rock=Basis(Vector3.UP,rand.randf_range(0.,TAU))*Basis.from_scale(Vector3(1.4,.56,.94)*radius)
    grit.multimesh.set_instance_transform(stones,Transform3D(rock,Map.xyz(loc-center)))
    stones+=1
   if lawn and rand.randf()<.19:
    var flower=Basis(Vector3.UP,rand.randf_range(0.,TAU))*rand.randf_range(.65,1.36)
    clover.multimesh.set_instance_transform(blooms,Transform3D(flower,Map.xyz(loc-center,-.006)))
    blooms+=1
    continue
   if not lawn:
    var joint=joint_at(loc)
    if joint.is_finite():
     var size=rand.randf_range(.10,.48)
     var shoot=Basis(Vector3.UP,rand.randf_range(0.,TAU))*size
     sprouts.multimesh.set_instance_transform(shoots,Transform3D(shoot,Map.xyz(joint-center,-.008)))
     shoots+=1
    continue
   var height=rand.randf_range(.72,1.76)
   var wide=rand.randf_range(.73,1.13)
   var basis=Basis(Vector3.UP,rand.randf_range(0.,TAU))*Basis.from_scale(Vector3(wide,height,wide))
   near_grass.multimesh.set_instance_transform(k,Transform3D(basis,Map.xyz(loc-center,-.006)))
   k+=1
 near_grass.multimesh.visible_instance_count=k
 grit.multimesh.visible_instance_count=stones
 sprouts.multimesh.visible_instance_count=shoots
 clover.multimesh.visible_instance_count=blooms

# Swap only the shared primitive used by a batch. Keep transforms, colours and
# all navigation anchors fixed. Two thresholds avoid flicker around the boundary.
var far_sphere=SphereMesh.new()
var scenery=[]
var last_lens=Vector3(INF,INF,INF)

func setup(bank):
 super.setup(bank)
 far_sphere.radial_segments=6
 far_sphere.rings=3
 for parent in [self,home]:
  for obj in parent.get_children():
   if not obj is MultiMeshInstance3D:continue
   var batch=obj.multimesh
   if not batch.mesh is SphereMesh or batch.instance_count<16:continue
   if not obj.has_meta("land_bounds"):continue
   var box=parent.transform*obj.get_meta("land_bounds")
   var threshold=255. if parent==self else 416.
   scenery.append([batch,batch.mesh,box,threshold])

func update_detail(lens):
 if lens.distance_squared_to(last_lens)<16.:return
 last_lens=lens
 for group in scenery:
  var bounds=group[2]
  var at=lens.clamp(bounds.position,bounds.end)
  var r=group[3]+(42. if group[0].mesh!=far_sphere else 0.)
  var shape=far_sphere if lens.distance_squared_to(at)>r*r else group[1]
  if group[0].mesh!=shape:group[0].mesh=shape

func block(at,extent,hue,base=null):
 return add_form("box",at,extent,hue,Vector3.ZERO,base)

func deck(a,b,y,c):
 var pos=Vector3((a.x+b.x)*.5,y-.5,(a.y+b.y)*.5)
 var extent=Vector3(b.x-a.x,1,b.y-a.y)
 if c in ["799f46","509253","789e40","559758"]:
  var bed=block(pos,extent,c,self)
  var soil=ShaderMaterial.new()
  soil.shader=preload("res://garden_soil.gdshader")
  soil.set_shader_parameter("base_color",Color(c))
  bed.material_override=soil
  bed.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 else:block(pos,extent,c)

func board(p,name_at):
 var x=Node3D.new()
 add_child(x)
 x.position=p
 var label=Label3D.new()
 label.text=name_at
 label.billboard=BaseMaterial3D.BILLBOARD_ENABLED
 label.font_size=48
 label.outline_size=14
 label.modulate=Color("ffefb0")
 label.outline_modulate=Color("123638")
 label.pixel_size=.0115
 label.position.y=3.37
 label.visibility_range_end=36.
 x.add_child(label)
 var ring_mesh=add_form("ring",Vector3(0,.1,0),Vector3(1.6,1.,1.6),"ffeda4",Vector3.ZERO,x)
 beacons.append(ring_mesh)

func water_at(p,w,h):
 var water=MeshInstance3D.new()
 water.mesh=PlaneMesh.new()
 water.mesh.size=Vector2(w,h)
 water.position=p
 var mat=ShaderMaterial.new()
 mat.shader=preload("res://lagoon.gdshader")
 water.material_override=mat
 add_child(water)

func ramp(sign_z):
 for j in 20:
  var a=Vector2(60,-23+sign_z*(44.-j))
  var b=a-Vector2(0,sign_z)
  var start=Map.grounded(a,false)
  var end=Map.grounded(b,false)
  var pos=(start+end)*.5
  var rot=Vector3(-atan((end.y-start.y)/(end.z-start.z)),0.,0.)
  add_form("box",pos-Vector3.UP*.13,Vector3(12.3,.28,start.distance_to(end)+.08),"486164" if j%4 else "719395",rot)
  for side in [-1,1]:
   if j%3==0:oval(pos+Vector3(4.8*side,.17,0),Vector3(.59,.24,.65),"93ffdc")
   add_form("box",pos+Vector3(5.76*side,.46,0),Vector3(.6,.8,1.23),"315861",rot)

func tunnel():
 # The wall contains a sloping trunk, a T junction and a chamber, all in one scene.
 for s in [-1,1]:
  var z=-23.+s*44.
  for j in 9:
   var y=j*3.+1.44
   for k in 14:
    var x=37.5+9.*k
    if j<3 and absf(x-60)<11.:continue
    block(Vector3(x,y,z),Vector3(8.87,2.93,.94),["a65a41","bd7956","be6b4c","915440"][(j*17+k*7)%4])
  for side in [-1,1]:
   var p=Vector3(60.+side*6.7,0,z+s*.6)
   block(p+Vector3.UP*4.45,Vector3(1.55,9.,2.),"d9ab79")
   for i in 2:oval(p+Vector3(0,2.+4.*i,s*1.3),Vector3(.69,.89,.69),"ffeda4")
   for k in 4:
    var a=(k+.5)*PI/8.
    add_form("box",p+Vector3(side*(cos(a)*6.7-6.7),2.2+sin(a)*6.7,0),Vector3(1.65,2.66,2.),"f3ce8d" if k%2 else "daa06c",Vector3(0,0,side*a))
  for side in [42.,112.]:
   block(Vector3(side,4.25,z-s*.55),Vector3(24. if side==42. else 92.,9.,1.),"764738")
  block(Vector3(60,16.,z-s*.6),Vector3(16,15,1),"874231")
  for j in 26:
   var p=Vector3(37.+j*4.5,26.7,z+s*.72)
   if absf(p.x-60)<9.:continue
   for k in range(1,3+(j*17)%9):
    oval(p+Vector3(sin(k)*.81,-k*1.7,0),Vector3(2.83,3.55,.95),"739338" if k%2 else "538044",sin(j+k)*.77)
  ramp(s)
 for i in 17:
  var pos=Vector3(32.9,10.8,-65.1+5.2*i)
  block(pos,Vector3(1.,32.,5.13),"a56040" if i%2 else "ac7252")
  var h=rng.randf_range(3.,21.)
  line(pos+Vector3(-.65,16.,0),pos+Vector3(-.65,16.-h,0),.32,"3f6638")
  for j in int(h*.66):oval(pos+Vector3(-.75,15.-j*1.5,0),Vector3(.88,3.,2.),"68933f",.24)
 block(Vector3(95,26.7,-23),Vector3(126,1,88),"687d42")
 block(Vector3(60,7,-23),Vector3(12,1,88),"34454e")
 block(Vector3(104,.7,-23),Vector3(79,1,12),"163846")
 block(Vector3(119.5,7.,-23.),Vector3(51,1,50),"193b48")
 block(Vector3(53,-1,-23),Vector3(2,20,88),"275155")
 for s in [-1,1]:
  block(Vector3(67,-1,-23+25*s),Vector3(2,20,38),"225053")
  block(Vector3(80,-6,-23+7*s),Vector3(28,14,2),"265458")
  block(Vector3(93,-1,-23+15.5*s),Vector3(2,18,19),"235052")
  block(Vector3(119.5,-1,-23+26*s),Vector3(51,18,2),"194249")
 block(Vector3(146,-1,-23),Vector3(2,18,50),"143749")
 deck(Vector2(54,-47),Vector2(66,1),-8.02,"32585b")
 deck(Vector2(66,-29),Vector2(94,-17),-8.02,"34606b")
 deck(Map.PORT.position,Map.PORT.end,-8.06,"2b5960")
 for k in 15:
  var at=Vector3(60,-8.,-44+k*3)
  if k%2==1:
   block(at+Vector3.UP*12,Vector3(12,1,1.35),"376b66")
  for side in [-1,1]:
   if side==1 and absf(at.z+23)<6:continue
   var p=at+Vector3(side*5.89,0,0)
   block(p+Vector3.UP*5.8,Vector3(.73,12,1.1),"427576")
   oval(p+Vector3(0,1.85,0),Vector3(1.08,.41,.68),"93ffdc")
 for j in 10:
  block(Vector3(68+3*j,-8,-23),Vector3(2.92,.1,7),"8d674b" if j%2 else "ab7b58")
  for side in [-1,1]:
   oval(Vector3(68+3*j,-6.,-23+side*5.56),Vector3(.76,1.3,.63),"ffcd4f")
 # Bioluminescent cistern. A raised wooden quay crosses the two gutters.
 for side in [-1,1]:
  water_at(Vector3(79,-7.95,-23+side*4.8),26.,2.36)
  for i in 6:
   var home=Map.xyz(Map.Home.port_house(side,i),-8.)
   cottage(home,Map.Home.port_size(i))
   for j in 7:
    var foot=home+Vector3(-2.9+j,-.12,-5.*side)
    var cap=foot+Vector3.UP*rng.randf_range(.7,2.65)
    line(foot,cap,.104,"5c9b94")
    oval(cap,Vector3(.9,.49,.92),"93ffdc" if j%3 else "ffeda4")
 for i in 52:
  var p=Vector3(rng.randf_range(94.,144.),5.9,rng.randf_range(-48.,1.))
  var d=rng.randf_range(1.,5.2)
  line(p,p-Vector3.UP*d,.09,"6e9575")
  oval(p-Vector3.UP*d,Vector3(.32,.8,.34),"93ffdc" if i%3 else "ffeda4")
 for j in 32:
  var a=Vector3(96+j*1.45,-8.02,-23.+2.8*sin(j*.42))
  oval(a,Vector3(2.68,.19,1.93),"638582" if j%2 else "517276")
 for i in 13:
  var a=i*TAU/13.
  var to=Vector3(cos(a),sin(a),0)*3.4
  line(Vector3.ZERO,to,.16,"ffb536",wheel)
  add_form("box",to,Vector3(.79,1.3,1.77),"c66c33" if i%2 else "fbbe4b",Vector3(0,0,a),wheel)
 for s in [-1,1]:add_form("ring",Vector3(0,0,.76*s),Vector3(3,.62,3),"fbcc78",Vector3(PI*.5,0,0),wheel)
 oval(Vector3.ZERO,Vector3(1,1,2),"93ffdc",0.,wheel)
 wheel.position=Vector3(132,-4.5,-13.9)
 for j in 2:oval(Vector3(116,-7.82+j*.37,-34.2),Vector3(2.-.61*j,.52,2.-.61*j),"88a996")
 oval(Vector3.ZERO,Vector3(.88,1.18,.88),"93ffdc",0.,pearl)
 add_form("ring",Vector3.ZERO,Vector3(.82,.59,.82),"ffeda4",Vector3(0,.4,.48),pearl)
 shine=OmniLight3D.new()
 shine.light_color=Color("93ffdc")
 shine.omni_range=14.
 shine.light_energy=1.9
 add_child(shine)
 for i in 21:
  motes.append(oval(Vector3.ZERO,Vector3.ONE*.093,"93ffdc",0.,self))
 board(Vector3(65,-8,-23),"Xóm Lân Tinh   ›")
 board(Vector3(116,-8,-32),"Ngọc nước")
 board(Vector3(132,-8,-10),"Guồng nước")

func garden_detail(bank):
 # A separate seed keeps all existing procedural placements unchanged.
 var detail_rng=RandomNumberGenerator.new()
 detail_rng.seed=2702
 var grass=[]
 for i in 640:
  var q=Vector2(detail_rng.randf_range(-158.,159.),detail_rng.randf_range(-180.,143.))
  if not Map.little(q) or Map.stream(q) or Map.WALL.grow(7.).has_point(q) or Map.district(q)>=0 or Map.Home.DECK.has_point(q/Map.Home.U):continue
  if absf(q.x)<19. or absf(q.x-60.)<10. or absf(q.y+43.)<7. or absf(q.y+3.)<7.:continue
  var h=detail_rng.randf_range(.65,2.2)
  grass.append(Transform3D(Basis(Vector3.UP,detail_rng.randf_range(0.,TAU))*h,Map.xyz(q)))
 var wind=ShaderMaterial.new()
 wind.shader=preload("res://grass.gdshader")
 batch(bank.grassFan,wind,grass)

func landscape(bank):
 garden_detail(bank)
 make_near_grass()
 for obj in [pearl,wheel,path_lilies,host,lamp_flame]:add_child(obj)
 add_child(havens)
 havens.build(self,bank)
 water_at(Vector3(-62,-.46,-23),200.,40.4)
 deck(Vector2(-162,-3),Vector2(33,146),-.006,"799f46")
 deck(Vector2(-162,-184),Vector2(33,-43),-.006,"509253")
 deck(Vector2(33,21),Vector2(163,146),-.006,"789e40")
 deck(Vector2(33,-184),Vector2(163,-67),-.006,"559758")
 deck(Vector2(-161,-3),Vector2(33,-2.9),-.08,"e2bd75")
 deck(Vector2(-161,-43.08),Vector2(33,-43),-.08,"e2bd75")
 tunnel()
 host.assemble(bank)
 host.position=Vector3(101,-8,-21)
 host.rotation.y=-PI*.5
 oval(Vector3(0,2.,0),Vector3(1.4,.56,1.45),"93ffdc",0.,host)
 for i in 8:
  var at=Vector3(-66,-.17,-4.5-i*5.35)
  oval(at,Vector3(9,.45,8),"8eb744" if i%2 else "53943a",0.,path_lilies)
  oval(at+Vector3(.52,.23,0),Vector3(.8,.22,.87),"93ffdc",0.,path_lilies)
 for i in 3:
  var prize=Node3D.new()
  add_child(prize)
  prize.position=Map.xyz(Map.LOOT[i])
  oval(Vector3(0,1,0),Vector3(.68,1.21,.72),"ffcd4f",0.,prize)
  add_form("ring",Vector3.ZERO,Vector3(1.65,1,1.65),"ffeda4",Vector3.ZERO,prize)
  cache.append(prize)
 for i in 8:
  var pos=Vector3((-1. if i%2 else 1.)*(9.+i*.81),0,4.+i*3)
  blossom(pos+Vector3.UP*(3.6+i*.38),"ffb057" if i%3 else "fff1ba",2.6,true)
  oval(pos+Vector3.UP*2.,Vector3(4,.31,1.7),"679532",.5 if i%2 else -.5)
 for i in 3:wake.append(add_form("ring",Vector3.ZERO,Vector3.ONE,"a6f8dc",Vector3.ZERO,self))
 for i in [0,1,2,3,5,6,7,13]:
  board(Map.xyz(Map.PINS[i]),Map.NAMES[i])
 # Landmarks visible from the other bank.
 for i in 8:
  cottage(Map.xyz(Map.Home.cottage_center(i)),Map.Home.cottage_size(i))
 for k in 2:
  var center=Vector3(-11,1.+k*1.23,-95)
  for i in 12:
   var a=TAU*i/12.+k*.31
   var p=center+Vector3(cos(a),0,sin(a))*(2.-k*.65)
   add_form("seed",p,Vector3(4.-k,.56,1.26),"ff8e7e" if k else "e74954",Vector3(0,-a,.72))
 for i in 3:oval(Vector3(-11,3.7+i*1.1,-95),Vector3(2.72-i,.99,2.72-i),"ffeda4",0.,lamp_flame)
 for i in 10:
  var z=60.+6*i
  block(Vector3(-4,-1.21,z),Vector3(107.,2.5,5.87),"b67542" if i%2 else "9b6038")
  for s in [-1,1]:oval(Vector3(43*s,.13,z),Vector3(1.7,.27,1.7),"755337")
 for i in 8:
  for j in 6:block(Vector3(-124.+8.8*i,-.13,101.+6*j),Vector3(8.61,.27,5.8),"c88c64" if (i+j)%2 else "d8996a")
 for base in Map.Home.ROOT_BASES:
  var p=Map.xyz(base)
  timber(p-Vector3.UP,p+Vector3(0,42,-7),Map.Home.TRUNK_RADIUS*2.)
  for j in 9:
   var a=j*TAU/9.
   var tip=p+Vector3(cos(a)*18,29.+j*.7,sin(a)*18)
   timber(p+Vector3.UP*21.,tip,3.7)
   oval(tip,Vector3(31,12,29),"409754" if j%2 else "7fae3e",.09)
   var toe=Map.xyz(Map.Home.root_tip(j))
   var bend=p+toe*.63+Vector3.UP*1.45
   var direction=toe.normalized()
   timber(p+Vector3.UP*9.,bend+direction*.32,Map.Home.ROOT_RADIUS*2.)
   timber(bend-direction*.42,p+toe-Vector3.UP*.25,Map.Home.ROOT_RADIUS*1.45)
 build_timber()
 var leaf=Map.xyz(Map.SITES[2])
 oval(leaf,Vector3(27,.25,40),"469760")
 line(leaf,leaf+Vector3.UP*7,.21,"633c2e")
 block(leaf+Vector3(2.,6.1,0),Vector3(4,1.84,.2),"dc482e")
 add_child(home)
 home.build()
 # Cap the now accessible outer side of the brick culvert.
 block(Vector3(158.,9.,-23.),Vector3(1.,36.,88.),"ac6748")
 block(Vector3(-162.,-3.,-23.),Vector3(.36,6.,40.),"57724a")
 for i in 86:
  var p=Vector3(rng.randf_range(-153,28),-.46,rng.randf_range(-42,-4))
  if absf(p.x+66)<6 or absf(p.x)<8:continue
  var s=rng.randf_range(1.,5.)
  oval(p,Vector3(1.,.14,1.22)*s,"518b49")
  if i%4==0:blossom(p+Vector3.UP*.49,"ff717d",s*.64,false)
 for j in 7:
  var origin=Map.xyz(Map.SITES[j])
  var end=Vector3(0,0,22. if origin.z>0 else -79.)
  if j in [2,6]:end.x=60.
  if j==4:continue
  for k in 50:
   var p=origin.lerp(end,k/50.)+Vector3(1.6*sin(k*.38),-.15,2.*cos(k*.22))
   if not Map.WALL.has_point(Map.flat(p)) and not Map.stream(Map.flat(p)):
    oval(p,Vector3(6.,.34,6.),"a4b558" if j%2 else "9daf50")
 for i in 540:
  var p=Vector3(rng.randf_range(-155,155),0,rng.randf_range(-179,136))
  if Map.district(Map.flat(p))>=0 or Map.WALL.grow(5.).has_point(Map.flat(p)) or Map.stream(Map.flat(p)) or absf(p.x)<8. or (p.x> -55. and p.x<49. and p.z>55.):continue
  if i%6==0:
   var pos=p+Vector3.UP*rng.randf_range(4.,14.)
   blossom(pos,["fff2bc","ff9842","ff7275"][i%5%3],rng.randf_range(2.,5.1),true)
   oval(p.lerp(pos,.5),Vector3(4.9,.29,2.4),"699e37",.36)
  else:
   for k in 5:
    var d=(k-2)*.43
    oval(p+Vector3(d,.36,0),Vector3(.37,1.16,.55),"8dbe36" if i%2 else "468343",-d*.52)
 # Coloured stepping stones on the two approaches to the culvert.
 for side in [-1,1]:
  for i in 27:
   var a=Vector3(2.,0.,-23+side*36.).lerp(Vector3(60.,0.,-23+side*47.),i/27.)
   a.z+=side*sin(i*.13)*6.
   oval(a,Vector3(1.25,.09,.98),"ffdb89")

func update_world(c):
 for material in [bark,home.foliage]:
  material.set_shader_parameter("walker",c.hero.position+Vector3.UP*c.factor)
  material.set_shader_parameter("body_size",c.factor)
 update_detail(c.camera.position)
 update_near_grass(c)
 havens.animate(c)
 var t=c.elapsed
 var p=c.hero.position
 var q=Map.flat(p)
 var under=Map.inside(q)
 path_lilies.visible=c.opened
 pearl.visible=not c.gem
 pearl.position=Vector3(116,-6.43+sin(t*2.)*.21,-34.2)
 pearl.rotation.y=t
 if c.opened:wheel.rotation.z+=c.frame_dt
 lamp_flame.visible=c.lit
 shine.visible=under
 shine.position=p+Vector3.UP*2.92
 for i in motes.size():
  motes[i].visible=under
  if under:motes[i].position=p+Vector3(cos(i*1.85)*5.,2.3+sin(t+i*4.)*2.,sin(i*2.3)*5.)
 for i in cache.size():cache[i].visible=c.tasks[i]==3 and (c.seeds & (1<<i))==0
 for i in wake.size():
  wake[i].visible=(c.big and p.y< -.4) or c.swimming()
  var u=fposmod(t*.85+i/3.,1.)
  wake[i].position=Vector3(p.x,-.4,p.z)
  wake[i].scale=Vector3(1.+u*11.,.18,1.+u*11.)*(1. if c.big else .12)
 for i in trail.size():
  var dest=c.waypoint() if c.walking else c.goal()
  var dir=Map.flat(dest)-q
  var d=(i+fposmod(t*.84,1.))*1.64*sqrt(c.factor)
  var at=q+dir.normalized()*d
  trail[i].visible=ring.visible and d<dir.length()-1. and Map.allows(at,c.big,c.opened)
  if trail[i].visible:trail[i].position=Map.grounded(at,c.big)+Vector3.UP*.14
