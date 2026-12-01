class_name OptionsUI extends Control
# Panneau d'options (menu principal et menu pause) : volumes, affichage, langue, aides.
signal closed
var rows_y := 0.0

func setup(top: float) -> void:
	size = Vector2(960, 540)
	var h := 300.0
	add_child(UI.panel(Rect2(280, top, 400, h), "ui_panel", 8))
	var tl := UI.label("Options", 2, UI.GOLD)
	tl.position = Vector2(300, top + 14)
	add_child(tl)
	_build(top)

func _build(top: float) -> void:
	for c in get_children().slice(2):
		c.queue_free()
	var s: Dictionary = GameManager.settings
	var y := top + 48.0
	for v in [["Volume général", "vol_master"], ["Musique", "vol_music"], ["Ambiance", "vol_amb"], ["Effets (SFX)", "vol_sfx"]]:
		_volume_row(v[0], v[1], y, top)
		y += 28.0
	y += 6.0
	_toggle_row("Affichage", "Plein écran" if s.get("plein_ecran", false) else "Fenêtré", y, top, func():
		s["plein_ecran"] = not s.get("plein_ecran", false)
		SaveManager.apply_display())
	y += 30.0
	_toggle_row("Langue", String(s.get("langue", "FR")), y, top, func():
		s["langue"] = "EN" if s.get("langue", "FR") == "FR" else "FR")
	y += 30.0
	_toggle_row("Ralentissement auto (x1)", "oui" if s.get("slow_on_minigame", true) else "non", y, top, func():
		s["slow_on_minigame"] = not s.get("slow_on_minigame", true))
	y += 30.0
	_toggle_row("Rappels tutoriel", "oui" if s.get("rappels", true) else "non", y, top, func():
		s["rappels"] = not s.get("rappels", true))
	var b := UI.small_button("Retour", "red", Vector2(100, 30))
	b.position = Vector2(560, top + 300 - 40)
	b.pressed.connect(func():
		SaveManager.save_settings()
		closed.emit())
	add_child(b)

func _volume_row(label: String, key: String, y: float, top: float) -> void:
	var l := UI.label(label, 1, UI.CREAM)
	l.position = Vector2(300, y + 4)
	add_child(l)
	var v: float = GameManager.settings.get(key, 0.7)
	var minus := UI.small_button("-", "gold", Vector2(26, 22))
	minus.position = Vector2(470, y)
	minus.pressed.connect(func(): _set_vol(key, v - 0.1, top))
	add_child(minus)
	for i in 10:
		var pip := ColorRect.new()
		pip.color = UI.GOLD_L if v >= (i + 0.5) / 10.0 else Color("3a2a3e")
		pip.position = Vector2(502 + i * 11, y + 5)
		pip.size = Vector2(8, 12)
		add_child(pip)
	var plus := UI.small_button("+", "gold", Vector2(26, 22))
	plus.position = Vector2(618, y)
	plus.pressed.connect(func(): _set_vol(key, v + 0.1, top))
	add_child(plus)

func _set_vol(key: String, v: float, top: float) -> void:
	GameManager.settings[key] = snappedf(clampf(v, 0.0, 1.0), 0.1)
	UI.apply_volumes()
	UI.sfx("coin", 1.0, -10.0)
	_build(top)

func _toggle_row(label: String, value: String, y: float, top: float, fn: Callable) -> void:
	var l := UI.label(label, 1, UI.CREAM)
	l.position = Vector2(300, y + 8)
	add_child(l)
	var b := UI.small_button(value, "gold", Vector2(120, 26))
	b.position = Vector2(500, y + 2)
	b.pressed.connect(func():
		fn.call()
		_build(top))
	add_child(b)
