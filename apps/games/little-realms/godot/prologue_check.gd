extends SceneTree
class Session extends "res://arrival.gd":
 func store_slot():return true
var host=Session.new()
var g
func _initialize():call_deferred("run")
func walk(n,d=Vector2.UP):
 for i in n:g.advance(d,.025)
 g.draw_state()
func key(code=KEY_E):
 var ev=InputEventKey.new()
 ev.keycode=code
 ev.pressed=true
 g._unhandled_input(ev)
func run():
 root.add_child(host)
 host.testing=true
 g=host.intro
 g.set_process(false)
 walk(22)
 assert(g.scout_head and g.opening and g.pos==g.START)
 key(KEY_ENTER)
 for attempt in 2:
  key()
  assert(g.stage==0 and g.timer>0.)
  walk(100)
  assert(g.ready_to_use())
  key()
  assert(g.stage==1 and g.prism.visible and not g.room.lens.visible)
  key(KEY_SPACE)
  walk(85,Vector2.ZERO)
  assert(g.pos==g.DROP and g.stage==2 and g.ratio==0.)
  key(KEY_G)
  walk(85,Vector2.ZERO)
  assert(g.pos==g.DROP and g.stage==1 and g.ratio==1.)
  key()
  walk(86,Vector2.ZERO)
  walk(12)
  assert(Vector2(g.light.position.x,g.light.position.z).distance_to(g.SPARK)<.001)
  walk(120)
  assert(g.pos.y>=2.28 and g.stage==2)
  key()
  assert(g.stage==3 and g.light.visible and not g.lamp.visible)
  walk(2)
  assert(Vector2(g.light.position.x,g.light.position.z).distance_to(g.SPARK)>.5)
  var at=g.pos
  key(KEY_C)
  assert(at==g.pos and g.mode==1 and g.stage==3)
  key(KEY_C)
  key()
  assert(g.stage==3 and host.logbook.get_value("opening","step")==3)
  if attempt==1:g.restore_point(3)
  if attempt==1:
   var start=g.pos
   for edge in [Vector2(0,-.527229),Vector2(0,-.431),Vector2(.15,-.46),Vector2(-.15,-.46)]:
    g.pos=edge
    assert(g.can_walk(g.pos) and g.ready_to_use())
    key()
    assert(g.stage==4 and g.ready_to_use())
    key()
    assert(g.guided)
    walk(24,Vector2.ZERO)
    assert(g.pos.y<edge.y and abs(g.pos.x)<.05)
    key()
    assert(not g.guided)
    g.restore_point(3)
   g.pos=Vector2(0,-.42)
   assert(not g.ready_to_use())
   g.pos=start
   print("PASS immediate guide at lamp edge")
  walk(170)
  key()
  assert(g.stage==4 and not g.light.visible and g.lamp.visible and g.tracks.visible)
  if attempt==0:
   key(KEY_R)
   assert(g.pos==g.START and g.stage==0 and not g.tracks.visible and g.room.lens.visible)
 assert(not g.can_walk(Vector2(.82,-3.3)))
 var same_hero=g.hero
 key(KEY_C)
 assert(g.mode==1)
 var press=InputEventScreenTouch.new()
 press.index=2
 press.position=g.pad.position
 press.pressed=true
 g._unhandled_input(press)
 var swipe=InputEventScreenDrag.new()
 swipe.index=2
 swipe.position=press.position+Vector2.UP*85.
 g._unhandled_input(swipe)
 assert(g.stick.y<-.99)
 press.pressed=false
 g._input(press)
 assert(g.stick==Vector2.ZERO)

 walk(75)
 assert(g.in_hollow and g.pos.y< -3. and not host.game)
 walk(35,Vector2.LEFT)
 assert(g.pos.x<-.5)
 walk(73,Vector2.DOWN)
 assert(not g.in_hollow and g.lamp.visible)
 key()
 assert(g.guided and not host.game)
 walk(28,Vector2.ZERO)
 walk(2,Vector2.DOWN)
 assert(not g.guided)
 walk(185)
 await process_frame
 await process_frame
 assert(host.page==0 and host.game.stage==0 and host.connected)
 assert(same_hero.get_parent()==host.game and g.mode==1)
 host.game.stage=1
 host.game.set_process(false)
 for j in 35:host.game.advance(.025,Vector2.DOWN)
 host._process(.025)
 await process_frame
 await process_frame
 assert(not host.game and g.in_hollow and g.lamp.visible and g.stage==4)
 walk(148,Vector2.DOWN)
 assert(not g.in_hollow)
 walk(185)
 await process_frame
 await process_frame
 assert(host.connected and host.game.stage==1 and g.mode==1)
 assert(same_hero.get_parent()==host.game)
 host.game.resume()
 host.game.stage=0
 print("PASS root round trip")
 host.game.set_process(false)
 for i in 5:
  host.game.guide()
  host.settle()
 assert(host.earned(0))
 host.forward()
 await process_frame
 await process_frame
 assert(host.page==1 and host.game.stage==0)
 host.free()
 print("PASS S01 input, gates, growth, lamp, replay, P00 to P01")
 quit()
