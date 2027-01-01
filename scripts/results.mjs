#!/usr/bin/env node
/** Draws the chart of the stress test and writes the tables of the README, both from results/. */
import { readFileSync, writeFileSync } from 'node:fs';
import { pathToFileURL } from 'node:url';

const json = (file) => JSON.parse(readFileSync(file, 'utf8'));
const FULL = [10, 55, 109, 215, 422];
const THEMES = {
  light: { ink: '#191919', quiet: '#666666', line: '#d9d9d9', bar: '#257de0', surface: '#ffffff' },
  dark: { ink: '#efefef', quiet: '#9c9c9c', line: '#3a3f47', bar: '#338ced', surface: '#0d1117' },
};

/** A bar for the median, and a dot for each machine. The numbers stand in the table below it. */
export function chart(rows, { ink, quiet, line, bar, surface }) {
  const left = 190;
  const right = 560;
  const step = 62;
  const top = 92;
  const highest = Math.max(...rows.flatMap(({ result }) => result.machines.map((machine) => machine.stressScore)));
  const end = Math.ceil(highest / 200) * 200;
  const x = (value) => Math.round(left + (value / end) * (right - left));
  const bottom = top + rows.length * step;
  const ticks = [0, end / 2, end]
    .map((tick) => `<path d="M${x(tick)} ${top - 6}V${bottom}" stroke="${line}"/>
  <text x="${x(tick)}" y="${bottom + 26}" fill="${quiet}" text-anchor="middle" font-size="18">${tick.toLocaleString('en')}</text>`)
    .join('\n  ');
  const bars = rows
    .map(({ name, result }, index) => {
      const y = top + index * step + 14;
      const scores = result.machines.map((machine) => machine.stressScore);
      const dots = scores
        .map((score) => `<circle cx="${x(score)}" cy="${y + 13}" r="5" fill="${ink}" stroke="${surface}" stroke-width="2"/>`)
        .join('');
      const width = Math.max(x(result.stressScore) - left, 3);
      const label = Math.max(x(result.stressScore), ...scores.map(x)) + 14;
      return `<text x="${left - 14}" y="${y + 20}" fill="${ink}" text-anchor="end" font-size="22">${name}</text>
  <path d="M${left} ${y}h${width - 3}q3 0 3 3v20q0 3-3 3h-${width - 3}z" fill="${bar}"/>${dots}
  <text x="${label}" y="${y + 21}" fill="${ink}" font-size="24" font-weight="bold">${result.stressScore.toLocaleString('en')}</text>`;
    })
    .join('\n  ');
  const text = rows.map(({ name, result }) => `${name} ${result.stressScore}`).join(', ');
  return `<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 640 ${bottom + 42}" width="640" height="${bottom + 42}" font-family="system-ui, -apple-system, 'Segoe UI', Helvetica, Arial, sans-serif" role="img" aria-label="Marks on screen before it stutters: ${text}">
  <text x="0" y="28" fill="${ink}" font-size="25" font-weight="bold">Marks on screen before it stutters</text>
  <text x="0" y="58" fill="${quiet}" font-size="19">No graphics card. Bar: median. Dots: each machine.</text>
  ${ticks}
  ${bars}
</svg>
`;
}

/** The lowest and the highest score of all machines. */
function range({ machines }) {
  const scores = machines.map((machine) => machine.stressScore);
  return `${Math.min(...scores).toLocaleString('en')}–${Math.max(...scores).toLocaleString('en')}`;
}

const time = (seconds) => (seconds < 120 ? `${Math.round(seconds)} s` : `${Math.round(seconds / 60)} min`);

export function resultsTable(rows) {
  return [
    '| Engine | Stress score | Package size | Startup | Memory | Build time | Lines of code |',
    '| :--- | :---: | :---: | :---: | :---: | :---: | :---: |',
    ...rows.map(({ name, result }) => `| ${[
      name,
      `${result.stressScore.toLocaleString('en')}<br><sub>${range(result)}</sub>`,
      `${(result.packageBytes / 1e6).toFixed(1)} MB`,
      `${(result.startupMs / 1000).toFixed(1)} s`,
      `${Math.round(result.memoryBytes / 1e6)} MB`,
      time(result.buildSeconds),
      result.linesOfCode.toLocaleString('en'),
    ].join(' | ')} |`),
  ].join('\n');
}

/** How the speed drops while the screen fills up. */
export function speedTable(rows) {
  const cell = ({ stressCounts, stressFps }, count) => {
    const fps = Math.min(stressFps[stressCounts.indexOf(count)] ?? 0, 60);
    if (fps === 0) return '⚫';
    return `${fps >= 58 ? '🟢' : fps >= 50 ? '🟡' : '🔴'} ${fps}`;
  };
  return [
    `| Marks on screen | ${FULL.join(' | ')} |`,
    `| :--- |${' :---: |'.repeat(FULL.length)}`,
    ...rows.map(({ name, result }) => `| **${name}** | ${FULL.map((count) => cell(result, count)).join(' | ')} |`),
  ].join('\n');
}

/** Puts a table between its two comments in the README. */
export function fill(text, name, content) {
  const block = new RegExp(`(<!-- ${name} -->\n)[\\s\\S]*?(\n<!-- /${name} -->)`);
  if (!block.test(text)) throw new Error(`README.md has no place for ${name}`);
  return text.replace(block, (_, start, end) => `${start}${content}${end}`);
}

if (import.meta.url === pathToFileURL(process.argv[1] ?? '').href) {
  const rows = json('engines.json').map(({ id, name }) => ({ name, result: json(`results/${id}.json`) }));
  const ranked = [...rows].sort((a, b) => b.result.stressScore - a.result.stressScore);
  for (const [name, colors] of Object.entries(THEMES)) writeFileSync(`docs/stress-${name}.svg`, chart(ranked, colors));
  const readme = readFileSync('README.md', 'utf8');
  writeFileSync('README.md', fill(fill(readme, 'results', resultsTable(rows)), 'speed', speedTable(ranked)));
}
