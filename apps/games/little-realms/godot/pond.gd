extends "res://grove.gd"
const HOME=Vector3(-1.95,.013,0)
const OTHER=Vector3(1.95,.013,-.36)
const TURN=1.12
const STEM=Vector3(0,0,.87)
const DROP=Vector3(.39,0,.18)
const MAP=Vector3(-.14,0,-.63)
const OPEN=Vector3(-.37,0,-.13)
const BEND=Vector3(-.085,0,-.10)
var blade=Node3D.new()
var pin=Node3D.new()
var paper=Node3D.new()
var dew=Node3D.new()
var roof=Node3D.new()
var shape=PackedVector2Array()
var ring
var shade
var pollen=[]
var moth=Node3D.new()
var wings=[]
var bug=Node3D.new()
var ball_mat=StandardMaterial3D.new()

func local(p):
 return blade.transform.affine_inverse()*p
func world(p):
 return blade.transform*p
func move_leaf(t):
 blade.position=HOME.lerp(OTHER,t)+Vector3.FORWARD*sin(PI*t)*.65
 blade.rotation.y=t*TURN
func host(p):
 var q=local(p)
 if Geometry2D.is_point_in_polygon(Vector2(q.x,q.z),shape):return "leaf"
 var edge=Vector2(maxf(absf(p.x)-3.75,0.),maxf(absf(p.z+1.4)-.92,0.))
 if edge.length()<1.65+.107*sin(3.1*p.x+p.z)+.059*cos(4.6*p.z-1.3*p.x):return "water"
 return "soil"
func floor_at(p):
 return blade.position.y if host(p)=="leaf" else 0.
func under(p):
 var q=local(p)-MAP
 return absf(q.x)<.231 and absf(q.z)<.235

func line(a,b,r,c,parent=null):
 var dir=b-a
 return add_form("box",(a+b)*.5,Vector3(r,dir.length(),r),c,Basis(Quaternion(Vector3.UP,dir.normalized())).get_euler(),parent)

func blossom(center,hue,size,stem):
 if stem:line(center,Vector3(center.x,0,center.z),size*.09,"527224")
 for k in 2:
  for i in 9:
   var a=TAU*i/9.+k*.32
   var at=center+Vector3(cos(a)*(.49-k*.23),.055+k*.14,sin(a)*(.49-k*.23))*size
   add_form("seed",at,Vector3(1.-k*.29,.10,.39)*size,hue if not k else "ffe6b5",Vector3(0,-a,.32+k*.44))
 oval(center+Vector3.UP*.21*size,Vector3(.53,.23,.53)*size,"f6ac20")

