extends SceneTree
const Gate = preload("res://mission_gate.gd")
func _initialize() -> void:
	var failures := 0
	for mask in range(32):
		var boss := bool(mask & 1)
		var alt := bool(mask & 2)
		var alive := bool(mask & 4)
		var wipe := bool(mask & 8)
		var deadline := bool(mask & 16)
		var result := Gate.resolve(boss, alt, alive, wipe, deadline)
		var expected := alive and not wipe and (boss or alt)
		if Gate.can_advance(result) != expected:
			failures += 1
			push_error("Advance mismatch: %d" % mask)
		if expected and boss and result.objective_id != "defeat_boss":
			failures += 1
		if not expected and result.story_outcome != "":
			failures += 1
		if not expected and (wipe or not alive or deadline) and result.mission_result != "failed":
			failures += 1
	print("Mission gate: 32 combinations; failures=", failures)
	quit(1 if failures else 0)
