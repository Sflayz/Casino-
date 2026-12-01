extends Node
# Sauvegarde JSON : 3 emplacements + sauvegarde auto à la fermeture (bilan). `save_version` pour migrer entre mises à jour.
# La sauvegarde se fait à un point sûr (avant l'ouverture ou après le bilan) : pas de clients ni de flaques à restaurer.
const VERSION := 1
const DIR := "user://saves"
const SETTINGS := "user://settings.json"
var pending: Dictionary = {}     # sauvegarde chargée, appliquée par Game au démarrage

func _ready() -> void:
	DirAccess.make_dir_recursive_absolute(DIR)
	load_settings()

func path(slot: String) -> String:
	return "%s/%s.json" % [DIR, slot]

func slots() -> Array:
	return ["auto", "1", "2", "3"]

func meta(slot: String) -> Dictionary:
	if not FileAccess.file_exists(path(slot)):
		return {}
	var d = JSON.parse_string(FileAccess.get_file_as_string(path(slot)))
	if typeof(d) != TYPE_DICTIONARY:
		return {}
	return d.get("meta", {})

func latest() -> String:
	var best := ""
	var bt := -1
	for s in slots():
		var m := meta(s)
		if not m.is_empty() and int(m.get("ts", 0)) > bt:
			bt = int(m["ts"])
			best = s
	return best

func has_any() -> bool:
	return latest() != ""

# `next_day` : état sauvegardé = début de la journée suivante (utilisé pour la sauvegarde auto après le bilan)
func save(slot: String, g, next_day := false) -> bool:
	var em := EconomyManager
	var day: int = g.day + (1 if next_day else 0)
	var ms: Array = []
	for m in g.machines:
		ms.append({"idx": m.idx, "owned": m.owned, "tile": [m.tile.x, m.tile.y], "model": m.model, "paid": m.paid, "broken": m.state == "broken"})
	var atl: Array = []
	for a in g.atms:
		atl.append({"tile": [a.tile.x, a.tile.y], "broken": a.state == "broken"})
	var pr: Variant = null
	if not g.pause_room.is_empty():
		pr = [g.pause_room["tile"].x, g.pause_room["tile"].y]
	var ob: Onboarding = g.ob
	var data := {
		"save_version": VERSION,
		"meta": {"ts": int(Time.get_unix_time_from_system()), "jour": day + 1, "argent": int(em.money), "note": snappedf(PrestigeManager.rating(), 0.1),
			"diff": GameManager.difficulty, "chapitre": GameManager.chapter},
		"difficulty": GameManager.difficulty,
		"tier": GameManager.tier,
		"story_seen": GameManager.story_seen,
		"renovated": GameManager.renovated,
		"extension": GameManager.extension,
		"hotel_rooms": GameManager.hotel_rooms,
		"hotel_book": g.hotel_book,
		"sol": GameManager.sol,
		"mur": GameManager.mur,
		"mise_min": GameManager.mise_min_set,
		"rtp_adj": GameManager.rtp_adj,
		"day": day,
		"economy": {"money": em.money, "debt": em.debt, "negative_days": em.negative_days, "month": em.month, "history": em.history},
		"prestige": {"reviews": PrestigeManager.reviews, "points": PrestigeManager.points},
		"staff": {"roster": StaffManager.roster, "next_id": StaffManager.next_id},
		"machines": ms,
		"pause_room": pr,
		"bins": g.bins_extra.map(func(b): return [b["tile"].x, b["tile"].y, b["kind"]]),
		"derby": null if g.derby == null else [g.derby.tile.x, g.derby.tile.y],
		"derby_comm": g.derby_commission(),
		"pok": null if g.pok.is_empty() else [g.pok["tile"].x, g.pok["tile"].y],
		"roul": null if g.roul.is_empty() else [g.roul["tile"].x, g.roul["tile"].y],
		"table": null if g.table.is_empty() else [g.table["tile"].x, g.table["tile"].y],
		"roue": null if g.wheel.is_empty() else [g.wheel["tile"].x, g.wheel["tile"].y],
		"roue_cfg": GameManager.roue_cfg,
		"bar": null if g.bar.is_empty() else [g.bar["tile"].x, g.bar["tile"].y],
		"atms": atl,
		"atm_fee": GameManager.atm_fee,
		"atm_level": GameManager.atm_level,
		"onboarding": {"active": ob.active, "flaques": ob.flaques, "repare": ob.repare, "caisse": ob.caisse, "jour_fini": ob.jour_fini or next_day, "amelioration": ob.amelioration},
	}
	var f := FileAccess.open(path(slot), FileAccess.WRITE)
	if f == null:
		return false
	f.store_string(JSON.stringify(data))
	f.close()
	return true

func migrate(d: Dictionary) -> Dictionary:
	# v1 : rien à migrer. Les futures versions ajoutent ici leurs conversions (v1 -> v2 -> ...).
	var v: int = int(d.get("save_version", 1))
	if v > VERSION:
		return {}
	return d

