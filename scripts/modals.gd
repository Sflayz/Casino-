class_name Modals extends Control
# Mini-jeux manuels du Chapitre 1 : réparation (timing), caisse (3 boutons), calmer un client.
var g
var ui: Control
var kind := ""
var lock_t := 0.0
# réparation
var m_ref
var hits := 0
var t := 0.0
var needle: ColorRect
var zone: ColorRect
var pips: Array = []
const BAR_X := 320.0
const BAR_W := 300.0
# caisse
var c_ref
var amounts: Array = []
var good := 0
# calmer
var hold_t := 0.0
var emp_bar: PxBar
var prev_speed := -1

func setup(game) -> void:
	g = game
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	process_mode = Node.PROCESS_MODE_ALWAYS

func is_open() -> bool:
	return ui != null

func _begin(title: String, h: float) -> void:
	g.minigame_open = true
	if GameManager.settings.get("slow_on_minigame", true) and g.speed > 1:
		prev_speed = g.speed
		g.speed = 1
	ui = Control.new()
	ui.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(ui)
	var shade := ColorRect.new()
	shade.color = Color(0, 0, 0, 0.55)
	shade.size = Vector2(960, 540)
	ui.add_child(shade)
	var top := 270.0 - h / 2.0
	ui.add_child(UI.panel(Rect2(280, top, 400, h), "ui_panel", 8))
	var tl := UI.label(title, 2, UI.GOLD)
	tl.position = Vector2(300, top + 16)
	ui.add_child(tl)
	UI.sfx("click")

func close() -> void:
	if ui != null:
		ui.queue_free()
		ui = null
	kind = ""
	g.minigame_open = false
	if prev_speed > 0:
		g.speed = prev_speed
		prev_speed = -1

# ------------------------------------------------------------------ réparation
func open_repair(m) -> void:
	if g.minigame_open:
		return
	kind = "repair"
	m_ref = m
	hits = 0
	t = 0.0
	lock_t = 0.0
	_begin("Réparation — machine n°%d" % (m.idx + 1), 190)
	var h := UI.label("Arrête l'aiguille dans la zone verte,\ndeux fois de suite.  E, Espace ou clic.", 1, UI.CREAM)
	h.position = Vector2(300, 210)
	ui.add_child(h)
	ui.add_child(UI.nine("ui_bar_back", Rect2(310, 252, 340, 26), 3))
	zone = ColorRect.new()
	zone.color = Color("3fae66")
	zone.size = Vector2(54, 18)
	ui.add_child(zone)
	_new_zone()
	needle = ColorRect.new()
	needle.color = UI.GOLD_L
	needle.size = Vector2(4, 24)
	ui.add_child(needle)
	pips.clear()
	for i in 2:
		var p := ColorRect.new()
		p.size = Vector2(12, 12)
		p.position = Vector2(310 + i * 18, 290)
		p.color = Color("3a2a34")
		ui.add_child(p)
		pips.append(p)
	var cancel := UI.button("Laisser", "red", Vector2(100, 30))
	cancel.position = Vector2(550, 286)
	cancel.pressed.connect(close)
	ui.add_child(cancel)

func _new_zone() -> void:
	var zw := randf_range(42, 60)
	zone.size.x = zw
	zone.position = Vector2(BAR_X + randf_range(16, BAR_W - zw - 12), 256)

func _repair_hit() -> void:
	if lock_t > 0.0:
		return
	var nx := needle.position.x + 2.0
	if nx >= zone.position.x and nx <= zone.position.x + zone.size.x:
		hits += 1
		UI.sfx("click", 1.0 + hits * 0.2)
		for i in 2:
			pips[i].color = UI.GREEN if i < hits else Color("3a2a34")
		if hits >= 2:
			var mm = m_ref
			close()
			g.repair_machine(mm)
		else:
			_new_zone()
	else:
		hits = 0
		for p in pips:
			p.color = Color("3a2a34")
		lock_t = 3.0
		needle.color = UI.RED
		UI.sfx("error")
		g.fx("sparks", m_ref.position + Vector2(0, -26), 10)
		g.shake = 2.5
		var tw := create_tween()
		tw.tween_property(ui, "position:x", 6.0, 0.04)
		tw.tween_property(ui, "position:x", -6.0, 0.06)
		tw.tween_property(ui, "position:x", 0.0, 0.04)

