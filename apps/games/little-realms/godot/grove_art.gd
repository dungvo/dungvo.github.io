extends RefCounted
# Static geometry is batched by material. Positions use local display metres.
var rng = RandomNumberGenerator.new()
var verts = PackedVector3Array()
var norms = PackedVector3Array()
var dyes = PackedColorArray()
var mats = {}
const UP = Vector3.UP
const X = Vector3.RIGHT
const Z = Vector3.BACK
const BARK = 0x85452f
const GOLD = 0xffbf37
const LIGHT = 0xffed97
const CREAM = 0xffe7ae
const ROOF = 0xd94823

func r(a=0.0,b=1.0):
 return rng.randf_range(a,b)

func tint(rgb, strength=1.0):
 var c=Color.hex((rgb<<8)|255)
 return Color(c.r*strength,c.g*strength,c.b*strength)

func point(p,n,c):
 verts.append(p)
 norms.append(n)
 dyes.append(c)

func face(a,b,c,d,na,nb,nc,nd,ca,cb,cc,cd):
 point(a,na,ca)
 point(b,nb,cb)
 point(c,nc,cc)
 point(a,na,ca)
 point(c,nc,cc)
 point(d,nd,cd)

func flush(parent,kind=0):
 var arr=[]
 arr.resize(Mesh.ARRAY_MAX)
 arr[Mesh.ARRAY_VERTEX]=verts
 arr[Mesh.ARRAY_NORMAL]=norms
 arr[Mesh.ARRAY_COLOR]=dyes
 var m=ArrayMesh.new()
 m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arr)
 var node=MeshInstance3D.new()
 node.mesh=m
 if not mats.has(kind):
  var mat=ShaderMaterial.new()
  mat.shader=preload("res://grove_paint.gdshader")
  mat.set_shader_parameter("kind",kind)
  mats[kind]=mat
 node.material_override=mats[kind]
 parent.add_child(node)
 verts.clear()
 norms.clear()
 dyes.clear()
 return node

# Ring lofts for flared trunks, crooked roots, fruit and clothing.
func tube(path,widths,rgb,sides=8,flute=0.0):
 var last=[]
 var axis=Z
 if abs((path[1]-path[0]).normalized().dot(Z))>.85: axis=X
 for j in range(path.size()):
  var dir=(path[min(j+1,path.size()-1)]-path[max(0,j-1)]).normalized()
  var u=dir.cross(axis).normalized()
  var v=dir.cross(u)
  var row=[]
  for i in range(sides+1):
   var a=TAU*i/sides
   var n=u*cos(a)+v*sin(a)
   var f=sin(a*5.0+.7*j)
   var pos=path[j]+widths[j]*(1.0+flute*f)*n
   row.append([pos,n,tint(rgb,(.80+.20*float(j)/(path.size()-1))*(1.0+flute*f))])
   if i>0 and j>0:
    var h=last[i-1]
    var k=last[i]
    var l=row[i]
    var m=row[i-1]
    face(h[0],k[0],l[0],m[0],h[1],k[1],l[1],m[1],h[2],k[2],l[2],m[2])
  last=row

func oval(p,s,rgb,steps=8,rings=5):
 var last=[]
 for j in range(rings+1):
  var b=PI*(float(j)/rings-.5)
  var row=[]
  var col=tint(rgb,.84+.16*sin(b))
  for i in range(steps+1):
   var t=TAU*i/steps
   var n=Vector3(cos(t)*cos(b),sin(b),sin(t)*cos(b))
   row.append([p+n*s,n,col])
   if i>0 and j>0:
    var a=last[i-1]
    var h=last[i]
    var k=row[i]
    var l=row[i-1]
    face(a[0],h[0],k[0],l[0],a[1],h[1],k[1],l[1],a[2],h[2],k[2],l[2])
  last=row

func leaf(p,tip,w,rgb):
 var side=tip.cross(UP).normalized()*w
 var mid=p+tip*.48+UP*w*.55
 var c=tint(rgb,.68)
 var d=tint(rgb,1.12)
 face(p,mid+side,p+tip,mid-side,UP,UP,UP,UP,c,d,d,c)

func creek(x):
 return 1.15+.42*sin(.96*x)

func height(x,z):
 var bank=smoothstep(.50,.91,abs(z-creek(x)))
 var wave=.065*sin(2.3*x+z)*sin(z*2.1)+.11*sin(x*1.43+z)
 return lerpf(-.29,.115+wave*smoothstep(.55,2.7,abs(x))+.27*smoothstep(3.,5.,abs(x)),bank)

