extends "res://scripts/enemy.gd"
const Book := preload("res://scripts/river_book.gd")
signal sample_found(id: int)
var species := 0
var attack_name := ""
var mark := Vector2.ZERO
var ink := Color.WHITE
var limits := Vector2.ZERO
var floor_y := 456.0

func _ready() -> void:
    kind = Book.FAUNA[species][1]
    super._ready()
    hp = 4+species%3
    ink = Color(Book.TINTS[species/3])
    sprite.self_modulate = ink
    clock = 0.55

func step(dt: float, game: Node2D) -> void:
    clock = maxf(0,clock-dt)
    if state=="dead":
        modulate.a = clock/0.36
        if clock<=0: queue_free()
        return
    var flying := kind in ["mage","bat","ink_moth"]
    var offset: Vector2 = game.hero.position-position
    flash = maxf(0,flash-dt)
    velocity.y = 0 if flying else velocity.y+1100*dt
    match state:
        "patrol":
            facing = 1 if offset.x>=0 else -1
            var move: String = Book.FAUNA[species][2+action_count%2]
            var distance := 255 if move in ["mưa","xòe","khe","bổ"] else 100
            velocity.x = facing*(78+species%3*19) if absf(offset.x)>distance-12 else 0
            if flying: velocity.y = clampf((floor_y-42+sin(game.visual_clock*2.3)*10-position.y)*4,-110,110)
            if absf(offset.x)<=distance and clock<=0:
                attack_name = move
                action_count += 1
                mark = game.hero.position
                goal_direction = offset.normalized()
                _set_state("tell",0.58+0.06*(species%3))
        "tell":
            velocity.x = -facing*94 if attack_name=="lùi" else 0
            if clock<=0:
                dealt_strike = false
                _set_state("strike",0.3)
                match attack_name:
                    "mưa": game.spawn_bolt(mark+Vector2(0,-118),Vector2(0,340),false,1)
                    "xòe","khe":
                        for a in ([-0.29,0,0.29] if attack_name=="xòe" else [-0.13,0.13]):
                            game.spawn_bolt(position,goal_direction.rotated(a)*290,false,1)
                    "sóng": game.enemy_strike(Rect2(position.x-103,floor_y-25,206,28),position)
        "strike":
            velocity.x = facing*320 if attack_name in ["lao","lùi"] else 0
            if attack_name=="bổ": velocity = goal_direction*380
            if attack_name in ["lao","lùi","kẹp","đâm","bổ"] and not dealt_strike:
                var reach := 83 if attack_name=="đâm" else 52
                dealt_strike = game.enemy_strike(Rect2(position+Vector2(-reach if facing<0 else 0,-22),Vector2(reach,48)),position)
            if clock<=0: _set_state("recover",0.68+0.09*(species%3))
        "recover":
            velocity.x = move_toward(velocity.x,0,1900*dt)
            if clock<=0: _set_state("patrol",0.15)
    move_and_slide()
    position.x = clampf(position.x,limits.x,limits.y)
    if flying: position.y = clampf(position.y,floor_y-130,floor_y-22)
    _pose(sin(game.visual_clock*5)*0.04)
    queue_redraw()

func take_hit(amount: int, game: Node2D, point := Vector2.INF) -> void:
    if state=="dead": return
    hp = maxi(0,hp-amount)
    flash = 0.12
    game.enemy_feedback(self,hp==0,point,SIZES[kind].x*0.5)
    game.show_damage(position,amount)
    if hp==0:
        _set_state("dead",0.36)
        collision_layer = 0
        get_node("Hurtbox").set_deferred("collision_layer",0)
        sample_found.emit(species)
    queue_redraw()

func _draw() -> void:
    if state=="dead": return
    var crest := Vector2(0,-SIZES[kind].y*0.5)
    for i in range(1+species%3):
        var start := crest+Vector2(i*5-4,3)
        draw_line(start,start+Vector2(-facing*(7+i),-9-i*2),ink,3,true)
    if state!="tell": return
    match attack_name:
        "xòe","khe":
            for a in ([-0.29,0,0.29] if attack_name=="xòe" else [-0.13,0.13]):
                draw_dashed_line(Vector2.ZERO,goal_direction.rotated(a)*174,ink,2,7)
        "mưa":
            var at := mark-position
            draw_dashed_line(at-Vector2(0,118),at,ink,2,6)
            draw_arc(at,12,0,TAU,18,ink,2,true)
        "bổ": draw_dashed_line(Vector2.ZERO,mark-position,ink,3,8)
        "sóng": draw_line(Vector2(-103,floor_y-position.y-3),Vector2(103,floor_y-position.y-3),ink,3,true)
        _:
            var reach := 83 if attack_name=="đâm" else (150 if attack_name in ["lùi","lao"] else 52)
            var tip := Vector2(facing*reach,4)
            draw_line(Vector2.ZERO,tip,ink,2,true)
            draw_polyline(PackedVector2Array([tip+Vector2(-facing*9,-5),tip,tip+Vector2(-facing*9,5)]),ink,2,true)
            if attack_name=="kẹp": draw_arc(tip,12,0,PI,14,ink,3,true)
