# Carry a seed picked up by walking in P03 across P04 and spend it only once.
# This SceneTree only uses an in-memory logbook.
extends SceneTree

class TestJourney extends "res://journey.gd":
 func _ready():
  testing=true

var host=TestJourney.new()

func _initialize():
 call_deferred("exercise")

func enter(page):
 host.launch(page)
 host.game.set_process(false)

func act(count):
 for i in count:
  host.game.guide()
  host.settle()

func exercise():
 root.add_child(host)
 enter(3)
 host.build_book()
 act(2)
 var g=host.game
 assert(g.stage==1 and g.count_seeds()==0)
 for i in 800:
  var v=g.hero.position.direction_to(g.Yard.GOLD[0]).rotated(Vector3.UP,-g.yaw)
  g.advance(.016,Vector2(v.x,v.z))
  if g.count_seeds()==1:break
 assert(g.count_seeds()==1)
 enter(3)
 assert(host.game.count_seeds()==1)
 for i in 12:
  if host.game.paused:break
  act(1)
 assert(host.earned(3) and host.sun()==1)
 enter(4)
 act(5)
 host.game.store_petal()
 host.game.resume()
 act(9)
 assert(host.earned(4) and host.sun()==1)
 enter(5)
 assert(host.game.span and host.game.equipped and host.game.knows)
 act(3)
 assert(host.game.carried and host.game.stage==3 and host.sun()==1)
 enter(5)
 act(1)
 assert(host.game.oil and host.sun()==0 and not host.game.found)
 var encoded=host.logbook.encode_to_text()
 host.logbook.clear()
 var parsed=host.logbook.parse(encoded)
 assert(parsed==OK)
 for page in [3,4,5]:
  enter(page)
  host.game.save_game()
  assert(host.sun()==0 and host.logbook.get_value("book","spent")==1)
 assert(host.game.oil and host.game.trust()==2)
 act(4)
 assert(host.earned(5) and host.game.lit)
 host.replay()
 act(3)
 assert(host.game.stage==2 and not host.game.carried)
 act(3)
 assert(host.game.found and host.game.oil and host.sun()==0)
 assert(host.logbook.get_value("book","spent")==1)
 print("PASS P03 pickup, P04 crossing, P05 trade, reload, revisit and local seed on replay")
 host.free()
 quit()
