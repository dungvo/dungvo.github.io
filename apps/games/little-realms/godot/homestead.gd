extends Node3D
const Plan=preload("res://estate.gd")
const CREAM="ffebc6"
const WOOD="98563d"
const DARK="563436"
const TEAL="206663"
const BRASS="edac54"
const WHITE="fff6e6"
const INK="273645"
const CLAY="cf593d"
var bins={}
var shapes={}
var rng=RandomNumberGenerator.new()
var live=[]
var steam=[]
var drops=[]
var breeze=[]
var oranges=[]
var area="garden"
var finishes={}
var foliage=ShaderMaterial.new()
var sun_disk
var screen_birds=[]

func add(kind,p,dim,c,rot=Vector3.ZERO,group=null):
 var pose=Transform3D(Basis.from_euler(rot)*Basis.from_scale(dim),p)
 if group:
  var ob=MeshInstance3D.new()
  ob.mesh=shapes[kind]
  ob.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
  ob.material_override=paint(c)
  ob.transform=pose
  group.add_child(ob)
  return ob
 var key=area+kind
 # Split the largest static batches by site so the GPU can skip other wings.
 if area in ["garden","rooms","patch","court","east"] and maxf(dim.x,dim.z)<8.:
  key+="%d/%d"%[floori((p.x+1.)/9.),floori((p.z+3.)/9.)]
 if not bins.has(key):bins[key]=[kind,[],area]
 bins[key][1].append([pose,Color(c)])
 return null

func paint(c):
 if not finishes.has(c):
  var m=StandardMaterial3D.new()
  m.albedo_color=Color(c)
  m.roughness=.85
  if c in ["ffdf75","83f4fa","fffebb"]:
   m.emission_enabled=true
   m.emission=Color(c)
   m.emission_energy_multiplier=.65
  finishes[c]=m
 return finishes[c]

func b(x,y,z,w,h,d,c,rot=Vector3.ZERO,group=null):
 return add("box",Vector3(x,y,z),Vector3(w,h,d),c,rot,group)
func o(x,y,z,w,h,d,c,rot=Vector3.ZERO,group=null):
 return add("orb",Vector3(x,y,z),Vector3(w,h,d),c,rot,group)
func jar(x,y,z,w,h,c,group=null):
 return add("jar",Vector3(x,y,z),Vector3(w,h,w),c,Vector3.ZERO,group)
func rod(a,end,w,c,group=null):
 var axis=end-a
 return add("box",(a+end)*.5,Vector3(w,axis.length(),w),c,Basis(Quaternion(Vector3.UP,axis.normalized())).get_euler(),group)
func flush():
 for data in bins.values():
  var mesh=MultiMesh.new()
  mesh.transform_format=MultiMesh.TRANSFORM_3D
  mesh.use_colors=true
  mesh.mesh=shapes[data[0]]
  mesh.instance_count=data[1].size()
  var bounds=AABB()
  var unit=AABB(-Vector3.ONE*.5,Vector3.ONE)
  for i in mesh.instance_count:
   var part_box=data[1][i][0]*unit
   bounds=part_box if i==0 else bounds.merge(part_box)
   mesh.set_instance_transform(i,data[1][i][0])
   mesh.set_instance_color(i,data[1][i][1])
  var n=MultiMeshInstance3D.new()
  n.multimesh=mesh
  n.set_meta("land_bounds",bounds)
  var m=StandardMaterial3D.new()
  m.vertex_color_use_as_albedo=true
  m.vertex_color_is_srgb=true
  m.roughness=.85
  n.material_override=m
  n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
  if data[2]=="foliage":n.material_override=foliage
  if data[2] in ["paving","deck","mulch"]:
   var stone=ShaderMaterial.new()
   stone.shader=preload("res://garden_soil.gdshader")
   stone.set_shader_parameter("paved",data[2]=="paving")
   stone.set_shader_parameter("wood",data[2]=="deck")
   stone.set_shader_parameter("mulch",data[2]=="mulch")
   n.material_override=stone
  if data[2]=="trellis" or (data[2] in ["garden","court","house","patch"] and data[0]=="box" and bounds.size.length()<24.):
   n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_ON
  add_child(n)
 bins.clear()

func build():
 Plan.prepare()
 scale=Vector3.ONE*Plan.U
 rng.seed=17061
 shapes["box"]=BoxMesh.new()
 var sphere=SphereMesh.new()
 sphere.radial_segments=10
 sphere.rings=5
 shapes["orb"]=sphere
 var cyl=CylinderMesh.new()
 cyl.top_radius=.5
 cyl.bottom_radius=.5
 cyl.height=1.
 cyl.radial_segments=12
 shapes["jar"]=cyl
 var ceramic=cyl.duplicate()
 ceramic.radial_segments=40
 shapes["ceramic"]=ceramic
 foliage.shader=preload("res://bark.gdshader")
 foliage.set_shader_parameter("foliage",true)
 var bank=CylinderMesh.new()
 bank.height=1.
 bank.bottom_radius=.5
 bank.top_radius=.5*Plan.BED_CAP
 bank.radial_segments=Plan.BED_SIDES
 shapes["bank"]=bank
 for i in 7:
  var g=Node3D.new()
  add_child(g)
  live.append(g)
 grounds()
 area="house"
 shell()
 area="rooms"
 living()
 kitchen()
 bedroom()
 bath()
 lab()
 flush()

