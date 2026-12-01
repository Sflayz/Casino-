extends CanvasLayer
# Interface en jeu : barre du haut, panneaux latéraux, journal, mini-jeu de réparation, bilan.
var g
var bilan_open := false
var clock_l: Label
var fast_l: Label
var day_l: Label
var money_l: Label
var stars: StarBar
var rating_l: Label
var speed_btns: Array = []
var mach_rows: Array = []
var stat_l: Label
var log_l: Label
var prompt_l: Label
var prompt_bg: NinePatchRect
var prog: PxBar
var sun_icon: TextureRect
var repair_ui: Control
var repair_needle: ColorRect
var repair_zone: ColorRect
var repair_m
var repair_t := 0.0
var repair_w := 300.0
var bilan_ui: Control
var money_shown := 5000.0
var card: Control
var ob_box: Control
var ob_rows: Array = []
var ob_hint: Label
var force_client = null
var card_l: Label
var card_bar: PxBar
var card_syms: Array = []
const PROF_NOM := {"curieux": "Curieux", "habitue": "Habitué", "mauvais_perdant": "Mauvais perdant", "voyageur": "Voyageur d'affaires", "vip": "Flambeur"}

func setup(game) -> void:
	g = game
	layer = 10
	# --- barre du haut
	add_child(UI.panel(Rect2(8, 4, 944, 38), "ui_panel_slim", 8))
	sun_icon = TextureRect.new()
	sun_icon.texture = UI.icon_tex(14)
	sun_icon.position = Vector2(20, 14)
	add_child(sun_icon)
	day_l = UI.label("Lundi", 2, UI.GOLD_L)
	day_l.position = Vector2(44, 12)
	add_child(day_l)
	clock_l = UI.label("09:30", 2, UI.CREAM)
	clock_l.position = Vector2(176, 12)
	add_child(clock_l)
	fast_l = UI.label("salle vide : temps accéléré", 1, UI.CYAN)
	fast_l.position = Vector2(176, 28)
	add_child(fast_l)
	var coin := TextureRect.new()
	coin.texture = UI.icon_tex(6)
	coin.position = Vector2(340, 14)
	add_child(coin)
	money_l = UI.label("5 000 €", 2, UI.GOLD_L)
	money_l.position = Vector2(362, 12)
	add_child(money_l)
	stars = StarBar.new()
	stars.position = Vector2(566, 14)
	add_child(stars)
	rating_l = UI.label("", 1, UI.DIM)
	rating_l.position = Vector2(640, 17)
	add_child(rating_l)
	var names := ["pause", "x1", "x2", "x4"]
	var vals := [0, 1, 2, 4]
	for i in 4:
		var b := UI.button("", "gold", Vector2(34, 28))
		b.icon = UI.icon_tex(i)
		b.expand_icon = false
		b.position = Vector2(780 + i * 42, 9)
		b.size = Vector2(34, 28)
		b.pressed.connect(func(): g.speed = vals[i])
		add_child(b)
		speed_btns.append(b)
	# --- panneau gauche : machines
	add_child(UI.panel(Rect2(8, 48, 208, 384), "ui_panel", 8))
	var t1 := UI.label("MACHINES", 2, UI.GOLD)
	t1.position = Vector2(24, 60)
	add_child(t1)
	for i in 6:
		var row := {}
		var y := 88 + i * 34
		row["dot"] = ColorRect.new()
		row["dot"].position = Vector2(22, y + 4)
		row["dot"].size = Vector2(8, 8)
		add_child(row["dot"])
		row["name"] = UI.label("", 1, UI.CREAM)
		row["name"].position = Vector2(38, y)
		add_child(row["name"])
		row["last"] = UI.label("", 1, UI.DIM)
		row["last"].position = Vector2(112, y)
		add_child(row["last"])
		row["bar"] = PxBar.new(170, "ui_bar_pink", 8)
		row["bar"].position = Vector2(38, y + 15)
		add_child(row["bar"])
		mach_rows.append(row)
	var t2 := UI.label("SALLE", 2, UI.GOLD)
	t2.position = Vector2(24, 298)
	add_child(t2)
	stat_l = UI.label("", 1, UI.CREAM)
	stat_l.position = Vector2(24, 322)
	add_child(stat_l)
	# --- panneau droit : journée
	add_child(UI.panel(Rect2(744, 48, 208, 384), "ui_panel", 8))
	ob_box = Control.new()
	add_child(ob_box)
	var t4 := UI.label("OBJECTIFS", 2, UI.GOLD)
	t4.position = Vector2(760, 60)
	ob_box.add_child(t4)
	for i in 4:
		var d := ColorRect.new()
		d.size = Vector2(9, 9)
		d.position = Vector2(760, 88 + i * 18)
		d.color = Color("3a2a34")
		ob_box.add_child(d)
		var l := UI.label("", 1, UI.CREAM)
		l.position = Vector2(776, 87 + i * 18)
		ob_box.add_child(l)
		ob_rows.append({"box": d, "l": l})
	ob_hint = UI.label("Rappels : oui", 1, UI.CYAN)
	ob_hint.position = Vector2(760, 166)
	ob_hint.mouse_filter = Control.MOUSE_FILTER_STOP
	ob_hint.gui_input.connect(func(e):
		if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
			GameManager.settings["rappels"] = not GameManager.settings.get("rappels", true))
	ob_box.add_child(ob_hint)
	var t3 := UI.label("JOURNÉE", 2, UI.GOLD)
	t3.position = Vector2(760, 196)
	add_child(t3)
	var jl := UI.label("", 1, UI.CREAM)
	jl.name = "journee"
	jl.position = Vector2(760, 220)
	add_child(jl)
	# --- bas : journal + aide
	add_child(UI.panel(Rect2(8, 438, 944, 94), "ui_panel", 8))
	log_l = UI.label("", 1, UI.CREAM)
	log_l.position = Vector2(24, 450)
	add_child(log_l)
	var help := UI.label("ZQSD / flèches : bouger     E : agir\nMaintenir E : caisse et flaques\nEspace : pause     1 2 3 4 : pause x1 x2 x4\nMolette : zoom x1 / x2", 1, UI.DIM)
	help.position = Vector2(690, 450)
	add_child(help)
	# --- invite d'action
	prompt_bg = UI.panel(Rect2(0, 0, 200, 22), "ui_panel_slim", 6)
	prompt_bg.visible = false
	add_child(prompt_bg)
	prompt_l = UI.label("", 1, UI.GOLD_L)
	prompt_l.visible = false
	add_child(prompt_l)
	prog = PxBar.new(60, "ui_bar_gold", 8)
	prog.visible = false
	add_child(prog)

