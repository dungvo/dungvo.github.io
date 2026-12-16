extends SceneTree
# Regression for the actual presentation helper, independent of combat.
const Preview = preload("presentation_visual_preview.gd")

func _initialize() -> void:
	var a := Vector2(10, 20)
	var b := Vector2(210, 20)
	var failures := 0
	var launch := Preview.sample_projectile_trail(a, b, 0.0, 100.0, 0.18, 9)
	if launch.size() != 9 or not launch[0].is_equal_approx(a) or not launch[8].is_equal_approx(a):
		failures += 1
	var early := Preview.sample_projectile_trail(a, b, 0.05, 100.0, 0.18, 9)
	for i in range(1, early.size()):
		if early[i].x <= early[i - 1].x:
			failures += 1
	var mid := Preview.sample_projectile_trail(a, b, 0.5, 100.0, 0.18, 9)
	if not mid[8].is_equal_approx(Vector2(110, -80)):
		failures += 1
	var end := Preview.sample_projectile_trail(a, b, 2.0, 100.0, 0.18, 100)
	if end.size() != 64 or not end[63].is_equal_approx(b):
		failures += 1
	var low := Preview.sample_projectile_trail(a, b, -1.0, 0.0, 0.18, 0)
	if low.size() != 2 or not low[1].is_equal_approx(a):
		failures += 1
	print("Projectile trail regression failures: ", failures)
	quit(1 if failures else 0)