func flowerpot(x,y,z,s,pot=CLAY):
 add("ceramic",Vector3(x,y+.18*s,z),Vector3(Plan.POT_FOOT,.36,Plan.POT_FOOT)*s,pot)
 jar(x,y+.34*s,z,Plan.POT_WIDTH*s,.09*s,pot)
 jar(x,y+.39*s,z,.41*s,.03*s,DARK)
 for i in 9:
  var t=i*2.4
  var a=Vector3(x,y+.35*s,z)
  var tip=a+Vector3(.31*cos(t),.42+.22*cos(t*4.),.31*sin(t))*s
  var center=a.lerp(tip,.66)
  add("orb",center,Vector3(.18,.63,.13)*s,["398353","65a439","97bf44"][i%3],Basis(Quaternion(Vector3.UP,(tip-a).normalized())).get_euler())

func bloom(x,y,z,s,color):
 for k in 5:
  var t=k*TAU/5.
  o(x+cos(t)*s*.084,y,z+sin(t)*s*.084,.15*s,.11*s,.15*s,color)
 o(x,y+.038*s,z,.11*s,.11*s,.11*s,BRASS)

func orchard_tree(x,z,kind):
 var h=rng.randf_range(4.39,5.04) if kind==1 else rng.randf_range(4.59,6.1)
 var center=Vector3(x,0,z)
 jar(x,1.,z,Plan.trunk_width(kind),2.1,"7c4a35")
 for k in 5:
  var a=k*2.4
  var tip=center+Vector3(cos(a)*1.12,h-.31+.35*sin(k*3.6),sin(a)*1.12)
  rod(center+Vector3.UP*1.33,tip,.205,"895536")
  if k==0:o(x,h+.71,z,3.42,2.75,3.25,"86b747" if kind!=2 else "5f9b57")
  var hue=["417e45","5d9c36","6baf4e","428752","83ab39"][k]
  if kind==2:hue=["377c58","548b58","5d9f52","68ac5e","4f8d48"][k]
  add("orb",tip,Vector3(2.83,2.3,2.77),hue)
  for j in 4:
   var v=tip+Vector3(cos(a+j*.7)*1.06,-.89+.29*cos(2.*j),sin(a+j*.7)*1.06)
   if kind==1:
    add("orb",v,Vector3.ONE*.265,"ff9831" if j%2 else "ffc243")
    add("orb",v+Vector3(.066,.16,0),Vector3(.22,.08,.14),"50822e",Vector3(0,0,.51))
   elif kind==0 and j%2==1:
    add("orb",v,Vector3(.62,.48,.7),"ff9882" if k%2 else "ffb596")
 for j in 6:
  var a=j*2.41
  o(x+.51*cos(a),.18,z+.51*sin(a),.72,.63,.72,"489146" if j%2 else "75af31")

func fence(x,z,n,side):
 var dir=Vector3(0,0,1) if side else Vector3(1,0,0)
 var a=Vector3(x,0,z)
 for i in n+1:
  var p=a+dir*i
  var main_post=i%2==0
  if main_post:
   add("box",p+Vector3.UP*.94,Vector3(.24,1.89,.24),"f3d49c")
   add("box",p+Vector3.UP*1.92,Vector3(.34,.12,.34),CLAY)
  if i==n:continue
  if z==21 and not side and x+i>=-9 and x+i< -5:continue
  for j in 4:
   var foot=p+dir*(j*.25+.125)
   add("box",foot+Vector3.UP*.79,Vector3(.085,1.6,.215) if side else Vector3(.215,1.6,.085),"b6754a" if j%2 else "c58658")
  for h in [.36,1.31]:
   add("box",p+dir*.5+Vector3.UP*h,Vector3(.145,.12,1.) if side else Vector3(1.,.12,.145),WOOD)
  if i%2==0:add("orb",p+Vector3.UP*.47,Vector3(1.,1.,2.45) if side else Vector3(2.45,1.,1.),"568548")

