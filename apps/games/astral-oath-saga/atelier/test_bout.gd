extends SceneTree
const Battle = preload("res://bout.gd")


func _initialize():
	var b = Battle.new()
	for i in [1, 0, 2]:
		b.select(i)
		for slot in [1, 0]:
			b.start(slot)
			b.select((i + 1) % 3)
			b.start(1 - slot)
			assert(b.move_id == 2 * i + slot)
			b.evade()
			assert(not b.avoided)
			b.tick(1.54)
			var old = b.enemy
			b.tick(.52)
			assert(
				(
					b.enemy
					== maxi(0, old - Battle.KIT[b.move_id if b.move_id >= 0 else i * 2 + slot][1])
				)
			)
			b.evade()
			b.tick(4)
			assert(b.hp[i] == 2)
			if slot == 1:
				b.start(1)
				assert(b.move_id == -1)
	assert(b.done() and b.enemy == 0)
	b = Battle.new()
	for i in 6:
		b.start(0)
		b.tick(3.21)
		b.evade()
		assert(not b.avoided)
		b.tick(1)
	assert(b.done() and b.hp.max() == 0 and b.enemy > 0)
	b.start(1)
	assert(b.move_id == -1)
	print("PASS six moves, selection lock, cooldown, early/late dodge, KO, win and loss")
	quit()
