class_name Onboarding extends RefCounted
# Checklist du Chapitre 1 (GDD §11) : flaques, machine en panne, caisse, 1re journée + amélioration.
var active := false
var flaques := 0
var repare := false
var caisse := false
var jour_fini := false
var amelioration := false
var done_t := -1.0
const STEPS := [
	"Éponger les 3 flaques",
	"Réparer la machine en panne",
	"Tenir la caisse à l'ouverture",
	"Finir le jour et améliorer",
]

func done(i: int) -> bool:
	match i:
		0: return flaques >= 3
		1: return repare
		2: return caisse
		3: return jour_fini and amelioration
	return false

func label(i: int) -> String:
	if i == 0:
		return "Éponger les flaques (%d/3)" % mini(flaques, 3)
	return STEPS[i]

func all_done() -> bool:
	for i in 4:
		if not done(i):
			return false
	return true
