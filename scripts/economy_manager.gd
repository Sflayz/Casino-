extends Node
# Trésorerie, dette, statistiques de la journée.
var money := 5000.0
var debt := 0.0
var negative_days := 0
var st: Dictionary = {}
var month := {"brut": 0.0, "salaires": 0.0, "jours": 0}     # cumul de la semaine en cours (1 semaine = 1 mois)
var history: Array = []                                      # bénéfice journalier des 14 derniers jours
var loan_today := false
var warned_deficit := false
var gameover_reason := ""
const VALEUR_BASE := 10000.0

func reset(start_money: float) -> void:
	money = start_money
	debt = 0.0
	negative_days = 0
	month = {"brut": 0.0, "salaires": 0.0, "jours": 0}
	history = []
	loan_today = false
	warned_deficit = false
	gameover_reason = ""
	new_day_stats()

func new_day_stats() -> void:
	st = {"arrivees": 0, "servis": 0, "perdus_trop_cher": 0, "perdus_file": 0, "perdus_plein": 0,
		"perdus_vidage": 0, "incidents": 0, "pannes": 0, "tours": 0, "mises": 0.0, "gains": 0.0,
		"derby_net": 0.0, "derby_courses": 0, "plaisir": 0, "frustres": 0, "gagnants": 0, "gros_gains": 0, "atm_retraits": 0, "atm_total": 0.0, "atm_frais": 0.0, "bar_ca": 0.0, "bar_marge": 0.0, "bar_verres": 0, "dechets": 0, "roue_tours": 0, "roue_ca": 0.0, "roue_lots": 0.0, "bj_mains": 0, "bj_net": 0.0, "roul_tours": 0, "roul_net": 0.0, "pok_mains": 0, "pok_net": 0.0, "hotel_rev": 0.0, "hotel_nuits": 0, "hotel_resa": 0, "cheat_vole": 0.0}

func add(v: float) -> void:
	money += v

func daily_charges(n_machines: int) -> float:
	var cf: Dictionary = Data.g("charges")
	return (cf["loyer_mois"] + n_machines * Data.g("machines.electricite_mois")) / cf["jours_par_mois"]

func valeur_casino(machines_owned: int, pause: bool) -> float:
	# 10 000 € de fonds de commerce + extensions (M2+) + matériel
	return VALEUR_BASE + machines_owned * float(Data.g("machines.prix")) + (1200.0 if pause else 0.0)