func floor_at(x,z):
 var t=abs(z-1.15)
 if abs(x)<.64 and t<1.16:
  return .118+.16*cos(t*1.35)
 return height(x,z)

func ground(parent):
 var prev=[]
 for j in range(81):
  var row=[]
  for i in range(81):
   var x=(i-40)*.13
   var z=(j-40)*.13
   var bank=abs(z-creek(x))
   var y=height(x,z)
   var n=Vector3(height(x-.05,z)-height(x+.05,z),.1,height(x,z-.05)-height(x,z+.05)).normalized()
   var dirt=smoothstep(.43,.92,abs(x-.13*sin(3*z))+r(-.16,.16))
   var green=tint(0x4e9438).lerp(tint(0x9bc14b),.5+.4*sin(x*3+z*2))
   var c=tint(0x805440).lerp(tint(0xe4b575).lerp(green,dirt),smoothstep(.65,.94,bank))
   var shade=min(1.,.44+.40*Vector2(x+1.6,z+3.).length(),.25+.55*Vector2(x-2.65,z+2.).length())
   row.append([Vector3(x,y,z),n,c*shade])
   if j*i:
    var a=prev[i-1]
    var b=prev[i]
    var e=row[i]
    var d=row[i-1]
    face(a[0],b[0],e[0],d[0],a[1],b[1],e[1],d[1],a[2],b[2],e[2],d[2])
  prev=row
 var w=Color.WHITE
 flush(parent)
 face(Vector3(-5.2,0,-.1),Vector3(5.2,0,-.1),Vector3(5.2,0,2.4),Vector3(-5.2,0,2.4),UP,UP,UP,UP,w,w,w,w)
 flush(parent,1)

func plants():
 for i in range(1860):
  var x=r(-5,5)
  var z=r(-5,5)
  var bank=abs(z-creek(x))
  var p=Vector3(x,height(x,z),z)
  if bank<.60 or abs(x)<.71:
   if i%4==0 and bank>1. and abs(x)<.54:
    oval(p,Vector3(.11,.026,.085)*r(.35,1.45),0xffda9d,6,3)
   continue
  if bank<.8 and i%2==0:
   var s=r(.07,.28)
   oval(p,Vector3(1.4,.89,1)*s,0x637264 if i%3 else 0x91a54c,7,4)
  var c=[0x70aa3b,0xacce43,0x46893b,0x2e8051,0x95c52d][i%5]
  var size=r(.045,.185)
  for k in range(5):
   var a=r(0,TAU)
   leaf(p,Vector3(cos(a),r(.5,1.6),sin(a))*size,size*.16,c)
  if i%8==0:
   var flower=p+UP*.25
   tube([p,flower],[.013,.008],0x679436,4)
   var petal=[0xfffaf0,0xff9261,0xffda28,0xcfabff][(i/8)%4]
   for k in range(5):
    var a=k*TAU/5.
    leaf(flower,Vector3(cos(a),.36,sin(a))*.098,.043,petal)
   oval(flower+UP*.023,Vector3.ONE*.033,GOLD,5,3)

func bridge():
 for j in range(14):
  var z=1.15+(j-6.5)*.163
  var p=Vector3(0,floor_at(0,z)-.057,z)
  var w=r(.63,.69)
  tube([p-X*w,p-X*(w-.02),p+X*(w-.02),p+X*w],[.005,.097,.097,.005],0xb9703d if j%3 else 0xe19851,8)
 for side in [-1,1]:
  var line=[]
  for i in range(3):
   var z=1.15+(i-1)*.98
   var a=Vector3(.585*side,floor_at(0,z),z)
   tube([a-UP*.34,a+UP*.42,a+UP*.43],[.092,.068,.001],BARK)
   tube([a+UP*.27,a+UP*.33],[.077,.077],0xf8b54e)
   line.append(a+UP*.31)
  tube([line[0],line[0].lerp(line[1],.5)-UP*.105,line[1],line[1].lerp(line[2],.5)-UP*.105,line[2]],[.025,.025,.025,.025,.025],0xffce84)

func cap(p,s):
 var a=p+UP*s*.55
 tube([p,a,a+UP*s*.19],[s*.36,s*.28,.0],CREAM)
 tube([a-UP*s*.06,a,a+UP*s*.20,a+UP*s*.40,a+UP*s*.47],[.03*s,.68*s,.61*s,.38*s,.001],ROOF,16,.04)
 for k in range(8):
  var t=TAU*k/8.
  oval(a+Vector3(.51*cos(t),.274,.51*sin(t))*s,Vector3(.084,.050,.084)*s,CREAM,6,3)

