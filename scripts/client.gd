class_name Client extends Node2D
enum S { ENTER, QUEUE, LOBBY, TO_MACHINE, PLAY, LEAVE, REFUSED, ATM, BAR, WHEEL, TABLE }
var g
var state := S.ENTER
var profil := "curieux"
var k := 1.0
var budget := 0.0
var budget0 := 0.0
var budget_init := 0.0
var atm = null
var atm_uses := 0
var fee_high := false
var fee_free := false
var ticket := false
var soif := 0.0
var wheel_spins := 0
var table_seat := Vector2i(-1, -1)
var table_refused := false
var roul_refused := false
var cheater := false
var cheat_rate := 0.0
var cheat_stay := 0.0
var cheat_t := 0.0
var cheat_vole := 0.0
var pok_refused := false
var derby_refused := false
var table_kind := "bj"
var hands_left := 0
var hand_t := 0.0
var wheel_refused := false
var wheel_t := 0.0
var drinks := 0
var bar_seat := Vector2i(-1, -1)
var bar_t := 0.0
var bar_refused := false
var mise_mult := 1.0
var ticket_spr: Sprite2D
var pct := 0.03
var frust := 0.0
var max_frust := 0.0
var incident := false
var wait_start := 0.0
var attente := 0.0
var started := false
var depuis_gros := 0.0
var gros := 0
var machine: Machine = null
var turn_t := 0.0
var path: Array = []
var spot_idx := -1
var hold_t := 0.0
var facing := 0
var anim := 0.0
var spr: Sprite2D
var bubble: Sprite2D
const SPEED := 75.0

func setup(game, prof: String, kk: float, b: float, p: float) -> void:
	g = game
	profil = prof
	k = kk
	budget = b
	budget0 = b
	budget_init = b
	pct = p
	soif = Data.rng.randf_range(float(Data.g("bar.soif_depart")[0]), float(Data.g("bar.soif_depart")[1]))
	spr = Sprite2D.new()
	look = "%s_%s" % [prof, ["a", "b", "c"][Data.rng.randi() % (3 if prof != "mauvais_perdant" else 2)]]
	spr.texture = UI.tex("char_" + look)
	spr.hframes = 23
	spr.centered = false
	spr.offset = Vector2(-16, -28)
	add_child(spr)
	bubble = Sprite2D.new()
	bubble.texture = UI.small_icon(2)
	bubble.position = Vector2(0, -38)
	bubble.visible = false
	add_child(bubble)
	ticket_spr = Sprite2D.new()
	ticket_spr.texture = UI.tex("ticket")
	ticket_spr.position = Vector2(9, -14)
	ticket_spr.visible = false
	add_child(ticket_spr)

func set_bubble(i: int) -> void:
	if i < 0:
		bubble.visible = false
	else:
		bubble.visible = true
		bubble.texture = UI.small_icon(i)

func go_to(tile: Vector2i) -> void:
	var from: Vector2i = g.tile_of(position)
	path = g.find_path(from, tile)

func bump(v: float) -> void:
	frust = minf(100.0, frust + v * GameManager.diff()["frust"])
	max_frust = maxf(max_frust, frust)

func moving_step(dm: float) -> bool:
	# avance sur le chemin ; renvoie true quand le chemin est fini
	if path.is_empty():
		return true
	var remain := SPEED * dm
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

