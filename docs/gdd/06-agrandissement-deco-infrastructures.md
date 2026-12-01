# GDD v19 — Module 6. Agrandissement, Customisation & Extensions

> Extrait du GDD v19 (texte inchangé). Index : `00-index.md`.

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

