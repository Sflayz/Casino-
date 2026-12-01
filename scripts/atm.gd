class_name Atm extends Node2D
# Distributeur de billets : le client retire de l'argent en ticket de jeu (alternative à la Caisse). Même interface que Machine
# pour la réparation (state, tech, tile, broke_t, owned) : le technicien et le joueur le réparent comme une machine.
var g
var tile := Vector2i.ZERO
var state := "idle"          # idle | busy | broken
var owned := true
var tech = null
var broke_t := 0.0
var idx := -1
var line: Array = []         # clients assignés : le premier utilise le distributeur
var timer := 0.0
var anim := 0.0
var spr: Sprite2D
var light: PointLight2D
var retraits := 0
var total := 0.0

func setup(game, t: Vector2i) -> void:
	g = game
	tile = t
	position = Vector2(t.x * 32 + 16, t.y * 32 + 29)
	spr = Sprite2D.new()
	spr.texture = UI.tex("atm")
	spr.hframes = 6
	spr.centered = false
	spr.offset = Vector2(-16, -37)
	add_child(spr)
	light = PointLight2D.new()
	light.texture = UI.tex("light")
	light.color = Color("70e0ff")
	light.energy = 0.35
	light.texture_scale = 0.7
	light.position = Vector2(0, -20)
	add_child(light)

func label() -> String:
	return "le distributeur"

func front() -> Vector2i:
	return Vector2i(tile.x, tile.y + 1)

func set_state(s: String) -> void:
	state = s
	light.color = Color("ff5050") if s == "broken" else Color("70e0ff")

func free_slots() -> int:
	return int(Data.g("atm.file_max")) - line.size()

func _process(delta: float) -> void:
	anim += delta
	var base := 0
	if state == "busy":
		base = 2
	elif state == "broken":
		base = 4
	spr.frame = base + int(anim * 2.5) % 2

# appelé par Game.step : fait avancer le retrait du premier client arrivé
func tick(dm: float) -> void:
	if state == "broken":
		return
	if line.is_empty():
		if state == "busy":
			set_state("idle")
		return
	var c: Client = line[0]
	if not is_instance_valid(c) or c.state != Client.S.ATM:
		line.pop_front()
		timer = 0.0
		return
	if not c.path.is_empty():
		return
	if state != "busy":
		set_state("busy")
		UI.sfx("click", 1.4, -12.0, position)
	timer += dm
	if timer >= float(Data.g("atm.duree_min")):
		timer = 0.0
		line.pop_front()
		g.atm_withdraw(self, c)
		if line.is_empty() and state == "busy":
			set_state("idle")

func break_down() -> void:
	set_state("broken")
	broke_t = g.t
	UI.sfx("break", 1.0, -6.0, position)
	g.msg("Le distributeur est en panne !", UI.RED)
	g.fx("sparks", position + Vector2(0, -26), 10)
	for c in line.duplicate():
		if is_instance_valid(c):
			c.bump(float(Data.g("atm.frust_hors_service")))
			g.depart(c, "ruine")
	line.clear()
	timer = 0.0