func _process(delta: float) -> void:
	var f := facing * 4
	if state == S.PLAY:
		f = 16 + int(Time.get_ticks_msec() / 260.0 + get_instance_id()) % 2
		if frust >= 85.0:
			f = 19
	elif not path.is_empty():
		anim += delta * 8.0 * minf(maxf(g.speed, 1), 2)
		f = facing * 4 + int(anim) % 4
	elif state == S.REFUSED or (frust >= 60.0 and state != S.LEAVE):
		f = 19
	elif state == S.LEAVE and incident:
		f = 19
	elif state == S.LEAVE and raison_sad:
		f = 20
	spr.frame = f
	ticket_spr.visible = ticket and (state == S.LOBBY or state == S.TO_MACHINE)
	if frust >= 85.0 and state != S.LEAVE:
		# halo rouge qui pulse + vibration de l'icône : client à bout
		var k := 0.5 + 0.5 * sin(Time.get_ticks_msec() / 90.0)
		spr.modulate = Color(1.0, 1.0 - 0.35 * k, 1.0 - 0.35 * k)
		if bubble != null:
			bubble.position.x = sin(Time.get_ticks_msec() / 25.0) * 1.2
	else:
		spr.modulate = Color(1, 1, 1)
		if bubble != null:
			bubble.position.x = 0.0
	queue_redraw()

var raison_sad := false
var look := ""
var pend_mult := 0
var pend_mise := 0.0
var pend_combo: Array = []
var turn_active := false
var promo := 0.0
var comped := false
var dialogued := false
var max_puddles := 0
var witness := false
var unpleasant := false

func _draw() -> void:
	if cheater and int(Time.get_ticks_msec() / 400) % 2 == 0:
		draw_circle(Vector2(0, -44), 5.0, Color(0.1, 0.05, 0.1))
		draw_circle(Vector2(0, -44), 3.5, Color(1.0, 0.85, 0.2))
		draw_circle(Vector2(0, -44), 1.5, Color(0.8, 0.1, 0.1))
	if frust > 8.0 and state != S.REFUSED:
		var w := 18
		draw_rect(Rect2(-w / 2 - 1, -34, w + 2, 4), Color(0.09, 0.05, 0.1))
		var col := UI.GREEN.lerp(UI.RED, clampf(frust / 100.0, 0, 1))
		draw_rect(Rect2(-w / 2, -33, w * frust / 100.0, 2), col)

func tick(dm: float) -> void:
	if g.puddles.size() > max_puddles:
		max_puddles = g.puddles.size()
	match state:
		S.ENTER, S.QUEUE, S.LOBBY:
			var w: float = g.t - wait_start
			if w > Data.g("attente.grace_min"):
				bump(Data.g("attente.frust_par_5min") * dm / 5.0 * k)
			if g.puddles.size() > 0:
				bump(0.1 * g.puddles.size() * dm * k)
			if w > Data.g("attente.patience_max_min") * GameManager.diff()["file"]:
				g.depart(self, "file")
				return
			if moving_step(dm) and state == S.ENTER:
				state = S.QUEUE
			_update_bubble()
		S.TO_MACHINE:
			if moving_step(dm):
				state = S.PLAY
				position = Vector2(machine.tile.x * 32 + 16, machine.tile.y * 32 + 48)
				path = []
				facing = 1
				machine.occupant = self
				machine.reserved = null
				machine.set_state("active")
				ticket = false
				attente += maxf(0.0, g.t - wait_start)
				started = true
				turn_t = 0.0
				set_bubble(-1)
		S.PLAY:
			_play(dm)
		S.ATM:
			if g.puddles.size() > 0:
				bump(0.1 * g.puddles.size() * dm * k)
			moving_step(dm)
		S.TABLE:
			if moving_step(dm):
				hand_t += dm
				if table_kind == "derby":
					pass
				elif table_kind == "pok":
					if hand_t >= float(Data.g("poker.main_min")):
						g.pok_spin(self)
				elif table_kind == "roul":
					if hand_t >= float(Data.g("roulette.main_min")):
						g.roul_spin(self)
				elif hand_t >= float(Data.g("blackjack.main_min")):
					g.table_hand(self)
		S.WHEEL:
			if moving_step(dm):
				wheel_t += dm
				if wheel_t >= float(Data.g("roue.duree_min")):
					g.wheel_spin(self)
		S.BAR:
			if g.puddles.size() > 0:
				bump(0.1 * g.puddles.size() * dm * k)
			if moving_step(dm):
				bar_t += dm
				if bar_t >= float(Data.g("bar.duree_min")):
					g.bar_serve(self)
		S.LEAVE:
			set_bubble(1 if incident else (-1))
			if moving_step(dm):
				g.remove_client(self)
		S.REFUSED:
			hold_t -= dm
			if hold_t <= 0.0:
				state = S.LEAVE
				go_to(Game.DOOR)

