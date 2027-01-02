extends SceneTree
# Run in a clean temporary XDG_DATA_HOME with -- --chapter01-test.
# Synthetic events enter via the viewport. Accelerate only simulation time.
var g
var render=false
var travel=0.
func _initialize():
 render=DisplayServer.get_name()!="headless"
 if render:RenderingServer.render_loop_enabled=false
 call_deferred("run")
func settle():
 for f in 4:await process_frame
func shot(label):
 if not render:return
 await settle()
 RenderingServer.force_draw(true,.032)
 var img=root.get_texture().get_image()
 assert(img!=null)
 assert(img.save_jpg(OS.get_environment("C01_SHOTS")+"/"+label+".jpg",.91)==OK)
 print("SCREEN ",label)
func click(node):
 assert(node.is_visible_in_tree(),"hidden "+node.name)
 var area=node.get_global_rect()
 assert(Rect2(Vector2.ZERO,root.get_visible_rect().size).encloses(area),"offscreen "+node.name+str(area))
 var pos=area.get_center()
 var move=InputEventMouseMotion.new()
 move.position=pos
 root.push_input(move,true)
 for down in [true,false]:
  var em=InputEventMouseButton.new()
  em.button_index=MOUSE_BUTTON_LEFT
  em.pressed=down
  em.position=pos
  root.push_input(em,true)
func press(key):
 for down in [true,false]:
  var e=InputEventKey.new()
  e.keycode=key
  e.pressed=down
  root.push_input(e,true)
func simulate(seconds):
 for frame in ceili(seconds/.025):
  g.advance(.025,Vector2.ZERO)
 g.refresh(false,.1)
func run():
 assert("--chapter01-test" in OS.get_cmdline_user_args())
 var scene=load(ProjectSettings.get_setting("application/run/main_scene")).instantiate()
 root.add_child(scene)
 g=scene.game
 g.set_process(false)
 await settle()
 assert(g.dialog_open)
 await shot("01-intro")
 click(g.menu)
 await settle()
 assert(not g.paused)
 await shot("02-bedroom")
 for i in 26:
  assert(i==g.story.index)
  if i==14:
   click(g.clue_choices[2])
   assert(g.story.current()[0]=="clue_d")
   var disk=ConfigFile.new()
   g.story.encode(disk)
   var reloaded=g.Story.new()
   assert(reloaded.decode(disk) and reloaded.current()[0]=="clue_d")
  var id=g.story.current()[0]
  print("INPUT ",i," ",id)
  g.refresh(true)
  await settle()
  if g.follow.visible:
   click(g.follow)
   assert(g.walking,"no route "+id)
   for n in 9000:
    travel+=.025
    g.advance(.025,Vector2.ZERO)
    if not g.walking:break
   g.refresh(true)
   await settle()
  assert(g.action.visible and not g.action.disabled,"cannot interact "+id)
  if id in ["mother","guava_a","day_root","device"]:await shot(id)
  if id=="day_root":print("DOG_DISTANCE ",g.dog_actor.position.distance_to(g.hero.position)/g.Home.U)
  if id=="bed":assert(not g.grove.motif.visible)
  if id=="bed":press(KEY_E)
  else:click(g.action)
  await settle()
  if id.begins_with("clue_"):
   assert(g.confirm.disabled and g.inspect_mode==id)
   if id=="clue_a":
    click(g.zoom_lens)
    await settle()
   click(g.focus_slider)
   await settle()
   assert(not g.confirm.disabled,"focus")
   if id=="clue_a":await shot("03-lens")
   click(g.confirm)
  elif id=="map":
   await shot("04-puzzle")
   for k in 4:
    for turn in 4:
     if g.rotations[k]==0:break
     click(g.tiles[k])
   assert(not g.confirm.disabled)
   click(g.confirm)
   await settle()
   assert(g.inspect_mode=="map_view")
   await shot("05-map")
   press(KEY_ESCAPE)
  elif id=="day_root":
   simulate(3.1)
  elif id=="night":
   assert(g.confirm.disabled)
   click(g.answers.get_child(0))
   assert(g.confirm.disabled)
   await settle()
   await shot("06-night")
   click(g.answers.get_child(1))
   click(g.confirm)
  elif id=="shrink":
   assert(g.anim=="shrink")
   simulate(2.3)
   assert(g.story.completed and not g.big and not g.grove.motif.visible and g.hero.body.mesh==g.jacket)
   await shot("08-tiny")
   simulate(4.)
   await settle()
   assert(g.recalled.visible)
   if render:assert(g.photos.size()==6)
   click(g.memory_skip)
   await settle()
   await shot("09-ending")
   click(g.memory_again)
   assert(g.recalled.visible)
   press(KEY_ESCAPE)
   await settle()
  await settle()
  if g.dialog_open:
   if id=="father":await shot("dialog")
   click(g.menu)
   await settle()
  g.refresh(true)
  await settle()
  if id=="flashlight":
   press(KEY_B)
   await settle()
   assert(g.bag_open)
   await shot("07-bag")
   click(g.light_button)
   assert(not g.flashlight_node.visible)
   click(g.light_button)
   click(g.map_btn)
   assert(g.inspect_mode=="map_view" and g.map_view.night)
   press(KEY_ESCAPE)
   await settle()
   click(g.menu)
   await settle()
  assert(g.story.index==i+1,"stuck at "+id)
 assert(g.replay_btn.visible and g.modal.visible)
 click(g.replay_btn)
 await settle()
 assert(g.story.index==0 and g.big)
 print("C01_INPUT_PASS 26, guided walking seconds ",travel)
 scene.free()
 await process_frame
 quit()
