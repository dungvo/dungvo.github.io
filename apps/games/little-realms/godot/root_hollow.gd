extends "res://grove.gd"

# Edges of the moss-covered roots in world space, shared with collision.
const BLOCKS=[
 AABB(Vector3(-2.6,0,-9),Vector3(5.2,1.05,3.6)),
 AABB(Vector3(-2.45,0,-12.6),Vector3(4.9,3.25,3.6)),
 AABB(Vector3(-2.6,0,-16.2),Vector3(5.85,5.45,3.6)),
 AABB(Vector3(-5,0,-25),Vector3(10,31,8.8))]
const BAG=Vector3(.4,5.45,-14.55)
const PIER=Vector3(2.65,5.45,-14.2)
const LAND=Vector3(7,0,-4)
const FRIEND=Vector3(5,0,.8)
var parcel=Node3D.new()
var ferry=Node3D.new()
var post=preload("res://explorer.gd").new()
var target_ring
var shade
var dust=[]
var mat_leaves=["559f4f","95bc45","32765b"]
func rod(a,b,width,color,base=null):
 var d=b-a
 var rot=Basis(Quaternion(Vector3.UP,d.normalized())).get_euler()
 return add_form("box",(a+b)/2.,Vector3(width,d.length(),width),color,rot,base)

func build_tree():
 for k in BLOCKS.size():
  var block=BLOCKS[k]
  var p=block.get_center()
  var top=block.end.y
  add_form("box",p,block.size,"67402e" if k==3 else "945033")
  for i in 14:
   var size=block.size.x/14.
   var x=block.position.x+(i+.5)*size
   var off=rng.randf_range(.02,.12)
   add_form("box",Vector3(x,p.y,block.end.z),Vector3(size*.98,block.size.y,off*2.),["7b402a","884c30","995e38","693824"][i%4])
   if k==3:continue
   oval(Vector3(x,top-.05,block.end.z),Vector3(.59,.105,.41),mat_leaves[i%3])
  if k==3:break
  add_form("box",Vector3(p.x,top-.07,p.z),Vector3(block.size.x+.06,.16,block.size.z),"66933c")
  for side in [-1,1]:
   var edge=block.end.x if side==1 else block.position.x
   for j in 4:
    var pos=Vector3(edge+side*(.08+j*.26),0,p.z+.24*j)
    var h=top*(.89-j*.15)
    oval(pos,Vector3(1.24,h,3.7),["774126","884629","924f31","613622"][j],-.11*side)
    oval(pos+Vector3.UP*h*.96,Vector3(1.18,.16,2.76),"78a239",-.15*side)
   for j in 6:
    var leaf=Vector3(edge-side*.18,top-.35-j*.14,block.end.z+.15)
    oval(leaf,Vector3(.23,.16,.12),mat_leaves[j%3],side*(.45 if j%2 else -.48))
  for i in 52:
   var q=Vector3(rng.randf_range(block.position.x,block.end.x),top,rng.randf_range(block.position.z,block.end.z))
   oval(q,Vector3(.34,.017,.19),mat_leaves[i%3])
  for side in [-1,1]:
   var x=p.x+side*(block.size.x*.5-.25)
   for i in 5:
    var h=rng.randf_range(.16,.44)
    oval(Vector3(x,top+h*.55,p.z+i*.24),Vector3(.11,h*.65,.17),"b4da55",side*.38)
   rod(Vector3(x,top-.28,block.end.z+.15),Vector3(x-side*.38,top-.28,block.end.z+.15),.085,"ffcd4f")
 for side in [-1,1]:
  for i in 6:
   var q=Vector3(side*(5.8+i*1.5),0,-18+i*.65)
   oval(q,Vector3(5,4,7),"70402e",side*.3)
   oval(q+Vector3.UP*3.2,Vector3(4,1,6),"668934")
  for i in 9:
   var q=Vector3(side*(3.8+sin(i*2.5)*.88),3.8+i*.86,-16.2)
   oval(q,Vector3(2,.29,1.68),"e99c54")
   oval(q+Vector3.UP*.15,Vector3(1.82,.27,1.53),"b85035")
  for i in 6:
   var a=Vector3(side*(3.+i*1.6),14+sin(i*2.8),-15.)
   rod(a,a+Vector3.DOWN*(2.+i*.63),.056,"518746")
   for j in 6:
    oval(a+Vector3(.2*(-1 if j%2 else 1),-j*(2.+i*.63)/6.,0),Vector3(.57,.48,.23),mat_leaves[j%3],(-1 if j%2 else 1)*.66)
 # Round window over the upper landing.
 oval(Vector3(0,9,-16.05),Vector3(2.4,1.2,.37),"ffeda4")
 add_form("ring",Vector3(0,9,-15.8),Vector3.ONE*1.23,"482d25",Vector3(PI/2,0,0))
 for i in 4:
  var a=i*PI*.5
  rod(Vector3(0,9,-15.77),Vector3(1.2*cos(a),9+1.2*sin(a),-15.77),.117,"482d25")

