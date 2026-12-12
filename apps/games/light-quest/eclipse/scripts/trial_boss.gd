extends "res://scripts/enemy.gd"
## Boss decisions lock before a tell: the displayed attack never tracks mid-strike.
signal side_victory
var trial := 0
var title := ""
var max_hp := 18
var awake := false
var move_name := ""
var dodge_cooldown := 0.0
var combo_left := 0
var retreat_count := 0
var attacks_seen: Dictionary = {}
var arena := Vector2.ZERO
var tell_origin := Vector2.ZERO
var charge_direction := 1
var dodges := 0
var blink_destination := Vector2.ZERO
var blink_duration := 0.0

var silver_clue := false
var reveal_left := 0.0
var blink_material: ShaderMaterial
const REVEAL_SECONDS := 0.20

func _blink_ink(amount: float) -> void:
    if amount <= 0:
        if blink_material and sprite.material == blink_material: sprite.material = null
        return
    if not blink_material:
        blink_material = ShaderMaterial.new()
        blink_material.shader = preload("res://scripts/shadow_dissolve.gdshader")
    sprite.material = blink_material
    blink_material.set_shader_parameter("dissolve", amount)

const DASH_STRIKE_SECONDS := 0.38

func _dash_strike_speed() -> float:
    return 370.0 if trial == 1 else 285.0

func _ready() -> void:
    super._ready()
    hp = max_hp
    if trial == 1:
        scale = Vector2.ONE * 1.3
    sprite.modulate = Color.WHITE

func step(delta: float, game: Node2D) -> void:
    if state == "dead":
        clock = maxf(0, clock - delta)
        modulate.a = clock / 0.6
        if clock <= 0: queue_free()
        return
    if not awake: return
    flash = maxf(0, flash - delta)
    var had_phase_flash := phase_flash > 0.0
    phase_flash = maxf(0, phase_flash - delta)
    dodge_cooldown = maxf(0, dodge_cooldown - delta)
    clock = maxf(0, clock - delta)
    velocity.y += 1140.0 * delta
    var target: Vector2 = game.hero.position - position
    if reveal_left > 0:
        reveal_left = maxf(0, reveal_left - delta)
        _blink_ink(reveal_left / REVEAL_SECONDS)
    var previous_state := state
    match state:
        "patrol":
            facing = 1 if target.x >= 0 else -1
            # Ranged camping causes approach volleys; repeated melee invites a backstep.
            if game.attack_windup > 0 and absf(target.x) < 115 and dodge_cooldown <= 0:
                dodge_cooldown = 4.8
                dodges += 1
                charge_direction = -facing
                _set_state("evade", 0.24)
            elif absf(target.x) > (180.0 if trial == 2 else 120.0) and clock <= 0 and absf(target.x) < 560:
                _choose_attack(game, target)
            elif absf(target.x) < 180 and clock <= 0:
                _choose_attack(game, target)
            else:
                velocity.x = facing * (155.0 if trial == 1 else 102.0)
        "evade":
            velocity.x = charge_direction * 290.0
            if clock <= 0: _set_state("patrol", 0.35)
        "blink_tell":
            velocity.x = 0
            if title == "Kẻ Dệt Bóng": _blink_ink(1.0 - smoothstep(0, 0.24, clock))
            if clock <= 0:
                position.x = blink_destination.x
                reset_physics_interpolation()
                if title == "Kẻ Dệt Bóng":
                    reveal_left = REVEAL_SECONDS
                    game.sound.play_cue("cast", 1.35)
                game.emit_impact(position, Color("#b6a1ff"))
                goal_direction = (game.hero.position - position).normalized()
                facing = 1 if goal_direction.x > 0 else -1
                charge_direction = facing
                tell_origin = Vector2(clampf(game.hero.position.x, arena.x, arena.y), game.hero.position.y)
                _set_state("tell", 0.84 if not phase_two else 0.68)
        "tell":
            velocity.x = 0
            if clock <= 0: _begin_strike(game)
        "strike":
            if move_name in ["rush", "pounce"]:
                velocity.x = charge_direction * _dash_strike_speed()
            else:
                velocity.x = 0
            if move_name in ["cleave", "rush", "pounce"]:
                var area := _melee_area()
                area.position += position
                if not dealt_strike: dealt_strike = game.enemy_strike(area, position, self if title=="Vệ Binh Chuông Tàn" else null)
            elif move_name == "seal" and not dealt_strike:
                dealt_strike = true
                game.enemy_strike(Rect2(tell_origin + Vector2(-68, -32), Vector2(136, 85)), position, self if title == "Kẻ Dệt Bóng" else null)
                game.emit_impact(tell_origin, Color("#da9cff"))
            if clock <= 0:
                if combo_left > 0:
                    combo_left -= 1
                    charge_direction = 1 if game.hero.position.x > position.x else -1
                    facing = charge_direction
                    if trial == 2:
                        move_name = "seal"
                        tell_origin = Vector2(clampf(game.hero.position.x, arena.x, arena.y), game.hero.position.y)
                        attacks_seen["seal"] = true
                        ranged_action = false
                    else:
                        move_name = "cleave" if trial == 0 else "pounce"
                    velocity.x = 0
                    _set_state("tell", 0.52)
                else:
                    _set_state("recover", 0.95 if not phase_two else 0.72)
        "recover":
            velocity.x = move_toward(velocity.x, 0, 1600 * delta)
            if clock <= 0: _set_state("patrol", 0.22)
        "phase":
            velocity.x = 0
            if clock <= 0: _set_state("patrol", 0.2)
    if (position.x <= arena.x and velocity.x < 0) or (position.x >= arena.y and velocity.x > 0): velocity.x = 0
    var time_factor: float = game.enemy_time_factor(position)
    velocity.x *= time_factor
    move_and_slide()
    velocity.x /= time_factor
    position.x = clampf(position.x, arena.x, arena.y)
    _pose(sin(game.visual_clock * 11) * 0.035 if state in ["patrol", "evade"] else 0.0)
    if state != previous_state or state in ["blink_tell", "tell", "strike", "phase", "recover"] or had_phase_flash: queue_redraw()

