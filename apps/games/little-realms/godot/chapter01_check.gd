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
 assert(g.dialog_open)
 g.resume()
 var legacy_path="user://lr-journey-v1.cfg"
 var legacy_before=FileAccess.get_file_as_bytes(legacy_path) if FileAccess.file_exists(legacy_path) else PackedByteArray()
 var slot="user://lr-chapter01-qa-%s.cfg"%Time.get_ticks_usec()
 g.save_slot=slot
 g.memory_only=false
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
   assert(g.confirm.disabled and g.clue_sheet.visible and g.clue_sheet.clarity<.5)
   if id=="clue_a":g.magnify()
   g.focus_slider.value=50
   assert(not g.confirm.disabled and g.clue_sheet.clarity==1.)
   g.finish_inspect()
  if id=="map":
   assert(g.confirm.disabled and g.paper_grid.visible and g.tile_art.size()==4)
   g.rotate_tile(0)
   g.reset_map()
   for k in 4:
    while g.rotations[k]!=0:g.rotate_tile(k)
   assert(not g.confirm.disabled)
   g.finish_inspect()
   assert(g.inspect_mode=="map_view" and not g.map_view.night)
   g.close_inspect()
  if id=="day_root":
   assert(g.story.index==i and g.props.day_map.visible)
   for j in 125:g.advance(.025,Vector2.ZERO)
  if id=="night":
   assert(g.story.snapshot_day and not g.story.night_mark_seen and g.inspect_mode=="night")
   assert(not g.old_map.night and g.new_map.night and g.confirm.disabled)
   g.choose_night(2)
   g.finish_inspect()
   assert(g.story.index==i and g.confirm.disabled)
   g.close_inspect()
   g.guide()
   assert(g.confirm.disabled)
   g.choose_night(1)
   assert(not g.confirm.disabled)
   g.finish_inspect()
   assert(g.story.night_mark_seen)
   g.resume()
   g.bag()
   g.open_map_from_bag()
   assert(g.map_view.night and g.inspect_mode=="map_view")
   g.close_inspect()
   g.resume()
  if id=="shrink":
   assert(g.anim=="shrink")
   for j in 85:g.advance(.025,Vector2.ZERO)
   assert(not g.big and is_equal_approx(g.factor,g.Home.TINY))
   assert(before.distance_to(g.where())<.01 and is_equal_approx(yaw,g.yaw))
  if g.dialog_open:g.resume()
  assert(g.story.index==i+1,"step not completed "+id)
  var snap=ConfigFile.new()
  assert(snap.load(slot)==OK,"save missing "+id)
  var restored=g.Story.new()
  assert(restored.decode(snap) and restored.index==g.story.index and restored.items==g.story.items)
  assert(g.story.clues==restored.clues and g.story.normal_drop==restored.normal_drop)
  assert(restored.snapshot_day==g.story.snapshot_day and restored.night_mark_seen==g.story.night_mark_seen)
  assert(snap.get_value("chapter","position").distance_to(g.hero.position)<.01)
  print("C1_CHECK ",id)
 assert(g.story.completed and g.story.items=={"wrist_device":1})
 assert(g.story.normal_drop.has("backpack") and g.story.normal_drop.has("flashlight"))
 var ending=g.hero.position
 g.story=g.Story.new()
 g.restore()
 assert(g.story.completed and g.hero.position.distance_to(ending)<.01 and not g.big)
 g.restart_chapter()
 assert(g.story.index==0 and g.big and g.story.items.is_empty())
 assert((FileAccess.get_file_as_bytes(legacy_path) if FileAccess.file_exists(legacy_path) else PackedByteArray())==legacy_before)
 DirAccess.remove_absolute(ProjectSettings.globalize_path(slot))
 print("CHAPTER01_SAVE_REPLAY_PASS")
 journey.free()
 await process_frame
 print("CHAPTER01_CHECK_PASS 26")
 quit()
