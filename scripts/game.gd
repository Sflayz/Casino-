class_name Game extends Node2D
signal back_to_menu
const ROOM := Vector2(0, 44)
const FIT := 1.125
static var DOOR := Vector2i(7, 11)
const COUNTER := Vector2i(11, 9)
const SLOTS := [3, 5, 7, 9, 11, 13]
const QUEUE_SPOTS := [Vector2i(12, 8), Vector2i(12, 7), Vector2i(12, 6), Vector2i(12, 5), Vector2i(12, 4)]
const JOURS := TimeManager.JOURS
const JOURS_LONG := TimeManager.JOURS_LONG

var auto := false
var bot := false
var idle_fast := false
var t: float:
	get: return TimeManager.t
	set(v): TimeManager.t = v
var day: int:
	get: return TimeManager.day
	set(v): TimeManager.day = v
var speed: int:
	get: return TimeManager.speed
	set(v): TimeManager.speed = v
var phase: String:
	get: return TimeManager.phase
	set(v): TimeManager.phase = v
var money: float:
	get: return EconomyManager.money
	set(v): EconomyManager.money = v
var st: Dictionary:
	get: return EconomyManager.st
	set(v): EconomyManager.st = v
var reviews: Array:
	get: return PrestigeManager.reviews
var world: Node2D
var vp: SubViewport
var cam: Camera2D
const VIEW := Vector2(960, 452)
var machines: Array = []
var clients: Array = []
var queue: Array = []
var lobby: Array = []
var puddles: Array = []
var arrivals: Array = []
var arr_i := 0
var solid := {}
var astar: AStarGrid2D
var ents: Node2D
var cm: CanvasModulate
var door_light: Sprite2D
var shake := 0.0
var player: Player
var atms: Array = []
var hud
var cum_table: Array = []
var cum_tables := {}
var leak_t := 120.0
var minigame_open := false
var log_lines: Array = []
var last_bilan: Dictionary = {}
var work_progress := 0.0
var work_target: Dictionary = {}
var bot_repair := {}
var counter_spr: Sprite2D
var sign_letters: Array = []
var flicker := 0.0
var ob := Onboarding.new()
var staff_nodes := {}
var builder: Builder
var pause_room := {}
var pause_cells: Array = []
var bar := {}              # {"tile": Vector2i, "nodes": Array}
var cols := 16
var rows := 12             # largeur de la salle en tuiles (16 → 24 avec l'Extension 1)
var room_view: RoomView
var sign_board: Control
var cheat_stolen := 0.0
var cheat_caught := 0
var bins_extra: Array = []     # poubelles achetées : {"tile", "node"}
var table := {}            # table de Blackjack : {"tile", "nodes"}
var table_occ := {}
var roul := {}             # table de Roulette : {"tile", "nodes"}
var roul_occ := {}
var pok := {}
var pok_occ := {}
var derby = null
var derby_occ := {}
var derby_comm := -1.0
var wheel := {}            # {"tile": Vector2i, "nodes": Array, "disc": Sprite2D}
var wheel_occ = null
var bar_occ := {}          # case de siège -> client
var caisse_lock := 0
static var story_enabled := true
var story_queue: Array = []
var story_node: Story = null
var hint: Node2D

func _ready() -> void:
	if not GameManager.resume:
		GameManager.new_game(GameManager.difficulty)
	GameManager.resume = false
	_build_viewport()
	_build_table()
	_build_world()
	var loaded := not SaveManager.pending.is_empty()
	SaveManager.apply_world(self)
	if auto:
		_start_day()
	else:
		_enter_prep(true)
		UI.play_music("taudis")
	if not auto and ((day == 0 and not GameManager.skip_onboarding and not loaded) or (loaded and ob.active)):
		_setup_onboarding()
	if not auto:
		hud = load("res://scripts/hud.gd").new()
		add_child(hud)
		hud.setup(self)
		builder = Builder.new()
		builder.setup(self)
		msg("Avant l'ouverture : éponge, répare, installe-toi. Les portes ouvrent quand tu le décides.", UI.GOLD_L)

func _setup_onboarding() -> void:
	ob.active = true
	for i in maxi(0, 3 - ob.flaques):
		_spawn_puddle(true)
	var m: Machine = machines[2]
	if not ob.repare and m.owned:
		m.set_state("broken")
		m.broke_t = 0.0
	hint = Hint.new()
	hint.z_index = 300
	world.add_child(hint)

func hint_target() -> Variant:
	if not ob.active or not GameManager.settings.get("rappels", true):
		return null
	if not ob.done(0) and not puddles.is_empty():
		return center_of(puddles[0]["tile"]) + Vector2(0, -14)
	if not ob.done(1):
		for m in machines:
			if m.owned and m.state == "broken":
				return m.position + Vector2(0, -46)
	if not ob.done(2) and not queue.is_empty():
		return Vector2(COUNTER.x * 32 + 48, COUNTER.y * 32 - 8)
	return null

# ------------------------------------------------------------------ monde
func _build_table() -> void:
	var mm: Dictionary = Data.g("machines")
	var adj: float = float(mm["rtp"]) - float(mm["rtp_ref"])     # réglage RTP du joueur (±3 %), appliqué à tous les modèles
	cum_tables = {}
	for id in mm["modeles"].keys():
		var info: Dictionary = mm["modeles"][id]
		var tab: Array = mm["tables"][info["table"]]
		var base := 0.0
		for r in tab:
			base += r[0] * r[1]
		var k: float = (float(info["rtp"]) + adj) / base
		var cum := 0.0
		var ct := []
		for r in tab:
			cum += r[1] * k
			ct.append([cum, int(r[0])])
		cum_tables[id] = ct
	cum_table = cum_tables["rouillee"]

func roll(model: String = "rouillee") -> int:
	var r := Data.rng.randf()
	for e in cum_tables[model]:
		if r < e[0]:
			return e[1]
	return 0

func reduction(mult: int) -> float:
	var val := 0.0
	var keys: Array = Data.g("frustration.reduction_gain").keys()
	keys.sort_custom(func(a, b): return int(a) < int(b))
	for key in keys:
		if mult >= int(key):
			val = Data.g("frustration.reduction_gain")[key]
	return val

func _build_world() -> void:
	DOOR = Vector2i(7, 11)
	rows = 12
	var view := RoomView.new()
	room_view = view
	world.add_child(view)
	ents = Node2D.new()
	ents.y_sort_enabled = true
	world.add_child(ents)
	# murs et obstacles
	solid.clear()
	for y in 12:
		for x in 16:
			if y < 2 or y == 11 or x == 0 or x == 15:
				solid[Vector2i(x, y)] = true
	solid.erase(DOOR)
	for x in 3:
		solid[Vector2i(COUNTER.x + x, COUNTER.y)] = true
	solid[Vector2i(1, 2)] = true
	solid[Vector2i(14, 2)] = true
	# décor
	counter_spr = Sprite2D.new()
	counter_spr.texture = UI.tex("counter")
	counter_spr.centered = false
	counter_spr.offset = Vector2(-48, -29)
	counter_spr.position = Vector2(COUNTER.x * 32 + 48, COUNTER.y * 32 + 29)
	ents.add_child(counter_spr)
	_add_prop("plant", Vector2i(1, 2))
	_add_prop("bin", Vector2i(14, 2))
	var board := UI.nine("ui_panel_slim", Rect2(7 * 32 + 16 - 90, 4, 180, 40), 8)
	board.z_index = -16
	sign_board = board
	world.add_child(board)
	var seq := ["C", "A", "S", "I", "N", "O"]
	for i in seq.size():
		var ls := Sprite2D.new()
		ls.texture = UI.tex("logo_%s%s" % [seq[i], "_off" if seq[i] in ["A", "I"] else ""])
		ls.centered = false
		ls.scale = Vector2(0.5, 0.5)
		ls.position = Vector2(7 * 32 + 16 - 86 + i * 28, 1)
		ls.z_index = -15
		world.add_child(ls)
		sign_letters.append({"s": ls, "ch": seq[i]})
	var sl := PointLight2D.new()
	sl.texture = UI.tex("light")
	sl.color = UI.PINK
	sl.energy = 0.9
	sl.texture_scale = 1.6
	sl.position = Vector2(8 * 32, 40)
	world.add_child(sl)
	var lamp := PointLight2D.new()
	lamp.texture = UI.tex("light")
	lamp.color = Color("ffcf80")
	lamp.energy = 0.5
	lamp.texture_scale = 2.4
	lamp.position = Vector2(8 * 32, 6 * 32)
	world.add_child(lamp)
	cm = CanvasModulate.new()
	cm.color = Color(0.52, 0.46, 0.66)
	world.add_child(cm)
	door_light = Sprite2D.new()
	door_light.texture = UI.tex("doorlight")
	door_light.centered = false
	door_light.scale = Vector2(2, 2)
	door_light.position = Vector2(DOOR.x * 32 - 16, DOOR.y * 32 - 48)
	door_light.z_index = 50
	world.add_child(door_light)
	# machines
	var n_owned: int = int(Data.g("machines.nombre"))
	for i in SLOTS.size():
		var m := Machine.new()
		ents.add_child(m)
		m.setup(self, i, Vector2i(SLOTS[i], 2), i < n_owned)
		machines.append(m)
		if i < n_owned:
			solid[m.tile] = true
	_rebuild_astar()
	player = Player.new()
	ents.add_child(player)
	player.setup(self, Vector2(12 * 32 + 16, 10 * 32 + 16))
	if auto:
		player.visible = false

func _add_prop(n: String, tile: Vector2i) -> void:
	var s := Sprite2D.new()
	s.texture = UI.tex(n)
	s.centered = false
	s.offset = Vector2(-16, -29)
	s.position = Vector2(tile.x * 32 + 16, tile.y * 32 + 29)
	ents.add_child(s)

func rebuild_astar() -> void:
	_rebuild_astar()

func machine_at(t: Vector2i):
	for m in machines:
		if m.owned and m.tile == t and m.visible:
			return m
	return null

func atm_at(t: Vector2i):
	for a in atms:
		if a.tile == t and a.visible:
			return a
	return null

func put_atm(t: Vector2i, existing = null) -> Atm:
	var a: Atm = existing
	if a == null:
		a = Atm.new()
		ents.add_child(a)
		a.setup(self, t)
		atms.append(a)
	a.tile = t
	a.position = Vector2(t.x * 32 + 16, t.y * 32 + 29)
	a.visible = true
	solid[t] = true
	_rebuild_astar()
	return a

func remove_atm(a: Atm) -> void:
	solid.erase(a.tile)
	atms.erase(a)
	a.queue_free()
	_rebuild_astar()

func atm_limit() -> int:
	return int(Data.g("atm.max_par_palier")[clampi(GameManager.tier, 0, 4)])

func atm_plafond() -> float:
	return float(Data.g("atm.plafonds")[clampi(GameManager.atm_level, 0, 2)])

# Un client à court de jetons passe au distributeur (si dispo) au lieu de repartir ruiné.
func try_atm(c: Client) -> bool:
	if atms.is_empty() or c.state == Client.S.LEAVE:
		return false
	var lim: int = Data.g("atm.retraits_max_par_visite")[clampi(GameManager.tier, 0, 4)]
	if c.atm_uses >= lim:
		return false
	var proba: float = Data.g("atm.proba").get(c.profil, 0.0)
	if Data.rng.randf() >= proba:
		c.atm_uses = lim          # a refusé : ne retente pas
		return false
	var best: Atm = null
	for a in atms:
		if a.state != "broken" and a.free_slots() > 0 and (best == null or a.line.size() < best.line.size()):
			best = a
	if best == null:
		return false
	if c.machine != null:
		if c.machine.occupant == c:
			c.machine.occupant = null
			if c.machine.state != "broken":
				c.machine.set_state("idle")
		c.machine = null
	c.atm = best
	c.atm_uses += 1
	c.state = Client.S.ATM
	c.turn_active = false
	c.set_bubble(-1)
	best.line.append(c)
	var f := best.front()
	var slot := f
	if best.line.size() > 1:
		slot = Vector2i(f.x + 1, f.y) if not solid.has(Vector2i(f.x + 1, f.y)) else Vector2i(f.x - 1, f.y)
	c.go_to(slot)
	return true

