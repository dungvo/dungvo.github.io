extends Node3D
# One unit in the study corresponds to 100 units along the little path.
var a=preload("res://grove_art.gd").new()
var lens
var shine
const Y=Vector3.UP
const WOOD=0x754034
const HONEY=0xf6bc59

func block(p,s,c):
 var x=Vector3.RIGHT*s.x*.5
 var y=Y*s.y*.5
 var z=Vector3.BACK*s.z*.5
 for frame in [[x,y,z],[z,y,-x],[x,-z,y]]:
  var u=frame[0]
  var v=frame[1]
  for side in [-1,1]:
   var q=p+frame[2]*side
   var n=frame[2].normalized()*side
   var tint=a.tint(c)
   a.face(q-u-v,q+u-v,q+u+v,q-u+v,n,n,n,n,tint,tint,tint,tint)

func rim(at,r,w,c):
 var ring=[]
 var radii=[]
 for i in 33:
  var t=i*TAU/32.
  ring.append(at+Vector3(cos(t),0,sin(t))*r)
  radii.append(w)
 a.tube(ring,radii,c,7)

func pot(p,s,wilt=false):
 a.tube([p,p+Y*.39*s,p+Y*.465*s],[.18*s,.255*s,.259*s],0xc06139,16)
 for h in [.09,.32,.455]:rim(p+Y*h*s,(.19+h*.152)*s,.021*s,HONEY)
 a.oval(p+Y*.46*s,Vector3(.25,.038,.25)*s,0x562f29)
 for i in 10:
  var t=i*2.4
  var side=Vector3(cos(t),0,sin(t))
  var tip=p+(Y*(.93+.21*cos(i))+.27*side)*s
  a.tube([p+Y*.45*s,tip-side*.15*s,tip],[.016*s,.012*s,.008*s],0x498055)
  var leaf=(side*.27+Y*(-.35 if wilt else .22))*s
  a.leaf(tip,leaf,.118*s,([0xbca036,0xda7525,0xbbc643] if wilt else [0x3d8057,0x6fab4e,0x99bf49])[i%3])
  a.tube([tip,tip+leaf*.82],[.008*s,.002*s],0xe9d16c)

func finish():
 var mesh=a.flush(self)
 var mat=ShaderMaterial.new()
 mat.shader=preload("res://study.gdshader")
 mat.set_shader_parameter("grain",a.grain)
 mesh.material_override=mat
 return mesh

