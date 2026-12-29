extends SceneTree
class Session extends "res://journey.gd":
 func _ready():testing=true
var host=Session.new()
var g
var frames=0
func _initialize():call_deferred("run")
func go(i):
 host.launch(i)
 g=host.game
 g.set_process(false)

func tick(motion=Vector2.ZERO):
 g.advance(.025,motion)
 g.refresh(false,.025)
 assert(g.camera.position.is_finite() and g.hero.position.is_finite())
 frames+=1

func reopen():
 g.save_game()
 var raw=host.logbook.encode_to_text()
 host.logbook.clear()
 assert(host.logbook.parse(raw)==OK)
 go(9)
 tick()

func scale_to(id):
 var anchor=g.hero.position
 var view=g.yaw
 var camera=g.camera
 var old=g.factor
 g.guide()
 assert(g.zoom_time>0.)
 for i in 40:tick()
 assert(is_equal_approx(g.factor,sqrt(old*g.units(id))))
 for i in 42:tick()
 assert(g.size_id==id and g.factor==g.units(id) and g.camera==camera)
 assert(g.hero.position.distance_to(anchor)<.0001 and view==g.yaw)

func auto_to(help=false):
 if help:g.other()
 else:g.guide()
 assert(g.walking)
 for i in 620:
  tick()
  if not g.walking:break
 assert(not g.walking and g.near())

func run():
 root.add_child(host)
 go(9)
 host.build_book()
 tick()
 assert(host.entries.size()==host.SCENES.size())
 g.other()
 assert(not g.noticed)
 assert(not g.grove.home.new_bud.visible)
 assert(is_equal_approx(g.camera.fov,55.))
 assert(g.grove.cells.position.is_equal_approx(g.Land.track(64.)))
 g.guide()
 g.yaw=.11
 reopen()
 assert(g.noticed and is_equal_approx(g.yaw,.11))
 g.guide()
 for i in 27:tick()
 reopen()
 assert(g.factor==100. and g.stage==0)
 scale_to(1)
 for i in 16:tick(Vector2(.31,-.7))
 var at=g.hero.position
 reopen()
 assert(g.hero.position.distance_to(at)<.001)
 for i in 3:
  auto_to()
  g.guide()
  assert(g.found==i+1)
 auto_to()
 reopen()
 assert(g.stage==2 and g.near())
 scale_to(2)
 for i in 18:tick(Vector2(.25,-.78))
 var d=g.progress
 reopen()
 assert(is_equal_approx(g.progress,d))
 for i in 3:
  auto_to(true)
  g.guide()
  assert(g.solving and g.focus_play())
  var b=g.board
  b.clue()
  assert(b.guide_cell!=-1)
  var idx=b.guide_cell
  var was=b.turns[idx]
  var tap=InputEventScreenTouch.new()
  tap.position=b.origin()+(b.coord(idx)+Vector2.ONE*.5)*b.TILE
  tap.pressed=true
  var click=InputEventMouseButton.new()
  click.pressed=true
  click.button_index=MOUSE_BUTTON_LEFT
  click.position=tap.position
  b._gui_input(tap)
  b._gui_input(click)
  assert(b.turns[idx]==(was+1)%4)
  if i==1:
   b._gui_input(tap)
   assert(b.turns[idx]==(was+2)%4)
  var snapshot=b.turns.duplicate()
  reopen()
  assert(g.solving and g.board.turns==snapshot)
  g.close_board()
  g.guide()
  for x in 30:
   if not g.solving:break
   g.other()
   g.board.turn(g.board.guide_cell)
  assert(not g.solving and g.cleared==i+1)
  for j in 14:tick()
  reopen()
 assert(g.points_count()==6)
 auto_to()
 scale_to(1)
 for i in 64:tick()
 g.show_menu()
 assert(g.paused and g.sprout<2.)
 g.resume()
 reopen()
 assert(g.sprout>1. and g.grove.bloom.visible and g.grove.brook.visible)
 auto_to()
 scale_to(0)
 for i in 190:tick()
 assert(g.sprout==g.WAIT and g.grove.home.new_bud.visible)
 g.guide()
 assert(host.earned(9) and g.paused)
 reopen()
 assert(g.paused and g.stage==5)
 host.replay()
 assert(g.stage==0 and host.earned(9))
 host.outside()
 await process_frame
 await process_frame
 assert(host.page==4 and host.game.grove.home.new_bud.visible and host.game.home_place()==21)
 host.game.zoom()
 assert(host.game.grove.home.xylem.visible)
 host.game.zoom()
 assert(not host.game.grove.home.xylem.visible)
 host.game.guide()
 await process_frame
 await process_frame
 assert(host.page==9 and host.game.stage==0)
 host.free()
 print("PASS sap, three scales, valves, return, bud, replay and reload ",frames)
 quit()
