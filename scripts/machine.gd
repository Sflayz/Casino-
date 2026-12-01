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
var reels: Reels
var result_node: Node2D
var care := 0.0              # entretien préventif (0..1), baisse avec le temps
var history: Array = []     # derniers tours : {mult, mise, gain}
var model := "rouillee"
var paid := 350.0           # prix payé (revente à 50 %)
var tech = null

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
	spr.offset = Vector2(-16, -37)
	add_child(spr)
	reels = Reels.new()
	reels.position = Vector2(-12, -23)
	reels.setup("rouillee")
	add_child(reels)
	spot = Sprite2D.new()
	spot.texture = UI.tex("buy_spot")
	spot.centered = false
	spot.offset = Vector2(-16, -29)
	spot.z_index = -1
	add_child(spot)
	price = UI.label("%d €" % int(Data.g("machines.prix")), 1, UI.GOLD_L)
	price.position = Vector2(-14, -52)
	add_child(price)
	light = PointLight2D.new()
	light.texture = UI.tex("light")
	light.texture_scale = 0.9
	light.position = Vector2(0, -12)
	light.energy = 0.9
	add_child(light)
	refresh()

func set_model(id: String) -> void:
	model = id
	paid = Models.price(id)
	spr.texture = UI.tex(Models.DATA[id]["body"])
	reels.setup(id)
	price.text = "%d €" % int(paid)

func refresh() -> void:
	spr.visible = owned
	reels.visible = owned
	spot.visible = false
	price.visible = false
	light.visible = owned

func set_state(s: String) -> void:
	state = s
	reels.broken = s == "broken"
	if s != "active":
		reels.spinning = false

func begin_turn(combo: Array) -> void:
	reels.start_spin(combo)

func turn_progress(p: float) -> void:
	reels.set_progress(p)

func end_turn(combo: Array, mise: float, mult: int) -> void:
	reels.target = combo
	reels.stop_now()
	history.append({"mult": mult, "mise": mise, "gain": mise * mult})
	while history.size() > 5:
		history.pop_front()
	show_result(combo, mise, mult)

func show_result(combo: Array, mise: float, mult: int) -> void:
	if g.auto:
		return
	if result_node != null and is_instance_valid(result_node):
		result_node.queue_free()
	var n := Node2D.new()
	n.position = Vector2(0, -62)
	n.z_index = 200
	add_child(n)
	n.add_child(UI.nine("ui_panel_slim", Rect2(-30, -14, 60, 40), 6))
	var sheet := UI.tex(Models.DATA[model]["sheet"])
	for i in 3:
		var sp := Sprite2D.new()
		var at := AtlasTexture.new()
		at.atlas = sheet
		at.region = Rect2(combo[i] * 8, 0, 8, 8)
		sp.texture = at
		sp.centered = false
		sp.position = Vector2(-24 + i * 16, -10)
		sp.scale = Vector2(2, 2)
		n.add_child(sp)
	var gain := mise * mult
	var txt := "+%d €" % int(gain - mise) if mult > 1 else ("0 €" if mult == 1 else "-%d €" % int(mise))
	var col := UI.GREEN if mult > 1 else (UI.GOLD_L if mult == 1 else UI.RED)
	if mult >= 10:
		col = UI.GOLD_L
	var l := UI.label(txt, 1, col)
	l.position = Vector2(-26, 9)
	l.size = Vector2(52, 12)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	n.add_child(l)
	result_node = n
	var tw := create_tween()
	tw.tween_interval(1.4)
	tw.tween_property(n, "modulate:a", 0.0, 0.4)
	tw.tween_callback(n.queue_free)

func win_flash(big: bool) -> void:
	win_t = 1.6 if big else 0.8

func _process(delta: float) -> void:
	if not owned:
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
