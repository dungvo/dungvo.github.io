extends SceneTree

const Timeline = preload("presentation_timeline_v1.gd")

func _initialize() -> void:
	var t = Timeline.new()
	t.anticipation = 0.5
	t.cast = 0.5
	t.travel = 1.0
	t.impact = 0.5
	t.recovery = 1.0
	var checks = [
		t.is_valid(),
		t.phase_at(0.0) == 0,
		t.phase_at(0.5) == 1,
		t.phase_at(2.0) == 3,
		t.phase_at(3.5) == -1,
		t.crossed_starts(-0.1, 2.5) == [0, 1, 2, 3, 4],
		t.crossed_starts(0.5, 1.0) == [2],
		t.crossed_starts(2.0, 1.0).is_empty()
	]
	t.travel = 0.0
	checks.append(t.phase_at(1.0) == 3)
	checks.append(t.crossed_starts(0.5, 1.0) == [3])
	t.schema_version = 2
	checks.append(not t.is_valid())
	t.schema_version = 1
	t.cast = -1.0
	checks.append(not t.is_valid())
	if checks.has(false):
		push_error("Timeline checks failed: " + str(checks))
		quit(1)
	else:
		print("Timeline checks passed: ", checks.size())
		quit(0)
