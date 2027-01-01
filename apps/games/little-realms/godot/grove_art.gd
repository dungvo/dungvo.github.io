extends RefCounted
# Static geometry is batched by material. Positions use local display metres.
var rng = RandomNumberGenerator.new()
var verts = PackedVector3Array()
var norms = PackedVector3Array()
var dyes = PackedColorArray()
var mats = {}
var indices=PackedInt32Array()
var uvs=PackedVector2Array()
var grain
var vertex_count=0
var triangle_count=0

# Two channels of repeatable grain. A red groove mask follows the tube's UVs.
# Mips keep the trunk and the far roots from shimmering.
func grain_texture():
 var noise=FastNoiseLite.new()
 noise.seed=2812
 noise.frequency=.047
 var img=Image.create(128,128,false,Image.FORMAT_RGB8)
 for j in range(128):
  for i in range(128):
   var v=j*TAU/128.
   var u=i*TAU/128.
   var t=noise.get_noise_2d(i,j)
   var x=u+.079*sin(3.*u+2.*v)+.04*sin(5.*u-v)+.018*sin(11.*u+4.*v)
   var fold=sin(x*13.+.44*sin(3.*v+x*7.))+.44*sin(x*29.+v)
   var groove=smoothstep(-1.22,-.64,fold)*.34+.49+.1*fold+.07*t
   img.set_pixel(i,j,Color(groove,.5+t*.69,.5+noise.get_noise_2d(6.*i,6.*j)*.6))
 img.generate_mipmaps()
 return ImageTexture.create_from_image(img)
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

func point(p,n,c,uv=Vector2.ZERO):
 uvs.append(uv)
 verts.append(p)
 norms.append(n)
 dyes.append(c)

func quad(a,b,c,d):
 indices.append(a)
 indices.append(b)
 indices.append(c)
 indices.append(a)
 indices.append(c)
 indices.append(d)

func face(a,b,c,d,na,nb,nc,nd,ca,cb,cc,cd):
 var k=verts.size()
 quad(k,k+1,k+2,k+3)
 point(a,na,ca)
 point(b,nb,cb)
 point(c,nc,cc)
 point(d,nd,cd)

func flush(parent,kind=0):
 var arr=[]
 arr.resize(Mesh.ARRAY_MAX)
 arr[Mesh.ARRAY_INDEX]=indices
 arr[Mesh.ARRAY_TEX_UV]=uvs
 vertex_count+=verts.size()
 triangle_count+=indices.size()/3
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
  mat.set_shader_parameter("grain",grain)
  mats[kind]=mat
 node.material_override=mats[kind]
 parent.add_child(node)
 indices.clear()
 uvs.clear()
 verts.clear()
 norms.clear()
 dyes.clear()
 return node

# Ring lofts for flared trunks, crooked roots, fruit and clothing.
func tube(path,widths,rgb,sides=8,flute=0.0):
 var axis=Z
 var wood=rgb in [BARK,0x955135,0x90462e,0xb86c3d,0x415844]
 var lengthwise=0.
 var wraps=maxi(1,roundi(widths.max()*1.7))
 if abs((path[1]-path[0]).normalized().dot(Z))>.85: axis=X
 for j in range(path.size()):
  if j>0: lengthwise+=path[j].distance_to(path[j-1])
  var dir=(path[min(j+1,path.size()-1)]-path[max(0,j-1)]).normalized()
  var u=dir.cross(axis).normalized()
  var v=dir.cross(u)
  for i in range(sides+1):
   var a=TAU*i/sides
   var n=u*cos(a)+v*sin(a)
   var f=sin(a*5.0+.7*j)
   var pos=path[j]+widths[j]*(1.0+flute*f)*n
   var dye=tint(rgb,(.80+.20*float(j)/(path.size()-1))*(1.0+flute*f))
   if wood:dye.a=.5
   point(pos,n,dye,Vector2(float(i)*wraps/sides,lengthwise*.41))
   if i>0 and j>0:
    var k=verts.size()-1
    quad(k-sides-2,k-sides-1,k,k-1)

