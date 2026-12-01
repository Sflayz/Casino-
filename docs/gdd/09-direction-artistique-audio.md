# GDD v19 — Module 9. Direction Artistique, Animations en Direct, Son & Lisibilité

> Extrait du GDD v19 (texte inchangé). Index : `00-index.md`.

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

