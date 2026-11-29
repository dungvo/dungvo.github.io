extends "res://tests/smoke.gd"

func _run() -> void:
    await _fixture("An", 6)
    game.enter_time_coast()
    game._interact()
    await _frames(8)

    _finger(1, Vector2(125, 365), true)
    await _frames(3)
    if not ensure(game.crouched and game.joystick.finger == -1, "crouch does not claim the movement finger"): return

    _finger(2, Vector2(242, 480), true)
    if not ensure(game.joystick.finger == 2 and game.joystick.axis == Vector2.ZERO, "floating stick begins neutral even near the edge"): return
    var drag := InputEventScreenDrag.new()
    drag.index = 2
    drag.position = Vector2(191, 480)
    root.push_input(drag, true)
    if not ensure(game.joystick.axis.x < -0.85 and game.touch.crouch, "crouch and movement use independent fingers"): return

    var cancel := InputEventScreenTouch.new()
    cancel.index = 2
    cancel.position = drag.position
    cancel.canceled = true
    root.push_input(cancel, true)
    if not ensure(game.joystick.finger == -1 and game.joystick.axis == Vector2.ZERO, "cancelled drag releases movement"): return
    _finger(1, Vector2(125, 365), false)
    await _frames(4)
    if not ensure(not game.crouched and not game.control_art.crouch.held, "release restores crouch and icon state"): return

    _finger(3, Vector2(705, 463), true)
    await _frames(5)
    _finger(3, Vector2(705, 463), false)
    var initial: float = game.control_art.dash.recovery
    if not ensure(initial > 0.8, "dash icon follows the gameplay cooldown"): return
    await _frames(26)
    if not ensure(game.control_art.dash.recovery < initial and game.control_art.dash.recovery > 0.0, "dash ring fills during recovery"): return
    if not await _village_input(): return
    print("ECLIPSE TOUCH POLISH PASS")
    quit()

func _village_input() -> bool:
    for who in ["An", "Kha"]:
        await _fixture(who)
        game.set_physics_process(false)
        _finger(0, Vector2(105,452), true)
        _finger(1, Vector2(880,379), true)
        _finger(2, Vector2(805,449), true)
        _finger(2, Vector2(805,449), false)
        game._physics_process(1.0 / 60)
        if not ensure(game.attack_windup > 0 and game.hero.velocity.y < 0 and game.joystick.finger == 0,
            who + " begins a quick attack tap and jump on the first tick while holding the stick"): return false
        _finger(1, Vector2(880,379), false)
        _finger(0, Vector2(105,452), false)
        for frame in range(10): game._physics_process(1.0 / 60)
        if not ensure(game.strike_emphasis == 0, "a miss has no contact accent"): return false
        if who == "Kha" and not ensure(game.actor_anim.animation == "staff_cast" and game.bolts.size() == 1, "staff release fires once"): return false
    await _fixture("An")
    var boss = game.trials.boss
    boss.position.x = 1510
    boss.awake = true
    boss._set_state("recover", 0.7)
    game.hero.position = Vector2(1436,432)
    game.facing = 1
    await _frames(3)
    game._control_pressed("attack")
    await _frames(9)
    if not ensure(boss.hp == boss.max_hp - 1 and boss.sprite.position.x > 0 and game.strike_emphasis > 0,
        "confirmed sword contact recoils the boss while its recovery continues"): return false
    return true
