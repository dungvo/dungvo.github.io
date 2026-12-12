extends "res://tests/routes_playthrough.gd"

func _run() -> void:
    var slot:="user://wick-%s.json" % Crypto.new().generate_random_bytes(8).hex_encode()
    game=load("res://scenes/main.tscn").instantiate()
    game.save_file=slot
    root.add_child(game)
    game.enter_journey("An")
    await _frames(4)
    var w=game.wicks
    if not check(not w.weave(0) and not w.cast(),"empty lantern"): return
    if not await _walk_to(290): return
    game._interact()
    game._interact()
    if not await _walk_to(505): return
    if not check(w.collected==0,"walking past signal leaves wick in water"): return
    for beat in 2:
        while fmod(w.signal_clock,1.5)>0.4 or int(w.signal_clock/1.5)==w.answered_beat: await physics_frame
        game._interact()
        game._interact()
    if not check(w.collected==1,"discover boat wick"): return
    if not await _walk_to(924): return
    if not check(w.collected==3 and w.weave(0),"weave two village wicks"): return
    if not await _complete_ground(0,"An"): return
    if not await _walk_to(2355): return
    if not check(w.collected==7,"forest wick"): return
    for i in 3:
        if not check(w.weave(i),"select a recipe"): return
        game.facing=1
        var foe=game._spawn_enemy("golem",game.hero.position.x+145)
        foe.position.y=game.hero.position.y
        # Keep the target still for the frame-by-frame timing check.
        foe._set_state("recover",2)
        var hp:int=foe.hp
        if not check(w.cast() and not w.cast() and not w.weave((i+1)%3),"one cast and locked recipe during strike"): return
        await _frames(17)
        if not check(foe.hp==hp,"tell precedes damage"): return
        if i==1: game.spawn_bolt(Vector2(w.cast_area.get_center().x,w.focus.y-66),Vector2(-12,0),false,1)
        await _frames(12)
        if i==1 and not check(not w.breath_contacts.is_empty(),"fire breath contacts=%s elapsed=%s focus=%s view=%s" % [w.breath_contacts,w.elapsed,w.focus,w.cast_area]): return
        await _capture("wick-"+str(i))
        await _frames(66)
        if not check(not is_instance_valid(foe) or foe.hp<hp,"land a real ritual hit "+str(i)): return
        # Advance only the interval between duels.
        w.tick(14)
    game.loadout.open(6)
    game.loadout._pick_wick(0)
    game.loadout._pick_wick(1)
    await _capture("wick-table")
    game.loadout.close()
    game.queue_free()
    await process_frame
    game=load("res://scenes/main.tscn").instantiate()
    game.save_file=slot
    root.add_child(game)
    game.enter_journey("An")
    if not check(game.wicks.learned==7 and game.wicks.equipped==2,"reload woven skills"): return
    game.enter_time_coast()
    if not check(not game.wicks.cast(),"standalone has no campaign flames"): return
    DirAccess.remove_absolute(ProjectSettings.globalize_path(slot))
    print("ECLIPSE WICK RITUAL PASS")
    quit()

func _capture(filename: String) -> void:
    var folder:=OS.get_environment("ECLIPSE_WICK_CAPTURE")
    if folder.is_empty(): return
    await RenderingServer.frame_post_draw
    root.get_texture().get_image().save_png(folder.path_join(filename+".png"))
