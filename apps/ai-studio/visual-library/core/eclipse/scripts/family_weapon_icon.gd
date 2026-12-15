extends Control
## Hand-painted silhouettes for the six family patterns at inventory-card scale.
const INK := Color("#282831")
const GOLD := Color("#ecc68b")
const EDGE := Color("#f9ebcf")
const COLORS := ["#98cddd","#89c8b4","#aebdeb","#dbab80","#b4d692","#eb9568"]
var owner_name := "An"
var pattern := 0

func _draw() -> void:
    var dye:=Color(COLORS[pattern])
    var length: float=[28,22,35,25,31,29][pattern]
    draw_set_transform(size/2, -0.22)
    match owner_name:
        "An":
            for j in (2 if pattern==1 else 1):
                var y:=float(j*11)-3
                var width: float=[5,7,4,9,3,10][pattern]
                var blade:=PackedVector2Array([Vector2(-13,y),Vector2(0,y-width),Vector2(length-5,y-width-2),Vector2(length+5,y-width*1.9),Vector2(length-4,y+1),Vector2(-10,y+3)])
                draw_colored_polygon(blade,dye)
                draw_polyline(blade,INK,1.5,true)
                draw_line(Vector2(-10,y+1),Vector2(length-4,y-2),EDGE,1.5,true)
                draw_line(Vector2(-14,y-7),Vector2(-10,y+9),GOLD,3,true)
                draw_line(Vector2(-27,y+3),Vector2(-13,y+1),Color("#b98258"),4,true)
        "Kha":
            draw_line(Vector2(-34,12),Vector2(16,-6),INK,6,true)
            draw_line(Vector2(-34,11),Vector2(16,-7),GOLD,3,true)
            var center:=Vector2(19,-7)
            draw_arc(center,8+pattern%3,-1.1,3.6,22,dye,2,true)
            for j in 1+pattern%3:
                var tip:=center+Vector2(j*6-2,-j*3)
                draw_colored_polygon(PackedVector2Array([tip+Vector2(-5,0),tip+Vector2(0,-8),tip+Vector2(6,0),tip+Vector2(0,7)]),dye)
                draw_circle(tip,2,EDGE)
        "Linh":
            var limb:=PackedVector2Array([Vector2(-length,-9),Vector2(-length+8,1),Vector2(-10,11),Vector2(0,8),Vector2(10,11),Vector2(length-8,1),Vector2(length,-9)])
            draw_polyline(limb,INK,6,true)
            draw_polyline(limb,dye,3,true)
            draw_line(limb[0],limb[6],EDGE,1,true)
            for j in (2 if pattern==1 else 1):
                var x:=float(j*6)
                draw_line(Vector2(x,15),Vector2(x,-14),GOLD,2,true)
                draw_colored_polygon(PackedVector2Array([Vector2(x,-18),Vector2(x-3,-11),Vector2(x+3,-11)]),EDGE)
            if pattern in [3,5]: draw_line(Vector2(0,16),Vector2(0,-7),Color("#b68457"),5,true)
