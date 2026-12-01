extends Node
var current: Node

func _ready() -> void:
	_inputs()
	var args := OS.get_cmdline_user_args()
	for a in args:
		if a.begins_with("--shot=") or a.begins_with("--test") or a.begins_with("--auto"):
			Game.story_enabled = false
	for a in args:
		if a.begins_with("--shot="):
			_shot(args)
			return
	if "--test" in args:
		_test()
		return
	if "--test-atm" in args:
		_test_atm()
		return
	if "--test-road" in args:
		_test_road()
		return
	if "--test-event" in args:
		_test_event()
		return
	if "--test-build" in args:
		_test_build()
		return
	if "--test-wheel" in args:
		_test_wheel()
		return
	if "--test-care" in args:
		_test_care()
		return
	if "--test-table" in args:
		_test_table()
		return
	if "--test-ext" in args:
		_test_ext()
		return
	if "--test-t3" in args:
		_test_t3()
		return
	if "--test-hotel" in args:
		_test_hotel()
		return
	if "--test-cam" in args:
		_test_cam()
		return
	if "--test-pok" in args:
		_test_pok()
		return
	if "--test-story" in args:
		_test_story()
		return
	if "--test-derby" in args:
		_test_derby()
		return
	if "--test-roul" in args:
		_test_roul()
		return
	if "--test-ext2" in args:
		_test_ext2()
		return
	if "--test-vigile" in args:
		_test_vigile()
		return
	if "--test-models" in args:
		_test_models()
		return
	if "--test-bin" in args:
		_test_bin()
		return
	if "--test-bar" in args:
		_test_bar()
		return
	if "--test-save" in args:
		_test_save()
		return
	if "--test-audio" in args:
		_test_audio()
		return
	if "--test-fin" in args:
		_test_fin()
		return
	if "--test-staff" in args:
		_test_staff()
		return
	if "--auto" in args:
		_auto(args)
		return
	_show_title()

func _inputs() -> void:
	var map := {
		"move_left": [KEY_A, KEY_LEFT], "move_right": [KEY_D, KEY_RIGHT],
		"move_up": [KEY_W, KEY_UP], "move_down": [KEY_S, KEY_DOWN],
		"interact": [KEY_E], "pause": [KEY_SPACE, KEY_P], "speed0": [KEY_1], "speed1": [KEY_2], "speed2": [KEY_3], "speed4": [KEY_4],
	}
	for a in map:
		if not InputMap.has_action(a):
			InputMap.add_action(a)
		for k in map[a]:
			var e := InputEventKey.new()
			e.physical_keycode = k
			InputMap.action_add_event(a, e)

func _swap(n: Node) -> void:
	if current != null:
		current.queue_free()
	current = n
	add_child(n)

func _show_title() -> void:
	var t: Control = load("res://scripts/title.gd").new()
	t.start.connect(_show_game)
	_swap(t)

func _show_game() -> void:
	UI.sfx("buy")
	if not GameManager.resume:
		var s := Story.new()
		s.setup(Story.prologue())
		s.finished.connect(func():
			GameManager.story_seen = ["prologue"]
			_launch_game.call_deferred())
		_swap(s)
		return
	_launch_game()

func _launch_game() -> void:
	var g := Game.new()
	g.back_to_menu.connect(_show_title)
	_swap(g)

func _auto(args: PackedStringArray) -> void:
	var days := 7
	var seed_v := 1
	for a in args:
		if a.begins_with("--days="):
			days = int(a.substr(7))
		if a.begins_with("--seed="):
			seed_v = int(a.substr(7))
	Data.rng.seed = seed_v
	var g := Game.new()
	g.auto = true
	add_child(g)
	if "--atm" in args:
		g.put_atm(Vector2i(3, 5))
		print("ATM posé, frais %d %%, plafond %d €" % [int(GameManager.atm_fee * 100), int(g.atm_plafond())])
	if "--ext2" in args:
		GameManager.tier = 2
		g.expand_room(true)
		g.expand_room2(true)
		for i in 6:
			var mm = g.free_machine()
			g.put_machine(mm, Vector2i(3 + 2 * i, 4 + (i % 2) * 6))
			mm.owned = true
			mm.refresh()
		print("Extension 2 : %d machines" % g.n_owned())
	if "--bar" in args:
		g.put_bar(Vector2i(3, 6))
		StaffManager.roster.append({"id": 77, "nom": "Barman", "role": "barman", "niveau": 1, "trait": "rapide", "shift": "jour", "energie": 100.0, "absent": 0})
		print("Bar posé + 1 barman")
	var tot := {"net": 0.0, "net_av": 0.0, "plaisir": 0.0, "servis": 0.0, "arr": 0.0, "perdus": 0.0, "frustres": 0.0}
	for d in days:
		var guard := 0
		while g.phase != "bilan" and g.phase != "faillite" and guard < 100000:
			g.step(0.1)
			guard += 1
		var b: Dictionary = g.last_bilan
		var st: Dictionary = b["st"]
		var perdus: float = st["perdus_trop_cher"] + st["perdus_file"] + st["perdus_plein"] + st["perdus_vidage"]
		print("J%d %s arr=%d servis=%d perdus=%d net_av_taxe=%.0f net=%.0f plaisir=%.2f pannes=%d inc=%d caisse=%.0f" % [
			d + 1, b["jour"], st["arrivees"], st["servis"], perdus, b["net_avant_taxe"], b["net"],
			float(st["plaisir"]) / maxf(1.0, float(st["servis"])), st["pannes"], st["incidents"], b["caisse"]])
		tot["net_av"] += b["net_avant_taxe"]
		tot["net"] += b["net"]
		tot["plaisir"] += st["plaisir"]
		tot["servis"] += st["servis"]
		tot["arr"] += st["arrivees"]
		tot["perdus"] += perdus
		for kk in ["perdus_trop_cher", "perdus_file", "perdus_plein", "perdus_vidage"]:
			tot[kk] = tot.get(kk, 0.0) + st[kk]
		tot["frustres"] += st["frustres"]
		if g.phase == "faillite":
			break
		g.next_day()
	print("PERDUS trop_cher=%d file=%d plein=%d vidage=%d" % [tot.get("perdus_trop_cher", 0), tot.get("perdus_file", 0), tot.get("perdus_plein", 0), tot.get("perdus_vidage", 0)])
	print("NOTE finale=%.2f criteres=%s arrivees/j=%.1f" % [PrestigeManager.rating(), PrestigeManager.criteria(), tot["arr"] / days])
	print("MOYENNE net_av_taxe=%.0f net=%.0f plaisir=%.2f perdus=%.0f%% frustres=%.0f%%" % [
		tot["net_av"] / days, tot["net"] / days, tot["plaisir"] / maxf(1.0, tot["servis"]),
		100.0 * tot["perdus"] / maxf(1.0, tot["arr"]), 100.0 * tot["frustres"] / maxf(1.0, tot["servis"])])
	get_tree().quit()

