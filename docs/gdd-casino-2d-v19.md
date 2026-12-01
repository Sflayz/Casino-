# Game Design Document (GDD) — Projet Casino 2D Pixel Art (v19)

> **v19 = source de vérité unique** (remplace v17 + modules 01-06 + v18). Les valeurs du Chapitre 1 viennent de la simulation `sim.py` / `params.json` (résultats : `resultats_base_v19.md`, `resultats_balayages_v19.md`). Tout ce qui est marqué **[à tester]** doit être vérifié au prototype Godot : la simu ne mesure pas le plaisir.

## 0. Changements v19 (par rapport à v18)

| # | Sujet | v18 | v19 | Pourquoi |
|---|---|---|---|---|
| 1 | Frustration par tour perdu | +4 % | **+3 %** | À +4 % : 8 % de clients ≥85 % ; à +3 % : 2 %. La frustration est une marche aléatoire presque sans dérive : le point de bascule est vers +4,8 %. |
| 2 | Pénalité RTP | +1,5 %/pt perdu par perte | **+1 %/pt** | À 0,5 % baisser le RTP rapporte toujours plus (stratégie dominante) ; à 1,5 % c'est une falaise. À 1 % : -2 pts = +24 % de net mais ~1 ★ de Plaisir en moins. |
| 3 | Mise minimale Ch.1 | 1 € | **5 €** (1 € débloqué au Petit Club) | Net 287 → 399 €/jour. À 10 € : 37 % des clients refusent (« Trop cher »). |
| 4 | Règle « Trop cher » | absente | **Un client refuse de jouer si mise min > 10 % de son budget jeu** | Sinon la simu récompense toujours une mise plus haute. |
| 5 | Sortie « durée » | 3 h de jeu consécutives | **2 h de jeu cumulées** | Clients perdus 41 % → 28 %, Plaisir 3,85 → 4,14, net -13 %. |
| 6 | Bonus Ven/Sam | +60 à +100 % dès le Ch.1 | **Actif seulement à partir de 5 machines en service** | Avec 3 machines, 45 arrivés pour 13 servis. |
| 7 | Client sans machine libre | non défini | **Attend debout, part après 45 min de jeu (-1 ★ Personnel)** | 28 % des clients repartent sans jouer à 3 machines. |
| 8 | Note Plaisir d'un client ruiné | non défini | **Plafonnée à 3 ★** | Sinon ruiner un client sans le frustrer rapporte 4-5 ★. |
| 9 | Seuil « 5 étoiles » | ≥ 4,6 ★ | **≥ 4,3 ★** | Avec Plaisir ≈ 4,1 et poids de 30 %, 4,6 exigeait un sans-faute impossible. |
| 10 | Besoins Soif / Faim | Soif +12 %/h, seuil 60 % ; Faim +10 %/h, seuil 70 % | **Soif +20 %/h, seuil 40 % ; Faim +16 %/h, seuil 40 %** | Avec 2 h de jeu, l'ancien réglage rendait Bar et Restaurant quasi inatteignables. **[à tester]** |
| 11 | Lots de la Roue | Boisson 20 €, Nuit 80 €, Bon 150 € (bases différentes) | **Tous comptés au coût réel pour le casino : 20 € / 25 € / 75 €** | Indice de Générosité cohérent. |
| 12 | Jackpot Progressif | « avantage maison intact à 11 % » | **11 % brut ; le seed de 5 000 € est un coût maison** | L'avantage net est plus bas, à mesurer. |
| 13 | Résolution | 640×360 | **960×540**, caméra qui suit l'avatar, zoom entier ×1/×2 | 640×360 = 20×11 tuiles : le Taudis (16×12) débordait et l'Extension 3 (32×24) ne tenait pas. |
| 14 | Technicien au Ch.1 | recrutement de départ avec le caissier | **Caissier d'abord ; technicien conseillé dès 5 machines** | Le technicien coûte 100 €/j (net 399 → 292) pour 0 gain mesuré. |

## 1. Pitch, Identité & Narration

* **Genre :** Simulation de gestion / Tycoon en 2D vue du dessus (perspective 3/4 façon *Stardew Valley* ou *Graveyard Keeper*).
* **Contrôles :** Hybride entre un **avatar jouable** (déplacement libre pour interagir physiquement avec le casino) et une **vue Gestion/Construction** (placement sur grille, réglages, recrutement).
* **Ambiance visuelle :** Pixel art chaleureux mais électrique. Contraste fort entre la pénombre moquettée des salles et les néons saturés (doré, rouge velours, cyan, magenta) des machines.
* **L'Histoire en 4 temps :**
  * **Prologue jouable (2 minutes — Tutoriel naturel) :**
    * *Scène :* 10 ans plus tôt, tu contrôles ton personnage dans le complexe luxueux de **Victor Vance**, **Le Vance Palace** (tapis rouge, lustres, croupiers en smoking). Un objectif s'affiche : *« Rejoindre la table VIP »*.
    * *Action :* Le joueur se déplace et mise ses derniers **500 €** sur un coup de Roulette ou Blackjack (scripté pour perdre sur un retournement cruel).
    * *Climax :* Victor Vance lâche une réplique méprisante ; deux vigiles t'escortent dehors sous la pluie battante devant l'enseigne du palace → fondu au noir → réveil 10 ans plus tard devant ton taudis avec **5 000 €** en poche pour le relancer.
  * **Chapitre 1 — Le Taudis (Mois 1 à 2) :** 10 ans plus tard, tu rachètes un vieux casino abandonné en bord de route et il te reste **5 000 €** en caisse pour le relancer. Moquette arrachée, fuites d'eau au plafond (flaques à éponger), enseigne cassée (*C_S_NO*), 3 vieilles machines rouillées qui crachent des étincelles. Tu fais tout toi-même : caisse, ménage, réparations.
    * *Inventaire exact de départ (après le Prologue) :* **5 000 €** en caisse (mode Standard), **1 Caisse**, **3 *Rouillée 777*** (dont **1 en panne** pour le tutoriel), **3 flaques d'eau** et **0 employé**.
  * **Chapitre 2 — La Renaissance (Mois 3 à 6) :** Tu rembourses tes premiers travaux, recrutes tes équipes, ouvres les jeux de table, le bar, la roue personnalisable et les premières chambres d'hôtel.
  * **Chapitre 3 — La Guerre des Casinos (Mois 7+) :** Victor Vance remarque ton ascension et la fuite de ses VIP. Il envoie des inspecteurs pointilleux, des tricheurs professionnels ou des VIP saboteurs pour tester ta réputation. Objectif final : maintenir **5 étoiles (`≥ 4,3 ★` de moyenne) pendant 1 mois complet (7 jours consécutifs)** et détrôner **Le Vance Palace**.

## 2. Temps, Jours de la Semaine, Mois & Activité du Joueur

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

## 3. Modèle Économique, Jetons & Trésorerie

### Circuit physique de l'argent
1. **Change (Entrée) :** Cash → Jetons à la Caisse (*Caisse Temporaire*, pas encore du bénéfice net).
2. **En jeu :** Pertes clients = bénéfice net ; gains clients = pile de jetons en hausse.
3. **Cash-out (Sortie) :** Jetons → Liquide à la Caisse. *(5 % des clients gardent un petit jeton en souvenir : bénéfice pur).*

### Repères économiques du Chapitre 1 (mesurés par la simu, 3 machines Rouillée 777, mise min 5 €)
* **Net moyen ≈ 400 €/jour** (10 % des jours < -226 €, 10 % > 991 € ; ~20 % des jours en perte) ; **caisse ≈ 7 800 € après 1 semaine** (départ 5 000 €). L'argent ne bloque donc pas : la tension vient des **étoiles, incidents et VIP**.
* **Machines supplémentaires :** 3e → 4e machine rentabilisée en ~3,5 jours ; 4e → 5e seulement +32 €/jour (11 jours). Au-delà de 4 machines T1, il faut passer à du T2 ou à d'autres jeux.
* **Salaires :** caissier + technicien (180 €/j) font tomber le net à ~219 €/jour avec 30 % de jours en perte. D'où : caissier d'abord, technicien dès 5 machines.

