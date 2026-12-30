import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import { join } from 'node:path';
import { test } from 'node:test';
import { hardMove, makeCases, outcome } from '../shared/rules.mjs';

const { outcomes, hard } = JSON.parse(readFileSync('shared/rules-cases.json', 'utf8'));
const board = (text) => [...text].map(Number);

test('covers every reachable board once', () => {
  assert.equal(outcomes.length, 5478);
  assert.equal(new Set(outcomes.map((entry) => entry.board)).size, 5478);
  assert.equal(hard.length, 4520);
});

test('a line on a full board is a win, not a draw', () => {
  assert.deepEqual(outcome(board('111221212')), { winner: 1, line: [0, 1, 2] });
  assert.deepEqual(outcome(board('121122211')), { winner: 3, line: null });
  assert.deepEqual(outcome(board('000000000')), { winner: 0, line: null });
});

test('Hard takes the first square, blocks, and prefers the quickest win', () => {
  assert.equal(hardMove(board('000000000'), 1), 0);
  assert.equal(hardMove(board('110020000'), 2), 2);
  assert.equal(hardMove(board('112102000'), 2), 8);
  assert.equal(hardMove(board('101022010'), 2), 3);
});

test('Hard never loses against any play', () => {
  const visit = (cells, player) => {
    const { winner } = outcome(cells);
    if (winner) return assert.notEqual(winner, 1);
    const moves = player === 2 ? [hardMove(cells, 2)] : cells.flatMap((c, i) => (c ? [] : [i]));
    for (const move of moves) visit(cells.with(move, player), 3 - player);
  };
  visit(board('000000000'), 1);
});

test('the committed cases match the rules', () => {
  assert.deepEqual(makeCases(), { outcomes, hard });
});

test('every engine carries an exact copy of the shared files', () => {
  for (const [engine, { shared: folder, without = [] }] of Object.entries(JSON.parse(readFileSync('bench/engines.json', 'utf8')))) {
    for (const name of ['rules-cases.json', 'theme.json', 'x.png', 'o.png', 'box.png', 'Rubik-Medium.ttf', 'Rubik-Bold.ttf']) {
      if (without.includes(name)) continue;
      assert.ok(readFileSync(join('shared', name)).equals(readFileSync(join(folder, name))), `${engine}: ${name}`);
    }
  }
});