func _choose_attack(game: Node2D, target: Vector2) -> void:
    action_count += 1
    charge_direction = facing
    tell_origin = Vector2(clampf(game.hero.position.x, arena.x, arena.y), game.hero.position.y)
    goal_direction = (game.hero.position - position).normalized()
    match trial:
        0: move_name = "rush" if absf(target.x) > 180 else "cleave"
        1: move_name = "volley" if action_count % 3 == 0 else "pounce"
        2:
            move_name = "seal" if action_count % 2 == 0 else "volley"
            if action_count % 3 == 0:
                # Lock the destination before showing the ripple.
                blink_destination = Vector2(arena.x + 70 if game.hero.position.x > (arena.x + arena.y) * 0.5 else arena.y - 70, position.y)
                blink_duration = 0.42 if phase_two else 0.60
    charge_direction = facing
    velocity.x = 0
    attacks_seen[move_name] = true
    ranged_action = move_name == "volley"
    combo_left = 1 if phase_two and move_name in ["cleave", "pounce"] else 0
    if trial == 2 and action_count % 3 == 0:
        if title == "Kẻ Dệt Bóng":
            silver_clue = game.echo_active() and "thread" in game.echoes.survey
            if phase_two and move_name == "volley": combo_left = 1
        _set_state("blink_tell", blink_duration)
    else:
        _set_state("tell", 0.84 if not phase_two else 0.68)
    game.sound.play_cue("phase", 1.25 if trial == 1 else 0.8)

func _melee_area() -> Rect2:
    var reach := 116.0 if trial == 0 else 86.0
    return Rect2(Vector2(0 if charge_direction > 0 else -reach, -28), Vector2(reach, 89))

