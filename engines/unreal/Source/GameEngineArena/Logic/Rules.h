#pragma once

#include <algorithm>
#include <array>
#include <optional>
#include <random>
#include <vector>

/// The rules of Tic Tac Toe, in standard C++ so that they can be tested without the engine.
/// Boards are nine cells in reading order.
namespace Arena
{
	enum class ECell { None, X, O, Draw };

	using FBoard = std::array<ECell, 9>;
	using FLine = std::array<int, 3>;

	struct FOutcome
	{
		/// None while the game goes on.
		ECell Winner = ECell::None;
		std::optional<FLine> Line;
	};

	inline FOutcome GetOutcome(const FBoard& Board)
	{
		static constexpr std::array<FLine, 8> Lines = {{
			{0, 1, 2}, {3, 4, 5}, {6, 7, 8},
			{0, 3, 6}, {1, 4, 7}, {2, 5, 8},
			{0, 4, 8}, {2, 4, 6},
		}};
		for (const FLine& Line : Lines)
		{
			const ECell First = Board[Line[0]];
			if (First != ECell::None && First == Board[Line[1]] && First == Board[Line[2]])
			{
				return {First, Line};
			}
		}
		const bool bHasFreeCell = std::find(Board.begin(), Board.end(), ECell::None) != Board.end();
		return {bHasFreeCell ? ECell::None : ECell::Draw, std::nullopt};
	}

	inline ECell Opponent(ECell Player)
	{
		return Player == ECell::X ? ECell::O : ECell::X;
	}

	/// A random free cell.
	template <typename TGenerator>
	int EasyMove(const FBoard& Board, TGenerator& Generator)
	{
		std::vector<int> Free;
		for (int Cell = 0; Cell < 9; ++Cell)
		{
			if (Board[Cell] == ECell::None)
			{
				Free.push_back(Cell);
			}
		}
		return Free[std::uniform_int_distribution<std::size_t>(0, Free.size() - 1)(Generator)];
	}

	inline int ScoreBoard(FBoard& Cells, ECell Player, int Depth)
	{
		const ECell Winner = GetOutcome(Cells).Winner;
		if (Winner == ECell::Draw)
		{
			return 0;
		}
		if (Winner != ECell::None)
		{
			return Depth - 10;
		}
		int Best = -100;
		for (ECell& Cell : Cells)
		{
			if (Cell != ECell::None)
			{
				continue;
			}
			Cell = Player;
			Best = std::max(Best, -ScoreBoard(Cells, Opponent(Player), Depth + 1));
			Cell = ECell::None;
		}
		return Best;
	}

	/// The best cell: win soon, lose late, and take the lowest cell among equally good ones.
	inline int HardMove(FBoard Cells, ECell Player)
	{
		int Best = -100;
		int Move = -1;
		for (int Cell = 0; Cell < 9; ++Cell)
		{
			if (Cells[Cell] != ECell::None)
			{
				continue;
			}
			Cells[Cell] = Player;
			const int Value = -ScoreBoard(Cells, Opponent(Player), 1);
			Cells[Cell] = ECell::None;
			if (Value > Best)
			{
				Best = Value;
				Move = Cell;
			}
		}
		return Move;
	}
}
