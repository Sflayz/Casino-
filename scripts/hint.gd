class_name Hint extends Node2D
# Flèche dorée qui rebondit au-dessus de la prochaine cible du tutoriel.
var t := 0.0
func _process(d: float) -> void:
	t += d
	queue_redraw()
func _draw() -> void:
	var o := sin(t * 6.0) * 3.0
	var pts := PackedVector2Array([Vector2(-6, -12 + o), Vector2(6, -12 + o), Vector2(0, -2 + o)])
	draw_colored_polygon(pts, Color("ffd45a"))
	draw_rect(Rect2(-2, -20 + o, 4, 9), Color("ffd45a"))
	draw_polyline(PackedVector2Array([Vector2(-6, -12 + o), Vector2(0, -2 + o), Vector2(6, -12 + o), Vector2(2, -12 + o), Vector2(2, -20 + o), Vector2(-2, -20 + o), Vector2(-2, -12 + o), Vector2(-6, -12 + o)]), Color("3a1a20"), 1.0)
