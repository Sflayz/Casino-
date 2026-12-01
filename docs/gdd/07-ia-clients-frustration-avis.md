# GDD v19 — Module 7. IA des Clients : Affluence, Besoins, Parcours, Frustration & Évaluations

> Extrait du GDD v19 (texte inchangé). Index : `00-index.md`.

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

