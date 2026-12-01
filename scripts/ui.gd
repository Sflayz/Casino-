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
	for i in 10:
		var p := AudioStreamPlayer.new()
		add_child(p)
		_players.append(p)
	_setup_audio()
	var img: Image = tex("ui_cursor").get_image()
	img.resize(32, 32, Image.INTERPOLATE_NEAREST)
	Input.set_custom_mouse_cursor(ImageTexture.create_from_image(img), Input.CURSOR_ARROW, Vector2(2, 2))

func tex(n: String) -> Texture2D:
	if not _tex.has(n):
		_tex[n] = load("res://assets/%s.png" % n)
	return _tex[n]

# ------------------------------------------------------------------ audio
# Bus : Master > Music / Ambience / SFX. Anti-cacophonie : polyphonie 3 par son (8 voix en tout),
# délai de 120 ms entre deux mêmes sons, atténuation avec la distance à l'avatar, mixage allégé à x2 / x4.
const COOLDOWN_MS := 120
const POLY := 3
const CRITICAL := ["click", "error", "newday", "jackpot", "buy", "door", "repair", "hover"]
var listener := Vector2.INF       # position de l'avatar (pixels, repère salle)
var mix_speed := 1                # vitesse du jeu (0 pause, 1, 2, 4)
var _last_ms := {}
var _voice := {}                  # nom -> nombre de voix actives
var _music: AudioStreamPlayer
var _amb: AudioStreamPlayer
var _music_name := ""

func _setup_audio() -> void:
	for b in ["Music", "Ambience", "SFX"]:
		if AudioServer.get_bus_index(b) == -1:
			AudioServer.add_bus()
			var i := AudioServer.get_bus_count() - 1
			AudioServer.set_bus_name(i, b)
			AudioServer.set_bus_send(i, "Master")
	_music = AudioStreamPlayer.new()
	_music.bus = "Music"
	add_child(_music)
	_amb = AudioStreamPlayer.new()
	_amb.bus = "Ambience"
	add_child(_amb)
	apply_volumes()

func apply_volumes() -> void:
	var s: Dictionary = GameManager.settings
	_set_bus("Master", s.get("vol_master", 0.8))
	_set_bus("Music", s.get("vol_music", 0.7))
	_set_bus("Ambience", s.get("vol_amb", 0.6))
	_set_bus("SFX", s.get("vol_sfx", 0.9))

func _set_bus(n: String, v: float) -> void:
	var i := AudioServer.get_bus_index(n)
	if i == -1:
		return
	AudioServer.set_bus_volume_db(i, linear_to_db(maxf(v, 0.0001)))
	AudioServer.set_bus_mute(i, v <= 0.001)

func _loop_stream(path: String, loop_from := 0.0) -> AudioStream:
	var st = load(path)
	if st is AudioStreamWAV:
		st = st.duplicate()
		st.loop_mode = AudioStreamWAV.LOOP_FORWARD
		st.loop_begin = int(loop_from * st.mix_rate)
		st.loop_end = st.data.size() / 2
	return st

func play_music(name: String) -> void:
	if name == _music_name:
		return
	_music_name = name
	if name == "":
		_music.stop()
		_amb.stop()
		return
	# Taudis : 8 s de crépitements presque silencieux, puis le lo-fi qui prend le relais (la boucle ne repasse pas par l'intro)
	_music.stream = _loop_stream("res://assets/music/%s.wav" % name, 8.0)
	_music.volume_db = -4.0
	_music.play()
	_amb.stream = _loop_stream("res://assets/music/ambiance.wav")
	_amb.volume_db = -10.0
	_amb.play()

