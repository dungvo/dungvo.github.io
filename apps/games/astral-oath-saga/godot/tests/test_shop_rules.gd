extends SceneTree
const Shop = preload("res://shop_rules.gd")
const Progress = preload("res://progression.gd")
var failures := 0
var checks := 0

func check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(message)

func _initialize() -> void:
	var u := {"id": "aren", "side": "player", "hp": 20, "max_hp": 20}
	Progress.initialize(u)
	check(Shop.quote(u, 24, "buy", "salve").affordable == false, "insufficient funds quote")
	check(Shop.transact(u, 24, "buy", "salve").is_empty(), "reject insufficient funds")
	var result := Shop.transact(u, 25, "buy", "salve")
	check(result.gold == 0 and result.unit.progression.salves == 2, "exact payment")
	check(u.progression.salves == 1, "input remains unchanged")
	check(Shop.transact(result.unit, result.gold, "buy", "salve").is_empty(), "no second purchase without funds")
	u.progression.salves = 5
	check(Shop.transact(u, 100, "buy", "salve").is_empty(), "inventory cap")
	check(Shop.quote(u, 100, "repair", "iron_sword").is_empty(), "full durability")
	u.progression.weapons.iron_sword = 47
	u.uses = 47
	result = Shop.transact(u, 9, "repair", "iron_sword")
	check(result.gold == 0 and result.unit.uses == 50, "repair equipped weapon")
	check(result.unit.progression.weapons.iron_sword == 50 and u.uses == 47, "durability and immutability")
	check(Shop.transact(result.unit, 100, "repair", "iron_sword").is_empty(), "cannot repair twice")
	u.progression.weapons.silver_sword = 0
	result = Shop.transact(u, 24, "repair", "silver_sword")
	check(result.gold == 0 and result.unit.progression.weapons.silver_sword == 8, "repair broken spare")
	check(result.unit.uses == 47, "spare repair leaves equipped weapon unchanged")
	check(Shop.transact(u, 100, "repair", "war_bow").is_empty(), "unowned weapon")
	check(Shop.transact(u, -1, "buy", "salve").is_empty(), "negative wallet")
	u.hp = 0
	check(Shop.transact(u, 100, "repair", "silver_sword").is_empty(), "defeated unit rejected")
	print("Shop checks: ", checks, "; failures: ", failures)
	quit(int(failures > 0))