func grounds():
 # Keep this bed open in the middle so the existing sunken culvert remains visible.
 for r in [Rect2(-20,-29,40,23.9),Rect2(-20,4.,40,17.),Rect2(-20,-5.1,15.51,9.1),Rect2(4.5,-5.1,15.5,9.1)]:
  var p=r.get_center()
  var bed=b(p.x,-.0602,p.y,r.size.x,.12,r.size.y,"87b950",Vector3.ZERO,self)
  var soil=ShaderMaterial.new()
  soil.shader=preload("res://garden_soil.gdshader")
  soil.set_shader_parameter("base_color",Color("87b950"))
  bed.material_override=soil
 b(0,-.38,-4,246,.15,220,"759e58")
 for j in 79:
  var t=TAU*j/79.
  var x=38*cos(t)
  var z=-4.+44*sin(t)
  var y=4.8+sin(t*16.)*2.3
  o(x,y-2.,z,13.,12.,12.,"50855e" if j%3 else "6a9b61")
  o(x,y+3.,z,8.,8.,8.,"669a56")
 for s in [-1,1]:
  fence(-20,-4+25*s,40,false)
  fence(20*s,-29,50,true)
 for s in [-1.,1.]:
  b(-7+s*2,.99,Plan.GATE_Z,.44,2.1,.44,CREAM)
  b(-7+s*2,2.11,20.82,.56,.16,.56,DARK)
  jar(-7+s*2,2.39,20.82,.31,.49,"ffc254")
  b(-7+s,1.,Plan.GATE_Z+.06,1.98,2.,.2,TEAL)
  for j in 8:b(-7+s*(.15+j*.24),1.,20.76,.045,1.82,.04,"479d7e")
  for h in [.22,1.8]:b(-7+s,h,20.7,1.91,.096,.12,DARK)
  o(-7+s*.25,1.,20.61,.19,.19,.19,BRASS)
 # Broad paved drive and a front court, stepping stones to the orchard and pavilion.
 area="paving"
 for j in 32:
  for i in range(-6,6):
   var center=Plan.DRIVE+Vector2(i+.5,j)*Plan.TILE
   if not Plan.paved(center):continue
   b(center.x,-.008,center.y,.795,.016,.817,["deab78","e5b781","cb9067","d7a476"][rng.randi_range(0,3)])
 area="garden"
 for side in [-1.,1.]:
  for j in 2:
   var z=-.17 if j==0 else 13.1
   var x=-7.+side*(4.84 if j==0 else 1.6)
   b(x,-.0028,z,.096,.006,11.52 if j==0 else 15.73,WOOD)
 area="paving"
 for k in 18:
  b(-7.,-.009,-18.25-k*.57,1.84,.017,.54,"d8b781" if k%2 else "cfa77b")
 for k in 26:
  var t=k/25.
  var x=-3.3+14.5*t
  var z=5.+2.*sin(t*PI)
  o(x,-.006,z,1.22,.015,1.36,"e6c28e" if k%2 else "d7b67f")
 for k in 20:
  b(11.,-.006,5.-k*.56,1.64,.014,.5,"dbb88b" if k%2 else "e6c897")
 area="garden"
 for tr in Plan.trees:orchard_tree(tr[0],tr[1],tr[2])
 area="mulch"
 for patch in Plan.beds:
  add("bank",Vector3(patch[0].x,patch[2]*.5,patch[0].y),Vector3(patch[1].x,patch[2],patch[1].y),patch[3])
 area="garden"
 for i in 40:
  for side in [-1.,1.]:
   var shrub=Plan.border_shrub(side,i)
   var z=shrub.y
   var x=shrub.x
   if side>0 and i<=18:continue
   o(x,.23,z,.83,.71,.82,"468e52" if i%3 else "6f9f3f")
   bloom(x,.58,z,1.36,["ffc23d","fff2cc","ed6546","ff9e83"][i%4])
 for i in 48:
  var x=rng.randf_range(-16,16)
  var z=rng.randf_range(7.7,19.8)
  if absf(x+7)<3 or absf(x-11)<1.5:continue
  for k in 4:bloom(x+.31*sin(k*4.),.05,z+.3*cos(k*4.),.71,"fff7b9" if k%2 else "ffb245")
 for pair in [[-17.,9.],[15.8,-17.],[11.6,-17.]]:
  var x=pair[0]
  var z=pair[1]
  b(x,.15,z,2.34,.31,6.,WOOD)
  b(x,.318,z,2.21,.06,5.77,"774439")
  if x>0.:continue
  for i in 3:
   for j in 8:
    var a=x-.67+i*.67
    var d=z-2.49+j*.72
    o(a,.48,d,.68,.52,.69,"488d40" if (i+j)%2 else "7cae36")
    o(a,.74,d,.24,.2,.21,"f56c37" if j%2 else BRASS)
 for i in 9:
  var a=i*2.4
  var v=Vector3(-5.9+.42*sin(a),.32+i*.024,-22.2+.28*cos(a))
  oranges.append(add("orb",v,Vector3.ONE*.235,"ff9626",Vector3.ZERO,self))
 b(-5.9,.15,-22.2,1.31,.31,.87,WOOD)
 for h in [.07,.31]:b(-5.9,h,-22.2,1.37,.065,.93,BRASS)
 bench(-13.6,4.5,3.5)
 gazebo()

func bench(x,z,w):
 for t in [-1.,1.]:
  b(x+t*w*.39,.26,z,.14,.52,.5,DARK)
 for i in 3:b(x,.5,z-.22+.22*i,w,.1,.192,WOOD)
 for h in [.74,.98]:b(x,h,z-.28,w,.19,.08,WOOD)
 for s in [-1.,1.]:b(x+s*w*.36,.71,z-.34,.088,.66,.09,DARK)
