extends SceneTree
func _initialize():
 run.call_deferred()

func run():
 var game=load("res://Meadow.tscn").instantiate()
 root.add_child(game)
 game.no_save=true
 game.set_process(false)
 game.set_physics_process(false)
 var points=game.trails.PLACES.duplicate()
 points.append(game.trails.HILL)
 var fails=0
 var total=0
 for a in points:
  for i in 10:
   if a==points[i]:continue
   game.teleport(a)
   game.navigate(i)
   for tick in 2300:
    game._physics_process(1./30.)
    if game.destination<0:break
   if game.destination>=0 or game.trails.flat(game.hero.position).distance_to(points[i])>2.31:
    print("FAIL ",a," -> ",i," at ",game.hero.position)
    fails+=1
   total+=1
   await process_frame
 print("Routes ",total-fails,"/",total)
 game.queue_free()
 quit(1 if fails>0 else 0)