func _process(delta: float) -> void:
	if g == null:
		return
	var m := TimeManager.minute_of_day()
	clock_l.text = "%02d:%02d" % [m / 60, m % 60]
	day_l.text = g.JOURS_LONG[g.day % 7]
	fast_l.visible = g.idle_fast
	sun_icon.texture = UI.icon_tex(13 if (m >= 1140 or m < 420) else 14)
	money_shown = lerpf(money_shown, g.money, minf(1.0, delta * 8.0))
	money_l.text = Data.money(money_shown)
	money_l.add_theme_color_override("font_color", UI.RED if g.money < 1500.0 else UI.GOLD_L)
	var avg := PrestigeManager.rating()
	stars.set_value(avg)
	rating_l.text = "%.1f  Plaisir" % avg
	for i in 4:
		speed_btns[i].disabled = false
		speed_btns[i].modulate = Color(1, 1, 1) if [0, 1, 2, 4][i] == g.speed else Color(0.72, 0.66, 0.6)
	_update_machines()
	var inroom: int = g.clients.size()
	var playing := 0
	for c in g.clients:
		if c.state == Client.S.PLAY:
			playing += 1
	stat_l.text = "Au jeu : %d\nEn attente : %d\nDans la salle : %d\nFlaques : %d\n\nArrivés : %d\nServis : %d\nPerdus : %d" % [
		playing, g.queue.size() + g.lobby.size(), inroom, g.puddles.size(),
		g.st["arrivees"], g.st["servis"],
		g.st["perdus_trop_cher"] + g.st["perdus_file"] + g.st["perdus_plein"] + g.st["perdus_vidage"]]
	var gains: float = g.st["mises"] - g.st["gains"]
	get_node("journee").text = "Recettes : %s\nPannes : %d\nIncidents : %d\n\nCharges / jour :\n  %s\n\n« Trop cher » : %d\nFile trop longue : %d" % [
		Data.money(gains), g.st["pannes"], g.st["incidents"],
		Data.money((Data.g("charges.loyer_mois") + g.n_owned() * Data.g("machines.electricite_mois")) / Data.g("charges.jours_par_mois")),
		g.st["perdus_trop_cher"], g.st["perdus_file"]]
	var lines := ""
	var n: int = g.log_lines.size()
	for i in range(maxi(0, n - 5), n):
		var e: Dictionary = g.log_lines[i]
		lines += "%s  %s\n" % [e["t"], e["txt"]]
	log_l.text = lines
	_update_ob(delta)
	_update_prompt()
	_update_card()
	if repair_ui != null:
		_update_repair(delta)

