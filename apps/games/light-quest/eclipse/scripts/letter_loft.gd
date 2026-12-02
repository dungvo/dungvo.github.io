extends Node2D
## A shutter, a trail of paw prints and three letters suspended over the village.
var ledger: RefCounted

func _draw() -> void:
    var silver := Color("#c3dbea")
    for i in range(5):
        var p := Vector2(589+i*13, 310 - absf(sin(i*0.8))*5)
        draw_circle(p,2.4,silver,true,-1,true)
        for j in range(3):
            draw_circle(p+Vector2(j*2.1-2,-3.2-absf(sin(j*1.6))),1.1,silver,true,-1,true)
    draw_arc(Vector2(628,288),22,PI,TAU,28,Color("#768ba6"),3,true)
    if not ledger.loft_open:
        draw_line(Vector2(607,288),Vector2(607,310),silver,2,true)
        draw_line(Vector2(649,288),Vector2(649,310),silver,2,true)
        draw_line(Vector2(609,300),Vector2(646,289),Color("#7b5e50"),5,true)
        return
    var wood := Color("#726675")
    for x in [270,385]:
        draw_line(Vector2(x,8),Vector2(x,74),wood,5,true)
    draw_polyline(PackedVector2Array([Vector2(245,12),Vector2(327,-12),Vector2(410,12)]),wood,7,true)
    draw_polyline(PackedVector2Array([Vector2(247,8),Vector2(327,-17),Vector2(408,8)]),Color("#bc9f96"),3,true)
    var thread := Color("#ab9295")
    draw_polyline(PackedVector2Array([Vector2(270,18),Vector2(327,28),Vector2(385,18)]),thread,1.3,true)
    for i in range(3):
        var p := Vector2(286+i*39, 24+5*sin(i*1.45))
        draw_line(p-Vector2(0,5),p+Vector2(0,4),thread,1,true)
        var tint := Color("#8ce3e0") if ledger.second_ink and i == 1 else Color("#f2d59a")
        draw_rect(Rect2(p-Vector2(9,-3),Vector2(18,12)),tint)
        draw_polyline(PackedVector2Array([p+Vector2(-9,3),p+Vector2(0,10),p+Vector2(9,3)]),wood,1,true)
