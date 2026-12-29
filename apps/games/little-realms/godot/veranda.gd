extends "res://hamlet.gd"
# One unit is one centimetre. The brass stud is the common origin of both walks.
const BOOK=244.
const STUD=573.
const STOPS=[18.,43.,68.,94.]
const LIGHT_COLORS=["ffb65d","93ffdc","ffa5a3"]
const LANDMARKS=["Đá ong","Lá khuyết","Hoa giấy"]
const SYMBOLS=["Nắng","Lá","Trăng"]
const ORDER=[2,3,1]
var large=Node3D.new()
var small=Node3D.new()
var glass=Node3D.new()
var patch=Node3D.new()
var envelope=Node3D.new()
var rays=[]
var signs=[]
var halos=[]
var stamps=[]
var dust=[]
var letter_pos
var prints_on_wood=Node3D.new()
var shine
var turn=0.

static func trail(d):
 var t=maxf(0.,d-STUD)
 return Vector3(sin(t*.113)*3.2*sin(t*.034),0.,-d)

func setup(_bank):
 wick.free()
 pack.free()
 rng.seed=2611
 for obj in [large,small,glass,patch]:add_child(obj)
 small.add_child(envelope)
 small.add_child(prints_on_wood)
 envelope.scale=Vector3.ONE*.83
 glow("ffb65d","ff9821",.63)
 glow("ffa5a3","ff7f72",.51)
 glow("69daca","67c6e1",.34)
 for c in ["fff2b328","ffdb6557","41274185","ffdb657d"]:
  var mat=tint(c)
  mat.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
  mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
 # An uninterrupted floor, even when the wide scenery fades away.
 add_form("box",Vector3(0,-9,-342),Vector3(540,18,1270),"aa603e",Vector3.ZERO,self)
 porch()
 mirror()
 notebook()
 flush(large,3200.)
 moss()
 letterbox()
 flush(small,155.)
 for i in 3:make_sign(i)
 for i in 22:
  dust.append(oval(Vector3.ZERO,Vector3.ONE*(.035+i%3*.02),"fffbd8",0.,small))

func flush(base,end):
 var total=get_child_count()
 for g in groups.values():batch(g[0],g[1],g[2])
 groups.clear()
 for i in range(get_child_count()-1,total-1,-1):
  var obj=get_child(i)
  obj.visibility_range_end=end
  obj.reparent(base)

func porch():
 for j in 29:
  var z=235.-j*42.
  add_form("box",Vector3(0,-1.6,z),Vector3(521,3.3,41.4),"c77e4b" if j%3 else "d88c50")
  for s in [-1.,1.]:
   oval(Vector3(195*s,.17,z),Vector3(4,.16,4),"663529")
   if j%4==0:
    var p=Vector3(225*s,0,z)
    add_form("box",p+Vector3.UP*148,Vector3(19,296,19),"703831")
    for y in [26,112,226,255]:add_form("box",p+Vector3.UP*y,Vector3(24,7,24),"e3ae58")
    lantern(p+Vector3(-s*22,222,0),19)
  for k in 4:
   oval(Vector3(rng.randf_range(-190,190),.09,z+rng.randf_range(-18.,18.)),Vector3(rng.randf_range(40,155),.06,1.1),"b87349")
 for s in [-1.,1.]:
  for y in [26,96,264]:add_form("box",Vector3(225*s,y,-330),Vector3(14,11,1270),"914937")
  for i in 37:
   add_form("box",Vector3(225*s,58,210-i*32),Vector3(5,72,7),"ab5839")
  for j in 4:
   plant(Vector3(s*172,0,70.-j*253.+(60 if s<0 else 0)),.85+.12*(j%2))
  for j in 10:
   var p=Vector3(s*rng.randf_range(325.,695.),-147,270.-j*165.)
   rod(p,p+Vector3.UP*369.,44,"603c32")
   for k in 6:
    oval(p+Vector3(rng.randf_range(-100.,100.),rng.randf_range(220.,550.),rng.randf_range(-88.,88.)),Vector3(288,237,254),["176452","409465","679f5a"][k%3])
 # Duet of trailing flowers on the rail, kept clear of the camera.
 for s in [-1.,1.]:
  for i in 20:
   var q=Vector3(215*s,94+7*sin(i*.81),140.-i*48.)
   for j in 4:
    oval(q+Vector3(-s*j*3.,6*sin(j),j*12.),Vector3(15,25,31),"398455" if j%2 else "519849",s*.7)
   if i%2==0:blossom(q,15,"f58479")
 # The closed double gate beyond the veranda.
 add_form("box",Vector3(0,-90,-737),Vector3(3000,30,3550),"4e9859")
 for x in range(-16,17):
  add_form("box",Vector3(x*29,7,-1190),Vector3(26,195 if absi(x)>4 else 272,14),"6c3d35" if absi(x)>4 else "265959")
 for s in [-1.,1.]:
  add_form("box",Vector3(s*149,87,-1176),Vector3(36,332,37),"853933")
  add_form("ring",Vector3(s*19,36,-1171),Vector3(12,26,12),"f0a33d",Vector3(PI*.5,0,0))
  for y in [12,116,199]:add_form("box",Vector3(s*77,y,-1168),Vector3(139,10,8),"f2b357" if y!=199 else "64372d")
 for i in 45:
  oval(Vector3(rng.randf_range(-900,900),rng.randf_range(95.,460.),rng.randf_range(-1800.,-1320.)),Vector3(300,280,297),["338271","22635d","548955"][i%3])
 oval(Vector3(28,303,-1269),Vector3(157,157,91),"ffeda4")
 torus(Vector3(0,.22,-STUD),48,4,"ffcd4f")
 for i in 12:
  var a=i*TAU/12.
  oval(Vector3(55*sin(a),.55,-STUD+55*cos(a)),Vector3(4,1,4),"fffbd8")
 for i in 2:arch(Vector3(-222,240,-i*435.-245),Vector3(222,240,-i*435.-245),44)

