extends SceneTree
const Definition = preload("res://skill_definition.gd")


func _initialize():
	var count = 0
	for shape in 3:
		var base = Definition.new().configure(shape, 0)
		for data in base.variants():
			var restored = Definition.new()
			assert(restored.restore(JSON.parse_string(JSON.stringify(data))))
			assert(restored.config() == data)
			var bad = data.duplicate()
			bad.duration_ms = 0
			assert(not restored.restore(bad))
			assert(restored.config() == data)
			assert(restored.form == shape)
			count += 1
	assert(not Definition.new().restore({"version": 2}))
	print("PASS: ", count, " skill combinations and invalid configurations")
	quit()
