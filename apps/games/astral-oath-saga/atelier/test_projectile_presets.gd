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
	# Composite layer boundary and malformed input regression.
	for key in ["secondary_scale", "secondary_opacity"]:
		for value in [-0.01, 1.01, NAN, INF, -INF, "0.5", true, null]:
			var invalid: Dictionary = Presets.get_preset("fire")
			invalid[key] = value
			check(not Presets.validate(invalid), key + ": rejects " + str(value))
		for value in [0, 0.0, 1, 1.0]:
			var valid: Dictionary = Presets.get_preset("ice")
			valid[key] = value
			check(Presets.validate(valid), key + ": accepts boundary")
	for value in [0, 19, 3.0, "3", true, null]:
		var invalid: Dictionary = Presets.get_preset("fire")
		invalid["secondary_stride"] = value
		check(not Presets.validate(invalid), "stride rejects " + str(value))
	for value in [1, 18]:
		var valid: Dictionary = Presets.get_preset("fire")
		valid["secondary_stride"] = value
		check(Presets.validate(valid), "stride accepts boundary")
	var legacy: Dictionary = Presets.get_preset("fire")
	for key in ["secondary_stride", "secondary_scale", "secondary_opacity"]:
		legacy.erase(key)
	check(Presets.validate(legacy), "legacy composite defaults")
	for key in ["arc_height", "window", "width", "impact_spread"]:
		for value in [NAN, INF, -INF, null, true, "1"]:
			var invalid: Dictionary = Presets.get_preset("fire")
			invalid[key] = value
			check(not Presets.validate(invalid), key + ": rejects malformed primary value")
	for value in [2.0, "8", true, null]:
		var invalid: Dictionary = Presets.get_preset("ice")
		invalid.samples = value
		check(not Presets.validate(invalid), "samples requires integer")
	for value in ["red", null, 1]:
		var invalid: Dictionary = Presets.get_preset("ice")
		invalid.tint = value
		check(not Presets.validate(invalid), "tint requires Color")
	print("Projectile preset failures: ", failures)
	quit(1 if failures else 0)
