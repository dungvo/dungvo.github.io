extends "res://tests/campaign_playthrough.gd"

const Trials := preload("res://scripts/quick_trials.gd")

func _run() -> void:
    game = preload("res://scenes/main.tscn").instantiate()
    game.save_file = "user://weaver-test-%d.json" % OS.get_process_id()
    root.add_child(game)
    game.story_hero = "Kha"
    game._persist()
    var saved := FileAccess.get_file_as_bytes(game.save_file)
    for route in Trials.CHAPTER:
        for clue in ([false,true] if route=="weaver" else [false]):
            if not check(Trials.enter(game,route,"An",clue),"launch " + route): return
            await _frames(6)
            if not check(game.started and game.character=="An" and not game.dialogue.visible,"controller active in "+route): return
            if route in ["guardian","wolf","weaver"] and not check(game.trials.boss.awake,"arena wakes"): return
            if route=="bells" and not check(game.trials.routes.mud_bells.inside,"lower bells"): return
            if route=="channel" and not check(game.trials.routes.survey.below,"valve chamber"): return
            if route=="wicks" and not check(game.wicks.cast(),"practice casts an equipped fusion"): return
            if route=="weaver" and not await _measure_blink(clue): return
            game._persist()
            game.trials.return_menu()
            await process_frame
            if not check(game.story_hero=="Kha" and game.echoes.survey.is_empty() and game.wicks.collected==0 and not game.started,"restore campaign state"): return
            if not check(saved==FileAccess.get_file_as_bytes(game.save_file),"campaign bytes identical"): return
    DirAccess.remove_absolute(ProjectSettings.globalize_path(game.save_file))
    print("ECLIPSE WEAVER TRIAL PASS")
    quit()

func _measure_blink(clue: bool) -> bool:
    var boss = game.trials.boss
    game.set_physics_process(false)
    for late in [false,true]:
        boss.phase_two = late
        boss.action_count = 2
        boss._choose_attack(game,game.hero.position-boss.position)
        var mark: Vector2 = boss.blink_destination
        var origin: float = boss.position.x
        if not check(boss.silver_clue==clue and is_equal_approx(boss.clock,0.42 if late else 0.60),"optional stitches and tell interval"): return false
        game.hero.position.x += 20
        var steps := 0
        while boss.state=="blink_tell" and steps<40:
            if not check(boss.position.x==origin and boss.blink_destination==mark,"destination stays locked"): return false
            boss.step(1.0/60.0,game)
            steps+=1
        if not check(steps in ([26] if late else [36,37]) and boss.state=="tell" and is_equal_approx(boss.position.x,mark.x) and boss.sprite.material!=null,"teleport and reappear"): return false
        print("ECLIPSE BLINK ",steps," physics ticks, thread=",clue," phase_two=",late)
        for i in 16: boss.step(1.0/60.0,game)
        if not check(boss.sprite.material==null and boss.state=="tell","fully visible before strike"): return false
        if late:
            for i in 55: boss.step(1.0/60.0,game)
            if not check(boss.state=="tell" and boss.move_name=="seal","second attack has a separate tell"): return false
        boss.reset_encounter()
        boss.awake = true
    game.set_physics_process(true)
    return true
