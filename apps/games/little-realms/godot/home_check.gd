extends SceneTree
const Home=preload("res://estate.gd")
const Map=preload("res://basin.gd")
class Session extends "res://journey.gd":
 func _ready():
  testing=true
var host=Session.new()
var g
var missed=0

func _initialize():call_deferred("run")

func launch():
 host.launch(4)
 g=host.game
 g.set_process(false)

func load_back():
 g.save_game()
 var text=host.logbook.encode_to_text()
 var p=g.where()
 var flags=g.things.duplicate()
 var big=g.big
 host.logbook.clear()
 assert(host.logbook.parse(text)==OK)
 launch()
 assert(g.things==flags and g.big==big and g.where().distance_to(p)<.01)

func walk(id):
 g.set_pin(id)
 host.settle()
 if g.where().distance_to(Map.mark(id))>.06:
  print("DID NOT REACH ",id," ",g.where()," goal ",Map.mark(id))
  missed+=1
  return false
 return true

func probe(a,b,big):
 var r=Map.route(a,b,big,false)
 if r.is_empty():
  if missed<12:print("NO ROUTE ",big,a,b)
  missed+=1
  return
 var q=a
 for p in r:
  if not Home.swept(q/Home.U,p/Home.U,big) or not Map.clears_roots(q,p,big):
   print("BLOCKED SEGMENT ",q,p,big)
   missed+=1
   return
  var count=ceili(q.distance_to(p)/1.33)+1
  for i in range(1,count+1):
   var v=q.lerp(p,float(i)/count)
   if not Map.allows(v,big,false):
    if missed<12:print("BLOCKED AT ",v," ",a,b,big)
    missed+=1
    return
  q=p

func run():
 root.add_child(host)
 launch()
 host.build_book()
 g.arrive_home()
 assert(Home.LAND.get_area()==2000. and g.big)
 assert(Home.walls.size()>16 and Home.trees.size()>25)
 for q in [Vector2(-20,1),Vector2(20,0),Vector2(-7,21),Vector2(-7,-29),Vector2(-11,-6),Vector2(-11.45,-16),Vector2(-2.55,-17.38)]:
  assert(not Map.allows(q*Home.U,true,false))
 for i in 795:g.advance(.018,Vector2.UP)
 assert(g.where().y< -720.)
 for i in 1350:g.advance(.018,Vector2.DOWN)
 assert(g.where().y>700. and g.where().y<756.)
 print("PASS walk both doors and fence")
 for i in [0,1,2,3,4,5,6,7,11,8,9,10]:
  if not walk(i+17):continue
  if i in range(1,8):
   assert(g.near_action()==i)
   g.guide()
   assert(g.things.has(Home.FLAGS[i-1]))
   var p=g.where()
   var dir=g.yaw
   g.resize_here()
   host.settle()
   assert(not g.big and g.where()==p and g.yaw==dir)
   load_back()
   g.resize_here()
   host.settle()
   assert(g.big and g.where().distance_to(p)<.02)
 print("INTERACTIONS ",g.things)
 walk(19)
 g.guide()
 assert(not g.things.has("kettle"))
 g.toggle_map(true)
 assert(g.atlas.visible and g.paused)
 g.toggle_map()
 assert(not g.paused)
 g.eye_mode()
 load_back()
 assert(not g.eyes)
 walk(27)
 g.resize_here()
 host.settle()
 walk(8)
 g.guide()
 walk(9)
 g.guide()
 assert(g.gem and g.opened)
 walk(22)
 load_back()
 assert(g.opened and g.things.has("study"))
 var count=0
 for big in [true,false]:
  for i in Home.SPOTS.size():
   for j in Home.SPOTS.size()+17:
    var a=Map.mark(i+17)
    var b=Map.mark(j)
    if not Map.allows(b,big,false):continue
    probe(a,b,big)
    probe(b,a,big)
    count+=2
 print("ESTATE_PATHS ",count," MISSES ",missed)
 host.free()
 if missed>0:
  quit(1)
  return
 print("PASS house, actions, zoom, navigation and old garden")
 quit()