func gazebo():
 area="chòi"
 for i in 15:b(11,-.023,-10.78+i*.395,5.95,.046,.388,"c3824e" if i%2 else "b9774b")
 for x in [8.45,13.55]:
  for z in [-10.55,-5.45]:
   b(x,1.41,z,.27,2.82,.27,WOOD)
   for h in [.25,2.63]:b(x,h,z,.33,.21,.33,BRASS)
 for i in 14:
  var size=6.82-i*.474
  b(11,2.79+i*.132,-8.,size,.173,size,"245958" if i%2 else "307874")
 jar(11,4.71,-8,.23,.49,BRASS)
 bench(11.,-9.66,3.8)
 for x in [8.65,13.35]:b(x,.37,-8.,.6,.57,3.32,WOOD)
 table(11.,-8.25,1.86,1.05,.72,WOOD)
 o(11,.94,-8.25,.32,.39,.32,"a6d6cb")
 jar(11,1.14,-8.25,.23,.056,TEAL)
 for x in [10.48,11.48]:jar(x,.82,-8.25,.14,.17,WHITE)
 # Tea lantern and spout at sitting height.
 jar(11.685,.934,-8.55,.285,.43,"bb6d38")
 jar(11.685,.934,-8.55,.295,.432,"ffdf75",live[6])
 for y in [.725,1.158]:jar(11.685,y,-8.55,.336,.064,DARK)
 for side in [-1.,1.]:
  b(11.685+side*.13,.95,-8.433,.034,.438,.036,WOOD)
 rod(Vector3(10.92,.88,-8.26),Vector3(10.72,1.103,-8.26),.073,TEAL)
 for x in [9.,11.,13.]:
  rod(Vector3(x,2.9,-7.92),Vector3(x,2.38,-7.92),.04,DARK)
  o(x,2.31,-7.92,.5,.47,.5,"ba5230")
  o(x,2.31,-7.92,.54,.52,.54,"ffdf75",Vector3.ZERO,live[6])
  for y in [2.08,2.54]:jar(x,y,-7.92,.28,.096,DARK)

