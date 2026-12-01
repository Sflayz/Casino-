# GDD v19 — Module 3. Modèle Économique, Jetons & Trésorerie

> Extrait du GDD v19 (texte inchangé). Index : `00-index.md`.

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

