extends "res://nocturne.gd"
# A starfruit cut across its ribs and a jackfruit cut down its length.
# These points in centimetres define both the walkable pulp and the meshes.
const SEEDS=[Vector3(0,0,10.),Vector3(-1.72,.62,5.1),Vector3(1.74,1.16,.34),Vector3(-1.53,1.75,-4.65),Vector3(0,2.21,-10.)]
const DYES=["91fcd1","ffae55","ff91bc"]
const NAMES=["Lá","Nắng","Hoa"]
const DAIS=Vector2(0,1.1)
const MOUTHS=[Vector2(0,4.89),Vector2(0,10.)]
var pads=[]
var rotors=[]
var chimes=[]
var faces=[]
var statue
var pulse_fx
var waterline
var patron
var whorls=[]
var ringlight
var dust
var bell_light
var festival_lights
var flags=[]
var surprise
var wing_beetle

static func seed_position(i,time):
 var v=SEEDS[i]
 if i>0 and i<4:
  v.x+=.79*sin(time*1.4+.92*i)
  v.y+=.115*sin(time*1.88+.9*i)
 return v

static func radius(i):
 return 3.25 if i in [0,4] else 1.99

func gem_star(parent,v,r,hue):
 # Five triangular tips, a convex centre and highlights on the upper faces.
 var st=SurfaceTool.new()
 st.begin(Mesh.PRIMITIVE_TRIANGLES)
 for j in 10:
  var a=TAU*j/10.
  var b2=TAU*(j+1)/10.
  var a1=Vector3(sin(a),cos(a),0)*r*(1. if j%2==0 else .48)
  var a2=Vector3(sin(b2),cos(b2),0)*r*(.48 if j%2==0 else 1.)
  for p in [a1,a2,Vector3(0,0,r*.38),a2,a1,Vector3(0,0,-r*.21)]:st.add_vertex(p)
 st.generate_normals()
 var crystal=MeshInstance3D.new()
 crystal.mesh=st.commit()
 crystal.material_override=paint(hue)
 crystal.position=v
 crystal.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 parent.add_child(crystal)
 return crystal

func build_habitat(index,home):
 setup(home)
 area="near"
 kind=index
 rng.seed=1908+index
 if kind==6:star_hollow()
 else:jack_port()
 flush()
 dust=halos(self,sparks,.16)
 pulse_fx=halos(self,lamps)
 ringlight=OmniLight3D.new()
 ringlight.light_color=Color("ffda71")
 ringlight.omni_range=2.88
 ringlight.light_energy=.27
 add_child(ringlight)
 return not sparks.is_empty() and (pads.size()==5 if index==7 else chimes.size()==3)

func cottage(x,y,z,size,hue):
 var c=Vector3(x,y,z)
 var v=Vector3.UP*size
 add("jar",c+v*.57,Vector3(1.83,1.29,1.83)*size,"ffd48a")
 add("jar",c+v*.108,Vector3(2.02,.21,2.02)*size,"aa502c")
 add("orb",c+v*1.39,Vector3(2.64,1.02,2.64)*size,hue)
 add("orb",c+v*1.76,Vector3(1.78,.97,1.78)*size,hue)
 add("orb",c+v*2.08,Vector3(.73,.74,.73)*size,"efa440")
 var dir=Vector3.FORWARD if z>0. else Vector3.BACK
 var face=c+dir*.898*size
 add("orb",face+v*.427,Vector3(.696,1.15,.21)*size,"62213c")
 for side in [-1.,1.]:
  var wnd=c+dir*.711*size+Vector3.RIGHT*side*.58*size+v*.703
  add("orb",wnd,Vector3(.418,.511,.4)*size,"ffed83")
  lamps.append([wnd,2.5*size,"ff8629"])
 for i in 10:
  var w=TAU*i/10.
  var pos=c+Vector3(1.126*cos(w),1.26,1.126*sin(w))*size
  add("orb",pos,Vector3(.584,.356,.526)*size,"de6938" if i%2 else "f19743")

