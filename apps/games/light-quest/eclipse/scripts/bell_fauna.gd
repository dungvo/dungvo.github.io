extends "res://scripts/enemy.gd"
## Two creatures of the old ferry route. The claw and the ink keep their aim after the tell.
var perch := Vector2.ZERO
var ink_at := Vector2.ZERO
var beat := 0.0

func step(delta: float, game: Node2D) -> void:
    if state == "dead":
        super.step(delta, game)
        return
    beat += delta
    clock = maxf(0, clock - delta)
    flash = maxf(0, flash - delta)
    var offset: Vector2 = game.hero.position - position
    var crab := kind == "bell_crab"
    if crab: velocity.y += 1140.0 * delta
    match state:
        "patrol":
            facing = -1 if offset.x < 0 else 1
            if crab:
                velocity.x = clampf(offset.x, -44, 44) if absf(offset.y) < 65 else 0.0
                if absf(offset.x) < 96 and absf(offset.y) < 54:
                    velocity.x = 0
                    _set_state("tell", 0.72)
            else:
                velocity = (perch + Vector2(sin(beat * 1.9) * 21, cos(beat * 2.8) * 7) - position) * 5
                if absf(offset.x) < 207 and absf(offset.y) < 106:
                    ink_at = game.hero.position
                    velocity = Vector2.ZERO
                    _set_state("tell", 0.84)
        "tell":
            if clock <= 0:
                _set_state("strike", 0.16)
                dealt_strike = false
                var point := position + Vector2(facing * 62, 8) if crab else ink_at
                game.emit_impact(point, Color("#ffc887") if crab else Color("#a49beb"))
                game.sound.play_cue("contact", 0.78 if crab else 1.24)
        "strike":
            var area := _strike_area()
            if not dealt_strike: dealt_strike = game.enemy_strike(area, position)
            if clock <= 0: _set_state("recover", 0.94 if crab else 1.30)
        "recover":
            if clock <= 0: _set_state("patrol", 0)
    if crab:
        if (position.x <= perch.x - 102 and velocity.x < 0) or (position.x >= perch.x + 49 and velocity.x > 0):
            velocity.x = 0
    move_and_slide()
    _pose(0.0 if crab else sin(beat * 3.0) * 0.08)
    var fold := 1.0 + (0.21 * sin(beat * 10.0) if not crab else (0.15 if state == "tell" else 0.0))
    sprite.scale.x *= fold
    queue_redraw()

func _strike_area() -> Rect2:
    if kind == "bell_crab":
        return Rect2(position + Vector2(0 if facing > 0 else -89, -13), Vector2(89, 36))
    return Rect2(ink_at - Vector2(13, 72), Vector2(26, 103))

func take_hit(amount: int, game: Node2D, contact_at := Vector2.INF) -> void:
    if kind == "bell_crab" and state == "tell" and (game.hero.position.x - position.x) * facing > 0:
        game.emit_impact(position + Vector2(facing * 22, -5), Color("#ffcb8a"))
        return
    super.take_hit(amount, game, contact_at)

func _draw() -> void:
    if state == "dead": return
    if flash > 0:
        draw_rect(Rect2(-23, -32, 46, 3), Color("#292036"))
        draw_rect(Rect2(-23, -32, 46.0 * hp / HEALTH[kind], 3), Color("#ff9a81"))
    if state not in ["tell", "strike"]: return
    var box := _strike_area()
    box.position -= position
    var tint := Color("#ffd899") if kind == "bell_crab" else Color("#c8b6ff")
    if kind == "bell_crab":
        var hinge := Vector2(facing * 20, 5)
        var tip := Vector2(box.end.x if facing > 0 else box.position.x, 5)
        var spread := 1 + 12 * (clock / 0.72) if state == "tell" else 1.0
        var jaws := PackedVector2Array([tip + Vector2(0,-spread), hinge, tip + Vector2(0,spread)])
        draw_polyline(jaws, Color("#30233d"), 5, true)
        draw_polyline(jaws, tint, 2.4, true)
    else:
        var at := ink_at - position
        draw_arc(at + Vector2(0,19), 13, 0, TAU, 28, Color("#322046"), 5, true)
        draw_arc(at + Vector2(0,19), 13, 0, TAU, 28, tint, 2.2, true)
        var top := at - Vector2(0,72)
        if state == "tell":
            draw_line(top, at + Vector2(0,25), Color("#352641bc"), 3.5, true)
            draw_dashed_line(top, at + Vector2(0,25), Color(tint, 0.76), 1.7, 4.0)
            draw_circle(top.lerp(at, 1 - clock / 0.84), 4, tint)
        else:
            draw_rect(box, Color(tint, 0.30))
            draw_line(top, at + Vector2(0,30), tint, 4, true)
