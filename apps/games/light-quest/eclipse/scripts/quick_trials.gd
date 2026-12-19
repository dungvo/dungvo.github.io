extends RefCounted

const CHAPTER := {"guardian":0,"wolf":1,"weaver":2,"wicks":0,"bells":0,"channel":2}

static func enter(game: Node2D, target: String, who: String, thread := false) -> bool:
    if target not in CHAPTER or game.started or not game.practice_snapshot.is_empty(): return false
    game.practice_snapshot = game._progress_data().duplicate(true)
    var chapter: int = CHAPTER[target]
    game.story_mode = true
    game.time_mode = false
    game.trials.wins[chapter] = false
    game.trials.saved[chapter] = false
    game.trials.collected[chapter] = [true,true]
    game.met_npc = true
    game.wicks.restore({"wicks":7,"learned":7,"equipped":0})
    game.echoes.survey.clear()
    if thread: game.echoes.survey.assign(["staff","rubbing","channel","steam","thread"])
    if target == "channel":
        game.echoes.well_open = true
        game.echoes.well_chart = true
        game.echoes.survey.assign(["staff","rubbing"])
    game.demo_room_select.select(chapter)
    game._start("Kha" if who == "Kha" else "An")
    game.curtain.hide()
    var start := Vector2(chapter*1920+1470,432)
    match target:
        "bells":
            game.trials.routes.mud_bells._travel(true,game.trials.routes.mud_bells.LADDER)
        "channel":
            game.trials.routes.survey._cross(Vector2(922,770))
            game.facing = -1
        "wicks":
            game.hero.position = Vector2(420,432)
            game._say("G · Tung dị hỏa     C · Mở hành trang bện bấc",4)
        _:
            game.hero.position = start
            if target == "weaver": game.trials.boss.action_count = 2
            game._say("Quan sát dấu trên mặt đất · J đánh, K lướt, L dùng kỹ năng",3)
    if target not in ["bells","channel"]: game.checkpoint = game.hero.position
    game.hero.velocity = Vector2.ZERO
    game._snap_view()
    return true