func _ready():
 a.grain=a.grain_texture()
 a.rng.seed=331
 for j in range(22):
  block(Vector3(0,-.047,-2.55+j*.32),Vector3(8,.085,.314),[0xc88550,0xb97645,0xd9975d,0xcb8554][j%4])
 block(Vector3(0,1.5,-2.72),Vector3(8,3.2,.12),0x30665a)
 # Side walls, wainscoting, baseboards and two trails of ivy.
 for side in [-1,1]:
  var x=side*3.1
  block(Vector3(x,1.48,.94),Vector3(.14,3.12,7.32),0x437d68)
  for j in 24:
   block(Vector3(x-.07*side,.35,-2.52+j*.30),Vector3(.07,.74,.29),0x2b5243)
  for h in [.065,.76]:
   block(Vector3(x-.12*side,h,.94),Vector3(.087,.09,7.32),0x81452a)
  for z in [-1.4,.24,1.9,3.4]:
   block(Vector3(x-.09*side,1.51,z),Vector3(.095,3.1,.10),0x80432a)
   for k in 8:
    var p=Vector3(x-.18*side,1.87-.13*k,z+sin(k*.87)*.10)
    a.leaf(p,Vector3(-.13*side,-.211,.19*(1-2*(k%2))),.124,0x71a644 if k%2 else 0xa4c748)
 for i in 25:
  block(Vector3(-3.6+.3*i,.38,-2.62),Vector3(.285,.78,.08),0x23463e)
 block(Vector3(0,.80,-2.57),Vector3(8,.09,.15),WOOD)
 # Kitchen garden through a sunlit casement.
 block(Vector3(.13,1.79,-2.59),Vector3(2.84,1.87,.11),0xffebaa)
 for i in 35:
  a.oval(Vector3(a.r(-1.23,1.5),a.r(.9,1.44),-2.51),Vector3(.18,.26,.027),[0x70ae77,0xadd572,0x398060][i%3])
 for x in [-1.30,-.58,.13,.84,1.56]:block(Vector3(x,1.8,-2.41),Vector3(.06,1.95,.12),WOOD)
 for h in [.86,1.76,2.74]:block(Vector3(.13,h,-2.4),Vector3(3.,.07,.16),WOOD)
 block(Vector3(.13,.84,-2.3),Vector3(3.3,.12,.49),0xbf6b36)
 for i in [-1,1]:
  var x=i*2.2
  for j in 4:
   var h=.18+j*.56
   block(Vector3(x,h,-2.23),Vector3(1.04,.08,.71),WOOD)
   for k in 8:
    var size=a.r(.28,.46)
    block(Vector3(x-.42+.119*k,h+.04+size*.5,-2.1),Vector3(.105,size,.32),[0x9f4330,0x42756a,0xdb9535,0x205258][(k+j)%4])
    block(Vector3(x-.42+.119*k,h+.13,-1.93),Vector3(.104,.018,.01),HONEY)
  for side in [-1,1]:block(Vector3(x+side*.54,1.1,-2.22),Vector3(.092,2.28,.7),WOOD)
 pot(Vector3(-1.25,0,-.68),1.37,true)
 pot(Vector3(1.47,0,-1.18),1.2)
 pot(Vector3(-.82,.9,-2.26),.54)
 pot(Vector3(1.03,.9,-2.26),.67)
 # Bottles, inkwell, open diary, brass corners and handwritten lines.
 for i in 3:
  var p=Vector3(1.18+.20*i,0,.62+sin(i)*.25)
  a.tube([p,p+Y*.28,p+Y*.34,p+Y*.48],[.125,.126,.056,.057],[0x16616a,0x4e9580,0x368d8d][i],14)
  rim(p+Y*.43,.062,.014,HONEY)
  a.oval(p+Y*.48,Vector3(.059,.053,.059),WOOD)
 block(Vector3(.74,.03,-.29),Vector3(.9,.09,.66),0x89392d)
 for x in [.53,.95]:
  block(Vector3(x,.095,-.29),Vector3(.39,.062,.60),0xffdc9a)
  for j in 8:
   block(Vector3(x,.13,-.49+j*.054),Vector3(a.r(.16,.32),.006,.009),0x80523a)
 block(Vector3(.82,.138,-.04),Vector3(.049,.009,.35),0xb73528)
 for i in 3:
  var p=Vector3(-1.58,.09+i*.16,1.2)
  block(p,Vector3(1,.15,.65),[0x9a3d2a,0x2d6756,0xe7a847][i])
  block(p+Vector3(0,0,.328),Vector3(.87,.10,.006),0xf6d69a)
 for i in 7:
  a.leaf(Vector3(-.86+i*.155,.014,a.r(-.74,-.31)),Vector3(.23,.035,.17),.11,0xe9ac29)
 for i in 3:
  var p=Vector3(0,.009,.71+.49*i)
  for side in [-1,1]:a.tube([p,p+Vector3(side*.118,0,.086)],[.024,.017],0xffdc68)
 finish()
 var at=Vector3(-.36,.05,.075)
 rim(at,.19,.032,HONEY)
 a.oval(at,Vector3(.173,.02,.173),0x76f1ed,20)
 a.tube([at+Vector3(-.16,0,.12),at+Vector3(-.47,0,.36)],[.037,.059],WOOD)
 a.oval(at+Vector3(-.47,0,.36),Vector3.ONE*.064,HONEY)
 lens=finish()
 rim(Vector3(0,.015,.0348),.258,.012,0xffec83)
 shine=finish()
