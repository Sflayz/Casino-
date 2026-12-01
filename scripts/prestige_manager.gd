extends Node
# Avis des clients (4 critères pondérés 30/30/25/15) et note sur 5 étoiles : moyenne glissante des 50 derniers avis.
const WINDOW := 50
const W := [0.30, 0.30, 0.25, 0.15]     # Propreté, Plaisir, Personnel, Sécurité & Prestige
const NOMS := ["Propreté", "Plaisir", "Personnel", "Sécurité"]
var reviews: Array = []     # chaque avis : [propreté, plaisir, personnel, sécurité]
var points := 0.0           # Score de Prestige (0-800 pour la note) ; alimenté par architecture/déco/thème/infra (M2+)

func reset() -> void:
	reviews = []
	points = 0.0
	for i in 10:
		reviews.append([0.5, 0.5, 0.5, 0.5])     # « Taudis délabré »

func securite_base() -> float:
	return 1.0 + 4.0 * clampf(points / 800.0, 0.0, 1.0)

func add_review(prop: float, plaisir: float, perso: float, secu: float) -> void:
	reviews.append([clampf(prop, 1.0, 5.0), clampf(plaisir, 1.0, 5.0), clampf(perso, 1.0, 5.0), clampf(secu, 1.0, 5.0)])
	while reviews.size() > WINDOW:
		reviews.pop_front()

func score(r: Array) -> float:
	var s := 0.0
	for i in 4:
		s += W[i] * r[i]
	return s

func rating() -> float:
	if reviews.is_empty():
		return 0.5
	var s := 0.0
	for r in reviews:
		s += score(r)
	return s / reviews.size()

func criteria() -> Array:
	var out := [0.0, 0.0, 0.0, 0.0]
	for r in reviews:
		for i in 4:
			out[i] += r[i]
	for i in 4:
		out[i] /= maxf(1.0, reviews.size())
	return out

# Plaisir seul (indicateur de simu : comparaison avec sim.py)
func plaisir_avg() -> float:
	var s := 0.0
	for r in reviews:
		s += r[1]
	return s / maxf(1.0, reviews.size())
