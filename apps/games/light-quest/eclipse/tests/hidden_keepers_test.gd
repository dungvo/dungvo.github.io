extends "res://tests/routes_playthrough.gd"

func _run() -> void:
    for region in [1,2,4]:
        if not await _visit(region): return
    print("ECLIPSE OPTIONAL KEEPERS PASS")
    quit()

func _visit(region: int) -> bool:
    var slot := "user://keeper-%s.json" % Crypto.new().generate_random_bytes(8).hex_encode()
    var old := {"version":2,"story_room":region,"story_hero":"Kha","echoes":{"kills":{"mage":1},"watch_open":true,"watch_report":true,"well_open":true,"well_chart":true,"survey":["staff","rubbing"]},"sky":[{},{"grove_rings":2,"grove_sail":true},{},{}]}
    var file := FileAccess.open(slot,FileAccess.WRITE)
    file.store_string(JSON.stringify(old))
    file.close()
    game = load("res://scenes/main.tscn").instantiate()
    game.save_file = slot
    root.add_child(game)
    game.enter_journey("Kha")
    if region==2:
        if not await _walk_to(3840+583): return false
        await _frames(45)
        if not await _walk_to(3840+506): return false
        game._interact()
        if not check(game.trials.routes.survey.below,"rope leads into cave"): return false
    await _frames(5)
    var site: Node2D = game.keepers
    if not check(site.index>=0,"old save unlocks regional encounter"): return false
    if not await _walk_to(site.position.x): return false
    game._interact()
    var foe = site.keeper
    if not check(is_instance_valid(foe) and foe.awake,"ring the optional buoy "+str(region)): return false
    var cores: int = game.echoes.cores
    var saw_phase := false
    var saw_mark := false
    for frame in range(2500):
        if region in site.trophies: break
        if not check(game.death_time<=0,"survive "+foe.title): return false
        var gap: float = foe.position.x-game.hero.position.x
        if not saw_mark and foe.move_name=="buoy_call" and foe.state=="tell":
            var folder := OS.get_environment("ECLIPSE_KEEPER_CAPTURE")
            if not folder.is_empty():
                await RenderingServer.frame_post_draw
                root.get_texture().get_image().save_png(folder.path_join("keeper-%d.png" % region))
        saw_mark = saw_mark or foe.attacks_seen.has("buoy_call")
        saw_phase = saw_phase or foe.phase_two
        var direction: float = signf(gap)
        game.facing = -1 if gap<0 else 1
        var axis := direction if absf(gap)>230 else (-direction if absf(gap)<105 else 0.0)
        var local: float = game.hero.position.x-site.position.x
        if (local< -160 and axis<0) or (local>210 and axis>0): axis=0
        game.joystick.axis = Vector2(axis,0)
        if frame%13==0: game._request_attack()
        if game.health<game.max_health: game._skill()
        if frame%160==0: game.arts.cast(4)
        if foe.state=="tell" and foe.clock<0.15 and frame%3==0: game._control_pressed("jump")
        if foe.state!="tell": game._control_released("jump")
        await physics_frame
    game.joystick.axis=Vector2.ZERO
    game._control_released("jump")
    if not check(saw_mark and saw_phase and region in site.trophies and game.echoes.cores==cores+1,"two phases and one reward"): return false
    if not check(not game.echoes.trophies.has(region),"main boss still alive"): return false
    game.queue_free()
    await process_frame
    game = load("res://scenes/main.tscn").instantiate()
    game.save_file = slot
    root.add_child(game)
    game.enter_journey("Kha")
    if not check(region in game.keepers.trophies and game.echoes.cores==cores+1,"trophy restored"): return false
    game.queue_free()
    await process_frame
    DirAccess.remove_absolute(ProjectSettings.globalize_path(slot))
    return true
