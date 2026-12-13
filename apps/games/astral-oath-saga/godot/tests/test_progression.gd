extends SceneTree
const P = preload("res://progression.gd")
const T = preload("res://turn_controller.gd")
var failures := 0
var count := 0

func check(value: bool, description: String) -> void:
	count += 1
	if not value:
		failures += 1
		push_error(description)

func make_unit() -> Dictionary:
	var u := {"id": "aren", "side": "player", "cell": Vector2i.ZERO, "move": 2, "hp": 20, "max_hp": 20, "power": 5, "accuracy": 100, "def": 2, "uses": 50, "max_range": 1}
	P.initialize(u)
	return u

func _initialize() -> void:
	var u := make_unit()
	check(u.progression.level == 1 and u.progression.weapons.size() == 2, "starter inventory")
	check(not P.equip(u, "war_bow"), "unowned weapon rejected")
	check(P.equip(u, "silver_sword") and u.might == 2 and u.uses == 8, "equip limited weapon")
	u.uses = 7
	P.sync_uses(u)
	check(P.equip(u, "iron_sword") and P.equip(u, "silver_sword") and u.uses == 7, "weapon durability persists")
	check(not P.use_salve(u) and u.progression.salves == 1, "full HP cannot waste salve")
	u.hp = 15
	check(P.use_salve(u) and u.hp == 20 and u.progression.salves == 0, "heal capped")
	check(not P.use_salve(u), "no duplicate item")
	var boosted := P.combat_projection(u, "crescent")
	check(boosted.might == 6 and u.might == 2, "temporary bonus")
	check(not P.can_skill(u, "aim"), "wrong class skill rejected")
	var gain := P.award(u, 220)
	check(gain.level_after == 3 and u.progression.xp == 20 and u.max_hp == 24 and u.power == 7 and u.def == 3, "level rollover and growth")
	P.award(u, 5000)
	check(u.progression.level == 20 and u.progression.xp == 0, "level cap")
	var actor := make_unit()
	var foe := {"id": "guard", "side": "enemy", "cell": Vector2i.RIGHT, "hp": 30, "move": 1, "uses": 10, "power": 2, "accuracy": 100, "max_range": 1}
	var t := T.new(Vector2i(4, 2), {}, {"aren": actor, "guard": foe}, {}, 42)
	var normal := t.forecast("aren", "guard")
	var skill := t.forecast("aren", "guard", "crescent")
	check(skill.attack.damage == normal.attack.damage + 4, "skill preview")
	check(t.unit_snapshot("aren").progression.charges == 2, "preview free")
	check(t.attack("aren", "guard", "aim").is_empty(), "illegal skill cannot attack")
	var action := t.attack("aren", "guard", "crescent")
	check(not action.is_empty() and t.unit_snapshot("aren").progression.charges == 1, "skill spent on attack")
	check(action.events[0].skill_id == "crescent", "committed skill identity feeds animation")
	check(action.events.size() == 2 and action.events[1].skill_id == "", "counter has no active skill overlay")
	check(t.unit_snapshot("aren").might == 0 and t.unit_snapshot("aren").progression.xp >= 10, "no permanent bonus, XP awarded")
	check(not t.equip_item("aren", "silver_sword") and not t.use_item("aren", "salve"), "locked during animation")
	t.finish_animation(action.animation_id)
	check(not t.attack("aren", "guard").has("events") and not t.use_item("aren", "salve"), "spent actor blocked")
	actor = make_unit()
	actor.hp = 10
	t = T.new(Vector2i(4, 2), {}, {"aren": actor, "guard": foe}, {}, 42)
	var move := t.move_unit("aren", Vector2i.DOWN)
	t.finish_animation(move.animation_id)
	check(t.use_item("aren", "salve") and t.unit_snapshot("aren").hp == 20, "item after movement")
	check(not t.cancel_move("aren") and t.end_phase("player"), "item commits move and action")
	check(actor.hp == 10 and actor.progression.salves == 1, "retry input unmodified")
	var veteran := make_unit()
	check(not P.passive_active(veteran), "passive locked at level one")
	P.award(veteran, 100)
	veteran.hp = 10
	check(P.passive_active(veteran) and P.combat_projection(veteran, "").def == veteran.def + 2, "Aren low HP passive")
	check(veteran.def == 3, "passive does not mutate permanent defense")
	veteran.hp = 12
	check(P.combat_projection(veteran, "").def == veteran.def, "Aren threshold not active at high HP")
	var scout := make_unit()
	scout.id = "lia"
	P.initialize(scout)
	P.award(scout, 100)
	check(P.combat_projection(scout, "").accuracy == 110, "Lia accuracy passive")
	var healer := make_unit()
	healer.id = "neri"
	P.initialize(healer)
	P.award(healer, 100)
	healer.hp = 5
	check(P.heal_amount(healer) == 14 and P.use_salve(healer) and healer.hp == 19, "Neri enhanced medicine")
	actor = make_unit()
	foe.hp = 1
	foe["loot_id"] = "guard"
	t = T.new(Vector2i(4, 2), {}, {"aren": actor, "guard": foe}, {}, 42)
	action = t.attack("aren", "guard")
	check(action.loot_events.size() == 1 and t.gold() == 30, "enemy defeat grants gold")
	check(t.unit_snapshot("aren").progression.salves == 2, "enemy drop granted to killer")
	t.finish_animation(action.animation_id)
	check(not t.finish_animation(action.animation_id) and t.gold() == 30, "stale callback cannot duplicate loot")
	check(t.attack("aren", "guard").is_empty() and t.gold() == 30, "defeated target cannot grant loot twice")
	t = T.new(Vector2i(4, 2), {}, {"aren": actor, "guard": foe}, {}, 42)
	check(t.gold() == 0 and t.unit_snapshot("aren").progression.salves == 1, "retry resets attempt economy")
	print("Progression checks: ", count, "; failures: ", failures)
	quit(int(failures > 0))
