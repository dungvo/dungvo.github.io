extends Node2D
## The old sail loft and canopy press each grow out of an existing relic route.
const KINDS := ["bell_crab", "ink_moth"]
const TITLES := ["Xưởng Chuông Treo", "Giàn Phơi Mực"]
const LEVERS := [Vector2(1229,136), Vector2(1229,143)]
const FLOORS := [Rect2(953,-47,254,22), Rect2(975,-39,239,22)]
const STEPS := [
    [Rect2(1114,81,74,16), Rect2(1031,19,75,14)],
    [Rect2(1196,96,65,15), Rect2(1107,29,78,16)]
]
var routes: Node2D
var chapter: int
var lever: Vector2
var unlocked := false
var summoned := false

func setup(owner_routes: Node2D, index: int) -> void:
    routes = owner_routes
    chapter = index
    position.x = routes.base_x
    lever = LEVERS[index]
    if routes.game.echoes.walks[index]: _raise_steps()

func _raise_steps() -> void:
    unlocked = true
    for step: Rect2 in STEPS[chapter] + [FLOORS[chapter]]:
        routes._platform(step.position, step.size)
    var floor_rect: Rect2 = FLOORS[chapter]
    routes._detail(7 if chapter == 0 else 3, Vector2(floor_rect.end.x - 45, floor_rect.position.y), Vector2(87,104))
    queue_redraw()

func tick() -> String:
    var hero: Vector2 = routes.game.hero.position - position
    if routes.claimed[chapter] and not unlocked and hero.distance_to(lever) < 59:
        return ("E · Kéo dây treo chuông" if chapter == 0 else "E · Hạ giàn phơi")
    if unlocked and hero.x > 920 and hero.x < 1270 and hero.y < 40 and not summoned:
        var floor_rect: Rect2 = FLOORS[chapter]
        var foe := preload("res://scripts/bell_fauna.gd").new()
        foe.kind = KINDS[chapter]
        foe.perch = position + Vector2(1135, floor_rect.position.y - (16 if chapter == 0 else 40))
        foe.position = foe.perch
        routes.game.add_child(foe)
        routes.game.enemies.append(foe)
        summoned = true
    return ""

func interact(hero_at: Vector2) -> bool:
    if unlocked or not routes.claimed[chapter] or hero_at.distance_to(position + lever) >= 59: return false
    routes.game.echoes.walks[chapter] = true
    _raise_steps()
    routes.game.sound.play_cue("light")
    routes.game._say(TITLES[chapter] + (" · Dấu càng đồng in dọc dây kéo." if chapter == 0 else " · Mực trên giàn còn ướt."), 3)
    routes.game._persist()
    return true

func _draw() -> void:
    var brass := Color("#e7c489")
    draw_line(lever - Vector2(0,56), lever - Vector2(0,17), Color("#927960"), 2, true)
    draw_arc(lever - Vector2(0,12), 6, 0, TAU, 20, brass, 2.2, true)
    if not unlocked: return
    var floor_rect: Rect2 = FLOORS[chapter]
    for support in [floor_rect.position.x + 12, floor_rect.end.x - 14]:
        var foot := Vector2(support, floor_rect.position.y)
        draw_line(foot, foot - Vector2(0,82), Color("#443b49"), 5.5, true)
        draw_line(foot - Vector2(0,76), foot + Vector2(25,-66), Color("#ac9777"), 2, true)
    var left := Vector2(floor_rect.position.x + 12, floor_rect.position.y - 79)
    var right := Vector2(floor_rect.end.x - 14, left.y)
    var last := left
    for n in range(1,17):
        var t := n / 16.0
        var knot := left.lerp(right, t) + Vector2(0, 14*sin(t*PI))
        draw_line(last, knot, brass.darkened(0.4), 2.0, true)
        if n % 3 == 1:
            draw_line(knot, knot + Vector2(0,8), brass, 1.3, true)
            if chapter == 0:
                draw_colored_polygon(PackedVector2Array([knot+Vector2(-3,9),knot+Vector2(3,9),knot+Vector2(7,20),knot+Vector2(-7,20)]),brass)
                draw_circle(knot + Vector2(0,21), 2.2, Color("#fff0b7"))
            else:
                var hem := knot + Vector2(3,27 + n % 7)
                draw_colored_polygon(PackedVector2Array([knot+Vector2(-7,7),knot+Vector2(6,7),hem+Vector2(7,0),hem-Vector2(7,2)]),Color("#afaecc"))
                draw_line(knot + Vector2(0,11), hem - Vector2(1,3), Color("#4b486b"), 2.1, true)
        last = knot
