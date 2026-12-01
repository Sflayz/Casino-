extends Node
# État global : difficulté, réglages, démarrage d'une nouvelle partie.
var difficulty := "standard"
var chapter := 1
var resume := false
var skip_onboarding := false
var atm_fee := 0.02       # frais de retrait du distributeur (réglage du joueur)
var atm_level := 0        # niveau du plafond de retrait (0 = 100 €, 1 = 250 €, 2 = 500 €)
const TIER_NAMES := ["Taudis", "Petit Club", "Établissement", "Complexe", "Empire"]
var mise_min_set := 5.0   # réglage joueur : mise minimale des machines
var rtp_adj := 0.0        # réglage joueur : RTP -3 % .. +3 %
var renovated := false   # « Remise en état » achetée (nettoyage + façade)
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
	renovated = false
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
