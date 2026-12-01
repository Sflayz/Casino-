class_name Reels extends Node2D
# 3 rouleaux dessinés dans l'écran de la machine (8x8 par symbole).
var tex: Texture2D
var n := 6
var target := [0, 1, 2]
var shown := [0, 1, 2]
var spinning := false
var progress := 0.0      # 0..1 du tour en cours
var broken := false
var off := [0.0, 0.0, 0.0]
var blink := 0.0

func setup(model: String) -> void:
	tex = UI.tex(Models.DATA[model]["sheet"])
	n = Models.DATA[model]["n"]
	for i in 3:
		shown[i] = (i * 2) % n

func start_spin(combo: Array) -> void:
	target = combo
	spinning = true
	progress = 0.0

func set_progress(p: float) -> void:
	progress = p

func stop_now() -> void:
	spinning = false
	for i in 3:
		shown[i] = target[i]
		off[i] = 0.0

func _process(delta: float) -> void:
	blink += delta
	if spinning:
		for i in 3:
			var stop_at := 0.50 + 0.14 * i
			if progress < stop_at:
				off[i] += delta * 90.0 * (1.0 if UI_fast() else 1.0)
				if off[i] >= 8.0:
					off[i] -= 8.0
					shown[i] = (shown[i] + 1) % n
			else:
				shown[i] = target[i]
				off[i] = 0.0
	queue_redraw()

func UI_fast() -> bool:
	return true

func _draw() -> void:
	if broken:
		return
	for i in 3:
		var x := i * 8
		if spinning and progress < 0.50 + 0.14 * i:
			# fenêtre qui défile : bas du symbole courant + haut du suivant
			var o: float = off[i]
			var a: int = shown[i]
			var b: int = (shown[i] + 1) % n
			var oy := int(o)
			draw_texture_rect_region(tex, Rect2(x, 0, 8, 8 - oy), Rect2(a * 8, oy, 8, 8 - oy))
			if oy > 0:
				draw_texture_rect_region(tex, Rect2(x, 8 - oy, 8, oy), Rect2(b * 8, 0, 8, oy))
			draw_rect(Rect2(x, 0, 8, 8), Color(0, 0, 0, 0.18))
		else:
			draw_texture_rect_region(tex, Rect2(x, 0, 8, 8), Rect2(shown[i] * 8, 0, 8, 8))
