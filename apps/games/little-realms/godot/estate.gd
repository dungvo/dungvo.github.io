extends RefCounted
# Metres in plan view. Physical obstacles and walking routes read the same footprints.
const U=36.
const TINY=U/100.
const NURSERY=Rect2(1.,-12.,5.8,6.)
const LAKE=Vector2(14.,5.46)
const CAR=Vector2(-14.44,.63)
const BIKE=Vector2(-10.57,1.64)
const PLANTS=["Hoa giấy","Cam","Cây bóng mát","Vú sữa","Khế","Mận","Ổi","Mít","Chuối"]
const FRUIT=[[ -16.,-25.96,3],[-11.05,-25.96,4],[-6.1,-25.96,1],[-1.15,-25.96,5],[3.8,-25.96,6],[8.75,-25.96,8],[-16.,-21.66,8],[-11.05,-23.71,6],[-5.7,-23.48,1],[-1.15,-21.66,4],[3.8,-22.95,7],[8.75,-21.66,5],[15.,-25.,7],[12.4,-23.18,3],[16.64,-22.9,8]]
const BONSAI=[[-10.88,-3.35],[-3.12,-3.09],[-10.5,5.08],[-3.5,5.08],[7.95,-3.42],[13.95,-3.42]]
const DESK=Vector2(3.88,-11.26)
const SEAT=Vector2(3.88,-10.27)
const CLIMB=[ [Vector2(3.88,-9.38),SEAT,.45,DESK,.745,Vector2(1.84,.82)], [Vector2(-11.5,-8.35),Vector2(-11.5,-9.5),.48,Vector2(-11.5,-9.5),.48,Vector2(1.85,.86)], [Vector2(-1.14,-9.05),Vector2(-1.43,-8.327),.464,Vector2(-1.43,-7.6),.78,Vector2(2.52,1.06)] ]
const VIEW=[.18,.19,.134,.055,.133,.086,.13,.084,.165,.18,.28,.12,.21,.71,1.33,.23,1.38,1.32,1.21,.41,.036]
static func indoors(p):
 return HOUSE.has_point(p) or NURSERY.has_point(p)

const LAND=Rect2(-20,-29,40,50)
const HOUSE=Rect2(-15,-18,16,12)
const PORCH=Rect2(-15.7,-18.65,17.4,14.6)
const SHADE=Rect2(8,-11,6,6)
const START=Vector2(-7,5.8)
const TRELLIS=[-14.7,-9.25,-4.75,.7]
const POST_Z=-4.6
const POST_WIDTH=.28
const POST_BASE=.41
const POT_WIDTH=.51
const POT_FOOT=.45
const PORCH_POTS=[-13.45,-10.4,-3.8,-1.1]
const HALL_POTS=[-8.24,-5.76]
const TV_POTS=[-13.49,-9.6]
const HUMAN_RADIUS=.265
const TINY_RADIUS=.0046
const GATE_Z=20.82
const VILLAGE=Vector2(-11.,-89.)
const COTTAGE_RADIUS=2.45

static func cottage_center(index):
 return VILLAGE+Vector2.from_angle(deg_to_rad(136.+index*268./7.))*19.5

static func port_house(side,index):
 return Vector2(98.+index*8.,-23.+21.*side)

static func port_size(index):
 return .84+float(index%3)*.23

static func cottage_size(index):
 return 1.36 if index%2 else 1.

static func court_pot(side,index):
 return Vector2(-7.+side*(2.55+.069*sin(index)),-2.68+index*1.49)

static func border_shrub(side,index):
 return Vector2(-7.+side*((5.26 if index<18 else 2.06)+.21*sin(index*.73)),-3.95+index*.57)
const TILE=Vector2(.81,.835)
const DRIVE=Vector2(-7.,-5.56)
const DECK=Rect2(-15.32,-6.,16.64,1.75)
const TREAD=.027
const RISE=.003
const STEPS=4
const ROOT_BASES=[Vector2(-112.,31.),Vector2(-96.,-147.)]
const ROOT_SPREAD=Vector2(13.,8.)
const ROOT_RADIUS=1.18
const TRUNK_RADIUS=5.5

