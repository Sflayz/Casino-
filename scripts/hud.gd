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
var prompt_l: Label
var prompt_bg: NinePatchRect
var prog: PxBar
var sun_icon: TextureRect
var bilan_ui: Control
var money_shown := 5000.0
var modals: Modals
var build_panel: Control
var build_tip: Label
var roue_btn: Button
var build_btns: Dictionary = {}
var month_l: Label
var fonds_l: Label
var prestige_l: Label
var model_btn: Button
var open_btn: Button
var phase_l: Label
var gauge: Control
var gauge_fill: ColorRect
var ob_panel: NinePatchRect
var ob_toggle: Button
var ob_body: Control
var ob_collapsed := false
var insp: Control
var insp_l: Label
var sel_machine = null
var toast_box: VBoxContainer
var toast_seen := 0
var toasts: Array = []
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
	# modales sur leur propre calque, toujours au-dessus du HUD
	var ml := CanvasLayer.new()
	ml.layer = 20
	add_child(ml)
	modals = Modals.new()
	ml.add_child(modals)
	modals.setup(game)
	# --- barre du haut (fine, pleine largeur)
	add_child(UI.panel(Rect2(8, 4, 944, 38), "ui_panel_slim", 8))
	sun_icon = TextureRect.new()
	sun_icon.texture = UI.icon_tex(14)
	sun_icon.position = Vector2(20, 14)
	add_child(sun_icon)
	day_l = UI.label("Lundi", 2, UI.GOLD_L)
	day_l.position = Vector2(44, 8)
	add_child(day_l)
	month_l = UI.label("", 1, UI.DIM)
	month_l.position = Vector2(44, 27)
	add_child(month_l)
	clock_l = UI.label("09:30", 2, UI.CREAM)
	clock_l.position = Vector2(176, 12)
	add_child(clock_l)
	fast_l = UI.label("salle vide : temps accéléré", 1, UI.CYAN)
	fast_l.position = Vector2(176, 28)
	add_child(fast_l)
	var coin := TextureRect.new()
	coin.texture = UI.icon_tex(6)
	coin.position = Vector2(340, 12)
	add_child(coin)
	money_l = UI.label("5 000 €", 2, UI.GOLD_L)
	money_l.position = Vector2(362, 7)
	add_child(money_l)
	# jauge de fonds de roulement : vert au-dessus du seuil, orange dessous, rouge critique
	gauge = Control.new()
	gauge.position = Vector2(362, 28)
	gauge.size = Vector2(120, 8)
	gauge.mouse_filter = Control.MOUSE_FILTER_STOP
	gauge.tooltip_text = "Fonds de roulement : réserve de sécurité (1 500 €).\nSous ce seuil : orange. Sous la moitié : rouge, le prêt d'urgence guette."
	add_child(gauge)
	var gback := ColorRect.new()
	gback.color = Color("1c1222")
	gback.size = Vector2(120, 8)
	gback.mouse_filter = Control.MOUSE_FILTER_IGNORE
	gauge.add_child(gback)
	gauge_fill = ColorRect.new()
	gauge_fill.size = Vector2(60, 6)
	gauge_fill.position = Vector2(1, 1)
	gauge_fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	gauge.add_child(gauge_fill)
	var mk := ColorRect.new()
	mk.color = UI.CREAM
	mk.size = Vector2(1, 8)
	mk.position = Vector2(40, 0)
	mk.mouse_filter = Control.MOUSE_FILTER_IGNORE
	gauge.add_child(mk)
	fonds_l = UI.label("", 1, UI.DIM)
	fonds_l.position = Vector2(488, 27)
	add_child(fonds_l)
	stars = StarBar.new()
	stars.position = Vector2(566, 14)
	add_child(stars)
	rating_l = UI.label("", 1, UI.DIM)
	rating_l.position = Vector2(640, 10)
	add_child(rating_l)
	prestige_l = UI.label("", 1, UI.DIM)
	prestige_l.position = Vector2(566, 27)
	add_child(prestige_l)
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
	# --- widget Objectifs flottant (haut droite), repliable
	ob_box = Control.new()
	add_child(ob_box)
	ob_panel = UI.panel(Rect2(752, 48, 200, 118), "ui_panel_slim", 8)
	ob_panel.modulate = Color(1, 1, 1, 0.9)
	ob_box.add_child(ob_panel)
	var t4 := UI.label("OBJECTIFS", 1, UI.GOLD)
	t4.position = Vector2(764, 57)
	ob_box.add_child(t4)
	ob_toggle = UI.small_button("-", "gold", Vector2(22, 18))
	ob_toggle.position = Vector2(922, 52)
	ob_toggle.pressed.connect(func(): ob_collapsed = not ob_collapsed)
	ob_box.add_child(ob_toggle)
	ob_body = Control.new()
	ob_box.add_child(ob_body)
	for i in 4:
		var d := ColorRect.new()
		d.size = Vector2(9, 9)
		d.position = Vector2(764, 78 + i * 18)
		d.color = Color("3a2a34")
		ob_body.add_child(d)
		var l := UI.label("", 1, UI.CREAM)
		l.position = Vector2(780, 77 + i * 18)
		ob_body.add_child(l)
		ob_rows.append({"box": d, "l": l})
	ob_hint = UI.label("Rappels : oui", 1, UI.CYAN)
	ob_hint.position = Vector2(764, 150)
	ob_hint.mouse_filter = Control.MOUSE_FILTER_STOP
	ob_hint.gui_input.connect(func(e):
		if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
			GameManager.settings["rappels"] = not GameManager.settings.get("rappels", true))
	ob_body.add_child(ob_hint)
	# --- panneau Construction (flottant à droite)
	build_panel = Control.new()
	build_panel.visible = false
	add_child(build_panel)
	build_panel.add_child(UI.panel(Rect2(744, 48, 208, 432), "ui_panel", 8))
	var bt := UI.label("CONSTRUIRE", 2, UI.GOLD)
	bt.position = Vector2(760, 60)
	build_panel.add_child(bt)
	var entries := [["machine", "Machine Rouillée", "350 €"], ["pause", "Salle de Pause", "1 200 €"], ["atm", "Distributeur", "1 200 €"], ["bar", "Bar", "3 000 €"], ["wheel", "Roue", "2 500 €"], ["table", "Blackjack", "3 500 €"], ["roul", "Roulette", "7 500 €"], ["pok", "Poker", "5 000 €"], ["derby", "Derby Rétro", "8 500 €"], ["bin", "Poubelle", "120 €"], ["plante", "Plante +5 pts", "150 €"], ["statue", "Statue +15 pts", "600 €"], ["poste", "Poste surveillance", "1 500 €"], ["camera", "Caméra (rayon 6)", "600 €"], ["hotel", "Hôtel (mur gauche)", "10 000 €"]]
	var by := 92
	for en in entries:
		var b := UI.small_button("%s  %s" % [en[1], en[2]], "gold", Vector2(176, 24))
		b.position = Vector2(760, by)
		var key: String = en[0]
		b.pressed.connect(func(): g.builder.set_tool("place", key))
		build_panel.add_child(b)
		build_btns[key] = b
		by += 28
	model_btn = UI.small_button("Modèle ▸", "gold", Vector2(176, 24))
	model_btn.position = Vector2(760, by)
	model_btn.pressed.connect(_cycle_model)
	build_panel.add_child(model_btn)
	by += 28
	var bmove := UI.small_button("Déplacer (gratuit)", "gold", Vector2(176, 26))
	bmove.position = Vector2(760, by + 4)
	bmove.pressed.connect(func(): g.builder.set_tool("move"))
	build_panel.add_child(bmove)
	var bsell := UI.small_button("Revendre (50 %)", "red", Vector2(176, 26))
	bsell.position = Vector2(760, by + 34)
	bsell.pressed.connect(func(): g.builder.set_tool("sell"))
	build_panel.add_child(bsell)
	build_tip = UI.label("", 1, UI.CREAM)
	build_tip.position = Vector2(760, by + 68)
	build_panel.add_child(build_tip)
	var bdone := UI.small_button("Terminer (Tab)", "gold", Vector2(176, 28))
	bdone.position = Vector2(760, 452)
	bdone.pressed.connect(func(): g.builder.toggle())
	build_panel.add_child(bdone)
	# --- fiche machine (clic sur une machine), à gauche
	insp = Control.new()
	insp.visible = false
	add_child(insp)
	insp.add_child(UI.panel(Rect2(8, 48, 176, 112), "ui_panel_slim", 8))
	insp_l = UI.label("", 1, UI.CREAM)
	insp_l.position = Vector2(20, 58)
	insp.add_child(insp_l)
	var ix := UI.small_button("X", "red", Vector2(22, 18))
	ix.position = Vector2(156, 52)
	ix.pressed.connect(func(): sel_machine = null)
	insp.add_child(ix)
	# --- notifications discrètes (bas gauche), 3 max, 5 s
	toast_box = VBoxContainer.new()
	toast_box.position = Vector2(8, 300)
	toast_box.size = Vector2(184, 188)
	toast_box.alignment = BoxContainer.ALIGNMENT_END
	toast_box.add_theme_constant_override("separation", 4)
	toast_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(toast_box)
	toast_seen = g.log_total
	# --- dock d'actions (bas, centré, flottant)
	var dw := 860
	var dx := (960 - dw) / 2
	add_child(UI.panel(Rect2(dx, 494, dw, 40), "ui_panel_slim", 8))
	var tools := [["Équipe", "F2", 92, 0], ["Finances", "F3", 104, 1], ["Bâtir", "Tab", 92, 2], ["Étapes", "F4", 88, 3], ["Roue", "", 68, 4], ["Aide", "F1", 80, 5], ["Journal", "", 80, 6]]
	var tx := dx + 12
	for tl in tools:
		var nm: String = tl[0]
		var lab: String = nm if tl[1] == "" else "%s %s" % [nm, tl[1]]
		var tb := UI.small_button(lab, "gold", Vector2(tl[2], 26))
		tb.icon = UI.dock_icon(tl[3])
		tb.expand_icon = false
		tb.add_theme_constant_override("icon_max_width", 16)
		tb.position = Vector2(tx, 501)
		tb.pressed.connect(func(): tool_pressed(nm))
		if nm == "Roue":
			roue_btn = tb
		add_child(tb)
		tx += tl[2] + 4
	open_btn = UI.small_button("OUVRIR LES PORTES", "gold", Vector2(184, 28))
	open_btn.position = Vector2(dx + dw - 196, 500)
	open_btn.pressed.connect(func(): g.open_doors())
	add_child(open_btn)
	phase_l = UI.label("", 1, UI.DIM)
	phase_l.position = Vector2(dx + dw - 150, 509)
	add_child(phase_l)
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
	rating_l.text = "%.1f  Note" % avg
	month_l.text = "%s · %s · an %d" % [GameManager.TIER_NAMES[GameManager.tier], TimeManager.month_name(), TimeManager.year()]
	var fonds: float = 1500.0
	fonds_l.text = Data.money(fonds)
	var ratio := clampf(g.money / (fonds * 3.0), 0.0, 1.0)
	gauge_fill.size.x = maxf(1.0, 118.0 * ratio)
	gauge_fill.color = UI.GREEN if g.money >= fonds else (UI.RED if g.money < fonds * 0.5 else Color("f0a040"))
	prestige_l.text = "Prestige : %d pts" % int(PrestigeManager.points)
	for i in 4:
		speed_btns[i].disabled = false
		speed_btns[i].modulate = Color(1, 1, 1) if [0, 1, 2, 4][i] == g.speed else Color(0.72, 0.66, 0.6)
	_update_toasts(delta)
	_update_inspector()
	var prep: bool = g.phase == "prep"
	open_btn.visible = prep
	if prep:
		open_btn.modulate = Color(1, 1, 1).lerp(Color(1.25, 1.2, 0.9), 0.5 + 0.5 * sin(Time.get_ticks_msec() / 260.0))
	phase_l.visible = not prep
	phase_l.text = "OUVERT" if g.phase == "play" else ("FERMETURE" if g.phase == "closing" else "")
	phase_l.add_theme_color_override("font_color", UI.GREEN if g.phase == "play" else Color("f0a040"))
	if build_panel.visible:
		var bd: Builder = g.builder
		var tips := {"move": "Clic : saisir un objet,\nclic : le poser (gratuit).\nClic droit / Échap : annuler.", "sell": "Clic sur un objet :\nrevente à 50 %.", "place": "Clic : poser.\nVert = valide, rouge =\nbloque le passage ou\noccupé."}
		build_tip.text = tips[bd.tool]
		g.speed = 0
	_update_ob(delta)
	_update_prompt()
	_update_card()