### Trésorerie, Prêt d'urgence, Revente & Charges
* **Fonds de roulement & Prêt d'urgence (`15 %` d'intérêt) :**
  * Si la trésorerie passe sous `0 €` lors d'un *Cash-out* ou du prélèvement des salaires/charges, un **prêt d'urgence automatique** couvre le déficit + **1 000 €** de fonds de roulement de secours (avec **+15 % d'intérêt** ajoutés à la dette) et injecte **5 avis négatifs `1 ★` (*« Défaut de paiement »*)** dans la moyenne glissante des 50 derniers avis.
  * **Délai de grâce :** En cas de nouveau déficit en cours de journée, le joueur dispose d'un **délai de grâce jusqu'à la phase de fermeture du soir** pour renflouer la caisse (notamment via la revente de matériel à 50 %) avant la clôture.
  * **Remboursement :** Chaque soir à la clôture, **25 % du bénéfice net journalier positif** est automatiquement prélevé pour rembourser la dette. Le joueur peut également solder tout ou partie du prêt manuellement depuis l'onglet Finances.
  * **Game Over :** **3 jours consécutifs en négatif** à la clôture sans capacité de remboursement, ou une dette cumulée dépassant **50 % de la valeur totale du casino** *(valeur de base du bâtiment/fonds de commerce **10 000 €** + extensions + matériel)* → saisie du casino.
* **Déplacement & Revente du matériel (Phase de fermeture) :**
  * **Déplacement gratuit :** Réorganisation et réorientation libres des machines, tables et meubles déjà achetés pendant la phase de fermeture.
  * **Revente :** Reprise à **50 % du prix d'achat** (machines, tables, déco). Les revêtements (sols/murs) remplacés ne sont pas remboursés.
* **Charges quotidiennes :** Salaires journaliers prélevés chaque soir.
* **Charges mensuelles (prélevées le dimanche soir) :**
  * **Loyer / Foncier :** **450 €/mois** pour le bâtiment de base (Chapitre 1 — Taudis en ruine), puis montants exacts par extension ou aile ouverte : **+600 €/mois** *(Extension 1)*, **+900 €/mois** *(Extension 2)*, **+1 200 €/mois** *(Extension 3)* et **+1 500 €/mois** *(Salle VIP)*.
  * **Électricité & Entretien :** Machines à sous (**20 €/mois** T1–T2 à **50 €/mois** T3–T4), tables de jeu (**60 €/mois** Classique à **200 €/mois** VIP), bâtiments annexes : Bar (**150 €/mois**), Boutique de Luxe (**200 €/mois**), Restaurant (**250 €/mois** Bistrot / **450 €/mois** Étoilé), Hôtel (**200 €/mois** Standard / **350 €/mois** Confort / **500 €/mois** Suites Royales).
  * **Taxes :** **12 %** prélevés uniquement sur le **bénéfice net positif** du mois (`0 €` si le mois est déficitaire, pour éviter la spirale de faillite).

## 4. Jeux du Casino, Réglages & Roue Personnalisable

### A. Machines à sous (Slots — 14 modèles sur 4 paliers)
| Palier | Modèle | Prix | RTP (Retour joueur) | Avantage Maison | Fiabilité & Spécificité |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **T1** | *Rouillée 777* | 350 € | 92 % | 8 % | Faible (pannes fréquentes) — Modèle de départ, 3 rouleaux (gain max plafonné à `×25`). |
| **T1** | *Lucky Clover* | 500 € | 92 % | 8 % | Faible — Parties très rapides, attire surtout les **Curieux** (gain max plafonné à `×25`). |
| **T1** | *Bandit Vintage* | 700 € | 91 % | 9 % | Moyenne-faible — Levier manuel, faible consommation électrique (gain max plafonné à `×25`). |
| **T2** | *Néon Fruit Deluxe* | 1 200 € | 90 % | 10 % | Moyenne — Machine polyvalente et équilibrée. |
| **T2** | *Pharaon's Gold* | 1 600 € | 90 % | 10 % | Moyenne — **Haute volatilité** (pertes fréquentes, gros gains spectaculaires). |
| **T2** | *Wild West Saloon* | 1 900 € | 89 % | 11 % | Moyenne — Mini-bonus multiplicateur, prisée en sortie de **Bar**. |
| **T2** | *Ocean Pearl* | 2 200 € | 91 % | 9 % | Moyenne-haute — Rythme apaisant, faible frustration (`+1 %` par perte, fidélise les **Habitués**). |
| **T3** | *Cyber-Slots 3000* | 3 800 € | 88 % | 12 % | Élevée — Grand écran néon, favorite des voyageurs d'affaires. |
| **T3** | *Dragon Fortune* | 4 200 € | 88 % | 12 % | Élevée — Petits/moyens jackpots fréquents, cartonne le week-end. |
| **T3** | *Royal Crown* | 4 800 € | 88 % | 12 % | Élevée — Esthétique or & velours, transition idéale vers la Salle VIP. |
| **T3** | *Jukebox Hits* | 5 500 € | 89 % | 11 % | Élevée — Effets sonores/lumineux qui attirent les passants (*effet aimant*). |
| **T4** | *Jackpot Progressif* | 10 000 € | 89 % | 11 % | Élevée — Cagnotte commune alimentée par toutes les bornes T4 reliées. |
| **T4** | *Wheel of Destiny* | 15 000 € | 88 % | 12 % | Élevée — Borne géante avec mini-roue lumineuse au sommet. |
| **T4** | *Mega Diamond VIP* | 25 000 € | 87 % | 13 % | Très élevée — Réservée à la **Salle VIP** (mises 250 €–2 000 €), finition cristal. |

* **Réglage du RTP :** +/- 3 % par machine. Trop bas (`< 85 %` sur T1–T3) = détection *« Casino truqué »*, colère rapide et avis 1★ automatique. **Compromis mesuré (v19) :** baisser de 2 points (92 → 90 %) rapporte **+24 % de net** mais fait passer les clients frustrés (≥ 85 %) de 2 % à 27 % et le Plaisir de 4,1 à 3,1 ★ ; à 88 %, 71 % de clients en émeute. **[à tester]**
* **Fréquence des pannes (calculée par partie jouée) :**
  * *Fiabilité Faible (T1) :* **2,5 %** de risque de panne par tranche de 10 parties (~1 panne toutes les 40 parties).
  * *Fiabilité Moyenne (T2) :* **1 %** par tranche de 10 parties.
  * *Fiabilité Élevée (T3–T4) :* **0,3 %** par tranche de 10 parties.
  * *Fiabilité Très élevée (Mega Diamond VIP) :* **0,1 %** par tranche de 10 parties.
* **Fonctionnement du Jackpot Progressif (T4) :**
  * **Cagnotte de base (*Seed*) :** **5 000 €** avancés par le casino à l'installation de la première borne T4 (réinitialisée à 5 000 € après chaque Jackpot tombé).
  * **Alimentation :** Sur le RTP de 89 % des bornes *Jackpot Progressif*, **87 %** vont aux gains classiques et **2 % de chaque mise** alimentent le pot commun (`progressif_pool`). L'avantage maison est de **11 % brut** ; **le seed de 5 000 € est payé par le casino à chaque jackpot**, ce qui réduit l'avantage net (à mesurer au prototype ; à ajuster si besoin en faisant reprendre le seed par une petite part de chaque mise). Plus il y a de bornes reliées, plus la cagnotte grimpe vite et attire de joueurs.
  * **Déclenchement & Trésorerie :** Probabilité de **0,005 %** par tour à mise min jusqu'à **0,05 %** à mise max (bonus d'attractivité si le pot dépasse 25 000 €). Le gain est payé en jetons puis retiré au **Cash-out** — un fonds de roulement insuffisant à ce moment expose au défaut de paiement.

### B. Réglage de la Mise Minimale & Zonage
* Mise minimale réglable par machine/table (`1 €`, `5 €`, `25 €`, `100 €`, `500 €`). **Chapitre 1 : plancher à `5 €` sur les machines T1** ; l'option `1 €` se débloque avec le Petit Club (1 ★).
* **Règle « Trop cher » :** un client **refuse de jouer** (il repart sans entrer en jeu) si la mise minimale dépasse **10 % de son budget jeu**. Exemple : à `10 €`, tous les Curieux sous 100 € de budget refusent (37 % des arrivées mesurées).
* **Mise basse :** Occupation continue, peu de frustration, rendement lent.
* **Mise élevée :** Filtre les petits budgets (« Trop cher »), gros rendement mais frustration qui grimpe vite en cas de série perdante.

### C. Jeux de table (Croupier obligatoire)
* **Emprise au sol (grille `32×32`) :** **`3×2` tuiles** pour Blackjack/Poker et **`4×2` tuiles** pour la Roulette (incluant poste croupier et accès joueurs).
* **Tables de la Salle Classique (Chapitre 2) :**

