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
			atlas.create_tile(cell)
			layer.set_cell(cell, 0, cell)
	return costs
