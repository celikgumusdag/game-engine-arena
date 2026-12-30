#!/usr/bin/env node
/** Raises the version in package.json: node scripts/bump-version.mjs [patch|minor|major] */
import { readFileSync, writeFileSync } from 'node:fs';
import { pathToFileURL } from 'node:url';

export function bump(version, part = 'patch') {
  const match = /^(\d+)\.(\d+)\.(\d+)$/.exec(version);
  if (!match) throw new Error(`"${version}" is not a version like 1.2.3`);
  const [major, minor, patch] = match.slice(1).map(Number);
  if (part === 'major') return `${major + 1}.0.0`;
  if (part === 'minor') return `${major}.${minor + 1}.0`;
  if (part === 'patch') return `${major}.${minor}.${patch + 1}`;
  throw new Error(`Unknown part "${part}". Use major, minor or patch.`);
}

if (import.meta.url === pathToFileURL(process.argv[1] ?? '').href) {
  const text = readFileSync('package.json', 'utf8');
  const { version } = JSON.parse(text);
  const next = bump(version, process.argv[2]);
  writeFileSync('package.json', text.replace(`"version": "${version}"`, `"version": "${next}"`));
  console.log(`${version} -> ${next}`);
}