func oval(p,s,rgb,steps=8,rings=5):
 for j in range(rings+1):
  var b=PI*(float(j)/rings-.5)
  var col=tint(rgb,.84+.16*sin(b))
  for i in range(steps+1):
   var t=TAU*i/steps
   var n=Vector3(cos(t)*cos(b),sin(b),sin(t)*cos(b))
   point(p+n*s,n,col)
   if i>0 and j>0:
    var k=verts.size()-1
    quad(k-steps-2,k-steps-1,k,k-1)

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
 for j in range(81):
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
   point(Vector3(x,y,z),n,c*shade)
   if j*i:
    var k=verts.size()-1
    quad(k-82,k-81,k,k-1)
 var w=Color.WHITE
 flush(parent)
 face(Vector3(-5.2,0,-.1),Vector3(5.2,0,-.1),Vector3(5.2,0,2.4),Vector3(-5.2,0,2.4),UP,UP,UP,UP,w,w,w,w)
 flush(parent,1)

func plants():
 for i in range(1410):
  var x=r(-5,5)
  var z=r(-5,5)
  var bank=abs(z-creek(x))
  var p=Vector3(x,height(x,z),z)
  if z< -2.7: continue
  if bank<.60 or abs(x)<.71:
   if i%4==0 and bank>1. and abs(x)<.54:
    oval(p,Vector3(.11,.026,.085)*r(.35,1.45),0xffda9d,6,3)
   continue
  if bank<.8 and i%2==0:
   var s=r(.07,.28)
   oval(p,Vector3(1.4,.89,1)*s,0x637264 if i%3 else 0x91a54c,7,4)
  var c=[0x70aa3b,0xacce43,0x46893b,0x2e8051,0x95c52d][i%5]
  var size=r(.045,.185)
  for k in range(4):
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
   var patch=w.lerp(b,j/6.)+UP*r(.14,.28)
   oval(patch,Vector3(.29,.14,.27),0x618b35,6,3)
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
   for k in range(16):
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
 # Skirt beyond the plot hides cut edges, including from the wide mobile camera.
 for side in [-1,1]:
  for i in range(9):
   var p=Vector3(5.76*side,-.13,-5.+i*1.11)
   oval(p,Vector3(1.29,1.46,1.32),0x245d46,8,5)
   oval(p+UP*.68,Vector3(1.15,.99,1.04),0x447e39,7,4)
   spray(p+UP*1.01,.96,22)
  for i in range(7):
   var p=Vector3(side*(3.77+i*.31),.005,creek(side*(3.77+i*.31)))
   oval(p,Vector3(.31,.24,.34)*r(.6,1.32),0x536b53,7,4)
 for i in range(12):
  var q=Vector3(-6+i*1.1,-.21,-6.)
  oval(q,Vector3(1.65,2.41,1.91),0x205b4b,7,4)
 rng.seed=711
 for i in range(32):
  var a=r(0,TAU)
  var q=Vector3(cos(a),0,sin(a))*r(5.87,11.)
  if q.z>1.3: continue
  tube([q-UP,q+UP*3.+X*.2,q+UP*9.-X],[.71,.48,.23],0x415844,7)
  for j in range(2):
   var crown=q+Vector3(r(-1,1),r(.12,2.8),r(-1,1))
   oval(crown,Vector3(1.22,1.07,1.44),[0x1d684f,0x408450][j],7,4)
   spray(crown,1.32,14)

# Layer leaf fans over the far silhouettes and grow tendrils down the entrance.
func spray(center,size,count):
 for i in range(count):
  var t=r(0,TAU)
  var d=Vector3(cos(t),sin(t),r(.28,1.)).normalized()
  var base=center+d*size*r(.66,1.03)
  var color=[0x24674a,0x3f9554,0x7cb842,0x95c741][i%4]
  for k in [-1,0,1]:
   var tip=(d*.57+Vector3(k*.49,r(-.4,.48),.23))*size*.51
   leaf(base,tip,size*.077,color)

