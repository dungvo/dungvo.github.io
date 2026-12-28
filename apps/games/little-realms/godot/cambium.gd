extends "res://grove.gd"
const Plan=preload("res://estate.gd")
const Fleet=preload("res://sap_fleet.gd")
const TRAIL=[11.,28.,46.,64.]
const DOCK=Vector3(0,0,-64)
var home=preload("res://orchard.gd").new()
var cells=Fleet.new()
var crowd=[]
var nih
var dew=Node3D.new()
var scar=Node3D.new()
var brook=Node3D.new()
var bloom=Node3D.new()
var signal_disc=Node3D.new()
var dust=[]
var bark=Node3D.new()
var spark=Node3D.new()

static func track(d):
 return Vector3(1.64*sin(d*PI/16.),0.,-d)

func beam(a,b,w,c,parent=null):
 var delta=b-a
 return add_form("box",(a+b)*.5,Vector3(w,delta.length(),w),c,Basis(Quaternion(Vector3.UP,delta.normalized())).get_euler(),parent)

func setup(bank):
 rng.seed=41927
 add_child(home)
 home.build()
 home.scale=Vector3.ONE*100.
 home.position=Vector3(-Plan.SPOTS[20].x,-.0135,-Plan.SPOTS[20].y)*100.
 # This entire village occupies the last 64 centimetres before the root.
 add_child(bark)
 for n in [brook,bloom,signal_disc,dew,scar]:bark.add_child(n)
 add_child(cells)
 cells.position=DOCK
 for i in range(-4,35):
  var c=track(i*2.)
  var b=track(i*2.+2.)
  var a=(b-c).normalized()
  var middle=(b+c)*.5
  add_form("box",middle-Vector3.UP*.51,Vector3(23.,.61,2.31),"76502d")
  add_form("box",middle-Vector3.UP*.22,Vector3(6.8,.39,2.31),"cb8c4d" if i%4 else "d69e59",Vector3(0.,-atan2(a.x,-a.z),0.))
  for k in 6:
   var point_on_road=middle+Vector3(rng.randf_range(-2.9,2.9),-.06,rng.randf_range(-.98,.98))
   oval(point_on_road,Vector3(.38,.16,.21)*rng.randf_range(.42,1.21),"eab673" if k%3 else "ac7446")
  for s in [-1.,1.]:
   var outer=Vector3(3.6*s,.14,0)
   beam(c+outer,b+outer,.44,"825032")
   beam(c+outer+Vector3.UP*.24,b+outer+Vector3.UP*.24,.14,"f6bd54")
   beam(c+outer*1.28,b+outer*1.28,.9,"5f412c")
   beam(c+outer*1.28+Vector3.UP*.07,b+outer*1.28+Vector3.UP*.07,.88,"44d7c7",brook)
   var base=c+outer+Vector3(.46*s,-.3,0)
   if i%6==1:
    beam(base,base+Vector3(0,2.63,0),.14,"763223")
    oval(base+Vector3.UP*2.57,Vector3(.61,.84,.61),"ffcd4f")
    oval(base+Vector3.UP*3.,Vector3(.95,.32,.95),"cd432c")
   for j in 4:
    var p=base+Vector3(s*rng.randf_range(3.1,17.),0,rng.randf_range(-.97,1.))
    var h=rng.randf_range(3.,14.)
    var hue=["346549","468c49","76ad36","a0c84a"][(j+i+4)%4]
    add_form("seed",p+Vector3(0,h*.37,0),Vector3(h*.23,h*1.23,.49),hue,Vector3(.18*sin(h),s*j,s*rng.randf_range(-.32,.69)))
    if j==0 and i%3==0:flower(p,h*.75,["ffecc2","f88856","f57591"][absi(i/3)%3])
    oval(base+Vector3(1.39*s,.12,.34*j),Vector3(.71,1.84,.72),hue,.65*s*cos(j))
   if i%5==0:flower(base+Vector3(s*.76,.06,0),1.63,"f88574")
 for i in 9:
  var d=7.+6.48*i
  var s=1. if i%2==0 else -1.
  cottage(track(d)+Vector3(s*6.1,.14,0),i)
  if i%2 or i==2:
   resident(bank,track(d)+Vector3(s*2.58,0.,0),i,false)
 nih=resident(bank,track(TRAIL[0])+Vector3(-1.54,0,-.53),0,true)
 add_form("ring",Vector3.ZERO,Vector3(1.43,.96,1.43),"ffcd4f",Vector3.ZERO,signal_disc)
 signal_disc.add_child(spark)
 for i in 3:
  var a=i*PI/3.
  oval(Vector3(0.,1.46,0.),Vector3(.23,1.31,.23),"ffed8d",a,spark)
 dew.position=track(TRAIL[1])+Vector3(1.95,.94,-.58)
 oval(Vector3.ZERO,Vector3(1.54,1.94,1.54),"39c6cc",0.,dew)
 oval(Vector3(-.16,.87,0),Vector3(.82,1.21,.81),"70e2df",.35,dew)
 oval(Vector3(-.35,.32,.58),Vector3(.33,.49,.2),"fffbd8",-.48,dew)
 scar.position=track(TRAIL[2])+Vector3(-2.16,.53,-.71)
 oval(Vector3.ZERO,Vector3(2.42,1.69,1.86),"9f3927",.41,scar)
 for k in 6:
  oval(Vector3(.41*cos(k),.81,.49*sin(k)),Vector3(.52,2.4,.58),"f99239" if k%2 else "c2481c",.72*cos(k),scar)
 # An arched root and its tiny mouth surround the real berth of the boat.
 for k in 3:
  var offset=DOCK+Vector3(0,.18,-1.53-k*.56)
  add_form("ring",offset,Vector3(4.6,15.,5.1),"77412d" if k%2 else "99572f",Vector3(PI*.5,0,0))
 add_form("ring",DOCK+Vector3(0,.21,-1.12),Vector3.ONE*4.12,"ffcd4f",Vector3(PI*.5,0,0))
 for i in 11:
  var a=PI*i/10.
  oval(DOCK+Vector3(4.3*cos(a),.21+4.7*sin(a),-.8),Vector3.ONE*.43,"93ffdc")
 for s in [-1.,1.]:
  oval(DOCK+Vector3(4.7*s,.12,-3.8),Vector3(3.4,3.7,16.),"915432",.39*s)
  for y in [1.5,2.6]:flower(DOCK+Vector3(s*3.78,.2,y),y,"ffce5e")
 for i in 23:
  var m=oval(Vector3.ZERO,Vector3.ONE*rng.randf_range(.038,.095),"ffeda4" if i%3 else "fffbd8",0.,bark)
  dust.append(m)
 for g in groups.values():batch(g[0],g[1],g[2])
 groups.clear()
 for n in get_children():
  if n is MultiMeshInstance3D:
   n.visibility_range_end=112.
   n.reparent(bark,false)
 cells.setup(bank)

