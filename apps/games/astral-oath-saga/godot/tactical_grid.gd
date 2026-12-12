class_name TacticalGrid
extends RefCounted
# Pure weighted movement; allies may be crossed but not occupied.
const DIRECTIONS = [Vector2i.RIGHT, Vector2i.DOWN, Vector2i.LEFT, Vector2i.UP]

static func movement(size: Vector2i, start: Vector2i, budget: int, terrain: Dictionary, allies: Dictionary, enemies: Dictionary) -> Dictionary:
	var costs: Dictionary = {}
	var previous: Dictionary = {}
	var stops: Dictionary = {}
	if budget < 0 or not _inside(size, start) or enemies.has(start):
		return {"costs": costs, "previous": previous, "stops": stops}
	costs[start] = 0
	var frontier: Array[Vector2i] = [start]
	while not frontier.is_empty():
		var best := 0
		for i in range(1, frontier.size()):
			if int(costs[frontier[i]]) < int(costs[frontier[best]]):
				best = i
		var cell: Vector2i = frontier[best]
		frontier.remove_at(best)
		for direction in DIRECTIONS:
			var next: Vector2i = cell + direction
			if not _inside(size, next) or enemies.has(next):
				continue
			var step := int(terrain.get(next, 1))
			if step <= 0:
				continue
			var total := int(costs[cell]) + step
			if total > budget or (costs.has(next) and total >= int(costs[next])):
				continue
			costs[next] = total
			previous[next] = cell
			if not frontier.has(next):
				frontier.append(next)
	for cell in costs:
		if cell == start or not allies.has(cell):
			stops[cell] = costs[cell]
	return {"costs": costs, "previous": previous, "stops": stops}

static func path(result: Dictionary, start: Vector2i, target: Vector2i) -> Array[Vector2i]:
	var route: Array[Vector2i] = []
	if not result.get("stops", {}).has(target):
		return route
	var previous: Dictionary = result.get("previous", {})
	var cell := target
	while cell != start:
		route.push_front(cell)
		if not previous.has(cell) or route.size() > previous.size():
			return []
		cell = previous[cell]
	route.push_front(start)
	return route

static func _inside(size: Vector2i, cell: Vector2i) -> bool:
	return cell.x >= 0 and cell.y >= 0 and cell.x < size.x and cell.y < size.y
