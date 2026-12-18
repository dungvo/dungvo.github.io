extends SceneTree
## Standalone runtime smoke: godot --headless --path atelier --script res://test_visual_preview_smoke.gd
const Preview = preload("presentation_visual_preview.gd")

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var preview = Preview.new()
	root.add_child(preview)
	preview.set_process(false)
	var cases := 0
	var configurations := 0
	for reduced in [false, true]:
		preview._reduce(reduced)
		for id in ["blade", "bow", "spell", "fire", "ice", "piercing"]:
			if id in ["fire", "ice", "piercing"]:
				preview._play_projectile(id)
			else:
				preview._play(id)
			if preview.clock.elapsed != -1.0 or preview.clock.finished():
				push_error("Replay did not reset clock: " + id)
				quit(1)
				return
			preview.clock.advance(0.0)
			var expected: String = "bow" if id in ["fire", "ice", "piercing"] else id
			if preview.kind != expected or preview.clock.phase() < 0 or preview.projectile_id != (id if id in ["fire", "ice", "piercing"] else ""):
				push_error("Selection failed: " + id)
				quit(1)
				return
			if preview.reduced_motion != reduced:
				push_error("Reduced motion mismatch: " + id)
				quit(1)
				return
			configurations += 1
			var durations: Array[float] = preview.clock.timeline.durations()
			for phase_index in range(durations.size()):
				var duration: float = durations[phase_index]
				if duration > 0.0:
					preview.clock.advance(duration * 0.5)
					if preview.clock.phase() != phase_index:
						push_error("Unexpected phase: %s expected %d got %d" % [id, phase_index, preview.clock.phase()])
						quit(1)
						return
					preview.queue_redraw()
					await process_frame
					await process_frame
					cases += 1
					preview.clock.advance(duration * 0.5)
			# Overshoot intentionally to avoid floating-point boundary ambiguity.
			preview.clock.advance(1.0)
			if not preview.clock.finished() or preview.clock.elapsed != preview.clock.timeline.total():
				push_error("Clock did not finish: " + id)
				quit(1)
				return
			if not preview.clock.advance(1.0).is_empty():
				push_error("Duplicate events after finish: " + id)
				quit(1)
				return
			preview.queue_redraw()
			await process_frame
	if configurations != 12 or cases < configurations:
		push_error("Incomplete smoke coverage")
		quit(1)
		return
	preview.queue_free()
	print("Visual preview phase samples: ", cases)
	quit(0)
