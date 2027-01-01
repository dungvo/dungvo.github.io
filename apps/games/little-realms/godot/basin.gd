extends RefCounted
const Home=preload("res://estate.gd")
static func little(p):
 return p.x>=WEST and p.x<=EAST and p.y>=NORTH and p.y<=SOUTH
static func mark(id):
 return PINS[id] if id<PINS.size() else Home.SPOTS[id-PINS.size()]*Home.U
static func tag(id):
 return NAMES[id] if id<PINS.size() else Home.ROOMS[id-PINS.size()]
# All scene geometry, footsteps, map pins and saved positions use these x,z coordinates.
const WEST=-158.
const EAST=158.
const NORTH=-180.
const SOUTH=142.
const WALL=Rect2(33,-67,125,88)
const PIPE=Rect2(54,-68,12,90)
const CROSS=Rect2(60,-29,38,12)
const PORT=Rect2(94,-48,51,50)
const LOTUS=-66.
const SITES=[Vector2(-42,91),Vector2(-112,43),Vector2(118,73),Vector2(-94,118),Vector2.ZERO,Vector2(-11,-89),Vector2(-96,-135)]
const NAMES=["Hiên gỗ","Rễ cổ thụ","Bờ lá rách","Sân gạch","Cuống lá","Thanh Diệp","Tán lá cao","Cửa cống","Xóm Lân Tinh","Guồng nước","Lối sen","Bến của Hạ","Kho chỉ","Cửa bên kia","Rừng Nấm Đèn","Vườn Mật","Đồng Diều"]
const MOUTH=Vector2(60,26)
const FORK=Vector2(60,-23)
const PEARL=Vector2(116,-32)
const WHEEL=Vector2(132,-10)
const EXIT=Vector2(60,-72)
const FERRY=Vector2(0,-54)
const STORE=Vector2(0,78)
const LOOT=[Vector2(-130,-74),Vector2(124,116),Vector2(112,-144)]
const PINS=[SITES[0],SITES[1],SITES[2],SITES[3],SITES[4],SITES[5],SITES[6],MOUTH,PEARL,WHEEL,Vector2(LOTUS,3),FERRY,STORE,EXIT,LOOT[0],LOOT[1],LOOT[2]]
const MEETING=11
const HUBS=[MOUTH,EXIT,FORK,Vector2(101,-23),Vector2(60,16),Vector2(60,-62),Vector2(24,30),Vector2(24,-76),Vector2(LOTUS,3),Vector2(LOTUS,-49),Vector2(0,5),FERRY,Vector2(-11,-57),Vector2(-47,-55),Vector2(-48,-123),Vector2(23,-123)]

static func flat(p):
 return Vector2(p.x,p.z)
static func xyz(p,h=0.):
 return Vector3(p.x,h,p.y)
static func conduit(p):
 return PIPE.has_point(p) or CROSS.has_point(p) or PORT.has_point(p)
static func stream(p):
 return p.x>=-162. and p.x<=33. and p.y< -3. and p.y> -43.
static func lily(p):
 return absf(p.x-LOTUS)<=2.6
static func inside(p):
 return WALL.has_point(p) and conduit(p)

static func roots_block(p,big):
 for base in Home.ROOT_BASES:
  var offset=p-base
  if absf(offset.x)>17. or absf(offset.y)>12.:continue
  if big:return Home.root_bounds(base).grow(2.1).has_point(p)
  if offset.length_squared()<pow(Home.TRUNK_RADIUS+.24,2.):return true
  for index in 9:
   var nearest=Geometry2D.get_closest_point_to_segment(offset,Vector2.ZERO,Home.root_tip(index))
   if nearest.distance_squared_to(offset)<pow(Home.ROOT_RADIUS+.2,2.):return true
 return false

static func allows(p,big,open,swim=false):
 if not Home.permits(p/Home.U,big):return false
 if roots_block(p,big):return false
 if big:return not WALL.grow(5.).has_point(p)
 if WALL.has_point(p):return conduit(p)
 return swim or not stream(p) or (open and lily(p))

static func can_fly(p):
 return not WALL.grow(.76).has_point(p) and not roots_block(p,false) and Home.flyable(p/Home.U)

# A save predating the new wing or pond can be inside its footprint.
static func relocate(p,big,open,swim=false):
 if allows(p,big,open,swim):return p
 if not Home.LAND.has_point(p/Home.U):return null
 for r in range(1,22):
  for i in 24:
   var candidate=p+Vector2.from_angle(i*TAU/24.)*(Home.U*r*.21)
   if allows(candidate,big,open,swim):return candidate
 return null