func _update_bubble() -> void:
	if state == S.QUEUE and g.queue.size() > 0 and g.queue[0] == self and path.is_empty():
		set_bubble(2)
	elif frust >= 85.0:
		set_bubble(4)
	elif frust >= 55.0:
		set_bubble(1)
	else:
		set_bubble(-1)

func _play(dm: float) -> void:
	var m: Dictionary = Data.g("machines")
	var fr: Dictionary = Data.g("frustration")
	var cl: Dictionary = Data.g("clients")
	var mise_min: float = m["mise_min"]
	var tour: float = float(m["tour_minutes"]) * Models.tour_x(machine.model) if machine != null else float(m["tour_minutes"])
	turn_t += dm
	soif = minf(100.0, soif + float(Data.g("bar.soif_par_heure")) / 60.0 * dm)
	if g.puddles.size() > 0:
		bump(0.1 * g.puddles.size() * dm * k)
	if frust >= 100.0:
		g.incident(self)
		return
	if g.blackout_t > 0.0:
		bump(0.3 * dm * k)
		return
	if budget < mise_min:
		if not g.try_atm(self):
			g.depart(self, "ruine")
		return
	if not turn_active and (g.try_bar(self) or g.try_wheel(self) or g.try_table(self) or g.try_roul(self) or g.try_pok(self) or g.try_derby(self)):
		return
	if not turn_active:
		var mise0: float = maxf(mise_min, round(pct * mise_mult * budget / m["mise_pas"]) * m["mise_pas"])
		pend_mise = minf(mise0, budget)
		pend_mult = g.roll(machine.model)
		pend_combo = Models.combo(machine.model, pend_mult, Data.rng)
		machine.begin_turn(pend_combo)
		turn_active = true
	machine.turn_progress(turn_t / tour)
	if turn_t < tour:
		_update_bubble()
		return
	turn_t -= tour
	turn_active = false
	var mise: float = pend_mise
	var mult: int = pend_mult
	budget += mise * mult - mise
	machine.end_turn(pend_combo, mise, mult)
	g.on_turn(self, machine, mise, mult)
	if drinks >= int(Data.g("bar.ivre_verres")) and Data.rng.randf() < float(Data.g("bar.casse_proba")):
		g.msg("Un client ivre a cassé la machine %d !" % (machine.idx + 1), UI.RED)
		g.breakdown(self, machine)
		return
	var pen_rtp: float = maxf(0.0, (m["rtp_ref"] - m["rtp"]) * 100.0) * fr["par_point_rtp"]
	if mult == 0:
		var fact := 1.5 if mise_min > 0.10 * budget0 else 1.0
		bump((Models.frust_perte(machine.model, float(fr["par_perte"])) + pen_rtp) * fact * k)
		UI.sfx("lose", 1.0, -16.0)
	elif mult >= 2:
		frust = maxf(0.0, frust - g.reduction(mult))
	if mult >= cl["gros_gain_mult"]:
		depuis_gros = 0.0
		gros += 1
	else:
		depuis_gros += tour
	max_frust = maxf(max_frust, frust)
	var raison := ""
	if budget >= cl["sortie_gain"] * budget0:
		raison = "gain"
	elif depuis_gros >= cl["sortie_duree_h"] * 60.0:
		raison = "duree"
	elif budget < mise_min:
		raison = "ruine"
	if raison == "ruine" and g.try_atm(self):
		return
	if raison != "":
		g.depart(self, raison)
		return
	if Data.rng.randf() < Models.panne(machine.model) * GameManager.diff()["pannes"] / 10.0 * (1.0 - float(Data.g("maintenance.reduction_panne")) * machine.care):
		g.breakdown(self, machine)
	_update_bubble()