static func deck_height(point):
 if not DECK.has_point(point):return 0.
 var edge=minf(minf(point.x-DECK.position.x,DECK.end.x-point.x),minf(point.y-DECK.position.y,DECK.end.y-point.y))
 return RISE*minf(STEPS,1.+floorf(edge/TREAD))

static func root_tip(index):
 return Vector2.from_angle(index*TAU/9.)*ROOT_SPREAD

static func root_bounds(base):
 var half=ROOT_SPREAD+Vector2.ONE*ROOT_RADIUS
 return Rect2(base-half,half*2.)

static func paved(point):
 var cell=(point-DRIVE)/TILE
 var row=roundi(cell.y)
 var count=6 if row<14 else 2
 return row>=0 and row<32 and absf(cell.x)<count and (cell.x<3. or row>=12)
const ROOMS=["Sân trước","Phòng khách","Bếp và bàn ăn","Phòng ngủ","Phòng tắm","Phòng nghiên cứu","Vườn cam","Chòi gỗ","Cổng nhà","Hiên trước","Vườn tí hon","Lối sau nhà","Phòng của bé","Thành Kiến","Trái ổi hồng","Ao hoa súng","Cống khóa","Khế sao","Bến Mít","Trạm Kiến","Cổ thụ"]
const SPOTS=[START,Vector2(-11.5,-8.35),Vector2(-1.14,-9.05),Vector2(-11.45,-13.7),Vector2(-4.22,-12.95),Vector2(-2.25,-15.04),Vector2(-7,-21.7),Vector2(11,-6.5),Vector2(-7,18.8),Vector2(-7,-4),Vector2(0,2.9),Vector2(-7,-19.1),CLIMB[0][0],Vector2(3.8,-21.32),Vector2(-11.05,-22.54),Vector2(14.,9.32),Vector2(-2.18,-12.77),Vector2(-1.15,-20.33),Vector2(15.,-23.45),Vector2(13.7,-15.67),Vector2(-15.20,-24.56)]
const FACE=[0.,0.,.498,0.,-1.34,.14,-.52,0.,3.14159,0.,0.,3.14159,0.,0.,0.,0.,0.,0.,0.,0.,-.035]
const FLAGS=["tv","kettle","cool","rain","study","orange","lantern"]
const ON=["Mở TV","Đun nước","Bật máy lạnh","Mở vòi sen","Soi mẫu lá","Hái cam","Thắp đèn"]
const OFF=["Tắt TV","Tắt bếp","Tắt máy lạnh","Khóa vòi sen","Cất mẫu lá","Xem quả cam","Tắt đèn"]
const EFFECT=["Phim về cánh rừng đang chiếu.","Ấm nước đang tỏa hơi.","Máy lạnh đang chạy ở 25 °C.","Nước chảy từ vòi sen.","Nhìn kìa, gân lá như một dòng sông!","Một quả cam chín trong ba lô.","Đèn trong chòi đã sáng."]
const DOORS=[[-7.,-6.,2.5,0],[-7.,-18.,1.9,0],[-8.6,-9.,4.3,1],[-5.4,-9.,3.8,1],[-8.6,-13.8,1.7,1],[-5.4,-13.27,1.55,1],[-5.4,-15.85,1.65,1],[1.,-7.5,1.64,1]]
static var walls=[]
static var windows=[]
static var solids=[]
static var trees=[]
static var beds=[]
static var bed_bins={}
const TREE_HEIGHT=[0.,0.,0.,5.2,3.43,4.1,3.17,5.87,3.63]
const BED_SIDES=32
const BED_CAP=.5
static var lanes=null
static var hash_bins={}

static func pot(point,size):
 var width=POT_WIDTH*size
 solid(point.x,point.y,width,width,.83*size,true,false,(POT_WIDTH-POT_FOOT)*size*.5,Vector2(.295,.385)*size)

static func solid(x,z,w,d,h,round_base=false,route_only=false,foot_inset=0.,camera_rim=Vector2.ZERO):
 var rect=Rect2(x-w*.5,z-d*.5,w,d)
 var obj=[rect,h,round_base,foot_inset,camera_rim]
 solids.append(obj)
 if route_only:return
 var lo=(rect.position-Vector2.ONE*.45).floor()
 var hi=(rect.end+Vector2.ONE*.45).floor()
 for j in range(int(lo.y),int(hi.y)+1):
  for i in range(int(lo.x),int(hi.x)+1):
   var k=Vector2i(i,j)
   if not hash_bins.has(k):hash_bins[k]=[]
   hash_bins[k].append(obj)