func vines():
 rng.seed=2245
 for i in range(24):
  var a=r(.22,2.98)
  var b=Vector3(1.28*cos(a),1.95*sin(a)+.26,-1.93+.1*sin(3*a))
  var reach=r(.13,.43) if abs(b.x)<.82 else r(.23,.88)
  var tail=b-UP*reach+X*r(-.12,.12)+Z*.095
  tube([b,tail],[.013,.004],0x49662b,4)
  for j in range(7):
   var f=float(j)/7.
   var tip=Vector3(.115*(1 if j%2 else -1),-.12,.064)*(1.-f*.5)
   leaf(b.lerp(tail,f),tip,.045,0xb6d83c if j%3 else 0x6fa32b)
 for i in range(25):
  var b=Vector3(r(-3.7,-.96),r(.22,1.96),r(-2.45,-1.73))
  spray(b,r(.16,.35),8)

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
 grain=grain_texture()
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
 vines()
 for i in range(15):
  var q=Vector3(r(-5,5),r(.0,1.85),-5.3)
  oval(q,Vector3(1.4,1.85,1.6),0x2d7852,9,6)
  spray(q,1.6,22)
 flush(parent)
 forest()
 flush(parent)

# Facial features share local head coordinates. Both models use the same foot plane.
func face_details(adventure):
 var skin=0xffbc87 if not adventure else 0xefaa74
 var hair=0x512925 if not adventure else 0x302331
 oval(Vector3.ZERO,Vector3(.229,.222,.211),skin,18,12)
 oval(Vector3(0,.052,-.052),Vector3(.248,.238,.214),hair,16,11)
 for sign_x in [-1,1]:
  var eye=Vector3(sign_x*.083,.002,.201)
  oval(eye,Vector3(.032,.046,.014),0x291927,10,7)
  oval(eye+Vector3(.001,-.013,.01),Vector3(.021,.024,.006),0x774124,8,5)
  oval(eye+Vector3(-.006,.017,.014),Vector3.ONE*.012,0xfffef6)
  oval(eye+Vector3(.047*sign_x,-.047,-.029),Vector3(.038,.018,.012),0xff8264)
  oval(X*sign_x*.218,Vector3(.045,.058,.042),skin)
  for j in range(3):
   oval(eye+Vector3((.025+j*.016)*sign_x,-.043+.006*(j%2),-.014-.009*j),Vector3.ONE*.0045,0xcf6448,5,3)
  tube([eye+Vector3(-.034,.062,-.013),eye+Vector3(0,.076,-.012),eye+Vector3(.036,.062,-.012)],[.005,.009,.003],hair)
  tube([Vector3(.145*sign_x,.17,.117),Vector3(.202*sign_x,.091,.108),Vector3(.204*sign_x,-.052,.097)],[.068,.056,.006],hair)
 tube([Vector3(-.036,-.045,.205),Vector3(0,-.061,.206),Vector3(.036,-.045,.205)],[.005,.008,.005],0x8b3a2e)
 # Layer tapered locks around the nape and sweep a fringe over the forehead.
 for i in range(13):
  var t=lerpf(-1.54,1.54,i/12.)
  var d=Vector3(sin(t),0,-cos(t))
  var tip=d*.235-UP*(.091+.021*cos(i*2.1))
  tube([d*.18+UP*.154,d*.217+UP*.051,tip,tip+X*.026-UP*.026],[.055,.064,.032,.002],hair if i%3 else (0x753529 if not adventure else 0x4b3040),7)
 for i in range(6):
  var x=(i-2.5)*.055
  var z=.185-.066*abs(x/.14)
  tube([Vector3(x-.037,.193,z-.043),Vector3(x,.146,z),Vector3(x+.043,.064+.034*sin(i*1.9),z+.018)],[.036,.061,.002],hair if i%2 else (0x74392a if not adventure else 0x463146),8)
 if adventure:
  # A leather cap band and two brass goggles with aqua lenses.
  tube([UP*.106,UP*.153],[.256,.248],0x7c402a,20)
  for sign_x in [-1,1]:
   var p=Vector3(sign_x*.101,.154,.226)
   oval(p,Vector3(.099,.096,.041),0xbc6b2e,14,8)
   oval(p+Z*.017,Vector3(.086,.083,.035),0xffcb65,14,8)
   oval(p+Z*.031,Vector3(.074,.070,.03),0x177889,14,8)
   oval(p+Vector3(-.021,.029,.061),Vector3(.024,.011,.004),0xb7f7df)
  tube([Vector3(-.023,.157,.25),Vector3(.023,.157,.25)],[.016,.016],0xffcb65)
  tube([UP*.19,UP*.285-X*.01,UP*.311+X*.115],[.07,.047,.001],hair)
 else:
  oval(UP*.138,Vector3(.337,.042,.302),0xffb841,24,7)
  oval(UP*.20,Vector3(.247,.159,.231),0xffb436,20,10)
  tube([UP*.158,UP*.205],[.251,.245],0xb94b29,24)
  tube([UP*.20,UP*.209],[.249,.247],0xffcd61,24)
  leaf(UP*.324,Vector3(.153,.13,.012),.061,0x74b42b)
  leaf(UP*.324,Vector3(-.128,.074,0),.05,0x3c9a49)
  for i in range(6):
   var t=TAU*i/6.
   oval(Vector3(-.163+cos(t)*.031,.201+sin(t)*.032,.207),Vector3(.021,.024,.012),0xfff5cc)
  oval(Vector3(-.163,.201,.219),Vector3.ONE*.018,GOLD)