func _update_ob(delta: float) -> void:
	var ob: Onboarding = g.ob
	ob_box.visible = ob.active
	if not ob.active:
		return
	for i in 4:
		var d: bool = ob.done(i)
		ob_rows[i]["box"].color = UI.GREEN if d else Color("3a2a34")
		ob_rows[i]["l"].text = ob.label(i)
		ob_rows[i]["l"].add_theme_color_override("font_color", UI.DIM if d else UI.CREAM)
	ob_hint.text = "[clic] Rappels : " + ("oui" if GameManager.settings.get("rappels", true) else "non")
	if ob.all_done():
		if ob.done_t < 0.0:
			ob.done_t = 0.0
			g.msg("Checklist terminée : le Taudis est à toi.", UI.GOLD_L)
		ob.done_t += delta
		if ob.done_t > 8.0:
			ob.active = false

func _update_machines() -> void:
	for i in 6:
		var m: Machine = g.machines[i]
		var row: Dictionary = mach_rows[i]
		if not m.owned:
			row["last"].text = ""
			row["name"].text = "n°%d  — emplacement libre" % (i + 1)
			row["dot"].color = Color("4a3a44")
			row["bar"].visible = false
			continue
		row["bar"].visible = true
		var txt := "n°%d  " % (i + 1)
		var col := UI.GREEN
		if m.state == "broken":
			txt += "EN PANNE"
			col = UI.RED
			row["bar"].set_value(0.0)
		elif m.occupant != null:
			txt += "en jeu"
			col = UI.PINK
			row["bar"].set_value(m.occupant.budget / maxf(1.0, m.occupant.budget0 * 1.8))
		else:
			txt += "libre"
			col = UI.CYAN
			row["bar"].set_value(0.0)
		row["name"].text = txt
		row["dot"].color = col
		var lt := ""
		var lc: Color = UI.DIM
		if m.occupant != null and m.state != "broken":
			lt = "mise %d €" % int(m.occupant.pend_mise)
			if not m.history.is_empty():
				var h: Dictionary = m.history[m.history.size() - 1]
				var d: float = h["gain"] - h["mise"]
				lt += "  " + ("+%d" % int(d) if d > 0 else ("%d" % int(d) if d < 0 else "±0"))
				lc = UI.GREEN if d > 0 else (UI.RED if d < 0 else UI.DIM)
		row["last"].text = lt
		row["last"].add_theme_color_override("font_color", lc)

func _update_prompt() -> void:
	var o: Dictionary = g.work_target
	if o.is_empty() or bilan_open or g.minigame_open:
		prompt_l.visible = false
		prompt_bg.visible = false
		prog.visible = false
		return
	var key := "[E] "
	var txt: String = key + o["prompt"]
	prompt_l.text = txt
	var w := 8 + txt.length() * 7
	var p: Vector2 = g.world_to_screen(g.player.position) + Vector2(-w / 2.0, -52 * g.cam.zoom.x)
	p.x = clampf(p.x, 232, 728 - w)
	prompt_bg.size = Vector2(w + 8, 22)
	prompt_bg.position = p - Vector2(4, 5)
	prompt_l.position = p + Vector2(4, 0)
	prompt_l.visible = true
	prompt_bg.visible = true
	prog.visible = o["hold"] > 0.0 and g.work_progress > 0.0
	if prog.visible:
		prog.position = p + Vector2(w / 2.0 - 30, 20)
		prog.set_value(g.work_progress / o["hold"])

# ------------------------------------------------------------------ fiche d'inspection (survol)
func _hovered_client():
	if force_client != null and is_instance_valid(force_client):
		return force_client
	var mp := get_viewport().get_mouse_position()
	if mp.x < 224 or mp.x > 736 or mp.y < 48 or mp.y > 432:
		return null
	var w: Vector2 = g.screen_to_world(mp)
	var best = null
	var bd := 18.0
	for c in g.clients:
		if c.state != Client.S.PLAY and c.state != Client.S.TO_MACHINE and c.state != Client.S.QUEUE and c.state != Client.S.LOBBY:
			continue
		var d: float = (c.position + Vector2(0, -14)).distance_to(w)
		if d < bd:
			bd = d
			best = c
	if best == null:
		for m in g.machines:
			if m.owned and m.occupant != null and Rect2(m.position + Vector2(-16, -40), Vector2(32, 44)).has_point(w):
				best = m.occupant
	return best

