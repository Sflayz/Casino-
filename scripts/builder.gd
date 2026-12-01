class_name Builder extends Node2D
# Mode Construction (Tab) : poser, déplacer (gratuit), revendre (50 %) sur une grille de 32×32.
var g
var active := false
var tool := "move"          # move | sell | place
var item := ""              # machine | pause
var carried = null          # {"kind","ref","from"}
var tile := Vector2i(-1, -1)
var valid := false
var ghost: Sprite2D
var ghost_pause: Sprite2D
var ghost_atm: Sprite2D
var ghost_bar: Sprite2D
var ghost_wheel: Sprite2D
var ghost_table: Sprite2D
var ghost_roul: Sprite2D
var ghost_pok: Sprite2D
var ghost_derby: Sprite2D
var ghost_bin: Sprite2D
var model_sel := "rouillee"
const DECO := ["bin", "plante", "statue", "poste", "camera", "hotel"]
const ITEMS := {
	"machine": {"nom": "Machine Rouillée 777", "prix": 350.0},
	"pause": {"nom": "Salle de Pause", "prix": 1200.0},
	"atm": {"nom": "Distributeur de billets", "prix": 1200.0},
	"bar": {"nom": "Bar", "prix": 3000.0},
	"wheel": {"nom": "Roue", "prix": 2500.0},
	"table": {"nom": "Blackjack", "prix": 3500.0},
	"roul": {"nom": "Roulette", "prix": 7500.0},
	"pok": {"nom": "Poker", "prix": 5000.0},
	"derby": {"nom": "Derby", "prix": 8500.0},
	"bin": {"nom": "Poubelle", "prix": 120.0},
	"plante": {"nom": "Plante", "prix": 150.0},
	"statue": {"nom": "Statue", "prix": 600.0},
	"poste": {"nom": "Poste de surveillance", "prix": 1500.0},
	"camera": {"nom": "Caméra", "prix": 600.0},
	"hotel": {"nom": "Hôtel Standard", "prix": 10000.0},
}
const RESELL := 0.5

func setup(game) -> void:
	g = game
	z_index = 190
	g.world.add_child(self)
	ghost = Sprite2D.new()
	ghost.texture = UI.tex("machine_777")
	ghost.hframes = 7
	ghost.centered = false
	ghost.offset = Vector2(-16, -37)
	ghost.visible = false
	add_child(ghost)
	ghost_atm = Sprite2D.new()
	ghost_atm.texture = UI.tex("atm")
	ghost_atm.hframes = 6
	ghost_atm.centered = false
	ghost_atm.offset = Vector2(-16, -37)
	ghost_atm.visible = false
	add_child(ghost_atm)
	ghost_bin = Sprite2D.new()
	ghost_bin.texture = UI.tex("bin")
	ghost_bin.centered = false
	ghost_bin.visible = false
	add_child(ghost_bin)
	ghost_pok = Sprite2D.new()
	ghost_pok.texture = UI.tex("table_pok")
	ghost_pok.centered = false
	ghost_pok.visible = false
	add_child(ghost_pok)
	ghost_derby = Sprite2D.new()
	ghost_derby.texture = UI.tex("derby")
	ghost_derby.centered = false
	ghost_derby.visible = false
	add_child(ghost_derby)
	ghost_roul = Sprite2D.new()
	ghost_roul.texture = UI.tex("table_roul")
	ghost_roul.centered = false
	ghost_roul.visible = false
	add_child(ghost_roul)
	ghost_table = Sprite2D.new()
	ghost_table.texture = UI.tex("table_bj")
	ghost_table.centered = false
	ghost_table.visible = false
	add_child(ghost_table)
	ghost_wheel = Sprite2D.new()
	ghost_wheel.texture = UI.tex("wheel_stand")
	ghost_wheel.centered = false
	ghost_wheel.visible = false
	add_child(ghost_wheel)
	ghost_bar = Sprite2D.new()
	ghost_bar.texture = UI.tex("bar")
	ghost_bar.centered = false
	ghost_bar.visible = false
	add_child(ghost_bar)
	ghost_pause = Sprite2D.new()
	ghost_pause.texture = UI.tex("pause_room")
	ghost_pause.centered = false
	ghost_pause.visible = false
	add_child(ghost_pause)
	visible = false

