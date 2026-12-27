extends "res://grove.gd"
const A=Vector3(0,0,0)
const B=Vector3(0,0,-46)
const MEET=Vector3(0,0,-54)
const PORCH=Vector3(0,0,78)
const START=Vector3(0,0,17)
var shade
var ring
var thread=Node3D.new()
var spool=Node3D.new()
var loop=Node3D.new()
var clasp=Node3D.new()
var light_beads=[]
var trail=[]
var ha=preload("res://explorer.gd").new()
var motif=Node3D.new()
var belt=Node3D.new()
var wick=Node3D.new()

static func point(t):
 return A.lerp(B,t)+Vector3(0,4.3-4.*t*(1.-t)*4.5,0)

static func width(z):
 if z<=-43.:return 6.+minf(24.,(-43.-z)*1.1)
 return 6.+minf(22.,(z+3.)*1.02)

static func on_bank(p):
 return ((p.z>=-3. and p.z<=112.) or (p.z<=-43. and p.z>=-94.)) and absf(p.x)<width(p.z)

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

func island(end):
 var sign_z=-1. if end else 1.
 var z0=-43. if end else -3.
 var run=51. if end else 95.
 var vertices=PackedVector3Array()
 var tones=PackedColorArray()
 var indices=PackedInt32Array()
 for i in 49:
  var z=z0+sign_z*run*i/48.
  var w=width(z)
  for j in 13:
   var x=(j-6)*w/6.
   var edge=absf(x/w)
   var col=Color("75ad35" if not end else "489652").lerp(Color("126451"),edge*.8)
   col=col.lightened(.052*sin(i*.73+j*.41)+.033*cos(i*.91-j*.6))
   vertices.append(Vector3(x,0,z))
   tones.append(col)
   if j<12 and i<48:
    var n=i*13+j
    indices.append_array(PackedInt32Array([n,n+13,n+1,n+13,n+14,n+1]))
  if i%3==1:
   for s in [-1,1]:
    var q=Vector3(w*.94*s,.018,z+3.9*sign_z)
    line(Vector3(0,.02,z),q,.08,"b3ce59")
    for k in [1,2]:
     var mid=Vector3(0,.02,z).lerp(q,k*.3)
     line(mid,mid+Vector3(w*.22*s,0,sign_z*3.3),.036,"94bd5b")
  if i>0:
   var old=z-sign_z*run/48.
   for side in [-1,1]:
    line(Vector3(side*width(old),-.13,old),Vector3(side*w,-.13,z),.41,"679a37")
 var arrays=[]
 arrays.resize(Mesh.ARRAY_MAX)
 arrays[Mesh.ARRAY_VERTEX]=vertices
 arrays[Mesh.ARRAY_COLOR]=tones
 arrays[Mesh.ARRAY_INDEX]=indices
 var sheet=MeshInstance3D.new()
 var mesh=ArrayMesh.new()
 mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
 var leaf_mat=StandardMaterial3D.new()
 leaf_mat.vertex_color_use_as_albedo=true
 leaf_mat.cull_mode=BaseMaterial3D.CULL_DISABLED
 leaf_mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
 sheet.mesh=mesh
 sheet.material_override=leaf_mat
 add_child(sheet)
 line(Vector3(-6,-.33,z0),Vector3(6,-.33,z0),.7,"8cc043")
 line(Vector3(0,.025,z0),Vector3(0,.025,z0+run*sign_z),.18,"c3d864")
 line(Vector3(0,-1.,z0),Vector3(0,-3.,z0+run*sign_z),2.85,"468045")
 for i in 19:
  var z=z0+sign_z*rng.randf_range(5.,run-2.)
  var x=width(z)*rng.randf_range(.66,.92)*(-1 if i%2 else 1)
  var s=rng.randf_range(.32,1.18)
  oval(Vector3(x,.3*s,z),Vector3(.95,.76,.95)*s,"92e1da")
  oval(Vector3(x+.16*s,.58*s,z),Vector3(.29,.08,.2)*s,"fffbd8")