func shell():
 # Plaster and timber trim use the same segments as the walking plan.
 for r in Plan.walls:
  var q=r.get_center()
  b(q.x,1.67,q.y,r.size.x,3.34,r.size.y,CREAM)
  for y in [.105,3.14]:
   b(q.x,y,q.y,r.size.x+.035,.19,r.size.y+.035,WOOD if y<1 else DARK)
 for w in Plan.windows:window(w[0],w[1],w[2],w[3])
 for e in Plan.DOORS:
  var x=e[0]
  var z=e[1]
  var w=e[2]
  var side=e[3]==1
  var rot=Vector3(0,PI*.5 if side else 0.,0)
  b(x,2.96,z,w,.79,.17,CREAM,rot)
  b(x,2.58,z,w+.24,.19,.28,WOOD,rot)
  for signum in [-1.,1.]:
   b(x if side else x+signum*w*.5,1.28,z+signum*w*.5 if side else z,.15,2.56,.26,WOOD,rot)
   if not side:
    var dx=x+signum*(w*.5+.48)
    b(dx,1.23,z+.14,.85,2.45,.11,TEAL)
    for y in [.62,1.79]:b(dx,y,z+.21,.59,.85,.036,"398578")
 area="trellis"
 for column in Plan.TRELLIS:
  var depth=Plan.POST_Z
  var width=Plan.POST_WIDTH
  b(column,1.67,depth,width,3.34,width,"9b4f36")
  for height in [.22,2.94]:
   b(column,height,depth,.4,.36,.4,CREAM)
   b(column,height+.19,depth,Plan.POST_BASE,.044,Plan.POST_BASE,BRASS)
  b(column,3.15,depth,.58,.24,.57,WOOD)
  var joint=column if absf(column+7.)>5. else -7.+signf(column+7.)*3.1
  rod(Vector3(column,2.39,depth),Vector3(joint,3.,-3.5),.14,WOOD)
  b(joint,3.01,-4.63,.18,.14,2.51,DARK)
 area="house"
 for x in [-8.93,-5.07]:
  jar(x,2.53,-5.53,.345,.56,"ffdf75")
  for y in [2.225,2.835]:jar(x,y,-5.53,.413,.073,DARK)
  b(x,3.,-5.53,.04,.32,.04,DARK)
 for x in Plan.PORCH_POTS:flowerpot(x,0,-5.42,1.18,TEAL)
 b(-7.,3.35,-12.,16.57,.22,12.83,"fce5b6")
 for i in 12:b(-7.,3.205,-17.5+i,16.1,.095,.1,"b57e50")
 area="deck"
 for index in Plan.STEPS:
  var tread=Plan.DECK.grow(-index*Plan.TREAD)
  var center=tread.get_center()
  var top=(index+1)*Plan.RISE
  b(center.x,top-Plan.RISE*.5,center.y,tread.size.x,Plan.RISE,tread.size.y,["804128","bc7244","a95935","cb8651"][index])
 area="house"
 # Sloped overlapping tiles, gable insets, ridge cap and front portico.
 for s in [-1.,1.]:
  for j in 25:
   var d=.15+j*.29
   b(-7.,5.89-.341*d,-11.63+s*d,17.62,.16,.39,"c84e35" if j%3 else "e36a43",Vector3(s*.33,0,0))
  b(-7.,3.33,-11.63+7.22*s,17.8,.3,.24,DARK)
  for j in 23:
   b(-7.+s*8.04,3.49+j*.1,-11.63,.13,.12,14.-j*.58,"b6744a")
  for i in 10:
   var d=.15+i*.28
   b(-7.+s*d,4.5-.47*d,-5.02,.39,.18,2.96,"db603b" if i%2 else "c34d31",Vector3(0,0,-s*.44))
   b(-7.,3.31+i*.11,-3.77,5.44-i*.53,.125,.14,TEAL)
  rod(Vector3(-7.,4.69,-3.48),Vector3(-7+s*2.91,3.31,-3.48),.17,CREAM)
 b(-7,3.26,-3.71,5.9,.2,.27,DARK)
 o(-7.,3.82,-3.645,.72,.72,.07,BRASS)
 o(-7.,3.82,-3.59,.48,.48,.07,DARK)
 b(-7.,5.93,-11.63,17.88,.29,.31,"913827")
 b(-1.7,5.38,-10.8,.85,1.86,.7,WOOD)
 b(-1.7,6.37,-10.8,1.08,.16,1.,DARK)
 for j in 48:
  var z=-17.875+j*.25
  b(-7.,-.021,z,15.97,.042,.248,["c6875e","cb8e63","d09265","cd8d5d"][j%4])
  for i in 5:b(-14.+i*3.+(j%2)*1.24,.001,z,.012,.001,.247,"af7049")
 for j in 8:
  b(-7.,.002,-17.15+j*1.46,1.18,.004,1.36,"ad4b38")
  for s in [-1.,1.]:b(-7.+s*.51,.005,-17.15+j*1.46,.037,.003,1.34,BRASS)
 for z in [-7.24,-11.56,-16.38]:
  jar(-7.,3.,z,.04,.4,DARK)
  jar(-7.,2.81,z,.56,.28,BRASS)
  o(-7.,2.68,z,.4,.18,.4,"fffebb",Vector3.ZERO,self)
 for x in Plan.HALL_POTS:flowerpot(x,0,-11.62,.91)
 for z in [-9.15,-15.32]:
  b(-7.,.005,z,.43,.007,.43,CREAM,Vector3(0,.785,0))
  b(-7.,.009,z,.23,.009,.23,CLAY,Vector3(0,.785,0))
 # Room colours are visible through open archways.
 for x in [-11.8,-2.2]:
  b(x,1.62,-11.91,6.35,3.02,.03,"7eaaa0" if x< -8 else "f2d69f")
 for x in [-11.8,-2.2]:
  b(x,.49,-17.87,6.2,.9,.075,TEAL)
 b(-11.74,.004,-9.46,4.8,.008,3.82,"bd563b")
 b(-11.74,.009,-9.46,4.55,.006,3.56,"f2cc85")
 b(-11.74,.013,-9.46,4.39,.006,3.38,"347e80")
 for i in 14:
  for z in [-8.02,-10.93]:
   b(-13.7+.3*i,.018,z,.137,.005,.137,"f7d7a3",Vector3(0,.785,0))
 # Soft contact tones at the feet of furniture.
 for obj in Plan.solids:
  var r=obj[0]
  if minf(r.size.x,r.size.y)<.4:continue
  var p=r.get_center()
  if Plan.HOUSE.has_point(p):
   b(p.x,.021,p.y,r.size.x+.08,.004,r.size.y+.08,"85553f")

func window(x,z,w,side):
 var rot=Vector3(0,PI*.5 if side else 0.,0)
 b(x,.433,z,w,.866,.19,CREAM,rot)
 b(x,2.955,z,w,.79,.19,CREAM,rot)
 for y in [.87,2.58,2.19]:
  b(x,y,z,w+.16,.1,.34 if y==.87 else .18,TEAL,rot)
 for j in 5:
  var d=(j-2)*w*.25
  b(x if side else x+d,1.73,z+d if side else z,.071,1.72,.18,TEAL,rot)
 if side:return
 for s in [-1.,1.]:
  for j in 5:
   var dx=x+s*(w*.5-.07*j)
   b(dx,1.71,z+(-.16 if z>-10 else .16),.095,1.98,.135,"ffca85" if j%2 else "dd8a59")
   if z>-10:
    b(x+s*(w*.5+.34),1.72,z+.16,.54,1.69,.12,TEAL)
    for i in 9:b(x+s*(w*.5+.34),1.+i*.17,z+.239,.44,.086,.067,"438877")
 if z>-10:
  b(x,.76,z+.31,w,.32,.42,WOOD)
  for j in 13:
   var a=x-w*.46+j*w*.077
   o(a,.98,z+.34,.42,.37,.32,"508f41")
   bloom(a,1.11,z+.39,1.,["ff7055","ffd13d","ffffce"][j%3])

func table(x,z,w,d,h,tone):
 b(x,h-.06,z,w,.12,d,tone)
 for i in [-1.,1.]:
  for j in [-1.,1.]:b(x+i*(w*.5-.107),h*.47,z+j*(d*.5-.1),.088,h*.94,.088,DARK)