func plant(p,s):
 oval(p+Vector3.UP*(22*s),Vector3(88,72,87)*s,"b64c3d")
 torus(p+Vector3.UP*(49*s),43*s,72*s,"eda84e")
 oval(p+Vector3.UP*(48*s),Vector3(81,10,81)*s,"593934")
 for i in 12:
  var a=TAU*i/12.
  var q=p+Vector3(33*cos(a),62+i%5*13,-33*sin(a))*s
  rod(p+Vector3.UP*(49*s),q,3*s,"477849")
  add_form("seed",q,Vector3(84,15,34)*s,["479765","68b661","23845d"][i%3],Vector3(0,a,.57))
  if i%3==0:blossom(q,18*s,"eb5961")

func notebook():
 var p=Vector3(-115,83,-BOOK-42)
 for x in [-42,42]:
  for z in [-23,23]:add_form("box",p+Vector3(x,-42,z),Vector3(7,83,7),"703831")
 add_form("box",p,Vector3(112,10,78),"64372d")
 for s in [-1.,1.]:
  var q=p+Vector3(s*22,32,0)
  add_form("box",q,Vector3(46,55,7),"16524f",Vector3(-.39,-s*.25,0))
  add_form("box",q+Vector3(0,2,4),Vector3(40,51,6),"ffe6ae",Vector3(-.39,-s*.25,0))
  for i in 6:
   add_form("box",q+Vector3(-4*s,16-i*5,7+i*2.2),Vector3(24-i,1.5,1.5),"865035",Vector3(-.39,-s*.25,0))
  if s<0:oval(q+Vector3(-4,4,14),Vector3(14,23,4),"448457",-.55)
  else:oval(q+Vector3(6,-14,21),Vector3(10,10,4),"cc4930")
 lantern(p+Vector3(0,92,0),14)

func mirror():
 glass.position=Vector3(100,120,-STUD-105)
 for y in [7,37,68]:
  oval(Vector3(100,y,-STUD-105),Vector3(91-y*.92,14,79-y*.83),"b47937")
 rod(Vector3(100,0,-STUD-105),glass.position,13,"66382a")
 for r in [65.,57.]:
  var hoop=torus(Vector3.ZERO,r,100.,"ba753e" if r>60 else "ffcd4f",glass)
  hoop.rotation.x=PI*.5
 oval(Vector3.ZERO,Vector3(115,115,12),"69daca",0.,glass)
 for j in 3:
  oval(Vector3(16+j*10,9,6.4),Vector3(7 if j==0 else 3,78.-j*15,2),"fffbd8",-.52,glass)
 for i in 16:
  var a=TAU*i/16.
  oval(Vector3(sin(a)*64,cos(a)*64,1.),Vector3(7,8,7),"ffcd4f",0.,glass)
 for i in 3:
  var p=Vector3((i-1)*83,.2,-STUD-106)
  if i==0:oval(p+Vector3.UP*12,Vector3(52,27,40),"795851")
  elif i==2:blossom(p,36,"f28277")
  else:
   for s in [-1.,1.]:oval(p+Vector3(s*9,9,0),Vector3(16,29,25),"629652",-.8*s)
  var beam=oval(Vector3.ZERO,Vector3.ONE,"fff2b328" if i else "ffdb6557",0.,self)
  beam.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
  rays.append(beam)
 shine=oval(Vector3(0,.35,0),Vector3(103,.55,161),"ffdb657d",0.,patch)
 for i in 6:
  var q=Vector3(0,.73,44.-i*17.)
  oval(q+Vector3((1 if i%2 else -1)*12,.0,0),Vector3(44,.1,19),"41274185",0.,patch).rotation.y=.52 if i%2 else -.52
  rod(q,q+Vector3(0,0,-18),1.1,"41274185",patch)

