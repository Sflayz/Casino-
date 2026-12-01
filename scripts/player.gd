class_name Player extends Node2D
var g
var facing := 0       # 0 bas 1 haut 2 gauche 3 droite
var anim := 0.0
var moving := false
var working := false
var work_kind := ""
var spr: Sprite2D
const SPEED := 120.0

func setup(game, pos: Vector2) -> void:
	g = game
	position = pos
	spr = Sprite2D.new()
	spr.texture = UI.tex("char_avatar")
	spr.hframes = 23
	spr.centered = false
	spr.offset = Vector2(-16, -28)
	add_child(spr)

func _process(delta: float) -> void:
	var v := Vector2.ZERO
	if g.can_move():
		v = Input.get_vector("move_left", "move_right", "move_up", "move_down")
	moving = v.length() > 0.1
	if moving:
		_move(v * SPEED * delta)
		if absf(v.x) > absf(v.y):
			facing = 3 if v.x > 0 else 2
		else:
			facing = 0 if v.y > 0 else 1
		anim += delta * 7.0
	else:
		anim = 0.0
	var f := facing * 4 + (int(anim) % 4 if moving else 0)
	if working:
		f = (21 if work_kind == "mop" else 16) + int(Time.get_ticks_msec() / 220.0) % 2
	spr.frame = f

func _move(d: Vector2) -> void:
	var p := position
	if _free(Vector2(p.x + d.x, p.y)):
		p.x += d.x
	if _free(Vector2(p.x, p.y + d.y)):
		p.y += d.y
	position = p

func _free(p: Vector2) -> bool:
	for o in [Vector2(-6, -3), Vector2(6, -3), Vector2(-6, 7), Vector2(6, 7)]:
		if g.player_blocked(p + o):
			return false
	return true
