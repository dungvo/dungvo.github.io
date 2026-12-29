extends SceneTree
class Session extends "res://journey.gd":
 func _ready():testing=true
var host=Session.new()
var g
var frames=0
func _initialize():call_deferred("run")

func reopen():
 host.launch(11)
 g=host.game
 g.set_process(false)
 assert(g.grove.signs.size()==3 and g.grove.rays.size()==3)
 assert(g.grove.envelope.visible==(g.stage==4) or g.big())

func tick(n=1,move=Vector2.ZERO):
 for i in n:
  g.advance(.025,move)
  g.refresh(false,.025)
  frames+=1
  assert(g.hero.position.is_finite() and g.camera.position.is_finite())

func walk():
 g.guide()
 assert(g.walking)
 for i in 800:
  tick()
  if not g.walking:break
 assert(g.near() and not g.walking)

func resize_to(step):
 var origin=g.hero.position
 var cam=g.camera
 var old_yaw=g.yaw
 g.guide()
 assert(g.zoom_time>0.)
 tick(44)
 assert(g.hero.position==origin and g.camera==cam and is_equal_approx(g.factor,10.) and g.yaw==old_yaw)
 tick(47)
 assert(g.stage==step and g.hero.position==origin and g.camera==cam)

func run():
 root.add_child(host)
 reopen()
 host.build_book()
 assert(host.entries.size()==12)
 tick(23,Vector2(0,-1))
 tick()
 var d=g.distance
 assert(d>0. and d<g.target())
 reopen()
 assert(absf(g.distance-d)<.001)
 walk()
 g.guide()
 assert(g.stage==1)
 reopen()
 walk()
 tick(35)
 assert(g.grove.patch.visible and g.aim==0 and g.grove.patch.position.x<0.)
 g.guide()
 tick(42)
 reopen()
 assert(g.stage==1 and g.factor==100. and g.near())
 for i in [0,2]:
  if i==2:
   g.other()
   g.other()
  tick(50)
  var light=g.grove.patch.position.x
  assert(light< -81. if i==0 else light>81.)
  resize_to(2)
  assert(not g.grove.stamps[0].visible)
  walk()
  g.guide()
  assert(g.turn_back and g.seen==0 and not host.earned(11))
  reopen()
  assert(g.turn_back and g.aim==i)
  walk()
  resize_to(1)
 g.other()
 g.other()
 tick(80)
 assert(g.aim==1 and absf(g.grove.patch.position.x)<.01)
 g.look(Vector2(25.,19.))
 resize_to(2)
 assert(g.grove.stamps[0].visible and g.grove.small.visible)
 g.other()
 assert(g.turn_back)
 resize_to(1)
 resize_to(2)
 for i in 3:
  walk()
  g.guide()
  reopen()
  assert(g.seen==i+1 and g.notes==7)
 walk()
 g.guide()
 assert(g.locked and g.lock_board.visible)
 g.rotate_dial(2)
 g.lock_board.show_hint()
 g.lock_board.close()
 g.guide()
 assert(g.locked and g.wheels[2]==2)
 g.rotate_dial(0)
 reopen()
 assert(g.locked and g.wheels==[1,2,2])
 g.rotate_dial(1)
 tick(44)
 assert(g.stage==4 and g.opening==1. and not g.locked and g.grove.envelope.visible)
 reopen()
 walk()
 resize_to(5)
 assert(host.earned(11) and g.paused)
 reopen()
 assert(g.paused and g.angles()==3)
 host.forward()
 await process_frame
 await process_frame
 assert(host.page==4 and host.game.by_porch() and host.game.tide_btn.visible)
 assert(host.game.grove.home.has_node("PorchLetter"))
 host.game.tide_btn.pressed.emit()
 await process_frame
 await process_frame
 assert(host.page==11 and host.game.stage==5)
 host.replay()
 assert(host.earned(11) and host.game.angles()==3 and host.game.stage==0)
 host.free()
 print("PASS glass, diary, all angles, shadow, dials, letter, reload and porch ",frames)
 quit()