static func wall(x,z,w,d):
 walls.append(Rect2(x-w*.5,z-d*.5,w,d))
 solid(x,z,w,d,3.6)

static func opening(x,z,w,side=false):
 windows.append([x,z,w,side])
 solid(x,z,.16 if side else w,w if side else .16,3.6)

static func trunk_width(kind):
 return .43 if kind<3 else (.47 if kind==7 else .32)

static func bed(center,size,rise,color):
 var patch=[center,size,rise,color]
 beds.append(patch)
 var start_cell=Vector2i((center-size*.5).floor())
 var end_cell=Vector2i((center+size*.5).floor())
 for row in range(start_cell.y,end_cell.y+1):
  for column in range(start_cell.x,end_cell.x+1):
   var cell=Vector2i(column,row)
   if not bed_bins.has(cell):bed_bins[cell]=[]
   bed_bins[cell].append(patch)

static func tree_ground(point):
 var height=0.
 for patch in bed_bins.get(Vector2i(point.floor()),[]):
  var offset=(point-patch[0])*2./patch[1]
  if offset.length_squared()>1.:continue
  var half_angle=PI/BED_SIDES
  var radius=offset.length()*cos(fposmod(offset.angle(),2.*half_angle)-half_angle)/cos(half_angle)
  height=maxf(height,patch[2]*clampf((1.-radius)/(1.-BED_CAP),0.,1.))
 return height

static func tree(x,z,kind):
 trees.append([x,z,kind])
 var width=maxf(.42,trunk_width(kind))
 solid(x,z,width,width,3.6,true,false,(width-trunk_width(kind))*.5)
 var center=Vector2(x,z)
 if kind<3:
  bed(center+Vector2(.3,.3),Vector2(4.2,3.7),.002,"619044")
  bed(center,Vector2(2.36,2.2),.005,"567a39")
 else:
  bed(center,Vector2(.93,.81)*TREE_HEIGHT[kind],.002,"669140")
  bed(center,Vector2(1.98,1.75),.005,"876538")

