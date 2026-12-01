class_name Roadmap extends RefCounted
# Feuille de route : conditions de passage au palier suivant (étapes, pas la note : incohérence G du plan).
# HYPOTHÈSE : conditions du palier 1 tirées du GDD §11 (nettoyage + façade, 1 caissier, 4e machine) + note ≥ 1 ★.

static func reqs(g) -> Array:
	var out: Array = []
	if GameManager.tier == 0:
		var nm: int = int(Data.g("progression.palier1.machines"))
		var nt: float = float(Data.g("progression.palier1.note"))
		out.append({"txt": "Remise en état du Taudis (nettoyage + façade)", "ok": GameManager.renovated})
		out.append({"txt": "%d machines en service" % nm, "ok": g.n_owned() >= nm})
		var cais := false
		for e in StaffManager.roster:
			if StaffManager.ROLES[e["role"]]["nom"] == "Caissier":
				cais = true
		out.append({"txt": "1 caissier embauché", "ok": cais})
		out.append({"txt": "Note de %.1f ★ ou plus" % nt, "ok": PrestigeManager.rating() >= nt})
	elif GameManager.tier == 1:
		var n2: int = int(Data.g("progression.palier2.machines"))
		var nt2: float = float(Data.g("progression.palier2.note"))
		var vig := false
		for e in StaffManager.roster:
			if e["role"] == "vigile":
				vig = true
		out.append({"txt": "Sol : moquette ou mieux (Étapes F4)", "ok": GameManager.sol >= 1})
		out.append({"txt": "%d machines en service" % n2, "ok": g.n_owned() >= n2})
		out.append({"txt": "Bar installé", "ok": not g.bar.is_empty()})
		out.append({"txt": "Roue installée", "ok": not g.wheel.is_empty()})
		out.append({"txt": "Table de Blackjack installée", "ok": not g.table.is_empty()})
		out.append({"txt": "1 vigile embauché", "ok": vig})
		out.append({"txt": "Note de %.1f ★ ou plus" % nt2, "ok": PrestigeManager.rating() >= nt2})
	elif GameManager.tier == 2:
		var nt3: float = float(Data.g("progression.palier3.note"))
		out.append({"txt": "Poker installé", "ok": not g.pok.is_empty()})
		out.append({"txt": "Roulette installée", "ok": not g.roul.is_empty()})
		out.append({"txt": "Hôtel Standard ouvert", "ok": g.has_hotel()})
		out.append({"txt": "Poste de surveillance + 1 caméra", "ok": g.has_poste() and g.cam_count() >= 1})
		out.append({"txt": "Extension 2 faite", "ok": GameManager.extension >= 2})
		out.append({"txt": "Note de %.1f ★ ou plus" % nt3, "ok": PrestigeManager.rating() >= nt3})
	return out

static func can_advance(g) -> bool:
	if GameManager.tier >= 3:
		return false
	for r in reqs(g):
		if not r["ok"]:
			return false
	return true

static func unlocks(tier: int) -> Array:
	match tier:
		1: return [["Distributeur de billets (ATM)", true], ["Extension 1 : 5 000 €, salle 24×12", false], ["Bar", false], ["Roue du Casino", false], ["Croupier Classique et Blackjack", false], ["Machines T2", false]]
		2: return [["Extension 2 : 12 000 €", false], ["Poker, Roulette, Derby Rétro", false], ["Hôtel Standard, caméras, machines T3", false]]
		3: return [["Extension 3 : 25 000 €", false], ["Restaurant, Boutique, Hôtel Confort, Spa", false]]
		4: return [["Salle VIP, machines T4, Grand Derby, Suites, Limousine", false]]
	return []

static func advance(g) -> void:
	if not can_advance(g):
		return
	GameManager.tier += 1
	UI.sfx("jackpot", 1.0, -6.0)
	if GameManager.tier == 1:
		g.msg("Palier 1 : Petit Club ! Le distributeur de billets est débloqué (Tab pour construire).", UI.GOLD_L)
	elif GameManager.tier == 2:
		g.msg("Palier 2 : Établissement ! Plus de clients ; Extension 2, Poker, Roulette, Hôtel et caméras arrivent.", UI.GOLD_L)
	else:
		g.msg("Palier 3 : Complexe ! Extension 3 débloquée ; Restaurant, Boutique et Spa arriveront ensuite.", UI.GOLD_L)
