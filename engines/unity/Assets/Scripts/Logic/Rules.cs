using System;
using System.Collections.Generic;

public enum Cell { None, X, O, Draw }

/// <summary>The rules of Tic Tac Toe. Boards are nine cells in reading order.</summary>
public static class Rules
{
    static readonly int[][] Lines =
    {
        new[] { 0, 1, 2 }, new[] { 3, 4, 5 }, new[] { 6, 7, 8 },
        new[] { 0, 3, 6 }, new[] { 1, 4, 7 }, new[] { 2, 5, 8 },
        new[] { 0, 4, 8 }, new[] { 2, 4, 6 },
    };

    /// <summary>The winner is None while the game goes on. The line is null without a winner.</summary>
    public static (Cell Winner, int[] Line) Outcome(Cell[] board)
    {
        foreach (var line in Lines)
        {
            var first = board[line[0]];
            if (first != Cell.None && first == board[line[1]] && first == board[line[2]]) return (first, line);
        }
        return (Array.IndexOf(board, Cell.None) >= 0 ? Cell.None : Cell.Draw, null);
    }

    public static Cell Opponent(Cell player) => player == Cell.X ? Cell.O : Cell.X;

    /// <summary>A random free cell.</summary>
    public static int EasyMove(Cell[] board, Random random)
    {
        var free = new List<int>();
        for (var i = 0; i < 9; i++)
        {
            if (board[i] == Cell.None) free.Add(i);
        }
        return free[random.Next(free.Count)];
    }

    /// <summary>The best cell: win soon, lose late, and take the lowest cell among equally good ones.</summary>
    public static int HardMove(Cell[] board, Cell player)
    {
        var cells = (Cell[])board.Clone();
        var best = int.MinValue;
        var move = -1;
        for (var i = 0; i < 9; i++)
        {
            if (cells[i] != Cell.None) continue;
            cells[i] = player;
            var value = -Score(cells, Opponent(player), 1);
            cells[i] = Cell.None;
            if (value <= best) continue;
            best = value;
            move = i;
        }
        return move;
    }

    static int Score(Cell[] cells, Cell player, int depth)
    {
        var winner = Outcome(cells).Winner;
        if (winner == Cell.Draw) return 0;
        if (winner != Cell.None) return depth - 10;
        var best = int.MinValue;
        for (var i = 0; i < 9; i++)
        {
            if (cells[i] != Cell.None) continue;
            cells[i] = player;
            best = Math.Max(best, -Score(cells, Opponent(player), depth + 1));
            cells[i] = Cell.None;
        }
        return best;
    }
}
