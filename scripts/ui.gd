extends Node
# Thème maison : aucune ressource Godot par défaut n'est utilisée.
const GOLD := Color("deb040")
const GOLD_L := Color("ffe28c")
const CREAM := Color("f0e2be")
const INK := Color("160e1a")
const WINE := Color("681630")
const GREEN := Color("6ee68c")
const RED := Color("ff6b6b")
const CYAN := Color("50d2f0")
const PINK := Color("f05aaa")
const DIM := Color("a8947c")

var _tex := {}
var _snd := {}
var fonts: Array = []
var theme: Theme
var _players: Array = []
var _pi := 0

func _ready() -> void:
	for s in [1, 2, 3]:
		fonts.append(load("res://assets/font_x%d.fnt" % s))
	_build_theme()
	get_tree().root.theme = theme
	for i in 8:
		var p := AudioStreamPlayer.new()
		add_child(p)
		_players.append(p)
	var img: Image = tex("ui_cursor").get_image()
	img.resize(32, 32, Image.INTERPOLATE_NEAREST)
	Input.set_custom_mouse_cursor(ImageTexture.create_from_image(img), Input.CURSOR_ARROW, Vector2(2, 2))

func tex(n: String) -> Texture2D:
	if not _tex.has(n):
		_tex[n] = load("res://assets/%s.png" % n)
	return _tex[n]

func sfx(n: String, pitch: float = 1.0, vol: float = -6.0) -> void:
	if not _snd.has(n):
		_snd[n] = load("res://assets/sfx/%s.wav" % n)
	var p: AudioStreamPlayer = _players[_pi]
	_pi = (_pi + 1) % _players.size()
	p.stream = _snd[n]
	p.pitch_scale = pitch
	p.volume_db = vol
	p.play()

func _sbt(name: String, m: int, top_pad: int = 4, bot_pad: int = 4) -> StyleBoxTexture:
	var s := StyleBoxTexture.new()
	s.texture = tex(name)
	s.set_texture_margin_all(m)
	s.content_margin_left = 12
	s.content_margin_right = 12
	s.content_margin_top = top_pad
	s.content_margin_bottom = bot_pad
	return s

func _build_theme() -> void:
	theme = Theme.new()
	theme.default_font = fonts[1]
	theme.default_font_size = 22
	theme.set_color("font_color", "Label", CREAM)
	theme.set_color("font_shadow_color", "Label", Color(0, 0, 0, 0.6))
	theme.set_constant("shadow_offset_x", "Label", 2)
	theme.set_constant("shadow_offset_y", "Label", 2)
	theme.set_type_variation("RedButton", "Button")
	for v in [["Button", "gold"], ["RedButton", "red"]]:
		var t: String = v[0]
		var k: String = v[1]
		theme.set_stylebox("normal", t, _sbt("ui_btn_%s_n" % k, 7, 5, 5))
		theme.set_stylebox("hover", t, _sbt("ui_btn_%s_h" % k, 7, 5, 5))
		theme.set_stylebox("pressed", t, _sbt("ui_btn_%s_p" % k, 7, 7, 3))
		theme.set_stylebox("disabled", t, _sbt("ui_btn_%s_d" % k, 7, 5, 5))
		theme.set_stylebox("focus", t, StyleBoxEmpty.new())
		theme.set_font("font", t, fonts[1])
		theme.set_font_size("font_size", t, 22)
		var c := INK if k == "gold" else CREAM
		theme.set_color("font_color", t, c)
		theme.set_color("font_hover_color", t, c)
		theme.set_color("font_pressed_color", t, c)
		theme.set_color("font_disabled_color", t, Color("5a4a50"))
		theme.set_color("font_hover_pressed_color", t, c)
		theme.set_color("icon_normal_color", t, Color.WHITE)

func label(text: String, size: int = 2, color: Color = CREAM) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_override("font", fonts[size - 1])
	l.add_theme_font_size_override("font_size", 11 * size)
	l.add_theme_color_override("font_color", color)
	l.add_theme_constant_override("shadow_offset_x", size)
	l.add_theme_constant_override("shadow_offset_y", size)
	l.add_theme_constant_override("line_spacing", 0)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l

func nine(name: String, r: Rect2, margin: int) -> NinePatchRect:
	var n := NinePatchRect.new()
	n.texture = tex(name)
	n.patch_margin_left = margin
	n.patch_margin_right = margin
	n.patch_margin_top = margin
	n.patch_margin_bottom = margin
	n.position = r.position
	n.size = r.size
	n.axis_stretch_horizontal = NinePatchRect.AXIS_STRETCH_MODE_TILE
	n.axis_stretch_vertical = NinePatchRect.AXIS_STRETCH_MODE_TILE
	n.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return n

func panel(r: Rect2, kind: String = "ui_panel", margin: int = 8) -> NinePatchRect:
	return nine(kind, r, margin)

func small_button(text: String, kind: String = "gold", size: Vector2 = Vector2(0, 24)) -> Button:
	var b := button(text, kind, size)
	b.add_theme_font_override("font", fonts[0])
	b.add_theme_font_size_override("font_size", 11)
	return b

func button(text: String, kind: String = "gold", size: Vector2 = Vector2(0, 36)) -> Button:
	var b := Button.new()
	b.text = text
	if kind == "red":
		b.theme_type_variation = "RedButton"
	b.theme = theme
	b.custom_minimum_size = size
	b.focus_mode = Control.FOCUS_NONE
	b.mouse_entered.connect(func(): if not b.disabled: sfx("hover", 1.0, -14.0))
	b.pressed.connect(func(): sfx("click"))
	return b

func icon_tex(i: int) -> AtlasTexture:
	var a := AtlasTexture.new()
	a.atlas = tex("ui_icons")
	a.region = Rect2(i * 16, 0, 16, 16)
	return a

func small_icon(i: int) -> AtlasTexture:
	var a := AtlasTexture.new()
	a.atlas = tex("icons")
	a.region = Rect2(i * 16, 0, 16, 16)
	return a