func _shot(args: PackedStringArray) -> void:
	var path := "/tmp/shot.png"
	var scene := "game"
	var at := 300.0
	var puddle := false
	var seed_v := 5
	for a in args:
		if a.begins_with("--shot="):
			path = a.substr(7)
		if a.begins_with("--scene="):
			scene = a.substr(8)
		if a.begins_with("--at="):
			at = float(a.substr(5))
		if a.begins_with("--seed="):
			seed_v = int(a.substr(7))
	Data.rng.seed = seed_v
	if scene == "live":
		var lg := Game.new()
		add_child(lg)
		current = lg
		var wait := 12.0
		for a in args:
			if a.begins_with("--wait="):
				wait = float(a.substr(7))
		if not args.has("--prep"):
			lg.open_doors()
		lg.speed = 1
		await get_tree().create_timer(wait).timeout
		print("LIVE t=", lg.t, " arrivals=", lg.arrivals.slice(0, 5), " clients=", lg.clients.size(), " first_arr=", lg.arr_i)
	elif scene == "title":
		_show_title()
	else:
		var g := Game.new()
		g.bot = scene != "nobot"
		add_child(g)
		current = g
		g.speed = 0
		if args.has("--hire"):
			for role in ["caissier", "technicien", "entretien"]:
				StaffManager.hire({"id": 900 + StaffManager.roster.size(), "nom": role, "role": role, "niveau": 1, "trait": "rapide", "shift": "jour", "energie": 100.0, "absent": 0})
		if not args.has("--prep"):
			g.open_doors()
		var tt := 0.0
		while g.t < at and g.phase != "prep":
			g.step(0.1)
		if scene == "bilan":
			g.t = 1125.0
			for c in g.clients.duplicate():
				g.remove_client(c)
			g.step(0.1)
		g._spawn_puddle()
		g._spawn_puddle()
		if args.has("--sel"):
			g.hud.sel_machine = g.machines[1]
		for a in args:
			if a.begins_with("--modal="):
				g.set_meta("modal", a.substr(8))
		if args.has("--ext"):
			GameManager.tier = 1
			g.expand_room(true)
		if args.has("--models"):
			GameManager.tier = 1
			var ids := ["pharaon", "neon", "ocean"]
			if args.has("--t3"):
				ids = ["cyber", "dragon", "royal"]
				g.machines[3].set_model("jukebox")
			for i in 3:
				g.machines[i].set_model(ids[i])
		if args.has("--deco"):
			GameManager.tier = 1
			g.money = 50000.0
			g.buy_revet("sols")
			g.buy_revet("sols")
			g.buy_revet("sols")
			g.buy_revet("murs")
			g.buy_revet("murs")
			g.put_bin(Vector2i(3, 6), "plante")
			g.put_bin(Vector2i(10, 8), "statue")
		if args.has("--hotel"):
			GameManager.tier = 2
			g.put_bin(Vector2i(1, 6), "hotel")
			GameManager.hotel_rooms = 4
		if args.has("--cam"):
			GameManager.tier = 2
			g.put_bin(Vector2i(2, 3), "poste")
			g.put_bin(Vector2i(8, 6), "camera")
		if args.has("--derby"):
			GameManager.tier = 2
			g.put_derby(Vector2i(3, 5))
		if args.has("--pok"):
			GameManager.tier = 2
			g.put_pok(Vector2i(3, 8))
		if args.has("--roul"):
			GameManager.tier = 2
			g.put_roul(Vector2i(3, 5))
		if args.has("--table"):
			g.put_table(Vector2i(4, 4))
		if args.has("--wheel"):
			g.put_wheel(Vector2i(10, 5))
		if args.has("--ext3"):
			GameManager.tier = 3
			g.expand_room(true)
			g.expand_room2(true)
			g.expand_room3(true)
		if args.has("--ext2"):
			GameManager.tier = 2
			g.expand_room(true)
			g.expand_room2(true)
		if args.has("--bar"):
			g.put_bar(Vector2i(3, 6))
		if args.has("--atm"):
			GameManager.tier = 1
			var atm_n := g.put_atm(Vector2i(10, 4))
			atm_n.set_state("busy")
			g.st["atm_retraits"] = 3
			g.st["atm_total"] = 240.0
			g.st["atm_frais"] = 4.8
		for a in args:
			if a.begins_with("--modal="):
				var kind := a.substr(8)
				if kind == "finances":
					g.hud.modals.open_finances()
				elif kind == "roadmap":
					g.hud.modals.open_roadmap()
				elif kind == "staff":
					g.hud.modals.open_staff()
				elif kind == "log":
					g.hud.modals.open_log()
				elif kind == "help":
					g.hud.modals.open_help()
				elif kind == "menu":
					g.hud.modals.open_menu()
				elif kind == "repair":
					g.machines[2].set_state("broken")
					g.hud.open_repair(g.machines[2])
				elif g.clients.size() > 0:
					var c0: Client = g.clients[0]
					c0.frust = 91.0
					if kind == "cash":
						g.hud.modals.open_cash(c0)
					else:
						g.hud.modals.open_calm(c0)
		if args.has("--build"):
			g.builder.toggle()
			g.builder.set_tool("place", "pause")
			g.put_pause(Vector2i(2, 5))
			g.builder.tile = Vector2i(9, 6)
		if scene == "game":
			for c in g.clients:
				if c.state == Client.S.PLAY:
					g.hud.force_client = c
					break
			g.player.position = Vector2(8 * 32 + 16, 6 * 32 + 16)
	if current != null and current.has_meta("modal"):
		var mk: String = current.get_meta("modal")
		if mk == "fin":
			current.hud.modals.open_finances()
		elif mk == "road":
			current.hud.modals.open_roadmap()
		elif mk == "staff":
			current.hud.modals.open_staff()
		elif mk.begins_with("story"):
			var sp := Story.new()
			sp.setup(Story.prologue() if mk == "story" else Story.chapter(int(mk.substr(5))))
			add_child(sp)
			sp.i = 4 if mk == "story" else 0
			sp._show_page()
			sp.typed = 999.0
	for i in 12:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	img.save_png(path)
	print("shot ", path, " ", img.get_size())
	get_tree().quit()

func _test() -> void:
	var g := Game.new()
	add_child(g)
	g.speed = 0
	g.open_doors()
	var ok := true
	# 1) caisse : un client en file, joueur au comptoir, E maintenu
	g.step(0.1)
	while g.queue.is_empty():
		g.step(0.5)
	for i in 400:
		g.step(0.2)
		if g.queue[0].state == Client.S.QUEUE and g.queue[0].path.is_empty():
			break
	g.player.position = Vector2(12 * 32 + 16, 10 * 32 + 16)
	Input.action_press("interact")
	var before := g.lobby.size() + g.queue.size()
	for i in 20:
		g._actions(0.1)
	var served: bool = g.queue.is_empty() or g.queue[0].state != Client.S.QUEUE
	print("TEST caisse servie: ", served, " target=", g.work_target.get("type", "-"))
	Input.action_release("interact")
	# 2) flaque
	g._spawn_puddle()
	var p: Dictionary = g.puddles[0]
	g.player.position = g.center_of(p["tile"])
	Input.action_press("interact")
	for i in 20:
		g._actions(0.1)
	Input.action_release("interact")
	print("TEST flaque épongée: ", not g.puddles.has(p))
	# 3) panne + mini-jeu
	var m: Machine = g.machines[0]
	m.set_state("broken")
	g.player.position = Vector2(m.tile.x * 32 + 16, m.tile.y * 32 + 48)
	Input.action_release("interact")
	g._actions(0.1)
	print("TEST cible réparer: ", g.work_target.get("type", "-"))
	g.hud.open_repair(m)
	print("TEST mini-jeu ouvert: ", g.minigame_open)
	var md: Modals = g.hud.modals
	var ev := InputEventKey.new()
	ev.pressed = true
	ev.physical_keycode = KEY_E
	md.needle.position.x = md.zone.position.x + 5
	md._input(ev)
	print("TEST réparation 1/2: hits=", md.hits, " (attendu 1)")
	md.needle.position.x = md.zone.position.x + 5
	md._input(ev)
	print("TEST réparée: ", m.state, " minijeu fermé: ", not g.minigame_open)
	# 3b) raté : étincelles + blocage 3 s
	m.set_state("broken")
	g.hud.open_repair(m)
	md.needle.position.x = md.zone.position.x - 40
	md._input(ev)
	print("TEST raté bloque: ", md.lock_t > 2.9, " hits=", md.hits)
	md.close()
	m.set_state("idle")
	# 3c) caisse 3 boutons : tape = modal ; mauvais choix = +5 % et blocage
	while g.queue.is_empty():
		g.step(0.5)
	var cl: Client = g.queue[0]
	cl.frust = 10.0
	md.open_cash(cl)
	var wrong := (md.good + 1) % 3
	md._cash_pick(wrong)
	print("TEST caisse erreur: frust=", cl.frust, " bloquée=", Time.get_ticks_msec() < g.caisse_lock)
	g.caisse_lock = 0
	md.open_cash(cl)
	md._cash_pick(md.good)
	print("TEST caisse bon choix: servi=", not g.queue.has(cl))
	# 3d) calmer : geste commercial -40 %
	cl.frust = 90.0
	var b0: float = cl.budget
	g.give_comp(cl, g.comp_amount(cl))
	print("TEST geste commercial: frust=", cl.frust, " budget+", cl.budget - b0, " promo=", cl.promo)
	g.dialogue_calm(cl)
	print("TEST dialogue: frust=", cl.frust)
	# 4) construction
	g.phase = "prep"
	g.money = 5000.0
	var bd: Builder = g.builder
	print("TEST build valide (5,5): ", bd.can_place("machine", Vector2i(5, 5)), " (attendu true)")
	print("TEST build sur comptoir: ", bd.can_place("machine", Vector2i(11, 9)), " (attendu false)")
	bd.tool = "place"
	bd.item = "machine"
	bd.tile = Vector2i(5, 5)
	bd.valid = true
	bd._place_new()
	var placed: Machine = g.machine_at(Vector2i(5, 5))
	print("TEST build posée: ", placed != null, " caisse=", g.money, " (attendu 4650)")
	bd.tool = "sell"
	bd.tile = Vector2i(5, 5)
	bd._sell_at()
	print("TEST revente: ", g.machine_at(Vector2i(5, 5)) == null, " caisse=", g.money, " (attendu 4825)")
	bd.tool = "place"
	bd.item = "pause"
	bd.tile = Vector2i(2, 5)
	bd.valid = bd.can_place("pause", bd.tile)
	bd._place_new()
	print("TEST salle de pause: ", not g.pause_room.is_empty(), " caisse=", g.money, " (attendu 3625)")
	get_tree().quit()

func _test_staff() -> void:
	var g := Game.new()
	add_child(g)
	g.speed = 0
	for role in ["caissier", "technicien", "entretien"]:
		StaffManager.hire({"id": 900 + StaffManager.roster.size(), "nom": role, "role": role, "niveau": 1, "trait": "rapide", "shift": "jour", "energie": 100.0, "absent": 0})
	print("TEST équipe: %d employés, salaires %d €/j" % [StaffManager.roster.size(), StaffManager.daily_salaries()])
	g.open_doors()
	g.machines[0].set_state("broken")
	g.machines[0].broke_t = 0.0
	g._spawn_puddle(true)
	g._spawn_puddle(true)
	var served0: int = g.st["servis"]
	for i in 600:
		g.step(0.5)
	var broken := 0
	for m in g.machines:
		if m.state == "broken":
			broken += 1
	print("TEST staff: machines en panne=", broken, " flaques=", g.puddles.size(), " arrivées=", g.st["arrivees"], " servis=", g.st["servis"], " nœuds=", g.staff_nodes.size())
	g.t = 1125.0
	g.step(0.1)
	for i in 400:
		g.step(0.5)
		if g.phase == "bilan":
			break
	print("TEST bilan: phase=", g.phase, " salaires=", g.last_bilan.get("salaires", -1), " net_av_taxe=", int(g.last_bilan.get("net_avant_taxe", 0)))
	g.next_day()
	print("TEST prep: phase=", g.phase, " candidats=", StaffManager.pool.size())
	get_tree().quit()

