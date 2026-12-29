# Uses the actual Journey, movement and save code. No external save file.
extends SceneTree
const Map=preload("res://basin.gd")
class Session extends "res://journey.gd":
 func _ready():
  testing=true

var host=Session.new()
var g
func _initialize():
 call_deferred("run")

func load_game(i=4):
 host.launch(i)
 g=host.game
 g.set_process(false)

func settle():
 host.settle()
 assert(not g.walking and g.anim=="")

func actual_move(v,frames):
 for i in frames:
  g.advance(.025,v.rotated(g.yaw))

func walk(i):
 g.set_pin(i)
 settle()
 assert(g.where().distance_to(Map.PINS[i])<.02)

func reload():
 var pos=g.where()
 var large=g.big
 g.save_game()
 var raw=host.logbook.encode_to_text()
 host.logbook.clear()
 var result=host.logbook.parse(raw)
 assert(result==OK)
 load_game()
 assert(g.where().distance_to(pos)<.01 and large==g.big)

func zoom():
 var pos=g.hero.position
 var yaw=g.yaw
 var world=g.grove
 var facing=g.hero.rotation.y
 var orbit=g.orbit
 var fov=g.camera.fov
 var wide=g.big
 var old=g.factor
 g.resize_here()
 assert(g.anim!="")
 for frame in 130:
  g.advance(.016,Vector2.ZERO)
  g.refresh(false,.016)
  assert(g.grove==world and g.hero.position==pos and g.yaw==yaw)
  if g.anim!="":assert(g.orbit==orbit and g.camera.fov==fov and g.hero.rotation.y==facing)
  assert(old<=g.factor+.001 if not wide else old>=g.factor-.001)
  old=g.factor
 assert(g.big!=wide and g.anim=="")

func run():
 root.add_child(host)
 load_game()
 host.build_book()
 assert(g.grove.get_child_count()>40)
 actual_move(Vector2.UP,180)
 assert(g.where().y>=-3. and g.where().y< -2.5)
 zoom()
 actual_move(Vector2.UP,24)
 assert(g.big and Map.stream(g.where()) and g.hero.position.y< -5.)
 var spot=g.where()
 g.resize_here()
 assert(g.anim=="" and g.where()==spot)
 reload()
 actual_move(Vector2.UP,38)
 assert(g.arrived and g.branch=="stream")
 walk(11)
 zoom()
 g.guide()
 assert(host.earned(4) and not g.built and not g.worn and not g.learned)
 g.continue_here()
 zoom()
 actual_move(Vector2.DOWN,90)
 assert(not g.arrived and g.where().y>0.)
 walk(7)
 actual_move(Vector2.UP,26)
 assert(g.where().y>=26.)
 zoom()
 actual_move(Vector2.UP,282)
 assert(Map.inside(g.where()))
 spot=g.where()
 g.resize_here()
 assert(g.anim=="" and spot==g.where())
 reload()
 walk(9)
 g.guide()
 assert(not g.opened and not g.gem)
 walk(8)
 g.guide()
 reload()
 assert(g.gem and not g.grove.pearl.visible)
 walk(9)
 g.guide()
 reload()
 assert(g.opened and g.grove.path_lilies.visible)
 walk(13)
 assert(g.arrived and g.branch=="pipe")
 walk(10)
 assert(not g.arrived)
 actual_move(Vector2.UP,152)
 assert(Map.stream(g.where()) and g.hero.position.y==0.)
 zoom()
 reload()
 zoom()
 actual_move(Vector2.UP,164)
 assert(g.arrived and g.branch=="lotus")
 for i in 3:
  walk(14+i)
  g.hero.rotation.y=.51
  zoom()
  zoom()
  assert(g.active_district()==i and g.tasks[i]==0)
  for j in 3:
   g.guide()
   settle()
   assert(g.close_to_mark())
   if i==2 and j==2:
    g.elapsed=PI*1.5/1.6
    g.guide()
    assert(g.tasks[i]==2)
    g.elapsed=PI*.5/1.6
   g.guide()
   assert(g.tasks[i]==j+1)
   if j==1:reload()
  g.guide()
  settle()
  assert((g.seeds & (1<<i))!=0)
  reload()
  assert(g.tasks[i]==3 and g.active_district()==-1)
  if i==0:assert(g.grove.havens.lamps[2].visible)
  if i==1:assert(g.grove.havens.cells[0].visible)
  if i==2:assert(g.grove.havens.kites[0].visible)
 reload()
 assert(g.seeds==7)
 for prize in g.grove.cache:assert(not prize.visible)
 print("PASS marsh, return, pearl, chamber, wheel and three seeds")
 # Every map button must connect from every other pin in the same state.
 var count=0
 for large in [false,true]:
  for on in [false,true]:
   for a in Map.PINS:
    if not Map.allows(a,large,on):continue
    for b in Map.PINS:
     if not Map.allows(b,large,on):continue
     var path=Map.route(a,b,large,on)
     assert(not path.is_empty())
     var pos=a
     for next in path:
      var steps=ceili(pos.distance_to(next)*10.)+1
      for i in steps+1:
       var curr=pos.lerp(next,float(i)/steps)
       if not Map.allows(curr,large,on):
        print("BLOCKED ",a," ",b," ",curr," ",large," ",on," ",path)
        assert(false)
      pos=next
     count+=1
 print("PASS navigable paths ",count)
 for id in [0,1,2,3,5,6]:
  load_game(id)
  if id==6:host.outside()
  else:
   for i in 900:
    if host.locked:break
    g.advance(.02,Vector2.DOWN)
  assert(host.locked)
  await process_frame
  await process_frame
  g=host.game
  g.set_process(false)
  assert(host.page==4 and g.where().distance_to(Map.SITES[id])<.05)
  assert(g.opened and g.seeds==7)
  if id==1:
   g.guide()
   await process_frame
   await process_frame
   assert(host.page==1 and host.from_garden)
 assert(host.badges()=="000010000000")
 host.free()
 print("PASS garden routes, scale, state and exits")
 quit()
