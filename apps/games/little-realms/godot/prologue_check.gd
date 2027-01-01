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
  walk(170)
  key()
  assert(g.stage==4 and not g.light.visible and g.lamp.visible and g.tracks.visible)
  if attempt==0:
   key(KEY_R)
   assert(g.pos==g.START and g.stage==0 and not g.tracks.visible and g.room.lens.visible)
 key()
 await process_frame
 await process_frame
 assert(host.page==0 and host.game.stage==0)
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