func cupboard(x,z,w,d,h):
 b(x,h*.5,z,w,h,d,WOOD)
 var n=ceili(w/.73)
 for i in n:
  var xx=x+w*((i+.5)/n-.5)
  b(xx,h*.5,z+d*.5,w/n-.04,h-.1,.04,"c18854")
  b(xx,h*.7,z+d*.5+.04,.23,.041,.045,BRASS)

func living():
 cupboard(-11.55,-11.5,3.1,.61,.56)
 b(-11.55,1.54,-11.71,2.84,1.57,.125,INK)
 b(-11.55,1.54,-11.633,2.71,1.425,.045,"284656")
 b(-11.55,1.54,-11.6,2.71,1.425,.018,"71dae1",Vector3.ZERO,live[0])
 sun_disk=o(-10.8,1.77,-11.57,.5,.5,.04,"ffdf75",Vector3.ZERO,live[0])
 for j in 3:
  for s in [-1.,1.]:
   screen_birds.append(b(-11.88+s*.06,1.86,-11.49,.139,.026,.031,DARK,Vector3(0.,0.,s*.45),live[0]))
 for j in 8:
  var x=-12.71+.33*j
  var h=.37+.24*sin(j*1.9)
  o(x,1.17,-11.54,.82,h+.26,.035,"256955" if j%2 else "60aa67",Vector3.ZERO,live[0])
 for x in Plan.TV_POTS:flowerpot(x,0.,-11.47,1.53,WHITE)
 for side in [true,false]:
  var x=-14.15 if side else -10.9
  var z=-9.1 if side else -6.75
  var rot=Vector3(0,PI*.5 if side else 0,0)
  b(x,.27,z,3.25,.49,.98,"226f6c",rot)
  b(x-.41 if side else x,.699,z if side else z+.41,3.19,.65,.27,"348986",rot)
  for i in [-1.,0.,1.]:
   var a=x if side else x+.97*i
   var d=z+.97*i if side else z
   b(a,.55,d,.93,.21,.85,"55a596",rot)
   if i!=0.:o(a,.86,d,.61,.61,.39,BRASS if i>0 else "ff9861",rot)
 table(-11.72,-9.5,1.85,.86,.48,"e2a668")
 for i in 3:b(-12.14,.52+i*.055,-9.5,.48,.055,.32,[TEAL,CLAY,CREAM][i],Vector3(0,.22*i,0))
 flowerpot(-11.24,.49,-9.5,.51,WHITE)

func kitchen():
 cupboard(-2.13,-11.5,5.83,.82,.9)
 b(-2.13,.93,-11.5,5.96,.09,.91,CREAM)
 b(.45,.47,-10,.82,.92,2.82,WOOD)
 b(.45,.93,-10,.91,.09,2.86,CREAM)
 for i in 12:
  for j in 3:b(-3.86+.39*i,1.076+.21*j,-11.865,.377,.204,.026,"74a8a0" if (i+j)%2 else "9bcbc1")
 for i in 5:
  var xx=-3.76+.93*i
  b(xx,2.235,-11.669,.912,.99,.5,TEAL)
  b(xx,2.235,-11.41,.76,.84,.04,"478d80")
  b(xx,1.916,-11.376,.23,.038,.03,BRASS)
 b(-4.55,1.09,-11.32,1.02,2.15,1.,WHITE)
 for h in [.751,1.83]:
  b(-4.55,h,-10.8,1.,1.39 if h<1 else .698,.052,"bcded6")
  b(-4.18,h,-10.73,.063,.47,.046,DARK)
 for i in 3:b(-4.76+i*.166,1.93-i*.087,-10.76,.124,.153,.027,[BRASS,CLAY,TEAL][i],Vector3(0,0,.22*i))
 b(-2.64,.993,-11.47,1.53,.049,.7,INK)
 for x in [-3.04,-2.26]:
  jar(x,1.04,-11.47,.44,.051,"838585")
  jar(x,1.076,-11.47,.34,.019,INK)
 o(-2.26,1.27,-11.47,.5,.43,.49,CLAY)
 jar(-2.26,1.47,-11.47,.246,.07,DARK)
 b(-2.26,1.61,-11.47,.43,.051,.057,INK)
 for s in [-1.,1.]:b(-2.26+.21*s,1.49,-11.47,.044,.26,.06,INK)
 rod(Vector3(-2.12,1.26,-11.47),Vector3(-1.86,1.51,-11.47),.098,CLAY)
 for i in 5:steam.append(o(-1.86,1.67,-11.47,.04,.064,.049,WHITE,Vector3.ZERO,live[1]))
 jar(-2.26,1.084,-11.47,.47,.034,"ffdf75",live[1])
 for i in 4:
  jar(-1.49+i*.18,1.09,-11.67,.148,.24,["afbd6a",WHITE,BRASS,CLAY][i])
  jar(-1.49+i*.18,1.228,-11.67,.158,.04,DARK)
 b(.42,.99,-9.43,.62,.021,1.03,"6d858c")
 b(.42,1.007,-9.43,.51,.021,.89,INK)
 jar(.69,1.22,-9.43,.064,.46,WHITE)
 b(.56,1.45,-9.43,.31,.06,.064,WHITE)
 table(-2.15,-7.6,2.52,1.06,.78,"e0aa6e")
 for i in [-1,1]:
  for j in [-1,1]:
   var x=-2.15+i*.72
   var z=-7.6+j*.727
   table(x,z,.51,.48,.464,TEAL)
   b(x,.754,z+j*.19,.49,.511,.082,TEAL)
   jar(x,.8,-7.6+j*.29,.355,.04,WHITE)
   jar(x+.24,.897,-7.6+j*.26,.115,.206,CREAM)
 o(-2.15,.87,-7.6,.63,.21,.43,TEAL)
 for i in 6:o(-2.15+.2*sin(2.4*i),1.-.04*sin(i),-7.6+.13*cos(2.4*i),.175,.17,.17,CLAY if i%2 else BRASS)

