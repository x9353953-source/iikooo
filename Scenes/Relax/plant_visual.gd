extends Control

@export var plant_kind := "grass"
@export var level := 1:
	set(value):
		level = value
		queue_redraw()

func _draw() -> void:
	if plant_kind == "vine":
		_draw_vine()
	else:
		_draw_grass()

func _draw_grass() -> void:
	var base := Vector2(size.x * 0.5, size.y * 0.92)
	var leaf_color := Color(0.12, 0.62, 0.28)
	var glow_color := Color(0.40, 1.00, 0.62, 0.22)
	if level >= 2:
		leaf_color = Color(0.18, 0.86, 0.42)
		draw_circle(Vector2(size.x * 0.5, size.y * 0.55), size.x * 0.48, glow_color)

	for i in range(7):
		var t := float(i) / 6.0
		var x := lerpf(size.x * 0.18, size.x * 0.82, t)
		var height := size.y * lerpf(0.38, 0.78, 1.0 - abs(t - 0.5))
		var tip := Vector2(x, size.y * 0.92 - height)
		var side := -1.0 if i % 2 == 0 else 1.0
		var control := Vector2(x + side * size.x * 0.12, size.y * 0.58)
		draw_line(base, control, Color(0.07, 0.38, 0.18), 8.0, true)
		draw_line(control, tip, leaf_color, 10.0, true)
		draw_circle(tip, 7.0, Color(0.65, 1.0, 0.76) if level >= 2 else leaf_color)

	draw_circle(base, 16.0, Color(0.10, 0.36, 0.16))

func _draw_vine() -> void:
	var stem_color := Color(0.10, 0.50, 0.22)
	var leaf_color := Color(0.18, 0.72, 0.32)
	var points: Array[Vector2] = []
	for i in range(9):
		var t := float(i) / 8.0
		points.append(Vector2(size.x * t, size.y * (0.65 + sin(t * TAU * 1.4) * 0.18)))

	for i in range(points.size() - 1):
		draw_line(points[i], points[i + 1], stem_color, 12.0, true)

	for i in range(1, points.size() - 1):
		var p := points[i]
		var dir := -1.0 if i % 2 == 0 else 1.0
		var leaf_tip := p + Vector2(28.0, -44.0 * dir)
		draw_line(p, leaf_tip, leaf_color, 8.0, true)
		draw_circle(leaf_tip, 14.0, leaf_color)
		if level >= 2:
			draw_circle(leaf_tip, 6.0, Color(0.90, 1.0, 0.45))
