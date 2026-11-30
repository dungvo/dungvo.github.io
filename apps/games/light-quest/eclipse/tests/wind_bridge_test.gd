extends "res://tests/routes_playthrough.gd"

func _run() -> void:
    for who in ["An","Kha"]:
        if not await _crossing(who): return
    print("ECLIPSE WIND BRIDGE PASS")
    quit()

func _crossing(who: String) -> bool:
    var slot := "user://wind-span-%s.json" % Crypto.new().generate_random_bytes(8).hex_encode()
    game = load("res://scenes/main.tscn").instantiate()
    game.save_file = slot
    root.add_child(game)
    game.story_room = 3
    game.story_hero = who
    game.enter_journey(who)
    var bridge = game.sky.wind_bridge
    var base: float = bridge.position.x
    var state: Dictionary = game.sky.progress[0]
    if not await _walk_to(game.sky.point(Vector2(280,432)).x): return false
    game.facing = 1
    game.arts.cast(0)
    await _frames(28)
    if not check(state.crystal and not state.wind_trip,"crystal opens the ordinary tower floor"): return false
    if not await _walk_to(base + 120): return false
    if not await _leap(base+216,bridge.DECK_Y,false): return false
    var offset: float = game.hero.position.x-bridge.deck.position.x
    if not check(game.arts.cast(4) and bridge.eastbound,"bell on deck sends it east"): return false
    await _frames(180)
    if not check(absf(game.hero.position.x-bridge.deck.position.x-offset)<6 and game.hero.is_on_floor(),"moving span carries a stationary rider halfway"): return false
    await _capture_bridge(who+"-wind")
    await _frames(145)
    if not check(state.wind_trip and game.atlas.current_room() == 5,"ride earns arrival and maps the far side"): return false
    if not await _walk_to(base+961): return false
    var cores: int = game.echoes.cores
    game._interact()
    if not check(state.wind_book and game.dialogue.visible and game.echoes.cores == cores+1,"read ferry log once"): return false
    game._interact()
    game._interact()
    if not check(game.echoes.cores == cores+1,"repeated reading leaves balance intact"): return false
    game._interact()
    if not await _leap(base+803,bridge.DECK_Y,false): return false
    if not check(game.arts.cast(4) and not bridge.eastbound,"bell reverses the current"): return false
    await _frames(310)
    if not check(game.hero.position.x < base+251,"return trip brings hero to first dock"): return false
    # The lower route catches a missed jump and reaches the east bank via the splice step.
    if not await _walk_to(base+380): return false
    await _frames(50)
    if not check(absf(game.hero.position.y-533)<6 and game.hero.is_on_floor(),"missed crossing lands on net"): return false
    if not await _walk_to(base+765): return false
    if not await _leap(base+830,493,false): return false
    if not await _leap(base+935,437,false): return false
    if not await _walk_to(base+895): return false
    if not check(game.arts.cast(4) and bridge.eastbound,"bell at far pier recalls empty span"): return false
    await _frames(310)
    if not check(absf(bridge.sail_x-bridge.EAST)<1,"empty bridge reaches calling pier"): return false
    game.queue_free()
    await process_frame
    game = load("res://scenes/main.tscn").instantiate()
    game.save_file = slot
    root.add_child(game)
    game.enter_journey(who)
    if not check(game.sky.wind_bridge.state.wind_book and game.sky.wind_bridge.state.wind_trip and game.echoes.cores == cores+1,"reloading keeps crossing, log and only one core"): return false
    game.queue_free()
    await process_frame
    DirAccess.remove_absolute(ProjectSettings.globalize_path(slot))
    return true

func _capture_bridge(label: String) -> void:
    var folder := OS.get_environment("ECLIPSE_BRIDGE_CAPTURE")
    if folder.is_empty(): return
    await RenderingServer.frame_post_draw
    root.get_texture().get_image().save_png(folder.path_join(label+".png"))