| Jeu | Prix d'achat | Places | Cadence | Mises min / max | Entretien mensuel |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **Blackjack Classique** | **3 500 €** | **5 joueurs** | **20 mains/h** *(30 si expert)* | 5 € – 500 € *(bridé 200 € si débutant)* | **60 €/mois** |
| **Poker Texas Hold'em** | **5 000 €** | **6 joueurs** | **15 mains/h** | 25 € – 500 € *(rake 5–10 %, zéro risque)* | **75 €/mois** |
| **Roulette Européenne** | **7 500 €** | **6 joueurs** | **18 tours/h** | 5 € – 500 € *(avantage fixe 2,7 %)* | **90 €/mois** |

* **Avantage Blackjack :** **1 %** avec Croupier Débutant (Niveau 1), **2 %** avec Confirmé (Niveau 2) et **4 %** avec Expert/Maître (Niveau 3).

### D. La Roue du Casino (Personnalisable + Anti-Exploit)
* **Coût d'installation :** **2 500 €** (`2×2` tuiles).
* 12 segments configurables avant l'ouverture (`Perdu`, `Rejouer`, `x2`, `x5`, `Boisson offerte`, `Nuit d'hôtel`, `Bon Boutique`, `Mega Jackpot`).
* **Valeurs exactes des 8 lots — tous comptés au *coût réel pour le casino* (calcul du RTP réel selon le prix du ticket `T`) :**
  * `Perdu` = **`0 × T`**
  * `Rejouer` = neutre (exclu du diviseur ou compté à **`1 × T`**)
  * `x2` = **`2 × T`** ; `x5` = **`5 × T`**
  * `Mega Jackpot` = **`25 × T`** (impose un ticket min à **50 €**, soit un lot de **1 250 €**)
  * `Boisson offerte` = **20 €** *(coût matière d'un cocktail vendu `80 €` avec 75 % de marge)*
  * `Nuit d'hôtel` = **25 €** *(coût réel d'une nuit standard offerte : ménage, linge, énergie ; valeur affichée au client : 80 €)*
  * `Bon Boutique` = **75 €** *(coût réel d'un bon de 150 € sur un article à marge 50 % ; valeur affichée au client : 150 €)*
* **Règles Anti-Exploit :**
  * **Verrouillage journalier :** Configuration figée dès l'ouverture (`09h30`) jusqu'à la fermeture. Aucune modification possible en cours de service.
  * **Quotas et bornes obligatoires :** Minimum **4 segments gagnants** (hors `Rejouer`), maximum **6 segments `Perdu`** et maximum **1 segment `Mega Jackpot`**.
  * **Prérequis d'infrastructure :** Les lots `Boisson offerte`, `Nuit d'hôtel` et `Bon Boutique` ne sont sélectionnables que si le bâtiment correspondant est construit et ouvert.
  * **Ticket indexé & limite par client :** Le coût du tour est borné selon la valeur des lots configurés (ex. passage automatique de 10 € à 25 €/50 € si une `Nuit d'hôtel` ou un `Mega Jackpot` est actif) pour éviter tout arbitrage. Limite de **3 tours maximum par client et par jour** (ou 1 tour bonus offert à l'entrée).
* **Indice de Générosité (calculé sur le RTP réel des 12 segments, lots au coût réel) & Influence client :**
  * **< 75 % (Arnaque) :** Validation bloquée ou alerte rouge immédiate ; les clients inspectent la roue visuellement et la boudent (`-1★` rapide en avis).
  * **75 % – 89 % (Standard / Rentable) :** Affluence normale, petit bénéfice direct pour le casino.
  * **90 % – 105 % (Généreuse) :** Produit d'appel (**+30 % à +60 % d'affluence**), neutre ou légèrement déficitaire en cash mais rentabilisée par les ventes croisées (Bar, Hôtel, Boutique).
  * **> 105 % (Méga Promo) :** Affluence **x2**, perte directe garantie sur la roue — utile pour remplir le casino les jours creux (lundi/mardi) ou regagner de la réputation après un incident.

### E. Courses de Chevaux (Derby Mécanique & Grand Derby VIP)
* **Concept :** Jeu de spectacle collectif où plusieurs clients misent et encouragent en même temps **5 chevaux** s'affrontant sur la piste. **100 % automatisé** (aucun croupier requis, mais nécessite un Technicien en cas de panne).

| Modèle | Palier | Prix | Emprise (`32×32`) | Places | Mises min / max | Entretien |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| **Derby Mécanique Rétro** *(table ovale à rails)* | **2 ★** | **8 500 €** | **`4×3` tuiles** | **6 joueurs** | 5 € – 250 € | **100 €/mois** |
| **Grand Derby VIP** *(mur d'écrans HD + fauteuils cuir)* | **4 ★** *(Salle VIP)* | **32 000 €** | **`5×3` tuiles** | **8 joueurs** | 100 € – 10 000 € | **220 €/mois** |

* **Déroulement, Cadence & Cotes :**
  * **Cadence :** **15 courses par heure en jeu** (1 course toutes les 4 minutes : phase de mise puis course animée en pixel art).
  * **Cotes dynamiques (5 chevaux) :** 1 Favori (**`x2`**), 2 Challengers (**`x4`** et **`x6`**), 1 Outsider (**`x10`**) et 1 Toccard (**`x20`**).
  * **Réglage de la commission (Avantage Maison) :** **11 %** par défaut (RTP **89 %**), réglable entre **8 %** (attire du monde) et **15 %** (au-delà de `13 %`, les clients jugent les cotes « radines » et leur frustration grimpe plus vite).
* **Effet spectacle, Fiabilité & Synergies :**
  * **Aimant social & Consommation croisée :** Pendant chaque course, les passants s'arrêtent brièvement pour regarder (icônes d'encouragement), attirant *Curieux* et *Habitués* sur la course suivante. Placé près du **Bar**, il pousse les clients *Euphoriques* (1–2 verres) à miser davantage sur les outsiders.
  * **Synergie Thème :** Le *Derby Mécanique Rétro* s'intègre au style **Rétro Vegas** ; le *Grand Derby VIP* aux styles **Classique Chic** ou **Cyber-Néon**.
  * **Fiabilité :** **1,2 %** de risque de panne toutes les 10 courses sur le *Derby Mécanique* ; **0,3 %** sur le *Grand Derby VIP*.
  * **Bonus joueur :** En mode Avatar, le joueur peut consulter les cotes en direct et **poser un pari personnel** (limité à 1 fois par jour) pour suivre la course avec ses clients.

## 5. La Salle VIP (Endgame, Luxe & Haut Risque)

Pièce séparée par un cordon velours et gardée par un **Agent de sécurité dédié (videur)**. Seuil d'accès configurable (budget min. 5 000 €, tenue Boutique de Luxe ou Suite Hôtel). Coût d'aménagement initial : **20 000 €** (hors tables et machines).

| Élément | Salle Classique | Salle VIP |
| :--- | :--- | :--- |
| **Coût des machines/tables** | 350 € – 10 000 € | 15 000 € – 50 000 € |
| **Mise minimale** | 1 € – 50 € | 250 € – 2 000 € |
| **Mise maximale** | 100 € – 500 € | 10 000 € – 50 000 € |
| **Exigence propreté/service** | Normale | Extrême |

* **Tables de la Salle VIP (Chapitre 3) :**

| Jeu | Prix d'achat | Places | Cadence | Mises min / max | Entretien mensuel |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **Blackjack VIP (Acajou & Or)** | **18 000 €** | **4 joueurs** | **28 mains/h** | 250 € – 25 000 € *(50 000 € si Maître)* | **160 €/mois** |
| **Poker High-Stakes VIP** | **28 000 €** | **6 joueurs** | **18 mains/h** | 500 € – 50 000 € *(rake 5–10 %)* | **180 €/mois** |
| **Roulette Royale VIP** | **40 000 €** | **6 joueurs** | **20 tours/h** | 250 € – 50 000 € *(avantage 2,7 %)* | **200 €/mois** |

* **Croupiers VIP :** Débutant (~80 €/jour) bridé à 200 € max ; Croupier Maître/VIP (400–800 €/jour) débloque 25 000 €+, distribue plus vite, détecte les compteurs de cartes et calme les flambeurs.
* **Risque de trésorerie :** Une série gagnante d'un milliardaire peut vider la banque si le fonds de roulement est trop faible.

## 6. Agrandissement, Customisation & Extensions