static func level(p,big,open=false):
 var deck=Home.deck_height(p/Home.U)
 if deck>0.:return deck*Home.U
 if inside(p):return -8.*smoothstep(0.,20.,minf(21.-p.y,p.y+67.))
 if big and stream(p):
  var depth=-6.*smoothstep(0.,10.,minf(-3.-p.y,p.y+43.))
  if open:depth*=smoothstep(2.6,9.,absf(p.x-LOTUS))
  return depth
 return 0.

static func grounded(p,big,open=false):
 return xyz(p,level(p,big,open))

static func district(p):
 for i in LOOT.size():
  if LOOT[i].distance_squared_to(p)<529.:return i
 return -1

static func zone(p):
 if not little(p):return Home.name_at(p)
 var i=district(p)
 if i>=0:return NAMES[14+i]
 if PORT.has_point(p):return "Xóm Lân Tinh"
 if CROSS.has_point(p):return "Nhánh nước xanh"
 if inside(p):return "Cống dưới tường"
 if stream(p):return "Lạch sen" if lily(p) else "Bãi nước cạn"
 if p.distance_to(MOUTH)<12. or p.distance_to(EXIT)<12.:return "Hốc chân tường"
 if p.y< -43.:return "Bờ Thanh Diệp"
 return "Sân sau mưa"

# Visibility graph over the bends in the actual channels. No teleporting between pins.
static func clears_roots(a,b,big):
 for base in Home.ROOT_BASES:
  if not Home.crosses(a,b,Home.root_bounds(base).grow(2.1)):continue
  if big:return false
  if Geometry2D.get_closest_point_to_segment(base,a,b).distance_to(base)<Home.TRUNK_RADIUS+.24:return false
  for index in 9:
   var closest=Geometry2D.get_closest_points_between_segments(a,b,base,base+Home.root_tip(index))
   if closest[0].distance_to(closest[1])<Home.ROOT_RADIUS+.2:return false
 return true

static func clear_line(a,b,big,open,swim=false):
 if not clears_roots(a,b,big) or not Home.swept(a/Home.U,b/Home.U,big):return false
 var steps=maxi(1,ceili(a.distance_to(b)*1.25))
 for k in steps+1:
  if not allows(a.lerp(b,float(k)/steps),big,open,swim):return false
 return true

static func route(a,b,big,open,swim=false):
 if not allows(b,big,open,swim):return []
 var small_a=little(a) or absf(a.x)<169. and a.y>=-79. and a.y<=33.
 var small_b=little(b) or absf(b.x)<169. and b.y>=-79. and b.y<=33.
 if small_a and small_b:return pocket(a,b,big,open,swim)
 if small_b:
  var reverse=route(b,a,big,open,swim)
  if reverse.is_empty():return []
  reverse.pop_back()
  reverse.reverse()
  reverse.append(b)
  return reverse
 if small_a:
  var near=Vector2(-65.,-99.) if a.y< -43. else Vector2(-78.,91.)
  if b.x>130.:near.x=142.
  var first=pocket(a,near,big,open,swim)
  var second=Home.walk(near,b,big)
  if first.is_empty() or second.is_empty():return []
  first.append_array(second)
  return first
 return Home.walk(a,b,big)

static func pocket(a,b,big,open,swim=false):
 if not allows(b,big,open,swim):return []
 if clear_line(a,b,big,open,swim):return [b]
 var pts=[a,b]
 for base in Home.ROOT_BASES:
  if not Home.crosses(a,b,Home.root_bounds(base).grow(3.)):continue
  var bounds=Home.root_bounds(base).grow(2.6)
  if not big and (bounds.has_point(a) or bounds.has_point(b)):
   for index in 9:
    var waypoint=base+Vector2.from_angle((index+.5)*TAU/9.)*(Home.ROOT_SPREAD+Vector2.ONE*2.6)
    if allows(waypoint,big,open,swim):pts.append(waypoint)
  for corner in [bounds.position,bounds.end,Vector2(bounds.position.x,bounds.end.y),Vector2(bounds.end.x,bounds.position.y)]:
   pts.append(corner)
 for p in HUBS:
  if allows(p,big,open,swim) and not pts.has(p):pts.append(p)
 var distance={0:0.}
 var prev={}
 var done={}
 for turn in pts.size():
  var u=-1
  for k in distance:
   if not done.has(k) and (u<0 or distance[k]<distance[u]):u=k
  if u<0:break
  if u==1:
   var path=[]
   while u!=0:
    path.push_front(pts[u])
    u=prev[u]
   return path
  done[u]=true
  for v in pts.size():
   if done.has(v):continue
   var d=distance[u]+pts[u].distance_to(pts[v])
   if d<distance.get(v,INF) and clear_line(pts[u],pts[v],big,open,swim):
    distance[v]=d
    prev[v]=u
 return []
