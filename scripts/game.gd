extends Node2D

const CELL_SIZE = 60
const BOARD_SIZE = 8 #  pour un plateau de 8 x 8 carreau

var board = []
# A Reversi piece can flip enemies in 8 directions 
# Un jeu Reversi peut retourner les couleurs adverses en 8 directiona
# (left, right, up, down, and all 4 diagonals). 
# gauche, droite, haut, bas, et toutes les 4 diagonales

var DIRECTIONS = [
    Vector2i(-1, -1), Vector2i(0, -1), Vector2i(1, -1),
    Vector2i(-1,  0),                  Vector2i(1,  0),
    Vector2i(-1,  1), Vector2i(0,  1), Vector2i(1,  1)
]

@onready var board_node = $Board
@onready var pieces_node = $Pieces
@onready var black_score_label = $UI/VBoxContainer/BlackScoreLabel
@onready var white_score_label = $UI/VBoxContainer/WhiteScoreLabel
@onready var flip_sound = $FlipSound
@onready var hints_node = $Hints
@onready var turn_box = $UI/TurnBox
@onready var turn_label = $UI/TurnBox/TurnLabel
@onready var pause_menu = $UI/PauseMenu
@onready var menu_button = $UI/MenuButton 
@onready var game_over_overlay = $UI/GameOverOverlay
@onready var result_label = $UI/GameOverOverlay/VBoxContainer/ResultLabel
@onready var score_label = $UI/GameOverOverlay/VBoxContainer/ScoreLabel

func _ready():
    $UI/GameOverOverlay/VBoxContainer/RestartButton.pressed.connect(_on_game_over_restart)
    $UI/GameOverOverlay/VBoxContainer/QuitButton.pressed.connect(_on_game_over_quit)
    menu_button.pressed.connect(pause_menu.toggle)
    init_board()
    center_nodes()
    draw_board()
    setup_starting_position()
    update_score()
    show_hints(TurnManager.current_turn)
    update_turn_label()


# ***** PLATEAU *****
# pour avoir une forme:
# [null, null, null], [null,null, null], ...

func init_board():
    board.clear()
    for x in range(BOARD_SIZE):
        board.append([])
        for y in range(BOARD_SIZE):
            board[x].append(null)

func draw_board():
    for x in range(BOARD_SIZE):
        for y in range(BOARD_SIZE):
            draw_cell(x, y)

# ici pour la couleur du plateau
# et la taille carree 60x60 de chaque cellule
func draw_cell(x, y):
    var rect = ColorRect.new()
    rect.color = Color(0.2, 1, 0.2) if (x + y) % 2 == 0 else Color(0.4, 0.9, 0.5)
    rect.size = Vector2(CELL_SIZE, CELL_SIZE)
    rect.position = Vector2(x * CELL_SIZE, y * CELL_SIZE)
    board_node.add_child(rect)
    
# ici on centre le plateau entiere a n'importe quelle taille de l'ecran de jeu
func center_nodes():
    var board_px = BOARD_SIZE * CELL_SIZE  # 480px
    var viewport = get_viewport_rect().size
    var offset = Vector2(
        (viewport.x - board_px) / 2,
        (viewport.y - board_px) / 2
    )
    board_node.position = offset
    pieces_node.position = offset
    hints_node.position = offset

# ******* PIECES *******
# affecter la valeur de la couleur a celui de l'asset
# et positioner la piece au centre des cellules
func place_piece(x: int, y: int, color):
    var piece = Sprite2D.new()

    if color == Globals.COLORS.BLACK:
        piece.texture = preload("res://assets/black.png")
    else:
        piece.texture = preload("res://assets/white.png")
    piece.centered = true
    piece.position = Vector2(
        x * CELL_SIZE + CELL_SIZE / 2,
        y * CELL_SIZE + CELL_SIZE / 2
    )

    piece.scale = Vector2(0.5, 0.5)

    pieces_node.add_child(piece)
    board[x][y] = color

func setup_starting_position():
    place_piece(3, 3, Globals.COLORS.WHITE)
    place_piece(4, 4, Globals.COLORS.WHITE)
    place_piece(3, 4, Globals.COLORS.BLACK)
    place_piece(4, 3, Globals.COLORS.BLACK)

# ***** SCORE *****

func update_score():
    var black_score = 0
    var white_score = 0

    for x in range(BOARD_SIZE):
        for y in range(BOARD_SIZE):
            if board[x][y] == Globals.COLORS.BLACK:
                black_score += 1
            elif board[x][y] == Globals.COLORS.WHITE:
                white_score += 1

    black_score_label.text = "Black: " + str(black_score)
    white_score_label.text = "White: " + str(white_score)

# ****** INPUT ******