func _update_ob(delta: float) -> void:
	var ob: Onboarding = g.ob
	ob_box.visible = ob.active and not build_panel.visible
	if not ob.active:
		return
	ob_body.visible = not ob_collapsed
	ob_panel.size.y = 28.0 if ob_collapsed else 118.0
	ob_toggle.text = "+" if ob_collapsed else "-"
	for i in 4:
		var d: bool = ob.done(i)
		ob_rows[i]["box"].color = UI.GREEN if d else Color("3a2a34")
		ob_rows[i]["l"].text = ob.label(i)
		ob_rows[i]["l"].add_theme_color_override("font_color", UI.DIM if d else UI.CREAM)
	ob_hint.text = "Rappels : " + ("oui" if GameManager.settings.get("rappels", true) else "non") + " (clic)"
	if ob.all_done():
		if ob.done_t < 0.0:
			ob.done_t = 0.0
			g.msg("Checklist terminée : le Taudis est à toi.", UI.GOLD_L)
		ob.done_t += delta
		if ob.done_t > 8.0:
			ob.active = false

func _update_toasts(delta: float) -> void:
	while toast_seen < g.log_total:
		var idx: int = g.log_lines.size() - (g.log_total - toast_seen)
		toast_seen += 1
		if idx < 0:
			continue
		var e: Dictionary = g.log_lines[idx]
		var pc := PanelContainer.new()
		pc.add_theme_stylebox_override("panel", UI.panel_box("ui_panel_slim", 5))
		pc.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var l := UI.label(e["txt"], 1, e["col"])
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.custom_minimum_size.x = 150
		pc.add_child(l)
		toast_box.add_child(pc)
		toasts.append({"n": pc, "t": 5.0})
		while toasts.size() > 3:
			var old = toasts.pop_front()
			old["n"].queue_free()
	for tt in toasts.duplicate():
		tt["t"] -= delta
		tt["n"].modulate.a = clampf(tt["t"] / 0.8, 0.0, 1.0) * 0.95
		if tt["t"] <= 0.0:
			tt["n"].queue_free()
			toasts.erase(tt)

