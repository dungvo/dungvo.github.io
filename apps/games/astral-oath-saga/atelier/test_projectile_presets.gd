extends SceneTree
const Presets = preload("res://projectile_visual_presets.gd")
var failures := 0

func check(ok: bool, label: String) -> void:
	if not ok:
		failures += 1
		push_error(label)

func _initialize() -> void:
	var ids := ["fire", "ice", "piercing"]
	var arcs := {}
	var spreads := {}
	for id in ids:
		var preset: Dictionary = Presets.get_preset(id)
		check(Presets.validate(preset), id + ": valid")
		arcs[preset.arc_height] = true
		spreads[preset.impact_spread] = true
		preset.width = -1.0
		check(not Presets.validate(preset), id + ": rejects negative width")
		check(Presets.validate(Presets.get_preset(id)), id + ": independent copy")
	check(arcs.size() == 3, "distinct trajectories")
	check(spreads.size() == 3, "distinct impact silhouettes")
	check(not Presets.validate(Presets.get_preset("unknown")), "unknown rejected")
	for count in [1, 65]:
		var invalid: Dictionary = Presets.get_preset("fire")
		invalid.samples = count
		check(not Presets.validate(invalid), "sample budget rejected")
	print("Projectile preset failures: ", failures)
	quit(1 if failures else 0)
