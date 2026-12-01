extends "res://tests/horizon_playthrough.gd"
## One run from the real journey entry to the lighthouse, using collision, attacks and gates.
func _run() -> void:
    for who in ["Kha", "An"]:
        await _journey(who)
        if failed: return
        game.queue_free()
        await process_frame
    print("ECLIPSE CONTINUOUS STORY PASS")
    quit()

func _journey(who: String, continuing := false) -> void:
    game = load("res://scenes/main.tscn").instantiate()
    var slot := "user://eclipse-journey-test-%d-%s.json" % [OS.get_process_id(), who]
    game.save_file = slot
    game.save_enabled = true
    root.add_child(game)
    if not check(game.menu.visible and not game.started, "menu is the first screen"): return
    game.enter_journey(who)
    if not check(game.current_trial == 0 and game.started and not game.dialogue.visible, "new journey begins in real Làng Trăng gameplay"): return
    if not check(not game.atlas.region_visible(1), "atlas conceals regions not yet entered"): return
    for chapter in range(3):
        if not await _complete_ground(chapter, who): return
        if not check(game.atlas.region_visible(chapter + 1), "walking through a gate reveals its real next region"): return
    for stage in range(3):
        if not await _complete_sky(stage, who): return
    if not check(game.sky.stage == 3 and game.story_room == 6, "summit gate leads into the coast"): return
    if not await _walk_horizon(): return
    if not await _defeat_sky_boss(3, who): return
    var sky = game.sky
    if not await _walk_to(sky.point(Vector2(3510,181)).x): return
    game._interact()
    if not check(sky.coast_doors[2].collision_layer == 0, "physical gate opens into the last courtyard"): return
    if not await _walk_to(sky.point(Vector2(3590,181)).x): return
    if not await _leap(sky.point(Vector2(3740,162)).x,162,false): return
    if not await _leap(sky.point(Vector2(3950,162)).x,162,true): return
    if not await _leap(sky.point(Vector2(4115,105)).x,105,true): return
    if not await _walk_to(sky.point(Vector2(4310,81)).x): return
    game._interact()
    if not check(game.journey_complete and game.victory_panel.visible and sky.progress[3].won, "interaction illuminates the lighthouse and closes the route"): return
    game.trials.return_menu()
    game.preview_harbor()
    if not check(game.harbor_preview and is_instance_valid(game.sky.harbor), "menu has a playable epilogue preview"): return
    game.trials.return_menu()
    if not check(game.trials.wins[1] and game.story_room == 6, "practice does not overwrite campaign progress"): return
    await _reload(slot)
    if not check(game.character == who and game.journey_complete, "disk restore of lit lighthouse"): return
    if not await _sail_home(slot): return
    if not continuing: DirAccess.remove_absolute(ProjectSettings.globalize_path(slot))
    print("ECLIPSE HOMECOMING PASS ", who)

func _reload(slot: String) -> void:
    game.queue_free()
    await process_frame
    game = load("res://scenes/main.tscn").instantiate()
    game.save_file = slot
    game.save_enabled = true
    root.add_child(game)
    game.enter_journey("An")
    await _frames(3)

func _sail_home(slot: String) -> bool:
    var base: float = game.sky.origin
    if not await _walk_to(base + 4800): return false
    await _frames(65)
    if not check(absf(game.hero.position.y - 496) < 3, "walk into tidal flats"): return false
    game._interact()
    if not check(not game.sky.progress[3].harbor_lamp, "hidden lamp cannot be picked up early"): return false
    game.arts.cast(3)
    game._interact()
    if not check(game.sky.progress[3].harbor_lamp, "reveal and collect the lantern"): return false
    if not await _leap(base + 4920, 434, false): return false
    if not await _leap(base + 5020, 350, false): return false
    if not await _walk_to(base + 5180): return false
    game._interact()
    await _frames(345)
    if not check(game.hero.position.x > base+5720 and game.sky.progress[3].ferry_arrived, "ferry carries the grounded hero to east shore"): return false
    await _reload(slot)
    if not check(absf(game.hero.position.x - (base + 6100)) < 3, "fresh scene continues at eastern dock"): return false
    game._interact()
    if not check(game.current_trial == 0 and game.sky.progress[3].homecoming, "Tín returns to the village"): return false
    if not await _walk_to(290): return false
    game._interact()
    return check(game.dialogue.visible and "Hết hồi I" in game.dialogue_label.text, "keeper welcomes the returning boat")
