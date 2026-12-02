extends Node2D
## Persistent landmarks drawn against the existing forest environment.
const TIMBER := Color("#66535a")
const GOLD := Color("#ffdda0")
var routes: Node2D
var ledger: RefCounted

func _draw() -> void:
    var lamp: Vector2 = routes.WATCH_LAMP
    var log_point: Vector2 = routes.WATCH_LOG
    var flame := GOLD if ledger.watch_open else Color("#ae8fb3")
    draw_line(lamp + Vector2(0, 48), lamp, TIMBER, 8, true)
    draw_arc(lamp + Vector2.UP * 6, 12, PI, TAU, 24, flame, 2, true)
    draw_rect(Rect2(lamp - Vector2(8, 8), Vector2(16, 19)), Color("#271d32"))
    draw_circle(lamp, 4, flame, true, -1.0, true)
    for rung in [Vector2(519,329), Vector2(593,238)]:
        draw_arc(rung, 9, 0, TAU, 20, Color(flame, 0.73), 1.5, true)
    if ledger.watch_open:
        draw_circle(lamp, 23, Color(GOLD, 0.19), true, -1.0, true)
        draw_circle(log_point + Vector2(-37,-19), 29, Color(GOLD, 0.21), true, -1.0, true)
    var roof := PackedVector2Array([Vector2(564,126), Vector2(617,92), Vector2(689,126)])
    draw_polyline(roof, TIMBER, 10, true)
    draw_polyline(roof, Color("#8a7873"), 3, true)
    draw_line(Vector2(579,126), Vector2(579,165), TIMBER, 6, true)
    draw_line(Vector2(676,126), Vector2(676,165), TIMBER, 6, true)
    draw_rect(Rect2(log_point - Vector2(11,3), Vector2(22,9)), Color("#bc9b73"))
    draw_line(log_point - Vector2(0,3), log_point + Vector2(0,5), TIMBER, 1, true)
