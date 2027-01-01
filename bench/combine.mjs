/**
 * Joins the results of several machines: node bench/combine.mjs <folder with a folder per machine> <folder for the results>
 * GitHub hands out faster and slower processors. One machine can therefore flatter or punish an
 * engine that is close to its limit, so the result of an engine is the median of all machines.
 */
import { existsSync, mkdirSync, readFileSync, readdirSync, writeFileSync } from 'node:fs';
import { join } from 'node:path';

const median = (values) => [...values].sort((a, b) => a - b)[Math.floor(values.length / 2)];

/** The results of one engine on several machines, as one result. */
export function combine(results) {
  const counts = [...new Set(results.flatMap((result) => result.stressCounts))].sort((a, b) => a - b);
  // A machine that stopped earlier counts as 0, so a step only counts when most machines reached it.
  const steps = counts
    .map((count) => [count, median(results.map((result) => result.stressFps[result.stressCounts.indexOf(count)] ?? 0))])
    .filter(([, fps]) => fps > 0);
  const middle = (key) => median(results.map((result) => result[key]));
  return {
    engine: results[0].engine,
    version: results[0].version,
    date: results[0].date,
    machine: { ...results[0].machine, cpu: `Median of ${results.length} machines with 2 processor cores` },
    stressScore: middle('stressScore'),
    stressCounts: steps.map(([count]) => count),
    stressFps: steps.map(([, fps]) => fps),
    packageBytes: middle('packageBytes'),
    startupMs: middle('startupMs'),
    memoryBytes: middle('memoryBytes'),
    buildSeconds: middle('buildSeconds'),
    linesOfCode: results[0].linesOfCode,
    machines: results.map((result) => ({
      cpu: result.machine.cpu,
      stressScore: result.stressScore,
      stressRuns: result.stressRuns,
      stressCounts: result.stressCounts,
      stressFps: result.stressFps,
    })),
  };
}

const [input, output] = process.argv.slice(2);
if (input && output) {
  mkdirSync(output, { recursive: true });
  const folders = readdirSync(input).sort();
  for (const engine of Object.keys(JSON.parse(readFileSync('bench/engines.json', 'utf8')))) {
    const files = folders.map((folder) => join(input, folder, `${engine}.json`)).filter(existsSync);
    console.log(engine, files.length);
    if (files.length === 0) continue;
    const result = combine(files.map((file) => JSON.parse(readFileSync(file, 'utf8'))));
    writeFileSync(join(output, `${engine}.json`), `${JSON.stringify(result, null, 2)}\n`);
  }
}
