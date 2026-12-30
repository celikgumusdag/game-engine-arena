using System;

public enum Mode { TwoPlayers, Easy, Hard }

/// <summary>One game: whose turn it is and which moves are allowed. X starts, and the computer plays O.</summary>
public sealed class Match
{
    readonly Mode mode;
    readonly Random random = new Random();

    public Cell[] Board { get; private set; }
    public Cell Player { get; private set; }
    public Cell Winner { get; private set; }
    public int[] Line { get; private set; }

    public Match(Mode mode)
    {
        this.mode = mode;
        Restart();
    }

    public bool IsOver => Winner != Cell.None;
    public bool IsComputerTurn => mode != Mode.TwoPlayers && Player == Cell.O && !IsOver;

    public string Status
    {
        get
        {
            var alone = mode != Mode.TwoPlayers;
            switch (Winner)
            {
                case Cell.Draw: return "Draw";
                case Cell.X: return alone ? "You win" : "X wins";
                case Cell.O: return alone ? "Computer wins" : "O wins";
            }
            if (Player == Cell.X) return alone ? "Your turn" : "X's turn";
            return alone ? "Computer's turn" : "O's turn";
        }
    }

    public void Restart()
    {
        Board = new Cell[9];
        Player = Cell.X;
        Winner = Cell.None;
        Line = null;
    }

    /// <summary>A person's move. Returns false when it is not allowed.</summary>
    public bool Play(int cell)
    {
        if (IsOver || IsComputerTurn || cell < 0 || cell > 8 || Board[cell] != Cell.None) return false;
        Place(cell);
        return true;
    }

    /// <summary>The computer's move. Returns the cell, or -1 when it is not the computer's turn.</summary>
    public int PlayComputer()
    {
        if (!IsComputerTurn) return -1;
        var cell = mode == Mode.Easy ? Rules.EasyMove(Board, random) : Rules.HardMove(Board, Player);
        Place(cell);
        return cell;
    }

    void Place(int cell)
    {
        Board[cell] = Player;
        Player = Rules.Opponent(Player);
        (Winner, Line) = Rules.Outcome(Board);
    }
}
