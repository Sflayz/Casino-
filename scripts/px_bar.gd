class_name PxBar extends Control
var back: NinePatchRect
var fill: TextureRect
var w := 100
var h := 10

func _init(width: int = 100, fill_name: String = "ui_bar_gold", height: int = 10) -> void:
	w = width
	h = height
	custom_minimum_size = Vector2(w, h)
	size = Vector2(w, h)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	back = UI.nine("ui_bar_back", Rect2(0, 0, w, h), 3)
	add_child(back)
	fill = TextureRect.new()
	fill.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	fill.stretch_mode = TextureRect.STRETCH_SCALE
	fill.texture = UI.tex(fill_name)
	fill.position = Vector2(2, 2)
	fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(fill)
	set_value(1.0)

func set_fill(fill_name: String) -> void:
	fill.texture = UI.tex(fill_name)

func set_value(v: float) -> void:
	v = clampf(v, 0.0, 1.0)
	fill.size = Vector2(maxf(0.0, (w - 4) * v), h - 4)
	fill.visible = v > 0.001
