extends Node

var current_turn = Globals.COLORS.BLACK

func switch_turn():
    if current_turn == Globals.COLORS.BLACK:
        current_turn = Globals.COLORS.WHITE
    else:
        current_turn = Globals.COLORS.BLACK

func is_player_turn(color) -> bool:
    return current_turn == color
