extends Node
# Horloge du jeu : 1 s réelle = 1 min de jeu à x1. Jour 09:30 -> 03:30, vidage forcé 04:15.
const JOURS := ["Lun", "Mar", "Mer", "Jeu", "Ven", "Sam", "Dim"]
const JOURS_LONG := ["Lundi", "Mardi", "Mercredi", "Jeudi", "Vendredi", "Samedi", "Dimanche"]
const MOIS := ["Janvier", "Février", "Mars", "Avril", "Mai", "Juin", "Juillet", "Août", "Septembre", "Octobre", "Novembre", "Décembre"]
var t := 0.0              # minutes depuis 09:30
var day := 0              # jours écoulés depuis le début (0 = premier lundi)
var speed := 1            # 0 pause, 1, 2, 4
var phase := "play"       # play | closing | bilan | faillite

func reset() -> void:
	t = 0.0
	day = 0
	speed = 1
	phase = "play"

func minute_of_day() -> int:
	return int(570 + t) % 1440

func clock_text() -> String:
	var m := minute_of_day()
	return "%02d:%02d" % [m / 60, m % 60]

func day_name(long: bool = true) -> String:
	return (JOURS_LONG if long else JOURS)[day % 7]

func week() -> int:
	return day / 7          # 1 semaine = 1 mois

func month_index() -> int:
	return (day / 7) % 12   # 0 = janvier

func month_name() -> String:
	return MOIS[month_index()]

func year() -> int:
	return day / 84 + 1

func is_sunday() -> bool:
	return day % 7 == 6

func is_night() -> bool:
	var m := minute_of_day()
	return m >= 1140 or m < 420
