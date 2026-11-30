extends "res://tests/sky_playthrough.gd"

func _run() -> void:
    for who in ["An","Kha"]:
        if not await _garden_route(who): return
    print("ECLIPSE ANCHOR GARDEN PASS")
    quit()

func _garden_route(who: String) -> bool:
    var slot := "user://orchard-%s.json" % Crypto.new().generate_random_bytes(8).hex_encode()
    game = load("res://scenes/main.tscn").instantiate()
    game.save_file = slot
    root.add_child(game)
    game.story_room = 4
    game.story_hero = who
    game.enter_journey(who)
    var grove = game.sky.grove
    var origin: float = grove.position.x
    var state: Dictionary = game.sky.progress[1]
    if not check(state.grove_rings == 0 and not state.grove_sail and is_instance_valid(grove.gate),"old and new saves start with closed shutters"): return false
    if not await _walk_to(origin+710): return false
    game.joystick.axis = Vector2.RIGHT
    await _frames(42)
    game.joystick.axis = Vector2.ZERO
    if not check(game.hero.position.x < origin+746 and not grove.interact(game.hero.position),"lower safety path ends at a physical gate"): return false
    if not await _walk_to(origin+90): return false
    if not check(not grove.interact(game.hero.position),"furling winch still locked"): return false
    if not await _hook_to(Vector2(-224,349),false): return false
    if not check(state.grove_rings == 1 and game.atlas.current_room() == 4,"first ring reached above safe catch floor"): return false
    await _capture_grove(who+"-first")
    if not await _hook_to(Vector2(-522,166),false): return false
    if not check(state.grove_rings == 2 and game.atlas.current_room() == 5 and not is_instance_valid(grove.gate),"second angled hook opens the gate"): return false
    if not await _walk_to(origin+969): return false
    await _frames(85)
    if not await _walk_to(origin+887): return false
    var cores: int = game.echoes.cores
    game._interact()
    if not check(state.grove_sail and game.dialogue.visible and game.echoes.cores == cores + 1 and game.atlas.current_room() == 6,"read sail, collect one core and discover nursery"): return false
    game._interact()
    game._interact()
    if not check(game.echoes.cores == cores+1,"rereading the hem gives no extra currency"): return false
    game._interact()
    await _capture_grove(who+"-sail")
    if not await _walk_to(origin+1017): return false
    game._interact()
    if not check(game.hero.position.distance_to(grove.position+grove.DOCK) < 2,"winch brings hero to the training court"): return false
    game._interact()
    if not check(game.hero.position.distance_to(grove.position+grove.WINCH) < 2,"winch also carries hero back to nursery"): return false
    game.queue_free()
    await process_frame
    game = load("res://scenes/main.tscn").instantiate()
    game.save_file = slot
    root.add_child(game)
    game.enter_journey(who)
    grove = game.sky.grove
    if not check(grove.state.grove_sail and not is_instance_valid(grove.gate) and game.atlas.discovered.has("4/6/0"),"reopening slot restores doorway, return route and map"): return false
    if not await _walk_to(grove.position.x+887): return false
    game.queue_free()
    await process_frame
    DirAccess.remove_absolute(ProjectSettings.globalize_path(slot))
    return true

func _capture_grove(label: String) -> void:
    var folder := OS.get_environment("ECLIPSE_GROVE_CAPTURE")
    if folder.is_empty(): return
    await RenderingServer.frame_post_draw
    root.get_texture().get_image().save_png(folder.path_join(label+".png"))