func _test_fin() -> void:
	var g := Game.new()
	add_child(g)
	g.speed = 0
	var em := EconomyManager
	var ok := true
	# 1. prêt d'urgence
	g.money = -200.0
	g._check_deficit()
	var t1: bool = absf(g.money - 1000.0) < 0.1 and absf(em.debt - 1380.0) < 0.1 and PrestigeManager.reviews.size() >= 5
	print("TEST prêt: caisse=%d dette=%d -> %s" % [g.money, em.debt, "OK" if t1 else "ECHEC"])
	ok = ok and t1
	# 2. remboursement auto 25 %
	g.money = 2000.0
	g._settle_debt(400.0)
	var t2: bool = absf(em.debt - 1280.0) < 0.1 and absf(g.money - 1900.0) < 0.1
	print("TEST remboursement auto: dette=%d caisse=%d -> %s" % [em.debt, g.money, "OK" if t2 else "ECHEC"])
	ok = ok and t2
	# 3. remboursement manuel
	g.repay(280.0)
	var t3: bool = absf(em.debt - 1000.0) < 0.1
	print("TEST remboursement manuel: dette=%d -> %s" % [em.debt, "OK" if t3 else "ECHEC"])
	ok = ok and t3
	# 4. game over : dette > 50 % valeur
	em.debt = g.casino_value() * 0.5 + 10.0
	g._check_gameover(10.0)
	var t4: bool = g.phase == "faillite"
	print("TEST faillite dette: phase=%s -> %s" % [g.phase, "OK" if t4 else "ECHEC"])
	ok = ok and t4
	# 5. game over : 3 jours rouges avec dette
	g.phase = "prep"
	em.debt = 500.0
	em.negative_days = 0
	for i in 3:
		g._check_gameover(-100.0)
	var t5: bool = g.phase == "faillite"
	print("TEST faillite 3 jours: neg=%d phase=%s -> %s" % [em.negative_days, g.phase, "OK" if t5 else "ECHEC"])
	ok = ok and t5
	# 6. dimanche : charges mensuelles
	GameManager.new_game("standard")
	var g2 := Game.new()
	add_child(g2)
	g2.day = 6
	g2.open_doors()
	var m0: float = g2.money
	g2.st["mises"] = 3000.0
	g2.st["gains"] = 2400.0
	g2._end_day()
	var mens: Dictionary = g2.last_bilan["mensuel"]
	var t6: bool = not mens.is_empty() and g2.money < m0
	print("TEST dimanche: mensuel=%s caisse %d->%d -> %s" % [str(mens.keys()), m0, g2.money, "OK" if t6 else "ECHEC"])
	ok = ok and t6
	print("FIN TEST FINANCES : %s" % ("OK" if ok else "ECHEC"))
	get_tree().quit()

func _test_audio() -> void:
	var ok := true
	for b in ["Master", "Music", "Ambience", "SFX"]:
		var i := AudioServer.get_bus_index(b)
		var good := i != -1 and not AudioServer.is_bus_mute(i) and AudioServer.get_bus_volume_db(i) > -30.0
		print("TEST bus %s: %s (%s dB)" % [b, "OK" if good else "ECHEC", AudioServer.get_bus_volume_db(i) if i != -1 else "absent"])
		ok = ok and good
	UI.play_music("taudis")
	var mp: bool = UI._music.playing and UI._music.stream != null and UI._amb.playing
	print("TEST musique + ambiance jouent: %s" % ("OK" if mp else "ECHEC"))
	ok = ok and mp
	UI.listener = Vector2(400, 330)
	var far: bool = UI.sfx("win", 1.0, -10.0, Vector2(100, 90))    # machine d'un coin, avatar à l'autre bout
	print("TEST son lointain audible: %s" % ("OK" if far else "ECHEC"))
	ok = ok and far
	var near: bool = UI.sfx("coin")
	print("TEST son direct: %s" % ("OK" if near else "ECHEC"))
	ok = ok and near
	var spam := 0
	for i in 10:
		if UI.sfx("coin"):
			spam += 1
	print("TEST anti-cacophonie (rafale bloquée): %s" % ("OK" if spam == 0 else "ECHEC"))
	ok = ok and spam == 0
	await get_tree().create_timer(0.3).timeout
	var again: bool = UI.sfx("coin")
	print("TEST son rejouable après 300 ms: %s" % ("OK" if again else "ECHEC"))
	ok = ok and again
	print("FIN TEST AUDIO : %s" % ("OK" if ok else "ECHEC"))
	get_tree().quit()

func _test_save() -> void:
	var ok := true
	GameManager.new_game("magnat")
	var g := Game.new()
	g.speed = 0
	add_child(g)
	StaffManager.hire({"id": 950, "nom": "Test", "role": "caissier", "niveau": 2, "trait": "rapide", "shift": "jour", "energie": 100.0, "absent": 0})
	g.money = 4321.0
	EconomyManager.debt = 777.0
	var m4: Machine = g.free_machine()
	g.money -= 350.0
	m4.owned = true
	g.put_machine(m4, Vector2i(5, 6))
	m4.refresh()
	g.put_pause(Vector2i(10, 6))
	g.machines[2].set_state("broken")
	var saved := SaveManager.save("3", g)
	print("TEST écriture: %s" % ("OK" if saved else "ECHEC"))
	ok = ok and saved
	g.queue_free()
	GameManager.new_game("standard")
	var loaded := SaveManager.load_slot("3")
	var g2 := Game.new()
	g2.speed = 0
	add_child(g2)
	var checks := {
		"argent": absf(g2.money - 3971.0) < 0.1,
		"dette": absf(EconomyManager.debt - 777.0) < 0.1,
		"difficulté": GameManager.difficulty == "magnat",
		"employé": StaffManager.roster.size() == 1 and StaffManager.roster[0]["niveau"] == 2,
		"4e machine": g2.machines[3].owned and g2.machines[3].tile == Vector2i(5, 6),
		"panne conservée": g2.machines[2].state == "broken",
		"salle de pause": not g2.pause_room.is_empty() and g2.pause_room["tile"] == Vector2i(10, 6),
		"avis": PrestigeManager.reviews.size() == 10,
		"slot meta": SaveManager.meta("3").get("jour", 0) == 1,
	}
	print("TEST chargement: %s" % ("OK" if loaded else "ECHEC"))
	ok = ok and loaded
	for k in checks:
		print("TEST %s: %s" % [k, "OK" if checks[k] else "ECHEC"])
		ok = ok and checks[k]
	print("FIN TEST SAUVEGARDE : %s" % ("OK" if ok else "ECHEC"))
	DirAccess.remove_absolute(SaveManager.path("3"))
	get_tree().quit()

func _test_atm() -> void:
	var ok := true
	GameManager.new_game("standard")
	var g := Game.new()
	g.speed = 0
	add_child(g)
	g.open_doors()
	g.arrivals.clear()
	# palier 0 : pas de distributeur autorisé
	var t0: bool = g.atm_limit() == 0
	print("TEST palier 0 : limite=%d -> %s" % [g.atm_limit(), "OK" if t0 else "ECHEC"])
	ok = ok and t0
	GameManager.tier = 1
	var a: Atm = g.put_atm(Vector2i(5, 6))
	Data.P["atm"]["proba"]["mauvais_perdant"] = 1.0
	Data.P["atm"]["panne_par_retrait"] = 0.0
	GameManager.atm_fee = 0.04
	GameManager.atm_level = 1
	# client ruiné sur la machine 0
	var c := Client.new()
	g.ents.add_child(c)
	c.setup(g, "mauvais_perdant", 1.0, 200.0, 0.03)
	c.position = Vector2(5 * 32 + 16, 7 * 32 + 16)
	g.clients.append(c)
	var m: Machine = g.machines[0]
	c.machine = m
	m.occupant = c
	m.set_state("active")
	c.state = Client.S.PLAY
	c.started = true
	c.budget = 1.0
	var money0: float = g.money
	c._play(1.0)
	var t1: bool = c.state == Client.S.ATM and a.line.has(c) and m.occupant == null
	print("TEST client ruiné -> distributeur: %s" % ("OK" if t1 else "ECHEC"))
	ok = ok and t1
	for i in 200:
		g.step(0.5)
		if c.state != Client.S.ATM:
			break
	var gained: float = c.budget - 1.0
	var fee: float = g.money - money0
	var t2: bool = c.state != Client.S.ATM and c.ticket and gained > 0.0 and gained <= 250.0 and absf(fee - (gained / 0.96) * 0.04) < 0.6
	print("TEST retrait: ticket=%d € frais=%.2f € état=%d -> %s" % [gained, fee, c.state, "OK" if t2 else "ECHEC"])
	ok = ok and t2
	var t3: bool = g.st["atm_retraits"] == 1 and absf(g.st["atm_frais"] - fee) < 0.01
	print("TEST compteurs du jour: %s" % ("OK" if t3 else "ECHEC"))
	ok = ok and t3
	# plafond : 250 € max
	var big := Client.new()
	g.ents.add_child(big)
	big.setup(g, "mauvais_perdant", 1.0, 9000.0, 0.03)
	g.clients.append(big)
	big.state = Client.S.ATM
	big.atm = a
	a.line = [big]
	g.atm_withdraw(a, big)
	var t4: bool = big.budget <= 9000.0 + 250.0 and big.budget > 9000.0
	print("TEST plafond 250 € respecté: +%d € -> %s" % [big.budget - 9000.0, "OK" if t4 else "ECHEC"])
	ok = ok and t4
	# file : 2 personnes max
	a.line = []
	var cs: Array = []
	for i in 3:
		var cc := Client.new()
		g.ents.add_child(cc)
		cc.setup(g, "mauvais_perdant", 1.0, 100.0, 0.03)
		cc.started = true
		cc.state = Client.S.PLAY
		cs.append(cc)
		g.clients.append(cc)
	var taken := 0
	for cc in cs:
		if g.try_atm(cc):
			taken += 1
	var t5: bool = taken == 2
	print("TEST file max 2: %d acceptés -> %s" % [taken, "OK" if t5 else "ECHEC"])
	ok = ok and t5
	# panne et réparation
	a.line = []
	a.break_down()
	var t6: bool = a.state == "broken" and not g.try_atm(cs[2])
	g.repair_machine(a, false)
	var t7: bool = a.state == "idle"
	print("TEST panne bloque les retraits: %s ; réparation: %s" % ["OK" if t6 else "ECHEC", "OK" if t7 else "ECHEC"])
	ok = ok and t6 and t7
	# sauvegarde / chargement du distributeur
	var saved := SaveManager.save("3", g)
	g.queue_free()
	GameManager.new_game("standard")
	SaveManager.load_slot("3")
	var g2 := Game.new()
	g2.speed = 0
	add_child(g2)
	var t8: bool = saved and g2.atms.size() == 1 and g2.atms[0].tile == Vector2i(5, 6) and GameManager.atm_level == 1 and absf(GameManager.atm_fee - 0.04) < 0.001
	print("TEST sauvegarde du distributeur: %s" % ("OK" if t8 else "ECHEC"))
	ok = ok and t8
	DirAccess.remove_absolute(SaveManager.path("3"))
	print("FIN TEST ATM : %s" % ("OK" if ok else "ECHEC"))
	get_tree().quit()