func _update_inspector() -> void:
	var m = sel_machine
	var ok: bool = m != null and is_instance_valid(m) and m.owned and not bilan_open and not g.minigame_open
	insp.visible = ok
	if not ok:
		return
	var st := "libre"
	if m.state == "broken":
		st = "EN PANNE"
	elif m.occupant != null:
		st = "en jeu"
	var txt := "MACHINE n°%d\n%s\n\nÉtat : %s\nMise min : %d €\nRTP : %d %%\n" % [m.idx + 1, Models.nom(m.model), st, int(Data.g("machines.mise_min")), int(round((float(Models.info(m.model)["rtp"]) + float(Data.g("machines.rtp")) - float(Data.g("machines.rtp_ref"))) * 100.0))]
	if m.occupant != null:
		txt += "Mise : %d €" % int(m.occupant.pend_mise)
	if not m.history.is_empty():
		var h: Dictionary = m.history[m.history.size() - 1]
		var d: float = h["gain"] - h["mise"]
		txt += "\nDernier tour : %s%d €" % ["+" if d > 0 else "", int(d)]
	insp_l.text = txt

func _unhandled_machine_click(e: InputEvent) -> void:
	if not (e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT):
		return
	if g.builder != null and g.builder.active:
		return
	var mp: Vector2 = get_viewport().get_mouse_position()
	if mp.y < 44 or mp.y > 492 or (insp.visible and Rect2(8, 48, 176, 112).has_point(mp)):
		return
	var w: Vector2 = g.screen_to_world(mp)
	for m in g.machines:
		if m.owned and Rect2(m.position + Vector2(-16, -40), Vector2(32, 44)).has_point(w):
			sel_machine = m
			return
	sel_machine = null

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
	p.x = clampf(p.x, 8, 952 - w)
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
	if mp.y < 44 or mp.y > 492:
		return null
	var w: Vector2 = g.screen_to_world(mp)
	var best = null
	var bd := 18.0
	for c in g.clients:
		if c.state != Client.S.PLAY and c.state != Client.S.TO_MACHINE and c.state != Client.S.QUEUE and c.state != Client.S.LOBBY and c.state != Client.S.BAR and c.state != Client.S.WHEEL and c.state != Client.S.TABLE:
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
	card.position = Vector2(clampf(mp.x + 16, 8, 952 - 176), clampf(mp.y + 12, 48, 490 - 128))