func _update_card() -> void:
	if card == null:
		card = Control.new()
		card.visible = false
		card.z_index = 100
		add_child(card)
		card.add_child(UI.panel(Rect2(0, 0, 176, 128), "ui_panel_slim", 8))
		card_l = UI.label("", 1, UI.CREAM)
		card_l.position = Vector2(10, 8)
		card.add_child(card_l)
		card_bar = PxBar.new(156, "ui_bar_pink", 8)
		card_bar.position = Vector2(10, 78)
		card.add_child(card_bar)
	var c = null if (bilan_open or g.minigame_open) else _hovered_client()
	card.visible = c != null
	if c == null:
		return
	var net: float = c.budget - c.budget0
	var lines := "%s\nBudget : %d / %d €\n" % [PROF_NOM.get(c.profil, c.profil).to_upper(), int(c.budget), int(c.budget0)]
	if c.machine != null and c.state == Client.S.PLAY:
		lines += "Mise : %d €\n" % int(c.pend_mise)
		var hist := ""
		for h in c.machine.history:
			hist += ("+" if h["mult"] > 1 else ("=" if h["mult"] == 1 else "-")) + " "
		lines += "Tours : %s\n" % (hist if hist != "" else "—")
	else:
		lines += "Pas encore au jeu\n\n"
	lines += "Frustration : %d %%\n\n\n" % int(c.frust)
	lines += "Session : %s%d €" % ["+" if net >= 0 else "", int(net)]
	card_l.text = lines
	card_bar.set_value(c.frust / 100.0)
	var mp := get_viewport().get_mouse_position()
	if force_client != null:
		mp = g.world_to_screen(c.position)
	card.position = Vector2(clampf(mp.x + 16, 232, 728 - 176), clampf(mp.y + 12, 52, 428 - 128))

# ------------------------------------------------------------------ mini-jeu de réparation
func open_repair(m) -> void:
	if g.minigame_open:
		return
	g.minigame_open = true
	repair_m = m
	repair_t = 0.0
	UI.sfx("click")
	repair_ui = Control.new()
	repair_ui.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(repair_ui)
	var shade := ColorRect.new()
	shade.color = Color(0, 0, 0, 0.55)
	shade.size = Vector2(960, 540)
	repair_ui.add_child(shade)
	repair_ui.add_child(UI.panel(Rect2(280, 170, 400, 170), "ui_panel", 8))
	var t := UI.label("Réparation — machine n°%d" % (m.idx + 1), 2, UI.GOLD)
	t.position = Vector2(300, 186)
	repair_ui.add_child(t)
	var h := UI.label("Arrête l'aiguille dans la zone verte.\nE, Espace ou clic.", 1, UI.CREAM)
	h.position = Vector2(300, 216)
	repair_ui.add_child(h)
	repair_ui.add_child(UI.nine("ui_bar_back", Rect2(310, 262, 340, 26), 3))
	var zw := randf_range(46, 64)
	var zx := randf_range(20, repair_w - zw - 10)
	repair_zone = ColorRect.new()
	repair_zone.color = Color("3fae66")
	repair_zone.position = Vector2(320 + zx, 266)
	repair_zone.size = Vector2(zw, 18)
	repair_ui.add_child(repair_zone)
	repair_needle = ColorRect.new()
	repair_needle.color = UI.GOLD_L
	repair_needle.size = Vector2(4, 24)
	repair_ui.add_child(repair_needle)
	var cancel := UI.button("Laisser", "red", Vector2(100, 30))
	cancel.position = Vector2(290 + 300, 300)
	cancel.pressed.connect(_close_repair)
	repair_ui.add_child(cancel)

func _update_repair(delta: float) -> void:
	repair_t += delta
	var ph := fmod(repair_t * 1.25, 2.0)
	var x := ph if ph < 1.0 else 2.0 - ph
	repair_needle.position = Vector2(320 + x * (repair_w - 4), 263)

func _input(e: InputEvent) -> void:
	if repair_ui == null:
		return
	var hit := false
	if e is InputEventKey and e.pressed and not e.echo and (e.physical_keycode == KEY_E or e.physical_keycode == KEY_SPACE):
		hit = true
	if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT and repair_ui != null:
		var mp := get_viewport().get_mouse_position()
		if not Rect2(590, 300, 100, 30).has_point(mp):
			hit = true
	if e is InputEventKey and e.pressed and e.physical_keycode == KEY_ESCAPE:
		_close_repair()
		return
	if not hit:
		return
	get_viewport().set_input_as_handled()
	var nx := repair_needle.position.x
	var ok := nx + 2 >= repair_zone.position.x and nx + 2 <= repair_zone.position.x + repair_zone.size.x
	if ok:
		g.repair_machine(repair_m)
		_close_repair()
	else:
		UI.sfx("error")
		var tw := create_tween()
		tw.tween_property(repair_ui, "position:x", 6.0, 0.04)
		tw.tween_property(repair_ui, "position:x", -6.0, 0.06)
		tw.tween_property(repair_ui, "position:x", 0.0, 0.04)

