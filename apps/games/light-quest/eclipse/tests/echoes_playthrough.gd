extends "res://tests/routes_playthrough.gd"

func _run() -> void:
    for who in ["An","Kha"]:
        if not await _letters(who): return
    if not await _boss_gifts(): return
    print("ECLIPSE ECHOES PASS")
    quit(0)

func _letters(who: String) -> bool:
    var slot := "user://echo-quest-%s-%s.json" % [Crypto.new().generate_random_bytes(8).hex_encode(),who]
    game = load("res://scenes/main.tscn").instantiate()
    game.save_file = slot
    root.add_child(game)
    game.enter_journey(who)
    var echoes = game.echoes
    game.trials.routes.try_open_loft(game.trials.routes.SHUTTER)
    if not check(not echoes.loft_open, "unlearned footprints leave the shutter closed"): return false
    if not await _walk_to(290): return false
    game._interact()
    game._interact()
    var wolf = game.enemies[0]
    for i in range(540):
        if not is_instance_valid(wolf) or wolf.state == "dead": break
        game.facing = 1 if wolf.position.x > game.hero.position.x else -1
        if i % 14 == 0: game._request_attack()
        if absf(game.hero.position.x-wolf.position.x) < 95 and i % 45 == 0: game._signature()
        await physics_frame
    if not check(echoes.known("wolf") and echoes.sparks >= 1, "first real wolf fight learns its gift"): return false
    if not await _get_secret(0): return false
    game.facing = -1
    game._dash()
    if not check(echoes.loft_open and game.dash_cooldown < 2.8, "learned dash opens shutters"): return false
    await _frames(13)
    for step in [Vector2(603,235),Vector2(510,155),Vector2(430,95),Vector2(330,75)]:
        if not await _leap(step.x,step.y,false): return false
    game._interact()
    if not check(game.dialogue.visible and echoes.letter and echoes.cores == 1, "loft letter and core"): return false
    game._interact()
    game.arts.cast(3)
    if not check(not echoes.second_ink,"cannot reveal second ink without bat"): return false
    game._interact()
    game._interact()
    if not check(echoes.cores == 1,"rereading gives no duplicate core"): return false
    # UI uses the same fee and progression data as the battle resolver.
    game.atlas.open()
    game.atlas._open_bestiary()
    if not check(paused and game.loadout.page == 3,"bestiary opens from real atlas"): return false
    game.loadout.show_page(0)
    game.loadout._feed(true)
    game.loadout._feed(false)
    if not check(echoes.charge[0] == 4 and game.loadout.damage_bonus(0) == 1, "pay for weapon and increase live damage"): return false
    game.loadout.close()
    game.trials.return_menu()
    game.enter_practice(who)
    var count: int = echoes.sparks
    game.collect_echo("bat",game.hero.position)
    if not check(echoes.sparks == count and not echoes.known("bat"),"practice protects story loot"): return false
    game.trials.return_menu()
    game.queue_free()
    await process_frame
    game = load("res://scenes/main.tscn").instantiate()
    game.save_file = slot
    root.add_child(game)
    game.enter_journey(who)
    if not check(game.echoes.charge[0] == 4 and game.echoes.letter and game.echoes.known("wolf"), "fresh instance restores collection and letter"): return false
    if not await _complete_ground(0,who): return false
    if not await _walk_to(1920+790): return false
    var bat = game.enemies.filter(func(foe): return is_instance_valid(foe) and foe.kind == "bat")
    for frame in range(900):
        if game.echoes.known("bat"): break
        if bat.is_empty() or not is_instance_valid(bat[0]): return check(false,"bat present")
        var distance: float = bat[0].position.x - game.hero.position.x
        game.joystick.axis = Vector2(signf(distance) if absf(distance)>40 else 0.0,0)
        game.facing = 1 if distance > 0 else -1
        if frame % 60 == 0: game._control_pressed("jump")
        if frame % 60 == 24: game._control_released("jump")
        if frame % 13 == 0: game._request_attack()
        if frame % 45 == 0: game._signature()
        await physics_frame
    game.joystick.axis = Vector2.ZERO
    game._control_released("jump")
    if not check(game.echoes.kills.get("bat",0) == 1, "forest bat killed with real inputs"): return false
    if not await _walk_to(1920+95): return false
    game._interact()
    if not check(game.current_trial == 0, "forest gate returns to village"): return false
    if not await _walk_to(720): return false
    if not await _leap(729,375,false): return false
    if not await _leap(641,315,false): return false
    for step in [Vector2(603,235),Vector2(510,155),Vector2(430,95),Vector2(330,75)]:
        if not await _leap(step.x,step.y,false): return false
    var before_ink: int = game.echoes.cores
    game.arts.cast(3)
    if not check(game.echoes.second_ink and game.echoes.cores == before_ink+1,"bat hearing opens letter on return"): return false
    var left: int = game.echoes.sparks
    game.loadout.open(0)
    game.loadout._feed(true)
    if not check(game.echoes.charge[0] == 5 and game.echoes.sparks == left+2,"excess core energy returned"): return false
    game.loadout._feed(false)
    if not check(game.echoes.sparks == left+2,"capped weapon does not consume materials"): return false
    game.loadout.close()
    var bolts_before: int = game.bolts.size()
    game._signature()
    if not check(game.bolts.size() > bolts_before,"rank two pours a projectile into the real Q attack"): return false
    var ledger = game.echoes
    var before_boss: int = ledger.cores
    ledger.claim_boss(0)
    if not check(ledger.cores == before_boss and ledger.trophies.size() == 1,"unique boss shard"): return false
    # Technique fixtures use purchased levels, live hit logic and a real hostile body.
    var target: Node2D
    for weapon_id in [1,2]:
        ledger.cores += 2
        if not check(ledger.feed(weapon_id,true) and ledger.feed(weapon_id,true), "forge both alternate weapons"): return false
        game.loadout._choose_weapon(weapon_id)
        game.burst_cooldown = 0
        game.dash_cooldown = 2
        game.shield_cooldown = 3
        var hp_before := 0
        await _frames(28)
        game.facing = -1
        if weapon_id == 2:
            target = game._spawn_enemy("golem",game.hero.position.x+72)
            target.position = game.hero.position + Vector2(-78 if who == "Kha" else 72,0)
            await _frames(1)
            hp_before = target.hp
        game._signature()
        if weapon_id == 1 and not check(game.dash_cooldown == 0 and game.shield_cooldown == 0,"Tháo Nút resets K and L"): return false
        if weapon_id == 2 and not check(target.hp < hp_before,"Dội Tinh hits a nearby enemy"): return false
    var snapshot: Dictionary = game._progress_data().duplicate(true)
    snapshot.erase("echoes")
    game._apply_progress(snapshot)
    if not check(game.echoes.cores == 1 and game.echoes.trophies == [0], "existing cleared bosses earn their cores on migration"): return false
    game.queue_free()
    await process_frame
    DirAccess.remove_absolute(ProjectSettings.globalize_path(slot))
    print("LETTER ROUTE PASS ", who)
    return true