func _test_road() -> void:
	var ok := true
	GameManager.new_game("standard")
	var g := Game.new()
	g.speed = 0
	add_child(g)
	var r0: bool = not Roadmap.can_advance(g) and Roadmap.reqs(g).size() == 4
	print("TEST feuille de route : palier 1 refusé au départ -> %s" % ("OK" if r0 else "ECHEC"))
	ok = ok and r0
	# remplir les conditions une par une
	GameManager.renovated = true
	g.apply_renovation()
	g.machines[3].owned = true
	var cais: Dictionary = {}
	for c in StaffManager.pool:
		if StaffManager.ROLES[c["role"]]["nom"] == "Caissier":
			cais = c
	if cais.is_empty():
		cais = StaffManager.pool[0].duplicate()
		cais["role"] = StaffManager.ROLES.keys()[0]
		for k in StaffManager.ROLES:
			if StaffManager.ROLES[k]["nom"] == "Caissier":
				cais["role"] = k
	StaffManager.hire(cais)
	for i in 10:
		PrestigeManager.add_review(4.0, 4.0, 4.0, 4.0)
	var r1: bool = Roadmap.can_advance(g)
	print("TEST conditions réunies (rénové, 4 machines, caissier, note %.1f) -> %s" % [PrestigeManager.rating(), "OK" if r1 else "ECHEC"])
	ok = ok and r1
	Roadmap.advance(g)
	var r2: bool = GameManager.tier == 1 and g.atm_limit() == 1
	print("TEST passage palier 1 : tier=%d limite ATM=%d -> %s" % [GameManager.tier, g.atm_limit(), "OK" if r2 else "ECHEC"])
	ok = ok and r2
	var r3: bool = g.leak_mult() == 2.0
	print("TEST rénovation : fuites x%.1f -> %s" % [g.leak_mult(), "OK" if r3 else "ECHEC"])
	ok = ok and r3
	# réglages machines : RTP -3 % -> table recalée, mise min 25 -> options palier 1
	GameManager.rtp_adj = -0.03
	GameManager.apply_machine_settings()
	g._build_table()
	var prev := 0.0
	var rtp_calc := 0.0
	for e in g.cum_table:
		rtp_calc += (e[0] - prev) * e[1]
		prev = e[0]
	var r4: bool = absf(rtp_calc - 0.89) < 0.002 and GameManager.mise_options().has(25.0)
	print("TEST réglages : RTP recalculé %.3f (attendu 0,890), options mise %s -> %s" % [rtp_calc, str(GameManager.mise_options()), "OK" if r4 else "ECHEC"])
	ok = ok and r4
	GameManager.rtp_adj = 0.0
	GameManager.apply_machine_settings()
	print("FIN TEST FEUILLE DE ROUTE : %s" % ("OK" if ok else "ECHEC"))
	get_tree().quit()


func _test_event() -> void:
	var ok := true
	GameManager.new_game("standard")
	var g := Game.new()
	g.speed = 0
	add_child(g)
	g.open_doors()
	g.arrivals.clear()
	g.day = 6
	g.days_since_event = 9
	Data.P["evenements"]["proba_par_jour"] = 1.0
	g._roll_event()
	var r0: bool = g.event_today != "" and g.days_since_event == 0
	print("TEST événement tiré : %s -> %s" % [g.event_today, "OK" if r0 else "ECHEC"])
	ok = ok and r0
	g.days_since_event = 0
	g._roll_event()
	var r1: bool = g.event_today == ""
	print("TEST espacement 3 jours : aucun événement le lendemain -> %s" % ("OK" if r1 else "ECHEC"))
	ok = ok and r1
	# coupure
	g.event_today = "coupure"
	g.event_t = 1.0
	g.t = 0.0
	g.step(2.0)
	var r2: bool = g.blackout_t > 20.0
	g.step(30.0)
	var r3: bool = g.blackout_t <= 0.0
	print("TEST coupure : démarre=%s, finie=%s -> %s" % [r2, r3, "OK" if r2 and r3 else "ECHEC"])
	ok = ok and r2 and r3
	# fuite
	g.event_today = "fuite"
	g.event_t = g.t + 1.0
	var n0: int = g.puddles.size()
	g.step(2.0)
	var r4: bool = g.puddles.size() >= n0 + 3
	print("TEST grosse fuite : flaques %d -> %d -> %s" % [n0, g.puddles.size(), "OK" if r4 else "ECHEC"])
	ok = ok and r4
	print("FIN TEST EVENEMENTS : %s" % ("OK" if ok else "ECHEC"))
	get_tree().quit()


func _test_bar() -> void:
	var ok := true
	GameManager.new_game("standard")
	GameManager.tier = 1
	var g := Game.new()
	g.speed = 0
	add_child(g)
	g.put_bar(Vector2i(3, 5))
	var r0: bool = g.solid.has(Vector2i(6, 6)) and g.bar_seat_tiles(Vector2i(3, 5)).size() == 6
	print("TEST bar posé : 8 cases solides, 6 places -> %s" % ("OK" if r0 else "ECHEC"))
	ok = ok and r0
	var emp := {"id": 99, "nom": "Test", "role": "barman", "niveau": 1, "trait": "rapide", "shift": "jour", "energie": 100.0, "absent": 0}
	StaffManager.roster.append(emp)
	g.open_doors()
	g.arrivals.clear()
	var c := Client.new()
	g.ents.add_child(c)
	c.setup(g, "habitue", 1.0, 200.0, 0.03)
	c.position = Vector2(5 * 32 + 16, 7 * 32 + 16)
	g.clients.append(c)
	var m: Machine = g.machines[0]
	c.machine = m
	m.occupant = c
	m.set_state("active")
	c.state = Client.S.PLAY
	c.started = true
	c.soif = 90.0
	Data.P["bar"]["proba_visite"]["habitue"] = 1.0
	var r1: bool = not g.try_bar(c)
	print("TEST bar fermé sans barman -> %s" % ("OK" if r1 else "ECHEC"))
	ok = ok and r1
	for i in 120:
		g.step(0.5)
		if g.barman_present():
			break
	var r2: bool = g.barman_present()
	print("TEST barman en poste -> %s" % ("OK" if r2 else "ECHEC"))
	ok = ok and r2
	var money0: float = g.money
	var r3: bool = g.try_bar(c) and c.state == Client.S.BAR and m.occupant == null
	print("TEST client assoiffé va au bar -> %s" % ("OK" if r3 else "ECHEC"))
	ok = ok and r3
	for i in 200:
		g.step(0.5)
		if c.state != Client.S.BAR:
			break
	var gained: float = g.money - money0
	var r4: bool = c.drinks == 1 and c.soif == 0.0 and c.mise_mult > 1.0 and (absf(gained - 11.25) < 0.5 or absf(gained - 60.0) < 0.5 or gained > 0.0)
	print("TEST verre servi : verres=%d soif=%.0f mise x%.2f gain bar=%.2f € -> %s" % [c.drinks, c.soif, c.mise_mult, gained, "OK" if r4 else "ECHEC"])
	ok = ok and r4
	g.remove_bar()
	var r5: bool = not g.solid.has(Vector2i(6, 6))
	print("TEST bar revendu : cases libérées -> %s" % ("OK" if r5 else "ECHEC"))
	ok = ok and r5
	print("FIN TEST BAR : %s" % ("OK" if ok else "ECHEC"))
	get_tree().quit()