func atm_withdraw(a: Atm, c: Client) -> void:
	if not is_instance_valid(c) or c.state != Client.S.ATM:
		return
	var pr: Array = Data.g("atm.part_budget")
	var amount := roundf(Data.rng.randf_range(pr[0], pr[1]) * c.budget_init / 10.0) * 10.0
	amount = clampf(amount, 10.0, atm_plafond())
	var fee_pct: float = GameManager.atm_fee
	var fee: float = amount * fee_pct
	money += fee
	c.budget += amount - fee
	c.budget0 += amount - fee
	c.atm = null
	if fee_pct > 0.04:
		c.bump(5.0)
		c.fee_high = true
	elif fee_pct <= 0.0:
		c.fee_free = true
	st["atm_retraits"] += 1
	st["atm_total"] += amount
	st["atm_frais"] += fee
	a.retraits += 1
	a.total += amount
	c.ticket = true
	c.state = Client.S.LOBBY
	c.wait_start = t
	lobby.append(c)
	_lobby_wander(c)
	UI.sfx("coin", 1.2, -8.0, a.position)
	_popup(a.position + Vector2(0, -50), "Ticket %d €" % int(amount - fee), UI.CYAN, 1)
	if Data.rng.randf() < float(Data.g("atm.panne_par_retrait")) * GameManager.diff()["pannes"]:
		a.break_down()

# ------------------------------------------------------------------ table de Blackjack (J5)
func table_cells(t: Vector2i) -> Array:
	var out: Array = []
	for i in 3:
		for j in 2:
			out.append(Vector2i(t.x + i, t.y + j))
	return out

func table_seat_tiles(t: Vector2i) -> Array:
	return [Vector2i(t.x, t.y + 2), Vector2i(t.x + 1, t.y + 2), Vector2i(t.x + 2, t.y + 2), Vector2i(t.x - 1, t.y + 1), Vector2i(t.x + 3, t.y + 1)]

func table_post() -> Vector2:
	var t: Vector2i = table["tile"]
	return Vector2((t.x + 1) * 32 + 16, (t.y - 1) * 32 + 16)

func put_table(t: Vector2i) -> void:
	var s := Sprite2D.new()
	s.texture = UI.tex("table_bj")
	s.centered = false
	s.position = Vector2(t.x * 32, t.y * 32)
	s.z_index = -9
	world.add_child(s)
	table = {"tile": t, "nodes": [s]}
	for c in table_cells(t):
		solid[c] = true
	_rebuild_astar()

func remove_table() -> void:
	if table.is_empty():
		return
	for n in table["nodes"]:
		n.queue_free()
	for c in table_cells(table["tile"]):
		solid.erase(c)
	table = {}
	table_occ.clear()
	_rebuild_astar()

# Croupiers triés par numéro : le premier sert le Blackjack s'il existe, puis la Roulette.
func croupier_kinds() -> Array:
	var kinds: Array = []
	if not table.is_empty():
		kinds.append("bj")
	if not roul.is_empty():
		kinds.append("roul")
	if not pok.is_empty():
		kinds.append("pok")
	return kinds

func croupier_ids() -> Array:
	var ids: Array = []
	for e in StaffManager.roster:
		if e["role"] == "croupier":
			ids.append(e["id"])
	ids.sort()
	return ids

# Niveau du croupier en poste à la table donnée (0 = table fermée).
func croupier_level(kind: String = "bj") -> int:
	var kinds := croupier_kinds()
	var ki := kinds.find(kind)
	if ki < 0:
		return 0
	var ids := croupier_ids()
	if ki >= ids.size():
		return 0
	var s = staff_nodes.get(ids[ki], null)
	if s != null and is_instance_valid(s) and s.state == "idle" and not StaffManager.exhausted(s.e):
		return int(s.e["niveau"])
	return 0

func _table_free_seat():
	for s in table_seat_tiles(table["tile"]):
		var o = table_occ.get(s, null)
		if o == null or not is_instance_valid(o) or o.state != Client.S.TABLE:
			return s
	return null

func try_table(c: Client) -> bool:
	if table.is_empty() or c.state != Client.S.PLAY or c.table_refused or phase != "play":
		return false
	var b: Dictionary = Data.g("blackjack")
	if c.budget < float(b["budget_min"]) or croupier_level() == 0:
		return false
	if Data.rng.randf() >= float(b["proba_visite"].get(c.profil, 0.2)):
		c.table_refused = true
		return false
	var seat = _table_free_seat()
	if seat == null:
		return false
	if c.machine != null:
		if c.machine.occupant == c:
			c.machine.occupant = null
			if c.machine.state != "broken":
				c.machine.set_state("idle")
		c.machine = null
	c.state = Client.S.TABLE
	c.table_kind = "bj"
	c.turn_active = false
	c.table_seat = seat
	c.hands_left = Data.rng.randi_range(int(b["mains"][0]), int(b["mains"][1]))
	c.hand_t = 0.0
	table_occ[seat] = c
	c.set_bubble(-1)
	c.go_to(seat)
	return true

# ------------------------------------------------------------------ roulette (J5)
func roul_cells(t: Vector2i) -> Array:
	var out: Array = []
	for i in 4:
		for j in 2:
			out.append(Vector2i(t.x + i, t.y + j))
	return out

func roul_seat_tiles(t: Vector2i) -> Array:
	return [Vector2i(t.x, t.y + 2), Vector2i(t.x + 1, t.y + 2), Vector2i(t.x + 2, t.y + 2), Vector2i(t.x + 3, t.y + 2), Vector2i(t.x - 1, t.y + 1), Vector2i(t.x + 4, t.y + 1)]

func roul_post() -> Vector2:
	var t: Vector2i = roul["tile"]
	return Vector2((t.x + 1) * 32 + 16, (t.y - 1) * 32 + 16)

func put_roul(t: Vector2i) -> void:
	var s := Sprite2D.new()
	s.texture = UI.tex("table_roul")
	s.centered = false
	s.position = Vector2(t.x * 32, t.y * 32)
	s.z_index = -9
	world.add_child(s)
	roul = {"tile": t, "nodes": [s]}
	for c in roul_cells(t):
		solid[c] = true
	_rebuild_astar()

func remove_roul() -> void:
	if roul.is_empty():
		return
	for n in roul["nodes"]:
		n.queue_free()
	for c in roul_cells(roul["tile"]):
		solid.erase(c)
	roul = {}
	roul_occ.clear()
	_rebuild_astar()

func try_roul(c: Client) -> bool:
	if roul.is_empty() or c.state != Client.S.PLAY or c.roul_refused or phase != "play":
		return false
	var b: Dictionary = Data.g("roulette")
	if c.budget < float(b["budget_min"]) or croupier_level("roul") == 0:
		return false
	if Data.rng.randf() >= float(b["proba_visite"].get(c.profil, 0.2)):
		c.roul_refused = true
		return false
	var seat = null
	for s in roul_seat_tiles(roul["tile"]):
		var o = roul_occ.get(s, null)
		if o == null or not is_instance_valid(o) or o.state != Client.S.TABLE:
			seat = s
			break
	if seat == null:
		return false
	if c.machine != null:
		if c.machine.occupant == c:
			c.machine.occupant = null
			if c.machine.state != "broken":
				c.machine.set_state("idle")
		c.machine = null
	c.state = Client.S.TABLE
	c.table_kind = "roul"
	c.turn_active = false
	c.table_seat = seat
	c.hands_left = Data.rng.randi_range(int(b["mains"][0]), int(b["mains"][1]))
	c.hand_t = 0.0
	roul_occ[seat] = c
	c.set_bubble(-1)
	c.go_to(seat)
	return true

func roul_spin(c: Client) -> void:
	var b: Dictionary = Data.g("roulette")
	var lvl := croupier_level("roul")
	if lvl == 0:
		c.hands_left = 0
	else:
		var bet: float = clampf(round(c.budget * Data.rng.randf_range(float(b["mise_pct"][0]), float(b["mise_pct"][1])) / 5.0) * 5.0, float(b["mise_min"]), float(b["mise_max"]))
		if bet > c.budget:
			c.hands_left = 0
		else:
			var win: bool = Data.rng.randf() < 18.0 / 37.0          # chance simple : avantage maison 2,7 %
			c.budget += bet if win else -bet
			money += -bet if win else bet
			st["roul_tours"] += 1
			st["roul_net"] += -bet if win else bet
			c.frust = clampf(c.frust + float(b["frust_gain"] if win else b["frust_perte"]), 0.0, 100.0)
			if bet >= 50.0:
				_popup(c.position + Vector2(0, -34), "%s%d €" % ["+" if win else "-", int(bet)], UI.GOLD_L if win else UI.DIM, 1)
			c.hands_left -= 1
	c.hand_t = 0.0
	if c.hands_left <= 0:
		roul_occ.erase(c.table_seat)
		c.roul_refused = true
		c.table_kind = "bj"
		c.state = Client.S.LOBBY
		c.wait_start = t
		lobby.append(c)
		_lobby_wander(c)

# ------------------------------------------------------------------ pokette (J5)
func pok_cells(t: Vector2i) -> Array:
	var out: Array = []
	for i in 3:
		for j in 2:
			out.append(Vector2i(t.x + i, t.y + j))
	return out

func pok_seat_tiles(t: Vector2i) -> Array:
	return [Vector2i(t.x, t.y + 2), Vector2i(t.x + 1, t.y + 2), Vector2i(t.x + 2, t.y + 2), Vector2i(t.x - 1, t.y), Vector2i(t.x - 1, t.y + 1), Vector2i(t.x + 3, t.y + 1)]

func pok_post() -> Vector2:
	var t: Vector2i = pok["tile"]
	return Vector2((t.x + 1) * 32 + 16, (t.y - 1) * 32 + 16)

func put_pok(t: Vector2i) -> void:
	var s := Sprite2D.new()
	s.texture = UI.tex("table_pok")
	s.centered = false
	s.position = Vector2(t.x * 32, t.y * 32)
	s.z_index = -9
	world.add_child(s)
	pok = {"tile": t, "nodes": [s]}
	for c in pok_cells(t):
		solid[c] = true
	_rebuild_astar()

func remove_pok() -> void:
	if pok.is_empty():
		return
	for n in pok["nodes"]:
		n.queue_free()
	for c in pok_cells(pok["tile"]):
		solid.erase(c)
	pok = {}
	pok_occ.clear()
	_rebuild_astar()

func try_pok(c: Client) -> bool:
	if pok.is_empty() or c.state != Client.S.PLAY or c.pok_refused or phase != "play":
		return false
	var b: Dictionary = Data.g("poker")
	if c.budget < float(b["budget_min"]) or croupier_level("pok") == 0:
		return false
	if Data.rng.randf() >= float(b["proba_visite"].get(c.profil, 0.2)):
		c.pok_refused = true
		return false
	var seat = null
	for s in pok_seat_tiles(pok["tile"]):
		var o = pok_occ.get(s, null)
		if o == null or not is_instance_valid(o) or o.state != Client.S.TABLE:
			seat = s
			break
	if seat == null:
		return false
	if c.machine != null:
		if c.machine.occupant == c:
			c.machine.occupant = null
			if c.machine.state != "broken":
				c.machine.set_state("idle")
		c.machine = null
	c.state = Client.S.TABLE
	c.table_kind = "pok"
	c.turn_active = false
	c.table_seat = seat
	c.hands_left = Data.rng.randi_range(int(b["mains"][0]), int(b["mains"][1]))
	c.hand_t = 0.0
	pok_occ[seat] = c
	c.set_bubble(-1)
	c.go_to(seat)
	return true

func pok_spin(c: Client) -> void:
	var b: Dictionary = Data.g("poker")
	var lvl := croupier_level("pok")
	if lvl == 0:
		c.hands_left = 0
	else:
		var bet: float = clampf(round(c.budget * Data.rng.randf_range(float(b["mise_pct"][0]), float(b["mise_pct"][1])) / 5.0) * 5.0, float(b["mise_min"]), float(b["mise_max"]))
		if bet > c.budget:
			c.hands_left = 0
		else:
			# Les joueurs s'affrontent entre eux : la banque ne prélève que le rake (zéro risque).
			var win: bool = Data.rng.randf() < 0.5
			var rake: float = bet * float(b["rake"]) * 2.0
			c.budget += (bet if win else -bet) - rake
			money += rake
			st["pok_mains"] += 1
			st["pok_net"] += rake
			c.frust = clampf(c.frust + float(b["frust_gain"] if win else b["frust_perte"]), 0.0, 100.0)
			if bet >= 100.0:
				_popup(c.position + Vector2(0, -34), "%s%d €" % ["+" if win else "-", int(bet)], UI.GOLD_L if win else UI.DIM, 1)
			c.hands_left -= 1
	c.hand_t = 0.0
	if c.hands_left <= 0:
		pok_occ.erase(c.table_seat)
		c.pok_refused = true
		c.table_kind = "bj"
		c.state = Client.S.LOBBY
		c.wait_start = t
		lobby.append(c)
		_lobby_wander(c)

