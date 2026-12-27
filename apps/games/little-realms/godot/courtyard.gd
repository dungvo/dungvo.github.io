extends "res://grove.gd"

const HOME=Vector3(1,0,-3)
const GATE=Vector3(0,0,-32)
const FAR=Vector3(0,0,-152)
const TREE=Vector3(1,0,-180)
const SHADE=[GATE,Vector3(-21,0,-35),Vector3(-22,0,-59),Vector3(-28,0,-82),Vector3(-21,0,-110),Vector3(-26,0,-132),Vector3(-20,0,-149),FAR]
const OPEN=[GATE,Vector3(1,0,-62),Vector3(-1,0,-92),Vector3(1,0,-122),FAR]
const GOLD=[Vector3(-8,0,-18),Vector3(-15,0,-86),Vector3(8,0,-165)]
const BANDS=24.
var wind_mat=ShaderMaterial.new()
var grass_mesh
var chunks={}
var last_band=-100
var flags=[]
var seeds=[]
var dust=[]
var bag=Node3D.new()
var shade
var recipient=preload("res://explorer.gd").new()
var sender=preload("res://explorer.gd").new()
var ring
var trail=[]

static func sheltered(p):
 if p.x<=-15. or p.z>=-37. or p.z<=-147.:return true
 for site in OPEN:
  if p.distance_squared_to(site)<26.:return true
 return false

static func road(d):
 return 2.8*sin(.12*d)+1.1*sin(.37*d)

func rod(a,b,r,c,base=null):
 var delta=b-a
 return add_form("box",(a+b)*.5,Vector3(r,delta.length(),r),c,Basis(Quaternion(Vector3.UP,delta.normalized())).get_euler(),base)

func flower(p,h,c,s):
 var top=p+Vector3.UP*h
 rod(p,top,.12*s,"528134")
 for j in 9:
  var a=TAU*j/9.
  add_form("seed",top+Vector3(cos(a)*.91,.12,sin(a)*.91)*s,Vector3(1.72,.16,.59)*s,c,Vector3(0,-a,.17))
 oval(top+Vector3.UP*.12*s,Vector3(1.42,.38,1.42)*s,"fdaa2b")
 for side in [-1,1]:
  oval(p+Vector3(.66*s*side,h*.38,0),Vector3(2.*s,.105*s,.6*s),"89af39",.48*side)

func cap(p,h,c):
 oval(p+Vector3.UP*h*.45,Vector3(.38,.5,.38)*h,"ebc995")
 var top=p+Vector3.UP*h
 oval(top,Vector3(1.65,.21,1.65)*h,c)
 oval(top-Vector3.UP*.12*h,Vector3(1.49,.086,1.49)*h,"ffcc94")
 for i in 10:
  var a=i*2.4
  oval(top+Vector3(cos(a)*.54,.164,sin(a)*.54)*h,Vector3(.15,.032,.16)*h,"ffefbd")

func post(p,c):
 var tip=p+Vector3.UP*3.75
 rod(p,tip,.13,"775034")
 oval(tip+Vector3.UP*.07,Vector3(.28,.14,.28),"ffcd4f")
 var pivot=Node3D.new()
 add_child(pivot)
 pivot.position=tip-Vector3.UP*.41
 add_form("box",Vector3(.87,0,0),Vector3(1.74,.68,.06),c,Vector3.ZERO,pivot)
 add_form("box",Vector3(.51,0,.0),Vector3(.32,.32,.09),"fffbd8",Vector3(0,0,.785),pivot)
 flags.append(pivot)

func stops():
 for i in range(1,4):
  var p=OPEN[i]
  cap(p+Vector3(3.6,0,0),3.68,"cd4427")
  post(p+Vector3(-2.,0,-1.),"dd532c")
  add_form("ring",p+Vector3.UP*.035,Vector3.ONE*4.88,"ffdb8b")
  for j in 10:
   var q=p+Vector3(cos(j*2.4)*3.9,.03,sin(j*2.4)*3.9)
   oval(q,Vector3(.35,.09,.23),"fbd878")
 for i in range(1,7):
  var p=SHADE[i]
  var side=-1 if i%2 else 1
  cap(p+Vector3(4*side,0,0),3.5,"1e8972")
  post(p+Vector3(2.3*side,0,-1),"177e79")
  for j in 4:
   oval(p+Vector3(1.7*side,.3,j*.56),Vector3(.32,.4,.32),"93ffdc")
 for p in [GATE,FAR]:
  post(p+Vector3(-3.2,0,0),"14785e")
  post(p+Vector3(2.6,0,0),"d73c26")

