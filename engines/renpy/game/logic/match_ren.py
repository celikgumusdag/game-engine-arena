"""renpy
init -10 python:
"""
# One game: whose turn it is and which moves are allowed. X starts, and the computer plays O.

TWO_PLAYERS, EASY, HARD = "two players", "easy", "hard"


class Match(object):

    def __init__(self, mode):
        self.mode = mode
        self.restart()

    def restart(self):
        self.board = [EMPTY] * 9
        self.player = X
        self.winner = EMPTY
        self.line = None

    def is_over(self):
        return self.winner != EMPTY

    def is_computer_turn(self):
        return self.mode != TWO_PLAYERS and self.player == O and not self.is_over()

    def play(self, cell):
        """A person's move. Returns False when it is not allowed."""
        if self.is_over() or self.is_computer_turn() or not 0 <= cell < 9 or self.board[cell] != EMPTY:
            return False
        self.place(cell)
        return True

    def play_computer(self):
        """The computer's move. Returns the cell, or None when it is not the computer's turn."""
        if not self.is_computer_turn():
            return None
        cell = easy_move(self.board) if self.mode == EASY else hard_move(self.board, self.player)
        self.place(cell)
        return cell

    def place(self, cell):
        self.board[cell] = self.player
        self.player = opponent(self.player)
        self.winner, self.line = outcome(self.board)

    def status(self):
        alone = self.mode != TWO_PLAYERS
        if self.winner == DRAW:
            return "Draw"
        if self.winner == X:
            return "You win" if alone else "X wins"
        if self.winner == O:
            return "Computer wins" if alone else "O wins"
        if self.player == X:
            return "Your turn" if alone else "X's turn"
        return "Computer's turn" if alone else "O's turn"
