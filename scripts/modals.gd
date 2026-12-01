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

# ------------------------------------------------------------------ aide
func open_help() -> void:
	if g.minigame_open:
		return
	kind = "help"
	_begin("Aide", 250)
	var txt := "ZQSD / flèches : se déplacer      E : agir\nCaisse : taper E = 3 boutons (risqué), maintenir E = sûr\nFlaques : maintenir E 1,5 s      Machine en panne : E\nClient rouge (85 %+) : E pour le calmer\n\nEspace / P : pause      1 2 3 4 : pause, x1, x2, x4\nMolette : zoom x1 / x2      Échap : fermer\nF2 : Équipe      F3 : Finances      Tab : Bâtir      F1 : Aide"
	var l := UI.label(txt, 1, UI.CREAM)
	l.position = Vector2(300, 212)
	ui.add_child(l)
	var b := UI.small_button("Fermer", "red", Vector2(100, 28))
	b.position = Vector2(560, 252 + 70)
	b.pressed.connect(close)
	ui.add_child(b)

# ------------------------------------------------------------------ équipe (recrutement, planning, formation)
func open_staff() -> void:
	if g.minigame_open:
		return
	kind = "staff"
	g.minigame_open = true
	if GameManager.settings.get("slow_on_minigame", true) and g.speed > 1:
		prev_speed = g.speed
		g.speed = 1
	_staff_build()

func _staff_build() -> void:
	if ui != null:
		ui.queue_free()
	ui = Control.new()
	ui.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(ui)
	var shade := ColorRect.new()
	shade.color = Color(0, 0, 0, 0.6)
	shade.size = Vector2(960, 540)
	ui.add_child(shade)
	ui.add_child(UI.panel(Rect2(80, 30, 800, 480), "ui_panel", 8))
	var tl := UI.label("ÉQUIPE", 2, UI.GOLD)
	tl.position = Vector2(100, 46)
	ui.add_child(tl)
	var sal := UI.label("Salaires : %s / jour    Trésorerie : %s" % [Data.money(StaffManager.daily_salaries()), Data.money(g.money)], 1, UI.CREAM)
	sal.position = Vector2(250, 52)
	ui.add_child(sal)
	var can_train: bool = g.phase == "prep" and (g.day % 7) < 2
	# colonne gauche : équipe
	var l1 := UI.label("MON ÉQUIPE", 1, UI.GOLD)
	l1.position = Vector2(100, 82)
	ui.add_child(l1)
	var y := 100
	if StaffManager.roster.is_empty():
		var nl := UI.label("Personne pour l'instant. Tu fais tout toi-même.", 1, UI.DIM)
		nl.position = Vector2(100, y + 4)
		ui.add_child(nl)
	for e in StaffManager.roster:
		_staff_card(e, 100, y, 380, false, can_train)
		y += 66
	# colonne droite : candidats
	var l2 := UI.label("CANDIDATS DU JOUR", 1, UI.GOLD)
	l2.position = Vector2(500, 82)
	ui.add_child(l2)
	y = 100
	if g.phase != "prep":
		var hl := UI.label("Les entretiens se font avant l'ouverture.", 1, UI.DIM)
		hl.position = Vector2(500, y + 4)
		ui.add_child(hl)
	else:
		for e in StaffManager.pool:
			_staff_card(e, 500, y, 360, true, false)
			y += 66
	var note := UI.label("Embauche = 1,5 x le salaire du jour. Un employé tient 9 h : jour 09:30-18:30, nuit 18:30-03:30.\nFormation : lundi et mardi, avant l'ouverture. L'employé est absent le jour suivant.", 1, UI.DIM)
	note.position = Vector2(100, 462)
	ui.add_child(note)
	var cl := UI.small_button("Fermer", "red", Vector2(100, 28))
	cl.position = Vector2(764, 470)
	cl.pressed.connect(close)
	ui.add_child(cl)