func moss():
 # A canopy and bark enclose the view at ground level, even looking back.
 for i in 68:
  var a=i*TAU/68.
  var q=Vector3(39*cos(a),0,-STUD-50.+77*sin(a))
  var r=rng.randf_range(15.,35.)
  rod(q-Vector3.UP*3.,q+Vector3.UP*r,3.,"50452e")
  for j in 4:
   oval(q+Vector3(8*cos(i+j),j*r*.29,8*sin(j)),Vector3(24,16,17),["135b49","267547","339054","72ad42"][j])
 for j in 21:
  var d=4.5*j+2.
  var q=trail(STUD+d)
  for s in [-1.,1.]:
   var t=q+Vector3(s*2.61,.045,-.6 if s>0 else .6)
   add_form("seed",t,Vector3(3.44,.02,1.45),"8e5d3c",Vector3(0,s*.64,0))
  oval(q+Vector3.UP*.066,Vector3(.36,.045,.68),"ffeda4",0.,prints_on_wood)
  if j%3==1:
   for s in [-1.,1.]:
    rod(q+Vector3(s*.51,.09,.44),q+Vector3(0,.09,-.17),.09,"ffcd4f",prints_on_wood)

 for j in 14:
  var p=trail(STUD+j*8.)
  add_form("box",Vector3(0,.007,p.z),Vector3(116,.019,7.93),"cf8a50" if j%2 else "d9995c")
  for k in 7:
   oval(Vector3(rng.randf_range(-20.,20.),.025,p.z+rng.randf_range(-3.8,3.8)),Vector3(12,.01,.08),"b87349")
 for side in [-1.,1.]:
  for i in 59:
   var p=trail(STUD+i*1.9)+Vector3.RIGHT*side*rng.randf_range(5.9,8.2)
   var h=rng.randf_range(1.,4.)
   oval(p,Vector3(3.9,h*.64,3.7),"41875b")
   for j in 3:
    oval(p+Vector3(side*j,h*.31,-j*.58),Vector3(1.8,h,.82),["3b8362","83b853","62984e"][j],side*.54)
   if i%5==0:blossom(p+Vector3.UP*h*.31,1.25,"e8586e" if i%2 else "f6a143")
   if i%6==0:
    p.x+=side*3.6
    rod(p,p+Vector3.UP*h*2.75,.29,"579052")
    for k in 3:
     var a=k*TAU/3.
     var q=p+Vector3(2.55*cos(a),2.75*h,-2.55*sin(a))
     add_form("seed",q,Vector3(7,.68,5.7),"52a563" if i%4 else "82bc50",Vector3(0,a,.34))
  for j in 8:
   var p=trail(STUD+5+j*12)+Vector3(side*4.45,0,0)
   rod(p,p+Vector3.UP*2.67,.17,"67332c")
   lantern(p+Vector3.UP*2.66,.49)
   oval(p+Vector3.UP*2.66,Vector3(.37,.36,.37),"ffcd4f")
 for i in 3:
  var p=trail(STUD+STOPS[i])+Vector3(0,0,-3.8)
  rod(p+Vector3(-5,5,0),p+Vector3(5,5,0),.13,"80432e")
  rod(p+Vector3(0,5,0),p+Vector3(0,3.63,0),.07,"d59345")
  for s in [-1.,1.]:rod(p+Vector3(s*5,0,0),p+Vector3(s*5,5,0),.21,"7e4735")
 torus(trail(STUD)+Vector3.UP*.05,2.53,.43,"ffcd4f")

