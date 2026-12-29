extends SceneTree
# One uninterrupted journey. No seeded progress, equipment, choices or inventory.
class Session extends "res://journey.gd":
 func _ready():testing=true
var host=Session.new()
func _initialize():call_deferred("run")

func forward(n):
 var g=host.game
 assert(g.paused and g.stage==5 and host.earned(host.page))
 g.menu.pressed.emit()
 await process_frame
 await process_frame
 assert(host.page==n)
 host.game.set_process(false)

func guide(count=1):
 for i in count:
  host.game.guide()
  host.settle()

func wait_stage(target):
 for i in 1800:
  var g=host.game
  g.advance(.02,Vector2.ZERO)
  g.refresh(false,.02)
  if g.stage==target:return
 assert(false,"Unreachable checkpoint")

func follow():
 var g=host.game
 g.guide()
 assert(g.walking)
 for i in 950:
  g.advance(.02,Vector2.ZERO)
  if not g.walking:break
 assert(g.near() and not g.walking)

func run():
 root.add_child(host)
 assert(host.logbook.get_sections().is_empty())
 host.launch(0)
 host.build_book()
 host.game.set_process(false)
 guide(5)
 await forward(1)
 for i in 6:
  guide()
  host.game.interact()
  host.settle()
 await forward(2)
 for i in 20:
  if host.game.paused:break
  host.game.interact()
  host.settle()
 await forward(3)
 for i in 20:
  if host.game.paused:break
  if host.game.choosing() and host.game.stage==3:
   host.game.direct()
   host.settle()
  else:guide()
 await forward(4)
 guide(5)
 assert(host.game.pouch)
 host.game.depot.pressed.emit()
 host.game.menu.pressed.emit()
 guide(9)
 await forward(5)
 assert(host.game.equipped and host.game.span)
 guide(2)
 host.village_act(true)
 for j in 8:
  if host.game.oil:break
  guide()
 guide(2)
 for j in 2:
  if host.game.trust()==3:break
  host.village_act(true)
  guide()
 guide(2)
 await forward(6)
 for j in 22:
  if host.game.paused:break
  guide()
 await forward(7)
 assert(host.game.completed==7)
 guide(4)
 for i in host.game.order:host.game.note(i)
 host.game.answer(1)
 host.game.guide()
 wait_stage(5)
 await forward(8)
 var g=host.game
 assert(g.prior==1 and g.practiced)
 g.other()
 g.guide()
 wait_stage(2)
 g.guide()
 for f in 40:g.advance(.02,Vector2.ZERO)
 g.guide()
 assert(g.hooked)
 wait_stage(3)
 g.guide()
 g.other()
 wait_stage(5)
 assert(g.paused and g.total==8 and host.badges()=="111111111000")
 await forward(9)
 g=host.game
 g.guide()
 g.guide()
 wait_stage(1)
 for i in 4:
  follow()
  g.guide()
 wait_stage(3)
 for i in 3:
  follow()
  g.guide()
  assert(g.solving)
  for k in 30:
   if not g.solving:break
   g.other()
   g.board.turn(g.board.guide_cell)
  assert(g.cleared==i+1)
  for k in 15:g.advance(.02,Vector2.ZERO)
 follow()
 g.guide()
 wait_stage(4)
 follow()
 g.guide()
 for i in 330:g.advance(.02,Vector2.ZERO)
 g.guide()
 assert(host.badges()=="111111111100")
 var recovered=host.snapshot()
 await forward(10)
 g=host.game
 g.guide()
 g.guide()
 wait_stage(1)
 follow()
 g.guide()
 g.guide()
 assert(g.stage==2 and not g.broadcast)
 g.guide()
 wait_stage(3)
 for i in 3:
  follow()
  g.guide()
  assert(g.tuning)
  for note in g.expected():g.send(note)
  for j in 20:g.advance(.025,Vector2.ZERO)
 assert(g.reunited and g.history.size()==1)
 follow()
 g.guide()
 wait_stage(5)
 assert(host.badges()=="111111111110" and host.logbook.get_value("pages","9","")==recovered)
 var port=host.snapshot()
 await forward(11)
 g=host.game
 follow()
 g.guide()
 follow()
 g.other()
 g.guide()
 wait_stage(2)
 for i in 3:
  follow()
  g.guide()
 follow()
 g.guide()
 assert(g.locked)
 for i in 3:g.rotate_dial(i)
 assert(g.stage==4)
 follow()
 g.guide()
 wait_stage(5)
 assert(host.badges()=="111111111111" and host.logbook.get_value("pages","10","")==port)
 await forward(4)
 assert(host.game.grove.home.new_bud.visible and host.game.by_porch())
 assert(host.game.tide_berth=="Đĩa Nguyệt")
 assert(host.game.swim_skill and host.game.learned and host.game.built)
 host.free()
 print("PASS uninterrupted P00-P11, twelve medals, return and equipment")
 quit()