# ------------------------------------------------------------------ derby mécanique rétro (J7)
func derby_cells(t: Vector2i) -> Array:
	var out: Array = []
	for i in 4:
		for j in 3:
			out.append(Vector2i(t.x + i, t.y + j))
	return out

func derby_seat_tiles(t: Vector2i) -> Array:
	return [Vector2i(t.x, t.y + 3), Vector2i(t.x + 1, t.y + 3), Vector2i(t.x + 2, t.y + 3), Vector2i(t.x + 3, t.y + 3), Vector2i(t.x - 1, t.y + 1), Vector2i(t.x + 4, t.y + 1)]

func derbies() -> Array:
	return [] if derby == null else [derby]

func derby_commission() -> float:
	if derby_comm < 0.0:
		derby_comm = float(Data.g("derby.comm"))
	return derby_comm

func put_derby(t: Vector2i) -> void:
	derby = Derby.new()
	world.add_child(derby)
	derby.setup(self, t)
	for c in derby_cells(t):
		solid[c] = true
	_rebuild_astar()

func remove_derby() -> void:
	if derby == null:
		return
	for c in derby_cells(derby.tile):
		solid.erase(c)
	for o in derby_occ.values():
		if is_instance_valid(o) and o.state == Client.S.TABLE:
			o.hands_left = 0
	derby.queue_free()
	derby = null
	derby_occ.clear()
	_rebuild_astar()

func try_derby(c: Client) -> bool:
	if derby == null or c.state != Client.S.PLAY or c.derby_refused or phase != "play" or derby.state == "broken":
		return false
	var b: Dictionary = Data.g("derby")
	if c.budget < float(b["budget_min"]):
		return false
	var dmult: float = clampf(1.0 - (derby_commission() - float(b["comm"])) * 5.0, 0.85, 1.15)   # commission basse = plus de joueurs (hypothèse)
	if Data.rng.randf() >= float(b["proba_visite"].get(c.profil, 0.2)) * dmult:
		c.derby_refused = true
		return false
	var seat = null
	for s in derby_seat_tiles(derby.tile):
		var o = derby_occ.get(s, null)
		if o == null or not is_instance_valid(o) or o.state != Client.S.TABLE:
			seat = s
			break
	if seat == null:
		return false
	if c.machine != null:
		if c.machine.occupant == c:
			c.machine.occupant = null
			if c.machine.state != "broken":
				c.machine.set_state("idle")
		c.machine = null
	c.state = Client.S.TABLE
	c.table_kind = "derby"
	c.turn_active = false
	c.table_seat = seat
	c.hands_left = Data.rng.randi_range(int(b["courses"][0]), int(b["courses"][1]))
	c.hand_t = 0.0
	derby_occ[seat] = c
	c.set_bubble(-1)
	c.go_to(seat)
	return true

func _derby_pick() -> int:
	var w: Array = Data.g("derby.poids_normal")
	var r := Data.rng.randf()
	var acc := 0.0
	for i in 5:
		acc += float(w[i])
		if r < acc:
			return i
	return 4

# Fin de course : chaque parieur assis a misé sur un cheval ; cote affichée = (1 - commission) / proba réelle.
func derby_resolve(d, winner: int) -> void:
	var b: Dictionary = Data.g("derby")
	var od: Array = Derby.odds(derby_commission())
	var active := 0
	for s in derby_seat_tiles(d.tile):
		var c = derby_occ.get(s, null)
		if c == null or not is_instance_valid(c) or c.state != Client.S.TABLE or not c.path.is_empty():
			continue
		active += 1
		var bet: float = clampf(round(c.budget * Data.rng.randf_range(float(b["mise_pct"][0]), float(b["mise_pct"][1])) / 5.0) * 5.0, float(b["mise_min"]), float(b["mise_max"]))
		if bet > c.budget:
			c.hands_left = 0
		else:
			var h := _derby_pick()
			var win: bool = h == winner
			var net: float = bet if not win else -bet * (float(od[h]) - 1.0)
			c.budget -= net
			money += net
			st["derby_net"] += net
			st["derby_courses"] += 1
			c.frust = clampf(c.frust + float(b["frust_gain"] if win else b["frust_perte"]) * (float(b["frust_comm_x"]) if derby_commission() > 0.13 else 1.0), 0.0, 100.0)
			if bet >= 100.0 or win and bet * float(od[h]) >= 300.0:
				_popup(c.position + Vector2(0, -34), "%s%d €" % ["+" if win else "-", int(absf(bet * (float(od[h]) - 1.0)) if win else bet)], UI.GOLD_L if win else UI.DIM, 1)
			c.hands_left -= 1
		if c.hands_left <= 0:
			derby_occ.erase(c.table_seat)
			c.derby_refused = true
			c.table_kind = "bj"
			c.state = Client.S.LOBBY
			c.wait_start = t
			lobby.append(c)
			_lobby_wander(c)
	if active > 0 and Data.rng.randf() < float(b["panne"]) and d.state != "broken":
		d.break_down()
		for o in derby_occ.values():
			if is_instance_valid(o) and o.state == Client.S.TABLE:
				o.hands_left = 0

func table_hand(c: Client) -> void:
	var b: Dictionary = Data.g("blackjack")
	var lvl := croupier_level()
	if lvl == 0:
		c.hands_left = 0
	else:
		var cap: float = float(b["mise_max"][lvl - 1])
		var bet: float = clampf(round(c.budget * Data.rng.randf_range(float(b["mise_pct"][0]), float(b["mise_pct"][1])) / 5.0) * 5.0, float(b["mise_min"]), cap)
		if bet > c.budget:
			c.hands_left = 0
		else:
			var edge: float = float(b["edge"][lvl - 1])
			var win: bool = Data.rng.randf() < (1.0 - edge) / 2.0
			c.budget += bet if win else -bet
			money += -bet if win else bet
			st["bj_mains"] += 1
			st["bj_net"] += -bet if win else bet
			c.frust = clampf(c.frust + float(b["frust_gain"] if win else b["frust_perte"]), 0.0, 100.0)
			if bet >= 50.0:
				_popup(c.position + Vector2(0, -34), "%s%d €" % ["+" if win else "-", int(bet)], UI.GOLD_L if win else UI.DIM, 1)
			c.hands_left -= 1
	c.hand_t = 0.0
	if c.hands_left <= 0:
		table_occ.erase(c.table_seat)
		c.table_refused = true
		c.state = Client.S.LOBBY
		c.wait_start = t
		lobby.append(c)
		_lobby_wander(c)

# ------------------------------------------------------------------ roue (J6)
func wheel_cells(t: Vector2i) -> Array:
	return [t, t + Vector2i(1, 0), t + Vector2i(0, 1), t + Vector2i(1, 1)]

func wheel_spots(t: Vector2i) -> Array:
	return [Vector2i(t.x, t.y + 2), Vector2i(t.x + 1, t.y + 2)]

func put_wheel(t: Vector2i) -> void:
	var nodes: Array = []
	var s := Sprite2D.new()
	s.texture = UI.tex("wheel_stand")
	s.centered = false
	s.position = Vector2(t.x * 32, t.y * 32)
	s.z_index = -9
	world.add_child(s)
	nodes.append(s)
	var d := Sprite2D.new()
	d.texture = UI.tex("wheel_disc")
	d.position = Vector2(t.x * 32 + 32, t.y * 32 + 28)
	d.z_index = -8
	world.add_child(d)
	nodes.append(d)
	wheel = {"tile": t, "nodes": nodes, "disc": d}
	for c in wheel_cells(t):
		solid[c] = true
	_rebuild_astar()

func remove_wheel() -> void:
	if wheel.is_empty():
		return
	for n in wheel["nodes"]:
		n.queue_free()
	for c in wheel_cells(wheel["tile"]):
		solid.erase(c)
	wheel = {}
	wheel_occ = null
	_rebuild_astar()

func try_wheel(c: Client) -> bool:
	if wheel.is_empty() or c.state != Client.S.PLAY or c.wheel_refused or phase != "play":
		return false
	if GameManager.roue_error() != "" or c.wheel_spins >= int(Data.g("roue.max_tours_jour")):
		return false
	var T := GameManager.roue_ticket()
	if c.budget < T + 5.0:
		return false
	if wheel_occ != null and is_instance_valid(wheel_occ) and wheel_occ.state == Client.S.WHEEL:
		return false
	if Data.rng.randf() >= float(Data.g("roue.proba_visite").get(c.profil, 0.3)):
		c.wheel_refused = true
		return false
	if c.machine != null:
		if c.machine.occupant == c:
			c.machine.occupant = null
			if c.machine.state != "broken":
				c.machine.set_state("idle")
		c.machine = null
	c.state = Client.S.WHEEL
	c.turn_active = false
	c.wheel_t = 0.0
	wheel_occ = c
	c.set_bubble(-1)
	c.go_to(wheel_spots(wheel["tile"])[Data.rng.randi_range(0, 1)])
	return true

func wheel_spin(c: Client) -> void:
	if not is_instance_valid(c) or wheel.is_empty():
		return
	var cfg: Array = GameManager.roue_cfg
	var T := GameManager.roue_ticket()
	var idx := Data.rng.randi_range(0, 11)
	var lot: String = cfg[idx]
	var cost: float = GameManager.roue_lot_eur(lot)
	c.budget -= T
	money += T - cost
	if lot == "boisson":
		c.soif = 0.0
	else:
		c.budget += cost if lot != "perdu" else 0.0
	st["roue_tours"] += 1
	st["roue_ca"] += T
	st["roue_lots"] += cost
	c.wheel_spins += 1
	var disc: Sprite2D = wheel["disc"]
	var tw := create_tween()
	tw.tween_property(disc, "rotation", disc.rotation + TAU * 2.0 + float(idx) / 12.0 * TAU, 0.9).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	var win: bool = lot != "perdu"
	c.frust = clampf(c.frust + (-5.0 if win else 2.0), 0.0, 100.0)
	UI.sfx("coin" if win else "error", 1.0, -8.0, c.position)
	_popup(c.position + Vector2(0, -34), "%s%s" % [GameManager.ROUE_NOMS[lot], "" if lot == "perdu" else "  +%d €" % int(cost)], UI.GOLD_L if win else UI.DIM, 1 if not win else 2)
	c.state = Client.S.LOBBY
	c.wait_start = t
	wheel_occ = null
	lobby.append(c)
	_lobby_wander(c)

# ------------------------------------------------------------------ bar (C11)
func bar_cells(t: Vector2i) -> Array:
	var out: Array = []
	for i in 4:
		for j in 2:
			out.append(Vector2i(t.x + i, t.y + j))
	return out

func bar_seat_tiles(t: Vector2i) -> Array:
	return [Vector2i(t.x, t.y + 2), Vector2i(t.x + 1, t.y + 2), Vector2i(t.x + 2, t.y + 2), Vector2i(t.x + 3, t.y + 2), Vector2i(t.x - 1, t.y + 1), Vector2i(t.x + 4, t.y + 1)]

func bar_post() -> Vector2:
	var t: Vector2i = bar["tile"]
	return Vector2((t.x + 4) * 32 + 16, t.y * 32 + 16)

func put_bar(t: Vector2i) -> void:
	var nodes: Array = []
	var s := Sprite2D.new()
	s.texture = UI.tex("bar")
	s.centered = false
	s.position = Vector2(t.x * 32, t.y * 32)
	s.z_index = -11
	world.add_child(s)
	nodes.append(s)
	for st2 in bar_seat_tiles(t):
		var sp := Sprite2D.new()
		sp.texture = UI.tex("stool")
		sp.centered = false
		sp.position = Vector2(st2.x * 32 + 8, st2.y * 32 + 8)
		sp.z_index = -10
		world.add_child(sp)
		nodes.append(sp)
	bar = {"tile": t, "nodes": nodes}
	for c in bar_cells(t):
		solid[c] = true
	_rebuild_astar()

func remove_bar() -> void:
	if bar.is_empty():
		return
	for n in bar["nodes"]:
		n.queue_free()
	for c in bar_cells(bar["tile"]):
		solid.erase(c)
	bar = {}
	bar_occ.clear()
	_rebuild_astar()

func barman_present() -> bool:
	if bar.is_empty():
		return false
	for s in staff_nodes.values():
		if is_instance_valid(s) and s.e["role"] == "barman" and s.state == "idle" and not StaffManager.exhausted(s.e):
			return true
	return false

func _bar_free_seat():
	for s in bar_seat_tiles(bar["tile"]):
		var o = bar_occ.get(s, null)
		if o == null or not is_instance_valid(o) or o.state != Client.S.BAR:
			return s
	return null

