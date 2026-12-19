extends RefCounted

const VALLEY = preload("res://assets/valley.webp")

static func landscape(layer: TileMapLayer, data: Dictionary) -> Dictionary:
	var atlas := TileSetAtlasSource.new()
	atlas.texture = VALLEY
	atlas.texture_region_size = Vector2i(32, 32)
	layer.tile_set = TileSet.new()
	layer.tile_set.tile_size = Vector2i(32, 32)
	layer.tile_set.add_source(atlas, 0)
	var costs := {}
	for y in int(data.height):
		for x in int(data.width):
			var cell = Vector2i(x, y)
			costs[cell] = data.movement_cost[data.terrain_legend[data.rows[y][x]]]
			if x < 14:
				atlas.create_tile(cell)
	viewport(layer,0)
	return costs

static func viewport(layer: TileMapLayer, offset: int):
	for y in 9:
		for x in 14:
			var col := x + offset
			layer.set_cell(Vector2i(x,y),0,Vector2i(col if col<14 else 26-col,y),
				0 if col<14 else TileSetAtlasSource.TRANSFORM_FLIP_H)
