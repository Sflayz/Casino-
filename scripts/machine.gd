class_name Machine extends Node2D
var g
var idx := 0
var tile := Vector2i.ZERO
var state := "idle"      # idle | active | broken
var owned := true
var occupant = null
var reserved = null
var broke_t := 0.0
var spr: Sprite2D
var spot: Sprite2D
var price: Label
var light: PointLight2D
var anim := 0.0
var win_t := 0.0
var spark_t := 0.0

func setup(game, i: int, t: Vector2i, is_owned: bool) -> void:
	g = game
	idx = i
	tile = t
	owned = is_owned
	position = Vector2(t.x * 32 + 16, t.y * 32 + 29)
	spr = Sprite2D.new()
	spr.texture = UI.tex("machine_777")
	spr.hframes = 7
	spr.centered = false
	spr.offset = Vector2(-16, -29)
	add_child(spr)
	spot = Sprite2D.new()
	spot.texture = UI.tex("buy_spot")
	spot.centered = false
	spot.offset = Vector2(-16, -29)
	spot.z_index = -1
	add_child(spot)
	price = UI.label("%d €" % int(Data.g("machines.prix")), 1, UI.GOLD_L)
	price.position = Vector2(-14, -48)
	add_child(price)
	light = PointLight2D.new()
	light.texture = UI.tex("light")
	light.texture_scale = 0.9
	light.position = Vector2(0, -12)
	light.energy = 0.9
	add_child(light)
	refresh()

func refresh() -> void:
	spr.visible = owned
	spot.visible = not owned
	price.visible = not owned
	light.visible = owned

func set_state(s: String) -> void:
	state = s

func win_flash(big: bool) -> void:
	win_t = 1.6 if big else 0.8

func _process(delta: float) -> void:
	if not owned:
		spot.modulate.a = 0.55 + 0.35 * sin(Time.get_ticks_msec() / 280.0)
		return
	anim += delta
	var f := 0
	var col := UI.CYAN
	var en := 0.55
	if state == "broken":
		f = 5 + int(anim * 3.0) % 2
		col = UI.RED
		en = 0.35 + 0.5 * absf(sin(anim * 9.0)) * (1.0 if randf() > 0.15 else 0.0)
		spark_t -= delta
		if spark_t <= 0.0:
			spark_t = randf_range(1.2, 3.0)
			UI.sfx("spark", randf_range(0.8, 1.3), -18.0)
	elif win_t > 0.0:
		win_t -= delta
		f = 3 + int(anim * 8.0) % 2
		col = UI.GOLD_L
		en = 1.4
	elif state == "active":
		f = 1 + int(anim * 5.0) % 2
		col = UI.PINK
		en = 0.9
	spr.frame = f
	light.color = col
	light.energy = en