# Un joueur assoiffé quitte sa machine pour boire un verre (si le bar est ouvert et qu'il reste une place).
func try_bar(c: Client) -> bool:
	if bar.is_empty() or c.state != Client.S.PLAY or c.bar_refused:
		return false
	if c.soif < float(Data.g("bar.seuil_soif")) or c.drinks >= int(Data.g("bar.verres_max")) or not barman_present():
		return false
	if Data.rng.randf() >= float(Data.g("bar.proba_visite").get(c.profil, 0.5)):
		c.bar_refused = true
		return false
	var seat = _bar_free_seat()
	if seat == null:
		return false
	if c.machine != null:
		if c.machine.occupant == c:
			c.machine.occupant = null
			if c.machine.state != "broken":
				c.machine.set_state("idle")
		c.machine = null
	c.state = Client.S.BAR
	c.turn_active = false
	c.bar_seat = seat
	c.bar_t = 0.0
	bar_occ[seat] = c
	c.set_bubble(-1)
	c.go_to(seat)
	return true

func bar_serve(c: Client) -> void:
	if not is_instance_valid(c) or c.state != Client.S.BAR:
		return
	var b: Dictionary = Data.g("bar")
	var cocktail: bool = c.budget_init >= float(b["cocktail"]["budget_min"]) and Data.rng.randf() < float(b["cocktail"]["part"]) * (1.5 if c.profil != "curieux" and c.profil != "mauvais_perdant" else 1.0)
	var d: Dictionary = b["cocktail"] if cocktail else b["soda"]
	var net: float = float(d["prix"]) * float(d["marge"])
	money += net
	st["bar_ca"] += float(d["prix"])
	st["bar_marge"] += net
	st["bar_verres"] += 1
	c.drinks += 1
	c.soif = 0.0
	c.bar_refused = false
	c.frust = maxf(0.0, c.frust - float(b["soulagement_frust"]))
	if c.drinks >= int(b["ivre_verres"]):
		c.mise_mult = float(b["ivre_mult"])
	else:
		c.mise_mult = float(b["euphorique_mult"])
	bar_occ.erase(c.bar_seat)
	c.state = Client.S.LOBBY
	c.wait_start = t
	lobby.append(c)
	_lobby_wander(c)
	UI.sfx("coin", 1.0, -8.0, c.position)
	_popup(c.position + Vector2(0, -34), "%s +%d €" % ["Cocktail" if cocktail else "Soda", int(net)], UI.PINK if cocktail else UI.CYAN, 1)

func free_machine():
	for m in machines:
		if not m.owned:
			return m
	return null

func put_machine(m: Machine, t: Vector2i) -> void:
	m.tile = t
	m.position = Vector2(t.x * 32 + 16, t.y * 32 + 29)
	m.visible = true
	solid[t] = true
	_rebuild_astar()

func put_pause(t: Vector2i) -> void:
	var s := Sprite2D.new()
	s.texture = UI.tex("pause_room")
	s.centered = false
	s.position = Vector2(t.x * 32, t.y * 32)
	s.z_index = -12
	world.add_child(s)
	pause_room = {"tile": t, "node": s}
	pause_cells = [t, t + Vector2i(1, 0), t + Vector2i(0, 1), t + Vector2i(1, 1)]

func remove_pause_nodes() -> void:
	if pause_room.has("node"):
		pause_room["node"].queue_free()
	pause_cells = []

func pause_spot() -> Vector2:
	var t: Vector2i = pause_room["tile"]
	return Vector2(t.x * 32 + 32, t.y * 32 + 40)

# vrai si, avec ces cases en plus (extra) et sans celles-ci (removed), l'entrée atteint le comptoir, la file et toutes les machines
func path_ok(extra: Array, removed: Array, targets_override: Array = []) -> bool:
	var a := AStarGrid2D.new()
	a.region = Rect2i(0, 0, cols, rows)
	a.cell_size = Vector2(1, 1)
	a.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_NEVER
	a.update()
	for c in solid.keys():
		if not removed.has(c):
			a.set_point_solid(c, true)
	for c in extra:
		a.set_point_solid(c, true)
	var start := entry_tile()
	var targets := [Vector2i(12, 8), Vector2i(12, 10)]
	for m in machines:
		if m.owned and m.visible and not removed.has(m.tile) and not extra.has(m.tile) or (m.owned and m.visible and false):
			targets.append(Vector2i(m.tile.x, m.tile.y + 1))
	if targets_override.is_empty():
		for e in extra:
			targets.append(Vector2i(e.x, e.y + 1))
	else:
		targets.append_array(targets_override)
	for t in targets:
		if a.is_point_solid(t) or a.is_point_solid(start):
			return false
		if a.get_id_path(start, t).is_empty():
			return false
	return true

func _rebuild_astar() -> void:
	astar = AStarGrid2D.new()
	astar.region = Rect2i(0, 0, cols, rows)
	astar.cell_size = Vector2(1, 1)
	astar.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_NEVER
	astar.update()
	for c in solid.keys():
		astar.set_point_solid(c, true)

func entry_tile() -> Vector2i:
	return DOOR + Vector2i(0, -1)

func fit() -> float:
	return FIT if rows <= 12 else (0.75 if rows <= 18 else 0.58)

func tile_of(p: Vector2) -> Vector2i:
	return Vector2i(int(floor(p.x / 32.0)), int(floor(p.y / 32.0)))

func center_of(c: Vector2i) -> Vector2:
	return Vector2(c.x * 32 + 16, c.y * 32 + 16)

func find_path(a: Vector2i, b: Vector2i) -> Array:
	a = Vector2i(clampi(a.x, 0, cols - 1), clampi(a.y, 0, rows - 1))
	if astar.is_point_solid(a):
		astar.set_point_solid(a, false)
		var p: Array = astar.get_id_path(a, b)
		astar.set_point_solid(a, true)
		return _to_px(p)
	return _to_px(astar.get_id_path(a, b))

func _to_px(ids: Array) -> Array:
	var out: Array = []
	for i in ids.size():
		if i == 0:
			continue
		out.append(center_of(ids[i]))
	return out

func player_blocked(p: Vector2) -> bool:
	var c := tile_of(p)
	return solid.has(c) or c == DOOR or c.x < 1 or c.x > cols - 2 or c.y < 2 or c.y > rows - 2

func can_move() -> bool:
	return phase != "faillite" and not (builder != null and builder.active) and not minigame_open and not (hud != null and hud.bilan_open)

# ------------------------------------------------------------------ journée
func _enter_prep(first := false) -> void:
	phase = "prep"
	t = 0.0
	for c in clients.duplicate():
		remove_client(c)
	queue.clear()
	lobby.clear()
	_clear_staff()
	StaffManager.gen_pool()
	EconomyManager.new_day_stats()

func open_doors() -> void:
	if phase != "prep":
		return
	_start_day()
	UI.sfx("newday")
	msg("%s — les portes ouvrent à 09:30." % JOURS_LONG[day % 7], UI.GOLD_L)

func _clear_staff() -> void:
	for s in staff_nodes.values():
		s.queue_free()
	staff_nodes.clear()

func staff_gone(s: Staff) -> void:
	staff_nodes.erase(s.e["id"])
	s.queue_free()

func _sync_staff() -> void:
	for e in StaffManager.roster:
		# Le personnel travaille de l'ouverture à la fermeture, sans partir avant.
		var present: bool = (phase == "play" or phase == "closing") and e["absent"] == 0
		var node = staff_nodes.get(e["id"], null)
		if present and node == null:
			e["energie"] = 100.0
			var s := Staff.new()
			ents.add_child(s)
			s.setup(self, e)
			staff_nodes[e["id"]] = s
		elif not present and node != null and node.state != "leaving":
			node.leave()

func _start_day() -> void:
	t = 0.0
	for e in StaffManager.roster:
		e["energie"] = 100.0
	arr_i = 0
	phase = "play"
	EconomyManager.new_day_stats()
	_gen_arrivals()
	_hotel_morning()
	leak_t = Data.rng.randf_range(100, 180) * leak_mult()
	_roll_event()

# Événements aléatoires (I11) : au plus un tous les 3-5 jours, annoncé au moment où il survient.
var event_today := ""
var event_t := 0.0
var blackout_t := 0.0
var days_since_event := 3

func _roll_event() -> void:
	event_today = ""
	blackout_t = 0.0
	days_since_event += 1
	var ev: Dictionary = Data.g("evenements")
	if day < int(ev["jour_min"]) or days_since_event < int(ev["espacement_min"]):
		return
	if Data.rng.randf() > float(ev["proba_par_jour"]):
		return
	var kinds: Array = ["coupure", "bus", "fuite"]
	if GameManager.tier >= int(Data.g("tricheur.palier_min")) and (not machines.is_empty()):
		kinds.append("tricheur")
	event_today = kinds[Data.rng.randi() % kinds.size()]
	event_t = Data.rng.randf_range(90.0, 360.0)
	days_since_event = 0
	if event_today == "bus":
		for i in int(ev["bus_clients"]):
			arrivals.append(event_t + Data.rng.randf_range(0.0, 50.0))
		arrivals.sort()

func _fire_event() -> void:
	var ev: Dictionary = Data.g("evenements")
	match event_today:
		"coupure":
			blackout_t = float(ev["coupure_min"])
			msg("Coupure de courant ! Les machines s'arrêtent, les clients s'impatientent.", UI.RED)
			UI.sfx("error", 0.8, -6.0)
		"bus":
			msg("Un bus de touristes se gare devant le casino !", UI.GOLD_L)
			UI.sfx("door", 1.0, -8.0)
		"tricheur":
			_spawn_client()
			var cl: Client = clients[clients.size() - 1]
			cl.cheater = true
			cl.cheat_rate = Data.rng.randf_range(float(Data.g("tricheur.gain_h")[0]), float(Data.g("tricheur.gain_h")[1]))
			cl.budget = roundf(Data.rng.randf_range(float(Data.g("tricheur.budget")[0]), float(Data.g("tricheur.budget")[1])))
			cl.budget0 = cl.budget
			cl.cheat_stay = float(Data.g("tricheur.sejour_min"))
		"fuite":
			msg("Grosse fuite au plafond : le sol est trempé !", UI.CYAN)
			for i in int(ev["fuite_flaques"]):
				_spawn_puddle()
	event_today += "!"

func leak_mult() -> float:
	return float(Data.g("renovation.fuite_x")) if GameManager.renovated else 1.0

func apply_renovation() -> void:
	for e in sign_letters:
		e["s"].texture = UI.tex("logo_%s" % e["ch"])
		e["s"].modulate = Color(1.7, 1.7, 1.7)

func _gen_arrivals() -> void:
	var pj: Array = Data.g("affluence.par_palier")[clampi(GameManager.tier, 0, 4)]
	var lo: float = pj[0]
	var hi: float = pj[1]
	var amin: float = Data.g("affluence.note_min")
	var amax: float = Data.g("affluence.note_max")
	var f_note: float = lerpf(amin, amax, clampf(PrestigeManager.rating() / 5.0, 0.0, 1.0))
	var aff: float = Data.g("affluence.jours")[JOURS[day % 7]]
	var f_ren: float = float(Data.g("renovation.affluence_x")) if GameManager.renovated else 1.0
	var f_roue: float = GameManager.roue_aff() if (not wheel.is_empty() and GameManager.roue_error() == "") else 1.0
	var n := int(round(Data.rng.randf_range(lo, hi) * aff * f_note * f_ren * f_roue * t3_aff_mult()))
	var segs: Array = Data.g("affluence.courbe")
	var weights: Array = []
	var tot := 0.0
	for s in segs:
		var w: float = (s[1] - s[0]) / 60.0 * s[2]
		weights.append(w)
		tot += w
	arrivals = []
	for i in n:
		var r := Data.rng.randf() * tot
		var idx := 0
		for j in weights.size():
			if r < weights[j]:
				idx = j
				break
			r -= weights[j]
		arrivals.append(Data.rng.randf_range(segs[idx][0], segs[idx][1]))
	arrivals.sort()

func clock_text() -> String:
	return TimeManager.clock_text()

# Électricité des machines : 20 €/mois (T1-T2), 50 €/mois (T3) selon le modèle posé.
func machines_elec() -> float:
	var e := 0.0
	for m in machines:
		if m.owned:
			e += Models.elec(m.model)
	return e

# Jukebox : effet aimant sur les passants ; Dragon Fortune : affluence du week-end (hypothèses, voir params machines.t3).
func t3_aff_mult() -> float:
	var t3: Dictionary = Data.g("machines.t3")
	var nj := 0
	var nd := 0
	for m in machines:
		if m.owned and m.model == "jukebox":
			nj += 1
		elif m.owned and m.model == "dragon":
			nd += 1
	var f := minf(float(t3["aimant_max"]), nj * float(t3["aimant"]))
	if day % 7 >= 4:          # vendredi, samedi, dimanche
		f += minf(float(t3["weekend_max"]), nd * float(t3["weekend"]))
	return 1.0 + f

