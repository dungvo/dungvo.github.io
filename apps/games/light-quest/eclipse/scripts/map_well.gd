extends Node2D

var ledger: RefCounted

func _draw() -> void:
    if not ledger.well_open:
        draw_polyline(PackedVector2Array([Vector2(514,456), Vector2(542,451), Vector2(571,459),
            Vector2(584,453), Vector2(609,458), Vector2(649,453)]), Color("#88d8dc"), 2.3, true)
        return
    draw_rect(Rect2(500,456,162,148), Color("#0e2039"))
    draw_polyline(PackedVector2Array([Vector2(503,458), Vector2(510,570), Vector2(526,598),
        Vector2(647,598), Vector2(660,459)]), Color("#517580"), 4, true)
    draw_circle(Vector2(559,568), 29, Color("#c5d89834"), true, -1, true)
    draw_rect(Rect2(544,568,31,20), Color("#b99058"))
    draw_polyline(PackedVector2Array([Vector2(549,582), Vector2(556,574), Vector2(565,579),
        Vector2(570,572)]), Color("#efe3b1"), 1.8, true)
    var gate_color := Color("#9de2cf") if ledger.well_chart else Color("#657384")
    draw_arc(Vector2(635, 580), 15, PI, TAU, 20, gate_color, 3, true)
    draw_line(Vector2(620, 580), Vector2(620, 600), gate_color, 3, true)
    draw_line(Vector2(650, 580), Vector2(650, 600), gate_color, 3, true)
    if not ledger.well_chart:
        draw_line(Vector2(621, 582), Vector2(649, 594), gate_color, 3, true)
