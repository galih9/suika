class_name Pointer
extends RefCounted

## The bouncing arrow that shows where to tap or drag, for MergeTutorial and GoalHelp.


## Draws it on `on`, from its _draw. One target: tap it. Two: drag from the first to the second.
static func paint(on: Control, targets: Array[Vector2], time: float) -> void:
	if targets.is_empty():
		return
	var at := targets[0]
	if targets.size() > 1:
		# Drag hint: glide from the first item to the second, then start over.
		var k := fmod(time, 1.6) / 1.6
		at = targets[0].lerp(targets[1], smoothstep(0.15, 0.75, k))
		on.draw_dashed_line(targets[0], targets[1], Color(1, 1, 1, 0.8), 4.0, 10.0)
	var pulse := 0.5 + 0.5 * sin(time * 6.0)
	on.draw_arc(at, 30.0 + 10.0 * pulse, 0.0, TAU, 40, Color(1.0, 0.86, 0.3, 0.9 - 0.5 * pulse), 6.0)
	# A chunky arrow bobbing above the spot (below it when the spot is near the top).
	var up := at.y < on.size.y * 0.2
	var dir := -1.0 if up else 1.0
	var tip := at - Vector2(0.0, dir * (40.0 + 10.0 * sin(time * 5.0)))
	var w := 26.0
	var head := PackedVector2Array([tip, tip + Vector2(-w, -dir * w), tip + Vector2(w, -dir * w)])
	var stem := PackedVector2Array([
		tip + Vector2(-w * 0.45, -dir * w), tip + Vector2(w * 0.45, -dir * w),
		tip + Vector2(w * 0.45, -dir * w * 2.4), tip + Vector2(-w * 0.45, -dir * w * 2.4),
	])
	var outline := UITheme.OUTLINE_DARK
	for poly in [head, stem]:
		var grown := Geometry2D.offset_polygon(poly, 4.0)
		if not grown.is_empty():
			on.draw_colored_polygon(grown[0], outline)
	on.draw_colored_polygon(stem, UITheme.GOLD)
	on.draw_colored_polygon(head, UITheme.GOLD)
