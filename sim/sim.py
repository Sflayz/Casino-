#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
Simulation économique du Chapitre 1 (Taudis) — alignée sur le GDD v19.

Usage :
  python sim.py                          # base : 7 jours, tableau jour par jour
  python sim.py --balayages              # variations des paramètres clés
  python sim.py --set machines.nombre=2 --jours 3
  python sim.py --runs 500 --graine 7

Toutes les valeurs sont dans params.json (rien en dur ici).
Pas de dépendance : Python 3.9+ suffit.

Principe : pas de temps = 1 tour de machine (2,4 min de jeu). À chaque tick :
arrivées -> réparations -> attribution des machines -> attente -> un tour par joueur.

Changements v19 : règle « Trop cher » (un client refuse de jouer si la mise min
dépasse trop_cher_pct de son budget) ; note Plaisir plafonnée si client ruiné.
"""
from __future__ import annotations

import argparse
import copy
import json
import os
import random
import statistics
import sys
from collections import defaultdict
from multiprocessing import Pool
from pathlib import Path

JOURS = ["Lun", "Mar", "Mer", "Jeu", "Ven", "Sam", "Dim"]


# ---------------------------------------------------------------- client
class Client:
    """Un client : budget, mise, frustration, état de la session."""

    def __init__(self, profil: str, k: float, budget: float, pct: float, t_arrivee: float) -> None:
        self.profil = profil
        self.k = k                    # multiplicateur de frustration du profil
        self.budget0 = budget         # budget jeu de départ
        self.budget = budget          # jetons restants
        self.pct = pct                # % du budget misé par tour
        self.frust = 0.0
        self.max_frust = 0.0
        self.t_arrivee = t_arrivee
        self.wait_start = t_arrivee
        self.attente = 0.0            # minutes d'attente cumulées
        self.started = False          # a changé son argent (donc a joué)
        self.depuis_gros = 0.0        # minutes de jeu depuis le dernier gros gain
        self.gros = 0                 # nb de gros gains
        self.incident = False


# ---------------------------------------------------------------- outils
def charger_params(chemin: str, overrides: list[str]) -> dict:
    with open(chemin, encoding="utf-8") as f:
        p = json.load(f)
    for o in overrides:
        cle, val = o.split("=", 1)
        try:
            v = json.loads(val)
        except json.JSONDecodeError:
            v = val
        set_chemin(p, cle, v)
    return p


def set_chemin(p: dict, chemin: str, valeur) -> None:
    cles = chemin.split(".")
    d = p
    for k in cles[:-1]:
        d = d[k]
    d[cles[-1]] = valeur


def construire_table(m: dict) -> list[tuple[float, int]]:
    """Table cumulée des gains, recalée pour que le RTP réel = m['rtp']."""
    base = sum(x * pr for x, pr in m["table_gains"])
    k = m["rtp"] / base
    cum = 0.0
    res = []
    for x, pr in m["table_gains"]:
        cum += pr * k
        res.append((cum, x))
    return res


def tirer(table: list[tuple[float, int]], rng: random.Random) -> int:
    r = rng.random()
    for cum, x in table:
        if r < cum:
            return x
    return 0


def reduction(reduc: list[tuple[int, float]], mult: int) -> float:
    val = 0.0
    for cle, v in reduc:
        if mult >= cle:
            val = v
    return val


def generer_arrivees(p: dict, jour_idx: int, rng: random.Random) -> list[float]:
    lo, hi = p["clients"]["par_jour"]
    n = round(rng.uniform(lo, hi) * p["affluence"]["jours"][JOURS[jour_idx % 7]])
    segs = p["affluence"]["courbe"]
    poids = [(fin - deb) / 60 * w for deb, fin, w in segs]
    temps = []
    for _ in range(n):
        s = rng.choices(segs, weights=poids)[0]
        temps.append(rng.uniform(s[0], s[1]))
    temps.sort()
    return temps


def creer_client(p: dict, rng: random.Random, t: float) -> Client:
    profils = p["clients"]["profils"]
    noms = list(profils)
    nom = rng.choices(noms, weights=[profils[n]["part"] for n in noms])[0]
    d = profils[nom]
    budget = round(rng.uniform(*d["budget"]))
    pct = rng.uniform(*p["clients"]["mise_pct"])
    return Client(nom, d["k_frustration"], budget, pct, t)


# ---------------------------------------------------------------- une journée
def simuler_jour(p: dict, jour_idx: int, rng: random.Random, table, reduc) -> dict:
    m, cl, att, fr = p["machines"], p["clients"], p["attente"], p["frustration"]
    rep, emp, ch = p["reparation"], p["employes"], p["charges"]
    n = int(m["nombre"])
    dt = m["tour_minutes"]
    fin = p["horaire"]["vidage_force_min"]
    mise_min, pas = m["mise_min"], m["mise_pas"]
    p_panne = m["panne_par_10_tours"] / 10
    delai = rep["delai_technicien_min"] if emp["technicien"] > 0 else rep["delai_joueur_min"]
    pen_rtp = max(0.0, (m["rtp_ref"] - m["rtp"]) * 100) * fr["par_point_rtp"]
    partir = att["politique"] == "partir"
    trop_cher = cl.get("trop_cher_pct", 9.9)
    plaisir_ruine_max = cl.get("plaisir_ruine_max", 5)

    s: dict = defaultdict(float)
    occupant: list = [None] * n
    down = [0.0] * n
    queue: list[Client] = []
    arrivees = generer_arrivees(p, jour_idx, rng)
    i_arr = 0
    tm = 0.0

    def depart(c: Client, raison: str) -> None:
        if c.started:
            profit = c.budget0 - c.budget
            s["profit_brut"] += profit
            s["servis"] += 1
            s["attente_min"] += c.attente
            if c.incident:
                plaisir = 1
            elif c.max_frust < 30:
                plaisir = 5
            elif c.max_frust < 60:
                plaisir = 4
            elif c.max_frust < 85:
                plaisir = 3
            else:
                plaisir = 2
            if raison == "ruine":
                plaisir = min(plaisir, plaisir_ruine_max)
            s["plaisir"] += plaisir
            if c.max_frust >= 85:
                s["frustres"] += 1
            if profit < 0:
                s["gagnants"] += 1
            if c.gros:
                s["gros_gains"] += 1
            s["sortie_" + raison] += 1
        else:
            s["perdus_attente" if raison == "file" else "perdus_fermeture"] += 1
        if raison == "file":
            s["avis_file"] += 1

    def libres() -> list[int]:
        return [i for i in range(n) if occupant[i] is None and down[i] <= tm]

    while tm < fin:
        # 1) arrivées
        while i_arr < len(arrivees) and arrivees[i_arr] <= tm:
            c = creer_client(p, rng, arrivees[i_arr])
            i_arr += 1
            s["arrivees"] += 1
            if mise_min > trop_cher * c.budget0:        # « Trop cher » : il ne joue pas
                s["perdus_trop_cher"] += 1
                continue
            if partir and len(libres()) <= len(queue):
                s["perdus_plein"] += 1
                continue
            queue.append(c)

        # 2) attribution des machines libres (FIFO)
        for i in libres():
            if not queue:
                break
            c = queue.pop(0)
            occupant[i] = c
            c.attente += max(0.0, tm - c.wait_start)
            c.started = True

        # 3) attente : frustration puis abandon
        for c in list(queue):
            w = tm - c.wait_start
            if w > att["grace_min"]:
                c.frust = min(100.0, c.frust + att["frust_par_5min"] * dt / 5 * c.k)
                c.max_frust = max(c.max_frust, c.frust)
            if w > att["patience_max_min"]:
                queue.remove(c)
                c.attente += w
                depart(c, "file")

        # 4) un tour par joueur
        for i in range(n):
            c = occupant[i]
            if c is None:
                continue
            if c.frust >= 100:                      # incident (vandalisme)
                s["incidents"] += 1
                c.incident = True
                occupant[i] = None
                down[i] = tm + delai
                s["cout_pieces"] += rep["cout_pieces_incident"]
                for d in occupant:
                    if d is not None and rng.random() < fr["voisins_part"]:
                        d.frust = min(100.0, d.frust + fr["voisins_incident"] * d.k)
                        d.max_frust = max(d.max_frust, d.frust)
                depart(c, "incident")
                continue
            if c.budget < mise_min:
                occupant[i] = None
                depart(c, "ruine")
                continue
            mise = max(mise_min, round(c.pct * c.budget / pas) * pas)
            mise = min(mise, c.budget)
            mult = tirer(table, rng)
            c.budget += mise * mult - mise
            s["tours"] += 1
            s["mises"] += mise
            s["min_jeu"] += dt
            c.depuis_gros += dt
            if mult == 0:
                fact = 1.5 if mise_min > 0.10 * c.budget0 else 1.0
                c.frust = min(100.0, c.frust + (fr["par_perte"] + pen_rtp) * fact * c.k)
            elif mult >= 2:
                c.frust = max(0.0, c.frust - reduction(reduc, mult))
            if mult >= cl["gros_gain_mult"]:
                c.depuis_gros = 0.0
                c.gros += 1
            c.max_frust = max(c.max_frust, c.frust)

            # sorties
            raison = None
            if c.budget >= cl["sortie_gain"] * c.budget0:
                raison = "gain"
            elif c.depuis_gros >= cl["sortie_duree_h"] * 60:
                raison = "duree"
            elif c.budget < mise_min:
                raison = "ruine"
            if raison:
                occupant[i] = None
                depart(c, raison)
                continue

            # panne en pleine partie
            if rng.random() < p_panne:
                s["pannes"] += 1
                s["cout_pieces"] += rep["cout_pieces_panne"]
                c.frust = min(100.0, c.frust + fr["panne_en_partie"] * c.k)
                c.max_frust = max(c.max_frust, c.frust)
                occupant[i] = None
                down[i] = tm + delai
                c.wait_start = tm
                queue.insert(0, c)
        tm += dt

    # vidage forcé
    for i in range(n):
        if occupant[i] is not None:
            depart(occupant[i], "vidage")
    for c in queue:
        depart(c, "vidage_file")

    charges = (
        ch["loyer_mois"] / ch["jours_par_mois"]
        + n * m["electricite_mois"] / ch["jours_par_mois"]
        + emp["caissier"] * emp["salaire_caissier"]
        + emp["technicien"] * emp["salaire_technicien"]
        + s["cout_pieces"]
    )
    s["charges"] = charges
    s["net"] = s["profit_brut"] - charges
    s["n_machines"] = n
    s["fin"] = fin
    return dict(s)


def run_sim(args) -> list[dict]:
    p, jours, graine = args
    rng = random.Random(graine)
    table = construire_table(p["machines"])
    reduc = sorted((int(k), v) for k, v in p["frustration"]["reduction_gain"].items())
    res = []
    for j in range(jours):
        d = simuler_jour(p, j, rng, table, reduc)
        d["jour"] = j % 7
        res.append(d)
    return res


def lancer(p: dict, jours: int, nb_runs: int, graine: int, pool) -> list[list[dict]]:
    args = [(p, jours, graine + 1000 * i) for i in range(nb_runs)]
    if pool is not None:
        return pool.map(run_sim, args, chunksize=max(1, nb_runs // 16))
    return [run_sim(a) for a in args]


# ---------------------------------------------------------------- résumés
def pct(a: float, b: float) -> float:
    return 100 * a / b if b else 0.0


def percentile(vals: list[float], q: float) -> float:
    v = sorted(vals)
    k = (len(v) - 1) * q
    lo, hi = int(k), min(int(k) + 1, len(v) - 1)
    return v[lo] + (v[hi] - v[lo]) * (k - lo)


def perdus_jour(d: dict) -> float:
    return (d.get("perdus_plein", 0) + d.get("perdus_attente", 0)
            + d.get("perdus_fermeture", 0) + d.get("perdus_trop_cher", 0))


def resumer(runs: list[list[dict]]) -> dict:
    jours = [d for r in runs for d in r]
    nj = len(jours)

    def tot(k: str) -> float:
        return sum(d.get(k, 0.0) for d in jours)

    arr, servis = tot("arrivees"), tot("servis")
    perdus = sum(perdus_jour(d) for d in jours)
    nets = [d["net"] for d in jours]
    return {
        "net": statistics.fmean(nets),
        "neg_pct": pct(sum(1 for x in nets if x < 0), len(nets)),
        "p10": percentile(nets, 0.10),
        "p90": percentile(nets, 0.90),
        "brut": tot("profit_brut") / nj,
        "arrivees": arr / nj,
        "servis": servis / nj,
        "perdus_pct": pct(perdus, arr),
        "trop_cher_pct": pct(tot("perdus_trop_cher"), arr),
        "util": pct(tot("min_jeu"), sum(d["n_machines"] * d["fin"] for d in jours)),
        "marge_h": tot("profit_brut") / (tot("min_jeu") / 60) if tot("min_jeu") else 0.0,
        "frustres_pct": pct(tot("frustres"), servis),
        "incidents": tot("incidents") / nj,
        "pannes": tot("pannes") / nj,
        "plaisir": tot("plaisir") / servis if servis else 0.0,
        "gagnants_pct": pct(tot("gagnants"), servis),
        "attente": tot("attente_min") / servis if servis else 0.0,
        "rtp_obs": 100 * (1 - tot("profit_brut") / tot("mises")) if tot("mises") else 0.0,
    }


def afficher_base(p: dict, runs: list[list[dict]], jours: int) -> None:
    nr = len(runs)
    m = p["machines"]
    print(f"## Base — {m['nombre']} machines, RTP {m['rtp']*100:.0f} %, mise min {m['mise_min']} €, "
          f"{p['clients']['par_jour']} clients/jour de base, politique « {p['attente']['politique']} » "
          f"— {nr} runs de {jours} jours\n")
    print("| Jour | Arrivés | Servis | Perdus % | Util. machines % | Brut € | Charges € | Net € | Caisse fin de jour € | Frustrés ≥85 % | Incidents |")
    print("|---|---|---|---|---|---|---|---|---|---|---|")
    for i in range(jours):
        col = [r[i] for r in runs]
        arr = statistics.fmean(d["arrivees"] for d in col)
        srv = statistics.fmean(d["servis"] for d in col)
        perd = statistics.fmean(perdus_jour(d) for d in col)
        util = pct(sum(d["min_jeu"] for d in col), sum(d["n_machines"] * d["fin"] for d in col))
        brut = statistics.fmean(d["profit_brut"] for d in col)
        chg = statistics.fmean(d["charges"] for d in col)
        net = statistics.fmean(d["net"] for d in col)
        caisse = statistics.fmean(
            p["tresorerie_depart"] + sum(r[k]["net"] for k in range(i + 1)) for r in runs)
        fru = pct(sum(d.get("frustres", 0) for d in col), sum(d["servis"] for d in col))
        inc = statistics.fmean(d.get("incidents", 0) for d in col)
        print(f"| {JOURS[i % 7]} | {arr:.1f} | {srv:.1f} | {pct(perd, arr):.0f} | {util:.0f} | "
              f"{brut:.0f} | {chg:.0f} | {net:.0f} | {caisse:.0f} | {fru:.0f} | {inc:.2f} |")

    r = resumer(runs)
    print("\n**Moyennes sur la période**\n")
    print(f"- Net moyen : {r['net']:.0f} €/jour (10 % des jours < {r['p10']:.0f} €, 10 % > {r['p90']:.0f} € ; {r['neg_pct']:.0f} % des jours en perte)")
    print(f"- Marge par machine et par heure de jeu : {r['marge_h']:.1f} €")
    print(f"- Contrôle : RTP observé {r['rtp_obs']:.1f} % (doit coller à {m['rtp']*100:.0f} %)")
    print(f"- Clients perdus : {r['perdus_pct']:.0f} % (dont « trop cher » {r['trop_cher_pct']:.0f} %) ; attente moyenne des servis : {r['attente']:.0f} min de jeu")
    print(f"- Frustration ≥85 % : {r['frustres_pct']:.0f} % des clients ; incidents : {r['incidents']:.2f}/jour ; pannes : {r['pannes']:.1f}/jour")
    print(f"- Note « Plaisir & Équité » moyenne : {r['plaisir']:.2f} ★ ; {r['gagnants_pct']:.0f} % des clients repartent gagnants")

    if jours == 7:
        taxes = statistics.fmean(
            p["charges"]["taxe"] * max(0.0, sum(d["net"] for d in rr)) for rr in runs)
        net_sem = statistics.fmean(sum(d["net"] for d in rr) for rr in runs)
        brut_vs = (sum(rr[4]["profit_brut"] + rr[5]["profit_brut"] for rr in runs)
                   / max(1e-9, sum(d["profit_brut"] for rr in runs for d in rr)))
        print(f"- Semaine (= 1 mois de jeu) : net {net_sem:.0f} €, taxe 12 % {taxes:.0f} €, "
              f"net après taxe {net_sem - taxes:.0f} € ; Ven+Sam = {100*brut_vs:.0f} % du brut")

    sorties = defaultdict(float)
    tot_srv = 0.0
    for rr in runs:
        for d in rr:
            tot_srv += d["servis"]
            for k, v in d.items():
                if k.startswith("sortie_"):
                    sorties[k[7:]] += v
    print("- Raisons de sortie : " + ", ".join(
        f"{k} {pct(v, tot_srv):.0f} %" for k, v in sorted(sorties.items(), key=lambda kv: -kv[1])))


def afficher_balayage(p: dict, chemin: str, valeurs: list, jours: int, nb_runs: int, graine: int, pool) -> None:
    print(f"\n### Variation de `{chemin}`\n")
    print("| Valeur | Net €/jour | P10–P90 | Jours < 0 € % | Perdus % | dont trop cher % | Util. % | Marge €/h machine | Frustrés % | Incidents/j | Pannes/j | Plaisir ★ | Gagnants % |")
    print("|---|---|---|---|---|---|---|---|---|---|---|---|---|")
    lignes = []
    for v in valeurs:
        q = copy.deepcopy(p)
        set_chemin(q, chemin, v)
        r = resumer(lancer(q, jours, nb_runs, graine, pool))
        lignes.append((v, r))
        label = json.dumps(v, ensure_ascii=False)
        print(f"| {label} | {r['net']:.0f} | {r['p10']:.0f} à {r['p90']:.0f} | {r['neg_pct']:.0f} | {r['perdus_pct']:.0f} | {r['trop_cher_pct']:.0f} | {r['util']:.0f} | "
              f"{r['marge_h']:.1f} | {r['frustres_pct']:.0f} | {r['incidents']:.2f} | {r['pannes']:.1f} | "
              f"{r['plaisir']:.2f} | {r['gagnants_pct']:.0f} |")
        sys.stdout.flush()
    if chemin == "machines.nombre":
        prix = p["machines"]["prix"]
        print(f"\nGain marginal de la machine n (prix {prix} €, hors électricité déjà comptée) :")
        for (v0, r0), (v1, r1) in zip(lignes, lignes[1:]):
            delta = r1["net"] - r0["net"]
            rembours = prix / delta if delta > 0 else float("inf")
            print(f"- {v0} -> {v1} machines : {delta:+.0f} €/jour, remboursement en {rembours:.1f} jours")


def main() -> None:
    ap = argparse.ArgumentParser(description="Simulation économique Chapitre 1 (Taudis)")
    ap.add_argument("--params", default=str(Path(__file__).with_name("params.json")))
    ap.add_argument("--jours", type=int, default=7)
    ap.add_argument("--runs", type=int, default=200)
    ap.add_argument("--runs-balayage", type=int, default=60)
    ap.add_argument("--graine", type=int, default=42)
    ap.add_argument("--set", action="append", default=[], help="ex : machines.nombre=2")
    ap.add_argument("--balayages", action="store_true", help="lance les variations de params.json")
    a = ap.parse_args()

    p = charger_params(a.params, a.set)
    cpu = min(os.cpu_count() or 1, 8)
    pool = Pool(cpu) if cpu > 1 else None
    try:
        if a.balayages:
            print(f"# Variations des paramètres clés ({a.runs_balayage} runs de {a.jours} jours par valeur)")
            for chemin, valeurs in p["balayages"].items():
                afficher_balayage(p, chemin, valeurs, a.jours, a.runs_balayage, a.graine, pool)
        else:
            runs = lancer(p, a.jours, a.runs, a.graine, pool)
            afficher_base(p, runs, a.jours)
    finally:
        if pool is not None:
            pool.close()
            pool.join()


if __name__ == "__main__":
    main()