# Prépare une partie chargée ; retourne false si la sauvegarde est illisible.
func load_slot(slot: String) -> bool:
	if not FileAccess.file_exists(path(slot)):
		return false
	var d = JSON.parse_string(FileAccess.get_file_as_string(path(slot)))
	if typeof(d) != TYPE_DICTIONARY:
		return false
	d = migrate(d)
	if d.is_empty():
		return false
	GameManager.difficulty = d.get("difficulty", "standard")
	GameManager.tier = int(d.get("tier", 0))
	GameManager.new_game(GameManager.difficulty)
	GameManager.tier = int(d.get("tier", 0))
	GameManager.renovated = bool(d.get("renovated", false))
	GameManager.story_seen = d.get("story_seen", ["prologue"])
	GameManager.sol = 0
	GameManager.mur = 0
	GameManager.extension = 0          # remis à 1 par Game.expand_room() au chargement du monde
	GameManager.mise_min_set = float(d.get("mise_min", GameManager.mise_min_set))
	GameManager.rtp_adj = float(d.get("rtp_adj", 0.0))
	GameManager.apply_machine_settings()
	GameManager.atm_fee = float(d.get("atm_fee", 0.02))
	GameManager.atm_level = int(d.get("atm_level", 0))
	var e: Dictionary = d["economy"]
	var em := EconomyManager
	em.money = float(e["money"])
	em.debt = float(e["debt"])
	em.negative_days = int(e["negative_days"])
	em.month = e["month"]
	em.history = e["history"]
	PrestigeManager.reviews = []
	for r in d["prestige"]["reviews"]:
		PrestigeManager.reviews.append([float(r[0]), float(r[1]), float(r[2]), float(r[3])])
	PrestigeManager.points = float(d["prestige"]["points"])
	StaffManager.roster = d["staff"]["roster"]
	for s in StaffManager.roster:
		s["id"] = int(s["id"])
		s["niveau"] = int(s["niveau"])
		s["absent"] = int(s["absent"])
	StaffManager.next_id = int(d["staff"]["next_id"])
	TimeManager.day = int(d["day"])
	pending = d
	GameManager.resume = true
	return true

# Appelé par Game après la construction du monde.
func apply_world(g) -> void:
	if pending.is_empty():
		return
	var d := pending
	pending = {}
	if int(d.get("extension", 0)) >= 1:
		g.expand_room(true)
	if int(d.get("extension", 0)) >= 2:
		g.expand_room2(true)
	if int(d.get("extension", 0)) >= 3:
		g.expand_room3(true)
	GameManager.hotel_rooms = int(d.get("hotel_rooms", 0))
	g.hotel_book = (d.get("hotel_book", []) as Array).map(func(x): return int(x))
	GameManager.sol = int(d.get("sol", 0))
	GameManager.mur = int(d.get("mur", 0))
	g.room_view.queue_redraw()
	g.refresh_prestige()
	for sm in d["machines"]:
		var m: Machine = g.machines[int(sm["idx"])]
		g.solid.erase(m.tile)
		m.owned = bool(sm["owned"])
		m.set_model(String(sm.get("model", "rouillee")))
		m.paid = float(sm.get("paid", m.paid))
		if m.owned:
			g.put_machine(m, Vector2i(int(sm["tile"][0]), int(sm["tile"][1])))
			m.set_state("broken" if sm["broken"] else "idle")
			m.broke_t = 0.0
		m.refresh()
	for sa in d.get("atms", []):
		var at: Atm = g.put_atm(Vector2i(int(sa["tile"][0]), int(sa["tile"][1])))
		if sa["broken"]:
			at.set_state("broken")
	GameManager.roue_cfg = d.get("roue_cfg", GameManager.roue_cfg)
	for sb in d.get("bins", []):
		g.put_bin(Vector2i(int(sb[0]), int(sb[1])), String(sb[2]) if sb.size() > 2 else "bin")
	if d.get("derby", null) != null:
		g.put_derby(Vector2i(int(d["derby"][0]), int(d["derby"][1])))
	g.derby_comm = float(d.get("derby_comm", -1.0))
	if d.get("pok", null) != null:
		g.put_pok(Vector2i(int(d["pok"][0]), int(d["pok"][1])))
	if d.get("roul", null) != null:
		g.put_roul(Vector2i(int(d["roul"][0]), int(d["roul"][1])))
	if d.get("table", null) != null:
		g.put_table(Vector2i(int(d["table"][0]), int(d["table"][1])))
	if d.get("roue", null) != null:
		g.put_wheel(Vector2i(int(d["roue"][0]), int(d["roue"][1])))
	if d.get("bar", null) != null:
		g.put_bar(Vector2i(int(d["bar"][0]), int(d["bar"][1])))
	if d["pause_room"] != null:
		g.put_pause(Vector2i(int(d["pause_room"][0]), int(d["pause_room"][1])))
	g.rebuild_astar()
	var o: Dictionary = d["onboarding"]
	g.ob.active = bool(o["active"])
	g.ob.flaques = int(o["flaques"])
	g.ob.repare = bool(o["repare"])
	g.ob.caisse = bool(o["caisse"])
	g.ob.jour_fini = bool(o["jour_fini"])
	g.ob.amelioration = bool(o["amelioration"])

# ------------------------------------------------------------------ options (hors partie)
func save_settings() -> void:
	var f := FileAccess.open(SETTINGS, FileAccess.WRITE)
	if f != null:
		f.store_string(JSON.stringify(GameManager.settings))
		f.close()

func load_settings() -> void:
	if not FileAccess.file_exists(SETTINGS):
		return
	var d = JSON.parse_string(FileAccess.get_file_as_string(SETTINGS))
	if typeof(d) == TYPE_DICTIONARY:
		for k in d:
			GameManager.settings[k] = d[k]
	apply_display()

func apply_display() -> void:
	var fs: bool = GameManager.settings.get("plein_ecran", false)
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if fs else DisplayServer.WINDOW_MODE_WINDOWED)
