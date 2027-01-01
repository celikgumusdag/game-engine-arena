// Tests the rules without Unreal, from the root of the repository:
//   g++ -std=c++20 -O2 -o engines/unreal/Tests/run engines/unreal/Tests/run.cpp
//   engines/unreal/Tests/run shared/rules-cases.json
#include "../Source/GameEngineArena/Logic/Match.h"
#include "../Source/GameEngineArena/Logic/StressMeter.h"

#include <fstream>
#include <iostream>
#include <regex>
#include <set>
#include <string>

using namespace Arena;

static int Checks = 0;
static int Failures = 0;

template <typename T, typename U>
void Check(const T& Actual, const U& Expected, const std::string& What)
{
	++Checks;
	if (Actual == Expected)
	{
		return;
	}
	++Failures;
	std::cerr << "Failed: " << What << '\n';
}

FBoard ToBoard(const std::string& Text)
{
	FBoard Board;
	std::transform(Text.begin(), Text.end(), Board.begin(), [](char Letter) { return ECell(Letter - '0'); });
	return Board;
}

void Feed(FStressMeter& Meter, double Milliseconds)
{
	double Before = -1;
	while (!Meter.IsDone() && Meter.GetElapsed() > Before)
	{
		Before = Meter.GetElapsed();
		Meter.AddFrame(Milliseconds);
	}
}

int main(int, char** Arguments)
{
	const std::regex Outcome(R"re("board":"(\d+)","winner":(\d),"line":(?:null|\[(\d),(\d),(\d)\]))re");
	const std::regex Hard(R"re("board":"(\d+)","player":(\d),"move":(\d))re");
	std::ifstream File(Arguments[1]);
	int Cases = 0;
	for (std::string Row; std::getline(File, Row);)
	{
		std::smatch Found;
		if (std::regex_search(Row, Found, Outcome))
		{
			const FOutcome Result = GetOutcome(ToBoard(Found[1]));
			Check(int(Result.Winner), std::stoi(Found[2]), "Winner of " + Found[1].str());
			std::optional<FLine> Line;
			if (Found[3].matched)
			{
				Line = FLine{std::stoi(Found[3]), std::stoi(Found[4]), std::stoi(Found[5])};
			}
			Check(Result.Line, Line, "Line of " + Found[1].str());
			++Cases;
		}
		else if (std::regex_search(Row, Found, Hard))
		{
			Check(HardMove(ToBoard(Found[1]), ECell(std::stoi(Found[2]))), std::stoi(Found[3]), "Hard on " + Found[1].str());
			++Cases;
		}
	}
	Check(Cases, 5478 + 4520, "Every shared case was read");

	std::mt19937 Generator(1);
	std::set<int> Seen;
	for (int Try = 0; Try < 200; ++Try)
	{
		Seen.insert(EasyMove(ToBoard("120120120"), Generator));
	}
	Check(Seen, std::set<int>{2, 5, 8}, "Easy uses every free cell and no other");

	FMatch Match(EMode::TwoPlayers);
	Check(Match.Play(0), true, "First move");
	Check(Match.Play(0), false, "Taken cell");
	Check(Match.Play(9), false, "Cell outside the board");
	Check(Match.Play(-1), false, "Negative cell");
	Check(Match.GetBoard(), ToBoard("100000000"), "Refused moves change nothing");
	for (int Cell : {3, 1, 4, 2})
	{
		Match.Play(Cell);
	}
	Check(std::string(Match.GetStatus()), "X wins", "X wins");
	Check(Match.Play(8), false, "Move after the end");

	Match.Restart();
	for (int Cell : {0, 1, 2, 3, 4, 6, 5, 7, 8})
	{
		Check(Match.Play(Cell), true, "Move after a restart");
	}
	Check(int(Match.GetResult().Winner), 1, "A win on the last cell is not a draw");

	FMatch Alone(EMode::Hard);
	Check(Alone.PlayComputer(), -1, "The computer waits for its turn");
	Alone.Play(0);
	Check(Alone.Play(1), false, "No input on the computer's turn");
	Check(Alone.PlayComputer(), 4, "Hard answers a corner with the centre");

	FStressSettings Settings{100, 1.25, 0, 2000, 20};
	FStressMeter Meter(Settings);
	Feed(Meter, 16);
	Check(Meter.GetCount() == 125 && Meter.GetScore() == 100, true, "One step passed");
	Feed(Meter, 16);
	Check(Meter.GetCount() == 157 && Meter.GetScore() == 125, true, "Growth is rounded up");
	Feed(Meter, 25);
	Check(Meter.IsDone() && Meter.GetScore() == 125, true, "The last passed step is the score");
	Check(Meter.GetCounts().back() == 157 && Meter.GetFps().back() == 40, true, "Frames per second of a step");
	FStressMeter Slow(Settings);
	Feed(Slow, 20);
	Check(Slow.IsDone() && Slow.GetScore() == 0, true, "A failed first step scores 0");
	Settings.Tries = 3;
	FStressMeter Patient(Settings);
	Feed(Patient, 25);
	Feed(Patient, 25);
	Check(!Patient.IsDone() && Patient.GetCounts().empty(), true, "A failed step is repeated");
	Feed(Patient, 16);
	for (int Try = 0; Try < 3; ++Try)
	{
		Feed(Patient, 25);
	}
	Check(Patient.IsDone() && Patient.GetScore() == 100 && Patient.GetCounts().size() == 2, true, "The third failure ends the run");
	Settings.Warmup = 1000;
	FStressMeter Warm(Settings);
	for (int Frame = 0; Frame < 5; ++Frame)
	{
		Warm.AddFrame(200);
	}
	Check(!Warm.IsDone() && Warm.GetElapsed() == 0, true, "Slow frames while starting do not count");

	std::cout << Checks << " checks, " << Failures << " failed\n";
	return Failures ? 1 : 0;
}
