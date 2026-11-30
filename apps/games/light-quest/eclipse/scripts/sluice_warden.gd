extends "res://scripts/trial_boss.gd"

# Each jet marks the ground where the player stood when the keeper turned the wheel.
var jet_clock := 0.0
var jet_x := 0.0

func _choose_attack(game: Node2D, target: Vector2) -> void:
    super._choose_attack(game,target)
    if jet_clock <= 0:
        jet_x = game.hero.position.x
        jet_clock = 1.12 if phase_two else 1.4

func step(delta: float, game: Node2D) -> void:
    super.step(delta,game)
    if not awake or state == "dead":
        jet_clock = 0
        return
    var previous := jet_clock
    jet_clock = maxf(0,jet_clock-delta)
    if previous>0.24 and jet_clock<=0.24:
        if absf(game.hero.position.x-jet_x)<26 and game.hero.position.y>350:
            game.damage_player(1,jet_x)
    if previous>0: queue_redraw()

func reset_encounter() -> void:
    super.reset_encounter()
    jet_clock = 0

func _draw() -> void:
    super._draw()
    if jet_clock<=0 or state=="dead": return
    var at := to_local(Vector2(jet_x,456))
    draw_line(at-Vector2(26,0),at+Vector2(26,0),Color("#baf8ed"),3,true)
    var height := 100.0 if jet_clock<=0.24 else 12.0 + sin(jet_clock*16)*6
    for x in [-17,0,17]:
        draw_line(at+Vector2(x,0),at+Vector2(x*0.55,-height),Color("#8ddedce0"),4,true)
