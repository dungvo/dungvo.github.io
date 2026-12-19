extends Node2D
## Painted effects all use world-space anchors and one shared WebGL texture.
const SHEET := preload("res://assets/eclipse/combat-ink.webp")
enum { SWEEP, CONTACT, ASH, WIND, CAST }
const LIFETIMES := [0.32, 0.22, 0.62, 0.38, 0.15]
# Atlas presets: aspect, width start/peak/end, expansion time, height end,
# drift in world pixels. CAST uses its separate staff ribbon.
const PRESETS := [
    [0.64, 0.88, 1.16, 1.16, 0.42, 0.72, Vector2.ZERO],
    [0.90, 0.72, 1.12, 0.9856, 0.28, 1.0, Vector2.ZERO],
    [1.0, 1.0, 1.0, 1.0, 0.5, 1.0, Vector2(18, -30)],
    [0.48, 0.85, 1.25, 1.25, 0.75, 1.0, Vector2.ZERO],
]

static func sample_preset(row: int, progress: float) -> Vector2:
    if row < SWEEP or row >= PRESETS.size(): return Vector2.ONE
    var p: Array = PRESETS[row]
    var t := clampf(progress, 0.0, 1.0)
    var grow := smoothstep(0.0, p[4], t)
    var settle := smoothstep(p[4], 1.0, t)
    return Vector2(lerpf(lerpf(p[1], p[2], grow), p[3], settle), p[0] * lerpf(1.0, p[5], settle))

var events: Array[Dictionary] = []
var small_screen := false

# Reserve the newest combat feedback when the mobile budget is full.
func _evict_event() -> void:
    for i in range(events.size()):
        if events[i].row == ASH or events[i].row == WIND:
            events.remove_at(i)
            return
    events.pop_front()

func play(row: int, at: Vector2, direction: int, width: float, tilt := 0.0) -> void:
    if row < SWEEP or row > CAST or width <= 0.0: return
    var budget := 9 if small_screen else 16
    # Ambient effects must not displace essential feedback when all slots are critical.
    if events.size() >= budget and (row == ASH or row == WIND):
        var has_ambient := false
        for event in events:
            if event.row == ASH or event.row == WIND:
                has_ambient = true
                break
        if not has_ambient: return
    while events.size() >= budget:
        _evict_event()
    events.append({"row":row, "at":at, "direction":direction, "width":width, "tilt":tilt, "age":0.0})
    queue_redraw()

func tick(delta: float) -> void:
    if events.is_empty() or delta <= 0.0: return
    for i in range(events.size() - 1, -1, -1):
        events[i].age += delta
        if events[i].age >= LIFETIMES[events[i].row]: events.remove_at(i)
    queue_redraw()

func reset() -> void:
    events.clear()
    queue_redraw()

func _draw() -> void:
    var cell := SHEET.get_size() / 4
    for event in events:
        var row: int = event.row
        var time: float = event.age / LIFETIMES[row]
        var frame := minf(3.0, time * 4.0)
        var index := floori(frame)
        var at: Vector2 = event.at
        if row == CAST:
            # Kha tips the staff forward. A short ribbon joins its tip to the bolt lane.
            draw_set_transform(at, 0, Vector2(event.direction, 1))
            var start := Vector2(34, -37)
            var tip := Vector2(32 + 27 * time, 0)
            var ribbon := PackedVector2Array([start, Vector2(38,-28), Vector2(36,-17), Vector2(32,-8), tip])
            draw_polyline(ribbon, Color(0.30, 0.89, 0.89, 0.45 * (1-time)), 4.2, true)
            draw_polyline(ribbon, Color(0.86, 1.0, 0.95, 1-time), 1.4, true)
            draw_arc(start, 3 + 7 * time, 0, TAU, 16, Color(0.75, 1, 0.93, 1-time), 1.6, true)
            continue
        var preset: Array = PRESETS[row]
        var drift: Vector2 = preset[6]
        at += Vector2(drift.x * event.direction, drift.y) * (1.0 - pow(1.0 - time, 2.0))
        var shape := sample_preset(row, time)
        var width: float = event.width * shape.x
        # Preserve the original sweep's independent vertical animation.
        var height: float = event.width * shape.y if row == SWEEP else width * shape.y
        var rect := Rect2(-width * 0.5, -height * 0.5, width, height)
        draw_set_transform(at, event.tilt * event.direction, Vector2(event.direction, 1))
        var fade := 1.0 - smoothstep(0.70, 1.0, time)
        # The last atlas frame has no successor; preserve its opacity until fade-out.
        var blend := smoothstep(0.35, 1.0, frame - index) if index < 3 else 0.0
        # Source-over blending dims overlapping painted frames at mid-transition.
        # Keep the outgoing frame underneath until the incoming frame covers it.
        var outgoing_alpha := fade * (1.0 - blend) / maxf(0.001, 1.0 - fade * blend)
        # Avoid a redundant draw when the outgoing frame is fully transparent.
        if outgoing_alpha > 0.001:
            draw_texture_rect_region(SHEET, rect, Rect2(Vector2(index,row)*cell,cell), Color(Color.WHITE, outgoing_alpha))
        if blend > 0 and index < 3:
            draw_texture_rect_region(SHEET, rect, Rect2(Vector2(index+1,row)*cell,cell), Color(Color.WHITE, fade*blend))
    draw_set_transform(Vector2.ZERO, 0, Vector2.ONE)