func _boss_gifts() -> bool:
    game = load("res://scenes/main.tscn").instantiate()
    game.save_enabled = false
    root.add_child(game)
    game.enter_journey("An")
    for region in range(7): game.echoes.claim_boss(region)
    await _frames(5)
    game.set_physics_process(false)
    game.i_frames = 0
    game.arts.cast(4)
    if not check(game.i_frames >= 0.5, "bell protection"): return false
    var golem = game._spawn_enemy("golem",game.hero.position.x + 55)
    await _frames(2)
    game._dash()
    if not check(golem.hp == 4, "dash fang deals one damage"): return false
    game.health = 1
    golem.take_hit(4, game)
    if not check(game.health == 2 and game.echoes.known("golem"), "shadow healing on a real kill"): return false
    game.arts.cast(3)
    if not check(game.health == 3, "pollen heal"): return false
    game._signature()
    if not check(game.health == 4, "lighthouse heal"): return false
    var victim = game._spawn_enemy("golem",game.hero.position.x + 60)
    await _frames(2)
    game.arts.hit_actors.clear()
    game.arts.dive_time = 0.8
    game.arts.after_move()
    if not check(victim.hp == 1, "summit impact deals four"): return false
    game.demo_room_select.select(3)
    game._start("An")
    game.hero.position = game.sky.point(Vector2(560,76))
    game.facing = 1
    game.dash_cooldown = 2
    await _frames(3)
    if not check(game.arts.cast(2) and game.dash_cooldown == 0, "visible wind tether refreshes dash"): return false
    game.queue_free()
    await process_frame
    print("ALL SEVEN BOSS GIFTS PASS")
    return true
