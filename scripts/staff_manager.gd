extends Node
# Personnel : équipe, candidats du jour, salaires, niveaux, traits (GDD §8).
const ROLES := {
	"entretien": {"nom": "Agent d'entretien", "sal": 65, "look": "entretien"},
	"caissier": {"nom": "Caissier", "sal": 80, "look": "caissier"},
	"technicien": {"nom": "Technicien", "sal": 100, "look": "technicien"},
	"barman": {"nom": "Barman", "sal": 90, "look": "barman"},
	"croupier": {"nom": "Croupier", "sal": 110, "look": "croupier"},
	"vigile": {"nom": "Vigile", "sal": 95, "look": "vigile"},
}
const NIV_SAL := [1.0, 1.2, 1.5]
const NIV_VIT := [1.0, 1.2, 1.4]
const TRAITS := {
	"rapide": {"nom": "Rapide", "desc": "+15 % de vitesse", "vit": 1.15},
	"souriant": {"nom": "Souriant", "desc": "-10 % de frustration clients", "frust": 0.9},
	"oeil": {"nom": "Oeil de lynx", "desc": "+20 % de détection des tricheurs"},
	"lent": {"nom": "Lent", "desc": "-15 % de vitesse", "vit": 0.85},
	"fatigable": {"nom": "Fatigable", "desc": "s'épuise 40 % plus vite", "fatigue": 1.4},
}
const NOMS := ["Léa", "Hugo", "Inès", "Karim", "Manon", "Théo", "Sofia", "Yanis", "Chloé", "Lucas", "Nadia", "Maxime", "Zoé", "Antoine", "Camille", "Samir", "Jade", "Paul", "Louise", "Mehdi"]
var roster: Array = []
var pool: Array = []
var next_id := 1

func reset() -> void:
	roster = []
	pool = []
	next_id = 1

func salary(e: Dictionary) -> int:
	return int(round(ROLES[e["role"]]["sal"] * NIV_SAL[e["niveau"] - 1] / 5.0)) * 5

func hire_cost(e: Dictionary) -> int:
	return int(round(1.5 * salary(e)))

func train_cost(e: Dictionary) -> int:
	return 150 if e["niveau"] == 1 else 400

func vitesse(e: Dictionary) -> float:
	var v: float = NIV_VIT[e["niveau"] - 1]
	v *= TRAITS[e["trait"]].get("vit", 1.0)
	if e.get("energie", 100.0) <= 0.0:
		v *= 0.5
	return v

func exhausted(e: Dictionary) -> bool:
	return e.get("energie", 100.0) <= 0.0

func gen_pool() -> void:
	pool = []
	var roles := ROLES.keys()
	if GameManager.tier < 1:
		roles.erase("barman")
		roles.erase("croupier")
		roles.erase("vigile")
	var n := Data.rng.randi_range(3, 5)
	var have_roles := {}
	for i in n:
		var role: String = roles[Data.rng.randi() % roles.size()]
		if i < 3:
			role = roles[i]       # au moins un de chaque rôle disponible
		var r := Data.rng.randf()
		var lvl := 1 if r < 0.6 else (2 if r < 0.9 else 3)
		var tr: String = TRAITS.keys()[Data.rng.randi() % TRAITS.size()]
		pool.append({"id": next_id, "nom": NOMS[Data.rng.randi() % NOMS.size()], "role": role, "niveau": lvl, "trait": tr, "shift": "jour", "energie": 100.0, "absent": 0})
		next_id += 1

func hire(e: Dictionary) -> void:
	pool.erase(e)
	roster.append(e)

func daily_salaries() -> float:
	var s := 0.0
	for e in roster:
		s += salary(e)
	return s

func count_role(role: String) -> int:
	var n := 0
	for e in roster:
		if e["role"] == role:
			n += 1
	return n