func n_owned() -> int:
	var n := 0
	for m in machines:
		if m.owned:
			n += 1
	return n

func queue_story(id: String, pages: Array) -> void:
	if id in GameManager.story_seen or pages.is_empty():
		return
	GameManager.story_seen.append(id)
	story_queue.append(pages)

func _story_tick() -> void:
	if story_node != null or story_queue.is_empty() or phase != "prep" or minigame_open or hud.bilan_open or hud.modals.is_open():
		return
	var pages: Array = story_queue.pop_front()
	var layer := CanvasLayer.new()
	layer.layer = 40
	add_child(layer)
	var s := Story.new()
	s.setup(pages)
	layer.add_child(s)
	story_node = s
	minigame_open = true
	s.finished.connect(func():
		minigame_open = false
		story_node = null
		layer.queue_free())

func _story_triggers() -> void:
	if GameManager.tier >= 2:
		queue_story("chap2", Story.chapter(2))
	if GameManager.tier >= 3:
		queue_story("chap3", Story.chapter(3))
	if GameManager.tier >= 1 and PrestigeManager.points >= 300.0:
		queue_story("vance_prestige300", Story.letter("vance_prestige300"))
	if GameManager.tier >= 2 and PrestigeManager.points >= 650.0:
		queue_story("vance_prestige650", Story.letter("vance_prestige650"))
	if GameManager.tier >= 2 and PrestigeManager.rating() >= 4.3:
		queue_story("vance_5stars", Story.letter("vance_5stars"))
	if derby != null:
		queue_story("derby_open", Story.letter("derby_open"))

func _process(delta: float) -> void:
	if auto:
		return
	if hud != null and story_enabled:
		_story_triggers()
		_story_tick()
	_actions(delta)
	_daylight()
	UI.listener = player.position
	UI.mix_speed = speed
	if hint != null:
		var ht = hint_target()
		hint.visible = ht != null
		if ht != null:
			hint.position = ht
	cam.position = player.position if cam.zoom.x > fit() + 0.01 else Vector2(cols * 16, rows * 16)
	if shake > 0.0:
		shake = maxf(0.0, shake - delta * 14.0)
		cam.offset = Vector2(randf_range(-1, 1), randf_range(-1, 1)) * shake
	else:
		cam.offset = Vector2.ZERO
	flicker -= delta
	if flicker <= 0.0:
		flicker = randf_range(0.05, 0.5)
		for e in sign_letters:
			if GameManager.renovated:
				e["s"].modulate = Color(1.7, 1.7, 1.7) if randf() < 0.97 else Color(1.1, 1.1, 1.1)
			elif e["ch"] in ["A", "I"]:
				var on := randf() < 0.12
				e["s"].texture = UI.tex("logo_%s%s" % [e["ch"], "" if on else "_off"])
			else:
				e["s"].modulate = Color(1.7, 1.7, 1.7) if randf() < 0.9 else Color(0.9, 0.9, 0.9)
	if phase == "play" or phase == "closing":
		idle_fast = false
		if speed > 0 and clients.is_empty():
			var nxt: float = arrivals[arr_i] if arr_i < arrivals.size() else 1e9
			if nxt - t > 3.0 and not minigame_open:
				idle_fast = true
		var dm := delta * speed * (10.0 if idle_fast else 1.0)
		while dm > 0.0:
			var s := minf(dm, 0.25)
			step(s)
			dm -= s

func step(dm: float) -> void:
	if phase != "play" and phase != "closing":
		return
	t += dm
	var ferm: float = Data.g("horaire.fermeture_portes_min")
	var vid: float = Data.g("horaire.vidage_force_min")
	if blackout_t > 0.0:
		blackout_t -= dm
		if blackout_t <= 0.0:
			msg("Le courant est revenu.", UI.GREEN)
	if event_today != "" and not event_today.ends_with("!") and t >= event_t:
		_fire_event()
	if t < ferm:
		while arr_i < arrivals.size() and arrivals[arr_i] <= t:
			_spawn_client()
			arr_i += 1
		_litter_tick(dm)
		_care_tick(dm)
		_cheat_tick(dm)
		leak_t -= dm
		if leak_t <= 0.0:
			leak_t = Data.rng.randf_range(100, 180) * leak_mult()
			_spawn_puddle()
	elif phase == "play":
		phase = "closing"
		msg("Les portes ferment. Les derniers clients finissent leur partie.", UI.GOLD_L)
	if auto or bot:
		_bot(dm)
	_sync_staff()
	for s in staff_nodes.values().duplicate():
		s.tick(dm)
	for c in clients.duplicate():
		c.tick(dm)
	for a in atms:
		a.tick(dm)
	if derby != null:
		derby.tick(dm)
	_update_queue()
	_assign_machines()
	if t >= vid:
		for c in clients.duplicate():
			depart(c, "vidage" if c.started else "vidage_file")
	if t >= vid and clients.is_empty():
		_end_day()
	elif t >= vid + 30.0:
		for c in clients.duplicate():
			remove_client(c)
		_end_day()

func _spawn_client() -> void:
	st["arrivees"] += 1
	var profils: Dictionary = Data.g("clients.profils")
	var r := Data.rng.randf()
	var name := "curieux"
	var acc := 0.0
	for k in profils.keys():
		acc += profils[k]["part"]
		if r < acc:
			name = k
			break
	var d: Dictionary = profils[name]
	var budget: float = roundf(Data.rng.randf_range(d["budget"][0], d["budget"][1]))
	var pct := Data.rng.randf_range(Data.g("clients.mise_pct")[0], Data.g("clients.mise_pct")[1])
	var c := Client.new()
	ents.add_child(c)
	c.setup(self, name, d["k_frustration"], budget, pct)
	c.position = center_of(DOOR)
	c.wait_start = t
	clients.append(c)
	UI.sfx("door", 1.0, -12.0)
	if Data.g("machines.mise_min") > Data.g("clients.trop_cher_pct") * budget:
		st["perdus_trop_cher"] += 1
		c.state = Client.S.REFUSED
		c.hold_t = 2.5
		c.go_to(entry_tile())
		c.set_bubble(5)
		c.raison_sad = true
		return
	if queue.size() >= QUEUE_SPOTS.size():
		st["perdus_plein"] += 1
		c.state = Client.S.LEAVE
		c.raison_sad = true
		c.go_to(DOOR)
		return
	queue.append(c)
	c.state = Client.S.ENTER

func _update_queue() -> void:
	for i in queue.size():
		var c: Client = queue[i]
		if c.spot_idx != i:
			c.spot_idx = i
			c.go_to(QUEUE_SPOTS[i])

func serve_front() -> bool:
	if queue.is_empty():
		return false
	var c: Client = queue[0]
	if c.state != Client.S.QUEUE or not c.path.is_empty():
		return false
	queue.pop_front()
	c.spot_idx = -1
	c.set_bubble(-1)
	lobby.append(c)
	c.state = Client.S.LOBBY
	_lobby_wander(c)
	UI.sfx("coin")
	_popup(c.position + Vector2(0, -30), "+%d jetons" % int(c.budget), UI.GOLD_L)
	if ob.active:
		ob.caisse = true
	return true

func _lobby_wander(c: Client) -> void:
	var cells: Array = []
	for y in range(4, 8):
		for x in range(2, 11):
			var cc := Vector2i(x, y)
			if not solid.has(cc):
				cells.append(cc)
	c.go_to(cells[Data.rng.randi() % cells.size()])

func _assign_machines() -> void:
	if lobby.is_empty():
		return
	for m in machines:
		if lobby.is_empty():
			break
		if m.owned and m.state != "broken" and m.occupant == null and m.reserved == null:
			var c: Client = lobby.pop_front()
			m.reserved = c
			c.machine = m
			c.state = Client.S.TO_MACHINE
			c.set_bubble(-1)
			c.go_to(Vector2i(m.tile.x, m.tile.y + 1))

const DAY_KEYS := [[0.0, Color(0.46, 0.42, 0.64)], [540.0, Color(0.50, 0.45, 0.65)], [600.0, Color(0.84, 0.76, 0.80)], [960.0, Color(0.80, 0.70, 0.74)], [1140.0, Color(0.60, 0.46, 0.60)], [1260.0, Color(0.48, 0.42, 0.64)], [1440.0, Color(0.46, 0.42, 0.64)]]

func _daylight() -> void:
	var m := float(TimeManager.minute_of_day())
	var col: Color = DAY_KEYS[0][1]
	for i in DAY_KEYS.size() - 1:
		var a: Array = DAY_KEYS[i]
		var b: Array = DAY_KEYS[i + 1]
		if m >= a[0] and m <= b[0]:
			col = (a[1] as Color).lerp(b[1], (m - a[0]) / (b[0] - a[0]))
			break
	if blackout_t > 0.0:
		col = col * 0.32
	cm.color = col
	var sun := clampf((col.r - 0.5) / 0.3, 0.0, 1.0)
	door_light.modulate.a = sun * 0.55

# ---- particules
func fx(kind: String, pos: Vector2, amount := 14) -> void:
	if auto:
		return
	var p := CPUParticles2D.new()
	p.position = pos
	p.emitting = true
	p.one_shot = true
	p.explosiveness = 0.9
	p.amount = amount
	p.z_index = 150
	p.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	match kind:
		"coins":
			p.texture = UI.tex("coin_one")
			p.direction = Vector2(0, -1)
			p.spread = 50.0
			p.initial_velocity_min = 70.0
			p.initial_velocity_max = 130.0
			p.gravity = Vector2(0, 260)
			p.lifetime = 1.0
		"sparks":
			p.direction = Vector2(0, -1)
			p.spread = 180.0
			p.initial_velocity_min = 30.0
			p.initial_velocity_max = 90.0
			p.gravity = Vector2(0, 160)
			p.lifetime = 0.5
			p.scale_amount_min = 1.5
			p.scale_amount_max = 2.0
			p.color = Color("ffe27a")
		"smoke":
			p.texture = UI.tex("smoke")
			p.direction = Vector2(0, -1)
			p.spread = 25.0
			p.initial_velocity_min = 8.0
			p.initial_velocity_max = 18.0
			p.gravity = Vector2(0, -6)
			p.lifetime = 2.0
			p.explosiveness = 0.2
			p.scale_amount_min = 0.8
			p.scale_amount_max = 1.6
			p.color = Color(1, 1, 1, 0.55)
		"dust":
			p.direction = Vector2(0, -1)
			p.spread = 90.0
			p.initial_velocity_min = 6.0
			p.initial_velocity_max = 16.0
			p.gravity = Vector2.ZERO
			p.lifetime = 0.8
			p.scale_amount_min = 1.0
			p.scale_amount_max = 1.5
			p.color = Color(0.8, 0.75, 0.7, 0.6)
	ents.add_child(p)
	get_tree().create_timer(p.lifetime + 0.6).timeout.connect(p.queue_free)

func on_turn(c: Client, m: Machine, mise: float, mult: int) -> void:
	var from_promo := minf(c.promo, mise)
	c.promo -= from_promo
	money += (mise - from_promo) - mise * mult
	st["tours"] += 1
	st["mises"] += mise
	st["gains"] += mise * mult
	UI.sfx("spin", 1.0, -16.0, m.position)
	if mult > 0:
		var gain := mise * mult
		var lvl := 1 if gain < 60.0 else (2 if gain < 300.0 else 3)
		_popup(m.position + Vector2(0, -78), "+%d €" % int(gain), UI.GOLD_L if lvl > 1 else UI.CREAM, lvl)
		if lvl == 3:
			shake = maxf(shake, 3.0)
		m.win_flash(mult >= 10)
		if mult >= 3:
			fx("coins", m.position + Vector2(0, -6), 8 if mult < 10 else 24)
		UI.sfx("jackpot" if mult >= 10 else "win", 1.0, -10.0, m.position)
		if mult >= 10:
			msg("Gros gain ! x%d sur la machine %d." % [mult, m.idx + 1], UI.GOLD_L)
	_after_turn()

func _after_turn() -> void:
	if money < 0.0:
		_check_deficit()

func breakdown(c: Client, m: Machine) -> void:
	st["pannes"] += 1
	c.bump(Data.g("frustration.panne_en_partie") * c.k)
	m.occupant = null
	m.set_state("broken")
	m.broke_t = t
	c.machine = null
	c.wait_start = t
	c.state = Client.S.LOBBY
	lobby.insert(0, c)
	_lobby_wander(c)
	UI.sfx("break", 1.0, -6.0, m.position)
	fx("sparks", m.position + Vector2(0, -26), 16)
	fx("smoke", m.position + Vector2(0, -36), 6)
	msg("Panne ! La machine %d crache des étincelles." % (m.idx + 1), UI.RED)

