extends "res://tests/routes_playthrough.gd"
const Book := preload("res://scripts/river_book.gd")

func _run() -> void:
    for i in Book.REGIONS.size():
        if not await _visit(i): return
    print("ECLIPSE RIVER POSTS PASS")
    quit()

func _visit(i: int) -> bool:
    var region: int=Book.REGIONS[i]
    var slot:="user://post-%s.json" % Crypto.new().generate_random_bytes(8).hex_encode()
    var saved:={"version":2,"story_hero":"Kha","story_room":mini(7,region),"secrets":[true,true,true],"sky":[{},{},{},{"homecoming":true}],"timeline":{"metal":7},"sea":{"signal":true,"in_port":true,"braked":true,"rescued":true,"chain_cut":true,"warden":region==9,"ledger":region==9,"mirror":region==9,"drum":region==9,"wick":region==9,"shade":region==9,"dawn":region==9,"coast":{"era":2,"lit":true,"defeated":[false,false,true]}}}
    var file:=FileAccess.open(slot,FileAccess.WRITE)
    file.store_string(JSON.stringify(saved))
    file.close()
    game=load("res://scenes/main.tscn").instantiate()
    game.save_file=slot
    root.add_child(game)
    game.enter_journey("Kha")
    await _frames(8)
    var post=game.posts
    if not check(post.station==i,"arrive in "+str(region)): return false
    if not await _walk_to(post.position.x): return false
    game._interact()
    if not check(i in post.jobs and game.dialogue.visible,"talk to "+Book.PEOPLE[i]): return false
    game._interact()
    for j in 3:
        if region in [3,4,5] and j==1:
            if not await _walk_to(post.world_x(300,region)): return false
            game.facing=-1 if region==4 else 1
            game.arts.cast(0)
            await _frames(32)
        var id:=i*3+j
        if not await _walk_to(post.den(j)): return false
        for frame in range(1900):
            if id in post.samples: break
            var foe=post.beast
            if is_instance_valid(foe):
                var gap: float=foe.position.x-game.hero.position.x
                game.joystick.axis=Vector2(signf(gap) if absf(gap)>59 else 0.0,0)
                if absf(gap)>1: game.facing=1 if gap>0 else -1
                if frame%13==0: game._request_attack()
                if frame%150==0: game.arts.cast(4)
                if frame%150==50: game._signature()
                if game.health<game.max_health: game._skill()
            if not check(game.death_time<=0,"survive "+Book.FAUNA[id][0]): return false
            await physics_frame
        game.joystick.axis=Vector2.ZERO
        if not check(id in post.samples,"collect "+Book.FAUNA[id][4]): return false
        await _frames(30)
    if not await _walk_to(post.position.x): return false
    game._interact()
    game._interact()
    if not check(i in post.tools and post.use_tool() and not post.use_tool(),"equip, use, cooldown"): return false
    game.loadout.open(2)
    game.loadout._posts(i)
    game.loadout.close()
    game._interact()
    game._interact()
    if not check(post.tools.count(i)==1,"one tool per job"): return false
    game.queue_free()
    await process_frame
    game=load("res://scenes/main.tscn").instantiate()
    game.save_file=slot
    root.add_child(game)
    game.enter_journey("Kha")
    if not check(game.posts.equipped==i and game.posts.complete(i),"recover station from disk"): return false
    game.queue_free()
    await process_frame
    DirAccess.remove_absolute(ProjectSettings.globalize_path(slot))
    return true
