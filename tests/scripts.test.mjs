import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import { test } from 'node:test';
import { badge } from '../scripts/badges.mjs';
import { bump } from '../scripts/bump-version.mjs';

test('raises the requested part of the version', () => {
  assert.equal(bump('1.4.2'), '1.4.3');
  assert.equal(bump('1.4.2', 'minor'), '1.5.0');
  assert.equal(bump('1.4.2', 'major'), '2.0.0');
  assert.throws(() => bump('1.4'), /not a version/);
});

test('every engine has a badge and matches the README', () => {
  const readme = readFileSync('README.md', 'utf8');
  for (const { id, name, version } of JSON.parse(readFileSync('engines.json', 'utf8'))) {
    assert.match(badge({ label: name, message: version, color: '#000' }), /^<svg /);
    assert.ok(readme.includes(`docs/badges/${id}.svg`), `${name} badge is missing`);
    assert.ok(readme.includes(`| ${version} |`), `${name} ${version} is missing`);
  }
});