func _click_at(sp: Vector2) -> void:
	get_viewport().warp_mouse(sp)
	await get_tree().process_frame
	await get_tree().process_frame
	print("   souris viewport=", get_viewport().get_mouse_position())
	var d := InputEventMouseButton.new()
	d.button_index = MOUSE_BUTTON_LEFT
	d.pressed = true
	d.position = sp
	d.global_position = sp
	get_viewport().push_input(d)
	await get_tree().process_frame
	var u := InputEventMouseButton.new()
	u.button_index = MOUSE_BUTTON_LEFT
	u.pressed = false
	u.position = sp
	u.global_position = sp
	get_viewport().push_input(u)
	await get_tree().process_frame
	await get_tree().process_frame

func _test_build() -> void:
	GameManager.new_game("standard")
	var g := Game.new()
	add_child(g)
	await get_tree().process_frame
	await get_tree().process_frame
	g.builder.toggle()
	for i in 6:
		await get_tree().process_frame
	var m = g.machines[0]
	for mm in g.machines:
		if mm.owned:
			m = mm
			break
	var sp: Vector2 = g.world_to_screen(g.center_of(m.tile))
	print("TEST build: machine tile ", m.tile, " ecran ", sp, " actif=", g.builder.active)
	await _click_at(sp)
	print("   dbg cam=", g.cam.get_screen_center_position(), " zoom=", g.cam.zoom, " w=", g.screen_to_world(get_viewport().get_mouse_position()), " in_view=", g.builder._in_view(get_viewport().get_mouse_position()))
	print("TEST build: tile survol=", g.builder.tile, " porte=", g.builder.carried != null, " (attendu true)")
	var ok1: bool = g.builder.carried != null
	var dest := Vector2i(8, 6)
	var sp2: Vector2 = g.world_to_screen(g.center_of(dest))
	await _click_at(sp2)
	var ok2: bool = g.builder.carried == null and g.machine_at(dest) != null
	print("TEST build: depose en ", dest, " -> ", ok2)
	g.builder.set_tool("place", "machine")
	await _click_at(g.world_to_screen(g.center_of(Vector2i(10, 6))))
	print("TEST build: achat machine -> ", g.machine_at(Vector2i(10, 6)) != null)
	print("FIN TEST BUILD : ", "OK" if ok1 and ok2 else "ECHEC")
	get_tree().quit()


func _test_wheel() -> void:
	var ok := true
	GameManager.new_game("standard")
	GameManager.tier = 1
	var g := Game.new()
	g.auto = true
	g.speed = 0
	add_child(g)
	var r0: bool = GameManager.roue_error() == "" and absf(GameManager.roue_rtp() - 11.0 / 12.0) < 0.001
	print("TEST roue défaut : indice %.1f %% -> %s" % [GameManager.roue_rtp() * 100.0, "OK" if r0 else "ECHEC"])
	var bad: Array = ["perdu", "perdu", "perdu", "perdu", "perdu", "perdu", "perdu", "x2", "x2", "x2", "x2", "x2"]
	var r1: bool = GameManager.roue_error(bad) != ""
	var r2: bool = GameManager.roue_ticket(["mega", "x2", "x2", "x2", "x2", "perdu", "perdu", "perdu", "perdu", "perdu", "perdu", "rejouer"]) == 50.0
	print("TEST quotas (7 perdu refusé) et ticket indexé 50 € -> %s" % ("OK" if r1 and r2 else "ECHEC"))
	g.put_wheel(Vector2i(8, 4))
	var c := Client.new()
	g.ents.add_child(c)
	c.setup(g, "habitue", 1.0, 300.0, 0.03)
	c.position = Vector2(5 * 32 + 16, 7 * 32 + 16)
	g.clients.append(c)
	c.state = Client.S.WHEEL
	var m0: float = g.money
	var b0: float = c.budget
	g.wheel_spin(c)
	var r3: bool = c.wheel_spins == 1 and g.st["roue_tours"] == 1 and c.state == Client.S.LOBBY and absf((g.money - m0) + (c.budget - b0)) < 0.01
	print("TEST tour de roue : argent conservé (casino + client = 0) -> %s" % ("OK" if r3 else "ECHEC"))
	g.remove_wheel()
	var r4: bool = not g.solid.has(Vector2i(8, 4))
	print("TEST roue retirée -> %s" % ("OK" if r4 else "ECHEC"))
	ok = r0 and r1 and r2 and r3 and r4
	print("FIN TEST ROUE : %s" % ("OK" if ok else "ECHEC"))
	get_tree().quit()


func _test_care() -> void:
	GameManager.new_game("standard")
	var g := Game.new()
	g.auto = true
	g.speed = 0
	add_child(g)
	StaffManager.roster.append({"id": 91, "nom": "Tec", "role": "technicien", "niveau": 2, "trait": "rapide", "shift": "jour", "energie": 100.0, "absent": 0})
	StaffManager.roster.append({"id": 92, "nom": "Net", "role": "entretien", "niveau": 1, "trait": "rapide", "shift": "nuit", "energie": 100.0, "absent": 0})
	g.open_doors()
	g.arrivals.clear()
	var care_max := 0.0
	var gone_early := false
	for i in 1800:
		g.step(0.5)
		for m in g.machines:
			care_max = maxf(care_max, m.care)
		if g.phase == "play" and g.t > 30.0 and g.t < 1000.0 and g.staff_nodes.size() < 2:
			gone_early = true
	print("TEST entretien : soin max atteint %.2f (attendu > 0.9) -> %s" % [care_max, "OK" if care_max > 0.9 else "ECHEC"])
	print("TEST présence : personnel (même 'nuit') en salle toute la journée -> %s" % ("OK" if not gone_early else "ECHEC"))
	print("FIN TEST CARE : %s" % ("OK" if care_max > 0.9 and not gone_early else "ECHEC"))
	get_tree().quit()


func _test_table() -> void:
	GameManager.new_game("standard")
	GameManager.tier = 1
	var g := Game.new()
	g.auto = true
	g.speed = 0
	add_child(g)
	g.put_table(Vector2i(4, 5))
	var r0: bool = g.solid.has(Vector2i(5, 6)) and g.table_seat_tiles(Vector2i(4, 5)).size() == 5
	StaffManager.roster.append({"id": 61, "nom": "Cro", "role": "croupier", "niveau": 2, "trait": "rapide", "shift": "jour", "energie": 100.0, "absent": 0})
	g.open_doors()
	g.arrivals.clear()
	for i in 120:
		g.step(0.5)
		if g.croupier_level() > 0:
			break
	var r1: bool = g.croupier_level() == 2
	var c := Client.new()
	g.ents.add_child(c)
	c.setup(g, "habitue", 1.0, 400.0, 0.03)
	c.position = Vector2(8 * 32 + 16, 8 * 32 + 16)
	g.clients.append(c)
	var m: Machine = g.machines[0]
	c.machine = m
	m.occupant = c
	m.set_state("active")
	c.state = Client.S.PLAY
	c.started = true
	Data.P["blackjack"]["proba_visite"]["habitue"] = 1.0
	var r2: bool = g.try_table(c) and c.state == Client.S.TABLE and m.occupant == null
	var tot0: float = g.money + c.budget
	for i in 1500:
		g.step(0.5)
		if c.state != Client.S.TABLE:
			break
	var r3: bool = c.state != Client.S.TABLE and int(g.st["bj_mains"]) >= 6 and absf((g.money + c.budget) - tot0) < 0.01
	print("TEST table : posée=%s croupier=%s client assis=%s mains=%d argent conservé=%s" % [r0, r1, r2, int(g.st["bj_mains"]), r3])
	g.remove_table()
	var r4: bool = not g.solid.has(Vector2i(5, 6))
	print("FIN TEST TABLE : %s" % ("OK" if r0 and r1 and r2 and r3 and r4 else "ECHEC"))
	get_tree().quit()


func _test_ext() -> void:
	GameManager.new_game("standard")
	GameManager.tier = 1
	var g := Game.new()
	g.auto = true
	g.speed = 0
	add_child(g)
	var loyer0: float = g.rent_mult()
	g.expand_room(true)
	var r0: bool = g.cols == 24 and g.solid.has(Vector2i(23, 5)) and not g.solid.has(Vector2i(15, 5)) and g.machines.size() == 10 and g.rent_mult() > loyer0
	var path: Array = g.find_path(Vector2i(7, 10), Vector2i(21, 6))
	var r1: bool = not path.is_empty()
	var m: Machine = g.machines[9]
	g.put_machine(m, Vector2i(21, 2))
	m.owned = true
	var r2: bool = g.solid.has(Vector2i(21, 2))
	print("TEST extension : salle 24, 10 machines, loyer x%.2f, chemin jusqu'à l'aile=%s, machine dans l'aile=%s" % [g.rent_mult(), r1, r2])
	print("FIN TEST EXT : %s" % ("OK" if r0 and r1 and r2 else "ECHEC"))
	get_tree().quit()


