extends "res://tests/campaign_playthrough.gd"
## Staged review reel, using real input, damage and the story scene.
func _run() -> void:
    root.size=Vector2i(960,540)
    game=load("res://scenes/main.tscn").instantiate()
    game.save_enabled=false
    root.add_child(game)
    game.enter_journey("An")
    game.curtain.hide()
    game.hero.position=Vector2(1430,432)
    game._snap_view()
    var boss=game.trials.boss
    var w=game.wicks
    boss.position.x=1500
    boss.awake=true
    boss.facing=-1
    boss.charge_direction=-1
    boss.move_name="cleave"
    boss._set_state("tell",0.84)
    await _frames(48)
    game.facing=1
    game._control_pressed("dash")
    await _frames(6)
    game._control_released("dash")
    if not check(game.counter_time>0 and boss.hp==boss.max_hp,"overlapping dash earns a manual counter"): return
    game._request_attack()
    await _frames(25)
    if not check(boss.hp==boss.max_hp-3,"manual riposte deals three damage"): return
    await _frames(18)
    boss.awake=false
    game.hero.position=w.MARKS[0]
    game._snap_view()
    await _frames(20)
    for beat in 2:
        while fmod(w.signal_clock,1.5)>0.32 or int(w.signal_clock/1.5)==w.answered_beat: await physics_frame
        game._interact()
    if not check(w.collected==1,"answer lamp twice"): return
    await _frames(26)
    game.hero.position=w.MARKS[1]
    game._snap_view()
    await _frames(18)
    if not check(w.weave(0) and w.cast(),"first fusion"): return
    await _frames(68)
    game.sky.progress[3].homecoming=true
    game.sea.board(game)
    game.sea.chain_cut=true
    game.sea.signal_found=true
    game.sea.port_rest=true
    game.sea.swap_bank(game,true)
    game.swap_archer()
    game.curtain.hide()
    w.cooldown=0 # Time skipped between the forest and the rescued crew.
    w.collected |= 4
    await _frames(20)
    if not check(w.weave(1) and w.cast(),"cast palm at wreck"): return
    await _frames(65)
    game.facing=1
    game._control_pressed("skill")
    await _frames(75)
    game._control_released("skill")
    game._interact()
    if not check(w.hull_memory,"read memory on wreck"): return
    await _frames(100)
    print("ECLIPSE FOUR CHAPTERS PASS")
    quit()