# ------------------------------------------------------------------ Hôtel Standard (C10)
var hotel_book: Array = []     # une entrée par chambre occupée : nuits restantes

func has_hotel() -> bool:
	for b in bins_extra:
		if b["kind"] == "hotel":
			return true
	return false

func hotel_free() -> int:
	return maxi(0, GameManager.hotel_rooms - hotel_book.size())

func _hotel_try_book(c: Client) -> void:
	if not has_hotel() or hotel_free() <= 0:
		return
	var h: Dictionary = Data.g("hotel")
	var p: float = float(h["proba"].get(c.profil, 0.0))
	if p <= 0.0 or Data.rng.randf() >= p:
		return
	hotel_book.append(Data.rng.randi_range(int(h["sejour"][0]), int(h["sejour"][1])))
	st["hotel_resa"] += 1

# Au matin : chaque chambre occupée rapporte la nuit, les clients redescendent et jouent.
func _hotel_morning() -> void:
	if hotel_book.is_empty() or not has_hotel():
		hotel_book.clear()
		return
	var h: Dictionary = Data.g("hotel")
	var n := 0
	var rest: Array = []
	for nights in hotel_book:
		money += float(h["tarif"])
		st["hotel_rev"] += float(h["tarif"])
		st["hotel_nuits"] += 1
		n += 1
		if int(nights) > 1:
			rest.append(int(nights) - 1)
	hotel_book = rest
	for i in n:
		arrivals.append(Data.rng.randf_range(0.0, 60.0))
	arrivals.sort()
	if n > 0:
		msg("Hôtel : %d client(s) redescendent, +%d € de nuitées." % [n, n * int(h["tarif"])], UI.GOLD_L)

# ------------------------------------------------------------------ caméras et tricheurs (C5 / I10)
func cam_nodes() -> Array:
	var out: Array = []
	for b in bins_extra:
		if b["kind"] == "camera":
			out.append(b)
	return out

func has_poste() -> bool:
	for b in bins_extra:
		if b["kind"] == "poste":
			return true
	return false

func cam_count() -> int:
	return cam_nodes().size()

func cam_cover(pos: Vector2) -> bool:
	if not has_poste():
		return false
	var r: float = float(Data.g("cameras.rayon")) * 32.0
	for b in cam_nodes():
		if Vector2(b["tile"].x * 32 + 16, b["tile"].y * 32 + 16).distance_to(pos) <= r:
			return true
	return false

func _cheat_tick(dm: float) -> void:
	for c in clients.duplicate():
		if not c.cheater or c.state == Client.S.LEAVE:
			continue
		c.cheat_stay -= dm
		if c.state in [Client.S.PLAY, Client.S.TABLE]:
			var v: float = c.cheat_rate * dm / 60.0
			money -= v
			cheat_stolen += v
			st["cheat_vole"] += v
			c.cheat_vole += v
			c.cheat_t += dm
			if c.cheat_t >= float(Data.g("cameras.intervalle_min")):
				c.cheat_t = 0.0
				if cam_cover(c.position):
					var p: float = float(Data.g("cameras.detect_vigile" if vigile_present() else "cameras.detect"))
					if Data.rng.randf() < p:
						expel_cheater(c, "Un tricheur est repéré par les caméras et expulsé !")
						continue
		if c.cheat_stay <= 0.0:
			msg("Un tricheur est reparti avec %d € sans être repéré." % int(c.cheat_vole), UI.RED)
			UI.sfx("error", 0.8, -6.0)
			expel_cheater(c, "")

func expel_cheater(c: Client, txt: String) -> void:
	if c.state == Client.S.LEAVE:
		return
	if txt != "":
		cheat_caught += 1
		msg("%s (%d € déjà volés)." % [txt, int(c.cheat_vole)], UI.GOLD_L)
		UI.sfx("coin", 1.0, -4.0)
	c.cheater = false
	if c.machine != null:
		if c.machine.occupant == c:
			c.machine.occupant = null
			if c.machine.state != "broken":
				c.machine.set_state("idle")
		if c.machine.reserved == c:
			c.machine.reserved = null
	for o in [table_occ, roul_occ, pok_occ, derby_occ, bar_occ]:
		for k in o.keys():
			if o[k] == c:
				o.erase(k)
	queue.erase(c)
	lobby.erase(c)
	c.state = Client.S.LEAVE
	c.go_to(DOOR)
	c.set_bubble(-1)

# Recettes hors machines (bar, Roue, tables, hôtel) moins les vols de tricheurs : elles entrent dans le bilan.
func other_net() -> float:
	return float(st["bar_marge"]) + float(st["roue_ca"]) - float(st["roue_lots"]) + float(st["bj_net"]) + float(st["roul_net"]) + float(st["pok_net"]) + float(st["derby_net"]) + float(st["hotel_rev"]) - float(st["cheat_vole"])

func vigile_present() -> bool:
	for s in staff_nodes.values():
		if is_instance_valid(s) and s.e["role"] == "vigile" and s.state == "idle" and not StaffManager.exhausted(s.e):
			return true
	return false

func incident(c: Client) -> void:
	st["incidents"] += 1
	if vigile_present():
		c.incident = true
		st["incidents_vigile"] = int(st.get("incidents_vigile", 0)) + 1
		var mm: Machine = c.machine
		mm.occupant = null
		mm.set_state("idle")
		UI.sfx("angry", 1.0, -10.0)
		msg("Le vigile maîtrise un client à bout : pas de casse.", UI.GOLD_L)
		depart(c, "incident")
		return
	c.incident = true
	var m: Machine = c.machine
	m.occupant = null
	m.set_state("broken")
	m.broke_t = t
	var fr: Dictionary = Data.g("frustration")
	for o in clients:
		if o != c and o.position.distance_to(c.position) < 96.0:
			o.witness = true
		if o != c and o.state == Client.S.PLAY and Data.rng.randf() < fr["voisins_part"]:
			o.bump(fr["voisins_incident"] * o.k)
	UI.sfx("angry")
	shake = 5.0
	fx("sparks", m.position + Vector2(0, -26), 24)
	fx("smoke", m.position + Vector2(0, -36), 10)
	msg("Un client pète un plomb : machine %d hors service." % (m.idx + 1), UI.RED)
	depart(c, "incident")

func depart(c: Client, raison: String) -> void:
	if c.state == Client.S.LEAVE:
		return
	if c.started:
		var profit := c.budget0 - c.budget
		st["servis"] += 1
		var p := 5
		if c.incident:
			p = 1
		elif c.max_frust < 30.0:
			p = 5
		elif c.max_frust < 60.0:
			p = 4
		elif c.max_frust < 85.0:
			p = 3
		else:
			p = 2
		if raison == "ruine":
			p = mini(p, int(Data.g("clients.plaisir_ruine_max")))
		st["plaisir"] += p
		var prop := 5.0 - 0.5 * c.max_puddles
		var secu := PrestigeManager.securite_base() - (1.0 if c.witness else 0.0)
		if not atms.is_empty() and GameManager.atm_level == 0:
			secu = minf(5.0, secu + float(Data.g("atm.bonus_securite_plafond_bas")))
		var pl := float(p) - (float(Data.g("atm.malus_plaisir_frais_haut")) if c.fee_high else 0.0) + (float(Data.g("atm.bonus_plaisir_frais_nul")) if c.fee_free else 0.0)
		PrestigeManager.add_review(prop, pl, 4.0 if c.unpleasant else 5.0, secu)
		if c.max_frust >= 85.0:
			st["frustres"] += 1
		if profit < 0:
			st["gagnants"] += 1
		if c.gros > 0:
			st["gros_gains"] += 1
		if raison != "incident" and not c.cheater:
			_hotel_try_book(c)
		c.raison_sad = profit > 0 and raison == "ruine"
		if raison == "ruine":
			c.raison_sad = true
	else:
		if raison == "file":
			st["perdus_file"] += 1
			PrestigeManager.add_review(5.0 - 0.5 * c.max_puddles, 3.0, 4.0, PrestigeManager.securite_base())
			msg("Un client part, lassé d'attendre (-1 ★ Personnel).", UI.DIM)
			UI.sfx("angry", 1.0, -14.0)
		else:
			st["perdus_vidage"] += 1
		c.raison_sad = true
	if c.machine != null:
		if c.machine.occupant == c:
			c.machine.occupant = null
			if c.machine.state != "broken":
				c.machine.set_state("idle")
		if c.machine.reserved == c:
			c.machine.reserved = null
	queue.erase(c)
	lobby.erase(c)
	c.state = Client.S.LEAVE
	c.go_to(DOOR)
	c.set_bubble(-1)

func remove_client(c: Client) -> void:
	queue.erase(c)
	lobby.erase(c)
	clients.erase(c)
	if c.machine != null and c.machine.occupant == c:
		c.machine.occupant = null
	c.queue_free()

# ------------------------------------------------------------------ flaques
# Extension 1 : la salle passe de 16×12 à 24×12, avec 4 emplacements de machines en plus.
func expand_room(quiet := false) -> void:
	if cols >= 24:
		return
	var ex: Dictionary = Data.g("extension1")
	for y in range(2, 11):
		solid.erase(Vector2i(15, y))
	cols = int(ex["cols"])
	for x in range(15, cols):
		for y in 12:
			if y < 2 or y == 11 or x == cols - 1:
				solid[Vector2i(x, y)] = true
	room_view.cols = cols
	room_view.queue_redraw()
	sign_board.position.x += 144.0          # l'enseigne se recentre sur la salle élargie
	for sl2 in sign_letters:
		sl2["s"].position.x += 144.0
	var base := machines.size()
	for i in (ex["slots_supplementaires"] as Array).size():
		var m := Machine.new()
		ents.add_child(m)
		m.setup(self, base + i, Vector2i(int(ex["slots_supplementaires"][i]), 2), false)
		machines.append(m)
	var lamp := PointLight2D.new()
	lamp.texture = UI.tex("light")
	lamp.color = Color("ffcf80")
	lamp.energy = 0.5
	lamp.texture_scale = 2.4
	lamp.position = Vector2(20 * 32, 6 * 32)
	world.add_child(lamp)
	set_zoom(cam.zoom.x)
	_rebuild_astar()
	GameManager.extension = 1
	if not quiet:
		msg("Extension terminée : la salle fait maintenant 24×12 tuiles (10 emplacements de machines).", UI.GOLD_L)
		UI.sfx("buy")

func rent_mult() -> float:
	var plus := 0.0
	if GameManager.extension >= 1:
		plus += float(Data.g("extension1.loyer_plus"))
	if GameManager.extension >= 2:
		plus += float(Data.g("extension2.loyer_plus"))
	if GameManager.extension >= 3:
		plus += float(Data.g("extension3.loyer_plus"))
	return 1.0 + plus / float(Data.g("charges.loyer_mois"))

# Extension 2 : la salle passe de 24×12 à 24×18. Le mur du bas disparaît, la porte descend en (7, 17).
func expand_room2(quiet := false) -> void:
	if rows >= 18:
		return
	var ex: Dictionary = Data.g("extension2")
	for x in range(1, cols - 1):
		solid.erase(Vector2i(x, 11))
	rows = int(ex["rows"])
	for y in range(12, rows):
		for x in cols:
			if y == rows - 1 or x == 0 or x == cols - 1:
				solid[Vector2i(x, y)] = true
	DOOR = Vector2i(7, rows - 1)
	solid.erase(DOOR)
	door_light.position = Vector2(DOOR.x * 32 - 16, DOOR.y * 32 - 48)
	room_view.rows = rows
	room_view.queue_redraw()
	var base := machines.size()
	for i in (ex["slots_supplementaires"] as Array).size():
		var sl: Array = ex["slots_supplementaires"][i]
		var m := Machine.new()
		ents.add_child(m)
		m.setup(self, base + i, Vector2i(int(sl[0]), int(sl[1])), false)
		machines.append(m)
	var lamp := PointLight2D.new()
	lamp.texture = UI.tex("light")
	lamp.color = Color("ffcf80")
	lamp.energy = 0.5
	lamp.texture_scale = 2.4
	lamp.position = Vector2(12 * 32, 14 * 32)
	world.add_child(lamp)
	set_zoom(fit())
	_rebuild_astar()
	GameManager.extension = 2
	if not quiet:
		msg("Extension 2 terminée : la salle fait maintenant 24×18 tuiles (6 emplacements de machines en plus).", UI.GOLD_L)
		UI.sfx("buy")