func star_hollow():
 # Top view reads as a star with five high amber ribs and a flower-shaped central seal.
 jar(0,-.51,0,21.,1.02,"743657")
 jar(0,-.238,0,19.4,.52,"dc683d")
 jar(0,-.16,0,17.6,.39,"c66a35")
 for i in 5:
  var a=TAU*i/5.
  var d=Vector3(sin(a),0,-cos(a))
  add("orb",d*6.75-Vector3.UP*.435,Vector3(5.85,1.14,10.9),"ef9834",Vector3(0,-a,0))
  add("orb",d*11.7+Vector3.UP*4.,Vector3(6.45,17.,4.06),"7d3650",Vector3(-.16,-a,0))
  for side in [-1.,1.]:
   var edge=a+side*PI/5.
   var end=Vector3(10.1*sin(edge),3.13,-10.1*cos(edge))
   for j in 5:
    if edge>2.95 and edge<3.33 and j>=2:continue
    var t=j*.2
    var p=(d*11.7+Vector3.UP*4.).lerp(end,t)
    add("orb",p,Vector3(3.61,15.7-8.*t,2.35),"e48930" if j%2 else "ffab35",Vector3(-.28,-a,0))
    add("orb",p-d*.6-Vector3.UP*2.1,Vector3(2.18,7.47,2.37),"ffd763",Vector3(-.36,-a,.02))
   for j in 7:
    var angle=a+side*.1*j
    var v=Vector3(7.47*sin(angle),.04,-7.47*cos(angle))
    add("orb",v,Vector3(.4,.17,.81),"ac4d50",Vector3(0,-angle,.19))
   var petal=Vector3(8.63*sin(edge),.03,-8.63*cos(edge))
   if side>0 and petal.z<7.5:cottage(petal.x,.06,petal.z,.93,"89385b")
  var peak=node(self,d*7.72+Vector3.UP*4.26)
  gem_star(peak,Vector3.ZERO,.88,"ffdf75").rotation.y=-a
  rotors.append(peak)
  lamps.append([peak.position,3.36,"ffd755"])
 for i in 42:
  var a=i*2.4
  var x=sin(a)
  var z=cos(a)
  var w=6.81+rng.randf_range(.2,1.35)
  var h=rng.randf_range(.48,2.6)
  if absf(x)<.32:continue
  add("orb",Vector3(x*w,h*.44,z*w),Vector3(.44,h,.76),"228b7b" if i%3 else "77b94f",Vector3(-.52,-a,.34))
  o(x*w,h,z*w,.293,.334,.29,"fba855")
  if i%2:lamps.append([Vector3(x*w,h,z*w),1.53,"dcffa2"])
 for r in [1.,2.47,4.93]:circle(self,Vector3(0,.111,1.1),r,"fff3b1")
 for j in 5:
  var t=j*TAU/5.
  var p=Vector3(1.5*sin(t),.06,1.1-1.5*cos(t))
  add("orb",p,Vector3(.77,.132,2.45),"fff5bc",Vector3(0,-t,0))
 # Three shapes can be read without colour. The dots on each column match the key numbers.
 for i in 3:
  var hue=["34c797","ffa930","ee4572"][i]
  var x=(i-1)*3.2
  var z=-2.18 if i!=1 else -3.35
  var pos=Vector3(x,.0,z)
  for j in 3:jar(x,.26+.39*j,z,1.76-.35*j,.39,["85464c","246566","173844"][j])
  for j in i+1:o(x+.267*(j-i*.5),.65,z+.69,.158,.158,.109,"fff6c8")
  var knob=node(self,pos+Vector3.UP*1.94)
  chimes.append(knob)
  var ring=circle(self,pos+Vector3.UP*1.1,.89,"ffdf75")
  faces.append(ring)
  if i==0:
   o(0,0,0,.72,1.43,.55,hue,Vector3(0,0,-.72),knob)
   rod(Vector3(-.4,-.44,.28),Vector3(.34,.37,.28),.072,TEAL,knob)
  elif i==1:
   gem_star(knob,Vector3.ZERO,.88,"ffdf75")
  else:
   for j in 5:
    var a=TAU*j/5.
    o(.382*sin(a),.382*cos(a),0,.59,.76,.51,hue,Vector3(0,0,-a),knob)
   o(0,0,.18,.52,.52,.39,LIGHT,Vector3.ZERO,knob)
  halos(knob,[[Vector3.ZERO,2.13,hue]])
 statue=node(self,Vector3(0,3.82,-3.34))
 wing_beetle=create_bug()
 wing_beetle.scale=Vector3.ONE*1.48
 for j in 5:
  var a=TAU*j/5.
  var leaf=node(statue)
  o(0,.26,-.43,.86,1.98,.6,"622454" if j%2 else "af3660",Vector3(-.42,0,0),leaf)
  leaf.rotation.y=a
  whorls.append(leaf)
 bell_light=OmniLight3D.new()
 bell_light.omni_range=1.8
 add_child(bell_light)
 for i in 122:
  var v=Vector3(rng.randf_range(-7.,7.),rng.randf_range(.46,9.),rng.randf_range(-7.,7.))
  sparks.append([v,rng.randf_range(.21,.83),"ffe37a"])

