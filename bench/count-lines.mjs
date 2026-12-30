#!/usr/bin/env node
/** Counts hand-written lines without blank lines and comments: node bench/count-lines.mjs godot */
import { readFileSync, readdirSync } from 'node:fs';
import { extname, join } from 'node:path';
import { pathToFileURL } from 'node:url';

export function countLines(text, comment) {
  return text.split('\n').filter((line) => line.trim() && !line.trim().startsWith(comment)).length;
}

export function countEngine({ folder, extensions, skip, comment }) {
  return readdirSync(folder, { recursive: true, withFileTypes: true })
    .filter((entry) => entry.isFile() && extensions.includes(extname(entry.name)))
    .map((entry) => join(entry.parentPath, entry.name))
    .filter((path) => !skip.some((name) => path.split(/[\\/]/).includes(name)))
    .reduce((total, path) => total + countLines(readFileSync(path, 'utf8'), comment), 0);
}

if (import.meta.url === pathToFileURL(process.argv[1] ?? '').href) {
  const engines = JSON.parse(readFileSync('bench/engines.json', 'utf8'));
  console.log(countEngine(engines[process.argv[2]].source));
}