func toggle() -> void:
	if not active:
		if g.phase != "prep":
			g.msg("Construction possible seulement avant l'ouverture.", UI.DIM)
			UI.sfx("error")
			return
		if g.minigame_open or g.hud.bilan_open:
			return
	active = not active
	visible = active
	_cancel_carry()
	tool = "move"
	item = ""
	UI.sfx("click")
	g.hud.set_build_mode(active)

func set_tool(t: String, it := "") -> void:
	_cancel_carry()
	tool = t
	item = it
	UI.sfx("click")

# Zone de jeu cliquable : sous la barre du haut, au-dessus du dock, hors panneau Construction (flottant à droite).
func _in_view(mp: Vector2) -> bool:
	if mp.y < 44.0 or mp.y > 492.0:
		return false
	if mp.x >= 744.0 and mp.y <= 480.0:
		return false
	return true

func _cancel_carry() -> void:
	if carried != null:
		if carried["kind"] == "machine":
			g.put_machine(carried["ref"], carried["from"])
		elif carried["kind"] == "atm":
			g.put_atm(carried["from"], carried["ref"])
		elif carried["kind"] == "bar":
			g.put_bar(carried["from"])
		elif carried["kind"] == "wheel":
			g.put_wheel(carried["from"])
		elif carried["kind"] == "table":
			g.put_table(carried["from"])
		elif carried["kind"] == "roul":
			g.put_roul(carried["from"])
		elif carried["kind"] == "pok":
			g.put_pok(carried["from"])
		elif carried["kind"] == "derby":
			g.put_derby(carried["from"])
		elif DECO.has(carried["kind"]):
			g.put_bin(carried["from"], carried["kind"])
		else:
			g.put_pause(carried["from"])
		carried = null
	ghost_bar.visible = false
	ghost_wheel.visible = false
	ghost_table.visible = false
	ghost_bin.visible = false
	ghost.visible = false
	ghost_pause.visible = false
	ghost_atm.visible = false

func _process(_d: float) -> void:
	if not active:
		return
	queue_redraw()
	var mp: Vector2 = g.get_viewport().get_mouse_position()
	if not _in_view(mp):
		ghost.visible = false
		ghost_pause.visible = false
		ghost_atm.visible = false
		ghost_bar.visible = false
		ghost_wheel.visible = false
		ghost_table.visible = false
		ghost_roul.visible = false
		ghost_pok.visible = false
		ghost_derby.visible = false
		ghost_bin.visible = false
		tile = Vector2i(-1, -1)
		return
	tile = g.tile_of(g.screen_to_world(mp))
	var kind := ""
	if tool == "place":
		kind = item
	elif carried != null:
		kind = carried["kind"]
	ghost.visible = kind == "machine"
	ghost_pause.visible = kind == "pause"
	ghost_atm.visible = kind == "atm"
	ghost_bar.visible = kind == "bar"
	ghost_wheel.visible = kind == "wheel"
	ghost_table.visible = kind == "table"
	ghost_roul.visible = kind == "roul"
	ghost_pok.visible = kind == "pok"
	ghost_derby.visible = kind == "derby"
	ghost_bin.visible = DECO.has(kind)
	if DECO.has(kind):
		ghost_bin.texture = UI.tex(kind)
	if kind == "":
		return
	valid = can_place(kind, tile)
	var col := Color(0.55, 1.0, 0.6, 0.7) if valid else Color(1.0, 0.4, 0.4, 0.7)
	if kind == "machine":
		ghost.texture = UI.tex(Models.DATA[carried["ref"].model if carried != null else model_sel]["body"])
		ghost.position = Vector2(tile.x * 32 + 16, tile.y * 32 + 29)
		ghost.modulate = col
	elif kind == "atm":
		ghost_atm.position = Vector2(tile.x * 32 + 16, tile.y * 32 + 29)
		ghost_atm.modulate = col
	elif kind == "bar":
		ghost_bar.position = Vector2(tile.x * 32, tile.y * 32)
		ghost_bar.modulate = col
	elif kind == "wheel":
		ghost_wheel.position = Vector2(tile.x * 32, tile.y * 32)
		ghost_wheel.modulate = col
	elif kind == "derby":
		ghost_derby.position = Vector2(tile.x * 32, tile.y * 32)
		ghost_derby.modulate = col
	elif kind == "pok":
		ghost_pok.position = Vector2(tile.x * 32, tile.y * 32)
		ghost_pok.modulate = col
	elif kind == "roul":
		ghost_roul.position = Vector2(tile.x * 32, tile.y * 32)
		ghost_roul.modulate = col
	elif kind == "table":
		ghost_table.position = Vector2(tile.x * 32, tile.y * 32)
		ghost_table.modulate = col
	elif DECO.has(kind):
		ghost_bin.position = Vector2(tile.x * 32, tile.y * 32)
		ghost_bin.modulate = col
	else:
		ghost_pause.position = Vector2(tile.x * 32, tile.y * 32)
		ghost_pause.modulate = col