func jack_port():
 # Curved fibrous walls and a stream of sticky sap below the floating segments.
 b(0,-1.12,0,24.,.39,46.,"7c293e")
 for i in 30:
  var x=rng.randf_range(-9.,9.)
  var z=rng.randf_range(-16.,17.)
  o(x,-.975,z,.86,.16,rng.randf_range(1.,8.),"bd462c" if i%3 else "d8682a")
 for side in [-1.,1.]:
  for j in 18:
   var z=-16.+j*1.96
   var x=side*rng.randf_range(9.78,11.12)
   var h=rng.randf_range(7.8,15.)
   o(x,h*.39,z,4.48,h,3.89,"cc7031" if j%2 else "9c4040",Vector3(.27,0,side*.14))
   for k in 5:
    var y=.6+k*1.98
    o(x-side*(2.55+.46*sin(j)),y,z,1.48,3.15,1.69,"f7ae25" if k%2 else "ffc942",Vector3(-.18,0,-side*.22))
   var base=Vector3(side*6.73,-.942,z)
   var stem=base+Vector3(-side*.61,2.4+2.*cos(float(j)),.52)
   rod(base,stem,.106,"ffcf83")
   o(stem.x,stem.y,stem.z,.53,.96,.57,"cd6148")
   lamps.append([stem,2.1,"ffbd44"])
   if j%4==0:
    jar(side*6.93,.18,z,3.16,2.46,"bc452e")
    cottage(side*6.93,1.4,z,.91,"43774e")
  for j in 7:
   var pos=Vector3(side*(3.+j*.76),4.,-14.8)
   add("orb",pos,Vector3(2.23,17.,2.9),"cc5e37" if j%2 else "ea8321")
 for j in 4:
  var z=4.9-j*5.3
  # Leave the camera corridor above the middle lane clear at every landing.
  var prev=Vector3(-6.3,10.94,z)
  for i in 13:
   var pt=Vector3(-5.33+.974*i,10.94-1.37*sin(PI*(i+1)/13.),z)
   rod(prev,pt,.044,"854632")
   prev=pt
   if i%2==1 and absf(pt.x)>3.44:
    o(pt.x,pt.y-.43,z,.62,.92,.62,"ff5f2c" if i%3 else "f88528")
    lamps.append([pt-Vector3.UP*.55,3.46,"ffce6c"])
 for i in SEEDS.size():
  var p=node(self,SEEDS[i])
  var size=radius(i)
  o(0,-1.,0,size*2.07,2.,size*2.13,"ff9a16",Vector3.ZERO,p)
  jar(0,-.38,0,2.*size,.64,"ffca39",p)
  jar(0,-.138,0,size*1.79,.28,"ffce72",p)
  for j in 10:
   var a=j*TAU/10.
   o(size*.918*cos(a),-.28,size*.918*sin(a),.32,.62,.39,"ffd43f",Vector3(.0,-a,.33),p)
  batch_shell(p)
  pads.append(p)
  flags.append(circle(p,Vector3(0,.06,0),size*.83,"24ea9d"))
 patron=bug(self,2,Vector3(0,2.24,-11.25),.98)
 patron.rotation.y=PI
 for side in [-1.,1.]:cottage(side*2.56,2.18,-12.44,1.23,"279071")
 surprise=node(self,Vector3(0,4.96,-11.6))
 gem_star(surprise,Vector3.ZERO,.83,"ffdf75")
 festival_lights=halos(surprise,[[Vector3.ZERO,5.6,"fff18b"]])
 for i in 140:
  var v=Vector3(rng.randf_range(-7.,7.),rng.randf_range(-.65,6.8),rng.randf_range(-14.,14.))
  sparks.append([v,rng.randf_range(.35,1.17),"f6be25"])
 waterline=node(self)
 for j in 22:
  var p=Vector3(rng.randf_range(-6.8,6.8),-.83,rng.randf_range(-15.,15.))
  o(p.x,p.y,p.z,.11,.23,.125,"ffaf4c",Vector3.ZERO,waterline)
 batch_shell(waterline)

func animate_habitat(t,quest,at):
 dust.set_shader_parameter("clock_time",t)
 pulse_fx.set_shader_parameter("clock_time",t)
 ringlight.position=at+Vector3.UP*2.4
 if kind==6:
  var picked=quest.lit_id()
  bell_light.visible=picked>=0
  for i in chimes.size():
   var hot=picked==i
   var k=chimes[i]
   k.position.y=1.94+.118*cos(t*2.1+i)+(.59 if hot else 0.)
   k.scale=Vector3.ONE*(1.32 if hot else .91)
   k.rotation.y=.31*cos(t*1.3+i)
   faces[i].visible=hot
   if hot:
    bell_light.position=k.position+Vector3.UP*.87
    bell_light.light_color=Color(DYES[i])
    bell_light.light_energy=2.1
  for i in rotors.size():
   rotors[i].position.y=4.26+.41*sin(t*1.73+i)
  var rescued=quest.won(6)
  wing_beetle.rotation.y=PI+sin(t)*.38
  wing_beetle.position=Vector3(1.4*sin(t),2.6+.31*cos(t*2.),-.69) if rescued else statue.position+Vector3.UP*(1.17+.1*sin(2.*t))
  for i in 2:wing_pair[i].rotation.z=(.4+.59*sin(t*24.))*(1-2*i)
  for i in whorls.size():whorls[i].rotation.x=1.59 if rescued else .0
 else:
  pulse(t,.21)
  for i in pads.size():
   pads[i].position=seed_position(i,quest.clock)
   flags[i].visible=quest.rung+1==i
   if flags[i].visible:flags[i].material_override=paint("19c28a" if quest.safe() else "c3452a")
  waterline.position.z=fmod(t*1.24,3.)
  surprise.visible=quest.won(7)
  surprise.rotation.y=t*1.28
  festival_lights.set_shader_parameter("clock_time",t)
