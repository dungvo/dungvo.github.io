extends SceneTree
func _initialize():call_deferred("run")
func tap(c):
 var position=c.get_global_rect().get_center()
 for down in [true,false]:
  var event=InputEventScreenTouch.new()
  event.index=0
  event.pressed=down
  event.position=root.get_screen_transform()*position
  Input.parse_input_event(event)
  await process_frame
  await process_frame
func run():
 assert("--chapter01-test" in OS.get_cmdline_user_args())
 var game=load("res://Chapter01.tscn").instantiate()
 root.add_child(game)
 for i in 6:await process_frame
 var g=game.game
 print("TOUCH ",root.get_screen_transform(),root.size,g.menu.get_global_rect(),g.paused)
 await tap(g.menu)
 assert(not g.paused)
 await tap(g.action)
 assert(g.story.index==1)
 await tap(g.action)
 assert(g.story.index==2)
 await tap(g.action)
 assert(g.story.index==3)
 await tap(g.follow)
 assert(g.walking)
 print("TOUCH_START_PASS")
 game.free()
 await process_frame
 quit()