func _staff_card(e: Dictionary, x: int, y: int, w: int, hire: bool, can_train: bool) -> void:
	ui.add_child(UI.nine("ui_panel_slim", Rect2(x, y, w, 60), 6))
	var ic := TextureRect.new()
	var at := AtlasTexture.new()
	at.atlas = UI.tex("char_" + StaffManager.ROLES[e["role"]]["look"])
	at.region = Rect2(0, 0, 32, 32)
	ic.texture = at
	ic.position = Vector2(x + 6, y + 14)
	ui.add_child(ic)
	var tr: Dictionary = StaffManager.TRAITS[e["trait"]]
	var info := "%s — %s  Niv.%d\n%s : %s\n%d €/jour" % [e["nom"], StaffManager.ROLES[e["role"]]["nom"], e["niveau"], tr["nom"], tr["desc"], StaffManager.salary(e)]
	if not hire:
		info = "%s — %s  Niv.%d\n%s    Énergie %d %%\n%d €/jour  %s" % [e["nom"], StaffManager.ROLES[e["role"]]["nom"], e["niveau"], tr["nom"], int(e["energie"]), StaffManager.salary(e), "(absent demain)" if e["absent"] > 0 else ""]
	var l := UI.label(info, 1, UI.CREAM)
	l.position = Vector2(x + 44, y + 7)
	ui.add_child(l)
	if hire:
		var cost := StaffManager.hire_cost(e)
		var b := UI.small_button("Embaucher %d €" % cost, "gold", Vector2(110, 24))
		b.position = Vector2(x + w - 118, y + 18)
		b.disabled = g.money < cost
		b.pressed.connect(func():
			g.money -= cost
			StaffManager.hire(e)
			g.ob.amelioration = true
			UI.sfx("buy")
			g.msg("%s rejoint l'équipe (%s)." % [e["nom"], StaffManager.ROLES[e["role"]]["nom"]], UI.GOLD_L)
			_staff_build())
		ui.add_child(b)
	else:
		var sb := UI.small_button("Jour" if e["shift"] == "jour" else "Nuit", "gold", Vector2(50, 22))
		sb.position = Vector2(x + w - 112, y + 6)
		sb.pressed.connect(func():
			e["shift"] = "nuit" if e["shift"] == "jour" else "jour"
			_staff_build())
		ui.add_child(sb)
		var fb := UI.small_button("Renvoyer", "red", Vector2(56, 22))
		fb.position = Vector2(x + w - 58, y + 6)
		fb.pressed.connect(func():
			StaffManager.roster.erase(e)
			g.msg("%s a quitté l'équipe." % e["nom"], UI.DIM)
			_staff_build())
		ui.add_child(fb)
		var tc := StaffManager.train_cost(e)
		var tb := UI.small_button("Former %d €" % tc, "gold", Vector2(108, 22))
		tb.position = Vector2(x + w - 112, y + 32)
		tb.disabled = not can_train or e["niveau"] >= 3 or g.money < tc or e["absent"] > 0
		tb.pressed.connect(func():
			g.money -= tc
			e["niveau"] += 1
			e["absent"] = 1
			UI.sfx("buy")
			g.msg("%s part en formation : niveau %d demain, absent 1 jour." % [e["nom"], e["niveau"]], UI.GOLD_L)
			_staff_build())
		ui.add_child(tb)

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
	var cancel := UI.small_button("Laisser", "red", Vector2(100, 30))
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
	var cancel := UI.small_button("Plus tard", "red", Vector2(100, 28))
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
func open_menu() -> void:
	if g.minigame_open:
		return
	kind = "menu"
	_menu_build()

func _menu_build(note := "") -> void:
	if ui != null:
		ui.queue_free()
		ui = null
		g.minigame_open = false
	_begin("Pause", 330)
	var y := 296.0
	var can_save: bool = g.phase == "prep" or g.phase == "bilan"
	var items := [["Reprendre", "red", close]]
	for s in ["1", "2", "3"]:
		var mt := SaveManager.meta(s)
		var lab := "Sauver : emplacement %s" % s
		if not mt.is_empty():
			lab += "  (jour %d)" % mt["jour"]
		var slot: String = s
		items.append([lab, "gold", func():
			var ok := SaveManager.save(slot, g, g.phase == "bilan")
			_menu_build("Sauvegardé dans l'emplacement %s." % slot if ok else "Échec de la sauvegarde.")])
	items.append(["Options", "gold", _menu_options])
	items.append(["Quitter vers le menu", "red", func():
		close()
		g.restart()])
	var i := 0
	for it in items:
		var b := UI.small_button(it[0], it[1], Vector2(240, 22))
		b.position = Vector2(360, y)
		if i >= 1 and i <= 3:
			b.disabled = not can_save
		b.pressed.connect(it[2])
		ui.add_child(b)
		y += 26.0
		i += 1
	var hint := UI.label(note if note != "" else ("Sauvegarde possible avant l'ouverture et au bilan." if not can_save else "La sauvegarde auto se fait à chaque bilan."), 1, UI.DIM)
	hint.position = Vector2(300, 244)
	ui.add_child(hint)

func _menu_options() -> void:
	if ui != null:
		ui.queue_free()
		ui = null
		g.minigame_open = false
	_begin("", 300)
	var op := OptionsUI.new()
	op.setup(120)
	op.closed.connect(func(): _menu_build())
	ui.add_child(op)

func open_finances() -> void:
	if g.minigame_open:
		return
	kind = "finances"
	_fin_build()

