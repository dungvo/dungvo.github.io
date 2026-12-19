extends "res://tests/routes_playthrough.gd"

const Bells := preload("res://scripts/mud_bells.gd")

func _run() -> void:
    for who in ["An", "Kha"]:
        if not await _route(who): return
    print("ECLIPSE MUD BELLS PASS")
    quit()

func _route(who: String) -> bool:
    var slot := "user://mud-bells-%s.json" % Crypto.new().generate_random_bytes(8).hex_encode()
    game = load("res://scenes/main.tscn").instantiate()
    game.save_file = slot
    root.add_child(game)
    game.enter_journey(who)
    if not await _walk_to(Bells.MOUTH.x): return false
    game._interact()
    await _frames(10)
    if not check(game.atlas.current_room() == 6 and game.hero.is_on_floor(), "descend from village into mapped room"): return false
    if not await _walk_to(405): return false
    if not await _leap(Bells.HIGH.x,832,false): return false
    game._interact()
    if not check(not game.echoes.bells_open, "high bell alone cannot lift the stairs"): return false
    if not await _walk_to(Bells.LOW.x): return false
    await _frames(40)
    game._interact()
    if not check(game.trials.routes.mud_bells.low_rang, "lower bell tensions its line"): return false
    if not await _walk_to(405): return false
    if not await _leap(Bells.HIGH.x,832,false): return false
    game._interact()
    if not check(game.echoes.bells_open, "the two physical bells unlock the climb"): return false
    if not await _leap(595,760,false): return false
    if not await _leap(Bells.SHELF.x,689,false): return false
    game._interact()
    if not check(game.dialogue.visible and game.echoes.shuttle_found,"take the shuttle on the upper shelf"): return false
    game._interact()
    game._interact()
    if not check(game.hero.position.distance_to(Bells.OUTLET) < 4,"shortcut reaches other side of village"): return false
    game._interact()
    if not check(game.atlas.current_room()==6,"shortcut works in reverse"): return false
    game._respawn()
    if not check(not game.trials.routes.mud_bells.inside and game.cam.limit_bottom == 600 and game.cam.limit_top == -250,"retry restores surface camera"): return false
    game.queue_free()
    await process_frame
    game = load("res://scenes/main.tscn").instantiate()
    game.save_file = slot
    root.add_child(game)
    game.enter_journey(who)
    if not check(game.echoes.shuttle_found and not game.echoes.thread_tied, "shuttle survives reload"): return false
    if not await _complete_ground(0, who): return false
    if not check(game.current_trial==1, "cross real forest gate"): return false
    if not await _walk_to(1920+Bells.FOREST_POST.x): return false
    game._interact()
    if not check(game.echoes.thread_tied and game.dialogue.visible, "crew raises the forest signal"): return false
    game._interact()
    if not await _walk_to(1920+95): return false
    game._interact()
    if not check(game.current_trial==0 and game.echoes.thread_tied, "signal remains on return to village"): return false
    var disk: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(slot))
    if not check(disk.echoes.thread_tied, "forest hand-in persisted"): return false
    game.queue_free()
    await process_frame
    DirAccess.remove_absolute(slot)
    print("ECLIPSE MUD BELLS ROUTE ", who)
    return true