func garden(bank):
 var plane=MeshInstance3D.new()
 plane.mesh=PlaneMesh.new()
 plane.mesh.size=Vector2(110,110)
 var soil=ShaderMaterial.new()
 soil.shader=preload("res://pond.gdshader")
 plane.material_override=soil
 add_child(plane)
 var grass=[]
 # Leave an unobstructed camera orbit around the playable shore.
 for i in 34:
  var a=TAU*i/34.
  var p=Vector3(cos(a)*21.,0,sin(a)*21.)
  oval(p,Vector3(13.,rng.randf_range(3.,7.),9.),["507957","36665b","739041"][i%3])
  p*=.76
  var h=rng.randf_range(3.,6.)
  line(p,p+Vector3.UP*h,.32,"805538")
  for j in 4:
   oval(p+Vector3(1.6*cos(j*1.59),h+.7*sin(i+j),1.4*sin(j*1.59)),Vector3(5.,1.85,4.),["5d8a40","8aae42","34774d","4e8b3f"][j])
 for i in 1000:
  var a=rng.randf_range(0,TAU)
  var d=rng.randf_range(1.,2.1)
  var p=Vector3(7.4*cos(a),0,6.3*sin(a))*d
  if p.length()<9.:continue
  grass.append(Transform3D(Basis(Vector3.UP,i)*rng.randf_range(.39,1.74),p))
 for i in 210:
  var q=Vector3(rng.randf_range(-5.7,5.7),0,rng.randf_range(1.26,5.9))
  if i%4==0:grass.append(Transform3D(Basis(Vector3.UP,i)*.17,q))
  else:oval(q,Vector3(.08,.013,.05)*rng.randf_range(.4,2.),["ecbf6d","bf773c","78624f"][i%3])
 var wind=ShaderMaterial.new()
 wind.shader=preload("res://grass.gdshader")
 batch(bank.grassFan,wind,grass)
 for i in 34:
  var p=Vector3(rng.randf_range(-6.6,6.6),0,5.24+rng.randf_range(-.48,1.15))
  var size=rng.randf_range(.21,.55)
  blossom(p+Vector3.UP*(.24+size),"ff9079" if i%3 else "ffda57",size,true)
 for i in 44:
  var p=Vector3(rng.randf_range(-6.,6.),0,-4.2-rng.randf_range(0.,1.9))
  var size=rng.randf_range(.36,1.36)
  oval(p,Vector3(1.4,.49,1.3)*size,["546353","78896b","9a9471"][i%3])
  if i%3==0:blossom(p+Vector3.UP*(.8+size),["eb6968","ffbd59","fff5dc"][i%9/3],.5*size,true)
 for i in 20:
  var p=Vector3(rng.randf_range(-5.2,5.2),0,-3.6+rng.randf_range(-.3,.55))
  if i<6:p=Vector3(-4.65 if i%2 else 4.65,0,-2.3+i*.59)
  var size=rng.randf_range(.37,1.12)
  oval(p,Vector3(1.45,.027,1.36)*size,"246c4c")
  if i%2:blossom(p+Vector3.UP*.07,"ff8592",size*.62,false)
 for i in 88:
  var a=TAU*i/88.
  var p=Vector3(3.75*signf(cos(a))+1.72*cos(a),0,-1.4+.92*signf(sin(a))+1.72*sin(a))
  if i%2:p.x=sin(i*7.)*3.87
  if absf(p.x)<3.2 and p.z>0.:continue
  var size=rng.randf_range(.11,.42)
  oval(p,Vector3(1.6,.39,1.1)*size,["527471","94886a","91a14c","a08e74"][i%4],.05)
 for i in 38:
  var p=Vector3((5.1+rng.randf_range(-.5,.6))*(1 if i%2 else -1),0,rng.randf_range(-4.,1.6))
  var h=rng.randf_range(.55,1.41)
  line(p,p+Vector3.UP*h,.019,"7b903e")
  oval(p+Vector3.UP*h,Vector3(.081,.22,.081),"aa5b32")
 for g in groups.values():batch(g[0],g[1],g[2])
 groups.clear()

