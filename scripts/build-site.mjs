#!/usr/bin/env node
/** Puts the comparison page, the results and the browser versions together in dist/. */
import { cpSync, existsSync, readdirSync, readFileSync, rmSync, writeFileSync } from 'node:fs';
import { join } from 'node:path';
import { summarize } from '../site/data.mjs';

/** GameMaker's page keeps room for buttons that it never shows, and lets the page zoom. */
function tidyGameMakerPage(path) {
  const page = readFileSync(path, 'utf8');
  const extra = `<style>.output-container { display: none !important } html, body { background: #141a2e !important; touch-action: none; overscroll-behavior: none }</style>
    <script>for (const type of ['gesturestart', 'dblclick']) document.addEventListener(type, (event) => event.preventDefault(), { passive: false })</script>
  </head>`;
  const tidy = page.replace(/<title>.*?<\/title>/, '<title>Tic Tac Toe</title>').replace('</head>', extra);
  if (tidy === page) throw new Error('The GameMaker page has changed, so it could not be tidied.');
  writeFileSync(path, tidy);
}

const json = (path) => JSON.parse(readFileSync(path, 'utf8'));
rmSync('dist', { recursive: true, force: true });
cpSync('site', 'dist', { recursive: true });
cpSync('art/logo.svg', 'dist/logo.svg');
cpSync('shared/Rubik-Medium.ttf', 'dist/Rubik-Medium.ttf');
cpSync('shared/Rubik-Bold.ttf', 'dist/Rubik-Bold.ttf');

const engines = json('engines.json');
const playable = engines.map(({ id }) => id).filter((id) => existsSync(join('build', id, 'web', 'index.html')));
for (const id of playable) cpSync(join('build', id, 'web'), join('dist', 'play', id), { recursive: true });
if (playable.includes('gamemaker')) tidyGameMakerPage(join('dist', 'play', 'gamemaker', 'index.html'));
const results = readdirSync('results')
  .filter((name) => name.endsWith('.json'))
  .map((name) => json(join('results', name)));
const data = { version: json('package.json').version, engines: summarize(engines, results, playable) };
writeFileSync('dist/data.json', JSON.stringify(data));
console.log(`dist/ is ready, version ${data.version}. Playable: ${playable.join(', ') || 'none'}`);
