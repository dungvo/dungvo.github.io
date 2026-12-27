extends Node3D
# Three neighbourhoods on the same garden floor. Art and interaction points share anchors.
const Map=preload("res://basin.gd")
const PATHS=[
 [Vector2(-8,4),Vector2(5,-9),Vector2(9,6)],
 [Vector2(-9,-5),Vector2(8,6),Vector2(2,-12)],
 [Vector2(10,3),Vector2(-9,-5),Vector2(1,-11)]
]
const ACTIONS=[
 ["Chạm nấm lam","Chạm nấm hồng","Thắp nấm chúa"],
 ["Lấy phấn tím","Hứng mật","Trả mật"],
 ["Gỡ chỉ","Buộc đuôi","Thả diều"]
]
const TIPS=[
 ["Bấc  “Tìm chiếc nấm viền xanh.”","Đi theo đom đóm tới nấm hồng.","Gọi ánh sáng về cây nấm lớn."],
 ["Mơ  “Mình cần phấn hoa tím.”","Đưa phấn tới nhụy hoa màu cam.","Mang giọt mật về tổ ong."],
 ["Vi  “Chỉ vướng ở cọc bên kia!”","Nối dải lụa vào khung tre.","Chờ đuôi cờ bay ngang rồi thả."]
]
const FINISH=["Đêm nay, nấm sẽ soi lối.","Đàn ong đã bay về tổ.","Diều đã bay qua tường."]
var lamps=[]
var pollens=[]
var bees=[]
var motes=[]
var flags=[]
var kites=[]
var kite_start
var strings=[]
var cloth
var cells=[]
var faces=[]
var ground
var last=[-1,-1,-1]

static func spot(i,j):
 return Map.LOOT[i]+PATHS[i][j]
static func wind(t):
 return .5+.5*sin(t*1.6)

func build(builder,library):
 ground=builder
 for i in 3:
  var center=Map.xyz(Map.LOOT[i])
  var pal=preload("res://explorer.gd").new()
  add_child(pal)
  pal.assemble(library)
  pal.position=center+Vector3(-1.6,0,-1.95)
  ground.oval(Vector3(0,2.,0),Vector3(1.52,.57,1.46),["6bdaf1","f3aa36","be3c4f"][i],0.,pal)
  faces.append(pal)
  ground.board(center+Vector3(0,0,-2.),["Bấc  •  Rừng Nấm Đèn","Mơ  •  Vườn Mật","Vi  •  Đồng Diều"][i])
  var hue=["34736c","9eb431","8bad47"][i]
  ground.oval(center-Vector3.UP*.4,Vector3(49,.78,46),hue)
  var rng=RandomNumberGenerator.new()
  rng.seed=16703+i
  for j in 24:
   var a=TAU*j/24.
   var d=Vector3(cos(a),0,sin(a))
   var foot=center+d*rng.randf_range(16.,21.)
   var h=rng.randf_range(4.,13.8)
   if j%6==0:
    ground.cottage(foot,1.12)
    continue
   if i==0:
    toadstool(foot,h,"663ca5" if j%2 else "19658e",false)
   elif i==1:
    var p=foot+Vector3.UP*h
    ground.blossom(p,"ffb439" if j%2 else "fff4a4",h*.42,true)
    ground.oval(foot+Vector3.UP*h*.54,Vector3(4.8,.24,2.24),"518733",.36)
   else:
    var tip=foot+Vector3.UP*h
    ground.line(foot,tip,.16,"8d5838")
    for n in 4:
     ground.add_form("box",tip+Vector3(.9+n*.53,.12*cos(n+j),0),Vector3(.62,.95-.14*n,.057),["ff6234","ffcd4f","277eb1"][j%3],Vector3(0,0,.27*sin(n+j)))
  for j in 3:
   var location=Map.xyz(spot(i,j))
   var obj=location+Vector3(0,0,-2.7)
   ground.add_form("ring",location+Vector3.UP*.12,Vector3(1.12,.47,1.12),"ffeda4")
   var start=center if j==0 else Map.xyz(spot(i,j-1))
   for n in 9:
    var p=start.lerp(location,n/9.)
    ground.oval(p,Vector3(.79,.069,.59),"cfb181" if i else "69b6a1")
   if i==0:
    toadstool(obj,[3.8,4.65,8.15][j],["359dd4","de6296","774ec2"][j],true)
   elif i==1:
    honey(obj,j)
   else:
    wind_post(obj,j)
 for j in 24:
  motes.append(ground.oval(Vector3.ZERO,Vector3.ONE*.14,"93ffdc",0.,self))
 for j in 5:bee()
 for j in 3:
  var kite=Node3D.new()
  add_child(kite)
  kites.append(kite)
  var tint=["e34937","e9a02d","219695"][j]
  for s in [-1,1]:
   ground.add_form("box",Vector3(.88*s,0,0),Vector3(2.46,3.8,.12),tint if s<0 else "ffcd4f",Vector3(0,0,s*.61),kite)
   ground.line(Vector3(0,2.78,0),Vector3(2.6*s,0,0),.11,"ffe5ae",kite)
   for part in 7:
    ground.add_form("box",Vector3(.8*s+.6*sin(part*.82),-2.7-part*.8,0),Vector3(.34,.96,.15),tint if part%2 else "fff0af",Vector3(0,0,.55*cos(part*.82)),kite)
  strings.append(ground.block(Vector3.ZERO,Vector3.ONE,"fdf3d5",self))