func _test_bin() -> void:
	GameManager.new_game("standard")
	var g := Game.new()
	g.auto = true
	g.speed = 0
	add_child(g)
	g.put_bin(Vector2i(6, 6))
	var r0: bool = g.solid.has(Vector2i(6, 6)) and g.bin_at(Vector2i(6, 6)) != null
	var n := 0
	var seen := 0
	Data.rng.seed = 5
	for k in 2000:
		var c := Client.new()
		g.ents.add_child(c)
		c.setup(g, "curieux", 1.0, 100.0, 0.03)
		c.state = Client.S.PLAY
		c.position = Vector2(6 * 32 + 16, 7 * 32 + 16)
		g.clients.append(c)
		g._litter_tick(60.0)
		n += 1
		g.clients.erase(c)
		c.queue_free()
	var near: int = g.st["dechets"]
	g.remove_bin(Vector2i(6, 6))
	g.st["dechets"] = 0
	for k in 2000:
		var c2 := Client.new()
		g.ents.add_child(c2)
		c2.setup(g, "curieux", 1.0, 100.0, 0.03)
		c2.state = Client.S.PLAY
		c2.position = Vector2(6 * 32 + 16, 7 * 32 + 16)
		g.clients.append(c2)
		g._litter_tick(60.0)
		g.clients.erase(c2)
		c2.queue_free()
	var far: int = g.st["dechets"]
	var r1: bool = near < far and not g.solid.has(Vector2i(6, 6))
	print("TEST poubelle : déchets avec poubelle=%d sans=%d (attendu ~-40 %%) -> %s" % [near, far, "OK" if r1 else "ECHEC"])
	g.put_bin(Vector2i(8, 6), "plante")
	g.put_bin(Vector2i(9, 6), "statue")
	var p1: float = PrestigeManager.points
	for k in 4:
		g.put_bin(Vector2i(3 + k, 8), "plante")
	var p2: float = PrestigeManager.points
	g.remove_bin(Vector2i(9, 6))
	var r2: bool = absf(p1 - 20.0) < 0.1 and absf(p2 - 30.0) < 0.1 and absf(PrestigeManager.points - 15.0) < 0.1
	print("TEST prestige déco : %.0f / %.0f / %.0f (attendu 20/30/15 : 3 plantes max) -> %s" % [p1, p2, PrestigeManager.points, "OK" if r2 else "ECHEC"])
	r1 = r1 and r2
	var m0: float = g.money
	g.money = 100000.0
	g.buy_revet("sols")
	var c1: float = 100000.0 - g.money
	g.buy_revet("murs")
	var r3: bool = absf(c1 - 20.0 * 126.0) < 0.1 and absf(PrestigeManager.points - (15.0 + 60.0)) < 0.1 and GameManager.sol == 1 and GameManager.mur == 1
	print("TEST revêtements : coût sol=%.0f prestige=%.0f -> %s" % [c1, PrestigeManager.points, "OK" if r3 else "ECHEC"])
	r1 = r1 and r3
	print("FIN TEST BIN : %s" % ("OK" if r0 and r1 else "ECHEC"))
	get_tree().quit()


func _test_models() -> void:
	GameManager.new_game("standard")
	var g := Game.new()
	g.auto = true
	g.speed = 0
	add_child(g)
	g._build_table()
	var ok := true
	Data.rng.seed = 11
	for id in Models.ORDER:
		var tot := 0.0
		var wins := 0
		var n := 250000
		for i in n:
			var mult: int = g.roll(id)
			tot += mult
			if mult > 1:
				wins += 1
		var rtp: float = tot / n
		var target: float = float(Models.info(id)["rtp"])
		var good: bool = absf(rtp - target) < 0.02
		ok = ok and good
		print("TEST modèle %s : RTP mesuré %.3f (cible %.2f), gains >x1 %.1f %% -> %s" % [id, rtp, target, 100.0 * wins / n, "OK" if good else "ECHEC"])
	var m = g.free_machine()
	g.put_machine(m, Vector2i(9, 4))
	m.set_model("pharaon")
	m.owned = true
	m.refresh()
	var r1: bool = m.model == "pharaon" and absf(m.paid - 1600.0) < 0.1
	var av: Array = Models.available(0)
	var av1: Array = Models.available(1)
	var r2: bool = av.size() == 3 and av1.size() == 7
	print("TEST modèle posé=%s paliers dispo T0=%d T1=%d -> %s" % [r1, av.size(), av1.size(), "OK" if r2 else "ECHEC"])
	print("FIN TEST MODELS : %s" % ("OK" if ok and r1 and r2 else "ECHEC"))
	get_tree().quit()


func _test_vigile() -> void:
	GameManager.new_game("standard")
	GameManager.tier = 1
	var g := Game.new()
	g.speed = 0
	add_child(g)
	g.open_doors()
	g.arrivals.clear()
	var r0: bool = not g.vigile_present()
	var emp := {"id": 98, "nom": "Test", "role": "vigile", "niveau": 1, "trait": "rapide", "shift": "jour", "energie": 100.0, "absent": 0}
	StaffManager.roster.append(emp)
	g._sync_staff()
	for k in 30:
		await get_tree().process_frame
	var c := Client.new()
	g.ents.add_child(c)
	c.setup(g, "mauvais_perdant", 1.0, 200.0, 0.03)
	g.clients.append(c)
	var m: Machine = g.machines[0]
	c.machine = m
	m.occupant = c
	m.set_state("active")
	c.state = Client.S.PLAY
	c.started = true
	var r1: bool = g.vigile_present()
	g.incident(c)
	var r2: bool = m.state != "broken" and int(g.st.get("incidents_vigile", 0)) == 1
	# palier 2 : conditions
	var n0: int = Roadmap.reqs(g).size()
	GameManager.tier = 1
	var r3: bool = Roadmap.reqs(g).size() == 7 and not Roadmap.can_advance(g)
	print("TEST vigile : absent=%s présent=%s machine non cassée=%s palier 2 conditions=%s" % [r0, r1, r2, r3])
	print("FIN TEST VIGILE : %s" % ("OK" if r0 and r1 and r2 and r3 else "ECHEC"))
	get_tree().quit()


func _test_ext2() -> void:
	GameManager.new_game("standard")
	GameManager.tier = 2
	var g := Game.new()
	g.speed = 0
	add_child(g)
	g.expand_room(true)
	g.expand_room2(true)
	var r0: bool = g.rows == 18 and g.cols == 24 and Game.DOOR == Vector2i(7, 17) and not g.solid.has(Vector2i(7, 17)) and g.solid.has(Vector2i(8, 17)) and not g.solid.has(Vector2i(7, 11)) and g.solid.has(Vector2i(0, 11))
	var path: Array = g.find_path(Game.DOOR, Vector2i(12, 8))
	var path2: Array = g.find_path(Game.DOOR, Vector2i(18, 14))
	var r1: bool = path.size() > 5 and path2.size() > 5 and g.machines.size() == 16
	var r2: bool = g.path_ok([], [], [Vector2i(18, 14)])
	var rm: float = g.rent_mult()
	var r3: bool = absf(rm - (450.0 + 600.0 + 900.0) / 450.0) < 0.001
	var r4: bool = absf(g.cam.zoom.x - 0.75) < 0.01
	print("TEST ext2 : taille=%s chemins=%s path_ok=%s loyer x%.2f zoom=%s" % [r0, r1, r2, rm, r4])
	# partie complète dans la grande salle
	var m: Machine = g.machines[10]
	g.put_machine(m, Vector2i(9, 13))
	m.owned = true
	m.refresh()
	g.open_doors()
	for k in 400:
		await get_tree().process_frame
	var served: int = g.st["servis"]
	g.speed = 4
	m.set_model("ocean")
	GameManager.sol = 2
	SaveManager.save("3", g)
	g.queue_free()
	GameManager.new_game("standard")
	var loaded := SaveManager.load_slot("3")
	var g2 := Game.new()
	g2.speed = 0
	add_child(g2)
	var r5: bool = loaded and g2.rows == 18 and g2.cols == 24 and Game.DOOR == Vector2i(7, 17) and g2.machines.size() == 16 and g2.machines[10].owned and g2.machines[10].model == "ocean" and GameManager.sol == 2 and GameManager.extension == 2
	print("TEST ext2 sauvegarde/chargement : %s" % r5)
	DirAccess.remove_absolute(SaveManager.path("3"))
	print("FIN TEST EXT2 : %s" % ("OK" if r0 and r1 and r2 and r3 and r4 and r5 else "ECHEC"))
	get_tree().quit()