func _draw() -> void:
	if g.has_poste():
		var rr: float = float(Data.g("cameras.rayon")) * 32.0
		for cb in g.cam_nodes():
			draw_circle(Vector2(cb["tile"].x * 32 + 16, cb["tile"].y * 32 + 16), rr, Color(0.3, 0.6, 1.0, 0.10))
	for y in range(2, g.rows - 1):
		for x in range(1, g.cols - 1):
			draw_rect(Rect2(x * 32, y * 32, 32, 32), Color(1, 1, 1, 0.16), false, 1.0)
	if tile.x >= 0:
		draw_rect(Rect2(tile.x * 32, tile.y * 32, 32, 32), Color(1, 0.9, 0.5, 0.35) if tool != "sell" else Color(1, 0.3, 0.3, 0.35), false, 2.0)
		var kind: String = item if tool == "place" else (carried["kind"] if carried != null else "")
		if kind == "camera":
			draw_circle(Vector2(tile.x * 32 + 16, tile.y * 32 + 16), float(Data.g("cameras.rayon")) * 32.0, Color(0.3, 0.6, 1.0, 0.14))
		if kind == "machine" or kind == "atm":
			draw_rect(Rect2(tile.x * 32 + 4, (tile.y + 1) * 32 + 4, 24, 24), Color(0.5, 0.9, 1.0, 0.18))

# ---- règles de placement
func cells_of(kind: String, t: Vector2i) -> Array:
	if kind == "pause":
		return [t, t + Vector2i(1, 0), t + Vector2i(0, 1), t + Vector2i(1, 1)]
	if kind == "bar":
		return g.bar_cells(t)
	if kind == "wheel":
		return g.wheel_cells(t)
	if kind == "table":
		return g.table_cells(t)
	if kind == "pok":
		return g.pok_cells(t)
	if kind == "derby":
		return g.derby_cells(t)
	if kind == "roul":
		return g.roul_cells(t)
	return [t]

