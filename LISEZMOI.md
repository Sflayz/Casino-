# Casino — Le Taudis (prototype v0.1, Godot 4.7)

Ouvrir le dossier dans Godot 4.7 (Importer > project.godot) puis F5.

## Commandes
- ZQSD / flèches : se déplacer
- E : agir — maintenir devant le comptoir (caisse) ou une flaque (éponge) ; appuyer pour réparer ou acheter une machine
- Réparation : arrêter l'aiguille dans la zone verte (E, Espace ou clic)
- P pause, 1 / 2 / 3 vitesse x1 / x2 / x4

## Contenu
- Valeurs du jeu dans params.json (mêmes que la simulation v19)
- tools/ : générateurs Python des sprites, de la police, de l'interface et des sons
- Test auto : godot --headless -- --auto --days=40 --seed=1
