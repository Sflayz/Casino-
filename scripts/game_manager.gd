extends Node
# État global : difficulté, réglages, démarrage d'une nouvelle partie.
var difficulty := "standard"
var chapter := 1
var resume := false
var story_seen: Array = []     # cartes narratives déjà vues (Prologue, chapitres, courriers)
var skip_onboarding := false
var atm_fee := 0.02       # frais de retrait du distributeur (réglage du joueur)
var atm_level := 0        # niveau du plafond de retrait (0 = 100 €, 1 = 250 €, 2 = 500 €)
const TIER_NAMES := ["Taudis", "Petit Club", "Établissement", "Complexe", "Empire"]
var mise_min_set := 5.0   # réglage joueur : mise minimale des machines
var rtp_adj := 0.0        # réglage joueur : RTP -3 % .. +3 %
var renovated := false   # « Remise en état » achetée (nettoyage + façade)
var roue_cfg: Array = ["perdu", "perdu", "perdu", "perdu", "perdu", "perdu", "rejouer", "x2", "x2", "x2", "x2", "x2"]
var sol := 0           # revêtement de sol (0 béton … 3 marbre)
var mur := 0           # revêtement de mur (0 brique … 3 néon)
var hotel_rooms := 0     # chambres de l'Hôtel (0 = pas d'hôtel)
var extension := 0     # 0 = salle 16×12, 1 = Extension 1 (24×12)
var tier := 0          # palier de progression (0 = Taudis) : débloqué par les étapes, pas par la note
var settings := {"vol_master": 0.8, "vol_music": 0.7, "vol_sfx": 0.9, "slow_on_minigame": true, "rappels": true}
const DIFFS := {
	"detendu": {"capital": 8000.0, "file": 1.5, "pannes": 0.75, "frust": 0.75, "couts": 1.0},
	"standard": {"capital": 5000.0, "file": 1.0, "pannes": 1.0, "frust": 1.0, "couts": 1.0},
	"magnat": {"capital": 3000.0, "file": 1.0, "pannes": 1.0, "frust": 1.0, "couts": 1.2},
}

func diff() -> Dictionary:
	return DIFFS[difficulty]

func new_game(d: String = "standard") -> void:
	difficulty = d
	atm_fee = float(Data.g("atm.frais_defaut"))
	atm_level = 0
	tier = 0
	story_seen = []
	extension = 0
	hotel_rooms = 0
	sol = 0
	mur = 0
	renovated = false
	roue_cfg = ["perdu", "perdu", "perdu", "perdu", "perdu", "perdu", "rejouer", "x2", "x2", "x2", "x2", "x2"]
	mise_min_set = float(Data.g("machines.mise_min_defaut"))
	rtp_adj = 0.0
	apply_machine_settings()
	TimeManager.reset()
	EconomyManager.reset(diff()["capital"])
	PrestigeManager.reset()
	StaffManager.reset()

# Pousse les réglages (mise min, RTP) dans les paramètres de jeu actifs.
func apply_machine_settings() -> void:
	Data.P["machines"]["mise_min"] = mise_min_set
	Data.P["machines"]["rtp"] = float(Data.P["machines"]["rtp_ref"]) + rtp_adj

func mise_options() -> Array:
	return Data.g("machines.mise_options_par_palier")[clampi(tier, 0, 4)]


# ------------------------------------------------------------------ Roue (J6)
const ROUE_NOMS := {"perdu": "Perdu", "rejouer": "Rejouer", "x2": "x2", "x5": "x5", "mega": "Mega Jackpot", "boisson": "Boisson offerte", "nuit": "Nuit d'hôtel", "bon": "Bon Boutique"}

func roue_ticket(cfg: Array = roue_cfg) -> float:
	var t: Dictionary = Data.g("roue.ticket")
	if cfg.has("mega"):
		return float(t["mega"])
	if cfg.has("nuit") or cfg.has("bon"):
		return float(t["hotel_boutique"])
	return float(t["defaut"])

# Coût d'un segment pour le casino (en €), au ticket T.
func roue_lot_eur(lot: String, cfg: Array = roue_cfg) -> float:
	var T := roue_ticket(cfg)
	var v: float = float(Data.g("roue.lots")[lot])
	return v * T if (Data.g("roue.lots_en_ticket") as Array).has(lot) else v

# Indice de Générosité = RTP réel de la roue (lots au coût réel).
func roue_rtp(cfg: Array = roue_cfg) -> float:
	var s := 0.0
	for l in cfg:
		s += roue_lot_eur(l, cfg)
	return s / (12.0 * roue_ticket(cfg))

func roue_error(cfg: Array = roue_cfg) -> String:
	var q: Dictionary = Data.g("roue")
	var win := 0
	var lose := 0
	var mega := 0
	for l in cfg:
		if l == "perdu":
			lose += 1
		elif l != "rejouer":
			win += 1
		if l == "mega":
			mega += 1
	if win < int(q["min_gagnants"]):
		return "Il faut au moins %d segments gagnants." % int(q["min_gagnants"])
	if lose > int(q["max_perdu"]):
		return "Maximum %d segments Perdu." % int(q["max_perdu"])
	if mega > int(q["max_mega"]):
		return "Un seul Mega Jackpot."
	if roue_rtp(cfg) < float(q["seuil_arnaque"]):
		return "Indice < 75 % : les clients boudent une roue truquée."
	return ""

func roue_aff(cfg: Array = roue_cfg) -> float:
	var q: Dictionary = Data.g("roue")
	var r := roue_rtp(cfg)
	if r < float(q["seuil_generosite"]):
		return 1.0
	if r > float(q["seuil_promo"]):
		return float(q["affluence"]["promo"])
	var k := (r - float(q["seuil_generosite"])) / (float(q["seuil_promo"]) - float(q["seuil_generosite"]))
	return lerpf(float(q["affluence"]["generosite_min"]), float(q["affluence"]["generosite_max"]), k)
