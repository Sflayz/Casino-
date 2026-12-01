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
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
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

# ------------------------------------------------------------------ cadre standard des modales (conteneurs Godot, zéro position en pixels)
# Fond assombri cliquable (ferme), panneau centré (max 85 % de l'écran), en-tête fixe + X, corps défilant.
func _frame(title: String, w: int, h: int, closable := true) -> VBoxContainer:
	if ui != null:
		ui.queue_free()
		ui = null
	g.minigame_open = true
	ui = Control.new()
	ui.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ui.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(ui)
	var shade := ColorRect.new()
	shade.color = Color(0, 0, 0, 0.6)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shade.mouse_filter = Control.MOUSE_FILTER_STOP
	if closable:
		shade.gui_input.connect(func(e):
			if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
				close())
	ui.add_child(shade)
	var cc := CenterContainer.new()
	cc.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	cc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui.add_child(cc)
	var pc := PanelContainer.new()
	pc.add_theme_stylebox_override("panel", UI.panel_box("ui_panel", 14))
	pc.custom_minimum_size = Vector2(minf(w, 816.0), minf(h, 459.0))
	cc.add_child(pc)
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 8)
	pc.add_child(vb)
	var hd := HBoxContainer.new()
	vb.add_child(hd)
	var tl := UI.label(title, 2, UI.GOLD)
	tl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hd.add_child(tl)
	if closable:
		var x := UI.small_button("X", "red", Vector2(28, 24))
		x.pressed.connect(close)
		hd.add_child(x)
	var line := ColorRect.new()
	line.color = UI.GOLD
	line.custom_minimum_size = Vector2(0, 1)
	vb.add_child(line)
	var sc := ScrollContainer.new()
	sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	vb.add_child(sc)
	var body := VBoxContainer.new()
	body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body.add_theme_constant_override("separation", 6)
	sc.add_child(body)
	return body

func _kv(parent: Control, k: String, v: String, col: Color = UI.CREAM, kw := 190) -> void:
	var h := HBoxContainer.new()
	parent.add_child(h)
	var a := UI.label(k, 1, UI.DIM)
	a.custom_minimum_size.x = kw
	h.add_child(a)
	var b := UI.label(v, 1, col)
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	h.add_child(b)

func _sec(parent: Control, text: String) -> void:
	var sp := Control.new()
	sp.custom_minimum_size = Vector2(0, 4)
	parent.add_child(sp)
	var l := UI.label(text, 1, UI.GOLD)
	parent.add_child(l)
	var line := ColorRect.new()
	line.color = Color("5a4630")
	line.custom_minimum_size = Vector2(0, 1)
	parent.add_child(line)

func _note(parent: Control, text: String, col: Color = UI.DIM) -> Label:
	var l := UI.label(text, 1, col)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	parent.add_child(l)
	return l

func _hbox(parent: Control, sep := 8) -> HBoxContainer:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", sep)
	parent.add_child(h)
	return h

func _btn(parent: Control, text: String, kind := "gold", w := 0, on = null) -> Button:
	var b := UI.small_button(text, kind, Vector2(w, 26))
	if on != null:
		b.pressed.connect(on)
	parent.add_child(b)
	return b

# ------------------------------------------------------------------ aide
func open_help() -> void:
	if g.minigame_open:
		return
	kind = "help"
	var body := _frame("Aide", 640, 360)
	_sec(body, "DÉPLACEMENT ET ACTIONS")
	_note(body, "ZQSD / flèches : se déplacer      E : agir\nCaisse : taper E = 3 boutons (risqué), maintenir E = sûr\nFlaques : maintenir E 1,5 s      Machine en panne : E\nClient rouge (85 %+) : E pour le calmer", UI.CREAM)
	_sec(body, "TEMPS ET VUE")
	_note(body, "Espace / P : pause      1 2 3 4 : pause, x1, x2, x4\nMolette : zoom salle entière / x2      Clic sur une machine : fiche", UI.CREAM)
	_sec(body, "RACCOURCIS")
	_note(body, "F1 Aide  F2 Équipe  F3 Finances  F4 Étapes  Tab Bâtir      Échap : fermer / pause", UI.CREAM)

