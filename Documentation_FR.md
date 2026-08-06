# Documentation Technique : Projet Reversi

## 1. Introduction
Ce projet est une implémentation numérique du jeu de plateau classique **Reversi** (également connu sous le nom d'Othello). Développé avec le moteur de jeu **Godot 4.5**, il met l'accent sur une logique de jeu robuste, une interface utilisateur intuitive et une architecture extensible utilisant GDScript.

## 2. Structure du Projet
L'organisation des fichiers suit les meilleures pratiques de Godot pour assurer la clarté et la maintenabilité :

- **`project.godot`** : Fichier de configuration principal du moteur.
- **`scenes/`** :
    - `game.tscn` : La scène principale regroupant le plateau, l'UI et les gestionnaires.
    - `piece.tscn` : Scène réutilisable pour les jetons de jeu.
    - `pause_menu.tscn` : Interface de pause.
- **`scripts/`** :
    - `game.gd` : Cœur algorithmique du jeu (gestion du plateau, captures, scores).
    - `globals.gd` : Autoload contenant les constantes et enums globaux (Couleurs, Types de joueurs).
    - `turn_manager.gd` : Autoload gérant l'alternance des tours.
- **`assets/`** : Contient les images `black.png` et `white.png`.
- **`audio/`** : Contient `flip.mp3` pour le retournement des pièces.

## 3. Flux de Travail (Workflow)
Le projet utilise une architecture **orientée scène** :
1. **Initialisation** : Au lancement (`_ready`), le script `game.gd` initialise un tableau 2D représentant le plateau de 8x8.
2. **Gestion des Tours** : Le `TurnManager` suit quel joueur doit jouer.
3. **Entrée Utilisateur** : Le clic de souris est converti en coordonnées de grille.
4. **Validation** : Le système vérifie si le coup est valide selon les règles du Reversi (doit capturer au moins un pion adverse).
5. **Mise à jour de l'état** : Les pions capturés sont retournés, le score est recalculé, et le tour passe au joueur suivant.

## 4. Fonctionnement des Classes et Méthodes

### `game.gd`
Ce script est le cerveau du projet. Voici ses méthodes clés :
- `init_board()` : Crée la structure de données initiale (Tableau 2D).
- `is_valid_move(x, y, color)` : Vérifie si une position est jouable.
- `get_flippable_pieces(x, y, color)` : Utilise un algorithme de parcours directionnel (8 directions) pour identifier les pions à capturer.
- `flip_pieces(positions, color)` : Modifie l'état des pions et déclenche l'animation visuelle/sonore.
- `show_hints(color)` : Analyse tout le plateau pour afficher des points d'aide là où les coups sont valides.

### `turn_manager.gd` (Autoload)
- `switch_turn()` : Alterne simplement entre `BLACK` et `WHITE`.
- Permet de centraliser l'état du tour pour qu'il soit accessible par n'importe quelle partie du code.

## 5. Justification des Choix Techniques
- **GDScript** : Choisi pour sa rapidité de développement et son intégration parfaite avec les nœuds Godot.
- **Tableau 2D** : Utilisation d'un tableau imbriqué pour représenter la grille, car c'est la structure la plus performante et simple pour la logique de voisinage du Reversi.
- **Autoloads** : Utilisés pour `Globals` et `TurnManager` afin d'éviter le couplage fort entre scènes et faciliter l'accès aux données persistantes.

## 6. Améliorations Possibles
- **Intelligence Artificielle** : Implémentation d'un algorithme *Minimax* avec élagage *Alpha-Bêta* pour un mode solo.
- **Système de Sauvegarde** : Utiliser `FileAccess` ou une micro-base de données SQLite pour enregistrer les statistiques des joueurs (victoires/défaites).
- **Multijoueur en ligne** : Intégration de Godot High-level Multiplayer pour des parties à distance.
- **Animations avancées** : Transitions de retournement de jetons plus fluides en 2D ou 3D.

## 7. Conclusion
Ce projet constitue une base solide pour un jeu de stratégie. La séparation claire entre la logique (scripts) et la présentation (scènes) permet d'ajouter facilement de nouvelles fonctionnalités comme des modes de jeux spéciaux ou des thèmes graphiques différents.