func make_blade():
 # A wedge cut through the right edge. Mesh and contact use this same outline.
 for i in 73:
  var a=-.12+(TAU-.47)*i/72.
  var r=1.+.018*sin(a*7.)+.013*cos(a*13.)
  shape.append(Vector2(1.04*cos(a)*r,1.43*sin(a)*r))
 shape.append(Vector2(.63,-.41))
 shape.append(Vector2(.4,-.32))
 shape.append(Vector2(.075,-.303))
 shape.append(Vector2(.43,-.248))
 shape.append(Vector2(.61,-.275))
 var tool=SurfaceTool.new()
 tool.begin(Mesh.PRIMITIVE_TRIANGLES)
 for i in Geometry2D.triangulate_polygon(shape):
  tool.set_normal(Vector3.UP)
  tool.add_vertex(Vector3(shape[i].x,0,shape[i].y))
 var surface=MeshInstance3D.new()
 surface.mesh=tool.commit()
 var leaf_mat=ShaderMaterial.new()
 leaf_mat.shader=preload("res://blade.gdshader")
 surface.material_override=leaf_mat
 blade.add_child(surface)
 for i in 6:
  var a=shape[71+i]
  var b=shape[(72+i)%shape.size()]
  line(Vector3(a.x,.002,a.y),Vector3(b.x,.002,b.y),.007,"e7bb59",blade)
 ball_mat.albedo_color=Color("54dde6")
 ball_mat.roughness=.11
 ball_mat.metallic=.3
 for i in 38:
  var a=i*2.4
  var p=Vector3(.82*cos(a),0,1.14*sin(a))
  if p.z<0 and p.z>-.5 and p.x>0:continue
  if p.distance_to(STEM)<.27:continue
  if p.distance_to(MAP)<.35:continue
  var size=rng.randf_range(.012,.055)
  var ball=oval(p+Vector3.UP*size*.38,Vector3(1,.4,1)*size,"6ccdc5",0.,blade)
  ball.material_override=ball_mat
  oval(p+Vector3(-.22,.69,.06)*size,Vector3(.21,.077,.18)*size,"fffbd8",0.,blade)
 blade.add_child(pin)
 line(Vector3.ZERO,Vector3.UP*.16,.007,"683c1c",pin)
 pin.scale=Vector3.ONE*.65
 add_form("box",Vector3(.046,.132,0),Vector3(.092,.055,.007),"dc382c",Vector3.ZERO,pin)
 add_form("box",Vector3(.044,.132,.005),Vector3(.024,.024,.009),"ffeda4",Vector3(0,0,.785),pin)
 oval(Vector3.UP*.164,Vector3(.018,.009,.018),"ffcd4f",0.,pin)
 blade.add_child(dew)
 dew.position=DROP+Vector3(.056,0,-.03)
 oval(Vector3.UP*.034,Vector3(.082,.039,.082),"ffcd4f",0.,dew)
 oval(Vector3(-.016,.056,.019),Vector3(.021,.009,.012),"fffbd8",0.,dew)
 blade.add_child(paper)
 paper.position=MAP+Vector3(.027,0,-.079)
 paper.scale=Vector3.ONE*.72
 add_form("box",Vector3.UP*.028,Vector3(.089,.059,.006),"ffdf8f",Vector3(-.29,0,.06),paper)
 for side in [-1,1]:
  line(Vector3(-.016,.028-.012*side,.006),Vector3(.016,.028+.012*side,.006),.004,"bd402c",paper)
 for j in 3:
  var q=Vector3(-.039,.015+j*.01,.009)
  line(q,q+Vector3(.014,.006,0),.002,"774523",paper)
 for i in [-1,1]:
  oval(Vector3(i*.044,.029,.001),Vector3(.009,.033,.011),"bc833d",0.,paper)
 blade.add_child(bug)
 oval(Vector3(0,.015,0),Vector3(.074,.022,.085),"c12e1a",0.,bug)
 oval(Vector3(0,.012,.037),Vector3(.051,.017,.037),"231f28",0.,bug)
 for side in [-1,1]:
  for i in 3:
   oval(Vector3(.016*side,.033-abs(i-1)*.003,-.026+i*.019),Vector3(.009,.003,.01),"292128",0.,bug)
   line(Vector3(.016*side,.014,-.026+i*.024),Vector3(.044*side,.002,-.026+i*.024),.004,"251e2c",bug)
  oval(Vector3(.012*side,.018,.054),Vector3(.007,.004,.006),"fffbd8",0.,bug)
 blade.add_child(roof)
 roof.position=MAP
 for i in 13:
  var a=PI*i/12.
  add_form("seed",Vector3(.195*cos(a),.175*sin(a),0),Vector3(.095,.019,.417),"ff9684" if i%3 else "ffb185",Vector3(0,0,a+PI*.5),roof)
 for s in [-1,1]:
  for i in 4:
   var q=MAP+Vector3(s*.195,0,.15-i*.107)
   oval(q,Vector3(.054,.042,.057),"ee8066",0.,blade)

func setup(bank):
 rng.seed=217
 garden(bank)
 add_child(blade)
 move_leaf(0.)
 make_blade()
 add_child(moth)
 oval(Vector3.ZERO,Vector3(.026,.012,.028),"ffcd4f",0.,moth)
 for side in [-1,1]:
  wings.append(oval(Vector3(.018*side,.004,0),Vector3(.032,.006,.016),"fffbd8",0.,moth))
 ring=add_form("ring",Vector3.ZERO,Vector3.ONE,"ffcd4f",Vector3.ZERO,self)
 shade=oval(Vector3.ZERO,Vector3.ONE,"463e29",0.,self)
 for i in 21:pollen.append(oval(Vector3.ZERO,Vector3.ONE*.003,"fffbd8",0.,blade))

func present(t,player,step,mark,goal,k):
 bug.position=Vector3(-.29+.046*sin(t*.8),0,.23+.13*cos(t*.48))
 bug.rotation.y=.73*sin(t*.48)
 pin.visible=step>0
 pin.position=mark+Vector3(-.063,0,-.019)
 paper.visible=step<3
 dew.visible=step==1
 dew.position.y=.008+.007*sin(3*t)
 ring.visible=step<5
 ring.position=goal+Vector3.UP*.004
 ring.scale=Vector3.ONE*(.052+.19*k)*(.97+.035*sin(t*3.))
 shade.position=player.position+Vector3.UP*.002
 shade.scale=Vector3(.74,.001,.41)*k
 moth.visible=step<5
 moth.scale=Vector3.ONE*(1.+3.*k)
 moth.position=goal+Vector3(.071*cos(t*2.),.099+.18*k+.012*sin(t*4.),.069*sin(t*2.))
 for i in 2:wings[i].rotation.z=(1 if i else -1)*sin(t*19.)*.8
 for i in pollen.size():
  pollen[i].position=Vector3(.71*sin(i*4.+t*.25),.081+.062*sin(t+i),1.02*cos(i+t*.17))