func sfx(n: String, pitch: float = 1.0, vol: float = -6.0, pos: Vector2 = Vector2.INF) -> bool:
	var now := Time.get_ticks_msec()
	var crit := n in CRITICAL
	var cd := COOLDOWN_MS * (2 if mix_speed >= 4 else 1)
	if not crit and now - int(_last_ms.get(n, -1000)) < cd:
		return false
	if not crit and int(_voice.get(n, 0)) >= POLY:
		return false
	if not crit and mix_speed >= 2:
		vol -= 3.0 if mix_speed == 2 else 6.0
	if pos != Vector2.INF and listener != Vector2.INF:
		var d := pos.distance_to(listener)
		if d > 700.0:
			return false
		vol -= clampf(d / 700.0, 0.0, 1.0) * 8.0
	if not _snd.has(n):
		_snd[n] = load("res://assets/sfx/%s.wav" % n)
	_last_ms[n] = now
	var p: AudioStreamPlayer = _players[_pi]
	_pi = (_pi + 1) % _players.size()
	if p.playing:
		var old := p.stream
		if old != null:
			for k in _snd:
				if _snd[k] == old:
					_voice[k] = maxi(0, int(_voice.get(k, 0)) - 1)
	p.bus = "SFX"
	p.stream = _snd[n]
	p.pitch_scale = pitch
	p.volume_db = vol
	p.play()
	_voice[n] = int(_voice.get(n, 0)) + 1
	var nm := n
	var dur: float = _snd[n].get_length() / maxf(0.1, pitch)
	get_tree().create_timer(dur).timeout.connect(func(): _voice[nm] = maxi(0, int(_voice.get(nm, 0)) - 1))
	return true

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
	for sb in ["VScrollBar", "HScrollBar"]:
		theme.set_stylebox("scroll", sb, _flat(Color("1c1222"), Color("4a3a44"), 1, 3, 3))
		theme.set_stylebox("grabber", sb, _flat(Color("a8802c"), Color(0, 0, 0, 0), 0, 3, 3))
		theme.set_stylebox("grabber_highlight", sb, _flat(GOLD, Color(0, 0, 0, 0), 0, 3, 3))
		theme.set_stylebox("grabber_pressed", sb, _flat(GOLD_L, Color(0, 0, 0, 0), 0, 3, 3))
	theme.set_stylebox("panel", "TooltipPanel", _flat(Color("160e1a"), GOLD, 1, 6, 4))
	theme.set_font("font", "TooltipLabel", fonts[0])
	theme.set_font_size("font_size", "TooltipLabel", 11)
	theme.set_color("font_color", "TooltipLabel", CREAM)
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
		theme.set_color("icon_disabled_color", t, Color(1, 1, 1, 0.35))

func _flat(bg: Color, border: Color = Color(0, 0, 0, 0), bw: int = 0, mx: int = 3, my: int = 3) -> StyleBoxFlat:
	var f := StyleBoxFlat.new()
	f.bg_color = bg
	f.border_color = border
	f.set_border_width_all(bw)
	f.content_margin_left = mx
	f.content_margin_right = mx
	f.content_margin_top = my
	f.content_margin_bottom = my
	return f

# Panneau-conteneur texturé (modales) : marges de contenu confortables, motif en tuiles.
func panel_box(kind: String = "ui_panel", pad: int = 16) -> StyleBoxTexture:
	var s := _sbt(kind, 8, pad, pad)
	s.content_margin_left = pad + 2
	s.content_margin_right = pad + 2
	s.axis_stretch_horizontal = StyleBoxTexture.AXIS_STRETCH_MODE_TILE
	s.axis_stretch_vertical = StyleBoxTexture.AXIS_STRETCH_MODE_TILE
	return s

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

func dock_icon(i: int) -> AtlasTexture:
	var a := AtlasTexture.new()
	a.atlas = tex("dock_icons")
	a.region = Rect2(i * 16, 0, 16, 16)
	return a

func small_icon(i: int) -> AtlasTexture:
	var a := AtlasTexture.new()
	a.atlas = tex("icons")
	a.region = Rect2(i * 16, 0, 16, 16)
	return a