func toadstool(base,h,c,active):
 var tip=base+Vector3.UP*h
 ground.oval(base.lerp(tip,.48),Vector3(.36,1.05,.35)*h,"e4c190")
 ground.oval(tip,Vector3(1.22,.57,1.14)*h,c)
 ground.oval(tip-Vector3.UP*h*.127,Vector3(1.13,.27,1.03)*h,"f1e3be")
 for j in 7:
  var a=TAU*j/7.
  ground.oval(tip+Vector3(cos(a)*.39,.214,sin(a)*.37)*h,Vector3(.17,.067,.18)*h,"ffe4b3")
 if not active:return
 var lamp=Node3D.new()
 add_child(lamp)
 lamps.append(lamp)
 for j in 14:
  var a=TAU*j/14.
  ground.oval(tip+Vector3(cos(a)*.44,-.24,sin(a)*.42)*h,Vector3(.08,.19,.08)*h,"93ffdc",0.,lamp)
 ground.oval(tip,Vector3(1.245,.59,1.16)*h,"73e2d8",0.,lamp)
 ground.oval(base+Vector3(0,h*.35,h*.176),Vector3(.19,.33,.09)*h,"ffeda4",0.,lamp)

func honey(pos,id):
 if id<2:
  var center=pos+Vector3.UP*1.65
  ground.blossom(center,"ca85ef" if id==0 else "ff8847",2.22,true)
  pollens.append(ground.oval(center+Vector3.UP*1.05,Vector3(.53,.8,.53),"ffeda4",0.,self))
  return
 # Woven hive on a fork over the path.
 for side in [-1,1]:
  ground.line(pos+Vector3(5*side,0,0),pos+Vector3(4.4*side,12,0),.36,"814424")
 ground.line(pos+Vector3(-5,11.5,0),pos+Vector3(5,11.5,0),.53,"824c2b")
 for j in 9:
  var w=8.-.28*pow(j-4,2.)
  ground.oval(pos+Vector3.UP*(3.+j),Vector3(w,2.55,w*.85),"dd7e1d" if j%2 else "f5ad2c")
 ground.oval(pos+Vector3(0,4,2.48),Vector3(2.4,2.41,.67),"5b3120")
 for j in 7:
  var a=TAU*j/7.
  cells.append(ground.oval(pos+Vector3(cos(a)*1.49,4.+sin(a)*1.47,2.9),Vector3(.4,.56,.51),"ffeda4",0.,self))

func bee():
 var b=Node3D.new()
 add_child(b)
 ground.oval(Vector3.ZERO,Vector3(1.3,.92,.84),"ed9d1c",0.,b)
 for s in [-1,1]:
  ground.oval(Vector3(s*.24,0,0),Vector3(.21,.91,.85),"4b3025",0.,b)
  ground.oval(Vector3(0,.54,s*.38),Vector3(.62,.22,.98),"d6f7ff",s*.36,b)
 bees.append(b)

func wind_post(p,j):
 if j==2:kite_start=p+Vector3.UP*2.1
 ground.line(p,p+Vector3.UP*5,.22,"80512d")
 var flag=Node3D.new()
 add_child(flag)
 flag.position=p+Vector3.UP*4.94
 flags.append(flag)
 for k in 6:
  ground.block(Vector3(.4+k*.69,0,0),Vector3(.71,1.-k*.1,.09),"ec4337" if k%2 else "ffedc9",flag)
 if j==0:
  for n in 12:ground.oval(p+Vector3.UP*(.42+n*.16),Vector3(1.1,.27,1.1),"ed6945" if n%2 else "fff1ad")
 if j==1:
  cloth=ground.add_form("box",p+Vector3.UP*2.,Vector3(2.51,2.51,.23),"ff8b2e",Vector3(0.,0.,PI*.25),self)

func animate(c):
 var t=c.elapsed
 for i in 3:
  if last[i]!=c.tasks[i]:
   last[i]=c.tasks[i]
   if i==0:
    for j in 3:lamps[j].visible=j<last[i]
   elif i==1:
    for j in 2:pollens[j].visible=j>=last[i]
    for cell in cells:cell.visible=last[1]==3
   else:
    cloth.visible=last[2]<3
    for obj in kites+strings:obj.visible=last[2]==3
  var d=Map.flat(faces[i].position)-c.where()
  if d.length()<22.:faces[i].rotation.y=atan2(d.x,d.y)
  flags[i].rotation.z=-1.1+wind(t)*1.1
  if kites[i].visible:
   var p=kite_start+Vector3(13*sin(t*.5+i*1.8),23.+i*6.+2.*sin(t*.86+i),-6.-i*4.)
   kites[i].position=p
   kites[i].rotation.z=sin(t+i)*.24
   var diff=p-kite_start
   strings[i].transform=Transform3D(Basis(Quaternion(Vector3.UP,diff.normalized()))*Basis.from_scale(Vector3(.059,diff.length(),.059)),kite_start.lerp(p,.5))
 for i in bees.size():
  var a=t*1.45+i*TAU/5.
  bees[i].position=Map.xyz(Map.LOOT[1])+Vector3(7.*cos(a),3.2+1.55*sin(a*3.+i),5.*sin(a)-5.)
  bees[i].rotation.y=-a-PI*.5
  bees[i].visible=last[1]==3 or i<2
 for i in motes.size():
  motes[i].visible=last[0]>0 and c.where().distance_squared_to(Map.LOOT[0])<1800.
  if motes[i].visible:motes[i].position=Map.xyz(Map.LOOT[0])+Vector3(11*cos(i*7.4+t*.11),2.5+1.86*sin(i*3.1+t),11*sin(i*3.1+t*.12))
