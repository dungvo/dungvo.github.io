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
 g.look(Vector2(0,-600))
 g.refresh(true)
 assert(g.pitch<-.5 and g.tilt<-.5 and -g.camera.global_basis.z.y>.45)
 assert(g.camera.position.y>=g.hero.position.y+.08*g.factor)
 var up_pitch=g.pitch
 var plant_count=0
 for i in 240:
  g.hero.animate(.016,Vector3(0.,0.,-3.12) if i<80 else (Vector3(0.,0.,-5.7) if i<160 else Vector3.ZERO),true,1. if i>=80 and i<160 else 0.)
  assert(absf(g.hero.sole_height())<.035)
  if i==79:assert(g.hero.run_blend<.01 and absf(g.hero.body.rotation.x)<.03)
  if i==159:assert(g.hero.run_blend>.97 and g.hero.body.rotation.x<-.18 and g.hero.parts[1][4].rotation.x>1.1)
  plant_count+=1
 assert(g.hero.position==original and plant_count==240)
 # Near-field grass is deterministic, bounded, and never on the leaf path.
 g.hero.position=Vector3(-120.,0,55.)
 g.refresh(true)
 var grass=g.grove.near_grass.multimesh
 var count=grass.visible_instance_count
 assert(count>80 and count<=625)
 var pose=grass.get_instance_transform(0)
 g.grove.last_grass_cell=Vector2i(9999,9999)
 g.refresh(true)
 assert(count==grass.visible_instance_count and pose.is_equal_approx(grass.get_instance_transform(0)))
 assert(not g.grove.lawn_at(Vector2.ZERO) and not g.grove.lawn_at(Vector2(-120,-20)))
 g.hero.position=original
 g.resize_here()
 for i in 130:
  g.advance(.016,Vector2.ZERO)
  g.refresh(false,.016)
 assert(absf(g.pitch-up_pitch)<.01 and g.tilt<-.5)
 assert(g.big and g.hero.position==original and g.grove==world)
 assert(Map.allows(g.where(),true,g.opened))
 g.save_game()
 host.launch(4)
 assert(host.game.big and host.game.hero.position.distance_to(original)<.01)
 assert(host.game.pitch<-.5)
 host.launch(5)
 var village=host.game
 village.set_process(false)
 village.look(Vector2(0,-600))
 village.refresh(true)
 assert(village.pitch<-.5 and -village.camera.global_basis.z.y>.45 and village.camera.position.y>=.18)
 assert(village.hero.planted_gait)
 print("PASS polish camera, anchor, contact, gait and save")
 host.free()
 quit()
