extends Node2D
## PROPOSED standalone visual preview. No combat state or damage.
const Clock = preload("presentation_preview_clock.gd")
const SLASH_ATLAS = preload("res://arcs.webp")
const Presets = preload("projectile_visual_presets.gd")
var projectile_id: String = ""
var clock = Clock.new()
var kind: String = "blade"
var reduced_motion: bool = false

func _ready() -> void:
	var bar := HBoxContainer.new()
	bar.position = Vector2(32, 24)
	add_child(bar)
	for id in ["blade", "bow", "spell"]:
		var button := Button.new()
		button.text = id.capitalize()
		button.custom_minimum_size = Vector2(140, 56)
		button.pressed.connect(_play.bind(id))
		bar.add_child(button)
	var toggle := CheckButton.new()
	toggle.text = "Reduced motion"
	toggle.toggled.connect(_reduce)
	bar.add_child(toggle)
	var variants := HBoxContainer.new()
	variants.position = Vector2(32, 145)
	add_child(variants)
	for id in ["fire", "ice", "piercing"]:
		var button := Button.new()
		button.text = id.capitalize()
		button.custom_minimum_size = Vector2(140, 56)
		button.pressed.connect(_play_projectile.bind(id))
		variants.add_child(button)
	_play(kind)

func _reduce(enabled: bool) -> void:
	reduced_motion = enabled
	queue_redraw()

func _play_projectile(id: String) -> void:
	if Presets.validate(Presets.get_preset(id)) and clock.select("bow"):
		projectile_id = id
		kind = "bow"
		queue_redraw()

func _play(id: String) -> void:
	if clock.select(id):
		projectile_id = ""
		kind = id
		queue_redraw()

func _process(delta: float) -> void:
	if not clock.finished():
		clock.advance(delta)
		queue_redraw()