static func prepare():
 if not walls.is_empty():return
 for base in ROOT_BASES:
  var roots=root_bounds(base)
  solid(base.x/U,base.y/U,roots.size.x/U,roots.size.y/U,42./U,false,true)
 for column in PORCH_POTS:pot(Vector2(column,-5.42),1.18)
 for column in HALL_POTS:pot(Vector2(column,-11.62),.91)
 for column in TV_POTS:pot(Vector2(column,-11.47),1.53)
 for side in [-1.,1.]:
  for index in 5:pot(court_pot(side,index),.73)
  for index in 40:
   if side>0 and index<=18:continue
   var bush=border_shrub(side,index)
   solid(bush.x,bush.y,.79,.79,.58,true)
  solid(-7.+side*2.,GATE_Z,.44,.44,2.1)
 solid(-7.,GATE_Z-.035,3.98,.29,2.)
 for index in 8:
  var center=cottage_center(index)/U
  var width=COTTAGE_RADIUS*2.*cottage_size(index)/U
  solid(center.x,center.y,width,width,5.2*cottage_size(index)/U,true)
 for index in 6:
  solid(13.1+.43*sin(index),2.28-.22*index,2.35-.165*index,1.45,.565+index*.204)
  for side in [-1.,1.]:
   var center=port_house(side,index)/U
   var width=COTTAGE_RADIUS*2.*port_size(index)/U
   solid(center.x,center.y,width,width,.15,true)
 for z in [-6.,-18.]:
  var gap=1.25 if z==-6. else .95
  for s in [-1.,1.]:
   var x=-7.+4.8*s
   wall(-7.+s*(gap+3.15)*.5,z,3.15-gap,.19)
   opening(x,z,3.3)
   wall(-7.+s*7.225,z,1.55,.19)
 for x in [-15.,1.]:
  if x==1.:
   opening(x,-16.3,2.25,true)
   for span in [[-18.,-17.425],[-15.175,-8.32],[-6.68,-6.]]:wall(x,(span[0]+span[1])*.5,.19,span[1]-span[0])
   continue
  for z in [-9.,-16.3]:
   opening(x,z,2.25,true)
  for ends in [[-18.,-17.425],[-15.175,-10.125],[-7.875,-6.]]:
   wall(x,(ends[0]+ends[1])*.5,.19,ends[1]-ends[0])
 for x in [-8.6,-5.4]:
  var at=-6.
  for door in DOORS:
   if door[3]!=1 or door[0]!=x:continue
   var edge=door[1]+door[2]*.5
   wall(x,(at+edge)*.5,.15,at-edge)
   at=edge-door[2]
  wall(x,(at-18.)*.5,.15,at+18.)
 for x in [-11.8,-2.2]:wall(x,-12.,6.4,.16)
 wall(-2.2,-14.55,6.4,.16)
 for z in [-12.,-6.]:
  wall(1.76,z,1.52,.19)
  opening(3.9,z,2.76)
  wall(6.04,z,1.52,.19)
 wall(6.8,-9.,.19,6.)
 for point in BONSAI:solid(point[0],point[1],.91,.71,.94)
 for k in 12:
  var a=TAU*k/12.
  solid(LAKE.x+2.03*cos(a),LAKE.y+2.08*sin(a),2.35,2.43,.28)
 solid(LAKE.x,LAKE.y,3.2,3.2,.2)
 for k in 10:
  var q=brook(k)
  solid(q.x,q.y,1.71,1.34,.3)
 # Beds, sofas, work surfaces, dining chairs and freestanding units.
 for box in [
  [2.04,-10.21,1.23,2.61,.82],[DESK.x,DESK.y,1.84,.82,.745],[SEAT.x,SEAT.y,.47,.45,.66],
  [6.22,-10.31,.72,2.79,2.1],[5.84,-6.56,1.46,.63,.72],
  [CAR.x,CAR.y,2.07,4.34,1.52],[BIKE.x,BIKE.y,.87,1.98,1.14],
  [-5.9,-22.2,1.35,.91,.57],[3.8,-22.28,1.34,.94,.51],
  [-11.55,-11.5,3.1,.61,.72],[-14.15,-9.1,1.04,3.4,1.1],
  [-11.72,-9.5,1.85,.86,.47],[-10.9,-6.75,3.15,1.0,1.],
  [-2.15,-11.48,5.95,.84,1.], [.46,-10.,.83,2.8,1.],
  [-4.55,-11.32,1.02,1.04,2.22],[-2.15,-7.6,2.56,1.94,1.02],
  [-11.45,-16.14,2.35,2.95,1.22],[-14.36,-13.9,.95,3.1,2.62],
  [-13.17,-16.87,.76,.75,.7],[-9.74,-16.87,.76,.75,.7],
  [-3.83,-14.04,1.75,.61,.91],[-1.42,-14.04,.74,.72,1.1],
  [.12,-13.25,1.38,2.18,.5],[-2.55,-17.38,4.6,.91,1.],
  [.41,-16.15,.78,2.78,2.6],[-3.94,-16.41,.78,.7,1.3],
  [11.,-8.25,1.88,1.05,.85],[11.,-9.66,3.8,.6,.78],
  [8.65,-8.,.6,3.32,.86],[13.35,-8.,.6,3.32,.86],
  [-13.6,4.5,3.5,.74,.76],[-12.85,-5.42,2.68,.56,.9],
  [-17.,9.,2.3,6.,.5],[15.8,-17.,2.7,7.,.48],
  [11.6,-17.,2.7,7.,.48]]:
  solid(box[0],box[1],box[2],box[3],box[4])
 for column in TRELLIS:solid(column,POST_Z,POST_BASE,POST_BASE,3.45,false,false,(POST_BASE-POST_WIDTH)*.5)
 for door in DOORS:
  for side in [-1.,1.]:
   var jamb=Vector2(door[0],door[1])
   jamb[door[3]]+=side*door[2]*.5
   solid(jamb.x,jamb.y,.15 if door[3]==0 else .26,.26 if door[3]==0 else .15,2.56)
 for x in [8.45,13.55]:
  for z in [-10.55,-5.45]:solid(x,z,.33,.33,3.)
 for t in FRUIT:tree(t[0],t[1],t[2])
 for x in [-18.,18.]:
  for i in 6:tree(x,-18.+i*6.36,2 if i%2==0 else 0)
 for x in [-14.,-1.5,5.,12.]:tree(x,16.6,2)
 for t in [[-12.,7.5],[5.83,9.65],[8.62,2.5],[17.,12.13],[-17.1,-1.],[5.2,-15.5]]:
  tree(t[0],t[1],0)

