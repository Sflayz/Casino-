# GDD v19 — Module 2. Temps, Jours de la Semaine, Mois & Activité du Joueur

> Extrait du GDD v19 (texte inchangé). Index : `00-index.md`.

### Échelle temporelle et horaires
* **Rythme de base :** `1 seconde réelle = 1 minute en jeu`.
* **Horaires par défaut :** `09h30` → `03h30` (**18 heures = 18 minutes réelles**).
* **Contrôles de vitesse :** `Pause` (gestion/inspection), `x1` (immersion), `x2` (gestion fluide), `x4` (passer les heures creuses). **Ralentissement automatique en `x1`** dès l'ouverture d'un mini-jeu manuel (Caisse, Réparation, Dialogue) ou sur une alerte critique (désactivable dans les Options).
* **Horaires personnalisables avant chaque journée :**
  * *Ouvrir plus tôt (08h00) :* clientèle locale/retraitée, petits budgets, zéro casse, faible dépense au bar.
  * *Fermer plus tard (05h00) :* gros flambeurs, forte consommation d'alcool, mais **coût salarial de nuit (+25 %)** et risque doublé de bagarres et de vandalisme.
* **Transition fin de soirée (`03h30` → `04h15`) & Phase de fermeture :** Les portes ferment aux nouvelles entrées à `03h30`. À **`04h15` (vidage forcé)**, tout client encore présent passe immédiatement en `CASH-OUT` ou monte à l'Hôtel pour éviter qu'un PNJ ne bloque la fin de journée. Une fois la salle vide, le temps se fige pour agencer la salle, régler les machines, embaucher et lancer le jour suivant.

### Courbe d'affluence sur une journée type
1. **09h30 – 12h00 (Réveil) :** Peu de monde, mais les clients hébergés à l'Hôtel redescendent dès l'ouverture (avec option petit-déjeuner). Idéal pour la maintenance préventive et le nettoyage.
2. **12h00 – 15h00 (Pause déjeuner) :** Pic au Restaurant et sur les petites machines à sous.
3. **15h00 – 19h00 (Après-midi) :** Arrivée des clients de l'Hôtel (check-in) et shopping à la Boutique.
4. **19h00 – 01h00 (Le Rush) :** Salle pleine, files d'attente à la caisse, tables complètes, Bar saturé, pics de colère.
5. **01h00 – 03h30 (Fin de nuit) :** Joueurs fatigués ou ivres, grosses mises VIP. Fermeture des portes à `03h30` pour les nouvelles entrées (vidage forcé à `04h15`).

### Calendrier : Semaine & Mois compressés (`1 semaine = 1 mois`)
Chaque semaine du Lundi au Dimanche représente 1 mois (1 an = 12 semaines = 84 jours).

* **Rythme hebdomadaire (Lundi → Dimanche) :**
  * **Lundi & Mardi (Calme / Entretien — Affluence -30 %) :** Habitués et petits budgets. Travaux, réparations, formation, baisse des mises minimales ou repos d'employés.
  * **Mercredi & Jeudi (Montée — Affluence normale) :** Voyageurs d'affaires (Hôtel et Restaurant).
  * **Vendredi & Samedi (Le Rush — Affluence +60 % à +100 %, *à partir de 5 machines en service* ; avant, affluence normale) :** Pics de VIP, forte consommation d'alcool, gros risques de vandalisme. Avec peu de machines le bonus ne sert à rien : les machines sont le goulot (la simu mesure Ven+Sam ≈ 1/3 du brut, pas ~50 %).
  * **Dimanche (Fin de mois & Bilan) :** Forte affluence l'après-midi, calme après 22h00. Check-out massif de l'Hôtel, prélèvement des charges mensuelles (loyer, taxes, électricité) et bilan du mois.

* **Saisonnalité & Événements annuels (Janvier → Décembre) :**
  * **Janvier – Février (Hiver creux) :** Moins de touristes ; compter sur les habitués locaux et la Salle VIP.
  * **Printemps (Avril) — Tournoi de Poker :** Affluence massive sur les tables de Poker (forts revenus en *rake*).
  * **Été (Juillet – Août) — Saison Touristique :** Vague de touristes qui remplissent l'Hôtel, le Bar et les machines classiques.
  * **Automne (Octobre) — Semaine de la Mode :** Explosion des ventes à la Boutique de Luxe et montée du prestige.
  * **Décembre — Réveillon du Nouvel An :** Le plus gros soir de l'année (affluence x2, tous les VIP, gros risque de débordements).

### Rôle actif du joueur & Mini-jeux manuels (Chapitre 1)
* **Début de partie (mode manuel — actions de 2 à 4 secondes) :**
  * **Tenir la caisse :** Interaction au comptoir (`E` / clic) avec courte jauge de validation (1,5 s) ou sélection rapide du bon montant de jetons/billets (3 boutons). Une erreur fait perdre 5 s et ajoute `+5 %` de frustration au client.
  * **Réparer une machine :** Mini-jeu de timing (curseur en va-et-vient sur une barre : valider `Espace`/clic dans la **zone verte** 2 fois de suite pour réparer instantanément ; un raté fait cracher des étincelles et ralentit de 3 s).
  * **Nettoyer les flaques :** Maintenir l'interaction `1,5 s` devant la flaque (animation de serpillère). Tant qu'elle reste au sol, elle salit la zone et ajoute `+3 %/min` de frustration aux clients proches.
  * **Calmer un client énervé (`85 %+` de colère) :** Choisir entre **Apaiser par le dialogue** (mini-barre d'empathie de 2 s, `-20 %` gratuitement) ou **Geste commercial** en jetons promo (`-40 %` instantanément).
* **Milieu/Fin de partie (mode patron) :** Piloter les mises minimales, ajuster les shifts, surveiller les tricheurs, gérer les événements aléatoires, redéployer les vigiles.

