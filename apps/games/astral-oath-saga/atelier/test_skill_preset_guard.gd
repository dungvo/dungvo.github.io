extends SceneTree

func _initialize():
	var skill = preload("res://skill_definition.gd").new()
	skill.configure(0, 1)
	var original = skill.config()
	for pair in [[-1, 0], [3, 0], [0, -1], [0, 6]]:
		skill.configure(pair[0], pair[1])
		assert(skill.config() == original)
	for bad in [true, "1", 2, null]:
		var data = original.duplicate()
		data.version = bad
		assert(not skill.restore(data))
		assert(skill.config() == original)
	for bad in [1e100, INF, NAN, 30.5, true, "100"]:
		var data = original.duplicate()
		data.intensity = bad
		assert(not skill.restore(data))
		assert(skill.config() == original)
	var batch = skill.variants()
	assert(batch.size() == 6)
	for i in batch.size():
		var copy = preload("res://skill_definition.gd").new()
		assert(copy.restore(batch[i]))
		assert(copy.element == i and copy.form == skill.form)
	assert(skill.config() == original)
	print("PASS: preset bounds, atomic rejection, six variant round trips")
	quit()