static func brook(i):
 return Vector2(15.43+.44*i+.64*sin(i*.71),3.2-.84*i)

static func closest_tree(p):
 var found=-1
 var d=2.3
 for t in FRUIT:
  var dist=p.distance_to(Vector2(t[0],t[1]))
  if dist<d:
   found=t[2]
   d=dist
 return found

static func region(p):
 if NURSERY.has_point(p):return 13
 for i in [17,18,19,20]:
  if p.distance_squared_to(SPOTS[i])<1.55:return i+1
 if p.distance_to(LAKE)<5.6:return 16
 if p.distance_to(SPOTS[13])<1.94:return 14
 if p.distance_to(SPOTS[14])<1.36:return 15
 if HOUSE.has_point(p):
  if p.x< -8.6:return 1 if p.y> -12. else 3
  if p.x> -5.4:return 2 if p.y> -12. else (4 if p.y> -14.55 else 5)
  return 12
 if SHADE.has_point(p):return 7
 if p.y< -20.:return 6
 if p.y< -18.:return 11
 if p.y>16. and absf(p.x+7.)<4.:return 8
 if p.y< -4. and p.x> -15. and p.x<1.:return 9
 return 0

static func name_at(q):
 var id=region(q/U)
 if id==12:return "Sảnh giữa"
 if id>=13:return ROOMS[id-1]
 if id==6:
  var plant=closest_tree(q/U)
  if plant>=0 and plant!=1:return "Vườn "+PLANTS[plant].to_lower()
 if q.x>9.*U and q.y< -13.*U and q.y> -21.*U:return "Luống củ mì"
 if id==0 and q.y< -190.:return "Vườn bên nhà"
 return ROOMS[id]

static func overlaps(point,obj,radius,footprint=true):
 if radius<.04 and footprint:radius-=obj[3]
 if obj[2]:return obj[0].get_center().distance_squared_to(point)<pow(obj[0].size.x*.5+radius,2.)
 return obj[0].grow(radius).has_point(point)

static func intersects_path(start,end,obj,radius):
 if not obj[2]:return crosses(start,end,obj[0].grow(radius-obj[3] if radius<.04 else radius))
 var center=obj[0].get_center()
 return overlaps(Geometry2D.get_closest_point_to_segment(center,start,end),obj,radius)

static func swept(start,end,big,flying=false):
 if start==end:return true
 prepare()
 var radius=.016 if flying else (HUMAN_RADIUS if big else TINY_RADIUS)
 var low=Vector2i(start.min(end).floor())
 var high=Vector2i(start.max(end).floor())
 for row in range(low.y,high.y+1):
  for column in range(low.x,high.x+1):
   for obj in hash_bins.get(Vector2i(column,row),[]):
    if flying and obj[1]<=.31:continue
    if intersects_path(start,end,obj,radius):return false
 return true

static func permits(p,big,margin=0.):
 prepare()
 var r=(HUMAN_RADIUS if big else TINY_RADIUS)+margin
 if not LAND.grow(-r).has_point(p):return false
 for obj in hash_bins.get(Vector2i(p.floor()),[]):
  if overlaps(p,obj,r):return false
 return true

# Low banks can be crossed in flight. Closed doors, structures and perimeter always block.
static func flyable(p):
 prepare()
 if not LAND.grow(-.08).has_point(p):return false
 for obj in hash_bins.get(Vector2i(p.floor()),[]):
  if obj[1]>.31 and overlaps(p,obj,.016):return false
 return true

static func over_water(p):
 if p.distance_squared_to(LAKE)<13.:return true
 if p.x<14. or p.y< -5. or p.y>4.7:return false
 for i in 10:
  if p.distance_squared_to(brook(i))<1.86:return true
 return false

