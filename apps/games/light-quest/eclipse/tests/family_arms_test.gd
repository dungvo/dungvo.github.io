extends "res://tests/routes_playthrough.gd"

func _run() -> void:
    game=load("res://scenes/main.tscn").instantiate()
    game.save_file="user://arms-%s.json" % Crypto.new().generate_random_bytes(8).hex_encode()
    root.add_child(game)
    game.enter_journey("An")
    await _frames(10)
    var arms=game.family
    if not check(not arms.equip(game,5),"locked pattern"): return
    game.posts.restore({"jobs":range(8),"samples":range(24),"tools":range(8),"equipped":0})
    game.echoes.sparks=54
    for who in ["An","Kha","Linh"]:
        game.character=who
        game.loadout.open(4)
        game.loadout.close()
        for i in 6:
            if not check(arms.equip(game,i) and arms.index(game)==i,who+" equip "+str(i)): return
            if not check(arms.temper(game) and not arms.temper(game),"one infusion per weapon"): return
            var before: int=game.bolts.size()
            arms.echo(game)
            if not check(game.bolts.size()>before,"charged weapon fires"): return
            game._attack()
            game._resolve_attack()
            if who!="An" and not check(not game.bolts.is_empty(),"projectile"): return
        game.shield_cooldown=4.0
        game.burst_cooldown=4.0
        game.posts.cooldown=4.0
        arms.tick(10)
        for i in 2:
            if not check(arms.cast(game,i) and not arms.cast(game,i),"cast and cooldown "+who): return
        if not check(is_equal_approx(arms.recovery[0],3.3) and arms.recovery[1]==6.0 and game.posts.cooldown==3,"inherited recovery"): return
        if who=="Kha" and not check(game.shield_cooldown==1.5,"tide swap"): return
    game.posts.cooldown=0
    if not check(game.posts.use_tool() and game.posts.cooldown==7 and game.i_frames>=0.45,"tool gifts"): return
    var disk=JSON.parse_string(FileAccess.get_file_as_string(game.save_file))
    arms.restore({})
    game._apply_progress(disk)
    if not check(arms.carried=={"An":5,"Kha":5,"Linh":5},"three independent weapons from disk"): return
    if not check(arms.tempered.size()==18 and game.echoes.sparks==0,"restore eighteen charged weapons"): return
    game.enter_time_coast()
    if not check(arms.index(game)==-1 and not arms.cast(game,0),"standalone isolation"): return
    DirAccess.remove_absolute(game.save_file)
    print("ECLIPSE FAMILY ARMS PASS")
    quit()
