extends SceneTree
func _initialize():
 call_deferred("exercise")

func exercise():
 var g=preload("res://GroveLight.tscn").instantiate()
 root.add_child(g)
 g.set_process(false)
 assert(g.scout_head and g.scout_head.name=="Head")
 assert(g.rigs[0].size()==4 and g.rigs[0][0].name=="LeftLeg")
 assert(g.scout_head.mesh.surface_get_arrays(0)[Mesh.ARRAY_COLOR].size()>1000)
 var start=g.pos
 assert(g.models.size()==2 and g.models[0].visible and not g.models[1].visible)
 assert(g.art.vertex_count<g.art.triangle_count*2)
 var near=g.cam.fov
 assert(g.stage==0 and not g.lamp.visible and g.light.visible)
 assert(not g.can_walk(Vector2(1.4, g.art.creek(1.4))))
 assert(not g.can_walk(Vector2(2.65,-1.3)))
 assert(g.can_walk(Vector2(0,1.15)))
 # At constant heading, the planted ankle should not slide along the bridge.
 assert(g.scout_boot.size()==2 and g.scout_shin.size()==2 and g.scarf.name=="Scarf")
 var contacts=0
 var worst_slip=0.
 var highest=0.
 var tail_max=0.
 var arm_max=0.
 for i in range(130):
  var previous=g.scout_boot[0].global_position
  var phase=fposmod(g.stride/TAU,1.)
  g.advance(Vector2.UP,1./60.)
  var ankle=g.scout_boot[0].global_position
  var next=fposmod(g.stride/TAU,1.)
  if g.pos.y<2. and phase<next and next<.5:
   contacts+=1
   worst_slip=maxf(worst_slip,abs(previous.z-ankle.z))
   assert(abs(ankle.y-.23*g.SCOUT_SCALE-g.art.floor_at(ankle.x,ankle.z)-.034)<.002)
  if g.pos.y<2. and next>.5:
   highest=maxf(highest,ankle.y-.23*g.SCOUT_SCALE-g.art.floor_at(ankle.x,ankle.z)-.034)
  tail_max=maxf(tail_max,g.scarf.rotation.z)
  arm_max=maxf(arm_max,g.limbs[1].rotation.x)
 assert(contacts>15 and worst_slip<.0001 and highest>.055)
 assert(arm_max>.25 and tail_max>.16)
 print("R4 planted samples ",contacts," max longitudinal drift/step ",worst_slip," lift ",highest)
 assert(g.stage==1 and g.pos.y<1. and g.pos.y>0.)
 var picked=g.pos
 var travelled=g.travelled
 var heading=g.hero.rotation.y
 g.switch_model()
 assert(g.pos==picked and g.cam.fov==near and g.hero.rotation.y==heading)
 assert(g.travelled==travelled and g.stage==1 and g.light.visible)
 assert(g.mode==1 and g.models[1].visible and not g.models[0].visible)
 assert(abs(g.travelled*TAU/.62-g.stride)<.01)
 for i in range(100): g.advance(Vector2.UP,1./60.)
 assert(g.stage==2 and g.lamp.visible and not g.light.visible)
 g.switch_model()
 assert(g.stage==2 and g.mode==0 and g.lamp.visible and g.tracks.visible)
 var end=g.pos
 for i in range(10):g.advance(Vector2.UP,1./60.)
 assert(g.pos==end and g.pos.y>=-1.32)
 var frozen=g.stride
 for i in range(20):g.advance(Vector2.UP,1./60.)
 assert(g.stride==frozen and is_zero_approx(g.gait))
 assert(abs(g.scout_boot[0].position.z)<.001 and abs(g.scout_boot[1].position.z)<.001)
 g.close_up=true
 for i in range(220):g.advance(Vector2.DOWN,1./60.)
 assert(g.pos.y>3. and g.cam.fov<41 and g.stage==2)
 g.reset()
 assert(g.pos==start and g.stage==0 and not g.lamp.visible)
 print("PASS VB01 creek, collision, gait, spark, lamp, return and reset")
 quit()
