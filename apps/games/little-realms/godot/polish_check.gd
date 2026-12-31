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
 assert(g.grove.sprouts.multimesh.visible_instance_count>0)
 assert(g.grove.grit.multimesh.visible_instance_count>0)
 assert(g.grove.near_grass.multimesh.visible_instance_count==0)
 for column in Home.TRELLIS:
  var post=Vector2(column,Home.POST_Z)
  assert(not Home.permits(post,false) and Home.ray_blocked(post,1.4))
  assert(g.camera.far>g.camera.position.distance_to(Map.xyz(post*Home.U)))
 assert(g.camera.far>g.camera.position.distance_to(Map.xyz(Vector2(-7.,-29.)*Home.U)))
 assert(Home.ray_blocked(Vector2(-11.,-3.7),3.08) and not Home.ray_blocked(Vector2(-11.,-3.7),1.75))
 g.look(Vector2(0,-600))
 g.refresh(true)
 assert(g.pitch<-.5 and g.tilt<-.5 and -g.camera.global_basis.z.y>.45)
 assert(g.camera.position.y>=g.hero.position.y+.08*g.factor)
 var up_pitch=g.pitch
 var plant_count=0
 var planted=[0,0]
 var peak=0.
 for i in 240:
  g.hero.animate(.016,Vector3(0.,0.,-3.12) if i<80 else (Vector3(0.,0.,-5.7) if i<160 else Vector3.ZERO),true,1. if i>=80 and i<160 else 0.)
  assert(absf(g.hero.sole_height())<.002)
  assert(g.grove.motif.get_parent()==g.hero.body and g.grove.motif.transform==Transform3D.IDENTITY)
  var boots=[]
  for side in [-1,1]:
   var limb=g.hero.parts[side]
   var boot=limb[0].transform*limb[1].transform*limb[2].transform
   boots.append(boot.origin)
   if i>=110 and i<160 and absf(boot.origin.y-.125)<.001:planted[boots.size()-1]+=1
  peak=maxf(peak,absf(boots[0].z-boots[1].z))
  if i==79:assert(g.hero.run_blend<.01 and absf(g.hero.body.rotation.x)<.03)
  if i==159:assert(g.hero.run_blend>.97 and g.hero.body.rotation.x<-.18 and g.hero.parts[1][4].rotation.x>1.1)
  plant_count+=1
 assert(g.hero.position==original and plant_count==240)
 assert(peak>.51 and peak<.63 and planted.min()>15 and g.hero.stride<.001)
 print("R3 foot span ",peak," contacts ",planted)
 # Near-field grass is deterministic, bounded, and never on the leaf path.
 g.hero.position=Vector3(-120.,0,55.)
 g.refresh(true)
 var grass=g.grove.near_grass.multimesh
 var count=grass.visible_instance_count
 assert(g.grove.clover.multimesh.visible_instance_count>0)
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
 assert(village.grove.pack.get_parent()==village.hero.body)
 print("PASS polish camera, anchor, contact, gait and save")
 host.free()
 quit()