func _begin_strike(game: Node2D) -> void:
    _set_state("strike", DASH_STRIKE_SECONDS if move_name in ["rush", "pounce"] else 0.22)
    dealt_strike = false
    if move_name == "volley":
        var angles := [-0.3, 0.0, 0.3] if phase_two else [-0.18, 0.18]
        for angle in angles:
            game.spawn_bolt(position, goal_direction.rotated(angle) * 255, false, 1)
    if move_name == "pounce" and is_on_floor(): velocity.y = -175
    game.sound.play_cue("contact", 0.72)

func take_hit(amount: int, game: Node2D, contact_at := Vector2.INF) -> void:
    if state == "dead" or not awake: return
    if state in ["evade", "phase"]:
        game.emit_impact(position, Color("#b6e7ff"))
        return
    hp = maxi(0, hp - amount)
    flash = 0.12
    game.enemy_feedback(self, hp == 0, contact_at, Vector2(SIZES[kind]).x * 0.5)
    game.show_damage(position, amount)
    if hp == 0 or (hp <= max_hp / 2 and not phase_two):
        reveal_left = 0
        combo_left = 0
        _blink_ink(0)
    if hp == 0:
        _set_state("dead", 0.6)
        collision_layer = 0
        get_node("Hurtbox").set_deferred("collision_layer", 0)
        if side_victory.has_connections(): side_victory.emit()
        elif is_instance_valid(game.sky) and game.sky.active: game.sky.boss_defeated()
        else: game.trials.boss_defeated()
    elif hp <= max_hp / 2 and not phase_two:
        phase_two = true
        phase_flash = 0.95
        _set_state("phase", 1.1)
        game.sound.play_cue("phase")
        game._say(title + " · PHA HAI — chú ý đòn nối tiếp!", 3)
    queue_redraw()

func reset_encounter() -> void:
    hp = max_hp
    position = home
    velocity = Vector2.ZERO
    phase_two = false
    awake = false
    combo_left = 0
    action_count = 0
    retreat_count = 0
    dodges = 0
    blink_destination = Vector2.ZERO
    blink_duration = 0.0
    silver_clue = false
    reveal_left = 0
    _blink_ink(0)
    attacks_seen.clear()
    move_name = ""
    ranged_action = false
    dealt_strike = false
    flash = 0.0
    phase_flash = 0.0
    dodge_cooldown = 1.5
    modulate.a = 1
    _set_state("patrol", 0.6)
    queue_redraw()

