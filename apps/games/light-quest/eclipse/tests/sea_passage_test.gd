extends "res://tests/continuous_journey_test.gd"

func _run() -> void:
    for who in ["An","Kha"]:
        if not await _voyage(who): return
    print("ECLIPSE THREE ERA PASSAGE PASS")
    quit()

func _voyage(who: String) -> bool:
    var slot := "user://sea-" + Crypto.new().generate_random_bytes(8).hex_encode() + ".json"
    game = load("res://scenes/main.tscn").instantiate()
    game.save_file = slot
    root.add_child(game)
    game.enter_journey(who)
    game.sea.board(game)
    if not check(not game.sea.active,"first act must be completed"): return false
    game.trials.return_menu()
    var previous: Dictionary = game._progress_data()
    previous.erase("sea")
    previous.sky[3].homecoming = true
    previous.timeline.lit = true
    previous.timeline.metal = 8
    previous.timeline.era = 2
    previous.atlas = ["7/3/2"]
    game._apply_progress(previous)
    game.enter_journey(who)
    if not await _board_to_buoy(who,slot): return false
    var time = game.sky.timeline
    var base: float = game.sky.origin
    game.trials.return_menu()
    game.enter_journey(who)
    await _frames(8)
    game.atlas.open()
    game.atlas._use_anchor()
    time.repaired = true
    game._interact()
    time.view_old_bridge()
    if not check(time.repaired and not time.bridge_stands() and is_instance_valid(time.hidden_platform),"recall the span after its repair"): return false
    game._interact()
    time.view_old_bridge()
    if not check(time.bridge_stands(),"return to the repaired span"): return false
    if not await _walk_to(base+47): return false
    game._interact()
    if not check(game.story_mode and game.current_trial == 0 and game.character == who,"return to the village"): return false
    if not await _walk_to(290): return false
    game._interact()
    if not check("Chị Linh" in game.dialogue_label.text,"Tín remembers the letter"): return false
    game.trials.return_menu()
    game.enter_time_coast()
    if not check(time.era == 2 and time.metal == 8 and time.lit and not time.rescued,"old standalone inventory and ending survive"): return false
    game.queue_free()
    await process_frame
    DirAccess.remove_absolute(ProjectSettings.globalize_path(slot))
    return true

func _board_to_buoy(who: String, slot: String) -> bool:
    if not await _walk_to(145): return false
    game._interact()
    var time = game.sky.timeline
    var base: float = game.sky.origin
    if not check(game.sea.active and game.story_room == 7 and game.character == who and not time.lit and time.era == 1 and not game.atlas.visited(7,3),"board a new campaign coast with original hero"): return false
    if not await _walk_to(base+534): return false
    for frame in range(155):
        game.touch.crouch = true
        game.joystick.axis = Vector2.RIGHT if game.hero.position.x < base+679 else Vector2.ZERO
        await physics_frame
        if game.hero.position.y > 620: break
    game.touch.crouch = false
    game.joystick.axis = Vector2.ZERO
    await _frames(40)
    if not check(game.atlas.current_room() == 4,"crawl into the waterworks"): return false
    if not await _walk_to(base+441): return false
    game._interact()
    if not check(time.rescued,"recover an echo in the cistern"): return false
    if not await _walk_to(base+150): return false
    game._interact()
    time.travel(0)
    if not await _walk_to(base+420): return false
    game._interact()
    if not check(time.indoors and game.atlas.current_room() == 5,"enter Bà Lam's shop"): return false
    await _frames(15)
    game._interact()
    if who == "An":
        if not await _walk_to(base+532): return false
        if not await _leap(base+615,321,true): return false
        if not await _walk_to(base+1190): return false
        game._interact()
        if not await _walk_to(base+1312): return false
        if not await _defeat_sky_boss(3,who): return false
        if not check(time.defeated[0] and time.core,"past guardian drops the repair core"): return false
        if not await _walk_to(base+1190): return false
        await _frames(12)
        game.atlas.open()
        game.atlas._use_anchor()
    if not await _walk_to(base+150): return false
    game._interact()
    time.travel(2)
    time.choose_familiar()
    time.equip_familiar(1)
    time.close()
    if not await _walk_to(base+535): return false
    if not await _leap(base+615,321,true): return false
    if not await _walk_to(base+752): return false
    await _frames(74)
    if not check(game.hero.position.y > 462,"drop below the broken bridge"): return false
    if not await _walk_to(base+822): return false
    if not await _leap(base+914,528,false): return false
    if not await _leap(base+1020,513,false): return false
    if not await _leap(base+1156,456,false): return false
    if not await _walk_to(base+1190): return false
    game._interact()
    if not check(time.rested[2],"watch post saved"): return false
    game.trials.return_menu()
    game.queue_free()
    await process_frame
    game = load("res://scenes/main.tscn").instantiate()
    game.save_file = slot
    root.add_child(game)
    game.enter_journey(who)
    time = game.sky.timeline
    if not check(game.sea.active and time.era == 2 and time.rescued and game.hero.position == game.sky.point(time.WATCH_STOP),"resume at watch post"): return false
    if not await _walk_to(base+1312): return false
    if not await _defeat_sky_boss(3,who): return false
    if not check(time.defeated[2] and game.has_boss_gift(7),"claim future guardian's power"): return false
    if not await _walk_to(base+2000): return false
    await _frames(40)
    if not check(game.arts.cast(2),"grapple the eastern anchor"): return false
    for frame in range(55):
        await physics_frame
        if game.arts.grapple_time <= 0: break
    if not check(game.i_frames > 0.3 and game.hero.position.distance_to(game.arts.grapple_target)<24,"Áo Sương protects the landing"): return false
    if not await _walk_to(base+1900): return false
    if not await _leap(base+2070,456,true): return false
    if not await _leap(base+2210,371,true): return false
    if not await _walk_to(base+2470): return false
    await _frames(40)
    game._interact()
    if not check(time.lit and game.dialogue.visible,"light the future beacon"): return false
    game._interact()
    if not await _leap(base+2460,377,false): return false
    if not await _leap(base+2565,322,false): return false
    if not await _leap(base+2481,275,false): return false
    if OS.has_environment("ECLIPSE_SEA_CAPTURE"):
        await RenderingServer.frame_post_draw
        root.get_texture().get_image().save_png(OS.get_environment("ECLIPSE_SEA_CAPTURE").path_join(who+"-buoy.png"))
    var cores: int = game.echoes.cores
    game._interact()
    if not check(game.sea.signal_found and "Linh" in game.dialogue_label.text and game.echoes.cores == cores+1,"recover Linh's letter"): return false
    game._interact()
    game._interact()
    if not check(game.echoes.cores == cores+1,"letter rewards only once"): return false
    game._interact()
    for room in range(7):
        if not check(game.atlas.visited(7,room),"physical discovery of room "+str(room)): return false
    return true