func _cycle_model() -> void:
	var av: Array = Models.available(GameManager.tier)
	var i: int = av.find(g.builder.model_sel)
	g.builder.model_sel = av[(i + 1) % av.size()]
	UI.sfx("click")
	_refresh_model_btn()
	g.builder.set_tool("place", "machine")

func _refresh_model_btn() -> void:
	var av: Array = Models.available(GameManager.tier)
	if not av.has(g.builder.model_sel):
		g.builder.model_sel = "rouillee"
	var id: String = g.builder.model_sel
	build_btns["machine"].text = "%s  %s" % [Models.nom(id), Data.money(Models.price(id))]
	model_btn.text = "Modèle ▸ (%d dispo)" % av.size()

func set_build_mode(on: bool) -> void:
	if build_btns.has("machine") and model_btn != null:
		_refresh_model_btn()
	if build_btns.has("atm"):
		var unlocked: bool = GameManager.tier >= 1
		build_btns["atm"].disabled = not unlocked
		build_btns["atm"].text = "Distributeur  1 200 €" if unlocked else "Distributeur (palier 1)"
	for kk in ["poste", "camera", "hotel"]:
		if build_btns.has(kk):
			build_btns[kk].disabled = GameManager.tier < 2
	if build_btns.has("derby"):
		var du: bool = GameManager.tier >= 2
		build_btns["derby"].disabled = not du
		build_btns["derby"].text = "Derby  8 500 €" if du else "Derby (palier 2)"
	if build_btns.has("pok"):
		var pu: bool = GameManager.tier >= 2
		build_btns["pok"].disabled = not pu
		build_btns["pok"].text = "Poker  5 000 €" if pu else "Poker (palier 2)"
	if build_btns.has("roul"):
		var ru: bool = GameManager.tier >= 2
		build_btns["roul"].disabled = not ru
		build_btns["roul"].text = "Roulette  7 500 €" if ru else "Roulette (palier 2)"
	if build_btns.has("table"):
		var tu: bool = GameManager.tier >= 1
		build_btns["table"].disabled = not tu
		build_btns["table"].text = "Blackjack  3 500 €" if tu else "Blackjack (palier 1)"
	if build_btns.has("wheel"):
		var wu: bool = GameManager.tier >= 1
		build_btns["wheel"].disabled = not wu
		build_btns["wheel"].text = "Roue  2 500 €" if wu else "Roue (palier 1)"
	if build_btns.has("bar"):
		var bu: bool = GameManager.tier >= 1
		build_btns["bar"].disabled = not bu
		build_btns["bar"].text = "Bar  3 000 €" if bu else "Bar (palier 1)"
	build_panel.visible = on

