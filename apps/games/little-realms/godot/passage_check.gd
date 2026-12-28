extends SceneTree
class Session extends "res://journey.gd":
 func _ready():testing=true
var host=Session.new()
var g
var frames=0

func _initialize():call_deferred("run")

func enter(i):
 host.launch(i)
 g=host.game
 g.set_process(false)

func tick(motion=Vector2.ZERO):
 g.advance(.025,motion)
 g.refresh(false,.025)
 assert(g.camera.position.is_finite() and g.hero.position.is_finite())
 frames+=1

func load_again():
 g.save_game()
 var s=host.logbook.encode_to_text()
 host.logbook.clear()
 assert(host.logbook.parse(s)==OK)
 enter(host.page)
 tick()

func meet(id):
 enter(7)
 for n in 2:
  assert(g.stage==n)
  g.guide()
  for f in 230:
   tick()
   if not g.walking:break
  assert(g.hero.position.distance_to(g.goal())<.1)
  g.guide()
 assert(g.stage==2 and g.notes==0)
 g.note(2)
 assert(g.notes==0)
 g.note(g.order[0])
 load_again()
 assert(g.notes==1)
 g.note(g.order[1])
 g.note(g.order[2])
 assert(g.stage==3)
 g.answer(id)
 load_again()
 assert(g.stage==4 and g.choice==id)
 g.guide()
 for f in 202:tick()
 assert(g.stage==5 and g.paused and host.earned(7))
 load_again()
 assert(g.paused and g.last_choice==id)
 print("PASS P07 ending ",id," lights ",g.order)

func sail(id):
 assert(host.page==8 and g.stage==0)
 g.depart(id)
 if id==1:g.other()
 else:g.guide()
 for f in 116:tick()
 assert(g.u>0.)
 var amount=g.total
 var dist=g.u
 g.show_menu()
 tick()
 assert(g.u==dist)
 g.resume()
 load_again()
 assert(absf(g.u-dist)<.001 and amount==g.total and not g.moving)
 g.guide()
 for f in 510:
  tick()
  if g.stage==2:break
 assert(g.stage==2 and g.total==4)
 g.guide()
 g.guide()
 assert(not g.hooked)
 for f in 30:tick()
 load_again()
 assert(g.misses==1 and not g.hooked)
 g.guide()
 for f in 40:tick()
 g.guide()
 assert(g.hooked)
 for f in 84:tick()
 assert(g.stage==3 and g.learned)
 load_again()
 assert(g.tow==1. and g.learned)
 g.guide()
 assert(g.stage==4)
 if not g.auto_helm:g.other()
 else:g.guide()
 for f in 208:tick()
 load_again()
 assert(g.total==6)
 g.guide()
 for f in 490:
  tick()
  if g.stage==5:break
 assert(g.paused and g.total==8 and host.earned(8))
 load_again()
 assert(g.stage==5 and g.total==8 and g.passes==[1,3][id-1])
 print("PASS P08 route ",id," with ",g.total," seeds, both banks and skill")

func run():
 root.add_child(host)
 host.logbook.set_value("pages","6","[rescue]\nstep=5\nroute=2\n")
 meet(1)
 host.build_book()
 assert(g.order==[1,2,0])
 enter(8)
 assert(g.prior==1 and not g.practiced)
 sail(1)
 enter(7)
 host.replay()
 assert(g.stage==0 and host.earned(7))
 host.logbook.set_value("pages","7","")
 host.logbook.set_value("pages","6","[rescue]\nstep=5\nroute=1\n")
 host.logbook.set_value("pages","4","[thread]\nstep=4\nskill=true\n")
 meet(2)
 assert(g.order==[0,1,2])
 enter(8)
 assert(g.prior==2 and g.practiced and g.learned)
 host.replay()
 assert(g.stage==0 and g.learned)
 sail(2)
 var saved=host.snapshot()
 enter(4)
 g.at_site(11)
 assert(g.swim_skill)
 var q=Vector2(0.,-20.)
 assert(not g.Map.allows(q,false,false))
 assert(g.move_to(q))
 tick()
 assert(g.swimming() and g.hero.position.y<-.47)
 load_again()
 assert(g.swimming() and g.where().distance_to(q)<.01)
 g.resize_here()
 assert(g.anim=="" and not g.big)
 assert(g.outing.allowed_mounts()==[0])
 g.set_pin(4)
 for i in 330:
  tick()
  if not g.walking:break
 assert(not g.swimming() and not g.arrived)
 g.set_pin(11)
 for i in 560:
  tick()
  if not g.walking:break
 assert(g.arrived and g.branch=="swim")
 print("PASS P04 swim unlock and midstream reload")
 assert(host.logbook.get_value("pages","8","")==saved)
 print("PASS return to garden and replay ",frames," frames")
 host.free()
 print("PASS passage, choices, lamps, two routes, rescue, swimming and reload")
 quit()
