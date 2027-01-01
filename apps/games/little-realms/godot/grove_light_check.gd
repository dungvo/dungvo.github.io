extends SceneTree
func _initialize():
 call_deferred("exercise")

func exercise():
 var g=preload("res://GroveLight.tscn").instantiate()
 root.add_child(g)
 g.set_process(false)
 var start=g.pos
 assert(g.stage==0 and not g.lamp.visible and g.light.visible)
 assert(not g.can_walk(Vector2(1.4, g.art.creek(1.4))))
 assert(not g.can_walk(Vector2(2.65,-1.3)))
 assert(g.can_walk(Vector2(0,1.15)))
 for i in range(130): g.advance(Vector2.UP,1./60.)
 assert(g.stage==1 and g.pos.y<1. and g.pos.y>0.)
 assert(abs(g.travelled*TAU/.62-g.stride)<.01)
 for i in range(100): g.advance(Vector2.UP,1./60.)
 assert(g.stage==2 and g.lamp.visible and not g.light.visible)
 var end=g.pos
 for i in range(10):g.advance(Vector2.UP,1./60.)
 assert(g.pos==end and g.pos.y>=-1.32)
 g.close_up=true
 for i in range(220):g.advance(Vector2.DOWN,1./60.)
 assert(g.pos.y>3. and g.cam.fov<41 and g.stage==2)
 g.reset()
 assert(g.pos==start and g.stage==0 and not g.lamp.visible)
 print("PASS VB01 creek, collision, gait, spark, lamp, return and reset")
 quit()
