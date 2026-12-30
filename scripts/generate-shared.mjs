#!/usr/bin/env node
/**
 * Makes shared/rules-cases.json and the X and O images, then gives every engine its own copy
 * of the shared files, because an engine can only package files inside its own project.
 */
import { copyFileSync, mkdirSync, readdirSync, readFileSync, writeFileSync } from 'node:fs';
import { join } from 'node:path';
import { deflateSync, crc32 } from 'node:zlib';
import { makeCases } from '../shared/rules.mjs';

const SIZE = 256;
const FILES = ['rules-cases.json', 'theme.json', 'x.png', 'o.png', 'Rubik-Medium.ttf', 'Rubik-Bold.ttf'];

/** A PNG of one colour, with opacity from the distance in pixels to the shape's edge. */
function png(color, distance) {
  const rgb = color.match(/\w\w/g).map((part) => Number.parseInt(part, 16));
  const rows = Buffer.alloc(SIZE * (SIZE * 4 + 1));
  for (let y = 0, at = 0; y < SIZE; y++) {
    rows[at++] = 0;
    for (let x = 0; x < SIZE; x++) {
      const inside = Math.min(1, Math.max(0, 0.5 - distance(x + 0.5 - SIZE / 2, y + 0.5 - SIZE / 2)));
      for (const channel of [...rgb, Math.round(inside * 255)]) rows[at++] = channel;
    }
  }
  const chunk = (type, data) => {
    const body = Buffer.concat([Buffer.from(type), data]);
    const [length, crc] = [Buffer.alloc(4), Buffer.alloc(4)];
    length.writeUInt32BE(data.length);
    crc.writeUInt32BE(crc32(body));
    return Buffer.concat([length, body, crc]);
  };
  const header = Buffer.from([0, 0, 0, 0, 0, 0, 0, 0, 8, 6, 0, 0, 0]);
  header.writeUInt32BE(SIZE, 0);
  header.writeUInt32BE(SIZE, 4);
  const signature = Buffer.from([137, 80, 78, 71, 13, 10, 26, 10]);
  return Buffer.concat([
    signature,
    chunk('IHDR', header),
    chunk('IDAT', deflateSync(rows, { level: 9 })),
    chunk('IEND', Buffer.alloc(0)),
  ]);
}

const { colors } = JSON.parse(readFileSync('shared/theme.json', 'utf8'));
const stroke = 23;
writeFileSync('shared/o.png', png(colors.o, (x, y) => Math.abs(Math.hypot(x, y) - 90) - stroke));
writeFileSync(
  'shared/x.png',
  png(colors.x, (x, y) => {
    const [a, b] = [Math.abs(x), Math.abs(y)];
    const along = Math.min(85, (a + b) / 2);
    return Math.hypot(a - along, b - along) - stroke;
  }),
);

const { outcomes, hard } = makeCases();
const lines = (list) => list.map((entry) => `    ${JSON.stringify(entry)}`).join(',\n');
writeFileSync(
  'shared/rules-cases.json',
  `{\n  "outcomes": [\n${lines(outcomes)}\n  ],\n  "hard": [\n${lines(hard)}\n  ]\n}\n`,
);

for (const engine of readdirSync('engines')) {
  const folder = join('engines', engine, 'shared');
  mkdirSync(folder, { recursive: true });
  for (const name of FILES) copyFileSync(join('shared', name), join(folder, name));
}
