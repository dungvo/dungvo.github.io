extends RefCounted
## Original proposed character artwork. Explicit preloads keep assets in exports.
const MAP := {
	"aren": [preload("res://assets/characters/aren_map_idle.svg"), preload("res://assets/characters/aren_map_walk.svg")],
	"lia": [preload("res://assets/characters/lia_map_idle.svg"), preload("res://assets/characters/lia_map_walk.svg")],
	"neri": [preload("res://assets/characters/neri_map_idle.svg"), preload("res://assets/characters/neri_map_walk.svg")],
	"guard": [preload("res://assets/characters/guard_map_idle.svg"), preload("res://assets/characters/guard_map_walk.svg")],
	"archer": [preload("res://assets/characters/archer_map_idle.svg"), preload("res://assets/characters/archer_map_walk.svg")],
	"boss": [preload("res://assets/characters/boss_map_idle.svg"), preload("res://assets/characters/boss_map_walk.svg")],
}
const BATTLE := {
	"aren": [preload("res://assets/characters/aren_battle_idle.svg"), preload("res://assets/characters/aren_battle_windup.svg"), preload("res://assets/characters/aren_battle_strike.svg"), preload("res://assets/characters/aren_battle_hurt.svg")],
	"lia": [preload("res://assets/characters/lia_battle_idle.svg"), preload("res://assets/characters/lia_battle_windup.svg"), preload("res://assets/characters/lia_battle_strike.svg"), preload("res://assets/characters/lia_battle_hurt.svg")],
	"neri": [preload("res://assets/characters/neri_battle_idle.svg"), preload("res://assets/characters/neri_battle_windup.svg"), preload("res://assets/characters/neri_battle_strike.svg"), preload("res://assets/characters/neri_battle_hurt.svg")],
	"guard": [preload("res://assets/characters/guard_battle_idle.svg"), preload("res://assets/characters/guard_battle_windup.svg"), preload("res://assets/characters/guard_battle_strike.svg"), preload("res://assets/characters/guard_battle_hurt.svg")],
	"archer": [preload("res://assets/characters/archer_battle_idle.svg"), preload("res://assets/characters/archer_battle_windup.svg"), preload("res://assets/characters/archer_battle_strike.svg"), preload("res://assets/characters/archer_battle_hurt.svg")],
	"boss": [preload("res://assets/characters/boss_battle_idle.svg"), preload("res://assets/characters/boss_battle_windup.svg"), preload("res://assets/characters/boss_battle_strike.svg"), preload("res://assets/characters/boss_battle_hurt.svg")],
}

static func map_frame(id: String, walking: bool) -> Texture2D:
	return MAP[id][1 if walking else 0]

static func battle_frame(id: String, pose: int) -> Texture2D:
	return BATTLE[id][clampi(pose, 0, 3)]
