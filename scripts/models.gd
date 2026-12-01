class_name Models
# Modèles de machines : symboles et combinaisons par multiplicateur.
# Rouillée 777 : 0 cerise, 1 citron, 2 prune, 3 cloche, 4 BAR, 5 sept.
const DATA := {
	"rouillee": {"nom": "Rouillée 777", "sheet": "symbols_rouillee", "n": 6, "win": {25: 5, 10: 4, 5: 3, 3: 2, 2: 1}, "pair": 0},
}

static func combo(model: String, mult: int, rng: RandomNumberGenerator) -> Array:
	var m: Dictionary = DATA[model]
	var n: int = m["n"]
	if m["win"].has(mult):
		var s: int = m["win"][mult]
		return [s, s, s]
	if mult == 1:
		var a: int = m["pair"]
		var other := rng.randi_range(1, n - 1)
		var out := [a, a, other]
		var pos := rng.randi_range(0, 2)
		out.remove_at(2)
		out.insert(pos, other)
		return out
	# perte : jamais de triple, jamais exactement deux symboles « pair »
	for i in 50:
		var c := [rng.randi_range(0, n - 1), rng.randi_range(0, n - 1), rng.randi_range(0, n - 1)]
		if c[0] == c[1] and c[1] == c[2]:
			continue
		var pairs := 0
		for v in c:
			if v == m["pair"]:
				pairs += 1
		if pairs == 2:
			continue
		return c
	return [0, 1, 2]