func _draw() -> void:
	draw_rect(Rect2(0, 0, 1280, 720), Color("#142033"))
	var origin := Vector2(350, 390)
	var target := Vector2(930, 390)
	draw_line(Vector2(80, 470), Vector2(1200, 470), Color("#536478"), 3)
	draw_circle(origin, 35, Color("#8199b0"))
	draw_circle(target, 35, Color("#a87777"))
	var phase: int = clock.phase()
	draw_string(ThemeDB.fallback_font, Vector2(32, 120), "%s | phase %d" % [kind, phase], HORIZONTAL_ALIGNMENT_LEFT, -1, 24)
	if phase < 0:
		return
	var values: Array[float] = clock.timeline.durations()
	var start := 0.0
	for i in range(phase):
		start += values[i]
	var t := clampf((clock.elapsed - start) / maxf(values[phase], 0.001), 0.0, 1.0)
	var tint := Color("#f5d28b")
	if kind == "blade":
		if phase == 1 or phase == 3:
			var center := origin.lerp(target, 0.8)
			# Reuse the Lab moon arc atlas; impact fades rather than restarting.
			var progress := t if phase == 1 else 1.0
			var opacity := smoothstep(0.0, 0.35, t) if phase == 1 else 1.0 - t
			var layers := 1 if reduced_motion else 3
			for i in range(layers - 1, -1, -1):
				# Sample earlier poses for trailing silhouettes; reduced motion keeps one stable arc.
				var pose := clampf(progress - float(i) * 0.12, 0.0, 1.0)
				var scale_factor := 1.0 if reduced_motion else lerpf(0.55, 1.0, smoothstep(0.0, 1.0, pose))
				var rotation := 0.0 if reduced_motion else (pose - 1.0) * 0.56
				draw_set_transform(center, rotation, Vector2.ONE * scale_factor)
				draw_texture_rect_region(SLASH_ATLAS, Rect2(-340, -180, 440, 230), Rect2(3, 4, 594, 392), Color(1.0, 1.0, 1.0, opacity / (1.0 + i * 3.0)))
			draw_set_transform(Vector2.ZERO)
	elif kind == "bow":
		if phase == 2:
			var preset := Presets.get_preset(projectile_id)
			var arc: float = preset.get("arc_height", 100.0)
			var tip := origin.lerp(target, t) + Vector2(0, -arc * sin(t * PI))
			var direction := Vector2(target.x - origin.x, -arc * PI * cos(t * PI)).normalized()
			var normal := direction.orthogonal()
			# Sample the actual flight path: no straight trail or overshoot before launch.
			var trail := sample_projectile_trail(origin, target, t, arc, preset.get("window", 0.18), preset.get("samples", 9))
			if t > 0.0:
				for i in range(1 if reduced_motion else 3):
					var base_width: float = preset.get("width", 12.0)
					var width := base_width / 3.0 if reduced_motion else base_width * (3 - i) / 3.0
					draw_polyline(trail, Color(preset.get("tint", Color(1.0, 0.76, 0.32)), 0.18 + i * 0.22), width, true)
			draw_colored_polygon(PackedVector2Array([tip + direction * 14.0, tip - direction * 8.0 - normal * 8.0, tip - direction * 8.0 + normal * 8.0]), preset.get("tint", tint))
	else:
		# Continuous charge across anticipation/cast/travel; no phase-local reset.
		var charge_duration := maxf(values[0] + values[1] + values[2], 0.001)
		var charge := clampf(clock.elapsed / charge_duration, 0.0, 1.0)
		if phase <= 2:
			_draw_spell_seal(target, charge, 1.0)
			var orbit_count := 3 if reduced_motion else 6
			for i in range(orbit_count):
				var angle := i * TAU / orbit_count + (0.0 if reduced_motion else charge * TAU)
				# Reduced motion keeps charge particles stationary; normal motion eases into the seal.
				var orbit_radius := 72.0 if reduced_motion else lerpf(140.0, 28.0, smoothstep(0.0, 1.0, charge))
				var point := target + Vector2.from_angle(angle) * orbit_radius
				for layer in range(1 if reduced_motion else 4, 0, -1):
					draw_circle(point, 5.0 + layer * 5.0, Color(0.55, 0.35, 1.0, 0.08))
				draw_circle(point, 5.0, Color("#e5caff"))
		elif phase == 3:
			var fade := 1.0 - t
			_draw_spell_seal(target, 1.0, fade)
			for layer in range(1 if reduced_motion else 4, 0, -1):
				draw_line(target - Vector2(0, 280), target, Color(0.65, 0.42, 1.0, fade * 0.12), (12.0 + layer * 18.0) * fade + 1.0, true)
			draw_line(target - Vector2(0, 280), target, Color(0.95, 0.9, 1.0, fade), 8.0 * fade + 1.0, true)
	if phase == 3:
		_draw_impact(target, t)

func _draw_impact(target: Vector2, t: float) -> void:
	# Presentation-only silhouettes: blade fan, arrow cone, spell radial burst.
	var count := 6 if reduced_motion else 18
	var spread := TAU if kind == "spell" else (PI * 0.8 if kind == "blade" else PI * 0.3)
	var preset := Presets.get_preset(projectile_id)
	if kind == "bow":
		spread = preset.get("impact_spread", spread)
	var distance := 90.0 if kind == "spell" else (120.0 if kind == "blade" else 160.0)
	var fade := 1.0 - t
	for i in range(count):
		var angle := TAU * i / count if kind == "spell" else lerpf(-spread * 0.5, spread * 0.5, float(i) / (count - 1))
		var direction := Vector2.from_angle(angle)
		var point := target + direction * (20.0 + distance * t)
		var length := (8.0 if reduced_motion else 22.0) * fade
		var tint: Color = preset.get("tint", Color(1, 0.85, 0.6))
		var primitive := "line" if reduced_motion else str(preset.get("impact_primitive", "crystal" if projectile_id == "ice" else ("ember" if projectile_id == "fire" else "line")))
		_draw_impact_primitive(primitive, point, direction, length, tint, fade, t, i)
		# Secondary streaks share the same clock and are disabled in reduced motion.
		var stride := clampi(int(preset.get("secondary_stride", 3)), 1, 18)
		if not reduced_motion and primitive != "line" and i % stride == 0:
			var scale_factor := clampf(float(preset.get("secondary_scale", 0.65)), 0.0, 1.0)
			var opacity := clampf(float(preset.get("secondary_opacity", 0.45)), 0.0, 1.0)
			if scale_factor > 0.0 and opacity > 0.0:
				_draw_impact_primitive("line", point, direction, length * scale_factor, tint, fade * opacity, t, i)


