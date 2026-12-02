extends "res://tests/sea_passage_test.gd"
func _run() -> void:
    for who in ["An","Kha"]:
        if not await _route(who): return
    if not await _route("Kha",true): return
    print("ECLIPSE PORT RESCUE PASS")
    quit()

func _route(who: String, recruit := false) -> bool:
    await _journey(who,true)
    if failed: return false
    var slot: String = game.save_file
    if game.dialogue.visible: game._interact()
    if not await _board_to_buoy(who,slot): return false
    var base: float = game.sky.origin
    if not await _walk_to(base+2455): return false
    for i in 3: game._interact()
    if not check(game.sea.in_port,"three pulls reach the flooded port"): return false
    if not check(not game.swap_archer(),"Linh locked before bow tutorial"): return false
    if not await _walk_to(base+4460): return false
    if not await _leap(base+4540,397,false): return false
    if not await _leap(base+4640,346,false): return false
    if not await _leap(base+4770,296,false): return false
    game._interact()
    if not check(game.sea.braked,"brake the winch"): return false
    if not await _walk_to(base+5010): return false
    await _frames(40)
    var cores: int = game.echoes.cores
    game.arts.cast(4)
    if not check(game.sea.rescued and game.echoes.cores==cores+1,"free Linh using the bell"): return false
    game._interact()
    await _frames(3)
    game._interact()
    await _frames(35)
    if not check(not game.sea.chain_cut,"a premature shot misses"): return false
    game._interact()
    await _frames(32)
    game._interact()
    await _frames(35)
    if not check(game.sea.chain_cut and not is_instance_valid(game.sea.port.gate),"aimed arrow breaks the physical chain"): return false
    if recruit:
        game._interact()
        if not check(game.character=="Linh","take the bow after the tutorial"): return false
        if not await _walk_to(base+4130): return false
        game.facing = 1
        game._request_attack()
        await _frames(75)
        if not check(game.sea.practice_bell,"free arrow hits the dock bell"): return false
        game._control_pressed("skill")
        await _frames(85)
        game._control_released("skill")
        game._interact()
        if not check(game.hero.is_on_floor() and game.sea.quiver,"rope lands at the quiver"): return false
        game._interact()
    if not await _walk_to(base+5450): return false
    game._interact()
    if not check(game.sea.port_rest,"save in the dry pump station"): return false
    if recruit:
        # This port fixture carries the two wicks verified by wick_ritual_test.
        game.wicks.collected |= 5
        if not check(game.wicks.weave(1) and game.wicks.cast(),"cast palm from dry pump station"): return false
        await _frames(70)
        if not check(game.wicks.wake_open,"palm stills water"): return false
        game.facing=1
        game._control_pressed("skill")
        await _frames(90)
        game._control_released("skill")
        game._interact()
        if not check(game.wicks.hull_memory and "vết khía" in game.dialogue_label.text,"Linh hooks mast and reads father's marks"): return false
        game._interact()
        if not await _walk_to(base+5380): return false
        await _frames(40)
    if not await _walk_to(base+5608): return false
    await _frames(45)
    if who=="An":
        game._interact()
        if not check(game.sea.ticket,"collect passenger ticket under the grating"): return false
        game._interact()
    if not await _leap(base+5660,521,false): return false
    if not await _leap(base+5730,456,false): return false
    if not await _walk_to(base+5783): return false
    if not await _defeat_sky_boss(3,game.character): return false
    if not check(game.sea.warden_down and game.has_boss_gift(8),"defeat the sluice keeper in both phases"): return false
    if not await _walk_to(base+6360): return false
    game._interact()
    if not check(game.sea.ledger and "Hải Đăng Cuối Triều" in game.dialogue_label.text,"recover father's ledger and key"): return false
    game._interact()
    var awarded: int = game.echoes.cores
    game._interact()
    if not check(game.echoes.cores == awarded,"ledger reward cannot be farmed"): return false
    game._interact()
    for i in range(6):
        if not check(game.atlas.visited(8,i),"discover port room "+str(i)): return false
    if not await _walk_to(base+6860): return false
    await _frames(45)
    game.arts.cast(3)
    await _frames(4)
    if not check(game.sea.mirror_lit and not is_instance_valid(game.sea.port.mirror_gate),"mirror releases bronze grille"): return false
    if not await _walk_to(base+7010): return false
    if not await _leap(base+7090,475,false): return false
    if not await _leap(base+7180,416,false): return false
    if not await _leap(base+7274,358,false): return false
    if not await _leap(base+7370,305,false): return false
    game.arts.cast(4)
    game._interact()
    if not check(game.sea.drum_lit and "đường kim" in game.dialogue_label.text,"find the second keeper's ribbon"): return false
    game._interact()
    if not await _walk_to(base+7700): return false
    await _frames(40)
    game._interact()
    if not check(game.sea.wick_rest,"rest before the final lens"): return false
    if not await _walk_to(base+7890): return false
    if not await _defeat_sky_boss(3,game.character): return false
    if not check(game.has_boss_gift(9),"receive final lens power"): return false
    if not await _walk_to(base+8540): return false
    if not await _leap(base+8620,399,false): return false
    if not await _walk_to(base+8750): return false
    game._interact()
    if not check(game.sea.dawn and ("đứa bé" in game.dialogue_label.text)==(who=="An"),"lower the beacon and see the rescued passenger"): return false
    game._interact()
    for room in range(6):
        if not check(game.atlas.visited(9,room),"walk through beacon room "+str(room)): return false
    game.atlas.open()
    game.atlas.select_region(-1)
    game.atlas.select_region(9)
    game.atlas._open_bestiary()
    game.loadout.close()
    game.trials.return_menu()
    game.queue_free()
    await process_frame
    game = load("res://scenes/main.tscn").instantiate()
    game.save_file = slot
    root.add_child(game)
    game.enter_journey(who)
    if not check(game.sea.in_port and game.sea.chain_cut and game.sea.rescued and game.character==("Linh" if recruit else who),"resume in port with rescue preserved"): return false
    if not check(game.sea.drum_lit and game.sea.ledger and game.sea.ticket==(who=="An") and game.hero.position == game.sky.point(game.sea.Port.WICK) and game.sea.dawn,"reload at wick with ending and documents"): return false
    if recruit:
        if not check(game.wicks.hull_memory and game.wicks.wake_open,"saved wreck after voyage"): return false
        game._respawn()
        if not check(game.character=="Linh" and game.sea.quiver and game.hero.position==game.sky.point(game.sea.Port.WICK),"Linh respawns at Trạm Bấc"): return false
    if who=="Kha":
        if not await _walk_to(base+8540): return false
        if not await _leap(base+8620,399,false): return false
        if not await _walk_to(base+8860): return false
        game._interact()
        if not check(game.story_mode and game.story_room==0 and game.sea.dawn,"return home on the last ferry"): return false
        if recruit and not check(game.character=="Linh" and game.swap_archer() and game.character=="Kha","homecoming preserves both crew members"): return false
        if not await _walk_to(290): return false
        game._interact()
        if not check("Bến đoàn tụ" in game.dialogue_label.text,"Tín and Linh begin a new watch"): return false
        game.queue_free()
        await process_frame
        DirAccess.remove_absolute(ProjectSettings.globalize_path(slot))
        return true
    if not await _walk_to(base+7650): return false
    if not await _leap(base+7630,385,false): return false
    if not await _leap(base+7575,340,false): return false
    if not await _leap(base+7480,305,false): return false
    if not await _walk_to(base+6780): return false
    if not await _leap(base+6735,489,false): return false
    if not await _leap(base+6650,456,false): return false
    if not await _walk_to(base+5580): return false
    await _frames(40)
    if not await _leap(base+5540,522,false): return false
    if not await _leap(base+5480,456,false): return false
    if not await _walk_to(base+4080): return false
    game._interact()
    if not check(not game.sea.in_port and game.sea.active,"return to the buoy"): return false
    game.queue_free()
    await process_frame
    DirAccess.remove_absolute(ProjectSettings.globalize_path(slot))
    return true
