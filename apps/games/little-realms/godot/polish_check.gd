extends SceneTree
const Map=preload("res://basin.gd")
const Home=preload("res://estate.gd")
class Session extends "res://journey.gd":
 func _ready():testing=true
func _initialize():call_deferred("run")
func run():
 var host=Session.new()
 root.add_child(host)
 host.launch(4)
 host.build_book()
 var g=host.game
 g.set_process(false)
 g.arrive_home()
 g.refresh(true)
 assert(absf(g.tilt-deg_to_rad(25.))<.02)
 assert(g.hero.visible and g.hero.planted_gait)
 var original=g.hero.position
 var facing=g.yaw
 var lens=g.camera.fov
 var world=g.grove
 g.resize_here()
 for i in 130:
  g.advance(.016,Vector2.ZERO)
  g.refresh(false,.016)
 assert(not g.big and g.hero.position==original and g.yaw==facing and g.camera.fov==lens and g.grove==world)
 assert(absf(g.grove.shade.position.y-g.hero.position.y)<.01)
 var plant_count=0
 for i in 240:
  g.hero.animate(.016,Vector3(0.,0.,-3.2) if i<160 else Vector3.ZERO,true)
  assert(absf(g.hero.sole_height())<.035)
  plant_count+=1
 assert(g.hero.position==original and plant_count==240)
 g.resize_here()
 for i in 130:
  g.advance(.016,Vector2.ZERO)
  g.refresh(false,.016)
 assert(g.big and g.hero.position==original and g.grove==world)
 assert(Map.allows(g.where(),true,g.opened))
 g.save_game()
 host.launch(4)
 assert(host.game.big and host.game.hero.position.distance_to(original)<.01)
 print("PASS polish camera, anchor, contact, gait and save")
 host.free()
 quit()
