import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import { test } from 'node:test';
import { countEngine, countLines } from '../bench/count-lines.mjs';
import { summarize } from '../site/data.mjs';

test('counts code, not blank lines or comments', () => {
  assert.equal(countLines('extends Node\n\n## Docs\n\t# note\nvar a := 1 # why\n', '#'), 2);
});

test('every measured engine has code to count', () => {
  for (const [id, { source }] of Object.entries(JSON.parse(readFileSync('bench/engines.json', 'utf8')))) {
    assert.ok(countEngine(source) > 50, id);
  }
});

test('an engine without a result, or with one of another version, shows no numbers', () => {
  const engines = [
    { id: 'godot', version: '4.8' },
    { id: 'unity', version: '6.7 LTS' },
    { id: 'renpy', version: '8.6.2' },
  ];
  const results = [
    { engine: 'godot', version: '4.7' },
    { engine: 'unity', version: '6.7' },
  ];
  const [godot, unity, renpy] = summarize(engines, results, ['godot']);
  assert.deepEqual([godot.result, godot.outdated, godot.playable], [null, true, true]);
  assert.deepEqual([unity.result?.engine, unity.outdated, unity.playable], ['unity', false, false]);
  assert.deepEqual([renpy.result, renpy.outdated], [null, false]);
});
