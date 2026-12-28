extends "res://grove.gd"
# Local coordinates inside the xylem. One unit is 0.25 mm.
const STOPS=[30.,63.,96.]
const U=.025
const R=7.4
const NAMES=["Bến Hổ Phách","Vòm Lục Bảo","Tim Mạch"]
var ship=Node3D.new()
var prop=Node3D.new()
var resin=ShaderMaterial.new()
var locks=[]
var plankton=[]
var beacons=[]
var buddies=[]
var flood=-6.

static func axis(d):
 return Vector3(3.3*sin(.082*d),1.12+1.85*sin(.129*d),-d)

static func speck(i):
 var distance=[11.,20.,41.,54.,73.,87.][i]
 return axis(distance)+Vector3((-1. if i%2 else 1.)*2.6,0.,0.)

func setup(_bank):
 rng.seed=92810
 scale=Vector3.ONE*U
 sleeve()
 for i in range(-1,4):
  var start=STOPS[i]+6. if i in [0,1,2] else (-4. if i<0 else 116.)
  var centre=axis(start)
  add_form("ring",centre,Vector3.ONE*6.97,"258889",Vector3(PI*.5,0,0))
  for t in [-.46,.46]:
   add_form("ring",centre+Vector3(0,0,t),Vector3.ONE*6.95,"fab65d",Vector3(PI*.5,0,0))
  if i<0 or i==3:continue
  var lock=Node3D.new()
  add_child(lock)
  lock.position=centre
  locks.append(lock)
  for j in 12:
   var a=TAU*j/12.
   var ray=Vector3(cos(a),sin(a),0)
   oval(ray*3.86,Vector3(6.3,.79,1.64),"d15a35" if j%2 else "9e3041",a,lock)
   oval(ray*3.25+Vector3(0,0,.73),Vector3(4.1,.22,.34),"ffb23c",a,lock)
  add_form("ring",Vector3(0,0,.96),Vector3.ONE*1.95,"ffcd4f",Vector3(PI*.5,0,0),lock)
  oval(Vector3.ZERO,Vector3(3.91,3.91,2.2),"a63632",0.,lock)
  oval(Vector3(0.,0.,1.03),Vector3(1.58,2.1,.33),"ffcb69",0.,lock)
  oval(Vector3(0.,0.,1.23),Vector3(.84,1.36,.25),"58233d",0.,lock)
 for d in range(1,113,3):
  var centre=axis(d)
  if d%4==1:add_form("ring",centre,Vector3.ONE*7.18,"248d8e",Vector3(PI*.5,0,0))
  for k in 5:
   var a=rng.randf_range(0,TAU)
   var p=centre+Vector3(cos(a),sin(a),0)*rng.randf_range(6.3,7.23)
   oval(p,Vector3(rng.randf_range(.91,1.77),.6,2.),"124955" if k%2 else "225365",a)
   oval(p-Vector3(cos(a),sin(a),0)*.61,Vector3(.21,.21,.6),"93ffdc" if k%2 else "ffeda4",a)
  if d%9==1:pod(centre,d)
 for i in 6:
  var mark=Node3D.new()
  add_child(mark)
  beacons.append(mark)
  mark.position=speck(i)
  add_form("ring",Vector3.ZERO,Vector3.ONE*1.03,"ffcd4f",Vector3(PI*.5,0,0),mark)
  for j in 3:oval(Vector3.ZERO,Vector3(.28,1.48,.28),"ffeda4",PI*j/3.,mark)
 for i in 33:
  var a=rng.randf_range(0.,TAU)
  var p=Vector3(cos(a),sin(a),0.)*rng.randf_range(2.65,5.6)
  var volume=.043+.104*pow(rng.randf(),2.)
  var mote=oval(Vector3.ZERO,Vector3(volume,volume,volume*2.),"ffeda4" if i%4==0 else "93ffdc",0.,self)
  plankton.append([mote,p])
 for g in groups.values():batch(g[0],g[1],g[2])
 groups.clear()
 skiff()
 for i in 2:
  var bug=Node3D.new()
  add_child(bug)
  buddies.append(bug)
  oval(Vector3.ZERO,Vector3(.52,.52,.82),"ffcd4f",0.,bug)
  for s in [-1.,1.]:
   oval(Vector3(.26*s,.16,.06),Vector3(.52,.089,.29),"93ffdc",s*.37,bug)
   oval(Vector3(.101*s,.04,.332),Vector3.ONE*.081,"132843",0.,bug)

