extends RefCounted
# Metres in plan view. Physical obstacles and walking routes read the same footprints.
const U=36.
const LAND=Rect2(-20,-29,40,50)
const HOUSE=Rect2(-15,-18,16,12)
const PORCH=Rect2(-15.7,-18.65,17.4,14.6)
const SHADE=Rect2(8,-11,6,6)
const START=Vector2(-7,5.8)
const ROOMS=["Sân trước","Phòng khách","Bếp và bàn ăn","Phòng ngủ","Phòng tắm","Phòng nghiên cứu","Vườn cam","Chòi gỗ","Cổng nhà","Hiên trước","Vườn tí hon","Lối sau nhà"]
const SPOTS=[START,Vector2(-11.5,-8.35),Vector2(-1.14,-9.05),Vector2(-11.45,-13.7),Vector2(-4.22,-12.95),Vector2(-2.25,-15.04),Vector2(-7,-21.7),Vector2(11,-6.5),Vector2(-7,18.8),Vector2(-7,-4),Vector2(0,2.9),Vector2(-7,-19.1)]
const FACE=[0.,0.,.498,0.,-1.34,.14,-.52,0.,3.14159,0.,0.,3.14159]
const FLAGS=["tv","kettle","cool","rain","study","orange","lantern"]
const ON=["Mở TV","Đun nước","Bật máy lạnh","Mở vòi sen","Soi mẫu lá","Hái cam","Thắp đèn"]
const OFF=["Tắt TV","Tắt bếp","Tắt máy lạnh","Khóa vòi sen","Cất mẫu lá","Xem quả cam","Tắt đèn"]
const EFFECT=["Phim về cánh rừng đang chiếu.","Ấm nước đang tỏa hơi.","Máy lạnh đang chạy ở 25 °C.","Nước chảy từ vòi sen.","Nhìn kìa, gân lá như một dòng sông!","Một quả cam chín trong ba lô.","Đèn trong chòi đã sáng."]
const DOORS=[[-7.,-6.,2.5,0],[-7.,-18.,1.9,0],[-8.6,-9.,4.3,1],[-5.4,-9.,3.8,1],[-8.6,-13.8,1.7,1],[-5.4,-13.27,1.55,1],[-5.4,-15.85,1.65,1]]
static var walls=[]
static var windows=[]
static var solids=[]
static var trees=[]
static var lanes=null
static var hash_bins={}

static func solid(x,z,w,d,h):
 var rect=Rect2(x-w*.5,z-d*.5,w,d)
 var obj=[rect,h]
 solids.append(obj)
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

static func tree(x,z,kind):
 trees.append([x,z,kind])
 solid(x,z,.42,.42,3.6)

static func prepare():
 if not walls.is_empty():return
 for z in [-6.,-18.]:
  var gap=1.25 if z==-6. else .95
  for s in [-1.,1.]:
   var x=-7.+4.8*s
   wall(-7.+s*(gap+3.15)*.5,z,3.15-gap,.19)
   opening(x,z,3.3)
   wall(-7.+s*7.225,z,1.55,.19)
 for x in [-15.,1.]:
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
 # Beds, sofas, work surfaces, dining chairs and freestanding units.
 for box in [
  [-11.55,-11.5,3.1,.61,.72],[-14.15,-9.1,1.04,3.4,1.1],
  [-11.72,-9.5,1.85,.86,.47],[-10.9,-6.75,3.15,1.0,1.],
  [-2.15,-11.48,5.95,.84,1.], [.46,-10.,.83,2.8,1.],
  [-4.55,-11.32,1.02,1.04,2.22],[-2.15,-7.6,3.,1.94,1.02],
  [-11.45,-16.14,2.35,2.95,1.22],[-14.36,-13.9,.95,3.1,2.62],
  [-13.17,-16.87,.76,.75,.7],[-9.74,-16.87,.76,.75,.7],
  [-3.83,-14.04,1.75,.61,.91],[-1.42,-14.04,.74,.72,1.1],
  [.12,-13.25,1.38,2.18,.5],[-2.55,-17.38,4.6,.91,1.],
  [.41,-16.15,.78,2.78,2.6],[-3.94,-16.41,.78,.7,1.3],
  [11.,-8.25,1.88,1.05,.85],[11.,-9.66,3.8,.6,.78],
  [8.65,-8.,.52,3.3,.86],[13.35,-8.,.52,3.3,.86],
  [-13.6,4.5,3.5,.74,.76],[-12.85,-5.42,2.68,.56,.9],
  [-17.,9.,2.3,6.,.5],[15.8,-17.,2.7,7.,.48],
  [11.6,-17.,2.7,7.,.48]]:
  solid(box[0],box[1],box[2],box[3],box[4])
 for x in [-14.7,-9.25,-4.75,.7]:solid(x,-4.6,.28,.28,3.45)
 for x in [8.45,13.55]:
  for z in [-10.55,-5.45]:solid(x,z,.27,.27,3.)
 for j in 2:
  for i in 6:tree(-16.+i*4.95,-25.96+j*4.3,1)
 for x in [-18.,18.]:
  for i in 6:tree(x,-18.+i*6.36,2 if i%2==0 else 0)
 for x in [-14.,-1.5,5.,12.]:tree(x,16.6,2)
 for t in [[-12.,7.5],[6.3,8.2],[9.4,2.5],[15.,10.],[-16.7,-1.],[6.,-13.3],[15.,-25.]]:
  tree(t[0],t[1],0)

static func region(p):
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
 if id==0 and q.y< -190.:return "Vườn bên nhà"
 return ROOMS[id]

static func permits(p,big):
 prepare()
 var r=.265 if big else .009
 if not LAND.grow(-r).has_point(p):return false
 for obj in hash_bins.get(Vector2i(p.floor()),[]):
  if obj[0].grow(r).has_point(p):return false
 return true

static func ray_blocked(p,h):
 if not LAND.grow(-.08).has_point(p) and h<1.94:return true
 if PORCH.has_point(p) and h>3.06:return true
 if SHADE.grow(.5).has_point(p) and h>2.49:return true
 for obj in hash_bins.get(Vector2i(p.floor()),[]):
  if h<obj[1]+.16 and obj[0].grow(.12).has_point(p):return true
 for door in DOORS:
  if h<2.5:continue
  var q=p-Vector2(door[0],door[1])
  if absf(q[door[3]])<door[2]*.5 and absf(q[1-door[3]])<.18:return true
 return false

# The central pool has its own fine-grained graph. Arterial routes keep clear of it.
static func safe(p,big):
 return not Rect2(-4.66,-2.16,9.32,3.05).has_point(p) and permits(p,big)

static func grid():
 if lanes!=null:return lanes
 var g=AStarGrid2D.new()
 g.region=Rect2i(-40,-58,81,101)
 g.cell_size=Vector2.ONE*.5
 g.diagonal_mode=AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
 g.update()
 for x in range(-40,41):
  for z in range(-58,43):
   if not safe(Vector2(x,z)*.5,true):g.set_point_solid(Vector2i(x,z))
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
 var radius=.266 if big else .01
 for ob in solids:
  if crosses(a,b,ob[0].grow(radius)):return false
 return true

static func anchor(p,big,g):
 var home=Vector2i((p*2.).round())
 for r in 5:
  for x in range(-r,r+1):
   for z in range(-r,r+1):
    var k=home+Vector2i(x,z)
    if g.is_in_boundsv(k) and not g.is_point_solid(k) and sight(p,Vector2(k)*.5,big):return k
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
