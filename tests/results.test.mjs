import assert from 'node:assert/strict';
import { test } from 'node:test';
import { combine } from '../bench/combine.mjs';
import { fill, speedTable } from '../scripts/results.mjs';

const machine = (stressScore, stressCounts, stressFps) => ({
  engine: 'godot', version: '4.8', date: '2027-01-01', machine: { cpu: 'x', gpu: 'none', system: 'y' },
  stressScore, stressRuns: [stressScore], stressCounts, stressFps,
  packageBytes: 1, startupMs: stressScore, memoryBytes: 1, buildSeconds: 1, linesOfCode: 1,
});

test('takes the median of the machines and only the steps that most of them reached', () => {
  const result = combine([
    machine(10, [10, 13], [60, 40]),
    machine(55, [10, 13, 17, 22], [60, 60, 52, 45]),
    machine(13, [10, 13, 17], [58, 54, 45]),
  ]);
  assert.equal(result.stressScore, 13);
  assert.equal(result.startupMs, 13);
  assert.deepEqual(result.stressCounts, [10, 13, 17]);
  assert.deepEqual(result.stressFps, [60, 54, 45]);
  assert.equal(result.machines.length, 3);
});

test('shows how the speed drops', () => {
  const table = speedTable([{ name: 'Godot', result: { stressCounts: [10, 55, 109], stressFps: [85, 54, 45] } }]);
  assert.match(table, /\| \*\*Godot\*\* \| 🟢 60 \| 🟡 54 \| 🔴 45 \| ⚫ \| ⚫ \|/);
});

test('fills a place in the README', () => {
  assert.equal(fill('a\n<!-- x -->\nold\n<!-- /x -->\nb', 'x', 'new'), 'a\n<!-- x -->\nnew\n<!-- /x -->\nb');
});