func can_place(kind: String, t: Vector2i) -> bool:
	var own_cells := []
	if carried != null:
		own_cells = cells_of(carried["kind"], carried["from"])
	var extra := cells_of(kind, t)
	for c in extra:
		if c.x < 1 or c.x > g.cols - 2 or c.y < 2 or c.y > g.rows - 2:
			return false
		if g.solid.has(c) and not own_cells.has(c):
			return false
		if (kind == "machine" or kind == "atm") and g.pause_cells.has(c):
			return false
		if kind == "pause" and (g.machine_at(c) != null or g.atm_at(c) != null):
			return false
	if kind == "hotel" and t.x != 1:
		return false
	if DECO.has(kind):
		for c in extra:
			if c.y < 3 or g.pause_cells.has(c) or c == g.entry_tile() or (c.x == 12 and c.y >= 4) or g.machine_at(c) != null:
				return false
		return g.path_ok(extra, own_cells)
	if kind == "derby":
		var dseats: Array = g.derby_seat_tiles(t)
		for c in extra + dseats:
			if g.pause_cells.has(c) or c == g.entry_tile() or (c.x == 12 and c.y >= 4) or c.x > g.cols - 3 or c.x < 1 or c.y < 3:
				return false
		for s in dseats:
			if s.y > g.rows - 2 or (g.solid.has(s) and not own_cells.has(s)):
				return false
		return g.path_ok(extra, own_cells, dseats)
	if kind == "pok":
		var pseats: Array = g.pok_seat_tiles(t)
		var ppost := Vector2i(t.x + 1, t.y - 1)
		if ppost.y < 3 or g.solid.has(ppost):
			return false
		for c in extra + pseats:
			if g.pause_cells.has(c) or c == g.entry_tile() or (c.x == 12 and c.y >= 4) or c.x > g.cols - 3 or c.x < 1:
				return false
		for s in pseats:
			if s.y > g.rows - 2 or (g.solid.has(s) and not own_cells.has(s)):
				return false
		return g.path_ok(extra, own_cells, pseats)
	if kind == "roul":
		var rseats: Array = g.roul_seat_tiles(t)
		var rpost := Vector2i(t.x + 1, t.y - 1)
		if rpost.y < 3 or g.solid.has(rpost):
			return false
		for c in extra + rseats:
			if g.pause_cells.has(c) or c == g.entry_tile() or (c.x == 12 and c.y >= 4) or c.x > g.cols - 3 or c.x < 1:
				return false
		for s in rseats:
			if s.y > g.rows - 2 or (g.solid.has(s) and not own_cells.has(s)):
				return false
		return g.path_ok(extra, own_cells, rseats)
	if kind == "table":
		var seats: Array = g.table_seat_tiles(t)
		var post := Vector2i(t.x + 1, t.y - 1)
		if post.y < 3 or g.solid.has(post):
			return false
		for c in extra + seats:
			if g.pause_cells.has(c) or c == g.entry_tile() or (c.x == 12 and c.y >= 4) or c.x > g.cols - 3 or c.x < 1:
				return false
		for s in seats:
			if s.y > g.rows - 2 or (g.solid.has(s) and not own_cells.has(s)):
				return false
		return g.path_ok(extra, own_cells, seats)
	if kind == "wheel":
		var spots: Array = g.wheel_spots(t)
		for c in extra + spots:
			if g.pause_cells.has(c) or c == g.entry_tile() or (c.x == 12 and c.y >= 4) or c.x > g.cols - 3:
				return false
		for s in spots:
			if s.y > g.rows - 2 or (g.solid.has(s) and not own_cells.has(s)):
				return false
		return g.path_ok(extra, own_cells, spots)
	if kind == "bar":
		var seats: Array = g.bar_seat_tiles(t).slice(0, 4)
		var post := Vector2i(t.x + 4, t.y)
		if post.x > g.cols - 2 or g.solid.has(post):
			return false
		for c in extra + seats:
			if g.pause_cells.has(c) or c == g.entry_tile() or (c.x == 12 and c.y >= 4):
				return false
		for s in seats:
			if s.y > g.rows - 2 or (g.solid.has(s) and not own_cells.has(s)):
				return false
		return g.path_ok(extra, own_cells, seats)
	if kind == "machine" or kind == "atm":
		var f := Vector2i(t.x, t.y + 1)
		if f.y > g.rows - 2 or (g.solid.has(f) and not own_cells.has(f)) or g.pause_cells.has(f):
			return false
		extra = [t]
	else:
		# la salle de pause n'est pas solide mais ne doit pas couvrir l'entrée ni la file
		for c in extra:
			if c == g.entry_tile() or c.x == 12 and c.y >= 4:
				return false
		return true
	return g.path_ok(extra, own_cells)

