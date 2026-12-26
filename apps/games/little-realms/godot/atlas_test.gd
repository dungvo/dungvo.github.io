extends SceneTree

func _initialize():
 check.call_deferred()

func check():
 root.size=Vector2i(812,375)
 var game=load("res://Meadow.tscn").instantiate()
 root.add_child(game)
 game.no_save=true
 game.toggle_map()
 await process_frame
 await process_frame
 var atlas=game.atlas
 print("Canvas ",atlas.size," map ",atlas.card.get_global_rect())
 var bounds=Rect2(Vector2.ZERO,atlas.size)
 assert(bounds.encloses(atlas.card.get_global_rect()))
 for b in atlas.buttons:
  assert(b.size.y>=50 and b.size.x>=220)
  assert(atlas.card.get_global_rect().encloses(b.get_global_rect()))
 var touch=InputEventScreenTouch.new()
 touch.pressed=true
 touch.position=atlas.coord(game.trails.PLACES[6])
 atlas.on_map_touch(touch)
 assert(atlas.chosen==6)
 atlas.go.pressed.emit()
 assert(not atlas.visible and game.destination==6)
 print("PASS map bounds, points and navigation")
 quit()