func flower(p,h,col):
 var top=p+Vector3(.36*cos(h),h,0)
 beam(p,top,h*.043,"427033")
 for i in 6:
  var a=TAU*i/6.
  oval(top+Vector3(cos(a),sin(a),0)*h*.163,Vector3(.34,.197,.09)*h,col,a)
 oval(top+Vector3(0,0,h*.052),Vector3.ONE*h*.19,"ffbe35")

func cottage(p,i):
 var c=["dc5131","218d7d","d97525"][i%3]
 var h=2.97+.99*sin(i)
 oval(p,Vector3(5.,.66,4.32),"8b442c")
 oval(p+Vector3.UP*h*.44,Vector3(3.7,h*1.33,3.3),"ffcd83")
 oval(p+Vector3.UP*h,Vector3(5.,2.11,4.6),c)
 oval(p+Vector3.UP*(h+.66),Vector3(3.32,1.5,3.1),c)
 oval(p+Vector3.UP*(h+1.38),Vector3(.47,.54,.47),"ffd75a")
 oval(p+Vector3(.45,h+1.61,0.),Vector3(1.23,.33,.73),"98c734",.49)
 for j in 7:
  var a=TAU*j/7.
  var n=Vector3(cos(a),0,sin(a))
  oval(p+Vector3.UP*(h+.38)+2.02*n,Vector3(.47,.36,.48),"ffe8af")
 for s in [-1.,1.]:
  var window=p+Vector3(s*1.13,h*.42,1.19)
  oval(window,Vector3(.94,1.,.34),"814832")
  oval(window+Vector3(0,0,.11),Vector3(.71,.7,.31),"ffeda4",0.,bloom)
  beam(window+Vector3(0,.39,.28),window+Vector3(0,-.39,.28),.076,"a75d2d")
  beam(window+Vector3(-.35,0,.28),window+Vector3(.35,0,.28),.076,"a75d2d")
 oval(p+Vector3(0,.43,1.41),Vector3(1.34,2.36,.71),"6d3527")
 oval(p+Vector3(0,.44,1.53),Vector3(1.14,2.16,.71),"2e6d60")

func resident(bank,at,i,guide):
 var npc=preload("res://explorer.gd").new()
 bark.add_child(npc)
 npc.assemble(bank)
 npc.rotation.y=PI
 npc.position=at
 npc.scale=Vector3.ONE*(1. if guide else .79)
 oval(Vector3(0,.284,0),Vector3(1.37,.163,1.19),"f69029" if guide else "ffde82",0.,npc.head)
 oval(Vector3(0,.39,0),Vector3(.81,.53,.76),"db4830" if guide else "239b87",0.,npc.head)
 oval(Vector3(.14,.69,0),Vector3(.57,.135,.33),"a1e962",.53,npc.head)
 crowd.append([npc,at,i])
 return npc

func life(t,dt,growth,goal,large):
 home.animate({},t)
 home.canopy(growth)
 if not bark.visible:return
 brook.visible=growth>0.
 bloom.visible=brook.visible
 scar.visible=not brook.visible
 signal_disc.visible=goal>=0 and not large
 if signal_disc.visible:
  signal_disc.position=track(goal)+Vector3.UP*(.117+.055*sin(2.8*t))
  signal_disc.rotation.y=t*1.46
 dew.position.y=1.21+.21*sin(t*1.86)
 for a in crowd:
  var villager=a[0]
  var at=a[1]
  var s=sin(t*1.4+a[2])
  var party=brook.visible and villager!=nih
  if villager==nih:continue
  villager.position=at+Vector3(0,.27*absf(s),.81*s) if party else at
  villager.animate(dt,Vector3.ZERO,true)
  villager.parts[-1][3].rotation.z=-2.31-.52*sin(t*5.7) if brook.visible or villager==nih else -.21
 for i in dust.size():
  dust[i].position=Vector3(4.6*sin(i+1.7*t*.35),2.64+1.95*sin(i*5.+t),2.-i*3.+cos(t*.57+i))
