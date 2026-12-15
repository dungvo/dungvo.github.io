extends SceneTree


func _initialize():
	var state = preload("res://legacy.gd").new()
	state.train(40)
	state.inherit_at(1)
	assert(state.cap == 40 and state.xp == 0)
	state.equip(1)
	assert(state.equipped == "")
	state.inherit_at(0)
	state.train(39)
	assert(state.xp == 0 and state.level == 40)
	for i in 20:
		state.train(40)
	assert(state.level == 45 and state.xp == 0)
	state.equip(1)
	assert(state.equipped == "Thiên Cung")
	state.inherit_at(1)
	for i in 30:
		state.train(40)
	state.equip(2)
	assert(state.level == 50 and state.xp == 0 and state.equipped == "Tinh Trượng")
	print("PASS: inheritance, overlevel XP, caps, equipment")
	quit()