func cottage():
 var p=Vector3(2.65,.025,-2.22)
 cap(p,2.48)
 var door=p+Z*.78
 oval(door+UP*.38,Vector3(.33,.54,.11),BARK,14,9)
 oval(door+UP*.39+Z*.04,Vector3(.28,.46,.10),0x38705d,14,8)
 oval(door+Vector3(.16,.37,.15),Vector3.ONE*.047,GOLD)
 for a in [-.89,.89]:
  var w=p+Vector3(sin(a)*.81,.81,cos(a)*.81)
  oval(w,Vector3.ONE*.252,BARK)
  oval(w+Z*.046,Vector3.ONE*.231,0xffcc50)
  for d in [X,UP]:
   tube([w-d*.22+Z*.16,w+Z*.285,w+d*.22+Z*.16],[.023,.03,.023],BARK)
 for i in range(5):
  oval(door+Vector3(-i*.32,.036,i*.244),Vector3(.23,.12,.18),0xb4aa8d,7,4)
 for i in range(15):
  var a=r(0,TAU)
  cap(Vector3(-1.7+cos(a)*1.23,.11,-2.74+sin(a)*1.28),r(.17,.54))

func tree():
 var p=Vector3(-1.6,0,-3.15)
 tube([p-UP*.4,p+UP*.51,p+UP*1.6+X*.23,p+UP*3.-X*.3,p+UP*5.+X*.7,p+UP*7.],[1.75,1.41,1.05,.96,.73,.33],BARK,24,.16)
 for i in range(15):
  var a=TAU*i/15.
  var d=Vector3(cos(a),0,sin(a))
  var h=p+d*.76+UP*r(1.42,2.4)
  var w=p+d*1.22+UP*.72
  var b=p+d*1.83+UP*.26
  var f=p+d*r(2.28,3.15)
  if f.x>-.65 and f.z>-2.45: f.x=-.83
  tube([h,w,b,f],[.34,.43,.25,.025],0x955135,10,.13)
  for j in range(6):
   oval(w.lerp(b,j/6.)+UP*r(.14,.28),Vector3(.29,.17,.27),0x729f2c,7,4)
 # Rounded cavity and a second low root arch.
 oval(Vector3(0,.53,-2.59),Vector3(1.32,1.42,.57),0x482b27,18,10)
 oval(Vector3(0,.53,-2.38),Vector3(.92,1.18,.52),0x191c28,18,10)
 for j in range(2):
  var path=[]
  var widths=[]
  for i in range(17):
   var a=i*PI/16.
   var pt=Vector3(cos(a)*(1.24-.21*j),sin(a)*(1.96-.30*j),-2.2+.1*sin(3*a)-j*.12)
   path.append(pt)
   widths.append(.31-.12*j+.045*sin(a*4))
   if not j:
    oval(pt+UP*.21,Vector3(.37,.26,.37)*r(.67,1.24),0x87ac35,8,5)
  tube(path,widths,0x90462e if j==0 else 0xb86c3d,12,.09)
 for i in range(12):
  var a=i*TAU/12.
  var d=Vector3(cos(a),0,sin(a))
  var end=p+UP*r(3.0,4.7)+d*r(2.5,4.5)
  tube([p+UP*1.9,p+UP*2.71+d*1.53,end],[.51,.29,.073],BARK,10)
  for j in range(5):
   var h=end+Vector3(r(-1,1),r(0,1),r(-1,1))
   oval(h,Vector3(1.16,.70,1.04),0x539439 if j%2 else 0x7cb132,9,5)
   for k in range(28):
    var t=r(0,TAU)
    var v=Vector3(cos(t),r(-.92,.12),sin(t))
    leaf(h+v*.81,v*.57,.14,0x90bc36 if k%2 else 0x639d33)
 for i in range(8):
  var b=Vector3(r(-3.8,1.6),r(2.12,2.91),r(-2.2,-.47))
  tube([b,b+UP*1.42],[.012,.031],0x488332,5)
  for j in range(5):
   var a=j*TAU/5.
   oval(b+Vector3(.073*cos(a),0,.073*sin(a)),Vector3(.056,.216,.056),0xffc437,6,5)
  leaf(b+UP*.145,Vector3(.26,.11,.07),.086,0xa4c33a)

func forest():
 for i in range(51):
  var a=r(0,TAU)
  var q=Vector3(cos(a),0,sin(a))*r(5.87,11.)
  if q.z>1.3: continue
  tube([q-UP,q+UP*3.+X*.2,q+UP*9.-X],[.71,.48,.23],0x415844,7)
  for j in range(3):
   oval(q+Vector3(r(-1,1),r(-.3,2.27),r(-1,1)),Vector3(1.53,1.51,1.62),[0x26745a,0x448e48,0x7fae42][j],7,4)