# Appelé par Game._input : le Builder vit dans le SubViewport, qui ne reçoit pas les événements souris.
func handle_input(e: InputEvent) -> void:
	if not active:
		return
	if e is InputEventKey and e.pressed and not e.echo:
		if e.physical_keycode == KEY_ESCAPE:
			if carried != null or tool != "move":
				_cancel_carry()
				tool = "move"
				item = ""
			else:
				toggle()
			g.get_viewport().set_input_as_handled()
		elif e.physical_keycode == KEY_R:
			g.msg("Rotation : sans effet sur ces objets (utile pour les tables, M2).", UI.DIM)
		return
	if not (e is InputEventMouseButton and e.pressed):
		return
	var mp: Vector2 = g.get_viewport().get_mouse_position()
	if not _in_view(mp):
		return
	if e.button_index == MOUSE_BUTTON_RIGHT:
		_cancel_carry()
		tool = "move"
		item = ""
		return
	if e.button_index != MOUSE_BUTTON_LEFT:
		return
	g.get_viewport().set_input_as_handled()
	_click()

func _click() -> void:
	if tool == "place":
		_place_new()
	elif tool == "sell":
		_sell_at()
	else:
		if carried != null:
			_drop()
		else:
			_pick()

func _place_new() -> void:
	if not valid:
		UI.sfx("error")
		return
	var price: float = Models.price(model_sel) if item == "machine" else float(ITEMS[item]["prix"])
	if g.money < price:
		UI.sfx("error")
		g.msg("Pas assez de trésorerie (%s)." % Data.money(price), UI.RED)
		return
	if item == "hotel":
		if GameManager.tier < 2:
			g.msg("L'Hôtel se débloque au palier 2 (F4).", UI.DIM)
			UI.sfx("error")
			return
		if g.has_hotel():
			g.msg("Un seul Hôtel Standard.", UI.DIM)
			UI.sfx("error")
			return
		g.money -= price
		g.put_bin(tile, "hotel")
		GameManager.hotel_rooms = int(Data.g("hotel.chambres"))
		g.msg("Hôtel Standard ouvert (-%d €) : %d chambres à %d €/nuit. Les Habitués réservent." % [int(price), GameManager.hotel_rooms, int(Data.g("hotel.tarif"))], UI.GOLD_L)
	elif item == "poste" or item == "camera":
		if GameManager.tier < 2:
			g.msg("La vidéosurveillance se débloque au palier 2 (F4).", UI.DIM)
			UI.sfx("error")
			return
		if item == "poste" and g.has_poste():
			g.msg("Un seul poste de surveillance.", UI.DIM)
			UI.sfx("error")
			return
		if item == "camera" and (not g.has_poste() or g.cam_count() >= int(Data.g("cameras.max"))):
			g.msg("Il faut un poste de surveillance (max %d caméras)." % int(Data.g("cameras.max")), UI.DIM)
			UI.sfx("error")
			return
		g.money -= price
		g.put_bin(tile, item)
		g.msg("%s posé(e) (-%d €)." % [ITEMS[item]["nom"], int(price)], UI.GOLD_L)
	elif DECO.has(item):
		g.money -= price
		g.put_bin(tile, item)
		if item == "bin":
			g.msg("Poubelle posée (-%d €) : -40 %% de salissure dans 4 tuiles." % int(price), UI.GOLD_L)
		else:
			g.msg("%s posée (-%d €) : Prestige %d pts." % [ITEMS[item]["nom"], int(price), int(PrestigeManager.points)], UI.GOLD_L)
	elif item == "derby":
		if GameManager.tier < 2:
			g.msg("Le Derby se débloque au palier 2 (F4).", UI.DIM)
			UI.sfx("error")
			return
		if g.derby != null:
			g.msg("Un seul Derby pour l'instant.", UI.DIM)
			UI.sfx("error")
			return
		g.money -= price
		g.put_derby(tile)
		g.msg("Derby installé (-%d €). Aucun croupier : un technicien suffit." % int(price), UI.GOLD_L)
	elif item == "pok":
		if GameManager.tier < 2:
			g.msg("Le Poker se débloque au palier 2 (F4).", UI.DIM)
			UI.sfx("error")
			return
		if not g.pok.is_empty():
			g.msg("Un seul Poker pour l'instant.", UI.DIM)
			UI.sfx("error")
			return
		g.money -= price
		g.put_pok(tile)
		g.msg("Poker installée (-%d €). Embauche un croupier de plus (F2) pour l'ouvrir." % int(price), UI.GOLD_L)
	elif item == "roul":
		if GameManager.tier < 2:
			g.msg("La Roulette se débloque au palier 2 (F4).", UI.DIM)
			UI.sfx("error")
			return
		if not g.roul.is_empty():
			g.msg("Une seule Roulette pour l'instant.", UI.DIM)
			UI.sfx("error")
			return
		g.money -= price
		g.put_roul(tile)
		g.msg("Roulette installée (-%d €). Embauche un 2e croupier (F2) pour l'ouvrir." % int(price), UI.GOLD_L)
	elif item == "table":
		if GameManager.tier < 1:
			g.msg("La table de Blackjack se débloque au palier 1 (F4).", UI.DIM)
			UI.sfx("error")
			return
		if not g.table.is_empty():
			g.msg("Une seule table au Petit Club.", UI.DIM)
			UI.sfx("error")
			return
		g.money -= price
		g.put_table(tile)
		g.msg("Table installée (-%d €). Embauche un croupier (F2) pour l'ouvrir." % int(price), UI.GOLD_L)
	elif item == "wheel":
		if GameManager.tier < 1:
			g.msg("La Roue se débloque au palier 1 (F4).", UI.DIM)
			UI.sfx("error")
			return
		if not g.wheel.is_empty():
			g.msg("Une seule Roue au Petit Club.", UI.DIM)
			UI.sfx("error")
			return
		g.money -= price
		g.put_wheel(tile)
		g.msg("Roue installée (-%d €). Règle-la avant l'ouverture (bouton Roue)." % int(price), UI.GOLD_L)
	elif item == "bar":
		if GameManager.tier < 1:
			g.msg("Le Bar se débloque au palier 1 (F4).", UI.DIM)
			UI.sfx("error")
			return
		if not g.bar.is_empty():
			g.msg("Un seul Bar au Petit Club.", UI.DIM)
			UI.sfx("error")
			return
		g.money -= price
		g.put_bar(tile)
		g.msg("Bar installé (-%d €). Embauche un barman (F2) pour l'ouvrir." % int(price), UI.GOLD_L)
	elif item == "atm":
		if g.atms.size() >= g.atm_limit():
			g.msg("Distributeur : %d maximum à ce palier." % g.atm_limit(), UI.DIM)
			UI.sfx("error")
			return
		g.money -= price
		g.put_atm(tile)
		g.msg("Distributeur installé (-%d €). Les clients à court de jetons peuvent retirer un ticket de jeu." % int(price), UI.GOLD_L)
	elif item == "machine":
		var m = g.free_machine()
		if m == null:
			g.msg("Plus de machine en réserve (6 max au Taudis).", UI.DIM)
			UI.sfx("error")
			return
		g.money -= price
		g.put_machine(m, tile)
		m.set_model(model_sel)
		m.owned = true
		m.set_state("idle")
		m.refresh()
		g.ob.amelioration = true
		g.msg("%s installée (-%d €)." % [Models.nom(model_sel), int(price)], UI.GOLD_L)
	else:
		if not g.pause_room.is_empty():
			g.msg("Une seule Salle de Pause.", UI.DIM)
			UI.sfx("error")
			return
		g.money -= price
		g.put_pause(tile)
		g.ob.amelioration = true
		g.msg("Salle de Pause aménagée (-%d €). L'équipe récupère de l'énergie (+40 %% en 20 min)." % int(price), UI.GOLD_L)
	UI.sfx("buy")
	g.fx("dust", Vector2(tile.x * 32 + 16, tile.y * 32 + 24), 10)
	set_tool("move")

