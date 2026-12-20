extends SceneTree
const Nav = preload("res://map_navigation.gd")
var failed := false
func check(value: bool, message: String):
	if not value:
		failed = true
		push_error(message)
func _initialize():
	check(Nav.step(Vector2i.ZERO, Vector2i.LEFT, Vector2i(40,30)) == Vector2i.ZERO, "left bound")
	check(Nav.step(Vector2i(39,29), Vector2i.DOWN, Vector2i(40,30)) == Vector2i(39,29), "bottom bound")
	check(Nav.step(Vector2i(13,8), Vector2i.RIGHT, Vector2i(40,30)) == Vector2i(14,8), "cross viewport")
	check(Nav.follow_x(13,0,22,14) == 1, "single tile scroll")
	check(Nav.follow_x(14,1,22,14) == 2, "second tile scroll")
	check(Nav.follow_x(21,7,22,14) == 8, "east bound")
	check(Nav.follow_x(0,1,22,14) == 0, "west bound")
	check(Nav.follow_x(13,0,14,14) == 0, "small map no scroll")
	check(Nav.follow_x(39,25,40,14) == 26, "future wide map bounds")
	check(Nav.edge_x(447,448) == 1 and Nav.edge_x(0,448) == -1 and Nav.edge_x(200,448) == 0 and Nav.edge_x(448,448) == 0, "edge region")
	print("Map navigation checks complete")
	quit(1 if failed else 0)