## Reusable charge seal: bounded draw cost, no gameplay state.
func _draw_spell_seal(center: Vector2, charge: float, opacity: float) -> void:
	if opacity <= 0.0:
		return
	var radius := 72.0 if reduced_motion else lerpf(110.0, 72.0, smoothstep(0.0, 1.0, charge))
	var tint := Color(0.72, 0.54, 1.0, opacity * 0.65)
	draw_arc(center, radius, 0.0, TAU, 48, tint, 2.0, true)
	if reduced_motion:
		return
	draw_arc(center, radius * 0.78, 0.0, TAU, 48, Color(tint, opacity * 0.3), 1.0, true)
	for i in range(8):
		var axis := Vector2.from_angle(float(i) * TAU / 8.0 + charge * 0.4)
		var side := axis.orthogonal() * 4.0
		var tip := center + axis * (radius + 7.0)
		var root := center + axis * (radius - 7.0)
		draw_colored_polygon(PackedVector2Array([tip, center + axis * radius + side, root, center + axis * radius - side]), tint)

## Shared presentation primitive; independent of weapon and skill identity.
func _draw_impact_primitive(primitive: String, point: Vector2, direction: Vector2, length: float, tint: Color, fade: float, t: float, index: int) -> void:
	if fade <= 0.0:
		return
	match primitive:
		"crystal":
			var axis := direction.rotated(t * 0.7)
			var side := axis.orthogonal() * 5.0 * fade
			var tip := point + axis * length
			var tail := point - axis * length * 0.35
			draw_colored_polygon(PackedVector2Array([tip, point + side, tail, point - side]), Color(tint.darkened(0.45), fade))
			# Two facets share an edge: directional lighting, not another outline.
			draw_colored_polygon(PackedVector2Array([tip, point + side, tail]), Color(tint.lerp(Color.WHITE, 0.55), fade))
			draw_line(tip, tail, Color(tint.lerp(Color.WHITE, 0.8), fade * 0.7), 1.0, true)
		"ember":
			point.y -= 48.0 * t * t
			var radius := (3.0 + float(index % 3) * 2.0) * fade
			# Hot core and tapered wake follow the rising ember, without extra particles.
			var wake := Vector2(direction.x * length * 0.55, -radius * 2.0)
			var side := wake.normalized().orthogonal() * radius * 0.65
			draw_circle(point, radius * 2.4, Color(tint, fade * 0.12))
			draw_colored_polygon(PackedVector2Array([point + side, point - wake, point - side]), Color(tint, fade * 0.65))
			draw_circle(point, radius, Color(tint.lerp(Color.WHITE, 0.45), fade))
			draw_circle(point + wake.normalized() * radius * 0.25, radius * 0.42, Color(tint.lerp(Color.WHITE, 0.85), fade))
		_:
			draw_line(point, point + direction * length, Color(tint, fade), 2.0 if reduced_motion else 3.0, true)

## Pure presentation helper: reusable for arrows and spell projectiles.
static func sample_projectile_trail(origin: Vector2, target: Vector2, progress: float, arc_height: float, window: float, samples: int) -> PackedVector2Array:
	var trail := PackedVector2Array()
	var t := clampf(progress, 0.0, 1.0)
	var count := clampi(samples, 2, 64)
	var start := maxf(0.0, t - clampf(window, 0.0, 1.0))
	for i in range(count):
		var u := lerpf(start, t, float(i) / float(count - 1))
		trail.append(origin.lerp(target, u) + Vector2(0, -arc_height * sin(u * PI)))
	return trail
