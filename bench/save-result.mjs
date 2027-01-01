/** Called by compare.sh: joins what it measured into one result, like measure.ps1 does on Windows. */
import { readFileSync, writeFileSync } from 'node:fs';
import { cpus } from 'node:os';
import { join } from 'node:path';
import { countEngine } from './count-lines.mjs';

const [engine, folder, file, packageBytes, memoryBytes, buildSeconds, ...startups] = process.argv.slice(2);
const json = (path) => JSON.parse(readFileSync(path, 'utf8'));
const median = (values) => values.map(Number).sort((a, b) => a - b)[Math.floor(values.length / 2)];
const run = json(join(folder, 'stress.json'));

const result = {
  engine,
  version: run.engine,
  date: new Date().toISOString().slice(0, 10),
  machine: {
    cpu: `${cpus()[0].model.trim()}, ${cpus().length} cores`,
    gpu: 'None: Mesa draws on the processor',
    system: 'Ubuntu on GitHub Actions',
  },
  stressScore: median(run.scores),
  stressRuns: run.scores,
  stressCounts: run.counts,
  stressFps: run.fps,
  packageBytes: Number(packageBytes),
  startupMs: median(startups),
  memoryBytes: Number(memoryBytes),
  buildSeconds: Number(buildSeconds),
  linesOfCode: countEngine(json('bench/engines.json')[engine].source),
};
writeFileSync(file, `${JSON.stringify(result, null, 2)}\n`);
