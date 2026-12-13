extends SceneTree
const C = preload("res://battle_cinema.gd")
func _initialize():
	assert(C.travel(0,false)==0)
	assert(C.travel(.49,false)>.9)
	assert(C.travel(1,false)==0)
	assert(C.travel(.49,true)==0)
	assert(C.recoil(.3)==0)
	assert(C.recoil(.59)>.9)
	assert(C.recoil(1)==0)
	assert(C.pose(0)==0 and C.pose(.25)==1 and C.pose(.5)==2 and C.pose(1)==0)
	print("Battle cinema timing: 8 checks")
	quit()
