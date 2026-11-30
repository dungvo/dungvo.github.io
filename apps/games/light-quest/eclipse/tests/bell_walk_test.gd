extends "res://tests/routes_playthrough.gd"

func _run() -> void:
    for region in range(2):
        for who in ["An", "Kha"]:
            if not await _walk_and_fight(region,who): return
    print("ECLIPSE BELL WALKS PASS")
    quit()

func _walk_and_fight(region: int, who: String) -> bool:
    var slot := "user://bells-%s.json" % Crypto.new().generate_random_bytes(8).hex_encode()
    game = load("res://scenes/main.tscn").instantiate()
    game.save_file = slot
    root.add_child(game)
    game.story_room = region
    game.story_hero = who
    game.trials.routes.air_step_unlocked = true
    game.trials.routes.opened[region] = true
    game.enter_journey(who)
    var base := region * 1920
    var routes = game.trials.routes
    var path = routes.bell_walk
    # Put the fixture at the existing relic cache. All new ledges use real movement.
    game.hero.position = Vector2(base + 1200, 158 - 24 if region == 0 else 165 - 24)
    game.hero.velocity = Vector2.ZERO
    await _frames(6)
    if not check(not path.interact(game.hero.position) and not game.loadout.can_wield(3+region),"no shortcut to the locked encounter or its weapon"): return false
    game._interact()
    if not check(routes.claimed[region] and not path.unlocked,"first E takes the relic"): return false
    game._interact()
    if not check(path.unlocked and game.echoes.walks[region],"second E pulls the rigging"): return false
    for step: Rect2 in path.STEPS[region]:
        if not await _leap(base + step.get_center().x, step.position.y, false): return false
    var floor_rect: Rect2 = path.FLOORS[region]
    var entry := 1032 if region == 0 else 1095
    if not await _leap(base + entry,floor_rect.position.y,false): return false
    game.atlas.survey()
    if not check(game.atlas.current_room() == 5 and game.atlas.discovered.has("%d/5/0" % region),"map discovers the combat floor from the landing"): return false
    var foe = game.enemies.back()
    var kind: String = path.KINDS[region]
    if not check(foe.kind == kind,"correct species in the room"): return false
    var dodge_x := 0.0
    var observed := false
    var marked := Vector2.INF
    var evaded := false
    for frame in range(1100):
        if game.echoes.known(kind): break
        if not check(game.death_time <= 0, "survive the encounter"): return false
        var dx: float = foe.position.x - game.hero.position.x
        game.facing = 1 if dx > 0 else -1
        var axis := signf(dx) if absf(dx) > 51 else 0.0
        if foe.state == "tell":
            if not observed:
                await _capture(who + "-" + kind + "-tell")
                observed = true
            if region == 1:
                if marked == Vector2.INF: marked = foe.ink_at
                if not check(marked == foe.ink_at, "ink keeps the originally marked position"): return false
                if absf(game.hero.position.x-marked.x) > 27: evaded = true
                dodge_x = foe.ink_at.x - 54 if foe.ink_at.x > base + 1090 else foe.ink_at.x + 54
                axis = signf(dodge_x - game.hero.position.x) if absf(dodge_x-game.hero.position.x) > 3 else 0.0
            elif who == "An" and foe.clock < 0.20: game._skill()
        elif observed:
            marked = Vector2.INF
            if frame % 9 == 0: game._request_attack()
            if foe.state == "recover" and game.burst_cooldown <= 0 and who == "An": game._signature()
            if absf(dx) < 96 and frame % 27 == 0: game._skill()
        game.joystick.axis = Vector2(axis,0)
        await physics_frame
    game.joystick.axis = Vector2.ZERO
    if not check(observed and game.echoes.known(kind),"actual attacks earn the weapon"): return false
    if region == 1 and not check(evaded,"a sideways step escapes the ink column"): return false
    var index := region + 3
    var compatible := who == ("An" if region == 0 else "Kha")
    game.loadout.open(0)
    game.loadout._select_weapon(index)
    game.loadout._equip()
    if not check((game.loadout.active_weapon() == index) == compatible, "weapon affinity enforced through gear interface"): return false
    if compatible:
        await _capture(who + "-gear")
        # The old cache has no energy stock. Supply currency; pay through the real forge.
        game.echoes.sparks = 5
        for n in range(5): game.loadout._feed(false)
    game.loadout.close()
    if compatible:
        var count: int = game.bolts.size()
        game._weapon_echo()
        if region == 0 and not check(game.skill_time >= 0.69, "charged sickle enables a fresh parry"): return false
        if region == 1:
            if not check(game.bolts.size() == count + 3, "charged brush casts three falling strokes"): return false
            count = game.bolts.size()
            game._resolve_attack()
            if not check(game.bolts.size() == count + 2, "brush basic splits into two moving strokes"): return false
    # Descend by the open right side of the gantry, back onto the ordinary path.
    if not await _walk_to(base+1244): return false
    await _frames(79)
    if not check(game.hero.position.y > 0, "can drop back to the normal path"): return false
    game.queue_free()
    await process_frame
    game = load("res://scenes/main.tscn").instantiate()
    game.save_file = slot
    root.add_child(game)
    game.enter_journey(who)
    if not check(game.echoes.walks[region] and game.echoes.known(kind) and game.trials.routes.bell_walk.unlocked, "reload keeps the route and learned species"): return false
    if compatible and not check(game.loadout.active_weapon() == index and game.echoes.rank(index) == 2,"loadout and charge persist"): return false
    game.queue_free()
    await process_frame
    DirAccess.remove_absolute(ProjectSettings.globalize_path(slot))
    return true

func _capture(label: String) -> void:
    var folder := OS.get_environment("ECLIPSE_BELL_CAPTURE")
    if folder.is_empty(): return
    await RenderingServer.frame_post_draw
    root.get_texture().get_image().save_png(folder.path_join(label + ".png"))
