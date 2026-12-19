extends "res://tests/routes_playthrough.gd"
const Ledger := preload("res://scripts/campaign_log.gd")

func _run() -> void:
    game=load("res://scenes/main.tscn").instantiate()
    game.save_file="user://log-%s.json" % Crypto.new().generate_random_bytes(8).hex_encode()
    root.add_child(game)
    game.enter_journey("An")
    await _frames(8)
    for tab in 4:
        var rows:=Ledger.entries(game,tab)
        if not check(rows.size()==[10,15,7,42][tab],"ledger size"): return
        var names := {}
        for row in rows:
            if not check(not row[1] and not names.has(row[0]),"new slot, unique entry "+row[0]): return
            names[row[0]]=true
    game.loadout.open(5)
    game.loadout._log_page(3,36)
    game.loadout.close()
    game.sky.progress[3].homecoming=true
    game.sea.board(game)
    await _frames(5)
    var time=game.sky.timeline
    time.machine()
    time.choose_familiar()
    time.equip_familiar(0)
    time.close()
    time._update_familiar(0.5)
    if not check(time.familiar_target.is_finite(),"fox follows real cache"): return
    time.travel(2)
    await _frames(2)
    time.equip_familiar(1)
    time.close()
    game.hero.position=game.sky.point(Vector2(815,530))
    time.update(0.1)
    if not check(is_instance_valid(time.hidden_platform) and time.hidden_platform.collision_layer==game.Combat.WORLD and time.hidden_platform.get_meta("art").visible,"moth lights crossing"): return
    time.equip_familiar(2)
    time.close()
    var foe=game._spawn_enemy("wolf",game.hero.position.x+32)
    foe.position=game.hero.position+Vector2(28,0)
    var hp: int=foe.hp
    time._update_familiar(4.0)
    if not check(foe.hp<hp,"raven attack"): return
    time.equip_familiar(3)
    time.close()
    game.enemies.erase(foe)
    foe.queue_free()
    game.hero.position=game.sky.point(Vector2(140,432))
    game.health=2
    game.i_frames=0
    game.hurt_time=0
    time._update_familiar(10.1)
    if not check(game.health==3,"deer healing"): return
    game._persist()
    var save=JSON.parse_string(FileAccess.get_file_as_string(game.save_file))
    if not check(save.sea.coast.companion==3 and save.timeline.companion==0,"campaign pet stays in its own save"): return
    DirAccess.remove_absolute(game.save_file)
    print("ECLIPSE CAMPAIGN LOG PASS")
    quit()