func _draw() -> void:
    if state == "dead": return
    if state == "blink_tell":
        var at := Vector2(blink_destination.x - position.x, 28)
        var progress := 1.0 - clampf(clock / maxf(blink_duration, 0.01), 0.0, 1.0)
        draw_set_transform(at, 0, Vector2(1.0, 0.32))
        for i in range(3):
            var radius := 12.0 + 14.0 * i + 10.0 * progress
            draw_arc(Vector2.ZERO, radius, 0, TAU, 32, Color(0.55, 0.85, 1.0, 0.85 - i * 0.18), 3, true)
        draw_set_transform(Vector2.ZERO)
        if silver_clue:
            var sign_x := signf(at.x)
            for offset in [16, 30, 50]:
                var stitch := at + Vector2(-offset * sign_x, -7)
                draw_line(stitch, stitch + Vector2(sign_x * (12 if offset == 50 else 6), -5), Color("#f4edce"), 2, true)
        draw_line(at + Vector2(0, -34), at + Vector2(0, -6), Color("#c4a4ff"), 2, true)
    if state == "tell":
        # Gameplay rectangles are in world pixels even when the wolf sprite is enlarged.
        draw_set_transform(Vector2.ZERO, 0, Vector2.ONE / scale)
        var tint := Color("#fff1b4") if clock < 0.2 else Color("#f3b476")
        if title=="Vệ Binh Chuông Tàn":
            var lift:=smoothstep(0.0,0.62,0.84-clock)
            var hand:=Vector2(charge_direction*(21-13*lift),-8-22*lift)
            var tip:=hand+Vector2(charge_direction*(46-67*lift),-23-37*lift)
            draw_line(Vector2(-charge_direction*8,-12),hand,Color("#997f6d"),8,true)
            draw_line(hand,tip,Color("#263348"),8,true)
            draw_line(hand,tip,tint,3,true)
            draw_line(hand-Vector2(7,1),hand+Vector2(7,1),tint,4,true)
            if clock<0.2: draw_circle(tip,4+clock*16,Color("#fff9c8"))
        if move_name == "seal":
            var at := tell_origin - position
            draw_rect(Rect2(at + Vector2(-68, -32), Vector2(136, 85)), Color(0.7, 0.35, 1, 0.17))
            draw_line(at + Vector2(-68, 24), at + Vector2(68, 24), tint, 4, true)
            draw_arc(at, 58, 0, TAU, 32, tint, 2, true)
        elif move_name in ["rush", "pounce"]:
            var reach := 116.0 if trial == 0 else 86.0
            var run := _dash_strike_speed()
            var available := maxf(0.0, arena.y-position.x if charge_direction > 0 else position.x-arena.x)
            var extent := reach + minf(run * DASH_STRIKE_SECONDS, available)
            var y := 29.0
            draw_line(Vector2(0,y), Vector2(charge_direction*extent,y), Color("#30182d99"), 8, true)
            if trial == 1 and move_name == "pounce":
                # Mark the end of the dash travel separately from the attack reach.
                var travel_end := charge_direction * minf(run * DASH_STRIKE_SECONDS, available)
                draw_line(Vector2(travel_end,y-13), Vector2(travel_end,y+8), tint, 3, true)
            for i in range(1,5):
                var x := charge_direction * extent * i / 4
                draw_polyline(PackedVector2Array([Vector2(x-charge_direction*9,y-6), Vector2(x,y), Vector2(x-charge_direction*9,y+6)]), tint, 2.5, true)
        elif move_name == "cleave":
            var area := _melee_area()
            var edge := area.end.x if charge_direction > 0 else area.position.x
            var foot := Vector2(edge, SIZES[kind].y * 0.5 - 2)
            draw_line(Vector2(0, foot.y), foot, Color("#331c35dc"), 7, true)
            draw_line(Vector2(0, foot.y), foot, tint, 2.0, true)
            draw_line(foot, foot + Vector2(0, -11), tint, 3.0, true)
            var angle := 0.0 if charge_direction > 0 else PI
            draw_arc(Vector2.ZERO, area.size.x, angle - 0.4, angle + 0.45, 24, tint, 3, true)
        elif move_name == "volley":
            for angle in ([-0.3, 0, 0.3] if phase_two else [-0.18, 0.18]):
                draw_dashed_line(goal_direction.rotated(angle) * 30, goal_direction.rotated(angle) * 250, tint, 2, 8)
        draw_set_transform(Vector2.ZERO)
    if state == "recover" and trial == 0:
        draw_arc(Vector2(0,-36), 10, 0, PI, 14, Color("#9eeac9"), 2.5, true)
    if state == "recover" and (trial == 1 or title == "Kẻ Dệt Bóng"):
        # A shrinking ring signals the actual remaining punish window, not a new hitbox.
        var remaining := clampf(clock / (0.72 if phase_two else 0.95), 0.0, 1.0)
        draw_set_transform(Vector2.ZERO, 0, Vector2.ONE / scale)
        var marker := Vector2(0, -58)
        draw_arc(marker, 12, 0, TAU, 32, Color("#263348"), 4, true)
        if remaining > 0.0:
            draw_arc(marker, 12, -PI * 0.5, -PI * 0.5 + TAU * remaining, 32, Color("#9eeac9"), 3, true)
        draw_set_transform(Vector2.ZERO)
    if state == "strike" and move_name == "cleave":
        var angle := 0.0 if facing > 0 else PI
        draw_arc(Vector2.ZERO, 110, angle - 0.4, angle + 0.8, 32, Color("#ffe2c9"), 8, true)
    if phase_flash > 0:
        draw_arc(Vector2.ZERO, 85 + 45 * (1 - phase_flash), 0, TAU, 48, Color("#c4a4ff"), 3, true)
