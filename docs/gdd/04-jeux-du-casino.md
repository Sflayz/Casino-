# GDD v19 — Module 4. Jeux du Casino, Réglages & Roue Personnalisable

> Extrait du GDD v19 (texte inchangé). Index : `00-index.md`.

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

