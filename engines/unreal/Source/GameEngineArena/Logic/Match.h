#pragma once

#include "Rules.h"

namespace Arena
{
	enum class EMode { TwoPlayers, Easy, Hard };

	/// One game: whose turn it is and which moves are allowed. X starts, and the computer plays O.
	class FMatch
	{
	public:
		explicit FMatch(EMode InMode) : Mode(InMode) {}

		const FBoard& GetBoard() const { return Board; }
		const FOutcome& GetResult() const { return Result; }
		bool IsOver() const { return Result.Winner != ECell::None; }
		bool IsComputerTurn() const { return Mode != EMode::TwoPlayers && Player == ECell::O && !IsOver(); }

		void Restart() { *this = FMatch(Mode); }

		/// A person's move. Returns false when it is not allowed.
		bool Play(int Cell)
		{
			if (IsOver() || IsComputerTurn() || Cell < 0 || Cell > 8 || Board[Cell] != ECell::None)
			{
				return false;
			}
			Place(Cell);
			return true;
		}

		/// The computer's move. Returns the cell, or -1 when it is not the computer's turn.
		int PlayComputer()
		{
			if (!IsComputerTurn())
			{
				return -1;
			}
			static std::mt19937 Generator{std::random_device{}()};
			const int Cell = Mode == EMode::Easy ? EasyMove(Board, Generator) : HardMove(Board, Player);
			Place(Cell);
			return Cell;
		}

		const char* GetStatus() const
		{
			const bool bAlone = Mode != EMode::TwoPlayers;
			switch (Result.Winner)
			{
			case ECell::Draw: return "Draw";
			case ECell::X: return bAlone ? "You win" : "X wins";
			case ECell::O: return bAlone ? "Computer wins" : "O wins";
			default: break;
			}
			if (Player == ECell::X)
			{
				return bAlone ? "Your turn" : "X's turn";
			}
			return bAlone ? "Computer's turn" : "O's turn";
		}

	private:
		void Place(int Cell)
		{
			Board[Cell] = Player;
			Player = Opponent(Player);
			Result = GetOutcome(Board);
		}

		EMode Mode;
		FBoard Board{};
		ECell Player = ECell::X;
		FOutcome Result;
	};
}
