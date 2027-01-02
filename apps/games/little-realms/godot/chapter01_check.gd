extends SceneTree
func _initialize():
 call_deferred("run")
func run():
 var journey=load("res://Journey.tscn").instantiate()
 root.add_child(journey)
 await process_frame
 var g=journey.game
 g.set_process(false)
 assert(g.story.index==0 and g.big)
 for i in g.Story.STEPS.size():
  var id=g.story.current()[0]
  if g.where().distance_to(g.target)>g.Home.U*1.05:
   g.guide()
   assert(g.story.index==i,"remote interaction")
   g.walk_story()
   assert(g.walking,"route missing "+id)
   for j in 16000:
    g.advance(.025,Vector2.ZERO)
    if not g.walking:break
   assert(g.where().distance_to(g.target)<g.Home.U*1.05,"route blocked "+id+" at "+str(g.where())+" target "+str(g.target))
  var before=g.where()
  var yaw=g.yaw
  g.guide()
  if id in ["clue_a","clue_b","clue_c","clue_d"]:
   assert(g.confirm.disabled)
   g.focus_slider.value=50
   assert(not g.confirm.disabled)
   g.finish_inspect()
  if id=="map":
   assert(g.confirm.disabled)
   for k in 4:
    while g.rotations[k]!=0:g.rotate_tile(k)
   assert(not g.confirm.disabled)
   g.finish_inspect()
  if id=="day_root":
   assert(g.story.index==i)
   for j in 125:g.advance(.025,Vector2.ZERO)
  if id=="shrink":
   assert(g.anim=="shrink")
   for j in 85:g.advance(.025,Vector2.ZERO)
   assert(not g.big and is_equal_approx(g.factor,g.Home.TINY))
   assert(before.distance_to(g.where())<.01 and is_equal_approx(yaw,g.yaw))
  assert(g.story.index==i+1,"step not completed "+id)
  var snap=ConfigFile.new()
  g.story.encode(snap)
  var restored=g.Story.new()
  assert(restored.decode(snap) and restored.index==g.story.index and restored.items==g.story.items)
  assert(g.story.clues==restored.clues)
  print("C1_CHECK ",id)
 assert(g.story.completed and g.story.items=={"wrist_device":1})
 journey.free()
 await process_frame
 print("CHAPTER01_CHECK_PASS 26")
 quit()
