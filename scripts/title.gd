extends Control
signal start
var drops: Array = []
var letters: Array = []
var t := 0.0
var flick := {}

func _ready() -> void:
	size = Vector2(960, 540)
	for i in 120:
		drops.append(Vector3(randf() * 960, randf() * 540, randf_range(300, 520)))
	var seq := ["C", "A", "S", "I", "N", "O"]
	var dead := {"A": true, "I": true}
	var x := 960.0 / 2.0 - 6 * 46
	for i in seq.size():
		var s := Sprite2D.new()
		var ch: String = seq[i]
		s.texture = UI.tex("logo_%s%s" % [ch, "_off" if dead.has(ch) else ""])
		s.centered = false
		s.scale = Vector2(2, 2)
		s.position = Vector2(x + i * 92 - 24, 100)
		add_child(s)
		letters.append({"sprite": s, "ch": ch, "dead": dead.has(ch)})
	var sub := UI.label("LE TAUDIS", 3, UI.GOLD_L)
	sub.position = Vector2(0, 290)
	sub.size = Vector2(960, 40)
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(sub)
	var sub2 := UI.label("Chapitre 1 — 5 000 € et trois machines rouillées", 2, UI.DIM)
	sub2.position = Vector2(0, 340)
	sub2.size = Vector2(960, 30)
	sub2.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(sub2)
	var b1 := UI.button("Ouvrir le casino", "red", Vector2(240, 44))
	b1.position = Vector2(360, 400)
	b1.pressed.connect(func(): start.emit())
	add_child(b1)
	var b2 := UI.button("Quitter", "gold", Vector2(240, 44))
	b2.position = Vector2(360, 454)
	b2.pressed.connect(func(): get_tree().quit())
	add_child(b2)
	var v := UI.label("prototype v0.1", 1, UI.DIM)
	v.position = Vector2(10, 524)
	add_child(v)
	z_index = 0

func _process(delta: float) -> void:
	t += delta
	for e in letters:
		var s: Sprite2D = e["sprite"]
		if e["dead"]:
			var on := sin(t * 3.0 + e["ch"].unicode_at(0)) > 0.93 or fmod(t * 7.0, 11.0) < 0.12
			s.texture = UI.tex("logo_%s%s" % [e["ch"], "" if on else "_off"])
		else:
			s.modulate = Color.WHITE if randf() > 0.015 else Color(0.6, 0.6, 0.6)
	for i in drops.size():
		var d: Vector3 = drops[i]
		d.y += d.z * delta
		d.x -= 40 * delta
		if d.y > 540:
			d.y = -10
			d.x = randf() * 1000
		drops[i] = d
	queue_redraw()

func _draw() -> void:
	draw_rect(Rect2(0, 0, 960, 540), Color("100a18"))
	for i in 8:
		draw_rect(Rect2(0, 340 + i * 25, 960, 25), Color(0.1 + i * 0.01, 0.06, 0.12, 0.5))
	for x in range(0, 960, 32):
		draw_texture(UI.tex("street"), Vector2(x, 508))
	var rain := UI.tex("rain")
	for d in drops:
		draw_texture(rain, Vector2(d.x, d.y), Color(1, 1, 1, 0.5))
