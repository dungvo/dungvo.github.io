extends RefCounted


static func landscape(layer: TileMapLayer, data: Dictionary) -> Dictionary:
	var atlas := TileSetAtlasSource.new()
	var pixels := Image.create(448, 288, false, Image.FORMAT_RGBA8)
	var rng := RandomNumberGenerator.new()
	rng.seed = 314
	var costs := {}
	for y in int(data.height):
		for x in int(data.width):
			var cell := Vector2i(x, y)
			var ground = data.rows[y][x]
			costs[cell] = data.movement_cost[data.terrain_legend[ground]]
			var origin := cell * 32
			var road = y in [3, 6] and x > 2
			for j in 32:
				for i in 32:
					var p := origin + Vector2i(i, j)
					var light := (
						sin(p.x * .1 + sin(p.y * .17))
						+ cos(p.y * .15 + p.x * .06)
						+ rng.randf_range(-.25, .25)
					)
					var color = ["53684d", "647b51", "839352", "9ca860"][clampi(
						int(light + 2), 0, 3
					)]
					if road and abs(j - 16) < 10 + sin(p.x * .2) * 2 + rng.randf() * 2:
						color = "b49364" if light < 1 else "cdad77"
					if ground == "~":
						var edge := mini(i, 31 - i) + int(sin(p.y * .32) * 2)
						color = "31607a" if light < 0 else "427d90"
						if edge < 3:
							color = "514b42" if edge < 1 else "89b5ac"
						elif rng.randf() < .012:
							color = "acd4c5"
					if ground == "=":
						color = ["4b3833", "dcaa6c", "ab7145", "985e3d"][i % 4]
						if j in [1, 2, 3, 28, 29, 30]:
							color = "edbe78" if j in [1, 28] else "55372c"
					pixels.set_pixelv(p, Color(color))
			if ground == "." and not road:
				for tuft in 9:
					var base = origin + Vector2i(rng.randi_range(2, 28), rng.randi_range(4, 30))
					pixels.fill_rect(Rect2i(base, Vector2i(3, 1)), Color("435c44"))
					pixels.set_pixelv(base + Vector2i(0, -1), Color("bcc36b"))
					pixels.set_pixelv(base + Vector2i(2, -1), Color("afbb67"))
					if tuft == 1 and (x + y) % 3 == 0:
						pixels.fill_rect(
							Rect2i(base + Vector2i(1, -3), Vector2i(2, 2)), Color("ffe4a3")
						)
			if ground == "f":
				for tree in [Vector2i(16, 1), Vector2i(8, 10), Vector2i(23, 9)]:
					pixels.fill_rect(
						Rect2i(origin + tree + Vector2i(-2, 15), Vector2i(5, 6)), Color("443738")
					)
					for row in 18:
						var width := 1 + int(row * .35) + row % 5
						for dx in range(-width, width + 1):
							var shade := clampi(
								int((dx + row % 6 + row * .25 + rng.randf() * 3) / 4), 0, 3
							)
							pixels.set_pixelv(
								origin + tree + Vector2i(dx, row),
								Color(["b4bf60", "69904c", "34634a", "203f3c"][shade])
							)
	atlas.texture = ImageTexture.create_from_image(pixels)
	atlas.texture_region_size = Vector2i(32, 32)
	layer.tile_set = TileSet.new()
	layer.tile_set.tile_size = Vector2i(32, 32)
	layer.tile_set.add_source(atlas, 0)
	for cell in costs:
		atlas.create_tile(cell)
		layer.set_cell(cell, 0, cell)
	return costs


const FIGURE = [
	"    ####    ",
	"   #hhhl##  ",
	"  #hlhhhh#  ",
	"  #hhhs#hh# ",
	"  #h#sssss# ",
	"  #hs#ss#s# ",
	"   #ssssw#  ",
	"  ##gggg##  ",
	" #cww#ccww# ",
	" #cbwggbw#  ",
	"#cc#bbbc#s# ",
	"#cb#gggg##  ",
	"#b#cc#bc#   ",
	"##wb# #bw#  ",
	" #gg# #gg#  ",
	" #### ####  "
]


static func sprite(id: String) -> Texture2D:
	var enemy := id in ["boss", "archer", "guard"]
	var palette := {
		"#": "19182d",
		"g": "ffc960",
		"s": "f4b682",
		"w": "fff6d2",
		"b": "722039" if enemy else "243680",
		"c": "e04737" if enemy else "348cea",
		"h":
		{"aren": "413373", "lia": "c55639", "neri": "ebcf85", "boss": "502044"}.get(id, "69708d"),
		"l": "ffe69b"
	}
	if id == "neri":
		palette.c = "48dbac"
	var img := Image.create(12, 16, false, Image.FORMAT_RGBA8)
	for y in 16:
		for x in 12:
			var key = FIGURE[y][x]
			if key != " ":
				img.set_pixel(x, y, Color(palette[key]))
	if id == "boss":
		for x in range(3, 10):
			img.set_pixel(x, 1, Color.GOLD)
			if x % 3 == 0:
				img.set_pixel(x, 0, Color.GOLD)
	return ImageTexture.create_from_image(img)