static func ray_blocked(p,h,margin=.12):
 prepare()
 if absf(p.y+4.62)<1.33+margin and absf(h-3.11)<.22+margin and absf(p.x+7.)>2.9-margin and absf(p.x+7.)<8.2+margin:return true
 if not LAND.grow(-.08).has_point(p) and h<1.94:return true
 if (PORCH.has_point(p) or NURSERY.grow(.32).has_point(p)) and h>3.06:return true
 if SHADE.grow(.5).has_point(p) and h>2.49:return true
 for obj in hash_bins.get(Vector2i(p.floor()),[]):
  # Collision for feet must use the pot base; camera at the ceramic
  # rim needs its wider rendered diameter (same dimensions as flowerpot).
  var rim=obj[4]
  var at_rim=rim!=Vector2.ZERO and h>=rim.x-margin and h<=rim.y+margin
  if h<obj[1]+margin and overlaps(p,obj,margin,not at_rim):return true
 for door in DOORS:
  if h<2.5:continue
  var q=p-Vector2(door[0],door[1])
  if absf(q[door[3]])<door[2]*.5 and absf(q[1-door[3]])<.18:return true
 return false

# The central pool has its own fine-grained graph. Arterial routes keep clear of it.
static func safe(p,big):
 if Rect2(-4.66,-2.16,9.32,3.05).has_point(p) or not permits(p,big,.002):return false
 for base in ROOT_BASES:
  if root_bounds(base).grow((HUMAN_RADIUS+.002)*U).has_point(p*U):return false
 for obj in hash_bins.get(Vector2i(p.floor()),[]):
  if obj[2] and overlaps(p,obj,HUMAN_RADIUS+.026):return false
 return true

static func grid():
 if lanes!=null:return lanes
 var g=AStarGrid2D.new()
 g.region=Rect2i(-80,-116,161,201)
 g.cell_size=Vector2.ONE*.25
 g.diagonal_mode=AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
 g.update()
 for x in range(g.region.position.x,g.region.end.x):
  for z in range(g.region.position.y,g.region.end.y):
   if not safe(Vector2(x,z)*g.cell_size,true):g.set_point_solid(Vector2i(x,z))
 lanes=g
 return g

# Segment versus the whole expanded footprint. Sampling misses thin partition walls.
static func crosses(a,b,r):
 if not Rect2(a,b-a).abs().grow(.0001).intersects(r):return false
 var t0=0.
 var t1=1.
 for i in 2:
  var span=b[i]-a[i]
  if absf(span)<.00001:
   if a[i]<r.position[i] or a[i]>r.end[i]:return false
  else:
   var u=(r.position[i]-a[i])/span
   var v=(r.end[i]-a[i])/span
   t0=maxf(t0,minf(u,v))
   t1=minf(t1,maxf(u,v))
   if t0>t1:return false
 return true

static func sight(a,b,big):
 if crosses(a,b,Rect2(-4.66,-2.16,9.32,3.05)):return false
 var radius=HUMAN_RADIUS if big else TINY_RADIUS
 var bounds=Rect2(a,b-a).abs().grow(radius+.0001)
 for ob in solids:
  if bounds.intersects(ob[0]) and intersects_path(a,b,ob,radius):return false
 return true

static func anchor(p,big,g):
 var home=Vector2i((p/g.cell_size).round())
 for r in 9:
  for x in range(-r,r+1):
   for z in range(-r,r+1):
    var k=home+Vector2i(x,z)
    if g.is_in_boundsv(k) and not g.is_point_solid(k) and sight(p,Vector2(k)*g.cell_size,big):return k
 return Vector2i(99,99)

static func walk(start,end,big):
 prepare()
 var a=start/U
 var b=end/U
 if sight(a,b,big):return [end]
 var g=grid()
 var first=anchor(a,big,g)
 var last=anchor(b,big,g)
 if first.x==99 or last.x==99:return []
 var path=g.get_point_path(first,last)
 if path.is_empty():return []
 var current=a
 var points=[]
 var k=0
 while k<path.size() and not sight(current,b,big):
  var next=path.size()-1
  while next>=k and not sight(current,path[next],big):next-=1
  if next<k:return []
  current=path[next]
  points.append(current*U)
  k=next+1
 points.append(end)
 return points
