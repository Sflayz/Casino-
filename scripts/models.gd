class_name Models
# Modèles de machines : symboles et combinaisons par multiplicateur.
# Rouillée 777 : 0 cerise, 1 citron, 2 prune, 3 cloche, 4 BAR, 5 sept.
const DATA := {
	"rouillee": {"nom": "Rouillée 777", "sheet": "symbols_rouillee", "body": "machine_777", "n": 6, "win": {25: 5, 10: 4, 5: 3, 3: 2, 2: 1}, "pair": 0},
	"clover": {"sheet": "symbols_clover", "body": "machine_clover", "n": 6, "win": {25: 5, 10: 4, 5: 3, 3: 2, 2: 1}, "pair": 0},
	"bandit": {"sheet": "symbols_bandit", "body": "machine_bandit", "n": 6, "win": {25: 5, 10: 4, 5: 3, 3: 2, 2: 1}, "pair": 0},
	"neon": {"sheet": "symbols_neon", "body": "machine_neon", "n": 6, "win": {50: 5, 25: 5, 10: 4, 5: 3, 3: 2, 2: 1}, "pair": 0},
	"pharaon": {"sheet": "symbols_pharaon", "body": "machine_pharaon", "n": 6, "win": {50: 5, 25: 5, 10: 4, 5: 3, 3: 2, 2: 1}, "pair": 0},
	"saloon": {"sheet": "symbols_saloon", "body": "machine_saloon", "n": 6, "win": {50: 5, 25: 5, 10: 4, 5: 3, 3: 2, 2: 1}, "pair": 0},
	"ocean": {"sheet": "symbols_ocean", "body": "machine_ocean", "n": 6, "win": {50: 5, 25: 5, 10: 4, 5: 3, 3: 2, 2: 1}, "pair": 0},
	"cyber": {"sheet": "symbols_cyber", "body": "machine_cyber", "n": 6, "win": {50: 5, 25: 5, 10: 4, 5: 3, 3: 2, 2: 1}, "pair": 0},
	"dragon": {"sheet": "symbols_dragon", "body": "machine_dragon", "n": 6, "win": {50: 5, 25: 5, 10: 4, 5: 3, 3: 2, 2: 1}, "pair": 0},
	"royal": {"sheet": "symbols_royal", "body": "machine_royal", "n": 6, "win": {50: 5, 25: 5, 10: 4, 5: 3, 3: 2, 2: 1}, "pair": 0},
	"jukebox": {"sheet": "symbols_jukebox", "body": "machine_jukebox", "n": 6, "win": {50: 5, 25: 5, 10: 4, 5: 3, 3: 2, 2: 1}, "pair": 0},
}
const ORDER := ["rouillee", "clover", "bandit", "neon", "pharaon", "saloon", "ocean", "cyber", "dragon", "royal", "jukebox"]

static func info(id: String) -> Dictionary:
	return Data.g("machines.modeles")[id]

static func nom(id: String) -> String:
	return String(info(id)["nom"])

static func price(id: String) -> float:
	return float(info(id)["prix"])

static func elec(id: String) -> float:
	return float(info(id).get("elec", Data.g("machines.electricite_mois")))

static func panne(id: String) -> float:
	return float(info(id)["panne"])

static func tour_x(id: String) -> float:
	return float(info(id)["tour_x"])

static func frust_perte(id: String, dflt: float) -> float:
	return float(info(id).get("frust_perte", dflt))

# modèles achetables au palier donné
static func available(tier: int) -> Array:
	var out: Array = []
	for id in ORDER:
		if int(info(id)["tier"]) <= tier:
			out.append(id)
	return out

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