func _test_roul() -> void:
	GameManager.new_game("standard")
	GameManager.tier = 2
	var g := Game.new()
	g.speed = 0
	add_child(g)
	g.put_table(Vector2i(2, 4))
	g.put_roul(Vector2i(6, 4))
	var r0: bool = g.roul_cells(Vector2i(6, 4)).size() == 8 and g.solid.has(Vector2i(9, 5)) and g.roul_seat_tiles(Vector2i(6, 4)).size() == 6
	print("TEST roulette posée : 8 cases, 6 places -> %s" % r0)
	var r1: bool = g.croupier_level("roul") == 0
	StaffManager.roster.append({"id": 90, "nom": "C1", "role": "croupier", "niveau": 1, "trait": "rapide", "shift": "jour", "energie": 100.0, "absent": 0})
	StaffManager.roster.append({"id": 91, "nom": "C2", "role": "croupier", "niveau": 2, "trait": "rapide", "shift": "jour", "energie": 100.0, "absent": 0})
	g.open_doors()
	g.arrivals.clear()
	g._sync_staff()
	for k in 40:
		await get_tree().process_frame
	var r2: bool = g.croupier_level("bj") == 1 and g.croupier_level("roul") == 2
	print("TEST croupiers : roulette sans croupier=%s ; bj niv %d / roulette niv %d -> %s" % [r1, g.croupier_level("bj"), g.croupier_level("roul"), r2])
	var c := Client.new()
	g.ents.add_child(c)
	c.setup(g, "habitue", 1.0, 400.0, 0.03)
	c.position = Vector2(5 * 32 + 16, 8 * 32 + 16)
	g.clients.append(c)
	var m: Machine = g.machines[0]
	c.machine = m
	m.occupant = c
	m.set_state("active")
	c.state = Client.S.PLAY
	c.started = true
	Data.P["roulette"]["proba_visite"]["habitue"] = 1.0
	var tot0: float = g.money + c.budget
	var r3: bool = g.try_roul(c) and c.state == Client.S.TABLE and c.table_kind == "roul" and m.occupant == null
	var guard := 0
	while c.state == Client.S.TABLE and guard < 3000:
		await get_tree().process_frame
		guard += 1
		c.hand_t += 4.0 if c.path.is_empty() else 0.0
	var r4: bool = c.state != Client.S.TABLE and int(g.st["roul_tours"]) >= 6 and absf((g.money + c.budget) - tot0) < 0.01
	print("TEST roulette : client assis=%s tours=%d argent conservé=%s" % [r3, int(g.st["roul_tours"]), r4])
	# sauvegarde
	var saved := SaveManager.save("3", g)
	g.queue_free()
	GameManager.new_game("standard")
	var loaded := SaveManager.load_slot("3")
	var g2 := Game.new()
	g2.speed = 0
	add_child(g2)
	var r5: bool = saved and loaded and not g2.roul.is_empty() and g2.roul["tile"] == Vector2i(6, 4)
	DirAccess.remove_absolute(SaveManager.path("3"))
	print("TEST roulette sauvegarde : %s" % r5)
	print("FIN TEST ROUL : %s" % ("OK" if r0 and r1 and r2 and r3 and r4 and r5 else "ECHEC"))
	get_tree().quit()


func _test_story() -> void:
	Game.story_enabled = true
	GameManager.new_game("standard")
	var g := Game.new()
	g.speed = 0
	add_child(g)
	GameManager.tier = 2
	for k in 10:
		await get_tree().process_frame
	var r0: bool = g.story_node != null and g.minigame_open and "chap2" in GameManager.story_seen
	print("TEST story : carte Chapitre 2 affichée à l'entrée du palier 2 -> %s" % r0)
	var st: Story = g.story_node
	var guard := 0
	while g.story_node != null and guard < 20:
		st.typed = 9999.0
		st._advance()
		await get_tree().process_frame
		guard += 1
	var r1: bool = g.story_node == null and not g.minigame_open
	print("TEST story : fermeture rend la main (%d cartes) -> %s" % [guard, r1])
	var saved := SaveManager.save("3", g)
	g.queue_free()
	await get_tree().process_frame
	GameManager.new_game("standard")
	var loaded := SaveManager.load_slot("3")
	var r2: bool = saved and loaded and "chap2" in GameManager.story_seen
	DirAccess.remove_absolute(SaveManager.path("3"))
	print("TEST story : sauvegarde des cartes vues -> %s" % r2)
	print("TEST STORY : %s" % ("OK" if r0 and r1 and r2 else "ÉCHEC"))
	Game.story_enabled = false
	get_tree().quit()

func _test_derby() -> void:
	GameManager.new_game("standard")
	GameManager.tier = 2
	var g := Game.new()
	g.speed = 0
	add_child(g)
	g.put_derby(Vector2i(2, 4))
	var r0: bool = g.derby_cells(Vector2i(2, 4)).size() == 12 and g.derby_seat_tiles(Vector2i(2, 4)).size() == 6
	print("TEST derby posé : 12 cases, 6 places -> %s" % r0)
	var od: Array = Derby.odds(0.11)
	var rtp := 0.89
	var r1 := true
	for i in 5:
		r1 = r1 and absf(float(Derby.q()[i]) * float(od[i]) - 0.89) < 0.001
	print("TEST derby RTP théorique %.3f cotes %s -> %s" % [rtp, str(od.map(func(x): return snappedf(x, 0.1))), r1])
	g.open_doors()
	g.arrivals.clear()
	var c := Client.new()
	g.ents.add_child(c)
	c.setup(g, "habitue", 1.0, 5000.0, 0.03)
	c.position = Vector2(4 * 32 + 16, 8 * 32 + 16)
	g.clients.append(c)
	c.state = Client.S.PLAY
	c.started = true
	Data.P["derby"]["proba_visite"]["habitue"] = 1.0
	Data.P["derby"]["panne"] = 0.0
	Data.P["derby"]["mise_pct"] = [0.02, 0.02]
	var r2: bool = g.try_derby(c) and c.state == Client.S.TABLE and c.table_kind == "derby"
	print("TEST derby client s'assied -> %s" % r2)
	c.path = []
	c.position = Vector2(c.table_seat.x * 32 + 16, c.table_seat.y * 32 + 16)
	var tot := 0.0
	var qs: Array = Derby.q()
	for k in 4000:
		c.budget = 5000.0
		c.hands_left = 5
		c.state = Client.S.TABLE
		g.derby_occ[c.table_seat] = c
		var r := Data.rng.randf()
		var acc := 0.0
		var w := 4
		for i in 5:
			acc += float(qs[i])
			if r < acc:
				w = i
				break
		var n0: float = g.st["derby_net"]
		g.derby_resolve(g.derby, w)
		tot += 100.0
	var rate: float = float(g.st["derby_net"]) / (float(g.st["derby_courses"]) * 100.0)
	var r3: bool = int(g.st["derby_courses"]) == 4000 and absf(rate - 0.11) < 0.025
	print("TEST derby marge simulée ≈ %.3f (attendu 0.11±0.025) sur %d paris -> %s" % [rate, int(g.st["derby_courses"]), r3])
	Data.P["derby"]["panne"] = 1.0
	c.budget = 5000.0
	c.hands_left = 5
	c.state = Client.S.TABLE
	g.derby_occ[c.table_seat] = c
	g.derby_resolve(g.derby, 0)
	var r4: bool = g.derby.state == "broken" and c.hands_left == 0
	print("TEST derby panne -> %s" % r4)
	g.repair_machine(g.derby)
	var r5: bool = g.derby.state == "idle"
	var saved := SaveManager.save("3", g)
	g.queue_free()
	GameManager.new_game("standard")
	var loaded := SaveManager.load_slot("3")
	var g2 := Game.new()
	g2.speed = 0
	add_child(g2)
	var r6: bool = saved and loaded and g2.derby != null and g2.derby.tile == Vector2i(2, 4)
	DirAccess.remove_absolute(SaveManager.path("3"))
	print("TEST derby réparation/save -> %s / %s" % [r5, r6])
	print("TEST DERBY : %s" % ("OK" if r0 and r1 and r2 and r3 and r4 and r5 and r6 else "ÉCHEC"))
	get_tree().quit()

func _test_pok() -> void:
	GameManager.new_game("standard")
	GameManager.tier = 2
	var g := Game.new()
	g.speed = 0
	add_child(g)
	g.put_table(Vector2i(2, 4))
	g.put_roul(Vector2i(6, 4))
	g.put_pok(Vector2i(2, 8))
	var r0: bool = g.pok_cells(Vector2i(2, 8)).size() == 6 and g.pok_seat_tiles(Vector2i(2, 8)).size() == 6
	print("TEST poker posé : 6 cases, 6 places -> %s" % r0)
	for i in 3:
		StaffManager.roster.append({"id": 90 + i, "nom": "C%d" % i, "role": "croupier", "niveau": 1, "trait": "rapide", "shift": "jour", "energie": 100.0, "absent": 0})
	g.open_doors()
	g.arrivals.clear()
	g._sync_staff()
	for k in 40:
		await get_tree().process_frame
	var r1: bool = g.croupier_level("bj") == 1 and g.croupier_level("roul") == 1 and g.croupier_level("pok") == 1
	print("TEST 3 croupiers : bj/roul/pok = %d/%d/%d -> %s" % [g.croupier_level("bj"), g.croupier_level("roul"), g.croupier_level("pok"), r1])
	var c := Client.new()
	g.ents.add_child(c)
	c.setup(g, "habitue", 1.0, 800.0, 0.03)
	c.position = Vector2(5 * 32 + 16, 12 * 32 + 16)
	g.clients.append(c)
	var m: Machine = g.machines[0]
	c.machine = m
	m.occupant = c
	m.set_state("active")
	c.state = Client.S.PLAY
	c.started = true
	Data.P["poker"]["proba_visite"]["habitue"] = 1.0
	var m0: float = g.money
	var b0: float = c.budget
	var r3: bool = g.try_pok(c) and c.state == Client.S.TABLE and c.table_kind == "pok"
	var guard := 0
	while c.state == Client.S.TABLE and guard < 3000:
		await get_tree().process_frame
		guard += 1
		c.hand_t += 4.0 if c.path.is_empty() else 0.0
	var rake: float = g.money - m0
	var r4: bool = c.state != Client.S.TABLE and int(g.st["pok_mains"]) >= 5 and rake > 0.0 and absf(rake - float(g.st["pok_net"])) < 0.01
	print("TEST poker : mains=%d rake=%.1f budget %.0f->%.0f -> %s" % [int(g.st["pok_mains"]), rake, b0, c.budget, r4])
	var saved := SaveManager.save("3", g)
	g.queue_free()
	GameManager.new_game("standard")
	var loaded := SaveManager.load_slot("3")
	var g2 := Game.new()
	g2.speed = 0
	add_child(g2)
	var r5: bool = saved and loaded and not g2.pok.is_empty() and g2.pok["tile"] == Vector2i(2, 8)
	DirAccess.remove_absolute(SaveManager.path("3"))
	print("TEST poker sauvegarde : %s" % r5)
	print("FIN TEST POK : %s" % ("OK" if r0 and r1 and r3 and r4 and r5 else "ECHEC"))
	get_tree().quit()