func stake(p):
 for side in [-1,1]:
  var a=p+Vector3(side*1.92,0,0)
  var b=a+Vector3(side*.49,5.2,0)
  line(a,b,.5,"527a29")
  oval(b+Vector3(.64*side,.3,0),Vector3(2.6,.26,1.33),"98bf38",.4*side)
  for i in 4:
   add_form("ring",a+Vector3(.37*side,3.78+i*.17,0),Vector3(.52,.93,.52),"e89333")
  oval(b,Vector3(.55,.8,.55),"ffcd4f")
 line(p+Vector3(-2.33,4.3,0),p+Vector3(2.33,4.3,0),.29,"855137")
 for i in 4:
  var center=p+Vector3(-2.14+i*1.07,4.05,.08)
  add_form("box",center,Vector3(.63,.43,.054),["d54828","f69822","22796a","efd673"][i],Vector3(0,.24,.15))

func cottage(p,s):
 oval(p+Vector3.UP*s*1.7,Vector3(4.62,5.,4.51)*s,"b65f34")
 for i in 12:
  var angle=i*TAU/12.
  var e=Vector3(cos(angle),0,sin(angle))
  add_form("seed",p+(e*1.64+Vector3.UP*3.7)*s,Vector3(3.7,.68,1.73)*s,"b43023" if i%2 else "e2562e",Vector3(0,-angle,-.46))
 oval(p+Vector3.UP*4.6*s,Vector3(2.93,1.,2.93)*s,"dd6925")
 oval(p+Vector3.UP*5.19*s,Vector3(.47,.97,.47)*s,"ffcd4f")
 oval(p+Vector3(0,.42,2.07)*s,Vector3(1.7,3.72,.54)*s,"4a2421")
 oval(p+Vector3(0,.42,2.17)*s,Vector3(1.32,3.21,.54)*s,"116e67")
 for side in [-1,1]:
  oval(p+Vector3(side*1.33,2.,1.81)*s,Vector3(.84,.88,.47)*s,"ffeda4")

