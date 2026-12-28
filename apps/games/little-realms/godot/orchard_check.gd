extends SceneTree
const Home=preload("res://estate.gd")
const Map=preload("res://basin.gd")
class Session extends "res://journey.gd":
 func _ready():testing=true
var host=Session.new()
var g
var outing
var frames=0

func _initialize():call_deferred("run")
func load_game():
 host.launch(4)
 g=host.game
 g.set_process(false)
 outing=g.outing

func reload():
 var kind=outing.kind
 var step=outing.items.duplicate()
 var where=g.hero.position
 g.save_game()
 var text=host.logbook.encode_to_text()
 host.logbook.clear()
 assert(host.logbook.parse(text)==OK)
 load_game()
 assert(outing.items==step and outing.kind==kind)
 if kind==1:assert(g.hero.position.distance_to(where)<.03)

func frame(input=Vector2.ZERO):
 g.advance(.025,input)
 g.refresh(false,.025)
 frames+=1
 assert(g.camera.position.is_finite() and g.hero.position.is_finite())

func settle():
 for f in 7200:
  if g.walking or g.anim!="":
   g.advance(.025,Vector2.ZERO)
   if f%14==0:g.refresh(false,.025)
  else:
   frame()
   if outing.climbing.is_empty() and outing.target==null:break
 assert(not g.walking and g.anim=="" and outing.target==null and outing.climbing.is_empty())

func action():
 g.guide()
 settle()

func reach(id):
 if outing.kind:outing.leave()
 if id>=29 and outing.destination()==id-28:outing.hint_route()
 else:g.set_pin(id)
 settle()
 print("REACHED ",id," ",g.where()," ",g.action.text)
 assert(g.where().distance_to(Map.mark(id))<.06)
 if g.big:
  var p=g.hero.position
  var scene=g.grove
  var dir=g.yaw
  var scale_before=g.hero.scale.x
  g.resize_here()
  settle()
  assert(is_equal_approx(scale_before/g.hero.scale.x,100.) and g.grove==scene and g.yaw==dir and g.hero.position.distance_to(p)<.01)
 assert(not g.big)
 action()
 assert(outing.kind!=0)

func find():
 if outing.local.distance_to(outing.next_point())>1.95:action()
 assert(outing.local.distance_to(outing.next_point())<1.96)
 action()

func battle(count):
 assert(outing.battle)
 for i in 11:
  action()
  if not outing.battle:break
  for j in 16:frame()
 assert(not outing.battle and outing.items[2]==count)

func run():
 root.add_child(host)
 load_game()
 host.build_book()
 g.arrive_home()
 var simplified=0
 var total=0
 for detail in g.grove.scenery:
  var batch=detail[0]
  total+=batch.instance_count
  if batch.mesh==g.grove.far_sphere:simplified+=batch.instance_count
 assert(simplified>0 and simplified<total)
 print("ORCHARD_LOD ",simplified," / ",total," at home")
 for detail in g.grove.scenery:
  g.grove.update_detail(detail[2].get_center())
  assert(detail[0].mesh==detail[1])
 var start=g.where()
 for i in 15:frame(Vector2.UP)
 var walked=start.distance_to(g.where())
 g.arrive_home()
 g.change_pace()
 for i in 15:frame(Vector2.UP)
 assert(start.distance_to(g.where())>walked*1.5)
 assert(outing.allowed_mounts()==[0])
 reach(29)
 assert(outing.level==1)
 for i in 20:frame(Vector2.RIGHT)
 action()
 assert(outing.level==2)
 reload()
 assert(outing.level==2)
 action()
 action()
 assert(outing.completed(1))
 action()
 reach(30)
 assert(outing.kind==2)
 assert(outing.shadow.scale.y<.05*outing.shadow.scale.x)
 g.show_menu()
 var waiting_at=outing.local
 for j in 10:frame(Vector2.RIGHT)
 assert(g.paused and waiting_at==outing.local)
 g.resume()
 find()
 find()
 assert(outing.battle)
 for i in 740:frame()
 assert(not outing.battle and outing.items[2]==1 and outing.health==5)
 find()
 battle(2)
 reload()
 find()
 battle(3)
 find()
 assert(outing.completed(2))
 outing.cycle_mount()
 assert(outing.mount==1 and outing.mounts[1].scale.x<1.4*Home.TINY)
 for i in 23:frame(Vector2.DOWN)
 reload()
 assert(outing.mount==1)
 action()
 reach(31)
 for i in 3:
  find()
  if i==1:reload()
 assert(outing.completed(3))
 action()
 reach(32)
 for i in 4:find()
 assert(outing.mount==3)
 for i in 21:frame(Vector2.LEFT)
 action()
 action()
 assert(outing.befriended and outing.mount==2)
 for i in 76:frame(Vector2.UP)
 assert(outing.mount==2 and Home.over_water(g.where()/Home.U) and not Map.allows(g.where(),false,g.opened))
 assert(Map.relocate(Home.LAKE*Home.U,true,false)!=null)
 outing.cycle_mount()
 g.resize_here()
 assert(outing.mount==2 and g.anim=="")
 var airborne=g.where()
 reload()
 assert(g.where().distance_to(airborne)<.01 and outing.mount==2)
 for i in 86:frame(Vector2.DOWN)
 assert(Map.allows(g.where(),false,g.opened))
 print("ORCHARD_FLIGHT across water, save, protected landing")
 for i in 24:frame(Vector2.RIGHT)
 assert(outing.lift>2.)
 reload()
 assert(outing.mount==2)
 reach(33)
 find()
 assert(outing.completed(5))
 for i in 120:frame(Vector2.UP)
 assert(outing.local.y>=-10.631)
 reload()
 assert(outing.destination()==0)
 action()
 assert(g.where().distance_to(Map.mark(33))<.06)
 for k in [18,19]:
  g.resize_here()
  settle()
  reach(k)
  if outing.level==1:action()
  assert(outing.level==2)
  action()
  assert(outing.kind==0)
 reload()
 assert(outing.befriended and g.running)
 print("ORCHARD_FRAMES ",frames)
 host.free()
 print("PASS 100x, climb, colonies, battle, fruit, water, mounts, lock and reload")
 quit()