# Extension 3 : 24×18 -> 32×24. Murs droit et bas déplacés, porte en (7, 23).
func expand_room3(quiet := false) -> void:
	if cols >= 32:
		return
	var ex: Dictionary = Data.g("extension3")
	var old_cols := cols
	var old_rows := rows
	for y in range(1, old_rows - 1):
		solid.erase(Vector2i(old_cols - 1, y))
	for x in range(1, old_cols - 1):
		solid.erase(Vector2i(x, old_rows - 1))
	cols = int(ex["cols"])
	rows = int(ex["rows"])
	sign_board.position.x += float(cols - old_cols) * 16.0          # enseigne recentrée sur la salle élargie
	for sl3 in sign_letters:
		sl3["s"].position.x += float(cols - old_cols) * 16.0
	for y in rows:
		for x in cols:
			if y == rows - 1 or x == 0 or x == cols - 1:
				solid[Vector2i(x, y)] = true
	DOOR = Vector2i(7, rows - 1)
	solid.erase(DOOR)
	door_light.position = Vector2(DOOR.x * 32 - 16, DOOR.y * 32 - 48)
	room_view.cols = cols
	room_view.rows = rows
	room_view.queue_redraw()
	var base := machines.size()
	for i in (ex["slots_supplementaires"] as Array).size():
		var sl: Array = ex["slots_supplementaires"][i]
		var m := Machine.new()
		ents.add_child(m)
		m.setup(self, base + i, Vector2i(int(sl[0]), int(sl[1])), false)
		machines.append(m)
	set_zoom(fit())
	_rebuild_astar()
	GameManager.extension = 3
	if not quiet:
		msg("Extension 3 terminée : la salle fait maintenant 32×24 tuiles (8 emplacements de machines en plus).", UI.GOLD_L)
		UI.sfx("buy")

# Entretien préventif : l'effet du technicien s'estompe avec le temps.
func _care_tick(dm: float) -> void:
	var d: float = float(Data.g("maintenance.duree_effet_min"))
	for m in machines:
		if m.care > 0.0:
			m.care = maxf(0.0, m.care - dm / d)

# Poubelles achetables (déco fonctionnelle, C7)
func bin_at(t: Vector2i):
	for b in bins_extra:
		if b["tile"] == t:
			return b
	return null

func put_bin(t: Vector2i, kind: String = "bin") -> void:
	var s := Sprite2D.new()
	s.texture = UI.tex(kind)
	s.centered = false
	s.position = Vector2(t.x * 32, t.y * 32)
	ents.add_child(s)
	bins_extra.append({"tile": t, "node": s, "kind": kind})
	solid[t] = true
	_rebuild_astar()
	refresh_prestige()

func remove_bin(t: Vector2i) -> void:
	var b: Variant = bin_at(t)
	if b == null:
		return
	if b["kind"] == "hotel":
		GameManager.hotel_rooms = 0
		hotel_book.clear()
	b["node"].queue_free()
	bins_extra.erase(b)
	solid.erase(t)
	_rebuild_astar()
	refresh_prestige()

func sol_tiles() -> int:
	return (cols - 2) * 9

func mur_tiles() -> int:
	return (cols - 2) * 2

func revet_cost(kind: String) -> float:
	var lvl: int = (GameManager.sol if kind == "sols" else GameManager.mur) + 1
	var n: int = sol_tiles() if kind == "sols" else mur_tiles()
	return float(Data.g("deco.%s.prix_tuile" % kind)[lvl]) * n

func buy_revet(kind: String) -> void:
	var c := revet_cost(kind)
	if kind == "sols":
		GameManager.sol += 1
	else:
		GameManager.mur += 1
	money -= c
	room_view.queue_redraw()
	refresh_prestige()
	UI.sfx("buy")

func revet_total() -> float:
	var t := 0.0
	for l in range(1, GameManager.sol + 1):
		t += float(Data.g("deco.sols.prix_tuile")[l]) * sol_tiles()
	for l in range(1, GameManager.mur + 1):
		t += float(Data.g("deco.murs.prix_tuile")[l]) * mur_tiles()
	return t

func deco_price(kind: String) -> float:
	return float(Data.g("deco.%s.prix" % kind))

# Score de Prestige : décoration (max 3 exemplaires comptés par objet, plafond 250 pts)
func refresh_prestige() -> void:
	var cnt := {}
	var pts := 0.0
	for b in bins_extra:
		var k: String = b["kind"]
		if k == "bin" or k == "poste" or k == "camera" or k == "hotel":
			continue
		cnt[k] = int(cnt.get(k, 0)) + 1
		if cnt[k] <= int(Data.g("deco.max_par_type")):
			pts += float(Data.g("deco.%s.pts" % k))
	pts = minf(pts, float(Data.g("deco.plafond_pts")))
	var archi := (float(Data.g("deco.sols.pts")[GameManager.sol]) + float(Data.g("deco.murs.pts")[GameManager.mur])) / 2.0
	PrestigeManager.points = pts + archi

# Salissure (I4) : chaque client présent en salle a 5 %/h de laisser un déchet (-40 % près de la poubelle).
func _litter_tick(dm: float) -> void:
	var sal: Dictionary = Data.g("salissure")
	var bin_list: Array = [Vector2(float(sal["poubelle"][0]), float(sal["poubelle"][1]))]
	for b in bins_extra:
		if b["kind"] == "bin":
			bin_list.append(Vector2(b["tile"]))
	for c in clients:
		if not is_instance_valid(c) or c.state == Client.S.ENTER or c.state == Client.S.LEAVE or c.state == Client.S.REFUSED:
			continue
		var p: float = float(sal["proba_par_heure"]) / 60.0 * dm
		var tc := tile_of(c.position)
		for bpos in bin_list:
			if Vector2(tc).distance_to(bpos) <= float(sal["rayon_poubelle"]):
				p *= 1.0 - float(sal["reduction_poubelle"])
				break
		if Data.rng.randf() < p:
			_spawn_puddle(true, tc, "dechet")
			st["dechets"] += 1

func _spawn_puddle(quiet := false, at := Vector2i(-1, -1), kind := "flaque") -> void:
	if puddles.size() >= 8:
		return
	for tries in 20:
		var c := Vector2i(Data.rng.randi_range(2, cols - 3), Data.rng.randi_range(4, 9))
		if at.x >= 0:
			c = at if tries == 0 else at + Vector2i(Data.rng.randi_range(-1, 1), Data.rng.randi_range(-1, 1))
			c = Vector2i(clampi(c.x, 2, cols - 3), clampi(c.y, 4, 9))
		if solid.has(c) or c.y == 9 and c.x >= 11:
			continue
		var busy := false
		for p in puddles:
			if p["tile"] == c:
				busy = true
		if busy:
			continue
		var s := Sprite2D.new()
		s.texture = UI.tex("litter" if kind == "dechet" else "puddle")
		s.hframes = 2
		s.centered = false
		s.offset = Vector2(-16, -16)
		s.position = center_of(c)
		s.z_index = -10
		world.add_child(s)
		puddles.append({"tile": c, "node": s, "kind": kind})
		if not quiet:
			msg("Une fuite au plafond : flaque à éponger.", UI.CYAN)
			UI.sfx("ding", 0.7, -10.0)
		return

func mop(p: Dictionary, manual := true) -> void:
	puddles.erase(p)
	p["node"].queue_free()
	UI.sfx("mop")
	if manual and ob.active:
		ob.flaques += 1
		if ob.done(0):
			msg("Salle au sec. Plus qu'à relancer la machine en panne.", UI.GOLD_L)

func _process_puddle_anim() -> void:
	for p in puddles:
		p["node"].frame = int(Time.get_ticks_msec() / 700.0) % 2

# ------------------------------------------------------------------ interactions joueur
func interactions(pos: Vector2) -> Array:
	var out: Array = []
	var counter_c := Vector2(COUNTER.x * 32 + 48, COUNTER.y * 32 + 32)
	if not queue.is_empty() and queue[0].state == Client.S.QUEUE and queue[0].path.is_empty():
		var locked := Time.get_ticks_msec() < caisse_lock
		out.append({"type": "caisse", "pos": counter_c, "r": 46.0, "hold": 1.5, "prompt": "Caisse : tape = 3 boutons, maintiens = sûr" if not locked else "Caisse bloquée (%d s)" % ceili((caisse_lock - Time.get_ticks_msec()) / 1000.0), "locked": locked})
	for cl in clients:
		if cl.cheater and cl.state in [Client.S.PLAY, Client.S.TABLE]:
			out.append({"type": "expel", "pos": cl.position, "r": 40.0, "hold": 0.0, "ref": cl, "prompt": "Expulser le tricheur"})
		if cl.frust >= 85.0 and cl.state in [Client.S.PLAY, Client.S.LOBBY, Client.S.QUEUE] and not (cl.comped and cl.dialogued):
			out.append({"type": "calm", "pos": cl.position, "r": 40.0, "hold": 0.0, "ref": cl, "prompt": "Calmer ce client"})
	for m in machines:
		var mc: Vector2 = Vector2(m.tile.x * 32 + 16, m.tile.y * 32 + 48)
		if m.owned and m.state == "broken":
			out.append({"type": "repair", "pos": mc, "r": 30.0, "hold": 0.0, "ref": m, "prompt": "Réparer la machine %d" % (m.idx + 1)})

	for a in atms:
		if a.state == "broken":
			out.append({"type": "repair", "pos": Vector2(a.tile.x * 32 + 16, a.tile.y * 32 + 48), "r": 30.0, "hold": 0.0, "ref": a, "prompt": "Réparer le distributeur"})
	if derby != null and derby.state == "broken":
		out.append({"type": "repair", "pos": Vector2(derby.tile.x * 32 + 64, derby.tile.y * 32 + 112), "r": 40.0, "hold": 0.0, "ref": derby, "prompt": "Réparer le Derby"})
	for p in puddles:
		out.append({"type": "mop", "pos": center_of(p["tile"]), "r": 28.0, "hold": 1.5, "ref": p, "prompt": "Éponger la flaque"})
	var best := []
	var bd := 1e9
	for o in out:
		var d := pos.distance_to(o["pos"])
		if d < o["r"] and d < bd:
			bd = d
			best = [o]
	return best

func comp_amount(c: Client) -> int:
	if c.profil == "vip":
		return clampi(int(round(c.budget0 * 0.1 / 50.0)) * 50, 250, 1000)
	return clampi(int(round(c.budget0 * 0.2 / 5.0)) * 5, 15, 50)

func give_comp(c: Client, amt: int) -> void:
	c.comped = true
	c.promo += amt
	c.budget += amt
	c.frust = maxf(0.0, c.frust - 40.0)
	st["comps"] = st.get("comps", 0) + 1
	UI.sfx("coin")
	_popup(c.position + Vector2(0, -30), "+%d jetons promo" % amt, UI.CYAN)
	msg("Geste commercial : %d € de jetons promo, le client se calme." % amt, UI.CYAN)

func dialogue_calm(c: Client) -> void:
	c.dialogued = true
	c.frust = maxf(0.0, c.frust - 20.0)
	UI.sfx("ding")
	_popup(c.position + Vector2(0, -30), "-20 %", UI.GREEN)
	msg("Tu apaises le client par la parole.", UI.GREEN)

func repair_machine(m, manual := true) -> void:
	m.set_state("idle")
	if manual and ob.active and not ob.repare:
		ob.repare = true
		fx("sparks", m.position + Vector2(0, -26), 10)
	UI.sfx("repair")
	msg(("Machine %d remise en service." % (m.idx + 1)) if m is Machine else ("Derby remis en service." if m is Derby else "Distributeur remis en service."), UI.GREEN)

# ------------------------------------------------------------------ robot de test
func _bot(dm: float) -> void:
	if not queue.is_empty():
		serve_front_bot()
	for m in machines:
		if m.owned and m.state == "broken" and t - m.broke_t >= Data.g("reparation.delai_joueur_min"):
			repair_machine(m)
	for a in atms + derbies():
		if a.state == "broken" and t - a.broke_t >= Data.g("reparation.delai_joueur_min"):
			repair_machine(a)
	for p in puddles.duplicate():
		mop(p)

func serve_front_bot() -> void:
	var c: Client = queue[0]
	if c.state == Client.S.ENTER:
		return
	c.path = []
	serve_front()

# ------------------------------------------------------------------ fin de journée
func monthly_loyer() -> float:
	return float(Data.g("charges.loyer_mois")) * float(GameManager.diff()["couts"]) * rent_mult()

