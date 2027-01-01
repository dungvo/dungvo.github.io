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
 var airborne=0
 var highest=0.
 var backswing=0.
 var recovery=0.
 for i in 240:
  g.hero.animate(.016,Vector3(0.,0.,-3.12) if i<80 else (Vector3(0.,0.,-5.7) if i<160 else Vector3.ZERO),true,1. if i>=80 and i<160 else 0.)
  var sole=g.hero.sole_height()
  assert(sole>-.002)
  if i<80:assert(sole<.002)
  if i>=110 and i<160 and sole>.015:airborne+=1
  assert(g.grove.motif.get_parent()==g.hero.body and g.grove.motif.transform==Transform3D.IDENTITY)
  var boots=[]
  for side in [-1,1]:
   var limb=g.hero.parts[side]
   var boot=limb[0].transform*limb[1].transform*limb[2].transform
   boots.append(boot.origin)
   if i>=110 and i<160:
    if absf(boot.origin.y-.125)<.001:planted[boots.size()-1]+=1
    highest=maxf(highest,sole)
    backswing=minf(backswing,limb[3].rotation.x)
    if boot.origin.z>.23:recovery=maxf(recovery,boot.origin.y)
  peak=maxf(peak,absf(boots[0].z-boots[1].z))
  if i==79:assert(g.hero.run_blend<.01 and absf(g.hero.body.rotation.x)<.03)
  if i==159:assert(g.hero.run_blend>.97 and g.hero.body.rotation.x<-.18 and g.hero.parts[1][4].rotation.x>1.1)
  plant_count+=1
 assert(g.hero.position==original and plant_count==240)
 print("R5 span ",peak," contacts ",planted," flight ",airborne," clearance ",highest," rear arm ",backswing," heel ",recovery)
 assert(peak>.51 and peak<.74 and planted.min()>10 and g.hero.stride<.001)
 assert(airborne>=8 and airborne<=22 and highest>.07 and backswing< -1.23 and recovery>.41)
 assert(absf(g.hero.sole_height())<.002)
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
 g=host.game
 g.set_process(false)
 g.big=false
 g.factor=Home.TINY
 for stair in [0,1,2,3,4,3,2,1,0]:
  var point=Vector2(-7.,Home.DECK.end.y-(stair-.5)*Home.TREAD)*Home.U
  assert(g.move_to(point))
  assert(absf(g.hero.position.y-stair*Home.RISE*Home.U)<.0001)
  if stair==4:
   g.save_game()
   g.hero.position=original
   g.restore()
   assert(g.hero.position.distance_to(Map.grounded(point,false))<.001)
   assert(not g.grove.lawn_at(point))
 for tree in Home.trees:
  var center=Vector2(tree[0],tree[1])
  assert(not Map.allows(center*Home.U,false,false))
  assert(absf(Home.tree_ground(center)-.005)<.0001)
 g.hero.rotation.y=0.
 assert(g.move_to(Vector2(-7.,Home.DECK.end.y+.0001)*Home.U))
 g.advance(.016,Vector2.ZERO)
 assert(g.hero.boot_floor.is_valid() and g.hero.sole_height()>.28)
 var bank=Vector2(-16.,-25.56)
 g.hero.position=Map.xyz((bank+Vector2(0.,.27))*Home.U)
 assert(g.move_to(bank*Home.U))
 assert(absf(g.hero.position.y-.005*Home.U)<.0001)
 for base in Home.ROOT_BASES:
  var from=base-Vector2(21.,0.)
  var finish=base+Vector2(21.,0.)
  for large in [false,true]:
   assert(not Map.clear_line(from,finish,large,false))
   var steps=Map.route(from,finish,large,false)
   assert(steps.size()>1)
   var current=from
   for waypoint in steps:
    assert(Map.clears_roots(current,waypoint,large))
    current=waypoint
   assert(current==finish)
  for index in 9:
   assert(not Map.can_fly(base+Home.root_tip(index)*.95))
  g.hero.position=Map.xyz(from)
  assert(not g.move_to(finish) and g.where()==from)
  g.hero.position=Map.xyz(base)
  g.save_game()
  g.restore()
  assert(Map.allows(g.where(),false,false) and g.where().distance_to(base)<20.)
 for column in Home.PORCH_POTS+Home.HALL_POTS+Home.TV_POTS:
  var depth=-5.42 if column in Home.PORCH_POTS else (-11.62 if column in Home.HALL_POTS else -11.47)
  for large in [false,true]:assert(not Map.allows(Vector2(column,depth)*Home.U,large,false))
 for index in 8:
  assert(not Map.allows(Home.cottage_center(index),false,false))
 for side in [-1.,1.]:
  for index in 5:assert(not Map.allows(Home.court_pot(side,index)*Home.U,false,false))
  for index in 6:assert(not Map.allows(Home.port_house(side,index),false,false))
 for fixture in [[Vector2(-10.4,-5.42),Vector2(.37,.31)],[Vector2(-5.4,-11.2),Vector2(.24,.15)],[Vector2(.7,-4.6),Vector2(.34,.26)],[Vector2(-11.72,-9.5),Vector2(1.14,.22)]]:
  var start=(fixture[0]-fixture[1])*Home.U
  var end=(fixture[0]+fixture[1])*Home.U
  assert(Map.allows(start,false,false) and Map.allows(end,false,false))
  g.hero.position=Map.xyz(start)
  assert(not g.move_to(end) and g.where()==start)
  assert(not Map.clear_line(start,end,false,false))
 # F01: same open porch fixture for both speeds, actual world displacement.
 g.hero.position=Map.grounded(Vector2(-252.,-176.),false,g.opened)
 g.yaw=0.
 g.running=false
 g.vel=Vector3.ZERO
 for i in 60:g.advance(.016,Vector2.RIGHT)
 var walk_start=g.where()
 var phase_start=g.hero.phase
 g.advance(.016,Vector2.RIGHT)
 var travel=g.where().distance_to(walk_start)
 assert(absf(travel/Home.TINY/.016-1.15)<.03)
 assert(absf(fposmod(g.hero.phase-phase_start,TAU)-TAU*travel/Home.TINY/(.424/.61))<.02)
 g.running=true
 for i in 60:g.advance(.016,Vector2.RIGHT)
 var run_start=g.where()
 g.advance(.016,Vector2.RIGHT)
 var run_speed=g.where().distance_to(run_start)/Home.TINY/.016
 assert(absf(run_speed-2.7)<.03)
 for i in 60:g.advance(.016,Vector2.ZERO)
 assert(g.hero.stride<.002)
 print("F01 walk speed ",travel/Home.TINY/.016," run speed ",run_speed," local metres/sec; phase tracks post-collision distance")
 g.hero.position=Map.xyz(Vector2(-10.4,-4.73)*Home.U)
 g.running=true
 g.yaw=0.
 g.vel=Vector3.ZERO
 for index in 1400:g.advance(.025,Vector2.UP)
 var stop=-5.42+Home.POT_FOOT*.59+Home.TINY_RADIUS
 assert(absf(g.where().y/Home.U-stop)<.0002 and g.hero.stride<.002)
 assert(not Home.walk(g.where(),Home.START*Home.U,false).is_empty())
 g.resize_here()
 assert(not g.big and g.anim=="")
 g.hero.position=Map.xyz(Vector2(-10.4,-5.42)*Home.U)
 g.save_game()
 g.restore()
 assert(Map.allows(g.where(),false,false) and not g.big)
 print("R5 pot base, furniture, jambs, cottages, diagonal sweeps, blocked sprint, grow denial and restore passed")
 g.bag()
 assert(g.satchel.visible and not g.letter.visible)
 assert(g.satchel.cards[1][0]=="petal" and g.satchel.capacity==2)
 g.stored=true
 g.inventory()
 assert(g.satchel.cards[1][0]=="empty" and g.satchel.capacity==1)
 g.taken=true
 g.inventory()
 assert(g.satchel.cards[1][0]=="spool" and g.satchel.capacity==2)
 g.resume()
 assert(not g.satchel.visible and g.letter.visible)
 print("R4 steps, beds, trunk sweep, detours, restore and pack passed")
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