# ------------------------------------------------------------------ équipe (recrutement, planning, formation)
func open_staff() -> void:
	if g.minigame_open:
		return
	kind = "staff"
	if GameManager.settings.get("slow_on_minigame", true) and g.speed > 1:
		prev_speed = g.speed
		g.speed = 1
	_staff_build()

func _staff_build() -> void:
	var body := _frame("Équipe", 800, 459)
	_note(body, "Salaires : %s / jour      Trésorerie : %s" % [Data.money(StaffManager.daily_salaries()), Data.money(g.money)], UI.CREAM)
	var can_train: bool = g.phase == "prep" and (g.day % 7) < 2
	var cols := _hbox(body, 14)
	cols.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var left := VBoxContainer.new()
	left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left.add_theme_constant_override("separation", 6)
	cols.add_child(left)
	var right := VBoxContainer.new()
	right.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right.add_theme_constant_override("separation", 6)
	cols.add_child(right)
	_sec(left, "MON ÉQUIPE")
	if StaffManager.roster.is_empty():
		_note(left, "Personne pour l'instant. Tu fais tout toi-même.")
	for e in StaffManager.roster:
		_staff_card(left, e, false, can_train)
	_sec(right, "CANDIDATS DU JOUR")
	if g.phase != "prep":
		_note(right, "Les entretiens se font avant l'ouverture.")
	else:
		for e in StaffManager.pool:
			_staff_card(right, e, true, false)
	_sec(body, "RÈGLES")
	_note(body, "Embauche = 1,5 x le salaire du jour. Un employé tient 9 h : jour 09:30-18:30, nuit 18:30-03:30. Formation : lundi et mardi, avant l'ouverture ; l'employé est absent le jour suivant.")

func _staff_card(parent: Control, e: Dictionary, hire: bool, can_train: bool) -> void:
	var pc := PanelContainer.new()
	pc.add_theme_stylebox_override("panel", UI.panel_box("ui_panel_slim", 6))
	parent.add_child(pc)
	var row := _hbox(pc, 8)
	var ic := TextureRect.new()
	var at := AtlasTexture.new()
	at.atlas = UI.tex("char_" + StaffManager.ROLES[e["role"]]["look"])
	at.region = Rect2(0, 0, 32, 32)
	ic.texture = at
	ic.custom_minimum_size = Vector2(32, 32)
	ic.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(ic)
	var tr: Dictionary = StaffManager.TRAITS[e["trait"]]
	var info := "%s — %s  Niv.%d\n%s : %s\n%d €/jour" % [e["nom"], StaffManager.ROLES[e["role"]]["nom"], e["niveau"], tr["nom"], tr["desc"], StaffManager.salary(e)]
	if not hire:
		info = "%s — %s  Niv.%d\n%s    Énergie %d %%\n%d €/jour  %s" % [e["nom"], StaffManager.ROLES[e["role"]]["nom"], e["niveau"], tr["nom"], int(e["energie"]), StaffManager.salary(e), "(absent demain)" if e["absent"] > 0 else ""]
	var l := UI.label(info, 1, UI.CREAM)
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size.x = 120
	row.add_child(l)
	var bx := VBoxContainer.new()
	bx.add_theme_constant_override("separation", 4)
	row.add_child(bx)
	if hire:
		var cost := StaffManager.hire_cost(e)
		var b := _btn(bx, "Embaucher %d €" % cost, "gold", 112)
		b.disabled = g.money < cost
		b.pressed.connect(func():
			g.money -= cost
			StaffManager.hire(e)
			g.ob.amelioration = true
			UI.sfx("buy")
			g.msg("%s rejoint l'équipe (%s)." % [e["nom"], StaffManager.ROLES[e["role"]]["nom"]], UI.GOLD_L)
			_staff_build())
	else:
		var r1 := _hbox(bx, 4)
		var wl := UI.label("Ouverture → fermeture", 1, UI.DIM)
		r1.add_child(wl)
		_btn(r1, "Renvoyer", "red", 62, func():
			StaffManager.roster.erase(e)
			g.msg("%s a quitté l'équipe." % e["nom"], UI.DIM)
			_staff_build())
		var tc := StaffManager.train_cost(e)
		var tb := _btn(bx, "Former %d €" % tc, "gold", 116)
		tb.disabled = not can_train or e["niveau"] >= 3 or g.money < tc or e["absent"] > 0
		tb.pressed.connect(func():
			g.money -= tc
			e["niveau"] += 1
			e["absent"] = 1
			UI.sfx("buy")
			g.msg("%s part en formation : niveau %d demain, absent 1 jour." % [e["nom"], e["niveau"]], UI.GOLD_L)
			_staff_build())

