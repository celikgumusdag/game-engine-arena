"""Runs without Ren'Py: python3 -m unittest discover engines/renpy/tests"""
import json
import unittest
from pathlib import Path

GAME = Path(__file__).parents[1] / "game"
store = {}
for name in ("rules", "match", "stress_meter"):
    # Ren'Py puts all of these in one namespace, so the tests do the same.
    path = GAME / "logic" / f"{name}_ren.py"
    exec(compile(path.read_text(encoding="utf-8"), str(path), "exec"), store)
Match, StressMeter = store["Match"], store["StressMeter"]
SETTINGS = {"start": 100, "growth": 1.25, "warmup": 0, "step": 2000, "limit": 20, "tries": 1}


def cells(text):
    return [int(character) for character in text]


def feed(meter, ms):
    """Adds frames until the current step has ended."""
    before = -1
    while not meter.done and meter.elapsed > before:
        before = meter.elapsed
        meter.add_frame(ms)


class Rules(unittest.TestCase):
    cases = json.loads((GAME / "shared" / "rules-cases.json").read_text())

    def test_outcomes(self):
        for case in self.cases["outcomes"]:
            line = tuple(case["line"]) if case["line"] else None
            self.assertEqual(store["outcome"](cells(case["board"])), (case["winner"], line), case)

    def test_hard(self):
        for case in self.cases["hard"]:
            self.assertEqual(store["hard_move"](cells(case["board"]), case["player"]), case["move"], case)

    def test_easy_uses_every_free_cell_and_no_other(self):
        self.assertEqual({store["easy_move"](cells("120120120")) for _ in range(200)}, {2, 5, 8})


class Matches(unittest.TestCase):

    def test_refuses_moves(self):
        game = Match("two players")
        self.assertTrue(game.play(0))
        for cell in (0, 9, -1):
            self.assertFalse(game.play(cell))
        self.assertEqual(game.board, cells("100000000"))
        for cell in (3, 1, 4, 2):
            game.play(cell)
        self.assertEqual(game.status(), "X wins")
        self.assertFalse(game.play(8))

    def test_win_on_the_last_cell_is_not_a_draw(self):
        game = Match("two players")
        for cell in (0, 1, 2, 3, 4, 6, 5, 7, 8):
            self.assertTrue(game.play(cell))
        self.assertEqual(game.winner, store["X"])

    def test_computer(self):
        game = Match("hard")
        self.assertIsNone(game.play_computer())
        game.play(0)
        self.assertFalse(game.play(1))
        self.assertEqual(game.play_computer(), 4)
        self.assertEqual(game.status(), "Your turn")
        game.restart()
        self.assertEqual((game.board, game.player), ([0] * 9, store["X"]))


class Stress(unittest.TestCase):

    def test_steps(self):
        meter = StressMeter(SETTINGS)
        feed(meter, 16)
        self.assertEqual((meter.count, meter.score), (125, 100))
        feed(meter, 16)
        self.assertEqual((meter.count, meter.score), (157, 125))
        feed(meter, 25)
        self.assertEqual((meter.done, meter.score), (True, 125))
        self.assertEqual((meter.counts, meter.fps[-1]), ([100, 125, 157], 40))

    def test_limit(self):
        meter = StressMeter(SETTINGS)
        feed(meter, 20)
        self.assertEqual((meter.done, meter.score), (True, 0))
        meter = StressMeter(SETTINGS)
        for _ in range(3):
            meter.add_frame(40)
        feed(meter, 16)
        self.assertEqual(meter.score, 100)

    def test_tries(self):
        meter = StressMeter({**SETTINGS, "tries": 3})
        feed(meter, 25)
        feed(meter, 25)
        self.assertEqual((meter.done, meter.counts), (False, []))
        feed(meter, 16)
        self.assertEqual((meter.score, meter.counts), (100, [100]))
        for _ in range(3):
            feed(meter, 25)
        self.assertEqual((meter.done, meter.score, meter.counts), (True, 100, [100, 125]))

    def test_warmup(self):
        meter = StressMeter({**SETTINGS, "warmup": 1000})
        for _ in range(5):
            meter.add_frame(200)
        self.assertEqual((meter.done, meter.elapsed), (False, 0))


if __name__ == "__main__":
    unittest.main()
