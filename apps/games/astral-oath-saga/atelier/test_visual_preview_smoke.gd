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
	for reduced in [false, true]:
		preview._reduce(reduced)
		for id in ["blade", "bow", "spell", "fire", "ice", "piercing"]:
			if id in ["fire", "ice", "piercing"]:
				preview._play_projectile(id)
			else:
				preview._play(id)
			preview.clock.advance(0.0)
			var expected: String = "bow" if id in ["fire", "ice", "piercing"] else id
			if preview.kind != expected or preview.clock.phase() < 0 or (expected == "bow" and id != "bow" and preview.projectile_id != id):
				push_error("Selection failed: " + id)
				quit(1)
				return
			var durations: Array[float] = preview.clock.timeline.durations()
			for duration in durations:
				if duration > 0.0:
					preview.clock.advance(duration * 0.5)
					preview.queue_redraw()
					await process_frame
					await process_frame
					cases += 1
					preview.clock.advance(duration * 0.5)
			preview.queue_redraw()
			await process_frame
	preview.queue_free()
	print("Visual preview phase samples: ", cases)
	quit(0)
