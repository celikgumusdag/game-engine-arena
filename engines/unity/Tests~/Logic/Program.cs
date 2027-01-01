// Tests the rules without Unity: dotnet run --project engines/unity/Tests~/Logic -- shared/rules-cases.json
using System;
using System.IO;
using System.Linq;
using System.Text.Json;

var checks = 0;
var failures = 0;

void Check(object actual, object expected, string what)
{
    checks++;
    if (Equals(actual, expected)) return;
    failures++;
    Console.Error.WriteLine($"{what}: expected {expected}, got {actual}");
}

Cell[] ToBoard(string text) => text.Select(character => (Cell)(character - '0')).ToArray();
string Text(Cell[] board) => string.Concat(board.Select(cell => (int)cell));

void Feed(StressMeter meter, double ms)
{
    double before;
    do
    {
        before = meter.Elapsed;
        meter.AddFrame(ms);
    } while (!meter.Done && meter.Elapsed > before);
}

using var cases = JsonDocument.Parse(File.ReadAllText(args[0]));
foreach (var entry in cases.RootElement.GetProperty("outcomes").EnumerateArray())
{
    var board = entry.GetProperty("board").GetString();
    var (winner, line) = Rules.Outcome(ToBoard(board));
    var expected = entry.GetProperty("line");
    Check((int)winner, entry.GetProperty("winner").GetInt32(), "Winner of " + board);
    Check(line == null ? "none" : string.Join(",", line),
        expected.ValueKind == JsonValueKind.Null ? "none" : string.Join(",", expected.EnumerateArray().Select(cell => cell.GetInt32())),
        "Line of " + board);
}
foreach (var entry in cases.RootElement.GetProperty("hard").EnumerateArray())
{
    var board = entry.GetProperty("board").GetString();
    Check(Rules.HardMove(ToBoard(board), (Cell)entry.GetProperty("player").GetInt32()), entry.GetProperty("move").GetInt32(), "Hard on " + board);
}

var random = new Random(1);
var seen = Enumerable.Range(0, 200).Select(_ => Rules.EasyMove(ToBoard("120120120"), random)).Distinct().OrderBy(cell => cell);
Check(string.Join(",", seen), "2,5,8", "Easy uses every free cell and no other");

var match = new Match(Mode.TwoPlayers);
Check(match.Play(0), true, "First move");
Check(match.Play(0), false, "Taken cell");
Check(match.Play(9), false, "Cell outside the board");
Check(match.Play(-1), false, "Negative cell");
Check(Text(match.Board), "100000000", "Refused moves change nothing");
foreach (var cell in new[] { 3, 1, 4, 2 }) match.Play(cell);
Check(match.Status, "X wins", "X wins");
Check(match.Play(8), false, "Move after the end");

match = new Match(Mode.TwoPlayers);
foreach (var cell in new[] { 0, 1, 2, 3, 4, 6, 5, 7, 8 }) match.Play(cell);
Check(match.Winner, Cell.X, "A win on the last cell is not a draw");

match = new Match(Mode.Hard);
Check(match.PlayComputer(), -1, "The computer waits for its turn");
match.Play(0);
Check(match.Play(1), false, "No input on the computer's turn");
Check(match.PlayComputer(), 4, "Hard answers a corner with the centre");
match.Restart();
Check(Text(match.Board), "000000000", "Empty board after a restart");

StressMeter Meter(double warmup = 0, int tries = 1) => new StressMeter(100, 1.25, warmup, 2000, 20, tries);
var meter = Meter();
Feed(meter, 16);
Check((meter.Count, meter.Score), (125, 100), "One step passed");
Feed(meter, 16);
Check((meter.Count, meter.Score), (157, 125), "Growth is rounded up");
Feed(meter, 25);
Check((meter.Counts.Count, meter.Counts[2], meter.Fps[2]), (3, 157, 40), "Frames per second of a step");
Check((meter.Done, meter.Score), (true, 125), "The last passed step is the score");
meter = Meter();
Feed(meter, 20);
Check((meter.Done, meter.Score), (true, 0), "A failed first step scores 0");
meter = Meter(tries: 3);
for (var i = 0; i < 2; i++) Feed(meter, 25);
Check((meter.Done, meter.Counts.Count), (false, 0), "A failed step is repeated");
Feed(meter, 16);
for (var i = 0; i < 3; i++) Feed(meter, 25);
Check((meter.Done, meter.Score, meter.Counts.Count), (true, 100, 2), "The third failure ends the run");
meter = Meter(1000);
for (var i = 0; i < 5; i++) meter.AddFrame(200);
Check((meter.Done, meter.Elapsed), (false, 0.0), "Slow frames while starting do not count");

Console.WriteLine($"{checks} checks, {failures} failed");
return failures == 0 ? 0 : 1;
