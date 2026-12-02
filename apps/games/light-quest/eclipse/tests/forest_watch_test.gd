extends "res://tests/routes_playthrough.gd"

func _run() -> void:
    for who in ["An", "Kha"]:
        if not await _watch_route(who): return
    print("ECLIPSE FOREST WATCH PASS")
    quit()

func _watch_route(who: String) -> bool:
    var slot := "user://watch-test-%s.json" % Crypto.new().generate_random_bytes(8).hex_encode()
    game = load("res://scenes/main.tscn").instantiate()
    game.save_file = slot
    root.add_child(game)
    game.story_room = 1
    game.story_hero = who
    game.enter_journey(who)
    if not check(game.character == who, "selected hero loads"): return false
    var old: Dictionary = game.echoes.save_state()
    old.erase("watch_open")
    old.erase("watch_report")
    game.echoes.restore(old)
    const FOREST := 1920.0
    if not await _walk_to(FOREST + 502): return false
    await _capture(who + "-chua-mo")
    game.arts.cast(4)
    if not check(not game.echoes.watch_open and not game.atlas.gate(1,"watch",0).is_empty(), "early cast and old save keep chòi closed"): return false
    game.trials.wins[1] = true # Fixture for an already cleared forest gate.
    game.trials.sigils = 2
    game.trials.collected[1] = [true, true]
    if not await _walk_to(FOREST + 1810): return false
    game._interact()
    if not check(game.current_trial == 2, "use the real cave gate"): return false
    var mage = game.enemies[1]
    game.hero.position = mage.position + Vector2(-70, 0)
    game.facing = 1
    for frame in range(400):
        if game.echoes.known("mage"): break
        if not is_instance_valid(mage): break
        game.hero.position.y = mage.position.y
        game.facing = 1 if mage.position.x > game.hero.position.x else -1
        if frame % 14 == 0: game._request_attack()
        if frame % 25 == 0: game.arts.cast(4)
        await physics_frame
    if not check(game.echoes.known("mage"), "gain Tụ Quang from a real hostile"): return false
    if not await _walk_to(3840 + 95): return false
    game._interact()
    if not check(game.current_trial == 1, "return through the real forest gate"): return false
    if not await _walk_to(FOREST + 502): return false
    game.arts.cooldowns[4] = 0
    game.arts.cast(4)
    await _frames(2)
    if not check(game.echoes.watch_open and game.atlas.gate(1,"watch",0).is_empty(), "resonance builds the platforms and opens the map link"): return false
    if not await _leap(FOREST + 517,343,false): return false
    if not await _leap(FOREST + 593,253,false): return false
    if not await _leap(FOREST + 623,165,false): return false
    await _capture(who + "-chop-den")
    var cores: int = game.echoes.cores
    game._interact()
    if not check(game.echoes.watch_report and game.echoes.cores == cores + 1 and game.atlas.current_room() == 4, "reachable log, marked on atlas, gives one core"): return false
    await _capture(who + "-so-gac")
    game._interact()
    game._interact()
    if not check(game.echoes.cores == cores + 1, "reading twice does not duplicate loot"): return false
    game._interact()
    if not await _leap(FOREST + 751,240,false): return false
    game.queue_free()
    await process_frame
    game = load("res://scenes/main.tscn").instantiate()
    game.save_file = slot
    root.add_child(game)
    game.enter_journey(who)
    if not check(game.echoes.watch_report and game.echoes.cores == cores + 1 and game.atlas.terrain(1,4,0).size() > 0,
        "real slot rebuilds the bridge and preserves the reward"): return false
    game.queue_free()
    await process_frame
    DirAccess.remove_absolute(ProjectSettings.globalize_path(slot))
    return true

func _capture(label: String) -> void:
    var folder := OS.get_environment("ECLIPSE_WATCH_CAPTURE")
    if folder.is_empty(): return
    await RenderingServer.frame_post_draw
    root.get_texture().get_image().save_png(folder.path_join(label + ".png"))