func houses():
 var stump=TREE+Vector3(0,0,-10.)
 for i in 21:
  var a=TAU*i/21.
  var p=stump+Vector3(6*cos(a),0,6*sin(a))
  oval(p,Vector3(4.,39.,4.),["74402c","844f34","61331f"][i%3])
 for side in [-1,1]:
  for i in 4:
   var p=stump+Vector3(side*(6+i*3),0,6.+i*2)
   oval(p,Vector3(5,3.4,7),"653926",side*.18)
   oval(p+Vector3.UP*3.06,Vector3(4.7,.72,6.),"659334")
 for i in 12:
  oval(stump+Vector3(10*cos(i*2.4),19+i%4,10*sin(i*2.4)),Vector3(18,5,18),"538236")
 var door=stump+Vector3(0,0,8.48)
 oval(door,Vector3(4.3,4.,.85),"412920")
 oval(door+Vector3.BACK*.25,Vector3(3.68,3.77,.85),"ad6641")
 oval(door+Vector3(1.04,.79,.72),Vector3(.32,.16,.23),"ffcd4f")
 for i in range(-2,3):
  var x=i*.57
  var h=sqrt(3.26-x*x)
  rod(door+Vector3(x,0,.707),door+Vector3(x,h,.707),.033,"633723")
 for side in [-1,1]:
  var w=door+Vector3(side*3.6,4.4,-.66)
  oval(w,Vector3(2.1,1.,.69),"ffeda4")
  for v in [Vector3.RIGHT,Vector3.UP]:
   rod(w+Vector3.BACK*.37-v,w+Vector3.BACK*.37+v,.13,"653926")
 for i in 6:
  cap(HOME+Vector3(-8.-i*.7,0,i*1.7),3.+i*.76,"c54929")
 for p in [HOME,TREE]:
  post(p+Vector3(2.6,0,.4),"d73c26")
  var box_p=p+Vector3(2.7,1.,1.25)
  rod(box_p-Vector3.UP,box_p,.21,"7c4d32")
  add_form("box",box_p,Vector3(.94,.83,.78),"b23520")
  add_form("box",box_p+Vector3(0,.15,.4),Vector3(.58,.11,.06),"502819")
 for k in 2:
  var friend=[sender,recipient][k]
  friend.position=(HOME if k==0 else TREE)+Vector3(-1.3,0,-.15)
  oval(Vector3(0,2.,0),Vector3(1.12,.14,1.),"d53a27" if k==0 else "1e8a72",0.,friend)
  oval(Vector3(0,2.07,0),Vector3(.69,.26,.72),"e95630" if k==0 else "54bc87",0.,friend)

func setup(bank):
 rng.seed=1021
 grass_mesh=bank.grassFan
 wind_mat.shader=preload("res://breeze.gdshader")
 var soil=ShaderMaterial.new()
 soil.shader=preload("res://paving.gdshader")
 var floor_mesh=MeshInstance3D.new()
 floor_mesh.mesh=PlaneMesh.new()
 floor_mesh.mesh.size=Vector2(430.,570.)
 floor_mesh.position.z=-92
 floor_mesh.material_override=soil
 add_child(floor_mesh)
 for friend in [sender,recipient]:
  add_child(friend)
  friend.assemble(bank)
 houses()
 stops()
 for i in 23:
  var d=i*8.+3.
  for side in [-1,1]:
   var x=side*(rng.randf_range(6.,11.) if d<30 or d>154 else rng.randf_range(35.,42.))
   var p=Vector3(x,0,-d)
   flower(p,rng.randf_range(3.7,9.),["fff3c6","ffa17a","ffe780"][i%3],rng.randf_range(.8,1.84))
  if d>33. and d<151.:
   var p=Vector3(-34.,0,-d)
   oval(p,Vector3(3.4,15.,3.6),"70432e")
   for j in 5:
    oval(p+Vector3(j*3.,10.+sin(j*2.4),0),Vector3(11.,2.4,12.),["40784b","579142","7b9b3d"][j%3])
   flower(Vector3(-17.,0,-d),4.2,"fff2cd",1.)
 for i in 170:
  var p=Vector3(rng.randf_range(-38.,36.),0,rng.randf_range(-187.,10.))
  oval(p,Vector3(.51,.058,.29)*rng.randf_range(.36,1.27),"c59d67")
 # The parent batches small groups across the entire garden. Cull per section
 # so a nearby pole or mushroom stalk cannot disappear while its cap is visible.
 for g in groups.values():
  var sections={}
  for pose in g[2]:
   var key=floori(-pose.origin.z/32.)
   if not sections.has(key):sections[key]=[]
   sections[key].append(pose)
  for section in sections.values():batch(g[0],g[1],section)
 groups.clear()
 add_child(bag)
 add_form("box",Vector3.ZERO,Vector3(.62,.43,.08),"fff3c8",Vector3.ZERO,bag)
 for s in [-1,1]:rod(Vector3(.3*s,.2,.049),Vector3(0,-.026,.049),.027,"ab582f",bag)
 oval(Vector3(0,-.025,.06),Vector3(.12,.061,.04),"dd4525",0.,bag)
 ring=add_form("ring",Vector3.ZERO,Vector3.ONE*1.2,"ffcd4f",Vector3.ZERO,self)
 shade=oval(Vector3.ZERO,Vector3(.96,.007,.57),"5e412a",0.,self)
 for p in GOLD:
  var seed=Node3D.new()
  add_child(seed)
  seed.position=p
  oval(Vector3.ZERO,Vector3(.62,.51,.62),"ffcd4f",0.,seed)
  add_form("ring",Vector3.ZERO,Vector3.ONE*.76,"ffeda4",Vector3(PI*.5,0,0),seed)
  seeds.append(seed)
 for i in 10:
  trail.append(oval(Vector3.ZERO,Vector3(.19,.068,.19),"ffeda4",0.,self))
 for i in 19:
  dust.append(oval(Vector3.ZERO,Vector3(.082,.042,.065),"ffeda4",0.,self))