func monthly_elec() -> float:
	return machines_elec() + atms.size() * float(Data.g("atm.electricite_mois")) + (float(Data.g("bar.electricite_mois")) if not bar.is_empty() else 0.0) + (float(Data.g("roue.electricite_mois")) if not wheel.is_empty() else 0.0) + (float(Data.g("blackjack.electricite_mois")) if not table.is_empty() else 0.0) + (float(Data.g("roulette.electricite_mois")) if not roul.is_empty() else 0.0) + (float(Data.g("poker.electricite_mois")) if not pok.is_empty() else 0.0) + (float(Data.g("derby.electricite_mois")) if derby != null else 0.0) + (float(Data.g("hotel.elec_mois")) if has_hotel() else 0.0) + (float(Data.g("cameras.elec_poste")) if has_poste() else 0.0) + cam_count() * float(Data.g("cameras.elec_camera")) + (float(Data.g("extension1.electricite_mois")) if GameManager.extension >= 1 else 0.0) + (float(Data.g("extension2.electricite_mois")) if GameManager.extension >= 2 else 0.0) + (float(Data.g("extension3.electricite_mois")) if GameManager.extension >= 3 else 0.0)

func _end_day() -> void:
	if phase == "bilan" or phase == "faillite":
		return
	var n := n_owned()
	var cf: Dictionary = Data.g("charges")
	var couts: float = GameManager.diff()["couts"]
	var loyer: float = cf["loyer_mois"] * couts * rent_mult()
	var elec: float = monthly_elec()
	var prov: float = (loyer + elec) / cf["jours_par_mois"]          # provision journalière (indicateur et simu)
	var brut: float = st["mises"] - st["gains"] + st["atm_frais"] + other_net()
	var salaires: float = StaffManager.daily_salaries() * couts
	var base: float = brut - prov - salaires
	var net_equiv: float = base - maxf(0.0, base) * cf["taxe"]
	money -= salaires
	var em := EconomyManager
	em.month["brut"] += brut
	em.month["salaires"] += salaires
	em.month["jours"] += 1
	em.history.append(base)
	while em.history.size() > 14:
		em.history.pop_front()
	var mensuel := {}
	if day % 7 == 6:
		hotel_book.clear()      # check-out forcé le dimanche
		# dimanche : prélèvement des charges mensuelles + taxe de 12 % sur le bénéfice mensuel positif
		var benef: float = em.month["brut"] - em.month["salaires"] - loyer - elec
		var taxe_m: float = maxf(0.0, benef) * cf["taxe"]
		money -= loyer + elec + taxe_m
		mensuel = {"brut": em.month["brut"], "salaires": em.month["salaires"], "loyer": loyer, "elec": elec, "taxe": taxe_m, "net": benef - taxe_m, "mois": TimeManager.month_name()}
		em.month = {"brut": 0.0, "salaires": 0.0, "jours": 0}
	_settle_debt(base)
	for e2 in StaffManager.roster:
		e2["absent"] = maxi(0, e2["absent"] - 1)
	_clear_staff()
	var avg := PrestigeManager.rating()
	last_bilan = {"jour": JOURS_LONG[day % 7], "num": day + 1, "brut": brut, "charges": prov, "salaires": salaires, "taxe": 0.0,
		"net": net_equiv, "net_avant_taxe": base, "caisse": money, "rating": avg, "st": st.duplicate(), "mensuel": mensuel, "dette": em.debt}
	phase = "bilan"
	ob.jour_fini = true
	UI.sfx("newday", 1.0, -8.0)
	_check_gameover(base)
	if phase == "bilan" and Roadmap.can_advance(self) and not auto:
		msg("Feuille de route : toutes les conditions du palier suivant sont réunies (F4).", UI.GOLD_L)
	if phase == "bilan" and not auto:
		SaveManager.save("auto", self, true)
	if hud != null:
		hud.show_bilan(last_bilan)

# Prêt d'urgence, remboursement automatique de 25 % du bénéfice positif, game over (GDD §3)
func emergency_loan() -> void:
	var em := EconomyManager
	var loan: float = -money + 1000.0
	money += loan
	em.debt += loan * 1.15
	em.loan_today = true
	for i in 5:
		PrestigeManager.reviews.append([1.0, 1.0, 1.0, 1.0])     # « Défaut de paiement »
	while PrestigeManager.reviews.size() > PrestigeManager.WINDOW:
		PrestigeManager.reviews.pop_front()
	UI.sfx("error")
	msg("Prêt d'urgence : +%d € (dette %d € avec 15 %% d'intérêt). 5 avis « Défaut de paiement »." % [int(loan), int(em.debt)], UI.RED)

func _check_deficit() -> void:
	var em := EconomyManager
	if money >= 0.0:
		return
	if em.debt <= 0.0 and not em.loan_today:
		emergency_loan()
	elif not em.warned_deficit:
		em.warned_deficit = true
		msg("Trésorerie négative : renfloue avant la clôture (revente à 50 %%, remboursement).", UI.RED)

func _settle_debt(base: float) -> void:
	var em := EconomyManager
	if money < 0.0:
		emergency_loan()
	if base > 0.0 and em.debt > 0.0:
		var pay := minf(minf(em.debt, 0.25 * base), maxf(0.0, money))
		money -= pay
		em.debt -= pay
		if pay > 0.0:
			msg("Remboursement automatique : %d € (25 %% du bénéfice)." % int(pay), UI.GOLD_L)
	em.loan_today = false
	em.warned_deficit = false

func casino_value() -> float:
	return EconomyManager.valeur_casino(n_owned(), not pause_room.is_empty()) + atms.size() * float(Data.g("atm.prix")) + (float(Data.g("bar.prix")) if not bar.is_empty() else 0.0) + (float(Data.g("roue.prix")) if not wheel.is_empty() else 0.0) + (float(Data.g("blackjack.prix")) if not table.is_empty() else 0.0) + (float(Data.g("roulette.prix")) if not roul.is_empty() else 0.0) + (float(Data.g("poker.prix")) if not pok.is_empty() else 0.0) + (float(Data.g("derby.prix")) if derby != null else 0.0) + (float(Data.g("extension1.prix")) if GameManager.extension >= 1 else 0.0) + (float(Data.g("extension2.prix")) if GameManager.extension >= 2 else 0.0) + (float(Data.g("extension3.prix")) if GameManager.extension >= 3 else 0.0) + (float(Data.g("deco.hotel.prix")) + (GameManager.hotel_rooms - 4) * float(Data.g("hotel.prix_chambre")) if has_hotel() else 0.0) + (revet_total()) + bins_extra.reduce(func(a, b): return a + deco_price(b["kind"]), 0.0)

func _check_gameover(base: float) -> void:
	var em := EconomyManager
	if base < 0.0 and em.debt > 0.0:
		em.negative_days += 1
	elif base >= 0.0:
		em.negative_days = 0
	if em.negative_days >= 3:
		em.gameover_reason = "3 jours de suite dans le rouge sans pouvoir rembourser."
		phase = "faillite"
	elif em.debt > 0.5 * casino_value():
		em.gameover_reason = "Ta dette dépasse la moitié de la valeur du casino."
		phase = "faillite"

func repay(amount: float) -> void:
	var em := EconomyManager
	var pay := minf(minf(amount, em.debt), maxf(0.0, money))
	if pay <= 0.0:
		UI.sfx("error")
		return
	money -= pay
	em.debt -= pay
	UI.sfx("coin")
	msg("Remboursement : %d €." % int(pay), UI.GOLD_L)

func next_day() -> void:
	day += 1
	if auto:
		_start_day()
		return
	_enter_prep()
	UI.sfx("newday")
	msg("%s — préparation. Recrute, installe, puis ouvre les portes." % JOURS_LONG[day % 7], UI.GOLD_L)

func restart() -> void:
	back_to_menu.emit()

# ------------------------------------------------------------------ messages
var log_total := 0

func msg(text: String, col: Color = UI.CREAM) -> void:
	log_total += 1
	log_lines.append({"t": clock_text(), "txt": text, "col": col})
	if log_lines.size() > 40:
		log_lines.pop_front()

var _popups := 0

# 3 niveaux : 1 petit (crème, discret), 2 moyen (or), 3 gros (or, grand, secoue l'écran). Max 6 à l'écran.
func _popup(pos: Vector2, text: String, col: Color, level := 2) -> void:
	if auto or _popups >= 6:
		return
	_popups += 1
	var l := UI.label(text, level if level <= 2 else 3, col)
	l.position = pos - Vector2(20 + 6 * (level - 1), 0)
	l.z_index = 100 + level
	world.add_child(l)
	var rise: float = [10.0, 22.0, 34.0][level - 1]
	var dur: float = [0.7, 1.0, 1.5][level - 1]
	var tw := create_tween()
	tw.tween_property(l, "position:y", l.position.y - rise, dur)
	tw.parallel().tween_property(l, "modulate:a", 0.0, dur * 0.5).set_delay(dur * 0.5)
	tw.tween_callback(func():
		_popups -= 1
		l.queue_free())

func _physics_process(_d: float) -> void:
	if not auto:
		_process_puddle_anim()

func _unhandled_input(e: InputEvent) -> void:
	if auto or hud == null:
		return
	if e.is_action_pressed("pause"):
		speed = 0 if speed != 0 else 1
	elif e.is_action_pressed("speed0"):
		speed = 0
	elif e.is_action_pressed("speed1"):
		speed = 1
	elif e.is_action_pressed("speed2"):
		speed = 2
	elif e.is_action_pressed("speed4"):
		speed = 4

# ------------------------------------------------------------------ actions maintenues (E)
func _actions(delta: float) -> void:
	player.working = false
	if not can_move():
		work_target = {}
		work_progress = 0.0
		return
	var near := interactions(player.position)
	if near.is_empty():
		work_target = {}
		work_progress = 0.0
		return
	var o: Dictionary = near[0]
	if work_target.get("type", "") != o["type"] or work_target.get("ref", null) != o.get("ref", null):
		work_progress = 0.0
	work_target = o
	if o["type"] == "caisse" and o.get("locked", false):
		return
	if o["hold"] > 0.0:
		if o["type"] == "caisse" and Input.is_action_just_released("interact") and work_progress < 0.3:
			work_progress = 0.0
			if not queue.is_empty():
				hud.modals.open_cash(queue[0])
			return
		if Input.is_action_pressed("interact"):
			player.working = o["type"] != "caisse" or work_progress > 0.3
			player.work_kind = o["type"]
			if o["type"] == "mop":
				player.facing = 0
			work_progress += delta
			if work_progress >= o["hold"]:
				work_progress = 0.0
				if o["type"] == "caisse":
					serve_front()
				elif o["type"] == "mop":
					mop(o["ref"])
		else:
			work_progress = 0.0
	elif Input.is_action_just_pressed("interact"):
		if o["type"] == "repair":
			hud.open_repair(o["ref"])
		elif o["type"] == "calm":
			hud.modals.open_calm(o["ref"])
		elif o["type"] == "expel":
			expel_cheater(o["ref"], "Tricheur expulsé")

# ------------------------------------------------------------------ vue (sous-viewport + caméra)
func _build_viewport() -> void:
	var c := SubViewportContainer.new()
	c.position = ROOM
	c.size = VIEW
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(c)
	vp = SubViewport.new()
	vp.size = Vector2i(int(VIEW.x), int(VIEW.y))
	vp.canvas_item_default_texture_filter = Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST
	vp.handle_input_locally = false
	vp.gui_disable_input = true
	c.add_child(vp)
	world = Node2D.new()
	vp.add_child(world)
	cam = Camera2D.new()
	cam.limit_left = 0
	cam.limit_top = 0
	cam.limit_right = cols * 32
	cam.limit_bottom = 384
	cam.position_smoothing_enabled = false
	world.add_child(cam)
	cam.make_current()
	set_zoom(fit())

# FIT : la salle entière centrée (limites levées) ; 2 : suit le joueur, limites de la salle.
func set_zoom(z: float) -> void:
	cam.zoom = Vector2(z, z)
	var far: int = 10000 if z <= fit() + 0.01 else 0
	cam.limit_left = -far
	cam.limit_top = -far
	cam.limit_right = cols * 32 + far
	cam.limit_bottom = rows * 32 + far

func world_to_screen(p: Vector2) -> Vector2:
	return (p - cam.get_screen_center_position()) * cam.zoom.x + VIEW / 2.0 + ROOM

func screen_to_world(sp: Vector2) -> Vector2:
	return (sp - ROOM - VIEW / 2.0) / cam.zoom.x + cam.get_screen_center_position()

func _input(e: InputEvent) -> void:
	if auto or hud == null or minigame_open or hud.bilan_open:
		return
	if builder != null and builder.active:
		builder.handle_input(e)
	if e is InputEventMouseButton and e.pressed:
		if e.button_index == MOUSE_BUTTON_WHEEL_UP:
			set_zoom(2)
		elif e.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			set_zoom(fit())