func bedroom():
 b(-11.45,.245,-16.14,2.35,.46,2.95,WOOD)
 b(-11.45,.55,-16.14,2.35,.35,2.95,WHITE)
 b(-11.45,.764,-17.61,2.58,1.41,.16,WOOD)
 b(-11.45,.708,-15.65,2.397,.227,2.11,"438888")
 b(-11.45,.825,-16.448,2.42,.113,.384,"9bd4ba")
 for s in [-1.,1.]:
  o(-11.45+s*.556,.86,-17.021,1.11,.4,.776,WHITE)
  var x=-11.45+s*1.72
  cupboard(x,-16.87,.76,.75,.7)
  jar(x,.924,-16.87,.074,.49,WOOD)
  jar(x,1.19,-16.87,.46,.38,"ffdf75",self)
 for i in 4:
  b(-14.36,1.29,-15.032+i*.764,.95,2.59,.751,"a25e3d")
  b(-13.86,1.32,-15.032+i*.764,.056,2.41,.66,"c28151")
  b(-13.8,1.21,-14.84+i*.764,.057,.37,.046,BRASS)
 b(-11.49,2.633,-17.72,1.63,.5,.364,WHITE)
 b(-11.49,2.473,-17.53,1.42,.096,.056,INK)
 b(-10.92,2.691,-17.49,.19,.093,.041,"83f4fa",Vector3.ZERO,live[2])
 var temp=Label3D.new()
 temp.text="25°"
 temp.font_size=42
 temp.pixel_size=.0036
 temp.modulate=Color("24576a")
 temp.position=Vector3(-11.36,2.69,-17.49)
 live[2].add_child(temp)
 for i in 6:
  breeze.append(b(-12.06+i*.227,2.29,-17.3,.029,.019,.33,"83f4fa",Vector3(.39,0.,0.),live[2]))
 b(-11.52,.011,-13.433,3.96,.016,1.42,"ba6344")
 for j in 7:b(-13.16+j*.54,.025,-13.41,.317,.01,.32,CREAM,Vector3(0,.7854,0))

func bath():
 for j in 5:
  for i in 12:b(-5.12+i*.508,.01,-14.258+.498*j,.497,.017,.487,"7aa8ab" if (i+j)%2 else "b9d7c9")
 for j in 6:
  for i in 12:b(-5.12+i*.512,.235+.426*j,-14.45,.503,.41,.047,"76b3ad" if j!=3 else "34847c")
 cupboard(-3.83,-14.04,1.75,.61,.87)
 o(-3.83,.931,-14.04,.977,.257,.59,WHITE)
 o(-3.83,1.042,-14.04,.71,.042,.421,"9acac9")
 jar(-3.83,1.135,-14.32,.057,.442,"58768a")
 b(-3.83,1.35,-14.24,.06,.048,.221,"58768a")
 o(-3.83,1.945,-14.38,1.12,1.16,.115,BRASS)
 o(-3.83,1.945,-14.33,1.033,1.058,.1,"c1e8ed")
 for i in 3:jar(-4.6+i*.142,1.,-14.06,.118,.28,[TEAL,BRASS,WHITE][i])
 b(-1.42,.68,-14.27,.61,.69,.275,WHITE)
 o(-1.42,.31,-13.91,.616,.59,.78,WHITE)
 o(-1.42,.57,-13.87,.634,.097,.758,"e7edee")
 b(.12,.205,-13.25,1.36,.38,2.14,WHITE)
 b(.12,.398,-13.25,1.19,.04,1.96,"9eced3")
 for s in [-1,1]:
  b(.12+s*.638,.421,-13.25,.105,.123,2.14,WHITE)
  b(.12,.421,-13.25+s*1.016,1.36,.123,.1,WHITE)
 for i in 6:
  for j in 7:
   b(.891,.219+j*.418,-14.298+i*.416,.038,.41,.408,"4e9999" if (j+i)%2 else "59a8a4")
 b(.733,1.27,-14.06,.31,.072,.58,WOOD)
 for i in 3:
  jar(.709,1.446,-14.25+i*.183,.116,.276,[TEAL,CLAY,WHITE][i])
  jar(.709,1.608,-14.25+i*.183,.074,.063,DARK)
 b(.805,1.485,-13.25,.078,1.695,.078,INK)
 b(.5,2.323,-13.25,.67,.074,.073,INK)
 jar(.195,2.3,-13.25,.43,.09,INK)
 for j in 18:
  var a=j*2.399
  drops.append(b(.195+.172*cos(a),1.35,-13.25+.17*sin(a),.016,.24,.018,"83f4fa",Vector3.ZERO,live[3]))
 for j in 2:
  b(-2.87+j*.65,1.55,-12.19,.49,.79,.066,TEAL if j==0 else "eb9164")
 b(-2.53,1.95,-12.18,1.49,.061,.096,BRASS)

