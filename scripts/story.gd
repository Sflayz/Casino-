class_name Story extends Control
# Cartes narratives plein écran (Prologue, chapitres, courriers de Victor Vance) : texte qui s'écrit, pluie, un choix possible.
# Une page = {"titre", "texte" (ou "texte_choix": [t0, t1]), "fond": Color, "pluie": bool, "choix": [a, b], "signature"}.
signal finished
var pages: Array = []
var i := 0
var choice := 0
var t := 0.0
var typed := 0.0
var title_l: Label
var text_l: Label
var sig_l: Label
var hint_l: Label
var choice_btns: Array = []
var fade := 1.0
var closing := false

func setup(p: Array) -> void:
	pages = p

func _ready() -> void:
	size = Vector2(960, 540)
	mouse_filter = Control.MOUSE_FILTER_STOP
	title_l = UI.label("", 3, UI.GOLD)
	title_l.position = Vector2(120, 110)
	add_child(title_l)
	text_l = UI.label("", 2, UI.CREAM)
	text_l.position = Vector2(120, 190)
	text_l.custom_minimum_size = Vector2(720, 0)
	text_l.size = Vector2(720, 200)
	text_l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	add_child(text_l)
	sig_l = UI.label("", 2, UI.GOLD_L)
	sig_l.position = Vector2(120, 380)
	add_child(sig_l)
	hint_l = UI.label("E / Espace / clic : continuer", 1, UI.DIM)
	hint_l.position = Vector2(120, 490)
	add_child(hint_l)
	_show_page()

func _show_page() -> void:
	for b in choice_btns:
		b.queue_free()
	choice_btns.clear()
	if i >= pages.size():
		_end()
		return
	var p: Dictionary = pages[i]
	title_l.text = String(p.get("titre", ""))
	var tx: String = String(p.get("texte", ""))
	if p.has("texte_choix"):
		tx = String(p["texte_choix"][choice])
	text_l.text = tx
	sig_l.text = String(p.get("signature", ""))
	typed = 0.0
	text_l.visible_characters = 0
	hint_l.visible = not p.has("choix")
	if p.has("choix"):
		var y := 400.0
		for k in (p["choix"] as Array).size():
			var kk: int = k
			var b := UI.small_button(String(p["choix"][k]), "gold", Vector2(340, 30))
			b.position = Vector2(120 + k * 360, y)
			b.pressed.connect(func():
				choice = kk
				UI.sfx("click")
				i += 1
				_show_page())
			add_child(b)
			choice_btns.append(b)
	queue_redraw()

func _process(delta: float) -> void:
	t += delta
	if fade > 0.0:
		fade = maxf(0.0, fade - delta * 1.5)
	if i < pages.size():
		var n: int = text_l.text.length()
		typed += delta * 45.0
		text_l.visible_characters = int(typed)
		if int(typed) < n and int(typed) % 3 == 0 and Engine.get_frames_drawn() % 3 == 0:
			UI.sfx("click", 1.8, -22.0)
	queue_redraw()

func _draw() -> void:
	var p: Dictionary = pages[mini(i, pages.size() - 1)] if not pages.is_empty() else {}
	var bg: Color = p.get("fond", Color("120a12"))
	draw_rect(Rect2(0, 0, 960, 540), bg)
	if p.get("pluie", false):
		for k in 90:
			var x: float = fmod(float(k) * 97.3 + t * 40.0 * (0.6 + float(k % 5) * 0.1), 960.0)
			var y: float = fmod(float(k) * 53.7 + t * 520.0 * (0.7 + float(k % 4) * 0.1), 560.0) - 10.0
			draw_line(Vector2(x, y), Vector2(x - 4.0, y + 14.0), Color(0.6, 0.75, 1.0, 0.35), 1.0)
	draw_rect(Rect2(60, 70, 840, 2), Color(0.85, 0.65, 0.2, 0.6))
	draw_rect(Rect2(60, 468, 840, 2), Color(0.85, 0.65, 0.2, 0.6))
	if fade > 0.0:
		draw_rect(Rect2(0, 0, 960, 540), Color(0, 0, 0, fade))
	if closing:
		draw_rect(Rect2(0, 0, 960, 540), Color(0, 0, 0, 1.0 - fade))

func _advance() -> void:
	if i >= pages.size() or pages[i].has("choix"):
		return
	if int(typed) < text_l.text.length():
		typed = float(text_l.text.length())
		return
	i += 1
	UI.sfx("click", 1.2, -10.0)
	_show_page()

func _end() -> void:
	if closing:
		return
	closing = true
	finished.emit()

func _gui_input(e: InputEvent) -> void:
	if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
		_advance()
		accept_event()

func _input(e: InputEvent) -> void:
	if e is InputEventKey and e.pressed and not e.echo and (e.keycode in [KEY_E, KEY_SPACE, KEY_ENTER, KEY_KP_ENTER]):
		_advance()
		get_viewport().set_input_as_handled()
	elif e is InputEventKey and e.pressed and e.keycode == KEY_ESCAPE and not pages.is_empty() and not pages[mini(i, pages.size() - 1)].has("choix"):
		i = pages.size()
		_end()
		get_viewport().set_input_as_handled()