func setup(bank):
 rng.seed=507
 var water=MeshInstance3D.new()
 water.mesh=PlaneMesh.new()
 water.mesh.size=Vector2(1500,1500)
 water.position.y=-18.
 var mat=ShaderMaterial.new()
 mat.shader=preload("res://lagoon.gdshader")
 water.material_override=mat
 add_child(water)
 island(false)
 island(true)
 for side in [-1,1]:
  for k in 30:
   var sz=rng.randf_range(4.,17.)
   var p=Vector3(side*rng.randf_range(22.,91.),-17.6,rng.randf_range(-128.,98.))
   if absf(p.x)<35. and p.z>0.:p.x+=side*20.
   oval(p,Vector3(1.32,.1,1.)*sz,"2f6946" if k%2 else "49924d")
   if k%3==0:blossom(p+Vector3.UP*sz*.14,"ff8f89",sz*.46,true)
   if k%4==0:
    blossom(p+Vector3.UP*rng.randf_range(20.,45.),["ff734c","fff6c6","ffb437"][k%3],sz*.84,true)
  for i in 14:
   var z=i*8.-78.
   var x=(width(z)+2.)*side
   if z> -43. and z< -3.:x=(13.+i*.67)*side
   var h=rng.randf_range(5.,15.)
   var base=Vector3(x,0,z)
   line(base-Vector3.UP*18.,base+Vector3.UP*h,.46,"498456")
   blossom(base+Vector3.UP*h,"ffb14d" if i%2 else "ffeeb6",rng.randf_range(2.9,5.4),false)
   oval(base+Vector3.UP*h*.52,Vector3(7.,.48,3.8),"629e45",-.51*side)
 for i in 44:
  var a=i*2.4
  var foot=Vector3(187*cos(a),-18,172*sin(a))
  var top=foot+Vector3.UP*rng.randf_range(44.,115.)
  line(foot,top,8.,"514832")
  oval(top,Vector3(83,56,88),"397a63" if i%2 else "327855")
 for i in 9:
  add_form("box",Vector3(0,-1.2,61.+6*i),Vector3(106,2.5,5.87),"b67542" if i%2 else "9b6038")
  for side in [-1,1]:oval(Vector3(43*side,.13,61.+6*i),Vector3(1.7,.27,1.7),"755337")
 for p in [A,B]:stake(p)
 for i in 5:
  cottage(Vector3(8.*(i-2),0,-64.+4.*sin(i*1.7)),rng.randf_range(1.15,1.94))
 for side in [-1,1]:
  for i in 5:
   var p=B+Vector3(side*(3.+i*.76),0,-3.-i*2.83)
   line(p,p+Vector3.UP*2.,.12,"6b4a35")
   oval(p+Vector3.UP*2.,Vector3(.57,.89,.57),"ffcd4f")
 for g in groups.values():
  var mm=MultiMesh.new()
  mm.transform_format=MultiMesh.TRANSFORM_3D
  mm.mesh=g[0]
  mm.instance_count=g[2].size()
  for i in mm.instance_count:mm.set_instance_transform(i,g[2][i])
  var part=MultiMeshInstance3D.new()
  part.multimesh=mm
  part.material_override=g[1]
  part.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
  add_child(part)
 groups.clear()
 for obj in [thread,spool,loop,clasp,ha,motif,belt,wick]:add_child(obj)
 for i in 36:
  line(point(i/36.),point((i+1)/36.),.145,"ffac3d" if i%3 else "ffe079",thread)
 for i in 11:
  var b=oval(point(i/11.),Vector3(.24,.24,.24),"ffeda4",0.,thread)
  light_beads.append(b)
 spool.position=PORCH+Vector3(16,0,4)
 for y in [1.,22.]:oval(Vector3(0,y,0),Vector3(19.,2.8,19.),"ebbc7a",0.,spool)
 for i in 18:oval(Vector3(0,2.+i*1.12,0),Vector3(14.,2.3,14.),"cf3525" if i%3 else "f66b3a",0.,spool)
 ha.assemble(bank)
 ha.position=MEET+Vector3(-1.25,0,-.36)
 ha.rotation.y=PI
 oval(Vector3(0,2.03,0),Vector3(1.19,.27,1.13),"16a077",0.,ha)
 oval(Vector3(0,2.15,0),Vector3(.59,.28,.65),"97ce62",0.,ha)
 ring=add_form("ring",Vector3.ZERO,Vector3.ONE,"ffcd4f",Vector3.ZERO,self)
 shade=oval(Vector3.ZERO,Vector3(1.,.012,.62),"385733",0.,self)
 add_form("box",Vector3(0,1.18,.28),Vector3(.53,.61,.25),"893f25",Vector3.ZERO,motif)
 add_form("box",Vector3(0,1.34,.39),Vector3(.59,.21,.16),"d2853e",Vector3.ZERO,motif)
 add_form("box",Vector3(0,1.28,.48),Vector3(.115,.15,.056),"ffcd4f",Vector3.ZERO,motif)
 oval(Vector3(-.39,1.13,.32),Vector3(.26,.43,.26),"ffcd4f",0.,wick)
 add_form("ring",Vector3(0,1.02,0),Vector3(.4,.94,.4),"ff9836",Vector3.ZERO,belt)
 for side in [-1,1]:
  line(Vector3(.32*side,1.,.39),Vector3(0,2.62,0),.06,"ffd765",loop)
 add_form("ring",Vector3.ZERO,Vector3(.31,.63,.31),"bf5421",Vector3(PI*.5,0,0),clasp)
 for i in 9:trail.append(oval(Vector3.ZERO,Vector3(.18,.058,.18),"fff6bc",0.,self))

func update_gap(c):
 var player=c.hero
 var p=player.position
 var f=c.factor
 thread.visible=c.built
 spool.visible=not c.taken
 belt.visible=c.worn and not c.big
 wick.visible=c.journey.earned(0)
 for obj in [motif,wick,belt,loop]:obj.transform=player.transform
 var sliding=c.anim=="slide"
 loop.visible=sliding
 clasp.visible=sliding
 clasp.position=p+Vector3.UP*2.62
 for i in light_beads.size():light_beads[i].position=point(fposmod(i/11.+c.elapsed*.16,1.))
 ha.rotation.y=atan2(ha.position.x-p.x,ha.position.z-p.z)
 var g=c.goal()
 ring.visible=c.anim=="" and c.stage<5
 ring.position=g+Vector3.UP*.13
 ring.scale=Vector3.ONE*lerpf(1.57,7.,(f-1.)/35.)
 shade.position=p+Vector3.UP*.07
 shade.scale=Vector3(.91,.009,.57)*f
 shade.visible=not sliding
 for i in trail.size():
  var d=(i+fposmod(c.elapsed*.84,1.))*1.64*sqrt(f)
  trail[i].visible=ring.visible and d<p.distance_to(g)-1.
  trail[i].position=p+p.direction_to(g)*d+Vector3.UP*.14
  trail[i].scale=Vector3(.19,.053,.19)*sqrt(f)
