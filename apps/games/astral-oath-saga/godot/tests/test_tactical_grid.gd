extends SceneTree
const Grid = preload("res://tactical_grid.gd")
var failures := 0
var checks := 0

func check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(message)

func _initialize() -> void:
	var start := Vector2i(0, 0)
	var target := Vector2i(2, 0)
	var terrain := {Vector2i(1, 0): 5}
	var result := Grid.movement(Vector2i(3, 2), start, 4, terrain, {}, {})
	check(result.stops.get(target, -1) == 4, "Cheaper detour")
	check(Grid.path(result, start, target) == [start, Vector2i(0,1), Vector2i(1,1), Vector2i(2,1), target], "Detour path")
	check(not result.stops.has(Vector2i(1,0)), "Budget excludes expensive tile")
	result = Grid.movement(Vector2i(3,1), start, 2, {}, {Vector2i(1,0): true}, {})
	check(not result.stops.has(Vector2i(1,0)), "Cannot stop on ally")
	check(result.stops.has(target), "Can cross ally")
	check(Grid.path(result,start,Vector2i(1,0)).is_empty(), "Cannot route to ally")
	result = Grid.movement(Vector2i(3,1), start, 3, {}, {}, {Vector2i(1,0): true})
	check(not result.stops.has(target), "Enemy blocks passage")
	result = Grid.movement(Vector2i(3,1), start, 3, {Vector2i(1,0): 0}, {}, {})
	check(not result.stops.has(target), "Impassable terrain")
	result = Grid.movement(Vector2i(3,1), start, 0, {}, {}, {})
	check(result.stops.size() == 1, "Zero budget")
	check(Grid.path(result,start,start) == [start], "Stay in place")
	check(Grid.movement(Vector2i(3,1), Vector2i(-1,0), 3, {}, {}, {}).stops.is_empty(), "Invalid origin")
	check(Grid.movement(Vector2i(3,1), start, -1, {}, {}, {}).stops.is_empty(), "Invalid budget")
	print("Tactical grid: ", checks, " checks; failures=", failures)
	quit(1 if failures else 0)