func tool_pressed(nm: String) -> void:
	if bilan_open:
		return
	match nm:
		"Équipe": modals.open_staff()
		"Aide": modals.open_help()
		"Finances": modals.open_finances()
		"Bâtir": g.builder.toggle()
		"Journal": modals.open_log()
		"Étapes": modals.open_roadmap()
		"Roue": modals.open_wheel()

# ------------------------------------------------------------------ mini-jeux
func open_repair(m) -> void:
	modals.open_repair(m)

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
		["Gains versés", ("-" if st["gains"] > 0.0 else "") + Data.money(st["gains"])],
		["Recettes brutes", Data.money(b["brut"])],
		["Loyer + élec. (provision)", "-" + Data.money(b["charges"])],
		["Salaires", ("-" if b["salaires"] > 0.0 else "") + Data.money(b["salaires"])],
		["Taxe 12 %", "le dimanche"],
		["BÉNÉFICE DU JOUR", Data.money(b["net_avant_taxe"])],
	]
	var y := 96
	for r in rows:
		var big: bool = r[0] == "BÉNÉFICE DU JOUR"
		var l := UI.label(r[0], 1, ink)
		l.position = Vector2(326, y)
		bilan_ui.add_child(l)
		var v := UI.label(r[1], 2 if big else 1, (Color("2d7a46") if b["net_avant_taxe"] >= 0 else Color("b02a2a")) if big else ink)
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
	if b.get("dette", 0.0) > 0.0:
		var dt := UI.label("Dette : %s" % Data.money(b["dette"]), 1, Color("b02a2a"))
		dt.position = Vector2(326, y + 24)
		bilan_ui.add_child(dt)
	if not b["mensuel"].is_empty():
		_monthly_ticket(b["mensuel"])
	if g.phase == "faillite":
		var f := UI.label("FAILLITE", 3, Color("b02a2a"))
		f.position = Vector2(400, y + 34)
		bilan_ui.add_child(f)
		var why := UI.label(EconomyManager.gameover_reason, 1, Color("b02a2a"))
		why.position = Vector2(326, y + 62)
		bilan_ui.add_child(why)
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

