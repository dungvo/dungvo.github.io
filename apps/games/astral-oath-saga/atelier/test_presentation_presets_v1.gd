extends SceneTree
## Run: godot --headless --path atelier --script res://test_presentation_presets_v1.gd
const Presets = preload("presentation_presets_v1.gd")
var failures: int = 0
var checks: int = 0

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(label)

func _initialize() -> void:
	var expected := {"blade": 1.75, "bow": 2.0, "spell": 3.0}
	check(Presets.ids().size() == expected.size(), "preset count")
	check(Presets.make("unknown") == null, "unknown preset rejected")
	for id in expected:
		var t = Presets.make(id)
		check(t != null, id + " exists")
		if t == null:
			continue
		check(t.is_valid(), id + " valid schema")
		check(is_equal_approx(t.total(), expected[id]), id + " total")
		check(t.phase_at(0.0) == 0, id + " anticipation")
		check(t.phase_at(t.total()) == -1, id + " finished")
		var starts: Array[int] = [0, 1, 3, 4] if id == "blade" else [0, 1, 2, 3, 4]
		check(t.crossed_starts(-1.0, t.total()) == starts, id + " dropped-frame starts")
		var other = Presets.make(id)
		t.anticipation = 9.0
		check(is_equal_approx(other.total(), expected[id]), id + " independent resource")
	print("Presentation presets: %d checks, %d failures" % [checks, failures])
	quit(1 if failures else 0)