func lab():
 table(-2.55,-17.38,4.6,.91,.86,"cb8551")
 b(-4.05,.96,-17.49,.45,.15,.25,DARK)
 b(-4.05,1.24,-17.49,.094,.71,.091,DARK)
 b(-4.05,1.61,-17.397,1.18,.82,.086,INK)
 b(-4.05,1.61,-17.349,1.09,.723,.025,"215065")
 for i in 13:b(-4.46+i*.068,1.42+.064*sin(i*.78),-17.324,.029,.12+.07*cos(i*.53),.028,"5bdfbd")
 b(-4.05,.887,-17.133,.71,.043,.219,"465468")
 table(-3.94,-16.41,.61,.61,.56,TEAL)
 b(-3.94,.96,-16.15,.616,.744,.089,TEAL)
 # Dissecting scope, focus knob and leaf slide.
 b(-2.61,.94,-17.27,.68,.135,.52,TEAL)
 rod(Vector3(-2.86,.96,-17.29),Vector3(-2.86,1.68,-17.29),.125,TEAL)
 rod(Vector3(-2.86,1.68,-17.29),Vector3(-2.55,1.62,-17.29),.14,TEAL)
 b(-2.55,1.737,-17.29,.213,.6,.21,CREAM,Vector3(0,0,-.32))
 b(-2.458,2.035,-17.29,.14,.217,.17,INK,Vector3(0,0,-.32))
 jar(-2.65,1.399,-17.29,.128,.173,INK)
 b(-2.595,1.2,-17.29,.52,.084,.4,DARK)
 o(-2.914,1.361,-17.18,.245,.245,.118,BRASS)
 o(-2.562,1.28,-17.29,.258,.065,.133,"73b858")
 b(-2.58,1.253,-17.29,.393,.022,.175,"83f4fa",Vector3.ZERO,live[4])
 b(-1.22,1.721,-17.64,1.63,1.12,.06,DARK)
 b(-1.22,1.721,-17.58,1.5,1.,.07,"294953")
 o(-1.22,1.72,-17.53,.69,.938,.026,"7bb443",Vector3(0.,0.,-.39),live[4])
 for s in [-1,1]:
  for j in 4:
   rod(Vector3(-1.21,1.43+.137*j,-17.49),Vector3(-1.21+s*.28,1.59+.137*j,-17.49),.018,CREAM,live[4])
 b(-1.21,1.73,-17.47,.025,.81,.019,"ffdf75",Vector3.ZERO,live[4])
 for j in 4:
  var x=-1.84+j*.326
  o(x,1.018,-17.18,.235,.27,.23,["e75952","51cbad","e6b943","b192d9"][j])
  jar(x,1.21,-17.18,.075,.221,WHITE)
  jar(x,1.33,-17.18,.086,.062,WOOD)
 b(.726,1.27,-16.15,.14,2.54,2.73,WOOD)
 for i in 5:
  b(.421,.08+i*.583,-16.15,.78,.069,2.74,DARK)
  if i==4:continue
  for j in 15:
   var h=.35+.122*sin(j*2.+i)
   b(.38,.126+i*.583+h*.5,-17.38+j*.17,.526,h,.151,[CLAY,BRASS,TEAL,"597a92",CREAM][(i+j)%5])

func animate(items,time):
 for i in live.size():live[i].visible=items.has(Plan.FLAGS[i])
 for ob in oranges:ob.visible=not live[5].visible
 if live[0].visible:
  sun_disk.position.y=1.789+.137*sin(time*.99)
  for i in screen_birds.size():
   var bird=floori(i*.5)
   var signum=-1 if i%2==0 else 1
   screen_birds[i].position.x=-11.69+.72*sin(time*.44)+bird*.24+signum*.061
   screen_birds[i].position.y=1.82+.19*sin(time*1.3+.71*bird)
   screen_birds[i].rotation.z=signum*.63*sin(time*5.+bird*.3)
 if live[1].visible:
  for i in steam.size():
   var t=fposmod(time*.84+i*.2,1.)
   steam[i].position=Vector3(-1.85+.105*sin(t*5.),1.52+t*.78,-11.47)
 if live[2].visible:
  for i in breeze.size():
   var t=fposmod(time*.91+i*.2,1.)
   breeze[i].position.y=2.427-t*.316
   breeze[i].position.z=-17.34+t*.838
 if live[3].visible:
  for i in drops.size():drops[i].position.y=2.15-fposmod(3.03*time+i*.615,1.58)