func _monthly_ticket(m: Dictionary) -> void:
	var ink := Color("2a1a24")
	bilan_ui.add_child(UI.panel(Rect2(676, 90, 250, 300), "ui_paper", 8))
	var t := UI.label("BILAN DE %s" % String(m["mois"]).to_upper(), 1, Color("681630"))
	t.position = Vector2(692, 106)
	bilan_ui.add_child(t)
	var rows := [
		["Recettes (Slots)", Data.money(m["brut"])],
		["Salaires", "-" + Data.money(m["salaires"])],
		["Loyer", "-" + Data.money(m["loyer"])],
		["Électricité", "-" + Data.money(m["elec"])],
		["Taxe 12 %", "-" + Data.money(m["taxe"])],
		["NET DU MOIS", Data.money(m["net"])],
	]
	var y := 136
	for r in rows:
		var l := UI.label(r[0], 1, ink)
		l.position = Vector2(692, y)
		bilan_ui.add_child(l)
		var col: Color = ink
		if r[0] == "NET DU MOIS":
			col = Color("2d7a46") if m["net"] >= 0 else Color("b02a2a")
		var v := UI.label(r[1], 1, col)
		v.position = Vector2(910 - 7 * r[1].length(), y)
		bilan_ui.add_child(v)
		y += 26
	var vs := UI.label("Vance Palace : aucun duel\npour l'instant.", 1, Color("7a6a50"))
	vs.position = Vector2(692, y + 14)
	bilan_ui.add_child(vs)

func _next() -> void:
	bilan_open = false
	bilan_ui.queue_free()
	g.speed = 1
	g.next_day()

func _input(e: InputEvent) -> void:
	if not bilan_open and not g.minigame_open:
		_unhandled_machine_click(e)
	if e is InputEventKey and e.pressed and not e.echo and not g.minigame_open and not bilan_open:
		match e.physical_keycode:
			KEY_F1: modals.open_help()
			KEY_F2: modals.open_staff()
			KEY_F3: tool_pressed("Finances")
			KEY_F4: modals.open_roadmap()
			KEY_ESCAPE:
				if not (g.builder != null and g.builder.active):
					modals.open_menu()
			KEY_TAB: tool_pressed("Bâtir")
