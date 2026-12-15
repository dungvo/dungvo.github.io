extends SceneTree
## Run: godot --headless --path atelier --script res://test_presentation_preview_clock.gd
const Clock = preload("presentation_preview_clock.gd")
var failures := 0
var checks := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(label)

func _initialize() -> void:
	var c = Clock.new()
	check(c.phase() == -1 and not c.finished(), "unselected")
	check(c.advance(10.0).is_empty(), "unselected advance")
	for id in ["blade", "bow", "spell"]:
		check(c.select(id), id + " select")
		check(c.elapsed == -1.0, id + " reset")
		check(c.advance(-1.0).is_empty() and c.elapsed == -1.0, id + " negative delta")
		check(c.advance(INF).is_empty() and c.elapsed == -1.0, id + " infinite delta")
		check(c.advance(0.0) == [0], id + " initial event")
		check(c.advance(0.0).is_empty(), id + " no duplicate initial event")
		check(not c.select("unknown") and c.elapsed == 0.0, id + " invalid selection preserves clock")
		var expected: Array[int] = [1, 3, 4] if id == "blade" else [1, 2, 3, 4]
		check(c.advance(100.0) == expected, id + " dropped frame")
		check(c.finished() and c.phase() == -1, id + " completed")
		check(c.advance(100.0).is_empty(), id + " no replay after completion")
		check(c.select(id) and c.advance(0.0) == [0], id + " replay")
	print("Preview clock: %d checks, %d failures" % [checks, failures])
	quit(1 if failures else 0)
