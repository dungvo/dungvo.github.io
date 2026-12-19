extends "res://tests/sky_playthrough.gd"

func _run() -> void:
    for who in ["An","Kha"]:
        if not await _visit(who): return
    print("ECLIPSE TIDE SURVEY PASS")
    quit()

func _visit(who: String) -> bool:
    var slot := "user://survey-%s.json" % Crypto.new().generate_random_bytes(8).hex_encode()
    game = load("res://scenes/main.tscn").instantiate()
    game.save_file = slot
    root.add_child(game)
    game.story_room = 2
    game.story_hero = who
    game.enter_journey(who)
    var base := 3840
    if not await _walk_to(base+581): return false
    game._control_pressed("jump")
    await _frames(8)
    game._control_released("jump")
    game.arts.cast(5)
    await _frames(35)
    game._interact()
    game._interact()
    if not await _walk_to(base+506): return false
    game._interact()
    await _frames(12)
    if not check(game.atlas.current_room()==5 and game.hero.is_on_floor(),"rope reaches lower cave floor"): return false
    if not await _walk_to(base+355): return false
    if not await _leap(base+416,878,false): return false
    if not await _leap(base+529,844,false): return false
    game._interact()
    game._interact()
    if not await _walk_to(base+670): return false
    await _frames(38)
    if not await _leap(base+799,828,false): return false
    if not await _leap(base+922,794,false): return false
    game._interact()
    game._interact()
    await _capture("cave-"+who)
    var cores: int = game.echoes.cores
    game._interact()
    game._interact()
    if not check("rubbing" in game.echoes.survey and game.atlas.visited(2,6) and game.echoes.cores==cores,"lower chamber has one rubbing and a chart mark"): return false
    # Loadout fixture: three wicks obtained on the previous village/forest legs.
    game.wicks.collected = 7
    game.facing = -1
    for art in [2,0,2]:
        var had_channel: bool = "channel" in game.echoes.survey
        if not check(game.wicks.weave(art) and game.wicks.cast(),"cast at the valve"): return false
        await _frames(110)
        if art==0 and not check("channel" in game.echoes.survey,"sword diverts the stream"): return false
        if art==2 and not check(("steam" in game.echoes.survey)==had_channel,"fire needs diverted water"): return false
        game.wicks.tick(14.0)
    if not await _walk_to(base+1020): return false
    await _frames(40)
    if not await _walk_to(base+974): return false
    game._interact()
    if not check("thread" in game.echoes.survey,"collect the thread at the foot of the stone"): return false
    game._interact()
    game._interact()
    if not check(not game.trials.routes.survey.below and game.hero.position.x==base+1180,"channel reaches the bank"): return false
    game._interact()
    if not check(game.trials.routes.survey.below,"return through the unlocked channel"): return false
    if not await _walk_to(base+226): return false
    game._interact()
    if not check(not game.trials.routes.survey.below and game.atlas.current_room()==4,"back through the rope"): return false
    game.trials.return_menu()
    game.queue_free()
    await process_frame
    game = load("res://scenes/main.tscn").instantiate()
    game.save_file = slot
    root.add_child(game)
    if not check("rubbing" in game.echoes.survey and "thread" in game.echoes.survey,"rubbing and channel restored from disk"): return false
    game.story_room = 5
    game.enter_journey(who)
    base = int(game.sky.origin)
    if not await _walk_to(base+283): return false
    game.facing = 1
    game.arts.cast(0)
    await _frames(29)
    if not await _walk_to(base+1489): return false
    if not await _leap(base+1565,395,false): return false
    if not await _leap(base+1695,335,false): return false
    if not await _walk_to(base+1745): return false
    game._interact()
    game._interact()
    if not await _walk_to(base+1910): return false
    await _frames(30)
    if not await _leap(base+2041,348,false): return false
    if not await _leap(base+2170,295,false): return false
    game._interact()
    game._interact()
    game._interact()
    game._interact()
    if not check("lens" in game.echoes.survey and game.echoes.cores==cores+1 and game.atlas.visited(5,4) and game.atlas.visited(5,5),"both mountain rooms, one lens reward"): return false
    await _capture("peak-"+who)
    if not await _walk_to(base+1300): return false
    if not check(game.atlas.current_room()==0,"return along lower rim"): return false
    game.queue_free()
    await process_frame
    DirAccess.remove_absolute(ProjectSettings.globalize_path(slot))
    return true

func _capture(label: String) -> void:
    var folder := OS.get_environment("ECLIPSE_SURVEY_CAPTURE")
    if folder.is_empty(): return
    await RenderingServer.frame_post_draw
    root.get_texture().get_image().save_png(folder.path_join(label+".png"))