func _pick() -> void:
	if g.bin_at(tile) != null:
		carried = {"kind": g.bin_at(tile)["kind"], "ref": null, "from": tile}
		g.remove_bin(tile)
		UI.sfx("click")
		return
	if g.derby != null and g.derby_cells(g.derby.tile).has(tile):
		carried = {"kind": "derby", "ref": null, "from": g.derby.tile}
		g.remove_derby()
		UI.sfx("click")
		return
	if not g.pok.is_empty() and g.pok_cells(g.pok["tile"]).has(tile):
		carried = {"kind": "pok", "ref": null, "from": g.pok["tile"]}
		g.remove_pok()
		UI.sfx("click")
		return
	if not g.roul.is_empty() and g.roul_cells(g.roul["tile"]).has(tile):
		carried = {"kind": "roul", "ref": null, "from": g.roul["tile"]}
		g.remove_roul()
		UI.sfx("click")
		return
	if not g.table.is_empty() and g.table_cells(g.table["tile"]).has(tile):
		carried = {"kind": "table", "ref": null, "from": g.table["tile"]}
		g.remove_table()
		UI.sfx("click")
		return
	if not g.wheel.is_empty() and g.wheel_cells(g.wheel["tile"]).has(tile):
		carried = {"kind": "wheel", "ref": null, "from": g.wheel["tile"]}
		g.remove_wheel()
		UI.sfx("click")
		return
	if not g.bar.is_empty() and g.bar_cells(g.bar["tile"]).has(tile):
		carried = {"kind": "bar", "ref": null, "from": g.bar["tile"]}
		g.remove_bar()
		UI.sfx("click")
		return
	var a = g.atm_at(tile)
	if a != null:
		carried = {"kind": "atm", "ref": a, "from": a.tile}
		g.solid.erase(a.tile)
		g.rebuild_astar()
		a.visible = false
		UI.sfx("click")
		return
	var m = g.machine_at(tile)
	if m != null:
		carried = {"kind": "machine", "ref": m, "from": m.tile}
		g.solid.erase(m.tile)
		g.rebuild_astar()
		m.visible = false
		UI.sfx("click")
		return
	if g.pause_cells.has(tile):
		carried = {"kind": "pause", "ref": null, "from": g.pause_room["tile"]}
		g.remove_pause_nodes()
		UI.sfx("click")

