extends RefCounted
## Viewport math shared by map input; independent of combat and platform.
static func step(cell: Vector2i, direction: Vector2i, map_size: Vector2i) -> Vector2i:
	return (cell + direction).clamp(Vector2i.ZERO, (map_size - Vector2i.ONE).max(Vector2i.ZERO))

static func follow_x(cell_x: int, left: int, map_width: int, view_width: int) -> int:
	var index := clampi(left, 0, maxi(0, map_width - view_width))
	if cell_x <= index:
		index = cell_x - 1
	elif cell_x >= index + view_width - 1:
		index = cell_x - view_width + 2
	return clampi(index, 0, maxi(0, map_width - view_width))

static func edge_x(local_x: float, pixel_width: float) -> int:
	if local_x < 0.0 or local_x >= pixel_width:
		return 0
	if local_x < 16.0:
		return -1
	if local_x >= pixel_width - 16.0:
		return 1
	return 0