func fern(start,size):
 for i in range(9):
  var d=Vector3(cos(i*2.4),0,sin(i*2.4))
  var side=d.cross(UP)
  var vec=(d*r(.5,1.0)+UP*r(.44,1.26))*size
  var prev=start
  for j in range(1,6):
   var t=j*.2
   var pos=start+vec*t+UP*size*sin(t*PI)*.23
   var w=side*size*sin(t*PI)*.115
   var v=side*size*sin((t-.2)*PI)*.115
   var a=tint(0x318754,.5+t)
   var b=tint(0x94bf38,.42+t*.7)
   face(prev-v,pos-w,pos+w,prev+v,UP,UP,UP,UP,a,a,b,b)
   prev=pos

func build(parent):
 rng.seed=2801
 ground(parent)
 plants()
 flush(parent)
 bridge()
 rng.seed=2801
 tree()
 cottage()
 for i in range(72):
  var x=r(.96,4.7)*(-1 if i%2 else 1)
  var z=r(-3.51,4.4)
  if abs(z-creek(x))>.74:
   fern(Vector3(x,height(x,z),z),r(.26,.61))
 for i in range(19):
  var q=Vector3(r(-5,5),r(.0,2.1),-5.3)
  oval(q,Vector3(1.4,1.85,1.6),0x2d7852,9,6)
  for j in range(19):
   var a=r(0,TAU)
   var d=Vector3(cos(a),r(-.8,1.),sin(a))
   leaf(q+d*1.26,d*.63,.15,0x4c9843)
 flush(parent)
 forest()
 flush(parent)

func explorer(body,limbs):
 var head=UP*.63
 oval(UP*.326,Vector3(.155,.19,.132),0x137f80,14,8)
 oval(head,Vector3(.229,.222,.211),0xffc38c,18,12)
 oval(head+Vector3(0,.05,-.052),Vector3(.248,.242,.212),0x55271f,16,11)
 for i in [-1,1]:
  var eye=head+Vector3(i*.083,.002,.201)
  oval(eye,Vector3(.029,.046,.014),0x25192a,10,7)
  oval(eye+Vector3(-.006,.017,.014),Vector3.ONE*.011,0xffffff)
  oval(eye+Vector3(.047*i,-.047,-.029),Vector3(.038,.018,.012),0xff8161)
  oval(head+X*i*.218,Vector3(.043,.058,.038),0xffad78)
  oval(head+Vector3(.19*i,.06,.09),Vector3(.057,.108,.061),0x693226)
 tube([head+Vector3(-.032,-.046,.206),head+Vector3(0,-.059,.206),head+Vector3(.032,-.046,.206)],[.005,.008,.005],0x7e3528)
 for i in range(5):
  oval(head+Vector3(.065*(i-2),.136+.019*sin(i*2.),.142),Vector3(.065,.063,.048),0x6b3323)
 oval(head+UP*.138,Vector3(.337,.042,.302),0xffb841,20,6)
 oval(head+UP*.20,Vector3(.247,.159,.231),0xffb436,18,9)
 tube([head+UP*.158,head+UP*.205],[.251,.245],0xb94b29,20)
 leaf(head+UP*.324,Vector3(.153,.13,.012),.061,0x74b42b)
 leaf(head+UP*.324,Vector3(-.128,.074,0),.05,0x3c9a49)
 oval(UP*.451,Vector3(.18,.063,.163),0xf44422,16,6)
 oval(Vector3(.13,.37,-.13),Vector3(.082,.137,.043),0xe83924)
 oval(Vector3(0,.313,-.126),Vector3(.126,.141,.072),0x753820,12,7)
 oval(Vector3(0,.348,-.151),Vector3(.112,.081,.07),0xd97934,12,7)
 oval(Vector3(0,.322,-.223),Vector3(.023,.023,.009),GOLD)
 flush(body,3)
 for side in [-1,1]:
  for arm in [false,true]:
   var joint=Node3D.new()
   body.add_child(joint)
   joint.position=Vector3(side*(.159 if arm else .077),.375 if arm else .206,0)
   oval(-UP*.072,Vector3(.056,.091,.059),0x27a19a if arm else 0x283749)
   oval(Vector3(0,-.146,.016),Vector3(.054,.056,.057) if arm else Vector3(.069,.063,.093),0xffbe76 if arm else 0x653322)
   flush(joint,3)
   limbs.append(joint)
