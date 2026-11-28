extends Control
## A brief painted chapter transition that never interrupts input.
const GOLD := Color("#ffe6ab")
const VERSES := ["Chuông làng im tiếng. Ghe của Tín còn ngoài khơi.",
    "Theo tiếng sói tới nơi dòng suối biến mất.", "Tìm ký ức bị chôn dưới nền đền.",
    "Đánh thức thiên chung để gió đổi chiều.", "Lần theo những rễ cây níu tầng mây.",
    "Đưa ánh trăng qua ngọn tháp cuối cùng.", "Mang lõi đèn tới hải đăng trước lúc triều lên."]
var name_text := ""
var verse := ""
var tween: Tween

func show_region(value: String, line := "") -> void:
    if tween and tween.is_valid(): tween.kill()
    name_text = value
    verse = line
    mouse_filter = Control.MOUSE_FILTER_IGNORE
    modulate.a = 0.0
    show()
    queue_redraw()
    tween = create_tween()
    tween.tween_property(self, "modulate:a", 1.0, 0.19)
    tween.tween_interval(2.1)
    tween.tween_property(self, "modulate:a", 0.0, 0.33)
    tween.tween_callback(hide)

func _draw() -> void:
    var at := Vector2(480, 215)
    var glyph := PackedVector2Array([at + Vector2(0, -77), at + Vector2(7, -70),
        at + Vector2(0, -63), at + Vector2(-7, -70)])
    draw_rect(Rect2(242, 147, 476, 105), Color("#050d22b0"))
    draw_polyline(PackedVector2Array([Vector2(278, 223), Vector2(682, 223)]), GOLD, 1.0, true)
    draw_string(ThemeDB.fallback_font, Vector2(246,245), verse, HORIZONTAL_ALIGNMENT_CENTER, 468, 16, Color("#d5e8f0"))
    draw_colored_polygon(glyph, GOLD)
    draw_string(ThemeDB.fallback_font, Vector2(243, 203), name_text, HORIZONTAL_ALIGNMENT_CENTER, 474, 34, GOLD)
