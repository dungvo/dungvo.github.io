extends "res://scripts/trial_boss.gd"
## Painted marks stay in world coordinates while the keeper moves.
const COLORS := [Color("#d9b0ed"),Color("#99e4df"),Color("#e6d49a")]
var variant_index := 0
var waterline := 456.0
var marks: Array[Rect2] = []

func _choose_attack(game: Node2D,target: Vector2) -> void:
    super._choose_attack(game,target)
    marks.clear()
    if action_count % 2 == 0: return
    move_name = "buoy_call"
    combo_left = 0
    var x := tell_origin.x
    match variant_index:
        0:
            # Ink curtains close on either side of the locked target.
            for dx in [-62,62]: marks.append(Rect2(x+dx-14,waterline-155,28,155))
        1:
            marks.append(Rect2(x-105,waterline-29,210,29))
        2:
            # Cloth shadows converge on the old position, with a safe gap beyond each edge.
            marks.append(Rect2(x-27,waterline-115,54,115))
            if phase_two: marks.append(Rect2(x+charge_direction*93-16,waterline-85,32,85))
    attacks_seen[move_name] = true
    _set_state("tell",0.88 if not phase_two else 0.73)

func _begin_strike(game: Node2D) -> void:
    super._begin_strike(game)
    if move_name!="buoy_call": return
    for rect: Rect2 in marks:
        game.enemy_strike(rect,position)
        game.emit_impact(Vector2(rect.get_center().x,rect.end.y-10),COLORS[variant_index])

func _draw() -> void:
    super._draw()
    if state=="dead": return
    var tint: Color = COLORS[variant_index]
    var crest := Vector2(0,-SIZES[kind].y*0.5)
    match variant_index:
        0:
            for offset in [-12,0,12]:
                draw_dashed_line(crest+Vector2(offset,-15),crest+Vector2(offset*1.3,9),tint,1.5,4,true)
        1:
            draw_line(crest+Vector2(-17,-8),crest+Vector2(16,-8),tint,3,true)
            for offset in [-12,-4,4,12]: draw_line(crest+Vector2(offset,-8),crest+Vector2(offset,-15),tint,1.6,true)
        2:
            for side in [-1,1]:
                draw_colored_polygon(PackedVector2Array([crest,crest+Vector2(side*21,-19),crest+Vector2(side*16,4)]),Color(tint,0.85))
    if move_name!="buoy_call" or state not in ["tell","strike"]: return
    for area: Rect2 in marks:
        var local := Rect2(to_local(area.position),area.size/scale)
        draw_rect(local,Color(tint,0.12 if state=="tell" else 0.48))
        draw_rect(local,Color("#281c38"),false,4.0)
        draw_rect(local,tint,false,2.0)
        draw_dashed_line(local.position,local.end,tint,1.3,6,true)
