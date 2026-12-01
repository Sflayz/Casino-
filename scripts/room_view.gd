class_name RoomView extends Node2D
var carpet := {}
var variant := {}
var cols := 16
var rows := 12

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
	for y in 18:
		for x in 24:
			variant[Vector2i(x, y)] = r.randi() % 2
	var r2 := RandomNumberGenerator.new()
	r2.seed = 11
	for y in 24:
		for x in 32:
			if not variant.has(Vector2i(x, y)):
				variant[Vector2i(x, y)] = r2.randi() % 2
	z_index = -20

func _draw() -> void:
	for y in rows:
		for x in cols:
			var p := Vector2(x * 32, y * 32)
			var wall := y < 2 or y == rows - 1 or x == 0 or x == cols - 1
			var tex: Texture2D
			if wall:
				tex = UI.tex("wall_a" if variant[Vector2i(x, y)] == 0 else "wall_b")
			elif carpet.has(Vector2i(x, y)):
				tex = UI.tex("floor_carpet")
			else:
				tex = UI.tex("floor_concrete_a" if variant[Vector2i(x, y)] == 0 else "floor_concrete_b")
			var mod := Color.WHITE
			if wall:
				mod = [Color.WHITE, Color(1.25, 0.55, 0.6), Color(1.0, 0.7, 0.45), Color(0.8, 0.6, 1.5)][GameManager.mur]
			else:
				var sl: int = GameManager.sol
				if sl == 1:
					tex = UI.tex("floor_carpet")
				elif sl == 2:
					mod = Color(1.35, 0.8, 0.5)
				elif sl == 3:
					mod = Color(0.45, 0.45, 0.55) if (x + y) % 2 == 0 else Color(1.4, 1.2, 0.7)
			draw_texture(tex, p, mod)
	draw_texture(UI.tex("door"), Vector2(Game.DOOR.x * 32, Game.DOOR.y * 32))
	# ombres sous le mur du haut et aux angles
	for i in 6:
		draw_rect(Rect2(32, 64 + i * 2, (cols - 2) * 32, 2), Color(0, 0, 0, 0.28 - i * 0.045))
	draw_rect(Rect2(32, 64, 4, 9 * 32), Color(0, 0, 0, 0.2))
	draw_rect(Rect2((cols - 2) * 32 + 28, 64, 4, 9 * 32), Color(0, 0, 0, 0.2))