# ------------------------------------------------------------------ contenu narratif
static func prologue() -> Array:
	return [
		{"titre": "PROLOGUE", "texte": "Il y a dix ans.\nLe Vance Palace : tapis rouge, lustres de cristal, croupiers en smoking. Le casino le plus cher de la ville.", "fond": Color("2a1018")},
		{"titre": "Ta dernière mise", "texte": "Il te reste 500 €. Tout ce que tu possèdes.\nTu t'approches de la table VIP. Un seul coup pour te refaire.\n\nOn te regarde. Tu choisis ton jeu :", "fond": Color("2a1018"), "choix": ["Roulette : tout sur le rouge", "Blackjack : tu restes sur 20"]},
		{"titre": "Le retournement", "texte_choix": ["La bille tourne, ralentit... et tombe sur le noir. Le croupier ramasse tes jetons sans un regard.", "Le croupier retourne sa carte : un as. Vingt-et-un pour la banque. Il ramasse tes jetons sans un regard."], "fond": Color("2a1018")},
		{"titre": "Victor Vance", "texte": "Un homme en costume blanc s'avance. Il te toise.\n« Les perdants n'ont pas leur place ici. Sortez-le. »", "signature": "— Victor Vance", "fond": Color("1a0a10")},
		{"titre": "Dehors", "texte": "Deux vigiles t'escortent jusqu'à la porte. La pluie tombe à verse devant l'enseigne dorée du palace.\nTu te promets une chose : un jour, ce nom ne sera plus celui qu'on retient.", "fond": Color("0a0f1a"), "pluie": true},
		{"titre": "Dix ans plus tard", "texte": "Un vieux casino abandonné, en bord de route. Moquette arrachée, fuites au plafond, enseigne cassée : C_S_NO.\n3 vieilles machines rouillées qui crachent des étincelles.\n\nIl te reste 5 000 € en caisse. À toi de jouer.", "fond": Color("0a0a10"), "pluie": true},
		{"titre": "CHAPITRE 1 : LE TAUDIS", "texte": "Éponge les flaques, répare la machine en panne, tiens la caisse. Tu fais tout toi-même. Pour l'instant.", "fond": Color("120a12")},
	]

static func chapter(n: int) -> Array:
	if n == 2:
		return [
			{"titre": "CHAPITRE 2 : LA RENAISSANCE", "texte": "Les travaux sont payés, les premiers habitués reviennent. Il est temps de recruter, d'ouvrir les tables, le bar, la roue et les premières chambres.\n\nLe quartier commence à parler de ton casino.", "fond": Color("1a1008")},
			{"titre": "Courrier", "texte": "« J'ai entendu parler d'un petit casino qui ose ouvrir ses portes près de la route. Charmant. Faites-vous plaisir tant que ça dure. »", "signature": "— Victor Vance", "fond": Color("14080c")},
		]
	if n == 3:
		return [
			{"titre": "CHAPITRE 3 : LA GUERRE DES CASINOS", "texte": "Tes machines tournent, tes tables sont pleines, et certains de ses clients VIP franchissent désormais TA porte.\n\nVictor Vance ne restera pas les bras croisés : inspecteurs, tricheurs, saboteurs... Prépare-toi.\n\nObjectif : 5 étoiles pendant 7 jours de suite, et détrôner le Vance Palace.", "fond": Color("1c0808")},
			{"titre": "Courrier", "texte": "« Vous avez retenu mon attention. Ça n'arrive pas souvent. Profitez de vos étoiles : je sais ce qui les fait tomber. »", "signature": "— Victor Vance", "fond": Color("14080c")},
		]
	return []

static func letter(id: String) -> Array:
	match id:
		"vance_prestige300":
			return [{"titre": "Courrier", "texte": "« Trois cents points de prestige ? Deux de mes joueurs réguliers ont changé de table. Je n'aime pas qu'on touche à mes habitudes. »", "signature": "— Victor Vance", "fond": Color("14080c")}]
		"vance_prestige650":
			return [{"titre": "Courrier", "texte": "« Six cent cinquante points. Mes milliardaires vous appellent « l'établissement chaleureux ». Ils plaisantent. Moi pas. »", "signature": "— Victor Vance", "fond": Color("14080c")}]
		"vance_5stars":
			return [{"titre": "Courrier", "texte": "« Cinq étoiles. Vous y êtes presque. Gardez-les une semaine entière et je vous céderai la ville. Les tricheurs que j'ai payés ne vous laisseront pas le temps. »", "signature": "— Victor Vance", "fond": Color("14080c")}]
		"derby_open":
			return [{"titre": "Une nouvelle attraction", "texte": "Chevaux de bois, cotes affichées, clochette de départ : les habitués adorent miser sur la prochaine course. Garde un œil sur la commission : trop haute, les perdants rouspètent.", "fond": Color("1a1008")}]
	return []