# ------------------------------------------------------------------ caisse
func open_cash(c) -> void:
	if g.minigame_open or c == null:
		return
	kind = "cash"
	c_ref = c
	_begin("Caisse — change en jetons", 200)
	var amt := int(round(c.budget / 5.0)) * 5
	if amt < 5:
		amt = 5
	var a := [amt, int(round(amt * randf_range(1.15, 1.4) / 5.0)) * 5, int(round(amt * randf_range(0.6, 0.85) / 5.0)) * 5]
	if a[1] == a[0]:
		a[1] += 10
	if a[2] == a[0] or a[2] == a[1]:
		a[2] = maxi(5, a[0] - 15)
	a.shuffle()
	amounts = a
	good = a.find(amt)
	var h := UI.label("Le client tend %d € en billets.\nChoisis la bonne pile de jetons.  Touches 1 2 3 ou clic." % amt, 1, UI.CREAM)
	h.position = Vector2(300, 210)
	ui.add_child(h)
	for i in 3:
		var b := UI.button("%d €" % a[i], "gold", Vector2(112, 40))
		b.position = Vector2(296 + i * 124, 262)
		b.pressed.connect(func(): _cash_pick(i))
		ui.add_child(b)
	var cancel := UI.button("Plus tard", "red", Vector2(100, 28))
	cancel.position = Vector2(550, 312)
	cancel.pressed.connect(close)
	ui.add_child(cancel)

func _cash_pick(i: int) -> void:
	var c = c_ref
	if i == good:
		close()
		if is_instance_valid(c) and g.queue.has(c):
			g.serve_front()
	else:
		UI.sfx("error")
		if is_instance_valid(c):
			c.bump(5.0)
		g.caisse_lock = Time.get_ticks_msec() + 5000
		g.msg("Mauvais compte : 5 s perdues, le client s'impatiente (+5 %).", UI.RED)
		close()

# ------------------------------------------------------------------ calmer un client
func open_calm(c) -> void:
	if g.minigame_open or c == null:
		return
	kind = "calm"
	c_ref = c
	hold_t = 0.0
	_begin("Client à bout de nerfs (%d %%)" % int(c.frust), 220)
	var h := UI.label("Apaiser par le dialogue : maintiens E 2 s (-20 %).\nOu geste commercial en jetons promo (-40 %).", 1, UI.CREAM)
	h.position = Vector2(300, 210)
	ui.add_child(h)
	emp_bar = PxBar.new(340, "ui_bar_pink", 8)
	emp_bar.position = Vector2(310, 252)
	ui.add_child(emp_bar)
	var amt: int = g.comp_amount(c)
	var b := UI.button("Geste : %d €" % amt, "gold", Vector2(200, 34))
	b.position = Vector2(296, 284)
	b.disabled = c.comped
	b.pressed.connect(func(): _comp(c, amt))
	ui.add_child(b)
	var cancel := UI.button("Laisser", "red", Vector2(100, 34))
	cancel.position = Vector2(550, 284)
	cancel.pressed.connect(close)
	ui.add_child(cancel)

func _comp(c, amt: int) -> void:
	if is_instance_valid(c):
		g.give_comp(c, amt)
	close()

func _process(delta: float) -> void:
	if ui == null:
		return
	if kind == "repair":
		t += delta
		lock_t = maxf(0.0, lock_t - delta)
		if lock_t <= 0.0:
			needle.color = UI.GOLD_L
		var ph := fmod(t * 1.25, 2.0)
		var x := ph if ph < 1.0 else 2.0 - ph
		needle.position = Vector2(BAR_X + x * (BAR_W - 4), 249)
	elif kind == "calm":
		if Input.is_action_pressed("interact") and not c_ref.dialogued:
			hold_t += delta
			if hold_t >= 2.0:
				var c = c_ref
				close()
				if is_instance_valid(c):
					g.dialogue_calm(c)
				return
		else:
			hold_t = maxf(0.0, hold_t - delta * 2.0)
		emp_bar.set_value(hold_t / 2.0)

func _input(e: InputEvent) -> void:
	if ui == null:
		return
	if e is InputEventKey and e.pressed and e.physical_keycode == KEY_ESCAPE:
		close()
		get_viewport().set_input_as_handled()
		return
	if kind == "repair":
		var hit := false
		if e is InputEventKey and e.pressed and not e.echo and (e.physical_keycode == KEY_E or e.physical_keycode == KEY_SPACE):
			hit = true
		if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
			if not Rect2(550, 286, 100, 30).has_point(get_viewport().get_mouse_position()):
				hit = true
		if hit:
			get_viewport().set_input_as_handled()
			_repair_hit()
	elif kind == "cash":
		if e is InputEventKey and e.pressed and not e.echo:
			var k: int = {KEY_1: 0, KEY_2: 1, KEY_3: 2}.get(e.physical_keycode, -1)
			if k >= 0:
				get_viewport().set_input_as_handled()
				_cash_pick(k)
	elif kind == "calm":
		if e is InputEventKey and e.pressed and e.physical_keycode == KEY_E:
			get_viewport().set_input_as_handled()
