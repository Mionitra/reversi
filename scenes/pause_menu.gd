extends Control

var is_open = false
var current_lang = "FR"

var content = {
    "FR": {
        "instructions_title": "Instructions",
        "close": "✕ Fermer",
        "rules": """[b]Qu'est-ce que le Reversi ?[/b]

Le Reversi (aussi appelé Othello) est un jeu de stratégie pour 2 joueurs, né en Angleterre dans les années 1880. Il se joue sur un plateau de 8x8 cases avec des pions bicolores, noirs d'un côté et blancs de l'autre.

[b]But du jeu[/b]

Avoir plus de pions de sa couleur que l'adversaire à la fin de la partie. La partie se termine quand aucun joueur ne peut plus jouer, généralement quand les 64 cases sont occupées.

[b]Position de départ[/b]

La partie commence avec 4 pions au centre :
  • 2 pions blancs en d4 et e5
  • 2 pions noirs en d5 et e4
Les noirs jouent en premier.

[b]Comment jouer ?[/b]

À chaque tour, vous posez un pion de votre couleur sur une case vide. Ce pion doit obligatoirement encadrer un ou plusieurs pions adverses avec un autre pion de votre couleur déjà placé.

Tous les pions adverses encadrés sont alors retournés et deviennent de votre couleur. On peut encadrer des pions dans les 8 directions.

[b]Passer son tour[/b]

Si vous n'avez aucun coup légal disponible, vous passez votre tour et c'est à l'adversaire de jouer.

[b]Conseils stratégiques[/b]

  • Les coins sont très précieux : un pion dans un coin ne peut jamais être retourné.
  • Évitez les cases adjacentes aux coins.
  • Avoir peu de pions en début de partie limite les options de l'adversaire.
  • Préférez des pions groupés au centre plutôt que dispersés sur les bords.
  • La mobilité est clé : avoir beaucoup de coups possibles vous donne l'avantage."""
    },
    "EN": {
        "instructions_title": "Instructions",
        "close": "✕ Close",
        "rules": """[b]What is Reversi?[/b]

Reversi (also known as Othello) is a 2-player strategy game born in England in the 1880s. It is played on an 8x8 board with dual-colored discs, black on one side and white on the other.

[b]Goal[/b]

Have more discs of your color than your opponent when the game ends. The game ends when neither player can make a legal move, usually when all 64 squares are filled.

[b]Starting position[/b]

The game begins with 4 discs in the center:
  • 2 white discs at d4 and e5
  • 2 black discs at d5 and e4
Black plays first.

[b]How to play?[/b]

On each turn, place a disc on an empty square, sandwiching one or more opponent discs between your new disc and another disc of your color already on the board. All sandwiched discs are flipped to your color. You can sandwich in all 8 directions.

[b]Passing your turn[/b]

If you have no legal moves, you pass your turn and your opponent plays instead.

[b]Strategy tips[/b]

  • Corners are extremely valuable: a disc there can never be flipped.
  • Avoid squares adjacent to corners.
  • Having fewer discs early limits your opponent's options.
  • Keep discs grouped at the center rather than scattered on edges.
  • Mobility is key: having many possible moves gives you the advantage."""
    }
}

# ========================
# READY
# ========================
func _ready():
    hide()
    $VBoxContainer/ResumeButton.pressed.connect(close)
    $VBoxContainer/RestartButton.pressed.connect(on_restart)
    $VBoxContainer/QuitButton.pressed.connect(on_quit)
    $VBoxContainer/InstructionsButton.pressed.connect(on_open_instructions)
    $InstructionsOverlay/Panel/MarginContainer/VBoxContainer/CloseButton.pressed.connect(on_close_instructions)
    $InstructionsOverlay/Panel/MarginContainer/VBoxContainer/TopRow/LangRow/FRButton.pressed.connect(func(): set_lang("FR"))
    $InstructionsOverlay/Panel/MarginContainer/VBoxContainer/TopRow/LangRow/ENButton.pressed.connect(func(): set_lang("EN"))
    refresh_instructions_ui()

# ========================
# LANGUAGE
# ========================
func set_lang(lang: String):
    current_lang = lang
    refresh_instructions_ui()

func refresh_instructions_ui():
    var d = content[current_lang]
    $InstructionsOverlay/Panel/MarginContainer/VBoxContainer/TopRow/TitleLabel.text = d["instructions_title"]
    $InstructionsOverlay/Panel/MarginContainer/VBoxContainer/CloseButton.text = d["close"]
    $InstructionsOverlay/Panel/MarginContainer/VBoxContainer/ScrollContainer/ContentLabel.text = d["rules"]

# ========================
# PAUSE TOGGLE
# ========================
func toggle():
    if is_open:
        close()
    else:
        open()

func open():
    is_open = true
    show()
    get_tree().paused = true

func close():
    is_open = false
    hide()
    $InstructionsOverlay.hide()
    get_tree().paused = false

# ========================
# INSTRUCTIONS
# ========================
func on_open_instructions():
    $InstructionsOverlay.show()

func on_close_instructions():
    $InstructionsOverlay.hide()

# ========================
# BUTTONS
# ========================
func on_restart():
    get_tree().paused = false
    get_tree().reload_current_scene()

func on_quit():
    get_tree().quit()