func sleeve():
 var verts=PackedVector3Array()
 var uv=PackedVector2Array()
 var idx=PackedInt32Array()
 for i in 73:
  var d=-14.+2.*i
  for j in 33:
   var a=TAU*j/32.
   var r=R+.21*sin(a*6.+.45*d)+.12*cos(.62*d)
   verts.append(axis(d)+Vector3(cos(a),sin(a),0)*r)
   uv.append(Vector2(j/32.,d))
   if i>0 and j>0:
    var t=i*33+j
    idx.append_array(PackedInt32Array([t-34,t-33,t,t,t-1,t-34]))
 var arr=[]
 arr.resize(Mesh.ARRAY_MAX)
 arr[Mesh.ARRAY_VERTEX]=verts
 arr[Mesh.ARRAY_TEX_UV]=uv
 arr[Mesh.ARRAY_INDEX]=idx
 var tube=MeshInstance3D.new()
 tube.mesh=ArrayMesh.new()
 tube.mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arr)
 resin.shader=preload("res://resin.gdshader")
 tube.material_override=resin
 add_child(tube)

func pod(c,i):
 # Lantern homes, with a pair of portholes facing the waterway.
 var sign_x=1. if i%2 else -1.
 var p=c+Vector3(5.93*sign_x,-1.3+2.5*sin(i),0)
 oval(p,Vector3(2.8,3.8,3.3),"c96138")
 oval(p+Vector3.UP*1.21,Vector3(3.59,1.7,3.74),"1ba9a1")
 oval(p+Vector3.UP*2.04,Vector3.ONE*.56,"ffeda4")
 for s in [-1.,1.]:
  var eye=p+Vector3(-1.21*sign_x,.1,s*.62)
  oval(eye,Vector3.ONE*.71,"ffeda4")
  add_form("ring",eye,Vector3.ONE*.46,"583153",Vector3(0,0,PI*.5))
 add_form("ring",p+Vector3.DOWN*.73,Vector3.ONE*1.81,"ffba46")

func skiff():
 add_child(ship)
 oval(Vector3.ZERO,Vector3(1.68,1.04,3.87),"ff9237",0.,ship)
 oval(Vector3(0,.125,-.12),Vector3(1.57,1.04,3.63),"28425d",0.,ship)
 oval(Vector3(0,.434,-.06),Vector3(1.19,1.21,1.92),"4fd6d2",0.,ship)
 oval(Vector3(0,.745,.18),Vector3(.435,.344,1.07),"fbfff4",0.,ship)
 for s in [-1.,1.]:
  oval(Vector3(1.12*s,.04,.08),Vector3(2.31,.19,1.26),"ef6f2d",s*.21,ship)
  oval(Vector3(1.67*s,.204,.09),Vector3(.72,.18,1.16),"ffda75",s*.21,ship)
  oval(Vector3(.85*s,0.,.34),Vector3(.56,.62,2.1),"fff1af",0.,ship)
  oval(Vector3(.85*s,.02,1.17),Vector3(.47,.48,1.02),"1c465a",0.,ship)
  oval(Vector3(.85*s,.02,1.61),Vector3(.32,.32,.62),"93ffdc",0.,ship)
  oval(Vector3(.34*s,.54,1.36),Vector3(.41,1.23,.93),"fa7b2b",-s*.47,ship)
 ship.add_child(prop)
 prop.position.z=1.78
 for i in 3:oval(Vector3.ZERO,Vector3(.141,1.31,.094),"f7de84",i*PI/3.,prop)
 oval(Vector3(0,0,1.86),Vector3.ONE*.45,"ffcd4f",0.,ship)

func sail(t,dt,d,slip,banked,bits,n,fast):
 var target=117. if n==3 else (-7. if n==0 else STOPS[n-1]+7.)
 flood=target if dt==0. else move_toward(flood,target,dt*32.)
 resin.set_shader_parameter("moment",t)
 resin.set_shader_parameter("cleared",flood)
 for i in 3:
  locks[i].visible=i>=n
  locks[i].rotation.z=t*.14+.11*sin(t)
 for i in 6:
  beacons[i].visible=not (bits&(1<<i))
  beacons[i].rotation.z=t*1.46
 ship.position=axis(d)+Vector3(slip,.12*sin(2.62*t),0)
 ship.rotation=Vector3(.11*cos(.129*d),-.16*cos(.082*d),banked*.27+.033*sin(2.1*t))
 prop.rotation.z=t*(22. if fast else 5.)
 for i in buddies.size():
  var side=-1. if i else 1.
  buddies[i].position=axis(d+1.8+sin(t*1.45+i))+Vector3(side*3.+slip*.46,1.4+.47*sin(t*3.26+i),0)
 for i in plankton.size():
  var k=fposmod(11.7*i+t*(-5.4 if fast else -2.1),39.)+d-6.
  plankton[i][0].position=axis(k)+plankton[i][1]