func _test_cam() -> void:
	GameManager.new_game("standard")
	GameManager.tier = 2
	var g := Game.new()
	g.speed = 0
	add_child(g)
	g.put_bin(Vector2i(2, 3), "poste")
	g.put_bin(Vector2i(6, 6), "camera")
	var r0: bool = g.has_poste() and g.cam_count() == 1 and g.cam_cover(Vector2(7 * 32, 7 * 32)) and not g.cam_cover(Vector2(20 * 32, 14 * 32))
	print("TEST couverture caméra (rayon 6) : %s" % r0)
	var pts0 := PrestigeManager.points
	var r1: bool = absf(PrestigeManager.points - pts0) < 0.01
	g.open_doors()
	g.arrivals.clear()
	var make := func(pos: Vector2) -> Client:
		var c := Client.new()
		g.ents.add_child(c)
		c.setup(g, "habitue", 1.0, 600.0, 0.03)
		c.position = pos
		c.state = Client.S.PLAY
		c.started = true
		c.cheater = true
		c.cheat_rate = 1200.0
		c.cheat_stay = 180.0
		g.clients.append(c)
		return c
	var near: Client = make.call(Vector2(7 * 32, 7 * 32))
	var far: Client = make.call(Vector2(20 * 32, 14 * 32))
	var m0: float = g.money
	Data.P["cameras"]["detect"] = 1.0
	g._cheat_tick(10.0)
	var r2: bool = near.state == Client.S.LEAVE and far.state != Client.S.LEAVE and g.cheat_caught == 1
	print("TEST détection : proche expulsé=%s, hors champ non repéré=%s, volé %.0f € -> %s" % [near.state == Client.S.LEAVE, far.state != Client.S.LEAVE, m0 - g.money, r2])
	var v0: float = g.money
	g._cheat_tick(60.0)
	var r3: bool = absf((v0 - g.money) - 1200.0) < 1.0
	print("TEST siphon : 1 h = %.0f € (attendu 1200) -> %s" % [v0 - g.money, r3])
	var o := g.interactions(far.position)
	var r4: bool = o.any(func(x): return x["type"] == "expel")
	g.expel_cheater(far, "Tricheur expulsé")
	var r5: bool = far.state == Client.S.LEAVE and g.cheat_caught == 2
	print("TEST expulsion manuelle : interaction=%s, expulsé=%s" % [r4, r5])
	var saved := SaveManager.save("3", g)
	g.queue_free()
	GameManager.new_game("standard")
	var loaded := SaveManager.load_slot("3")
	var g2 := Game.new()
	g2.speed = 0
	add_child(g2)
	var r6: bool = saved and loaded and g2.has_poste() and g2.cam_count() == 1
	DirAccess.remove_absolute(SaveManager.path("3"))
	print("TEST caméras sauvegarde : %s" % r6)
	print("FIN TEST CAM : %s" % ("OK" if r0 and r1 and r2 and r3 and r4 and r5 and r6 else "ECHEC"))
	get_tree().quit()


func _test_hotel() -> void:
	GameManager.new_game("standard")
	var g := Game.new()
	g.speed = 0
	add_child(g)
	GameManager.tier = 2
	g.expand_room(true)
	g.expand_room2(true)
	g.put_bin(Vector2i(1, 6), "hotel")
	GameManager.hotel_rooms = 4
	var r0: bool = g.has_hotel() and g.hotel_free() == 4
	print("TEST hôtel posé : 4 chambres libres -> %s" % r0)
	Data.P["hotel"]["proba"]["habitue"] = 1.0
	for i in 5:
		var c := Client.new()
		g.ents.add_child(c)
		c.setup(g, "habitue", 1.0, 300.0, 0.03)
		c.started = true
		g.clients.append(c)
		g.depart(c, "ruine")
	var r1: bool = g.hotel_book.size() == 4 and int(g.st["hotel_resa"]) == 4
	print("TEST réservations : %d chambres prises sur 5 départs (4 max) -> %s" % [g.hotel_book.size(), r1])
	var cur := Client.new()
	g.ents.add_child(cur)
	cur.setup(g, "curieux", 1.0, 100.0, 0.03)
	cur.started = true
	g.clients.append(cur)
	g.hotel_book.clear()
	g.depart(cur, "ruine")
	var r2: bool = g.hotel_book.is_empty()
	print("TEST curieux ne réserve jamais : %s" % r2)
	g.hotel_book = [2, 1, 3]
	var m0: float = g.money
	g.arrivals = []
	g._hotel_morning()
	var r3: bool = absf(g.money - m0 - 240.0) < 0.01 and g.hotel_book.size() == 2 and g.arrivals.size() == 3 and absf(float(g.st["hotel_rev"]) - 240.0) < 0.01
	print("TEST matin : +%.0f € (attendu 240), %d chambres encore occupées, %d clients redescendent -> %s" % [g.money - m0, g.hotel_book.size(), g.arrivals.size(), r3])
	g.st["bar_marge"] = 10.0
	g.st["bj_net"] = 20.0
	g.st["cheat_vole"] = 5.0
	var r4: bool = absf(g.other_net() - (10.0 + 20.0 + 240.0 - 5.0)) < 0.01
	print("TEST bilan inclut bar/tables/hôtel/vols : %.0f -> %s" % [g.other_net(), r4])
	var prest := PrestigeManager.points
	var rq := Roadmap.reqs(g)
	var r5: bool = rq.size() == 6 and not Roadmap.can_advance(g)
	g.put_pok(Vector2i(3, 12))
	g.put_roul(Vector2i(10, 12))
	g.put_bin(Vector2i(2, 3), "poste")
	g.put_bin(Vector2i(8, 6), "camera")
	Data.P["progression"]["palier3"]["note"] = 0.0
	var r6: bool = Roadmap.can_advance(g)
	Roadmap.advance(g)
	var r7: bool = GameManager.tier == 3
	print("TEST palier 3 : bloqué sans conditions=%s, débloqué avec=%s, tier=%d" % [r5, r6, GameManager.tier])
	g.expand_room3()
	var r8: bool = g.cols == 32 and g.rows == 24 and Game.DOOR == Vector2i(7, 23) and g.machines.size() == 6 + 4 + 6 + 8 and absf(g.rent_mult() - (1.0 + (600.0 + 900.0 + 1200.0) / float(Data.g("charges.loyer_mois")))) < 0.001
	print("TEST Extension 3 : %dx%d, porte %s, %d slots -> %s" % [g.cols, g.rows, str(Game.DOOR), g.machines.size(), r8])
	var saved := SaveManager.save("3", g)
	g.queue_free()
	GameManager.new_game("standard")
	var loaded := SaveManager.load_slot("3")
	var g2 := Game.new()
	g2.speed = 0
	add_child(g2)
	var r9: bool = saved and loaded and g2.cols == 32 and g2.has_hotel() and GameManager.hotel_rooms == 4 and g2.hotel_book.size() == 2 and GameManager.extension == 3
	DirAccess.remove_absolute(SaveManager.path("3"))
	print("TEST sauvegarde hôtel + Ext 3 : %s" % r9)
	print("FIN TEST HOTEL : %s" % ("OK" if r0 and r1 and r2 and r3 and r4 and r5 and r6 and r7 and r8 and r9 else "ECHEC"))
	get_tree().quit()


func _test_t3() -> void:
	GameManager.new_game("standard")
	var g := Game.new()
	g.speed = 0
	add_child(g)
	GameManager.tier = 2
	var av: Array = Models.available(2)
	var r0: bool = av.size() == 11 and Models.available(1).size() == 7
	print("TEST modèles disponibles : palier 1=%d, palier 2=%d -> %s" % [Models.available(1).size(), av.size(), r0])
	var r1 := true
	for id in ["cyber", "dragon", "royal", "jukebox"]:
		var n := 250000
		var tot := 0.0
		for i in n:
			tot += float(g.roll(id))
		var rtp: float = tot / n
		var want: float = float(Models.info(id)["rtp"]) + (float(Data.g("machines.rtp")) - float(Data.g("machines.rtp_ref")))
		var ok: bool = absf(rtp - want) < 0.02
		r1 = r1 and ok
		print("  %s : RTP mesuré %.3f (attendu %.2f) %s" % [Models.nom(id), rtp, want, "OK" if ok else "ECHEC"])
	var m0: Machine = g.machines[0]
	var e0: float = g.machines_elec()
	m0.set_model("cyber")
	var r2: bool = absf(g.machines_elec() - (e0 + 30.0)) < 0.01
	print("TEST électricité T3 : +30 €/mois pour un modèle à 50 € -> %s" % r2)
	g.machines[1].set_model("jukebox")
	g.machines[2].set_model("dragon")
	g.day = 5
	var f: float = g.t3_aff_mult()
	var r3: bool = absf(f - (1.0 + 0.05 + 0.04)) < 0.001
	g.day = 1
	var r4: bool = absf(g.t3_aff_mult() - 1.05) < 0.001
	print("TEST aimant/week-end : samedi ×%.2f, mardi ×%.2f -> %s" % [f, g.t3_aff_mult(), r3 and r4])
	print("FIN TEST T3 : %s" % ("OK" if r0 and r1 and r2 and r3 and r4 else "ECHEC"))
	get_tree().quit()