func make_sign(i):
 var p=trail(STUD+STOPS[i])+Vector3(0,2.73,-3.76)
 var n=Node3D.new()
 small.add_child(n)
 n.position=p
 signs.append(n)
 oval(Vector3.ZERO,Vector3(2.47,2.47,.46),"113d41",0.,n)
 var tag=torus(Vector3.ZERO,1.27,1.46,"ffcd4f",n)
 tag.rotation.x=PI*.5
 halos.append(tag)
 var seal=Node3D.new()
 n.add_child(seal)
 stamps.append(seal)
 if ORDER[i]==2:
  oval(Vector3(0,.0,.26),Vector3(.96,1.75,.23),"93ffdc",-.52,seal)
  rod(Vector3(-.42,-.74,.4),Vector3(.38,.58,.4),.094,"21744d",seal)
 elif ORDER[i]==3:
  oval(Vector3(0,0,.23),Vector3(1.62,1.62,.19),"fffbd8",0.,seal)
  oval(Vector3(.33,.21,.34),Vector3(1.38,1.38,.18),"113d41",0.,seal)
 else:
  oval(Vector3(0,0,.24),Vector3(.94,.94,.26),"ffcd4f",0.,seal)
  for j in 8:
   var p0=Vector3(sin(j*PI/4.),cos(j*PI/4.),0)
   rod(p0*.66+Vector3.BACK*.26,p0*.94+Vector3.BACK*.26,.109,"ffeda4",seal)

func letterbox():
 var p=trail(STUD+STOPS[-1])+Vector3(0,0,-4.95)
 for s in [-1.,1.]:
  add_form("box",p+Vector3(1.77*s,1.,0),Vector3(.45,2,.72),"71412c")
 add_form("box",p+Vector3.UP*2.65,Vector3(4.91,2.83,2.6),"175356")
 oval(p+Vector3.UP*4.06,Vector3(5.91,2.47,3.67),"bf4248")
 for y in [1.28,3.89]:add_form("box",p+Vector3.UP*y,Vector3(5.58,.21,3.11),"eeb15f")
 add_form("box",p+Vector3(0,2.92,1.36),Vector3(3.82,.46,.19),"48252d")
 for i in 3:oval(p+Vector3(i*.7-.7,2,1.42),Vector3(.37,.37,.25),"ffcd4f")
 letter_pos=p+Vector3(0,2.72,1.57)
 add_form("box",Vector3.ZERO,Vector3(3.33,1.98,.13),"ffefbc",Vector3.ZERO,envelope)
 for s in [-1.,1.]:rod(Vector3(s*1.61,.96,.1),Vector3(0,-.1,.1),.048,"b0673c",envelope)
 oval(Vector3(0,-.14,.17),Vector3(.58,.58,.21),"cc3e36",0.,envelope)

func update_light(g,snap,dt):
 var tiny=g.factor<25.
 large.visible=g.factor>=9.
 small.visible=tiny
 var a=g.aim-1.
 turn=lerpf(turn,a,1. if snap else 1.-exp(-dt*6.5))
 glass.rotation.y=-.53+turn*.38
 var lit=g.stage>=1 and not tiny
 glass.visible=g.factor>4.
 patch.visible=lit
 patch.position=Vector3(83.*turn,0,-STUD-86)
 patch.rotation.y=turn*.51
 var dest=patch.position+Vector3.UP
 for i in 3:
  var src=glass.position+Vector3(0,0,6) + Vector3(-6,0,0)
  var d=dest-src
  var beam=rays[i]
  beam.visible=lit
  beam.position=(src+dest)*.5
  beam.basis=Basis(Quaternion(Vector3.UP,d.normalized()))*Basis.from_scale(Vector3(10+i*14,d.length()*1.17,10+i*14))
 if not tiny:return
 prints_on_wood.visible=g.aim==1
 for i in 3:
  stamps[i].visible=g.aim==1
  halos[i].material_override=tint("93ffdc" if i<g.seen else LIGHT_COLORS[g.aim])
  signs[i].position.y=2.89+.11*sin(g.elapsed*1.75+i)
 var u=smoothstep(0.,1.,g.opening)
 envelope.visible=g.stage>=4
 envelope.position=letter_pos+Vector3(0,.12*sin(g.elapsed*3.),2.38)*u
 envelope.rotation.x=1.48*(1.-u)
 envelope.rotation.z=.09*u
 for i in dust.size():
  var t=g.elapsed+i*6.
  dust[i].position=trail(g.distance)+Vector3(sin(t*.52)*4.,1.6+sin(t*.36)*1.42,5.-fposmod(t*.96,19.))
