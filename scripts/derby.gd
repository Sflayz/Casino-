class_name Derby extends Node2D
# Derby Mécanique Rétro (GDD §4E) : 5 chevaux, 1 course toutes les 4 min de jeu, 100 % automatisé (panne -> technicien).
# Interface de réparation identique à Atm/Machine (state, tech, tile, broke_t, owned, reserved).
const HORSES := [Color("e63c3c"), Color("f09632"), Color("f0dc50"), Color("50c85a"), Color("5a96f0")]
var g
var tile := Vector2i.ZERO
var state := "idle"          # idle | racing | broken
var owned := true
var tech = null
var reserved = null
var broke_t := 0.0
var idx := -1
var race_t := 0.0
var winner := -1
var prog := [0.0, 0.0, 0.0, 0.0, 0.0]
var spr: Sprite2D
var last_win := ""

func setup(game, t: Vector2i) -> void:
	g = game
	tile = t
	position = Vector2(t.x * 32 + 64, t.y * 32 + 48)
	spr = Sprite2D.new()
	spr.texture = UI.tex("derby")
	spr.position = Vector2.ZERO
	add_child(spr)
	z_index = -9

func label() -> String:
	return "le Derby"

func front() -> Vector2i:
	return Vector2i(tile.x + 1, tile.y + 3)

func set_state(s: String) -> void:
	state = s

# Probabilités réelles q_i ∝ 1/cote de référence ; la cote affichée = (1 − commission) / q_i : RTP = 1 − commission.
static func q() -> Array:
	var ref: Array = Data.g("derby.cotes")
	var s := 0.0
	for o in ref:
		s += 1.0 / float(o)
	var out: Array = []
	for o in ref:
		out.append((1.0 / float(o)) / s)
	return out

static func odds(comm: float) -> Array:
	var out: Array = []
	for qi in q():
		out.append((1.0 - comm) / float(qi))
	return out

func _draw() -> void:
	if state != "racing" and winner < 0:
		return
	# chevaux sur la piste (x de -54 à +42, 5 couloirs de 10 px)
	for k in 5:
		var x: float = -54.0 + 96.0 * float(prog[k])
		var y: float = -28.0 + 10.0 * k + 5.0
		draw_rect(Rect2(x - 3, y - 2, 6, 4), HORSES[k])
		draw_rect(Rect2(x + 2, y - 3, 2, 2), Color(0.1, 0.05, 0.1))

func _process(_delta: float) -> void:
	queue_redraw()

func tick(dm: float) -> void:
	if state == "broken":
		return
	race_t += dm
	var dur: float = float(Data.g("derby.course_min"))
	var anim_t: float = dur - 2.0
	if race_t >= anim_t and winner < 0:
		# départ de la course : le vainqueur est tiré maintenant, l'animation lui fait franchir la ligne en premier
		var r := Data.rng.randf()
		var acc := 0.0
		var qs := q()
		winner = 4
		for i in 5:
			acc += float(qs[i])
			if r < acc:
				winner = i
				break
		state = "racing"
	if winner >= 0 and race_t < dur:
		var f: float = clampf((race_t - anim_t) / 2.0, 0.0, 1.0)
		for k in 5:
			prog[k] = f * (1.0 if k == winner else 0.82 + 0.1 * sin(float(k) * 2.1 + race_t))
	if race_t >= dur:
		race_t = 0.0
		var w := winner
		winner = -1
		prog = [0.0, 0.0, 0.0, 0.0, 0.0]
		if state != "broken":
			state = "idle"
		g.derby_resolve(self, w)

func break_down() -> void:
	set_state("broken")
	broke_t = g.t
	winner = -1
	prog = [0.0, 0.0, 0.0, 0.0, 0.0]
	UI.sfx("break", 1.0, -6.0, position)
	g.msg("Le Derby est en panne !", UI.RED)
	g.fx("sparks", position + Vector2(0, -26), 10)
