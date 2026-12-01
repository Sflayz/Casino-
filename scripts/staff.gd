class_name Staff extends Node2D
# Employé en salle : caissier (sert la file), technicien (répare), agent d'entretien (éponge).
var g
var e: Dictionary
var path: Array = []
var facing := 0
var anim := 0.0
var spr: Sprite2D
var state := "enter"       # enter | idle | to_task | work | leaving
var task = null
var task_t := 0.0
var task_need := 0.0
const SPEED := 85.0

func _post() -> Vector2:
	if e["role"] == "barman" and not g.bar.is_empty():
		return g.bar_post()
	if e["role"] == "croupier":
		var kinds: Array = g.croupier_kinds()
		var ki: int = g.croupier_ids().find(e["id"])
		if ki >= 0 and ki < kinds.size():
			return g.table_post() if kinds[ki] == "bj" else (g.roul_post() if kinds[ki] == "roul" else g.pok_post())
	return POSTS.get(e["role"], POSTS["caissier"])
const POSTS := {"vigile": Vector2(5 * 32 + 16, 9 * 32 + 16), "caissier": Vector2(12 * 32 + 16, 10 * 32 + 16), "technicien": Vector2(14 * 32 + 16, 10 * 32 + 16), "entretien": Vector2(2 * 32 + 16, 10 * 32 + 16)}

func setup(game, emp: Dictionary) -> void:
	g = game
	e = emp
	spr = Sprite2D.new()
	spr.texture = UI.tex("char_" + StaffManager.ROLES[e["role"]]["look"])
	spr.hframes = 23
	spr.centered = false
	spr.offset = Vector2(-16, -28)
	add_child(spr)
	position = Vector2(Game.DOOR.x * 32 + 16, Game.DOOR.y * 32 + 16)
	_go(_post())

func _go(p: Vector2) -> void:
	path = g.find_path(g.tile_of(position), g.tile_of(p))

func _step(dm: float) -> bool:
	if path.is_empty():
		return true
	var remain := SPEED * StaffManager.vitesse(e) * dm
	while remain > 0.0 and not path.is_empty():
		var tgt: Vector2 = path[0]
		var d := tgt - position
		var l := d.length()
		if l <= remain:
			position = tgt
			remain -= l
			path.pop_front()
		else:
			position += d / l * remain
			remain = 0.0
		if l > 0.01:
			if absf(d.x) > absf(d.y):
				facing = 3 if d.x > 0 else 2
			else:
				facing = 0 if d.y > 0 else 1
	return path.is_empty()

func leave() -> void:
	_free_task()
	state = "leaving"
	_go(Vector2(Game.DOOR.x * 32 + 16, Game.DOOR.y * 32 + 16))

func _free_task() -> void:
	if task != null:
		if task is Dictionary:
			task["claim"] = null
		elif is_instance_valid(task):
			task.tech = null
			if task.reserved == self:
				task.reserved = null
	task = null

func tick(dm: float) -> void:
	# énergie
	if state != "leaving" and state != "rest":
		var drain := 100.0 / 660.0 * dm
		if e["niveau"] == 3:
			drain *= 0.8
		drain *= StaffManager.TRAITS[e["trait"]].get("fatigue", 1.0)
		e["energie"] = maxf(0.0, e["energie"] - drain)
	match state:
		"enter":
			if _step(dm):
				state = "idle"
		"leaving":
			if _step(dm):
				g.staff_gone(self)
		"idle":
			_idle(dm)
		"to_rest":
			if _step(dm):
				state = "rest"
				task_t = 0.0
		"rest":
			task_t += dm
			e["energie"] = minf(100.0, e["energie"] + 40.0 * dm / 20.0)
			if task_t >= 20.0:
				state = "idle"
				_go(_post())
		"to_task":
			if task == null or (task is Dictionary and not g.puddles.has(task)) or (not (task is Dictionary) and is_instance_valid(task) and task.state != "broken" and task.state != "idle") or (not (task is Dictionary) and is_instance_valid(task) and task.state == "idle" and task.occupant != null):
				_free_task()
				state = "idle"
				_go(_post())
			elif _step(dm):
				state = "work"
				task_t = 0.0
		"work":
			_work(dm)

func _idle(dm: float) -> void:
	if e["energie"] < 30.0 and not g.pause_room.is_empty():
		state = "to_rest"
		path = g.find_path(g.tile_of(position), g.tile_of(g.pause_spot()))
		return
	if not path.is_empty():
		_step(dm)
	match e["role"]:
		"caissier":
			if g.queue.is_empty():
				return
			var c: Client = g.queue[0]
			if c.state != Client.S.QUEUE or not c.path.is_empty() or position.distance_to(POSTS["caissier"]) > 10.0:
				task_t = 0.0
				return
			if g.work_target.get("type", "") == "caisse" and g.work_progress > 0.0:
				return
			task_t += dm
			if task_t >= 3.0 / StaffManager.vitesse(e):
				task_t = 0.0
				c.unpleasant = StaffManager.exhausted(e)
				c.k *= StaffManager.TRAITS[e["trait"]].get("frust", 1.0)
				g.serve_front()
		"technicien":
			for m in g.machines + g.atms + g.derbies():
				if m.owned and m.state == "broken" and m.tech == null:
					m.tech = self
					task = m
					state = "to_task"
					task_need = [8.0, 6.0, 4.0][e["niveau"] - 1]
					path = g.find_path(g.tile_of(position), Vector2i(m.tile.x, m.tile.y + 1))
					return
			# Temps libre : entretien préventif de la machine la moins soignée (libre, hors panne)
			var best = null
			for m in g.machines:
				if m.owned and m.visible and m.state == "idle" and m.occupant == null and m.tech == null and m.care < float(Data.g("maintenance.seuil_soin")):
					if best == null or m.care < best.care:
						best = m
			if best != null:
				best.tech = self
				best.reserved = self
				task = best
				state = "to_task"
				task_need = float(Data.g("maintenance.duree_intervention_min")[e["niveau"] - 1])
				path = g.find_path(g.tile_of(position), Vector2i(best.tile.x, best.tile.y + 1))
		"entretien":
			for p in g.puddles:
				if p.get("claim", null) == null:
					p["claim"] = self
					task = p
					state = "to_task"
					task_need = 2.5
					path = g.find_path(g.tile_of(position), p["tile"])
					return

func _work(dm: float) -> void:
	task_t += dm * StaffManager.vitesse(e)
	if task_t >= task_need:
		if task is Dictionary:
			if g.puddles.has(task):
				g.mop(task, false)
		elif is_instance_valid(task) and task.state == "broken":
			task.tech = null
			g.repair_machine(task, false)
		elif is_instance_valid(task) and task.state == "idle":
			task.tech = null
			if task.reserved == self:
				task.reserved = null
			task.care = 1.0
			g.fx("dust", task.position + Vector2(0, -12), 8)
			g._popup(task.position + Vector2(0, -44), "Entretenue", UI.GREEN, 0)
			UI.sfx("click", 1.3, -10.0, task.position)
		task = null
		state = "idle"
		_go(_post())

func _process(delta: float) -> void:
	var f := facing * 4
	if state == "work":
		f = (21 if e["role"] == "entretien" else 16) + int(Time.get_ticks_msec() / 220.0) % 2
	elif not path.is_empty():
		anim += delta * 8.0
		f = facing * 4 + int(anim) % 4
	spr.frame = f
	if StaffManager.exhausted(e):
		spr.modulate = Color(0.8, 0.8, 0.95)
	else:
		spr.modulate = Color.WHITE