func setup(bank):
 rng.seed=93
 var floor_mesh=MeshInstance3D.new()
 floor_mesh.mesh=PlaneMesh.new()
 floor_mesh.mesh.size=Vector2(130,130)
 var soil=ShaderMaterial.new()
 soil.shader=preload("res://hollow.gdshader")
 floor_mesh.material_override=soil
 add_child(floor_mesh)
 build_tree()
 for i in 24:
  var a=TAU*i/24.
  var leaf_pos=Vector3(13*cos(a),11.9+1.7*sin(a*5.),-5+14*sin(a))
  oval(leaf_pos,Vector3(9,2.1,7),["376e43","498541","7d9e37"][i%3],.3*sin(a))
 var grass=[]
 var bloom=[]
 for i in 790:
  var p=Vector3(rng.randf_range(-23,23),0,rng.randf_range(-22,17))
  if absf(p.x)<12.6 and p.z<12.2 and p.z> -17:continue
  var h=rng.randf_range(2.,7.)
  if i%7==0:bloom.append(Transform3D(Basis(Vector3.UP,i)*.75,p))
  else:grass.append(Transform3D(Basis(Vector3.UP,i)*h,p))
 for i in 550:
  var p=Vector3(rng.randf_range(-11,11),0,rng.randf_range(-15,9))
  if absf(p.x)<2.9 and p.z< -5:continue
  if i%4==0:
   oval(p,Vector3(.23,.014,.15),"d4ae72")
  elif absf(p.x)>2.1:
   grass.append(Transform3D(Basis(Vector3.UP,i)*rng.randf_range(.2,.72),p))
 for i in 17:
  var p=Vector3((-1 if i%2 else 1)*rng.randf_range(10.,13.),0,-17.+i*1.62)
  var h=rng.randf_range(3.,8.)
  rod(p,p+Vector3.UP*h,.15,"45642a")
  p.y=h
  for j in 9:
   var a=TAU*j/9.
   add_form("seed",p+Vector3(cos(a),.14,sin(a))*.94,Vector3(1.8,.15,.48),"fff5cf" if i%3 else "ff9685",Vector3(0,-a,.26))
  oval(p,Vector3(1.5,.39,1.5),"ffb31f")
 var wind=ShaderMaterial.new()
 wind.shader=preload("res://grass.gdshader")
 batch(bank.grassFan,wind,grass)
 batch(bank.meadowBloom,null,bloom)
 rod(FRIEND+Vector3.RIGHT*1.2,FRIEND+Vector3(1.2,3.5,0),.13,"66422d")
 add_form("box",FRIEND+Vector3(1.8,3.1,0),Vector3(1.2,.7,.1),"bc392e")
 for g in groups.values():batch(g[0],g[1],g[2])
 groups.clear()
 add_child(post)
 post.assemble(bank)
 post.position=FRIEND
 oval(Vector3(0,2,0),Vector3(1,.14,1),"b5342e",0.,post)
 oval(Vector3(0,2.09,0),Vector3(.72,.24,.72),"ec593c",0.,post)
 add_child(parcel)
 add_form("box",Vector3.ZERO,Vector3(.93,.69,.38),"a83627",Vector3.ZERO,parcel)
 add_form("box",Vector3(0,.16,.024),Vector3(.98,.38,.42),"e44c32",Vector3.ZERO,parcel)
 add_form("box",Vector3(0,.23,.25),Vector3(.51,.28,.03),"fff6cc",Vector3.ZERO,parcel)
 for side in [-1,1]:rod(Vector3(.25*side,.36,.28),Vector3(0,.2,.28),.03,"b67e4f",parcel)
 oval(Vector3(0,-.04,.26),Vector3(.18,.09,.08),"ffcd4f",0.,parcel)
 add_form("ring",Vector3.UP*.34,Vector3.ONE*.23,"743123",Vector3(PI/2,0,0),parcel)
 add_child(ferry)
 oval(Vector3.DOWN*.13,Vector3(3.18,.14,4.3),"50ac64",0.,ferry)
 rod(Vector3(0,0,-2),Vector3(0,0,2),.055,"c5e974",ferry)
 for i in 4:
  for s in [-1,1]:rod(Vector3(0,0,i*.66-1.55),Vector3(s*1.16,-.04,i*.66-1.),.036,"aada71",ferry)
 beacon=Node3D.new()
 add_child(beacon)
 for s in [-1,1]:rod(Vector3(0,0,0),Vector3(.38*s,.26,0),.108,"ffcd4f",beacon)
 target_ring=add_form("ring",Vector3.ZERO,Vector3.ONE*.76,"ffcd4f",Vector3.ZERO,self)
 shade=oval(Vector3.ZERO,Vector3(.82,.012,.54),"493c2c",0.,self)
 for i in 17:dust.append(oval(Vector3.ZERO,Vector3.ONE*.052,"ffeda4",0.,self))

func present(t,player,step,goal,floor_y,boat):
 post.animate(.016,Vector3.ZERO,true)
 post.rotation.y=atan2(FRIEND.x-player.position.x,FRIEND.z-player.position.z)
 parcel.position=BAG+Vector3.UP*(.62+.1*sin(t*3))
 parcel.rotation.y=sin(t)*.34
 parcel.scale=Vector3.ONE*1.45
 if step==4:
  parcel.transform=player.transform*Transform3D(Basis.IDENTITY*.78,Vector3(0,1.16,.36))
 elif step==5:
  parcel.position=FRIEND+Vector3(.6,1.,0)
  parcel.scale=Vector3.ONE
 ferry.position=boat
 beacon.position=goal+Vector3.UP*(1.65+.13*sin(t*3))
 target_ring.position=goal+Vector3.UP*.025
 beacon.visible=step<5
 target_ring.visible=step<5
 shade.position=Vector3(player.position.x,floor_y+.012,player.position.z)
 for i in dust.size():
  dust[i].position=Vector3(8.*sin(i*2.+t*.21),4.+3.75*sin(i*1.65+t*.36),-5.+6.*cos(i+t*.17))
