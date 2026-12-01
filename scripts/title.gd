extends Control
signal start
var menu_root: Control
var overlay: Control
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
	sub.position = Vector2(0, 262)
	sub.size = Vector2(960, 40)
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(sub)
	var sub2 := UI.label("Chapitre 1 — 5 000 € et trois machines rouillées", 2, UI.DIM)
	sub2.position = Vector2(0, 306)
	sub2.size = Vector2(960, 30)
	sub2.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(sub2)
	_menu()
	var v := UI.label("prototype v0.2", 1, UI.DIM)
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

func _menu() -> void:
	if menu_root != null:
		menu_root.queue_free()
	menu_root = Control.new()
	add_child(menu_root)
	var items: Array = []
	if SaveManager.has_any():
		items.append(["Continuer", "red", _continue])
	items.append(["Nouvelle partie", "red" if items.is_empty() else "gold", _new_game_view])
	if SaveManager.has_any():
		items.append(["Charger", "gold", _load_view])
	items.append(["Options", "gold", _options_view])
	items.append(["Quitter", "gold", func(): get_tree().quit()])
	var y := 378.0 - (items.size() - 3) * 8.0
	for it in items:
		var b := UI.small_button(it[0], it[1], Vector2(240, 28))
		b.position = Vector2(360, y)
		b.pressed.connect(it[2])
		menu_root.add_child(b)
		y += 34.0

func _open_overlay(title: String, top: float, h: float) -> Control:
	if overlay != null:
		overlay.queue_free()
	overlay = Control.new()
	overlay.size = Vector2(960, 540)
	add_child(overlay)
	var shade := ColorRect.new()
	shade.color = Color(0, 0, 0, 0.6)
	shade.size = Vector2(960, 540)
	overlay.add_child(shade)
	overlay.add_child(UI.panel(Rect2(250, top, 460, h), "ui_panel", 8))
	var tl := UI.label(title, 2, UI.GOLD)
	tl.position = Vector2(272, top + 14)
	overlay.add_child(tl)
	return overlay

func _close_overlay() -> void:
	if overlay != null:
		overlay.queue_free()
		overlay = null
	_menu()

func _continue() -> void:
	var s := SaveManager.latest()
	if SaveManager.load_slot(s):
		start.emit()

func _new_game_view() -> void:
	var o := _open_overlay("Nouvelle partie", 90, 340)
	var diffs := [
		["detendu", "Détendu", "8 000 €. Files +50 %, pannes et frustration −25 %."],
		["standard", "Standard", "5 000 €. Paramètres de référence du jeu."],
		["magnat", "Magnat", "3 000 €. Salaires et loyers +20 %. Vance plus agressif."],
	]
	var y := 134.0
	for d in diffs:
		var b := UI.small_button(d[1], "red" if d[0] == "standard" else "gold", Vector2(110, 30))
		b.position = Vector2(272, y)
		var key: String = d[0]
		b.pressed.connect(func():
			GameManager.difficulty = key
			GameManager.resume = false
			start.emit())
		o.add_child(b)
		var l := UI.label(d[2], 1, UI.CREAM)
		l.position = Vector2(396, y + 9)
		o.add_child(l)
		y += 48.0
	var c := UI.small_button("Retour", "red", Vector2(100, 28))
	c.position = Vector2(588, 380)
	c.pressed.connect(_close_overlay)
	o.add_child(c)

func _load_view() -> void:
	var o := _open_overlay("Charger", 90, 340)
	var y := 134.0
	for s in SaveManager.slots():
		var m := SaveManager.meta(s)
		var nm: String = "Sauvegarde auto" if s == "auto" else "Emplacement %s" % s
		var l := UI.label(nm, 1, UI.GOLD_L)
		l.position = Vector2(272, y)
		o.add_child(l)
		var info := "vide"
		if not m.is_empty():
			info = "Jour %d  —  %d €  —  %.1f ★  —  %s" % [m["jour"], m["argent"], m["note"], String(m["diff"]).capitalize()]
		var il := UI.label(info, 1, UI.CREAM if not m.is_empty() else UI.DIM)
		il.position = Vector2(272, y + 16)
		o.add_child(il)
		if not m.is_empty():
			var b := UI.small_button("Charger", "gold", Vector2(90, 26))
			b.position = Vector2(604, y + 2)
			var slot: String = s
			b.pressed.connect(func():
				if SaveManager.load_slot(slot):
					start.emit())
			o.add_child(b)
		y += 54.0
	var c := UI.small_button("Retour", "red", Vector2(100, 28))
	c.position = Vector2(588, 380)
	c.pressed.connect(_close_overlay)
	o.add_child(c)

func _options_view() -> void:
	var o := _open_overlay("", 120, 300)
	o.get_child(2).queue_free()      # le panneau d'options a son propre titre
	var op := OptionsUI.new()
	op.setup(120)
	op.closed.connect(_close_overlay)
	o.add_child(op)