# ------------------------------------------------------------------ roue (J6)
func open_wheel() -> void:
	if g.minigame_open:
		return
	kind = "wheel"
	_wheel_build()

func _wheel_build() -> void:
	var body := _frame("Roue de la fortune", 640, 440)
	if g.wheel.is_empty():
		_note(body, "Aucune roue installée. Construis-la (Tab, palier 1, 2 500 €), puis règle ses 12 segments ici avant l'ouverture.", UI.CREAM)
		return
	var locked: bool = g.phase != "prep"
	var cfg: Array = GameManager.roue_cfg
	var rtp: float = GameManager.roue_rtp()
	var err: String = GameManager.roue_error()
	var qual := "Arnaque" if rtp < 0.75 else ("Standard / rentable" if rtp < 0.90 else ("Généreuse" if rtp <= 1.05 else "Méga promo"))
	_kv(body, "Ticket", "%d € par tour (3 tours max par client et par jour)" % int(GameManager.roue_ticket()))
	_kv(body, "Indice de Générosité", "%d %% : %s" % [int(round(rtp * 100.0)), qual], UI.RED if err != "" else UI.GREEN)
	_kv(body, "Effet sur l'affluence", "x%.2f" % (GameManager.roue_aff() if err == "" else 1.0))
	if err != "":
		_note(body, err, UI.RED)
	if locked:
		_note(body, "Réglages figés pendant le service (ouverture jusqu'à la fermeture).", UI.DIM)
	_sec(body, "LES 12 SEGMENTS (clic = lot suivant)")
	var allowed: Array = ["perdu", "rejouer", "x2", "x5", "mega"]
	if not g.bar.is_empty():
		allowed.append("boisson")
	var grid := GridContainer.new()
	grid.columns = 4
	grid.add_theme_constant_override("h_separation", 8)
	grid.add_theme_constant_override("v_separation", 6)
	body.add_child(grid)
	for i in 12:
		var idx := i
		var cur: String = cfg[i]
		var kd := "red" if cur == "perdu" else "gold"
		var b := UI.small_button("%d  %s" % [i + 1, GameManager.ROUE_NOMS[cur]], kd, Vector2(140, 26))
		b.disabled = locked
		b.pressed.connect(func():
			var k: int = allowed.find(GameManager.roue_cfg[idx])
			GameManager.roue_cfg[idx] = allowed[(k + 1) % allowed.size()]
			UI.sfx("click")
			_reopen_wheel())
		grid.add_child(b)
	_note(body, "Min 4 gagnants (hors Rejouer), max 6 Perdu, 1 Mega Jackpot (ticket 50 €). Boisson offerte : il faut un Bar. Nuit d'hôtel et Bon Boutique : bâtiments pas encore construits.", UI.DIM)
	_kv(body, "Bilan du jour", "%d tours, encaissé %d €, lots payés %d €" % [int(g.st["roue_tours"]), int(g.st["roue_ca"]), int(g.st["roue_lots"])])

func _reopen_wheel() -> void:
	_wheel_build()

