extends RefCounted

const KIT = [
	["Hỏa Liên Trảm", 21, "ff824c"],
	["Song Nguyệt", 32, "89cfff"],
	["Phi Vũ", 22, "ffbe49"],
	["Mưa Sao", 31, "58ffcb"],
	["Tinh Tú", 20, "c58aff"],
	["Băng Kính", 33, "65e4ff"]
]
const EVADE = ["Hạ thấp", "Bật lùi", "Dịch ảnh"]
const HIT = 1.55
const WARN = 2.05
const RETURN = 3.2
const END = 4.05
const MAX_HP = 150
var hp = [2, 2, 2]
var enemy = MAX_HP
var active = 1
var clock = 0.0
var move_id = -1
var cooldown = [false, false, false]
var avoided = false
var rounds = 0


func done():
	return enemy == 0 or hp.max() == 0


func select(i):
	if move_id == -1 and not done() and i in range(3) and hp[i] > 0:
		active = i


func start(slot):
	if done() or move_id >= 0 or slot not in [0, 1] or (slot == 1 and cooldown[active]):
		return
	move_id = active * 2 + slot
	cooldown[active] = slot == 1
	clock = 0
	avoided = false
	rounds += 1


func can_evade():
	return move_id >= 0 and enemy > 0 and clock >= WARN and clock < RETURN and not avoided


func evade():
	if can_evade():
		avoided = true


func tick(dt):
	if move_id < 0 or dt <= 0:
		return
	var before = clock
	clock += dt
	if before < HIT and clock >= HIT:
		enemy = maxi(0, enemy - KIT[move_id][1])
	if before < RETURN and clock >= RETURN and enemy > 0 and not avoided:
		hp[active] -= 1
	if clock >= END or (enemy == 0 and clock >= WARN):
		move_id = -1
		clock = 0
		if hp[active] == 0 and not done():
			select(hp.find(hp.max()))