### Paliers de déblocage, Parcelles & Zonage
* **Paliers de déblocage exacts par étoile :**
  * **0 ★ (Départ — Le Taudis) :** Salle `16×12` tuiles, Slots T1, Caisse.
  * **1 ★ :** Extension 1 (**5 000 €**, passe à `24×12` tuiles), Slots T2, Bar, Roue du Casino, Croupier Classique & Blackjack, mise min `1 €`.
  * **2 ★ :** Extension 2 (**12 000 €**, passe à `24×18` tuiles), Poker, Roulette, *Derby Mécanique Rétro*, Hôtel Standard, Caméras de surveillance, Slots T3.
  * **3 ★ :** Extension 3 (**25 000 €**, passe à `32×24` tuiles), Restaurant, Boutique de Luxe, Hôtel Confort & Spa.
  * **4 ★ :** Salle VIP (**20 000 €**), Slots T4, Tables VIP, *Grand Derby VIP*, Suites Royales & Navette Limousine.
* **Ailes dédiées & Zonage libre :** Construction ou aménagement des zones spécialisées (Hôtel, Salle VIP isolée, Parvis/Parking limousine) et pose de cloisons, arches et cordons velours pour organiser les ambiances. Chaque extension augmente le loyer et la facture électrique.

### Emprise au sol exacte sur la grille (`32×32 px`)
* **Slots T1–T3 :** `1×1` tuile *(+ 1 case libre devant pour le joueur)*.
* **Bornes géantes T4 (*Wheel of Destiny*, *Jackpot Progressif*) :** `2×1` tuiles.
* **Tables Blackjack / Poker :** `3×2` tuiles ; **Roulette :** `4×2` tuiles ; **Derby Mécanique Rétro :** `4×3` tuiles ; **Grand Derby VIP :** `5×3` tuiles.
* **Roue du Casino :** `2×2` tuiles ; **Poste de sécurité :** `2×1` tuiles.
* **Caisse / Réception Hôtel :** `3×1` tuiles *(+ zone de file devant)*.
* **Bar :** `4×2` tuiles ; **Restaurant :** `6×4` tuiles ; **Boutique de Luxe :** `4×3` tuiles.
* **Décorations :** Plante / Poubelle / Colonne / Statue = `1×1` tuile ; Fontaine / Aquarium / Piano / Salon lounge = `2×2` tuiles.

### Customisation du Casino & Catalogue Déco (~25 éléments)
* **Revêtements (Sols & Murs) :**
  * *Sols :* Béton fissuré (départ) → moquette rétro / damier (**20 €/tuile**), parquet sombre (**35 €/tuile**), marbre noir & or VIP (**75 €/tuile**).
  * *Murs & Façade :* Brique abîmée → papier peint velours (**15 €/tuile murale**), boiseries acajou (**30 €/tuile murale**), panneaux néon (**45 €/tuile murale**). Enseigne néon personnalisée (*C_S_NO* → nom, couleur, animation) : **800 €**.
* **Éclairage (`PointLight2D`) :** Ampoules nues clignotantes au départ, puis néons cyan/magenta (**150 €**), appliques dorées (**250 €**), lustre en cristal (**1 200 €**).
* **Déco fonctionnelle & Séparateurs de zones :**
  * *Fonctionnel :* Panneau directionnel (**80 €**, fluidifie les déplacements), Poubelle design / Cendrier (**120 €**, réduit de **40 %** la salissure dans un rayon de 4 tuiles).
  * *Séparateurs :* Cordons velours (**100 €**), Cloisons vitrées / paravents (**200 €**), Arches d'entrée de zone (**500 €**).
* **Déco Prestige commune & Détails muraux (max 3 exemplaires comptabilisés par objet et par salle) :**
  * *Murs :* Affiche vintage Las Vegas (**120 €**, `+4 pts`), Tableau / cadre doré (**180 €**, `+5 pts`), Miroir Art Déco (**250 €**, `+8 pts`).
  * *Sols :* Plante en pot (**150 €**, `+5 pts`), Tapis rouge par bande de 3 tuiles (**200 €**, `+5 pts`), Statue (**600 €**, `+15 pts`), Fontaine (**1 800 €**, `+35 pts`), Aquarium géant (**3 500 €**, `+50 pts`).
* **Objets signature par Thème (2 par style — synergie à 70 % de salle = `+100 pts` + bonus passif) :**
  * **Rétro Vegas :** Enseigne Flèche / Cactus Néon (**350 €**, `+10 pts`) ; Voiture de collection / Jukebox décoratif (**2 200 €**, `+40 pts`).
  * **Palace Art Déco :** Colonne marbre & or (**400 €**, `+12 pts`) ; Piano à queue jouant en fond (**3 000 €**, `+45 pts`, ralentit la frustration à proximité).
  * **Cyber-Néon :** Hologramme / Borne d'affichage Jackpot géante (**900 €**, `+20 pts`, affiche les gros gains en direct) ; Panneau LED animé / Arbre néon (**1 500 €**, `+30 pts`).
  * **Classique Chic :** Vitrine de trophées / Horloge monumentale (**750 €**, `+18 pts`) ; Cheminée / Salon lounge cuir (**1 100 €**, `+25 pts`, permet aux clients fatigués de se poser brièvement).
