extends SceneTree
var game
func _initialize():
 call_deferred("check")

func cross(back=false):
 game.change_scale(back)
 assert(game.transition==0.)
 game._process(.45)
 game._process(.45)
 assert(game.transition<0. and game.large==game.yard.visible and game.field.visible!=game.large)

func check():
 root.size=Vector2i(812,375)
 game=load("res://Meadow.tscn").instantiate()
 game.store_path="user://lens_test_%d.cfg"%OS.get_process_id()
 root.add_child(game)
 game.no_save=true
 game.set_process(false)
 game.set_physics_process(false)
 var start=game.hero.position
 game.elapsed=0.
 game.update_scene(240.)
 assert(is_equal_approx(game.elapsed,5.))
 game.toggle_flight()
 assert(not game.flying)
 cross()
 game.update_scene(1.)
 assert(is_equal_approx(game.elapsed,6.))
 await process_frame
 await process_frame
 assert(game.yard_controls.position.x>=0 and game.yard_controls.get_global_rect().end.x<=game.joy.size.x)
 cross(true)
 assert(game.hero.position.is_equal_approx(start))
 for i in 3:
  cross()
  game.guide_yard(i)
  for j in 600:
   game._physics_process(1./30.)
   if game.yard.goal<0:break
  print("Yard ",i," ",game.hero.position)
  assert(game.yard.goal<0 and game.yard.nearby(game.hero.position)==i)
  game.no_save=false
  game.save_state()
  game.large=false
  game.hero.position=Vector3.ZERO
  game.load_state()
  game.no_save=true
  assert(game.large and game.yard.nearby(game.hero.position)==i)
  cross()
  assert(game.mission==i)
  game.rest(20. if i==0 else 7.)
  for j in 360:
   game._physics_process(1./30.)
   if game.destination<0:break
  assert(game.destination<0)
  if i!=1:
   assert(game.light_count()==i)
   game.rest(7. if i==0 else 20.)
   game._physics_process(.03)
  assert(game.light_count()==i+1)
 game.toggle_flight()
 var ground=game.hero.position.y
 for j in 60:game._physics_process(.033)
 assert(game.hero.wings[0].visible and game.flying and game.hero.position.y>ground+8.)
 game.toggle_flight()
 for j in 60:game._physics_process(.033)
 assert(not game.hero.wings[0].visible and not game.flying and is_equal_approx(ground,game.hero.position.y))
 DirAccess.remove_absolute(ProjectSettings.globalize_path(game.store_path))
 print("PASS two clocks, return, yard save, three portals, light conditions, flight and landing")
 quit()
