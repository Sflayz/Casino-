class_name RoomView extends Node2D
var carpet := {}
var variant := {}
var cols := 16

func _ready() -> void:
	var r := RandomNumberGenerator.new()
	r.seed = 7
	for x in range(2, 14):
		if r.randf() < 0.78:
			carpet[Vector2i(x, 3)] = true
	for x in range(2, 14):
		if r.randf() < 0.22:
			carpet[Vector2i(x, 4)] = true
	for i in 5:
		carpet[Vector2i(r.randi_range(2, 13), r.randi_range(5, 9))] = true
	for y in 12:
		for x in 24:
			variant[Vector2i(x, y)] = r.randi() % 2
	z_index = -20

func _draw() -> void:
	for y in 12:
		for x in cols:
			var p := Vector2(x * 32, y * 32)
			var wall := y < 2 or y == 11 or x == 0 or x == cols - 1
			var tex: Texture2D
			if wall:
				tex = UI.tex("wall_a" if variant[Vector2i(x, y)] == 0 else "wall_b")
			elif carpet.has(Vector2i(x, y)):
				tex = UI.tex("floor_carpet")
			else:
				tex = UI.tex("floor_concrete_a" if variant[Vector2i(x, y)] == 0 else "floor_concrete_b")
			draw_texture(tex, p)
	draw_texture(UI.tex("door"), Vector2(7 * 32, 11 * 32))
	# ombres sous le mur du haut et aux angles
	for i in 6:
		draw_rect(Rect2(32, 64 + i * 2, (cols - 2) * 32, 2), Color(0, 0, 0, 0.28 - i * 0.045))
	draw_rect(Rect2(32, 64, 4, 9 * 32), Color(0, 0, 0, 0.2))
	draw_rect(Rect2((cols - 2) * 32 + 28, 64, 4, 9 * 32), Color(0, 0, 0, 0.2))
