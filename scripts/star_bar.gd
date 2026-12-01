class_name StarBar extends HBoxContainer
var rects: Array = []

func _init() -> void:
	add_theme_constant_override("separation", 1)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	for i in 5:
		var r := TextureRect.new()
		r.texture = UI.tex("ui_star_empty")
		r.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(r)
		rects.append(r)

func set_value(v: float) -> void:
	for i in 5:
		var n := "empty"
		if v >= i + 1 - 0.25:
			n = "full"
		elif v >= i + 0.5 - 0.25:
			n = "half"
		rects[i].texture = UI.tex("ui_star_" + n)
