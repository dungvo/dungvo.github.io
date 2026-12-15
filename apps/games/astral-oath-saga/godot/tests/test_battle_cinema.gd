extends SceneTree
const C = preload("res://battle_cinema.gd")


func _initialize():
	assert(C.travel(0, false) == 0)
	assert(C.travel(.49, false) > .9)
	assert(C.travel(1, false) == 0)
	assert(C.travel(.49, true) == 0)
	assert(C.recoil(.3) == 0)
	assert(C.recoil(.59) > .9)
	assert(C.recoil(1) == 0)
	assert(C.pose(0) == 0 and C.pose(.25) == 1 and C.pose(.5) == 2 and C.pose(1) == 0)
	print("Battle cinema timing: 8 checks")
	quit()


func _init():
	const S = preload("res://counter_stage.gd")
	for row in 4:
		for rect in S.FRAMES[row]:
			assert(Rect2(Vector2.ZERO, S.POSES.get_size()).encloses(rect))
		assert(S.lift(row, .5, false, true) == 0)
		assert(S.lift(row, 1, true, true) == 0)
	assert(S.lift(1, .5, false, false) > 50)
	assert(S.phase(.5) == 2)
	print("PASS sprite bounds, hit/evade and landing")
