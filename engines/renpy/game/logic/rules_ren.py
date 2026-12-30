"""renpy
init -20 python:
"""
# The rules of Tic Tac Toe. Boards are lists of nine cells in reading order.
# Ren'Py loads this file as part of the game, and the tests import it as plain Python.

import random

EMPTY, X, O, DRAW = range(4)
LINES = (
    (0, 1, 2), (3, 4, 5), (6, 7, 8),
    (0, 3, 6), (1, 4, 7), (2, 5, 8),
    (0, 4, 8), (2, 4, 6),
)


def outcome(board):
    """The winner (EMPTY while the game goes on) and the winning cells, or None."""
    for line in LINES:
        a, b, c = line
        if board[a] != EMPTY and board[a] == board[b] == board[c]:
            return board[a], line
    return (EMPTY if EMPTY in board else DRAW), None


def opponent(player):
    return O if player == X else X


def easy_move(board):
    """A random free cell."""
    return random.choice([cell for cell in range(9) if board[cell] == EMPTY])


def hard_move(board, player):
    """The best cell: win soon, lose late, and take the lowest among equally good ones."""
    cells = list(board)
    best, move = -100, -1
    for cell in range(9):
        if cells[cell] != EMPTY:
            continue
        cells[cell] = player
        value = -score_board(cells, opponent(player), 1)
        cells[cell] = EMPTY
        if value > best:
            best, move = value, cell
    return move


def score_board(cells, player, depth):
    winner, _line = outcome(cells)
    if winner == DRAW:
        return 0
    if winner != EMPTY:
        return depth - 10
    best = -100
    for cell in range(9):
        if cells[cell] != EMPTY:
            continue
        cells[cell] = player
        best = max(best, -score_board(cells, opponent(player), depth + 1))
        cells[cell] = EMPTY
    return best
