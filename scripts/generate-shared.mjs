#!/usr/bin/env node
/**
 * Makes shared/rules-cases.json and the images, then gives every engine its own copy
 * of the shared files, because an engine can only package files inside its own project.
 */
import { copyFileSync, existsSync, mkdirSync, readFileSync, writeFileSync } from 'node:fs';
import { dirname, join } from 'node:path';
import { deflateSync, crc32 } from 'node:zlib';
import { makeCases } from '../shared/rules.mjs';

export const FILES = ['rules-cases.json', 'theme.json', 'x.png', 'o.png', 'box.png', 'Rubik-Medium.ttf', 'Rubik-Bold.ttf'];

/** A PNG of one colour, with opacity from the distance in pixels to the shape's edge. */
function png(size, color, distance) {
  const rgb = color.match(/\w\w/g).map((part) => Number.parseInt(part, 16));
  const rows = Buffer.alloc(size * (size * 4 + 1));
  for (let y = 0, at = 0; y < size; y++) {
    rows[at++] = 0;
    for (let x = 0; x < size; x++) {
      const inside = Math.min(1, Math.max(0, 0.5 - distance(x + 0.5 - size / 2, y + 0.5 - size / 2)));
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
  header.writeUInt32BE(size, 0);
  header.writeUInt32BE(size, 4);
  const signature = Buffer.from([137, 80, 78, 71, 13, 10, 26, 10]);
  return Buffer.concat([
    signature,
    chunk('IHDR', header),
    chunk('IDAT', deflateSync(rows, { level: 9 })),
    chunk('IEND', Buffer.alloc(0)),
  ]);
}

const { colors, board } = JSON.parse(readFileSync('shared/theme.json', 'utf8'));
const stroke = 23;
writeFileSync('shared/o.png', png(256, colors.o, (x, y) => Math.abs(Math.hypot(x, y) - 90) - stroke));
writeFileSync(
  'shared/x.png',
  png(256, colors.x, (x, y) => {
    const [a, b] = [Math.abs(x), Math.abs(y)];
    const along = Math.min(85, (a + b) / 2);
    return Math.hypot(a - along, b - along) - stroke;
  }),
);

// A white rounded square, to stretch and tint in engines that cannot draw one.
const [half, radius] = [32, board.radius];
writeFileSync(
  'shared/box.png',
  png(half * 2, '#ffffff', (x, y) => {
    const [a, b] = [Math.abs(x) - half + radius, Math.abs(y) - half + radius];
    return Math.hypot(Math.max(a, 0), Math.max(b, 0)) + Math.min(Math.max(a, b), 0) - radius;
  }),
);

const { outcomes, hard } = makeCases();
const lines = (list) => list.map((entry) => `    ${JSON.stringify(entry)}`).join(',\n');
writeFileSync(
  'shared/rules-cases.json',
  `{\n  "outcomes": [\n${lines(outcomes)}\n  ],\n  "hard": [\n${lines(hard)}\n  ]\n}\n`,
);

for (const { shared: folder, without = [] } of Object.values(JSON.parse(readFileSync('bench/engines.json', 'utf8')))) {
  if (!existsSync(dirname(folder))) continue;
  mkdirSync(folder, { recursive: true });
  for (const name of FILES.filter((file) => !without.includes(file))) copyFileSync(join('shared', name), join(folder, name));
}
