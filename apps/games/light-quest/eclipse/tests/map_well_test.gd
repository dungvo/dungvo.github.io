extends "res://tests/routes_playthrough.gd"

func _run() -> void:
    for who in ["An", "Kha"]:
        if not await _play_well(who): return
    print("ECLIPSE MAP WELL PASS")
    quit()

func _play_well(who: String) -> bool:
    var slot := "user://well-%s.json" % Crypto.new().generate_random_bytes(8).hex_encode()
    game = load("res://scenes/main.tscn").instantiate()
    game.save_file = slot
    root.add_child(game)
    game.story_room = 2
    game.story_hero = who
    game.enter_journey(who)
    const BASE := 3840
    if not await _walk_to(BASE + 581): return false
    if not check(game.hero.is_on_floor() and not game.echoes.well_open, "ordinary movement leaves the floor intact"): return false
    if not check(not game.trials.routes.break_well(Vector2(BASE+750,456)), "impact outside the seam does not open it"): return false
    game._control_pressed("jump")
    await _frames(8)
    game._control_released("jump")
    game.arts.cast(5)
    await _frames(35)
    if not check(game.echoes.well_open and game.hero.is_on_floor() and game.hero.position.y > 550 and game.atlas.current_room() == 4, "plunge opens a real shaft with safe landing"): return false
    var before: int = game.echoes.cores
    game._interact()
    if not check(game.echoes.well_chart and game.echoes.cores == before + 1, "map gives one core"): return false
    game._interact()
    game._interact()
    if not check(game.echoes.cores == before + 1, "reading twice gives no duplicate"): return false
    game._interact()
    if not await _leap(BASE + 635,529,false): return false
    if not await _leap(BASE + 534,476,false): return false
    if not await _leap(BASE + 463,456,false): return false
    if not await _walk_to(BASE + 581): return false
    await _frames(35)
    if not await _walk_to(BASE + 632): return false
    game._interact()
    if not check(game.hero.position.distance_to(Vector2(BASE+953,432)) < 4 and not game.trials.saved[2],
        "outlet leads to the existing rest area without auto-claiming checkpoint"): return false
    game.queue_free()
    await process_frame
    game = load("res://scenes/main.tscn").instantiate()
    game.save_file = slot
    root.add_child(game)
    game.enter_journey(who)
    if not check(game.echoes.well_chart and game.echoes.cores == before + 1 and not is_instance_valid(game.trials.routes.well_hatch), "resume preserves the chart and opened shaft"): return false
    game.queue_free()
    await process_frame
    DirAccess.remove_absolute(ProjectSettings.globalize_path(slot))
    return true
