extends Node
# Avis des clients et note sur 5 étoiles (moyenne glissante).
const WINDOW := 60
var reviews: Array = []

func reset() -> void:
	reviews = []
	for i in 10:
		reviews.append(1)

func add_review(stars: int) -> void:
	reviews.append(stars)
	while reviews.size() > WINDOW:
		reviews.pop_front()

func rating() -> float:
	var s := 0.0
	for r in reviews:
		s += r
	return s / maxf(1.0, reviews.size())