func explorer(body,limbs,adventure=false):
 var head=Node3D.new()
 body.add_child(head)
 head.position=UP*(.745 if adventure else .63)
 head.scale=Vector3.ONE*(.81 if adventure else 1.)
 face_details(adventure)
 flush(head,3)
 var hip=.279 if adventure else .206
 var neck=.566 if adventure else .451
 var coat=0x295683 if adventure else 0x137f80
 var scarf=0xff8e22 if adventure else 0xf44422
 oval(UP*((hip+neck)*.5),Vector3(.145,.201 if adventure else .178,.128),coat,14,9)
 tube([UP*(hip+.014),UP*(hip+.063)],[.134,.147],0x532d25 if adventure else 0x095b59,14)
 for i in [-1,1]:
  tube([Vector3(.075*i,neck,-.036),Vector3(.089*i,neck-.045,.094),Vector3(.092*i,hip+.05,.096)],[.018,.022,.014],0x9f4c2a)
  oval(Vector3(.091*i,neck-.095,.112),Vector3(.019,.012,.008),GOLD)
 oval(UP*neck,Vector3(.179,.057,.161),scarf,16,6)
 oval(Vector3(.13,neck-.091,-.13),Vector3(.071,.141,.043),scarf)
 var pin=UP*(neck-.067)+Z*.137
 oval(pin,Vector3(.039,.039,.012),GOLD)
 oval(pin+Z*.009,Vector3(.025,.025,.008),0x298887 if adventure else 0xffe3a1)
 var pack=UP*(neck-.139)-Z*.128
 oval(pack,Vector3(.126,.141,.072),0x753820,12,7)
 oval(pack+Vector3(0,.035,-.025),Vector3(.112,.081,.07),0xd97934,12,7)
 oval(pack+Vector3(0,.009,-.097),Vector3(.023,.023,.009),GOLD)
 if adventure:
  tube([pack+Vector3(-.16,.1,-.052),pack+Vector3(.16,.1,-.052)],[.034,.034],0xfcd595,10)
  for i in [-1,1]:
   oval(pack+Vector3(i*.16,.10,-.052),Vector3(.012,.034,.034),0x8c5128)
 flush(body,3)
 for side in [-1,1]:
  for arm in [false,true]:
   var joint=Node3D.new()
   body.add_child(joint)
   joint.position=Vector3(side*(.162 if arm else .071),neck-.074 if arm else hip,0)
   var reach=(.204 if adventure else .146) if arm else hip-.061
   tube([Vector3.ZERO,-UP*reach],[.054,.049],coat if arm else 0x283749,9)
   oval(Vector3.ZERO,Vector3(.059,.058,.058),coat if arm else 0x283749)
   tube([-UP*(reach-.054),-UP*(reach-.024)],[.056,.057],0xffb644 if arm else 0xa45129,10)
   oval(Vector3(0,-reach,.016),Vector3(.054,.056,.057) if arm else Vector3(.067,.061,.095),0xffbe76 if arm else 0x653322)
   if not arm:
    oval(Vector3(0,-reach-.043,.02),Vector3(.068,.018,.094),0x3c2725,10,4)
   flush(joint,3)
   limbs.append(joint)