# ------------------------------------------------------------------ feuille de route (paliers)
func open_roadmap() -> void:
	if g.minigame_open:
		return
	kind = "roadmap"
	_roadmap_build()

func _roadmap_build() -> void:
	var body := _frame("Feuille de route", 640, 459)
	var t: int = GameManager.tier
	_kv(body, "Palier actuel", "%d ★ : %s" % [t, GameManager.TIER_NAMES[t]], UI.GOLD_L)
	_sec(body, "REMISE EN ÉTAT DU TAUDIS")
	if GameManager.renovated:
		_note(body, "Faite : enseigne réparée, fuites deux fois plus rares, un peu plus de passage.", UI.GREEN)
	else:
		var price: int = int(Data.g("renovation.prix"))
		_note(body, "Nettoyage et façade : l'enseigne CASINO est réparée, le plafond fuit moins, le quartier te remarque (+5 % de clients).", UI.CREAM)
		var rb := _btn(body, "Lancer la remise en état : %d €" % price, "gold", 260, func():
			g.money -= price
			GameManager.renovated = true
			g.apply_renovation()
			UI.sfx("buy")
			g.msg("Remise en état terminée : le Taudis a meilleure mine.", UI.GOLD_L)
			_roadmap_build())
		rb.disabled = g.money < price or g.phase == "play" or g.phase == "closing"
	_sec(body, "EXTENSION 1 : SALLE 24×12")
	if GameManager.extension >= 1:
		_note(body, "Faite : la salle fait 24×12 tuiles et accueille 10 machines. Loyer +%d €/mois, électricité +%d €/mois." % [int(Data.g("extension1.loyer_plus")), int(Data.g("extension1.electricite_mois"))], UI.GREEN)
	elif t < 1:
		_note(body, "Se débloque au palier 1 (Petit Club) : 5 000 €, 4 emplacements de machines en plus.", UI.DIM)
	else:
		var xp: int = int(Data.g("extension1.prix"))
		_note(body, "La salle passe à 24×12 tuiles (10 machines possibles). Loyer +%d €/mois et électricité +%d €/mois." % [int(Data.g("extension1.loyer_plus")), int(Data.g("extension1.electricite_mois"))], UI.CREAM)
		var xb := _btn(body, "Agrandir la salle : %d €" % xp, "gold", 260, func():
			g.money -= xp
			g.expand_room()
			_roadmap_build())
		xb.disabled = g.money < xp or g.phase != "prep"
	_sec(body, "EXTENSION 2 : SALLE 24×18")
	if GameManager.extension >= 2:
		_note(body, "Faite : la salle fait 24×18 tuiles, 6 emplacements de machines en plus. Loyer +%d €/mois, électricité +%d €/mois." % [int(Data.g("extension2.loyer_plus")), int(Data.g("extension2.electricite_mois"))], UI.GREEN)
	elif t < 2 or GameManager.extension < 1:
		_note(body, "Se débloque au palier 2 (Établissement) après l'Extension 1 : 12 000 €.", UI.DIM)
	else:
		var x2: int = int(Data.g("extension2.prix"))
		_note(body, "La salle passe à 24×18 tuiles, la porte descend. Loyer +%d €/mois et électricité +%d €/mois." % [int(Data.g("extension2.loyer_plus")), int(Data.g("extension2.electricite_mois"))], UI.CREAM)
		var x2b := _btn(body, "Agrandir la salle : %d €" % x2, "gold", 260, func():
			g.money -= x2
			g.expand_room2()
			_roadmap_build())
		x2b.disabled = g.money < x2 or g.phase != "prep"
	_sec(body, "EXTENSION 3 : SALLE 32×24")
	if GameManager.extension >= 3:
		_note(body, "Faite : la salle fait 32×24 tuiles, 8 emplacements de machines en plus. Loyer +%d €/mois, électricité +%d €/mois." % [int(Data.g("extension3.loyer_plus")), int(Data.g("extension3.electricite_mois"))], UI.GREEN)
	elif t < 3 or GameManager.extension < 2:
		_note(body, "Se débloque au palier 3 (Complexe) après l'Extension 2 : 25 000 €.", UI.DIM)
	else:
		var x3: int = int(Data.g("extension3.prix"))
		_note(body, "La salle passe à 32×24 tuiles, la porte descend. Loyer +%d €/mois et électricité +%d €/mois." % [int(Data.g("extension3.loyer_plus")), int(Data.g("extension3.electricite_mois"))], UI.CREAM)
		var x3b := _btn(body, "Agrandir la salle : %d €" % x3, "gold", 260, func():
			g.money -= x3
			g.expand_room3()
			_roadmap_build())
		x3b.disabled = g.money < x3 or g.phase != "prep"
	_sec(body, "HÔTEL STANDARD")
	if not g.has_hotel():
		_note(body, "Palier 2 : ascenseur contre le mur gauche (Bâtir), %d € pour 4 chambres à %d €/nuit. Réservé aux Habitués." % [int(Data.g("deco.hotel.prix")), int(Data.g("hotel.tarif"))], UI.DIM)
	else:
		_kv(body, "Chambres", "%d (%d occupées cette nuit)   nuitées du jour : %d €" % [GameManager.hotel_rooms, g.hotel_book.size(), int(g.st["hotel_rev"])])
		var hmax: int = int(Data.g("hotel.chambres_max"))
		if GameManager.hotel_rooms < hmax:
			var hp: int = int(Data.g("hotel.prix_chambre"))
			var hb := _btn(body, "Chambre supplémentaire : %d €" % hp, "gold", 260, func():
				g.money -= hp
				GameManager.hotel_rooms += 1
				UI.sfx("buy")
				_roadmap_build())
			hb.disabled = g.money < hp or g.phase != "prep"
	_sec(body, "DÉCORATION : SOLS ET MURS")
	if t < 1:
		_note(body, "Se débloque au palier 1 (Petit Club). Chaque niveau relève le Prestige.", UI.DIM)
	else:
		for kind in ["sols", "murs"]:
			var lv: int = GameManager.sol if kind == "sols" else GameManager.mur
			var noms: Array = Data.g("deco.%s.noms" % kind)
			_kv(body, "Sol" if kind == "sols" else "Murs", String(noms[lv]), UI.GOLD_L, 60)
			if lv < 3:
				var rk := "sols" if kind == "sols" else "murs"
				var cost: int = int(g.revet_cost(rk))
				var rb2 := _btn(body, "%s : %d €" % [noms[lv + 1], cost], "gold", 260, func():
					g.buy_revet(rk)
					_roadmap_build())
				rb2.disabled = g.money < cost or g.phase != "prep"
	if t < 4:
		_sec(body, "POUR PASSER À : %s" % String(GameManager.TIER_NAMES[t + 1]).to_upper())
		var rq: Array = Roadmap.reqs(g)
		if rq.is_empty():
			_note(body, "Conditions à définir avec le contenu du jalon suivant.")
		for r in rq:
			_kv(body, "OK" if r["ok"] else "à faire", r["txt"], UI.GREEN if r["ok"] else UI.CREAM, 60)
		if t <= 2:
			var go := _btn(body, "Passer au %s" % GameManager.TIER_NAMES[t + 1], "gold", 220, func():
				Roadmap.advance(g)
				_roadmap_build())
			go.disabled = not Roadmap.can_advance(g)
		_sec(body, "CE QUE ÇA DÉBLOQUE")
		for u in Roadmap.unlocks(t + 1):
			_kv(body, "dispo" if u[1] else "bientôt", u[0], UI.CREAM if u[1] else UI.DIM, 60)
	else:
		_note(body, "Palier maximum atteint.")