func _input(event):
    if game_over_overlay.visible:
        return
    if event is InputEventMouseButton and event.pressed:
        var offset = board_node.position
        var pos = event.position - offset
        var x = int(pos.x / CELL_SIZE)
        var y = int(pos.y / CELL_SIZE)
        
        var color = TurnManager.current_turn 
        if is_valid_move(x, y, color):
            var to_flip = get_flippable_pieces(x, y,color)
            place_piece(x, y, color)
            flip_pieces(to_flip, color)
            update_score()
            TurnManager.switch_turn()

            # If next player can't play → skip turn
            if not has_valid_move(TurnManager.current_turn):
                TurnManager.switch_turn()
            update_turn_label()
            show_hints(TurnManager.current_turn)
            check_game_over()

# ***** LOGIQUE pour RETOURNER LES PIECES

func get_flippable_pieces(x: int, y: int, color) -> Array:
    var flippable = []
    var opponent = Globals.COLORS.WHITE if color == Globals.COLORS.BLACK else Globals.COLORS.BLACK

    for dir in DIRECTIONS:
        var temp = []
        var cx = x + dir.x
        var cy = y + dir.y

        while is_inside_board(cx, cy) and board[cx][cy] == opponent:
            temp.append(Vector2i(cx, cy))
            cx += dir.x
            cy += dir.y

        if temp.size() > 0 and is_inside_board(cx, cy) and board[cx][cy] == color:
            flippable.append_array(temp)

    return flippable

func is_valid_move(x: int, y: int, color) -> bool:
    if not is_inside_board(x, y):
        return false
    if board[x][y] != null:
        return false
    return get_flippable_pieces(x, y, color).size() > 0

func flip_pieces(positions: Array, color):
    for pos in positions:
        board[pos.x][pos.y] = color
        update_piece_visual(pos.x, pos.y, color)
    if positions.size() > 0:
        flip_sound.play()
        
func update_piece_visual(x: int, y: int, color):
    for child in pieces_node.get_children():
        var expected_pos = Vector2(
            x * CELL_SIZE + CELL_SIZE / 2,
            y * CELL_SIZE + CELL_SIZE / 2
        )
        if child.position == expected_pos:
            if color == Globals.COLORS.BLACK:
                child.texture = preload("res://assets/black.png")
            else:
                child.texture = preload("res://assets/white.png")
            break

# ****** INDICES ******

func show_hints(color):
    clear_hints()
    for x in range(BOARD_SIZE):
        for y in range(BOARD_SIZE):
            if is_valid_move(x, y, color):
                draw_hint(x, y)

func clear_hints():
    for child in hints_node.get_children():
        child.queue_free()

func draw_hint(x: int, y: int):
    var dot = ColorRect.new()
    dot.color = Color(0, 0, 0, 0.35)
    dot.size = Vector2(16, 16)
    dot.position = Vector2(
        x * CELL_SIZE + CELL_SIZE / 2 - 8,
        y * CELL_SIZE + CELL_SIZE / 2 - 8
    )
    hints_node.add_child(dot)

# **** AFFICHAGE DE TOUR ****

func update_turn_label():
    var stylebox = turn_box.get_theme_stylebox("panel").duplicate()
    
    if TurnManager.current_turn == Globals.COLORS.BLACK:
        stylebox.bg_color = Color(0, 0, 0, 1)
        turn_label.add_theme_color_override("font_color", Color(1, 1, 1, 1))
        turn_label.text = "BLACK'S TURN"
    else:
        stylebox.bg_color = Color(1, 1, 1, 1)
        turn_label.add_theme_color_override("font_color", Color(0, 0, 0, 1))
        turn_label.text = "WHITE'S TURN"
    
    turn_box.add_theme_stylebox_override("panel", stylebox)

func is_inside_board(x, y):
    return x >= 0 and x < BOARD_SIZE and y >= 0 and y < BOARD_SIZE


func has_valid_move(color) -> bool:
    for x in range(BOARD_SIZE):
        for y in range(BOARD_SIZE):
            if is_valid_move(x, y, color):
                return true
    return false

func check_game_over():
    var black_can_play = has_valid_move(Globals.COLORS.BLACK)
    var white_can_play = has_valid_move(Globals.COLORS.WHITE)

    if not black_can_play and not white_can_play:
        show_game_over()
        
func _on_game_over_restart():
    pause_menu.on_restart()

func _on_game_over_quit():
    pause_menu.on_quit()
    
func show_game_over():
    
    var black_score = 0
    var white_score = 0

    for x in range(BOARD_SIZE):
        for y in range(BOARD_SIZE):
            if board[x][y] == Globals.COLORS.BLACK:
                black_score += 1
            elif board[x][y] == Globals.COLORS.WHITE:
                white_score += 1

    # Decide winner
    if black_score > white_score:
        result_label.text = "BLACK WINS"
    elif white_score > black_score:
        result_label.text = "WHITE WINS"
    else:
        result_label.text = "DRAW"

    score_label.text = str(black_score) + " - " + str(white_score)

    game_over_overlay.visible = true
    
