extends Node
# Trésorerie, dette, statistiques de la journée.
var money := 5000.0
var debt := 0.0
var negative_days := 0
var st: Dictionary = {}

func reset(start_money: float) -> void:
	money = start_money
	debt = 0.0
	negative_days = 0
	new_day_stats()

func new_day_stats() -> void:
	st = {"arrivees": 0, "servis": 0, "perdus_trop_cher": 0, "perdus_file": 0, "perdus_plein": 0,
		"perdus_vidage": 0, "incidents": 0, "pannes": 0, "tours": 0, "mises": 0.0, "gains": 0.0,
		"plaisir": 0, "frustres": 0, "gagnants": 0, "gros_gains": 0}

func add(v: float) -> void:
	money += v

func daily_charges(n_machines: int) -> float:
	var cf: Dictionary = Data.g("charges")
	return (cf["loyer_mois"] + n_machines * Data.g("machines.electricite_mois")) / cf["jours_par_mois"]