func _drop() -> void:
	if not valid:
		UI.sfx("error")
		return
	if carried["kind"] == "machine":
		g.put_machine(carried["ref"], tile)
	elif carried["kind"] == "atm":
		g.put_atm(tile, carried["ref"])
	elif carried["kind"] == "bar":
		g.put_bar(tile)
	elif carried["kind"] == "wheel":
		g.put_wheel(tile)
	elif carried["kind"] == "pok":
		g.put_pok(tile)
	elif carried["kind"] == "derby":
		g.put_derby(tile)
	elif carried["kind"] == "roul":
		g.put_roul(tile)
	elif carried["kind"] == "table":
		g.put_table(tile)
	elif DECO.has(carried["kind"]):
		g.put_bin(tile, carried["kind"])
	else:
		g.put_pause(tile)
	carried = null
	ghost_bar.visible = false
	ghost_wheel.visible = false
	ghost_table.visible = false
	ghost_roul.visible = false
	ghost_pok.visible = false
	ghost_derby.visible = false
	ghost_bin.visible = false
	ghost_atm.visible = false
	ghost.visible = false
	ghost_pause.visible = false
	UI.sfx("buy", 1.2, -6.0)
	g.msg("Déplacé (gratuit).", UI.DIM)

func _sell_at() -> void:
	if g.bin_at(tile) != null:
		var dk: String = g.bin_at(tile)["kind"]
		var vn: float = ITEMS[dk]["prix"] * RESELL
		g.money += vn
		g.remove_bin(tile)
		g.msg("Décor revendu : +%d €." % int(vn), UI.GOLD_L)
		UI.sfx("coin")
		return
	if g.derby != null and g.derby_cells(g.derby.tile).has(tile):
		var vd: float = ITEMS["derby"]["prix"] * RESELL
		g.money += vd
		g.remove_derby()
		g.msg("Derby revendu : +%d € (50 %%)." % int(vd), UI.GOLD_L)
		UI.sfx("coin")
		return
	if not g.pok.is_empty() and g.pok_cells(g.pok["tile"]).has(tile):
		var vp: float = ITEMS["pok"]["prix"] * RESELL
		g.money += vp
		g.remove_pok()
		g.msg("Poker revendue : +%d € (50 %%)." % int(vp), UI.GOLD_L)
		UI.sfx("coin")
		return
	if not g.roul.is_empty() and g.roul_cells(g.roul["tile"]).has(tile):
		var vr: float = ITEMS["roul"]["prix"] * RESELL
		g.money += vr
		g.remove_roul()
		g.msg("Roulette revendue : +%d € (50 %%)." % int(vr), UI.GOLD_L)
		UI.sfx("coin")
		return
	if not g.table.is_empty() and g.table_cells(g.table["tile"]).has(tile):
		var vt: float = ITEMS["table"]["prix"] * RESELL
		g.money += vt
		g.remove_table()
		g.msg("Table revendue : +%d € (50 %%)." % int(vt), UI.GOLD_L)
		UI.sfx("coin")
		return
	if not g.wheel.is_empty() and g.wheel_cells(g.wheel["tile"]).has(tile):
		var vw: float = ITEMS["wheel"]["prix"] * RESELL
		g.money += vw
		g.remove_wheel()
		g.msg("Roue revendue : +%d € (50 %%)." % int(vw), UI.GOLD_L)
		UI.sfx("coin")
		return
	if not g.bar.is_empty() and g.bar_cells(g.bar["tile"]).has(tile):
		var vb: float = ITEMS["bar"]["prix"] * RESELL
		g.money += vb
		g.remove_bar()
		g.msg("Bar revendu : +%d € (50 %%)." % int(vb), UI.GOLD_L)
		UI.sfx("coin")
		return
	var a = g.atm_at(tile)
	if a != null:
		var va: float = ITEMS["atm"]["prix"] * RESELL
		g.money += va
		g.remove_atm(a)
		g.msg("Distributeur revendu : +%d € (50 %%)." % int(va), UI.GOLD_L)
		UI.sfx("coin")
		return
	var m = g.machine_at(tile)
	if m != null:
		var v: float = m.paid * RESELL
		g.money += v
		g.solid.erase(m.tile)
		m.owned = false
		m.refresh()
		g.rebuild_astar()
		g.msg("Machine revendue : +%d € (50 %%)." % int(v), UI.GOLD_L)
		UI.sfx("coin")
		return
	if g.pause_cells.has(tile):
		var v2: float = ITEMS["pause"]["prix"] * RESELL
		g.money += v2
		g.remove_pause_nodes()
		g.pause_room = {}
		g.pause_cells = []
		g.msg("Salle de Pause revendue : +%d € (50 %%)." % int(v2), UI.GOLD_L)
		UI.sfx("coin")
