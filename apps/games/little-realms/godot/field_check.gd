extends SceneTree
class Session extends "res://journey.gd":
 func _ready():testing=true
var host=Session.new()
func _initialize():call_deferred("run")
func run():
 root.add_child(host)
 host.launch(4)
 host.build_book()
 var g=host.game
 g.set_process(false)
 g.arrive_home()
 host.toggle_scenic()
 assert(host.scenic and not g.hud.visible)
 host.toggle_book()
 assert(host.entries.size()==host.SCENES.size() and host.cover.visible and g.hud.visible)
 host.toggle_book()
 var pairs=0
 for home in [false,true]:
  g.toggle_map(home)
  var count=21 if home else 17
  for i in count:
   for j in i:
    assert(g.atlas.anchor(i).distance_to(g.atlas.anchor(j))>6.)
    pairs+=1
  if home:
   g.atlas.follow_pin(19,true)
   assert(g.pin==36 and not g.atlas.visible and g.walking)
  else:g.toggle_map()
 assert(pairs==346)
 for i in 1800:
  if not g.walking:break
  g.advance(.04,Vector2.ZERO)
 assert(not g.walking and (g.where()/g.Home.U).distance_to(g.Home.SPOTS[19])<1.5)
 host.free()
 print("PASS fieldbook, pins, book, scenic and ant post")
 quit()
