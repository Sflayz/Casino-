# GDD v19 — Module 12. Spécifications Techniques Godot 4, Contrôles, UI/UX & Pipeline

> Extrait du GDD v19 (texte inchangé). Index : `00-index.md`.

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