func _close_repair() -> void:
	if repair_ui != null:
		repair_ui.queue_free()
		repair_ui = null
	g.minigame_open = false

# ------------------------------------------------------------------ bilan
func show_bilan(b: Dictionary) -> void:
	bilan_open = true
	g.speed = 0
	bilan_ui = Control.new()
	add_child(bilan_ui)
	var shade := ColorRect.new()
	shade.color = Color(0, 0, 0, 0.6)
	shade.size = Vector2(960, 540)
	bilan_ui.add_child(shade)
	bilan_ui.add_child(UI.panel(Rect2(300, 40, 360, 460), "ui_paper", 8))
	var ink := Color("2a1a24")
	var t := UI.label("BILAN — %s %d" % [b["jour"], b["num"]], 2, Color("681630"))
	t.position = Vector2(322, 58)
	bilan_ui.add_child(t)
	var st: Dictionary = b["st"]
	var perdus: int = st["perdus_trop_cher"] + st["perdus_file"] + st["perdus_plein"] + st["perdus_vidage"]
	var rows := [
		["Mises encaissées", Data.money(st["mises"])],
		["Gains versés", "-" + Data.money(st["gains"])],
		["Recettes brutes", Data.money(b["brut"])],
		["Loyer + électricité", "-" + Data.money(b["charges"])],
		["Taxe (12 %)", "-" + Data.money(b["taxe"])],
		["BÉNÉFICE NET", Data.money(b["net"])],
	]
	var y := 96
	for r in rows:
		var big: bool = r[0] == "BÉNÉFICE NET"
		var l := UI.label(r[0], 1, ink)
		l.position = Vector2(326, y)
		bilan_ui.add_child(l)
		var v := UI.label(r[1], 2 if big else 1, (Color("2d7a46") if b["net"] >= 0 else Color("b02a2a")) if big else ink)
		v.position = Vector2(640 - 7 * r[1].length() * (2 if big else 1), y - (2 if big else 0))
		bilan_ui.add_child(v)
		y += 24 if not big else 30
	var sep := ColorRect.new()
	sep.color = Color("b9a47a")
	sep.position = Vector2(326, y + 2)
	sep.size = Vector2(308, 2)
	bilan_ui.add_child(sep)
	y += 14
	var det := "Clients arrivés : %d\nServis : %d     Perdus : %d\n  dont « Trop cher » : %d\n  dont attente : %d\nPannes : %d     Incidents : %d\nFrustrés (≥85 %%) : %d" % [
		st["arrivees"], st["servis"], perdus, st["perdus_trop_cher"], st["perdus_file"], st["pannes"], st["incidents"], st["frustres"]]
	var dl := UI.label(det, 1, ink)
	dl.position = Vector2(326, y)
	bilan_ui.add_child(dl)
	y += 112
	var pl := UI.label("Plaisir moyen du jour : %.1f ★" % (float(st["plaisir"]) / maxf(1.0, float(st["servis"]))), 1, ink)
	pl.position = Vector2(326, y)
	bilan_ui.add_child(pl)
	y += 22
	var cl := UI.label("Trésorerie : %s" % Data.money(b["caisse"]), 2, Color("681630"))
	cl.position = Vector2(326, y)
	bilan_ui.add_child(cl)
	if g.phase == "faillite":
		var f := UI.label("FAILLITE", 3, Color("b02a2a"))
		f.position = Vector2(400, y + 34)
		bilan_ui.add_child(f)
		var bm := UI.button("Retour au menu", "red", Vector2(200, 36))
		bm.position = Vector2(380, 446)
		bm.pressed.connect(func(): g.restart())
		bilan_ui.add_child(bm)
	else:
		var bn := UI.button("Jour suivant", "gold", Vector2(150, 36))
		bn.position = Vector2(318, 446)
		bn.pressed.connect(_next)
		bilan_ui.add_child(bn)
		var bm2 := UI.button("Menu", "red", Vector2(100, 36))
		bm2.position = Vector2(540, 446)
		bm2.pressed.connect(func(): g.restart())
		bilan_ui.add_child(bm2)

func _next() -> void:
	bilan_open = false
	bilan_ui.queue_free()
	g.speed = 1
	g.next_day()