# The moving window owns only nearby clumps. A given band always has the same layout.
func stream(z):
 var band=floori(-z/BANDS)
 if last_band==band:return
 last_band=band
 for key in chunks.keys():
  if absi(key-band)>2:
   chunks[key].queue_free()
   chunks.erase(key)
 for key in range(band-2,band+3):
  if chunks.has(key):continue
  rng.seed=2010+key
  var poses=[]
  for i in 305:
   var d=(key+rng.randf())*BANDS
   var x=rng.randf_range(-48.,44.)
   var tall=rng.randf_range(3.,12.)
   if d>30. and d<154.:
    if x>-15. and x<33.:continue
    if x>-35. and x<=-15.:tall*=.09
   elif d>-7. and d<188.:
    if absf(x-road(d))<6.6 or absf(x)<6.4:tall*=.058
   poses.append(Transform3D(Basis(Vector3.UP,i*2.4)*tall,Vector3(x,0,-d)))
  var mm=MultiMesh.new()
  mm.transform_format=MultiMesh.TRANSFORM_3D
  mm.mesh=grass_mesh
  mm.instance_count=poses.size()
  for i in poses.size():mm.set_instance_transform(i,poses[i])
  var patch=MultiMeshInstance3D.new()
  patch.multimesh=mm
  patch.material_override=wind_mat
  patch.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
  add_child(patch)
  chunks[key]=patch

func present(t,player,stage,goal,wind,mask):
 var pos=player.position
 stream(pos.z)
 wind_mat.set_shader_parameter("push",wind)
 wind_mat.set_shader_parameter("phase",t)
 for f in flags:
  f.visible=pos.distance_squared_to(f.position)<2025.
  if not f.visible:continue
  f.rotation.z=-.98+.95*absf(wind)+.12*sin(t*4.+f.position.z)
  f.rotation.y=.23*sin(6.*t+f.position.z)
 for friend in [sender,recipient]:
  friend.rotation.y=atan2(friend.position.x-pos.x,friend.position.z-pos.z)
  friend.visible=pos.distance_squared_to(friend.position)<2200.
 bag.visible=stage in [1,2,3,4]
 bag.transform=player.transform*Transform3D(Basis.IDENTITY,Vector3(0,1.21,.37))
 shade.position=pos+Vector3.UP*.018
 ring.position=goal+Vector3.UP*.055
 ring.visible=stage<5
 for i in seeds.size():
  seeds[i].visible=(mask & (1<<i))==0
  seeds[i].position.y=1.4+.24*sin(t*2.+i)
  seeds[i].rotation.y=t*1.75
 for i in dust.size():
  var u=fposmod(i*.618+t*.072+wind*.02,1.)
  dust[i].position=pos+Vector3(u*32.-16.,2.55+1.83*sin(t+i),12.*sin(i*7.3))
  dust[i].scale.x=.095+absf(wind)*.63
 for i in trail.size():
  var d=i*1.52+fposmod(t*1.45,1.52)
  trail[i].visible=d<pos.distance_to(goal)-1.
  trail[i].position=pos+pos.direction_to(goal)*d+Vector3.UP*.099
