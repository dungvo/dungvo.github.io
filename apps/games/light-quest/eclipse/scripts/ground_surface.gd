extends Node2D
## The origin is the exact top of the corresponding collider. All stone is below it.
const Art := preload("res://scripts/eclipse_art.gd")
var width := 0.0
var depth := 0.0
var masonry := false
var collider: PhysicsBody2D
var stone: Texture2D

func _ready() -> void:
    stone = Art.ruin(2 if masonry else 0)

func _draw() -> void:
    var sections := maxi(1, ceili(width / (219.0 if masonry else 189.0)))
    var section := width / sections
    for i in range(sections):
        var x := section * i
        var inset := minf(10, section * 0.15)
        var stone_floor := PackedVector2Array([Vector2(x, 0), Vector2(x + section, 0),
            Vector2(x + section - inset, depth * 0.77), Vector2(x + section * 0.68, depth),
            Vector2(x + section * 0.32, depth * 0.9), Vector2(x + inset, depth * 0.71)])
        if not masonry:
            draw_polygon(stone_floor, PackedColorArray([Color("#3b4a55"), Color("#334453"),
                Color("#101c33"), Color("#10182b"), Color("#10182b"), Color("#19263d")]))
        # A shadowed cap fills gaps in the picture. The moss leaves may extend above it.
        draw_rect(Rect2(x, 0, section, minf(depth, 6)), Color("#3d4b3c"))
        var overhang := minf(depth * 0.14, 9.0)
        # Alternate mirrored silhouettes and muted tints to break obvious tiling.
        # Keep the same draw-call count and exact walkable lip.
        var tile_rect := Rect2(x, -overhang, section, depth + overhang)
        var tint := Color("#b0b9c9")
        if not masonry:
            var variant := posmod(i + floori(global_position.x / 189.0), 4)
            if variant == 1:
                tint = Color("#a4b6b8")
            elif variant == 2:
                tint = Color("#bac0ca")
            elif variant == 3:
                tint = Color("#a9b5c3")
            if variant % 2 == 1:
                # Godot mirrors a texture with a negative size without moving its origin.
                tile_rect.size.x = -section
        draw_texture_rect(stone, tile_rect, false, tint)
    # Moonlit rim: a soft, tapered band makes the safe platform edge readable.
    # Batched polygon, entirely below the collider top; no per-frame work.
    if not masonry and width > 0.0 and depth >= 12.0:
        var rim_depth := minf(8.0, depth * 0.24)
        draw_polygon(PackedVector2Array([Vector2(0, 0), Vector2(width, 0),
            Vector2(width, rim_depth), Vector2(0, rim_depth)]),
            PackedColorArray([Color("#b6d5b34d"), Color("#b6d5b34d"),
                Color("#b6d5b300"), Color("#b6d5b300")]))
    # Broken sediment seams add depth below the walkable lip, without changing collision.
    if not masonry and depth >= 18.0:
        var seams := PackedVector2Array()
        var highlights := PackedVector2Array()
        for i in range(17, int(width) - 16, 37):
            var x := float(i)
            var y := minf(depth * 0.48, 11.0 + float(i * 7 % 13))
            var end_x := minf(width, x + 12.0)
            var bottom := minf(depth * 0.82, y + 7.0)
            seams.append_array(PackedVector2Array([Vector2(x - 6.0, y), Vector2(x + 2.0, bottom), Vector2(x + 2.0, bottom), Vector2(end_x, y + 2.0)]))
            highlights.append(Vector2(x - 6.0, y - 1.0))
            highlights.append(Vector2(x + 2.0, bottom - 1.0))
        if not seams.is_empty(): draw_multiline(seams, Color("#142a3277"), 3.0, true)
        if not highlights.is_empty(): draw_multiline(highlights, Color("#81917a55"), 1.0, true)
    # Layered moss and irregular roots soften the repeated stone silhouettes.
    # Deterministic local geometry: no per-frame animation or collision changes.
    if not masonry:
        var moss := PackedVector2Array()
        var glints := PackedVector2Array()
        var roots := PackedVector2Array()
        for i in range(0, int(width), 13):
            var x := float(i)
            var h := float(3 + (i * 17 % 9))
            var end_x := minf(width, x + 12.0)
            moss.append(Vector2(x, 0.0))
            moss.append(Vector2(end_x, -h * 0.45))
            if i % 3 == 0:
                glints.append(Vector2(x, -1.0))
                glints.append(Vector2(end_x, -h * 0.45))
            if i % 4 == 0 and depth > 12.0:
                var root_end := minf(depth * 0.7, 22.0 + h)
                roots.append(Vector2(x, 3.0))
                roots.append(Vector2(minf(width, x + 5.0), root_end))
        if not roots.is_empty(): draw_multiline(roots, Color("#172c2b99"), 2.0, true)
        if not moss.is_empty(): draw_multiline(moss, Color("#526b49"), 3.0, true)
        if not glints.is_empty(): draw_multiline(glints, Color("#a6b77a99"), 1.0, true)
    else:
        draw_line(Vector2(0, 0.5), Vector2(width, 0.5), Color("#a7b99d53"), 1.0)
    # Small hanging root forks give deep natural ledges a distinct silhouette.
    # Keep them inside the stone body and batch both branches in one draw.
    if not masonry and depth >= 28.0:
        var forks := PackedVector2Array()
        for i in range(23, int(width) - 12, 53):
            var x := float(i)
            var y := minf(depth * 0.42, 16.0)
            var tip := minf(depth * 0.68, y + 11.0)
            forks.append_array(PackedVector2Array([Vector2(x, y), Vector2(x - 4.0, tip),
                Vector2(x, y), Vector2(x + 7.0, tip - 3.0)]))
        if not forks.is_empty():
            draw_multiline(forks, Color("#263c3299"), 1.5, true)
    # Break the straight stone edge with small, deterministic moss silhouettes.
    # Keep the walkable lip visible and avoid extra draw calls on tiny platforms.
    if not masonry and width >= 48.0 and depth >= 18.0:
        var leaves := PackedVector2Array()
        for i in range(19, int(width) - 9, 43):
            var x := float(i)
            var h := 3.0 + float(i % 5)
            leaves.append_array(PackedVector2Array([Vector2(x, 0), Vector2(x - 3, -h),
                Vector2(x, 0), Vector2(x + 4, -h * 0.7)]))
        if not leaves.is_empty():
            draw_multiline(leaves, Color("#8b9e69"), 1.5, true)
    var flecks := PackedVector2Array()
    for i in range(0, int(width), 11):
        var phase := (i * 13) % 7
        flecks.append(Vector2(i, 1))
        flecks.append(Vector2(minf(width, i + 4 + phase), 1))
    if not flecks.is_empty(): draw_multiline(flecks, Color("#b6bd9770"), 1.0)

func lip() -> Rect2:
    return Rect2(global_position, Vector2(width, 1))