func _fin_build() -> void:
	if ui != null:
		ui.queue_free()
		ui = null
		g.minigame_open = false
	var em := EconomyManager
	var has_atm: bool = g.atms.size() > 0 or GameManager.tier >= 1
	var h := 400.0 if has_atm else 300.0
	var top := 270.0 - h / 2.0
	_begin("Finances", h)
	var y := top + 48.0
	var rows := [
		["Trésorerie", "%d €" % int(g.money), UI.GOLD_L if g.money >= 1500.0 else UI.RED],
		["Fonds de roulement", "seuil 1 500 €", UI.CREAM],
		["Dette (prêt d'urgence)", "%d €" % int(em.debt), UI.RED if em.debt > 0.0 else UI.CREAM],
		["Valeur du casino", "%d €" % int(g.casino_value()), UI.CREAM],
		["Charges (dimanche)", "loyer %d € + élec. %d €" % [int(Data.g("charges.loyer_mois") * GameManager.diff()["couts"]), g.n_owned() * int(Data.g("machines.electricite_mois")) + g.atms.size() * int(Data.g("atm.electricite_mois"))], UI.CREAM],
		["Taxe sur le bénéfice", "12 % du mois positif", UI.CREAM],
	]
	for r in rows:
		var a := UI.label(r[0], 1, UI.DIM)
		a.position = Vector2(300, y)
		ui.add_child(a)
		var b := UI.label(r[1], 1, r[2])
		b.position = Vector2(470, y)
		ui.add_child(b)
		y += 20.0
	if em.debt > 0.0:
		var warn := UI.label("Dette > 50 %% de la valeur (%d €) = faillite." % int(g.casino_value() * 0.5), 1, UI.RED)
		warn.position = Vector2(300, y + 2)
		ui.add_child(warn)
	y += 26.0
	var amts := [100, 500, 1000]
	var x := 296.0
	for a2 in amts:
		var bt := UI.small_button("Rembourser %d" % a2, "gold", Vector2(110, 26))
		bt.position = Vector2(x, y)
		bt.disabled = em.debt <= 0.0 or g.money < 1.0
		bt.pressed.connect(func():
			g.repay(float(a2))
			_fin_build())
		ui.add_child(bt)
		x += 118.0
	y += 34.0
	if em.debt > 0.0 and g.phase != "play":
		var all := UI.small_button("Tout rembourser", "gold", Vector2(140, 26))
		all.position = Vector2(296, y)
		all.pressed.connect(func():
			g.repay(em.debt)
			_fin_build())
		ui.add_child(all)
	if has_atm:
		var sep := ColorRect.new()
		sep.color = UI.GOLD
		sep.position = Vector2(296, y + 32)
		sep.size = Vector2(368, 1)
		ui.add_child(sep)
		var t2 := UI.label("DISTRIBUTEUR", 1, UI.GOLD)
		t2.position = Vector2(300, y + 40)
		ui.add_child(t2)
		var inf := UI.label("Retraits : %d  (%d €)   Frais encaissés : %d €" % [g.st["atm_retraits"], int(g.st["atm_total"]), int(g.st["atm_frais"])], 1, UI.CREAM)
		inf.position = Vector2(300, y + 58)
		ui.add_child(inf)
		var locked: bool = g.phase == "play" or g.phase == "closing"
		var fl := UI.label("Frais de retrait", 1, UI.DIM)
		fl.position = Vector2(300, y + 82)
		ui.add_child(fl)
		var fees: Array = Data.g("atm.frais")
		var fx := 420.0
		for f in fees:
			var fb := UI.small_button("%d %%" % int(round(f * 100.0)), "red" if absf(GameManager.atm_fee - f) < 0.001 else "gold", Vector2(56, 24))
			fb.position = Vector2(fx, y + 76)
			fb.disabled = locked
			var fv: float = f
			fb.pressed.connect(func():
				GameManager.atm_fee = fv
				_fin_build())
			ui.add_child(fb)
			fx += 62.0
		var pl := UI.label("Plafond de retrait", 1, UI.DIM)
		pl.position = Vector2(300, y + 112)
		ui.add_child(pl)
		var pv := UI.label("%d €" % int(g.atm_plafond()), 1, UI.CREAM)
		pv.position = Vector2(420, y + 112)
		ui.add_child(pv)
		if GameManager.atm_level < 2:
			var cost: int = Data.g("atm.prix_plafond")[GameManager.atm_level]
			var nxt: int = Data.g("atm.plafonds")[GameManager.atm_level + 1]
			var ub := UI.small_button("Passer à %d € : %d €" % [nxt, cost], "gold", Vector2(190, 24))
			ub.position = Vector2(474, y + 106)
			ub.disabled = g.money < cost
			ub.pressed.connect(func():
				g.money -= cost
				GameManager.atm_level += 1
				UI.sfx("buy")
				_fin_build())
			ui.add_child(ub)
	var close_b := UI.small_button("Fermer", "red", Vector2(100, 28))
	close_b.position = Vector2(560, top + h - 38)
	close_b.pressed.connect(close)
	ui.add_child(close_b)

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
	var b := UI.small_button("Geste : %d €" % amt, "gold", Vector2(200, 34))
	b.position = Vector2(296, 284)
	b.disabled = c.comped
	b.pressed.connect(func(): _comp(c, amt))
	ui.add_child(b)
	var cancel := UI.small_button("Laisser", "red", Vector2(100, 34))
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