* **Calcul du Score de Prestige (`0` → `1 000+ pts`, alimente les 15 % « Sécurité & Prestige » et l'attractivité VIP) :**
  * **Architecture & Enseigne (`0 à 150 pts`) :** Béton/enseigne cassée (`0`), moquette/papier peint (`+60`), marbre/boiseries/néon personnalisé (`+150`).
  * **Décoration (`0 à 250 pts`) :** Somme des objets Prestige (plafonnée à 3 exemplaires/type/salle).
  * **Bonus de Thème (`+100 pts` + bonus passif exact si > 70 % d'une salle partage un même style) :**
    * **Rétro Vegas :** **`+15 %`** d'attractivité sur les *Curieux* et *Habitués*.
    * **Palace Art Déco :** **`+15 %`** de dépenses au Bar et au Restaurant dans cette salle/zone.
    * **Cyber-Néon :** Montée de frustration sur les machines à sous réduite de **`-15 %`**.
    * **Classique Chic :** **`+15 %`** d'attractivité sur les *Voyageurs d'affaires* et *VIP*.
  * **Infrastructures (`0 à 450 pts`) :** Restaurant Étoilé (`+120`), Boutique de Luxe (`+100`), Salle VIP ouverte (`+150`), Suites Royales (`+40 pts/suite`).
  * **Rayonnement Boutique (dynamique) :** **`+2 pts`** par client présent en salle portant une tenue ou un bijou acheté à la Boutique.
  * **Seuils d'attractivité :** **300 pts** débloque l'arrivée naturelle des premiers Flambeurs ; **650+ pts** attire des milliardaires sans nécessiter la Navette Limousine.

### Équipements, Capacités & Coûts des Infrastructures
* **Rénovations & Sécurité :**
  * Remise en état initiale (enseigne + moquette + toiture) **1 500 €** ; Salle de Pause **1 200 €** ; Poste de vidéosurveillance **1 500 €** (`2×1` tuiles) + **600 € / caméra**.
  * **Portée & efficacité des caméras :** Chaque caméra couvre un **rayon circulaire de 6 tuiles** (visualisé en bleu transparent en mode Construction). Détection automatique des tricheurs en moins de 10 min en jeu : **65 %** dans le champ d'une caméra seule, **95 %** avec Caméra + Agent de sécurité ou Croupier Maître (`0 %` sans équipement, repérage manuel uniquement).
* **Hôtel (Fatigue) :**
  * **Représentation 2D :** Un **escalier / ascenseur** placé contre le mur nord permet aux clients hébergés de disparaître pour dormir (`03h30 → 09h30`) ; le joueur gère les chambres, tarifs et services via un **panneau UI dédié** sans changement de carte (un second étage entièrement visitable pourra être envisagé dans une évolution future).
  * **Chambres, Capacité & Coûts :**
    * *Standard (80 €/nuit) :* **4 chambres** de base pour **10 000 €** (extensible à 8 chambres à 2 500 €/chambre).
    * *Confort (180 €/nuit) :* **4 chambres** pour **18 000 €** (4 500 €/chambre).
    * *Suite Royale (600 €/nuit) :* **2 suites** pour **24 000 €** (12 000 €/suite).
  * **Services déblocables :** Petit-déjeuner (`+20 €`), **Room Service** (`+45 €`, disponible dès l'Hôtel Confort : commandé automatiquement la nuit par **30 %** des clients hébergés ayant `Faim ≥ 50 %`, rapporte **+45 € net** et remet la Faim à `0 %`), Spa & Sauna (installation **7 000 €**, tarif **+90 €**, remet la colère à 0 %), Navette Limousine (installation **15 000 €**, tarif **+200 €**, 1 à 3 VIP garantis/jour).
  * **Durée de séjour :** Les clients hébergés restent **1 à 3 nuits** en semaine, avec un **check-out forcé le dimanche** pour tous les clients restants avant le bilan de fin de mois.
  * **Éligibilité & Budget séparé :** Le budget affiché pour chaque profil correspond uniquement à son **budget jeu** ; l'hébergement est payé à part. Les **Curieux** (50–150 €) ne réservent jamais à l'hôtel, qui est réservé aux **Habitués**, **Voyageurs d'affaires** et **VIP**.
  * **Rythme du lendemain :** À la fermeture du casino (`03h30`), les clients hébergés montent dormir ; ils redescendent automatiquement dès l'ouverture (`09h30`), en consommant éventuellement le petit-déjeuner (+20 €), ce qui alimente l'affluence matinale.
* **Bar & Restaurant (Soif & Faim) :**
  * *Bar (**3 000 €**, `4×2` tuiles) :* **6 places** au comptoir (1 barman). Sodas (**15 €**) → cocktails (**80 €**), **marge nette 75 %**. 1–2 verres = Euphorique (`+20 %` mises), 3+ verres = Ivre (risque de casse).
  * *Restaurant (**8 000 €** Bistrot → **+12 000 €** Étoilé, `6×4` tuiles) :* **12 couverts** (4 tables, 1 cuisinier). Bistrot : plat à **45 €** (marge nette **65 %**) ; Étoilé : menu à **140 €** (marge nette **70 %**), remet la faim à 100 % + bonus **+15 %** sur la note finale.
* **Boutique de Luxe (**6 000 €**, `4×3` tuiles — Prestige) :** **3 clients simultanés** (1 vendeur). Costumes, robes, montres, bijoux (**400 € – 5 000 €**, **marge nette 50 %**, soit **200 € à 2 500 €** de bénéfice pur par vente ; choix de l'article indexé sur le profil : `400 €` pour les Habitués, `1 500 € – 5 000 €` pour les VIP). Le PNJ change de sprite et augmente le Score de Prestige du casino.

## 7. IA des Clients : Affluence, Besoins, Parcours, Frustration & Évaluations

### Courbe d'affluence par palier d'étoiles (jour normal, hors bonus)
Base journalière avant modificateurs (lundi/mardi `-30 %`, vendredi/samedi `+60 % à +100 %` dès 5 machines, Roue `+30 % à x2`, saisons) :

| Palier | Clients / jour (base) | Pic simultané en salle | Rôle dans le gameplay |
| :--- | :--- | :--- | :--- |
| **0 ★ – 1 ★** *(Taudis)* | **20 – 30 clients** | **8 – 12 clients** | Gérable seul au début ; l'agent d'entretien devient vital dès 10+ clients. |
| **2 ★** *(Petit Club)* | **35 – 50 clients** | **15 – 20 clients** | Justifie 10 slots, 1 table, le Bar et le 1er vigile. |
| **3 ★** *(Établissement)* | **65 – 90 clients** | **25 – 35 clients** | Passage obligatoire aux **2 shifts** et ouverture de l'Hôtel. |
| **4 ★** *(Complexe)* | **100 – 140 clients** | **40 – 55 clients** | Alimente le Restaurant, la Boutique et la Salle VIP. |
| **5 ★** *(Empire)* | **150 – 200 clients** | **60 – 80 clients** | Plafond fluide sous Godot 2D ; les gros week-ends/Réveillon poussent jusqu'à ~100 simultanés. |

### Timers des besoins, Salissure & Boucle de jeu (`State Machine`)
* **Besoins clients (`Soif`, `Faim`, `Fatigue`) :**
  * *Valeurs à l'arrivée :* aléatoires entre **`0 %` et `25 %`**.
  * *Vitesse de progression (v19) :* **Soif `+20 %/h`** en jeu, **Faim `+16 %/h`**, **Fatigue `+8 %/h`** (accélérée à **`+14 %/h`** après `00h00`). Avec la sortie à 2 h de jeu, une Soif/Faim à `40 %` est atteinte après ~1,5 à 2 h : le Bar et le Restaurant sont réellement fréquentés. **[à tester]**
* **Salissure :** Chaque client a **5 % de chance par heure en jeu** de laisser un déchet/verre au sol (réduit de **40 %** dans un rayon de 4 tuiles autour d'une poubelle/cendrier).
* **State Machine :** `ARRIVÉE` → `CHANGE` → `DÉCISION` → `JEU` → `SERVICE` → `INCIDENT` (si Frustration = 100 %) → `CASH-OUT` → `AVIS & DÉPART`.
* **Boucle de jeu sur Slot & Condition d'arrêt (`CASH-OUT`) :**
  * **Cadence & Mise :** **2,4 secondes réelles par tour** (`2,4 minutes en jeu` à `x1`, soit **25 tours/heure** en jeu) sur machine à sous. Le client mise entre **2 % et 5 %** de son budget jeu actuel, borné par la mise min/max de la machine.
  * **Condition d'arrêt (`CASH-OUT`) (v19) :** Le client quitte le jeu et passe en `CASH-OUT` dès que son budget tombe sous la mise minimale (*ruine*), s'il atteint **`×1,8` son budget de départ** (sécurisation des gains), ou après **2 heures de jeu cumulées** sans gros gain (`×10` ou plus) — le temps passé au Bar, au Restaurant ou en attente ne compte pas — et au plus tard à l'heure de vidage forcé `04h15`.
* **Arbre de priorité dans l'état `DÉCISION` :**
  1. Si **Fatigue ≥ 80 %** et chambre réservée → monter à l'Hôtel (ou quitter si non-hébergé).
  2. Si **Faim ≥ 40 %** → aller au Restaurant (s'il est ouvert).
  3. Si **Soif ≥ 40 %** → aller au Bar (si ouvert).
  4. Sinon → chercher le jeu libre le plus attractif compatible avec son **budget jeu** (*Habitués* vers machines à faible frustration comme *Ocean Pearl* ou Blackjack ; *VIP* vers Salle VIP ou bornes T4).
  5. Entre deux sessions de jeu : **15 % de chance** de passer à la **Boutique de Luxe** si le budget restant le permet.
* **Machine libre introuvable (v19) :** le client **attend debout** près des machines. Aucune pénalité pendant **20 min de jeu** (= 20 s réelles à `x1`), puis `+1 %` de frustration toutes les 5 min de jeu ; au bout de **45 min de jeu** il part et laisse un avis **-1 ★ sur Personnel & Services**. Les machines sont le goulot du Chapitre 1 : avec 3 machines, ~28 % des arrivées repartent sans jouer.
* **Tolérance des files d'attente (Caisse, Bar, Réception) :**
  * **0 à 20 s :** Attente normale, aucune pénalité.
  * **20 à 45 s :** Icône d'impatience au-dessus du client (`+1 %` de frustration toutes les 5 s).
  * **> 45 s (ou file > 5 personnes) :** Le client quitte la file (retourne jouer ou part si c'était au Bar ; encaisse quand même si c'était en `CASH-OUT`, mais laisse un **avis négatif -1★ sur Personnel & Services**).
* **Profils, Budgets jeu & Répartition du spawner par palier d'étoiles :**
  * *Budgets jeu :* **Curieux** (`50 – 150 €`), **Habitué** (`200 – 600 €`), **Mauvais Perdant** (`150 – 500 €`), **Voyageur d'affaires** (`500 – 1 500 €`), **Flambeur / VIP** (`2 000 – 50 000 €`).
  * *Répartition 0–1 ★ :* `75 %` Curieux, `20 %` Habitués, `5 %` Mauvais Perdants.
  * *Répartition 2–3 ★ :* `45 %` Curieux, `30 %` Habitués, `15 %` Voyageurs d'affaires, `10 %` Mauvais Perdants *(+ premiers Flambeurs dès `300 pts` de Prestige)*.
  * *Répartition 4–5 ★ :* `25 %` Curieux, `30 %` Habitués, `20 %` Voyageurs d'affaires, `10 %` Mauvais Perdants, `15 %` VIP / Milliardaires.

### Formule de la Frustration (`0 %` → `100 %`)
* **Hausses :** `+3 %` par tour perdu (v19, était `+4 %` ; `+1 %` sur *Ocean Pearl*, `+2 %` par course perdue sur le *Derby*) ; chaque `-1 point` sous le RTP de base (ou commission Derby `> 13 %`) ajoute `+1 %` de frustration par perte (v19, était `+1,5 %`) — et `< 85 %` de RTP déclenche l'avis 1★ *« Casino truqué »* ; mise min > 10 % du budget jeu = hausses de frustration **x1,5** ; attente en file > 20 s (`+1 %` toutes les 5 s) ; proximité d'une flaque/saleté (`+3 %/min`) ; panne en pleine partie (`+15 %`). Le profil *Mauvais Perdant* subit **x1,8** sur toutes les hausses.
* **Baisses :** Gains (`-10 %` à `-30 %` selon le multiplicateur, ou `-25 %` sur un outsider `x10`/`x20` au Derby ; un gain `x1` est neutre), Bar 1–2 verres (`-15 %`), Restaurant (`-25 %`), Spa & Sauna (remise à `0 %`), dialogue apaisant manuel du joueur (`-20 %`) ou apaisement passif d'un Croupier Maître (`-35 %`).
* **Pourquoi +3 % :** la frustration est une marche aléatoire presque sans dérive (baisses par les gains ≈ hausses par les pertes autour de +4,8 %). Tout réglage proche de ce point bascule d'un seul coup : +3 % → 2 % de clients ≥ 85 %, +4 % → 8 %, +6 % → 47 %. **[à retester au prototype : la table de gains de la simu est une hypothèse]**
* **Geste commercial (*Comps* en jetons promotionnels) :** Le joueur peut offrir des jetons pour calmer instantanément un client (`-40 %` de frustration), avec 3 garde-fous : jetons **non encaissables immédiatement** (doivent être misés), montant indexé sur le profil (**15–50 €** pour Curieux/Habitué, **250–1 000 €** pour VIP) et limite de **1 seul geste par client et par visite**.
* **Seuils :** `85 %+` = alerte rouge vibrante ; `100 %` = passage immédiat en `INCIDENT`.

### Impact exact des Incidents & Calcul de la Note client (`AVIS & DÉPART`)
* **Incidents clients (Vandalisme à `100 %` de frustration / Clients ivres `3+` verres) :**
  * **Coût & durée de réparation :** La machine ou table ciblée passe `HORS_SERVICE`. La réparation coûte **50 € – 150 €** (T1–T2) ou **200 € – 500 €** (T3–T4) en pièces détachées (**0 €** si le joueur la répare via le mini-jeu). Un Technicien met **4 à 8 secondes** selon son niveau.
  * **Effet sur les voisins :** Tous les clients dans un rayon de **3 tuiles** subissent **`+10 %` de frustration** instantanée (et interrompent leur partie en cas de bagarre).
  * **Expulsion :** Un Agent de sécurité (Patrouille) intercepte et escorte le fauteur de troubles vers la sortie en **3 secondes** (contre **6 secondes** pour le joueur sans vigile). Le client expulsé laisse un avis **1★** sur *Sécurité & Prestige*.
* **Tricheurs :** Détectés par caméras, vigiles ou Croupiers Maîtres (ou clic manuel du joueur).
* **Événements aléatoires (hors rival) :** **1 événement tous les 3 à 5 jours** (jamais deux le même soir) — panne de courant sectorielle (**200 €** de réparation ou intervention manuelle au disjoncteur), bus de touristes (`+15` Curieux d'un coup), fuite d'eau majeure un soir de pluie.
* **Calcul exact de la Note sur 5 étoiles (moyenne glissante des 50 derniers avis) :**
  * *Départ au Chapitre 1 :* Le casino démarre à **`0,5 ★`** (avec 10 avis initiaux *« Taudis délabré »* qui s'effacent au fil des premiers clients satisfaits). Le palier **« 5 étoiles »** est atteint dès **`4,3 ★`** de moyenne (v19, était `4,6` : avec un Plaisir ≈ 4,1 pondéré à 30 %, 4,6 exigeait un sans-faute sur les trois autres critères).
  * **Propreté & Entretien (30 %) :** Part à `5★`, perd `-0,5★` par flaque/déchet croisé dans le champ de vision (plancher `1★`).
  * **Plaisir & Équité (30 %) :** Indexé sur la frustration max atteinte (`< 30 %` = `5★`, `30–60 %` = `4★`, `60–84 %` = `3★`, `85 %+` = `2★`, incident = `1★`, RTP `< 85 %` = `1★` forcé). **Un client ruiné (budget épuisé) est plafonné à `3★`** (v19).
  * **Personnel & Services (25 %) :** Part à `5★`, perd `-1★` par attente `> 45 s` en file (ou `> 45 min` sans machine libre), ou `-1★` si servi par un employé *Désagréable* (épuisé).
  * **Sécurité & Prestige (15 %) :** Indexé sur le Score de Prestige (**`0` à `800 pts`** convertis sur `5★`, plafonné à 800 pts pour rester cohérent avec *Le Vance Palace*), avec `-1★` si témoin d'un incident violent à proximité.

## 8. Gestion du Personnel, Recrutement & Roulements (Shifts)

* **Énergie (`10 à 12h` d'autonomie) :** Un employé tient un shift complet de `9h` sans s'épuiser ; la fatigue ne sanctionne que l'absence de rotation ou la fermeture tardive à `05h00` (épuisé = `-50 %` vitesse + trait *Désagréable*).
* **Solutions :** Salle de Pause (**`+40 %` d'énergie en 20 minutes en jeu**) et/ou Roulements (*Équipe Jour* `09h30–18h30`, *Équipe Nuit* `18h30–03h30`).
* **Recrutement & Formation (3 niveaux de compétence) :**
  * **Pool quotidien & Coût d'embauche :** **3 à 5 candidats** disponibles chaque jour avec niveau (`1` à `3`) et **1 trait aléatoire** (ex. *Rapide* `+15 %` vitesse, *Œil de lynx* `+20 %` détection tricheurs, *Souriant* `-10 %` frustration clients, ou défaut comme *Lent* / *Fatigable*). **Coût d'embauche = `1,5 × salaire journalier`** du candidat (ex. `120 €` pour un Caissier Niveau 1 à `80 €/j`, majoré si Niveau 2 ou 3).
  * **Formation (Lundi & Mardi) :** Envoyer un employé en formation coûte **150 € à 400 €** (indisponible 1 journée) et augmente son niveau :
    * **Niveau 1 (Débutant) :** Salaire de base (`100 %`), vitesse `100 %`, Croupier bridé à **200 €** de mise max.
    * **Niveau 2 (Confirmé) :** Salaire **`+20 %`**, vitesse **`+20 %`**, Croupier débloqué jusqu'à **1 000 €** de mise (`+2 %` d'avantage maison au Blackjack).
    * **Niveau 3 (Expert) :** Salaire **`+50 %`** du tarif de base (ou palier spécifique `400–800 €/j` pour le Croupier Maître VIP), vitesse **`+40 %`**, perte d'énergie réduite de **`-20 %`** et détection passive des tricheurs.
* **Grille salariale de base — Niveau 1 (shift de 9h, +25 % en fermeture tardive 05h00) :**

| Rôle | Salaire / jour (shift 9h) | Équivalent horaire | Remarques |
| :--- | :--- | :--- | :--- |
| **Agent d'entretien** | **65 €** | ~7 €/h | Indispensable dès 10+ clients pour éviter la perte d'étoiles. |
| **Caissier** | **80 €** | ~9 €/h | **Premier recrutement du Chapitre 1** (libère le joueur de la caisse). |
| **Barman** | **80 €** | ~9 €/h | Rapidement rentabilisé par la marge sur les cocktails. |
| **Réceptionniste** | **80 €** | ~9 €/h | Obligatoire dès l'ouverture de l'Hôtel. |
| **Vendeur Boutique** | **85 €** | ~9,50 €/h | Marges élevées (200–2 500 € par vente). |
| **Croupier (Classique)** | **80 €** | ~9 €/h | Bridé à 200 € de mise max en débutant. |
| **Technicien** | **100 €** | ~11 €/h | **Conseillé dès 5 machines** (au Chapitre 1, le joueur répare lui-même : net 399 → 292 €/jour avec technicien, aucun gain mesuré). |
| **Agent de sécurité (Patrouille)** | **110 €** | ~12 €/h | Gère bagarres, vandales et tricheurs en salle classique. |
| **Cuisinier** | **110 € → 160 €** | ~12–18 €/h | Évolue selon le niveau du Restaurant (Bistrot → Étoilé). |
| **Videur VIP** | **200 €** | ~22 €/h | Affecté au cordon velours de la Salle VIP. |
| **Croupier Maître / VIP** | **400 – 800 €** | ~45–89 €/h | Débloque 25 000 €+, détecte les compteurs de cartes, calme les VIP. |

## 9. Direction Artistique, Animations en Direct, Son & Lisibilité

* **Présence physique & Jeu en direct (zéro abstraction sur `32×32 px`) :**
  * **Machines à sous :** Le client se déplace jusqu'à la case libre devant la borne, s'y arrête face à l'écran (ou sur un tabouret) et joue son animation en boucle durant toute sa session.
  * **Jeux de table :** Le croupier est posté derrière le tapis avec une animation de distribution (cartes ou lancer de bille), tandis que les joueurs occupent visuellement les **4 à 6 chaises** autour de la table avec de petits tas de jetons visibles.
* **Les 4 états visuels d'une machine à sous :**
  1. *Libre (`Idle`) :* Écran allumé en veille, néons doux.
  2. *En cours de jeu (`Active`) :* Bandes de couleurs qui défilent à l'écran, néons qui clignotent au rythme du tour de 2,4 secondes et micro-animation du client (appui bouton / levier).
  3. *Gain / Jackpot :* Flash doré sur l'écran + 2–3 pièces qui sautent + petite animation de joie du client (ou tête baissée en cas de perte).
  4. *En panne (`HORS_SERVICE`) :* Écran noir/grésillant, étincelles en boucle et icône de clé à molette au-dessus de la borne.
* **Cycle Jour/Nuit & Saisons :** Lumières 2D/néons la nuit ; extérieur évolutif selon les mois (soleil, pluie/feuilles, neige/guirlandes).
* **Affichage des gains/pertes à 3 niveaux :**
  1. *Micro-feedbacks silencieux (90 %) :* 2–3 pièces dorées / tête baissée.
  2. *Chiffres flottants (événements > 150 € ou cash-out) :* `+250 €` / `-200 €`.
  3. *Alertes prioritaires :* Confettis/halo pour Jackpot ; icône rouge vibrante à 85 %+ de colère.
* **Sound Design & Architecture Audio (Godot 4) :**
  * **Bus Audio :** `Master` → `Music` (crossfade de **2 s** entre les thèmes), `Ambience` (pluie extérieure, brouhaha indexé sur l'affluence, grésillements du Chapitre 1) et `SFX` (bruitages ponctuels).
  * **Ambiance musicale évolutive :**
    * *Prologue (Le Vance Palace) :* Jazz feutré et froid + pluie battante à la sortie.
    * *Chapitre 1 (Le Taudis) :* Silence + grésillements d'ampoules et gouttes d'eau au départ, puis thème minimaliste guitare/lo-fi dès la rénovation initiale.
    * *Chapitre 2 (La Renaissance) :* **Jazz / Lounge** chaleureux en journée (`09h30–19h00`), transition vers **Électro-chic / Synthwave doux** le soir (`19h00–03h30`).
    * *Chapitre 3 (Salle VIP & Duel) :* Thème dédié plus tendu et luxueux lorsque la caméra entre dans la Salle VIP ou pendant les offensives de Victor Vance.
  * **Catalogue des bruitages (SFX) :**
    * *Actions manuelles (Chap. 1) :* Caisse (`cha-ching` + cliquetis jetons / bip d'erreur), Réparation (cliquetis curseur, *ding* zone verte, arc électrique si raté), Ménage (frottement humide `1,5 s`), Dialogue / *Comps* (murmure apaisant / tintement jetons).
    * *Jeux en direct :* Slots (rotation légère, arrêt sec des rouleaux, arpège 8-bit sur gain, **fanfare + pluie de pièces** sur Jackpot / Progressif), Tables (battement de cartes, bille de roulette), Roue (picots qui ralentissent), Derby (cloche de départ, galop synthétique, acclamation).
    * *Construction, Économie & UI :* Pose sur grille (`thud`), rotation (`R`), revente (`50 %`), gros cash-out (`> 150 €`), imprimante de ticket (bilan du dimanche), clics UI.
    * *Alertes & Incidents :* Court-circuit/étincelles (panne), bip discret (`85 %+` colère), choc/verre brisé + sirène courte (vandalisme `100 %`), tampon sec (Inspecteur), *ding* suspect (Tricheur).
  * **Règles anti-cacophonie & Mixage selon la vitesse :**
    * *Plafond de polyphonie :* Max **3 à 4 sons de slots simultanés** et **1 seul son de pas/brouhaha** par groupe de PNJ.
    * *Cooldown par type de SFX :* Minimum **120 ms** avant de rejouer le même bruitage.
    * *Atténuation caméra :* Volume des machines proportionnel à la distance du centre de la caméra ; au dézoom max, seuls les Jackpots et alertes restent audibles.
    * *Vitesse de jeu :* `x1` = mixage normal ; `x2` = pitch `+10 %` sur boucles courtes et cooldown doublé (`250 ms`) ; `x4` = **mute automatique des SFX de routine** (seuls musique, Jackpots et alertes critiques restent audibles) ; `Pause` / `CLOSED_BUILD` = atténuation (`-8 dB`) + filtre passe-bas léger sur la musique, silence sur les SFX de salle.

## 10. Concurrence : *Le Vance Palace* & Offensives de Victor Vance

### Identité du casino rival
* **Le complexe du Prologue :** *Le Vance Palace* est l'établissement de départ où le joueur se fait expulser. Réputation établie à **4,8 ★**, Score de Prestige de référence (**~850 pts**), Salle VIP massive et monopole initial sur les milliardaires de la ville.
* **Point faible :** Un établissement froid, rigide et très cher (mises minimales élevées, zéro tolérance, aucune chaleur humaine) — ce qui permet au casino du joueur, plus chaleureux et personnalisable, de lui prendre des parts de marché dès le Chapitre 2.

### Mécaniques de rivalité active
* **Onglet « Concurrence » (Chapitre 2+) :** Tableau comparatif en direct sur 4 indicateurs : **Note en étoiles**, **Score de Prestige**, **Parts de marché VIP** et **Chiffre d'affaires mensuel**.
* **Vase communicant sur les VIP :** Tant que le joueur reste sous 3★, le *Vance Palace* capte 100 % des gros flambeurs. En dépassant **300 pts puis 650 pts de Prestige**, le joueur lui pique ses clients — cette perte de revenus déclenche ses attaques au Chapitre 3.
* **Duels événementiels :** Lors des grands pics annuels (**Tournoi de Poker d'avril**, **Réveillon de décembre**), un défi comparatif d'affluence ou de CA face au *Vance Palace* offre un bonus de réputation majeur.
* **Les 3 offensives de Victor Vance (Chapitre 3 — Mois 7+, max 1 offensive tous les 4 à 7 jours) :**
  1. **L'Inspecteur Pointilleux :** Costume gris et bloc-notes ; inspecte pendant 4h la propreté, la présence d'au moins 1 vigile et le RTP des machines (`>= 85 %`). *Échec :* amende de **1 000 € à 2 500 €** + `-0,5★` pendant 1 semaine. *Réussite :* label « Établissement Conforme » (`+50 pts` de Prestige pendant 1 mois).
  2. **Les Tricheurs & Compteurs de cartes :** Envoient des signaux discrets (icône œil/carte clignotante) sur les tables ou slots. Repérés par caméras, vigiles, Croupiers Maîtres ou clic manuel du joueur (`Expulser`). Non interceptés, ils siphonent **300 € à 2 000 €/heure**.
  3. **Le VIP Saboteur :** Milliardaire envoyé pour pousser le personnel à bout. Satisfait (Service impeccable + Suite Royale ou Salle VIP) = devient client fidèle et humilie Vance (`+100 pts` de Prestige) ; frustré à `100 %` = scandale dans la presse (`-1★` immédiate).
* **Final de campagne :** Maintenir **5 étoiles (`≥ 4,3 ★`) pendant 1 mois complet (7 jours consécutifs)** en dépassant le Prestige du *Vance Palace* fait déserter ses derniers VIP et permet de racheter ou détrôner son complexe sous la même pluie que dans le Prologue.

## 11. Feuille de Route (0 à 5 Étoiles) & Onboarding

### Checklist d'onboarding (Chapitre 1 — après le Prologue)
1. **Éponger les 3 flaques** laissées par les fuites d'eau du plafond (`E` maintenu 1,5 s).
2. **Réparer la machine en panne** via le mini-jeu de timing (`Espace` / clic).
3. **Tenir la caisse** à l'ouverture des portes (`09h30`) pour changer les premiers jetons.
4. **Boucler la première journée** et lancer une première amélioration en phase de fermeture (rénovation, achat d'une 4e machine ou recrutement du caissier).

### Progression 0 → 5 Étoiles
1. **Taudis (0 → 1 ★) :** Nettoyage, façade, 1 caissier, 4e machine (technicien dès 5 machines).
2. **Petit Club (1 → 2 ★) :** Moquette, 10 slots, 1 Blackjack, Roue personnalisable, 1 vigile, Bar, mises min.
3. **Établissement (2 → 3 ★) :** Poker + Roulette, 2 shifts, Hôtel standard, caméras, rythme semaine/mois.
4. **Complexe (3 → 4 ★) :** Restaurant, Boutique, Spa, Suites, Limousine, Salle VIP.
5. **Empire (4 → 5 ★) :** Croupiers Maîtres, gestion volatilité VIP, Nouvel An, défis de Victor Vance, 5 étoiles (`≥ 4,3 ★`) sur 1 mois complet (7 jours consécutifs) et chute du *Vance Palace*.

## 12. Spécifications Techniques Godot 4, Contrôles, UI/UX & Pipeline

### Paramètres techniques Godot 4 (2D)
* **Tuiles & Résolution (v19) :**
  * **Tuiles de `32×32 px`** (équilibre optimal pour lire les détails des machines, tables et expressions des PNJ en vue 3/4 tout en gardant un pipeline pixel art rapide).
  * **Résolution de référence :** `960×540` (16:9, soit **~30×17 tuiles** visibles). Mise à l'échelle entière : **×2 = 1920×1080**, **×4 = 3840×2160** (mode `viewport` + filtre `Nearest`). `1280×720` est un ×1,33 non entier : bandes noires ou filtre léger, au choix du joueur dans les Options.
  * **Caméra :** le Taudis (`16×12` = 512×384 px) tient entièrement à l'écran. Dès `24×18` (768×576) et `32×24` (1 024×768), la **caméra suit l'avatar** et la vue Gestion se déplace par défilement. **Zoom par paliers entiers ×1 / ×2** (pas de zoom arrière sous ×1, qui casserait le pixel art).
* **Vitesses de déplacement (`32×32 px`) :**
  * **Avatar joueur :** **`120 px/s`** (~3,75 tuiles/s).
  * **Clients :** **`75 px/s`** en vitesse normale, **`105 px/s`** si pressé ou expulsé.
  * **Personnel :** **`85 px/s`** (modifié par les traits et niveaux : `+15 %` *Rapide*, `-50 %` *Épuisé*).
* **Pathfinding dynamique (`AStarGrid2D`) :**
  * Chaque meuble, machine ou cloison posé en mode Construction met à jour instantanément les cases bloquées dans `AStarGrid2D`.
  * **Règle anti-blocage :** Avant de valider un placement, le système vérifie qu'un chemin reste accessible entre l'entrée et la Caisse / les issues (empêche de murer un client ou une machine).
* **Architecture & Autoloads (Singletons GDScript) :**
  * `GameManager` : état global (chapitre, vitesse `Pause`/`x1`/`x2`/`x4`, phase ouverture/fermeture).
  * `TimeManager` : horloge (`1 s = 1 min`), calendrier (`1 semaine = 1 mois`), saisons et événements.
  * `EconomyManager` : trésorerie, *Caisse Temporaire* (jetons), fonds de roulement, bilan mensuel, *Jackpot Progressif*.
  * `PrestigeManager` : note sur 5★ (moyenne glissante des 50 derniers avis), Score de Prestige et suivi du *Vance Palace*.
  * `SaveManager` : sauvegarde JSON ou `Resource` (`.tres`/`.res`) déclenchée automatiquement à chaque phase de fermeture + 3 emplacements manuels ; inclut un champ `save_version` pour migrer proprement les sauvegardes entre deux mises à jour.
  * **Équilibrage :** toutes les valeurs de la simu (`params.json`) sont chargées depuis un fichier de données (JSON ou `Resource`) et non écrites en dur dans les scripts, pour partager les mêmes valeurs entre `sim.py` et le jeu.

### Mapping des Contrôles (Clavier & Souris)
* **Déplacement (Mode Avatar / Caméra libre) :** `ZQSD` (`WASD`) ou Flèches directionnelles.
* **Interaction contextuelle (Caisse, Flaque, Machine, Client) :** `E` ou Clic gauche.
* **Mini-jeu / Pause rapide :** `Espace` (valide la zone verte en réparation ; met en Pause en vue normale).
* **Bascule Avatar ↔ Vue Construction/Gestion :** `Tab`.
* **Mode Construction :** Clic gauche (placer), `R` (pivoter un meuble/machine), Clic droit ou `Échap` (annuler / revendre à 50 % en phase de fermeture).
* **Caméra & Vitesse :** Molette souris (zoom ×1 / ×2 par paliers entiers pour garder le pixel art net), touches `1` / `2` / `3` / `4` (`Pause`, `x1`, `x2`, `x4`).

### Interfaces Clés (UI/UX) & Menu Principal
* **Menu Principal, Modes de Difficulté & Options :**
  * *Accueil :* `Continuer`, `Nouvelle Partie` (avec option sauter le Prologue après la 1ère partie et choix du mode de difficulté), `Charger` (3 emplacements + sauvegarde auto), `Options`, `Quitter`.
  * *3 Modes de difficulté (Nouvelle Partie) :*
    * **Détendu :** Capital de départ `8 000 €`, tolérance des files `+50 %`, pannes et frustration `-25 %`.
    * **Standard (défaut du GDD) :** Paramètres équilibrés de référence (`5 000 €`).
    * **Magnat (Difficile) :** Capital de départ `3 000 €`, salaires et loyers `+20 %`, offensives de Victor Vance plus fréquentes (`3 à 5 jours`).
  * *Options de confort :* Volumes séparés (`Master`, `Musique`, `SFX`), mode d'affichage (`Plein écran` / `Fenêtré sans bordure`), Langue (`FR` / `EN`), `Ralentissement auto (x1)` sur mini-jeux/alertes critiques et `Rappels tutoriel` activables/désactivables.
* **HUD permanent (léger) :**
  * *Haut gauche :* Trésorerie liquide + jauge de *Fonds de roulement* (seuil de sécurité : **`1 500 €`** au Chapitre 1, puis **`max(2 000 €, 3 × mise maximale active)`** ou **`50 %` du *Jackpot Progressif* T4** ; passe à l'orange sous ce seuil et au rouge sous `1× mise max`), Note en étoiles et Score de Prestige.
  * *Haut droite :* Heure, Jour/Mois/Saison, boutons de vitesse (`Pause`, `x1`, `x2`, `x4`).
  * *Bas :* Barre d'outils rapide (`Mode Avatar` / `Construction` / `Personnel` / `Finances & Concurrence` / `Roue`).
* **Écrans modaux essentiels :**
  * **Éditeur de la Roue (12 segments) :** Aperçu visuel, glisser-déposer des lots, affichage en direct de l'**Indice de Générosité (%)**, du prix du ticket indexé et verrouillage automatique à `09h30`.
  * **Planning des Shifts & Recrutement :** Tableau `Équipe Jour (09h30–18h30)` / `Équipe Nuit (18h30–03h30)` avec barre d'énergie, assignation de poste et envoi en formation (Lundi/Mardi).
  * **Bilan mensuel (Dimanche soir) & Onglet Concurrence :** Ticket récapitulatif des recettes (Slots, Tables, Bar, Hôtel, Boutique), des charges (salaires, loyer, électricité, taxes 12 %) et duel face au *Vance Palace*.

### Outils & Pipeline de Production
* **Moteur :** Godot 4 (2D, GDScript — `TileMapLayer`, `YSort`, `PointLight2D`).
* **Code & Architecture :** Claude.
* **Équilibrage :** `sim.py` + `params.json` (Python), à rejouer à chaque changement de valeur du GDD.
* **Sprites :** Génération IA + découpage/retouche dans Aseprite (ou LibreSprite / Piskel).
* **Audio :** jsfxr / ChipTone / Freesound.org + banques musicales.
* **Organisation :** Markdown (Obsidian / Notion) + Git / GitHub.

## 13. Hypothèses & points à tester au prototype

1. **Table de gains des machines** (probabilités par multiplicateur) : inventée, seul le RTP et le plafond `×25` sont dans le GDD. Elle règle toute la sensibilité de la frustration.
2. **Réductions de frustration par gain** (`×2` = -10 %, `×3` = -15 %, `×5` = -20 %, `×10` et plus = -30 %) : hypothèse.
3. **Seuil « Trop cher » à 10 %** du budget jeu : hypothèse.
4. **Besoins Soif / Faim** (+20 %/h et +16 %/h, seuils 40 %) : à confirmer par le ressenti et la fréquentation du Bar/Restaurant.
5. **Délai de réparation du joueur (10 min de jeu)** et rôle réel du caissier : la simu suppose la caisse toujours tenue.
6. **Impact des avis sur l'affluence** : non simulé. C'est pourtant le vrai verrou de progression (étoiles → déblocages).
7. **Avantage net du Jackpot Progressif** après le seed de 5 000 €.
8. **Résolution 960×540** : valider la lisibilité des sprites 32×32 et le confort de la caméra qui suit l'avatar.
