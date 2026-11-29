extends "res://tests/smoke.gd"
## Comparison fixture: starting positions are staged; J inputs, enemy AI and hits are live.
func _run() -> void:
    root.size = Vector2i(960, 540)
    for who in ["An", "Kha"]:
        for opponent in ["wolf", "bell"]:
            if not await _record(who, opponent): return
    print("ECLIPSE VILLAGE REPLAY PASS")
    quit()

func _record(who: String, opponent: String) -> bool:
    await _fixture(who)
    game.story_mode = true
    game.met_npc = true
    game.trials.update_hud()
    var foe: Node2D = game.enemies[0] if opponent == "wolf" else game.trials.boss
    if opponent == "bell": foe.position.x = 1510 # Flat part of the existing arena.
    game.hero.position = Vector2(foe.position.x - 74, 432)
    game.hero.velocity = Vector2.ZERO
    game.facing = 1
    game._snap_view()
    if opponent == "bell":
        foe.awake = true
        foe.dodge_cooldown = 2.0
    var output := OS.get_environment("ECLIPSE_REPLAY_DIR")
    if output.is_empty(): output = ProjectSettings.globalize_path("res://visual-qa/village")
    var folder := output.path_join(who + "-" + opponent)
    if not ensure(DirAccess.make_dir_recursive_absolute(folder) == OK, "capture directory"): return false
    var taps := [4, 20, 39] if who == "An" else [4, 31, 58]
    var original_hp: int = foe.hp
    var hit := false
    for frame in range(84):
        if frame in taps or frame - 1 in taps:
            var key := InputEventKey.new()
            key.keycode = KEY_J
            key.pressed = frame in taps
            root.push_input(key, true)
        await process_frame
        await RenderingServer.frame_post_draw
        if is_instance_valid(foe) and foe.hp < original_hp: hit = true
        if frame % 3 == 0:
            var shot := root.get_texture().get_image()
            if not ensure(shot.save_png(folder.path_join("%03d.png" % frame)) == OK, "frame saved"): return false
    return ensure(hit, who + " connected with " + opponent)