# ------------------------------------------------------------------ journal (historique des notifications)
func open_log() -> void:
	if g.minigame_open:
		return
	kind = "log"
	var body := _frame("Journal", 560, 400)
	if g.log_lines.is_empty():
		_note(body, "Rien à signaler.")
	for i in range(g.log_lines.size() - 1, -1, -1):
		var e: Dictionary = g.log_lines[i]
		var h := _hbox(body, 10)
		var t := UI.label(e["t"], 1, UI.DIM)
		t.custom_minimum_size.x = 40
		t.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
		h.add_child(t)
		var l := UI.label(e["txt"], 1, e["col"])
		l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		h.add_child(l)

# ------------------------------------------------------------------ réparation
func open_repair(m) -> void:
	if g.minigame_open:
		return
	kind = "repair"
	m_ref = m
	hits = 0
	t = 0.0
	lock_t = 0.0
	_begin("Réparation — le Derby" if m is Derby else ("Réparation — machine n°%d" % (m.idx + 1)), 190)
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
	var body := _frame("Pause", 420, 370)
	var can_save: bool = g.phase == "prep" or g.phase == "bilan"
	_btn(body, "Reprendre", "red", 0, close)
	_sec(body, "SAUVEGARDE")
	for s in ["1", "2", "3"]:
		var mt := SaveManager.meta(s)
		var lab := "Emplacement %s" % s
		if not mt.is_empty():
			lab += "  (jour %d)" % mt["jour"]
		var slot: String = s
		var b := _btn(body, lab, "gold", 0, func():
			var ok := SaveManager.save(slot, g, g.phase == "bilan")
			_menu_build("Sauvegardé dans l'emplacement %s." % slot if ok else "Échec de la sauvegarde."))
		b.disabled = not can_save
	_note(body, note if note != "" else ("Sauvegarde possible avant l'ouverture et au bilan." if not can_save else "La sauvegarde auto se fait à chaque bilan."))
	_sec(body, "JEU")
	_btn(body, "Options", "gold", 0, _menu_options)
	_btn(body, "Quitter vers le menu", "red", 0, func():
		close()
		g.restart())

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
	var em := EconomyManager
	var has_atm: bool = g.atms.size() > 0 or GameManager.tier >= 1
	var body := _frame("Finances", 680, 459)
	_sec(body, "TRÉSORERIE")
	_kv(body, "Trésorerie", "%d €" % int(g.money), UI.GOLD_L if g.money >= 1500.0 else UI.RED)
	_kv(body, "Fonds de roulement", "seuil 1 500 €")
	_kv(body, "Dette (prêt d'urgence)", "%d €" % int(em.debt), UI.RED if em.debt > 0.0 else UI.CREAM)
	_kv(body, "Valeur du casino", "%d €" % int(g.casino_value()))
	_kv(body, "Charges (dimanche)", "loyer %d € + élec. %d €" % [int(Data.g("charges.loyer_mois") * GameManager.diff()["couts"]), g.n_owned() * int(Data.g("machines.electricite_mois")) + g.atms.size() * int(Data.g("atm.electricite_mois")) + (int(Data.g("bar.electricite_mois")) if not g.bar.is_empty() else 0)])
	_kv(body, "Taxe sur le bénéfice", "12 % du mois positif")
	if em.debt > 0.0:
		_note(body, "Dette > 50 %% de la valeur (%d €) = faillite." % int(g.casino_value() * 0.5), UI.RED)
		var rb := _hbox(body, 8)
		for a2 in [100, 500, 1000]:
			var amt: int = a2
			var bt := _btn(rb, "Rembourser %d" % amt, "gold", 116, func():
				g.repay(float(amt))
				_fin_build())
			bt.disabled = g.money < 1.0
		if g.phase != "play":
			_btn(rb, "Tout rembourser", "gold", 130, func():
				g.repay(em.debt)
				_fin_build())
	_sec(body, "RÉGLAGES DES MACHINES")
	var edit: bool = g.phase == "prep"
	var mr := _hbox(body, 6)
	var ml := UI.label("Mise minimale", 1, UI.DIM)
	ml.custom_minimum_size.x = 190 - 6
	mr.add_child(ml)
	for o in GameManager.mise_options():
		var ov: float = float(o)
		var mb := _btn(mr, "%d €" % int(ov), "red" if absf(GameManager.mise_min_set - ov) < 0.01 else "gold", 56, func():
			GameManager.mise_min_set = ov
			GameManager.apply_machine_settings()
			_fin_build())
		mb.disabled = not edit
	var rr := _hbox(body, 6)
	var rl := UI.label("RTP des machines", 1, UI.DIM)
	rl.custom_minimum_size.x = 190 - 6
	rr.add_child(rl)
	var rmax: float = float(Data.g("machines.rtp_reglage_max"))
	for stp in [-0.03, -0.02, -0.01, 0.0, 0.01, 0.02, 0.03]:
		var sv: float = stp
		var rb := _btn(rr, "%+d" % int(round(sv * 100.0)) if sv != 0.0 else "0", "red" if absf(GameManager.rtp_adj - sv) < 0.001 else "gold", 36, func():
			GameManager.rtp_adj = sv
			GameManager.apply_machine_settings()
			g._build_table()
			_fin_build())
		rb.disabled = not edit or absf(sv) > rmax + 0.0001
	_note(body, "RTP actuel : %.0f %%. Plus bas = plus de marge mais clients plus frustrés. Réglages modifiables avant l'ouverture. Mise trop haute = clients « trop cher » (perdus)." % (float(Data.g("machines.rtp")) * 100.0))
	_sec(body, "JOURNÉE EN COURS")
	var gains: float = g.st["mises"] - g.st["gains"]
	_kv(body, "Recettes", Data.money(gains), UI.GREEN if gains >= 0.0 else UI.RED)
	_kv(body, "Charges / jour", Data.money((Data.g("charges.loyer_mois") + g.n_owned() * Data.g("machines.electricite_mois")) / Data.g("charges.jours_par_mois")))
	_kv(body, "Pannes / incidents", "%d / %d" % [g.st["pannes"], g.st["incidents"]])
	var perdus: int = g.st["perdus_trop_cher"] + g.st["perdus_file"] + g.st["perdus_plein"] + g.st["perdus_vidage"]
	_kv(body, "Arrivés / servis / perdus", "%d / %d / %d" % [g.st["arrivees"], g.st["servis"], perdus])
	_kv(body, "Perdus « trop cher » / file", "%d / %d" % [g.st["perdus_trop_cher"], g.st["perdus_file"]])
	_sec(body, "AVIS (50 DERNIERS)")
	var cr: Array = PrestigeManager.criteria()
	for i in 4:
		var h := _hbox(body, 8)
		var nl := UI.label(PrestigeManager.NOMS[i], 1, UI.CREAM)
		nl.custom_minimum_size.x = 190
		h.add_child(nl)
		var pb := PxBar.new(150, "ui_bar_gold", 8)
		pb.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		pb.set_value(cr[i] / 5.0)
		h.add_child(pb)
		h.add_child(UI.label("%.1f" % cr[i], 1, UI.DIM))
	if not g.bar.is_empty():
		_sec(body, "BAR")
		var bm := "Barman présent" if g.barman_present() else "FERMÉ : embauche un barman (F2)"
		_kv(body, "État", bm, UI.GREEN if g.barman_present() else UI.RED)
		_kv(body, "Verres servis", "%d   chiffre d'affaires : %d €   marge : %d €" % [g.st["bar_verres"], int(g.st["bar_ca"]), int(g.st["bar_marge"])])
	if not g.table.is_empty():
		_sec(body, "TABLE DE BLACKJACK")
		var lv: int = g.croupier_level()
		_kv(body, "État", "Croupier niveau %d en poste (avantage %d %%)" % [lv, int(round(float(Data.g("blackjack.edge")[lv - 1]) * 100.0))] if lv > 0 else "FERMÉE : embauche un croupier (F2)", UI.GREEN if lv > 0 else UI.RED)
		_kv(body, "Mains jouées", "%d   gain net du casino : %d €" % [int(g.st["bj_mains"]), int(g.st["bj_net"])])
	if not g.pok.is_empty():
		_sec(body, "POKER TEXAS HOLD'EM")
		var plv: int = g.croupier_level("pok")
		_kv(body, "État", "Croupier niveau %d en poste (rake 7,5 %%, zéro risque)" % plv if plv > 0 else "FERMÉ : embauche un croupier de plus (F2)", UI.GREEN if plv > 0 else UI.RED)
		_kv(body, "Mains jouées", "%d   rake encaissé : %d €" % [int(g.st["pok_mains"]), int(g.st["pok_net"])])
	if g.derby != null:
		_sec(body, "DERBY MÉCANIQUE RÉTRO")
		var dcm: float = g.derby_commission()
		_kv(body, "État", "En panne : technicien ou réparation (F)" if g.derby.state == "broken" else "Ouvert, course toutes les 4 min — commission %d %%" % int(round(dcm * 100.0)), UI.RED if g.derby.state == "broken" else UI.GREEN)
		_kv(body, "Courses pariées", "%d   gain net du casino : %d €" % [int(g.st["derby_courses"]), int(g.st["derby_net"])])
		var dlocked: bool = g.phase == "play" or g.phase == "closing"
		var dr := _hbox(body, 6)
		var dl := UI.label("Commission", 1, UI.DIM)
		dl.custom_minimum_size.x = 190 - 6
		dr.add_child(dl)
		for cv in [0.08, 0.11, 0.13, 0.15]:
			var cvv: float = cv
			var cb := _btn(dr, "%d %%" % int(round(cvv * 100.0)), "red" if absf(dcm - cvv) < 0.001 else "gold", 56, func():
				g.derby_comm = cvv
				_fin_build())
			cb.disabled = dlocked
		_kv(body, "Cotes affichées", "  ".join(Derby.odds(dcm).map(func(x): return "x%s" % str(snappedf(x, 0.1)))))
	if not g.roul.is_empty():
		_sec(body, "ROULETTE EUROPÉENNE")
		var rlv: int = g.croupier_level("roul")
		_kv(body, "État", "Croupier niveau %d en poste (avantage 2,7 %%)" % rlv if rlv > 0 else "FERMÉE : embauche un 2e croupier (F2)", UI.GREEN if rlv > 0 else UI.RED)
		_kv(body, "Tours joués", "%d   gain net du casino : %d €" % [int(g.st["roul_tours"]), int(g.st["roul_net"])])
	if has_atm:
		_sec(body, "DISTRIBUTEUR")
		_kv(body, "Retraits aujourd'hui", "%d  (%d €)   frais encaissés : %d €" % [g.st["atm_retraits"], int(g.st["atm_total"]), int(g.st["atm_frais"])])
		var locked: bool = g.phase == "play" or g.phase == "closing"
		var fr := _hbox(body, 6)
		var fl := UI.label("Frais de retrait", 1, UI.DIM)
		fl.custom_minimum_size.x = 190 - 6
		fr.add_child(fl)
		for f in Data.g("atm.frais"):
			var fv: float = f
			var fb := _btn(fr, "%d %%" % int(round(fv * 100.0)), "red" if absf(GameManager.atm_fee - fv) < 0.001 else "gold", 56, func():
				GameManager.atm_fee = fv
				_fin_build())
			fb.disabled = locked
		var pr := _hbox(body, 8)
		var pl := UI.label("Plafond de retrait", 1, UI.DIM)
		pl.custom_minimum_size.x = 190
		pr.add_child(pl)
		pr.add_child(UI.label("%d €" % int(g.atm_plafond()), 1, UI.CREAM))
		if GameManager.atm_level < 2:
			var cost: int = Data.g("atm.prix_plafond")[GameManager.atm_level]
			var nxt: int = Data.g("atm.plafonds")[GameManager.atm_level + 1]
			var ub := _btn(pr, "Passer à %d € : %d €" % [nxt, cost], "gold", 190, func():
				g.money -= cost
				GameManager.atm_level += 1
				UI.sfx("buy")
				_fin_build())
			ub.disabled = g.money < cost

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
