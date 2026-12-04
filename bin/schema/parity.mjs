// Check bin/schema/parity.json against Plotly.NET's Chart API and Plot's
// library. No network.
//
//   node bin/schema/parity.mjs
//
// Every Chart.fs member must map to arms that exist in desk/lib/plot*.hoon
// or carry a reason for omission. Constructors report the arms still
// pending, by unit; a constructor whose arm is named must have that arm.
// Exit 1 on a blank, an unknown member or a missing arm.

import fs from 'node:fs';
import path from 'node:path';

const here = path.dirname(new URL(import.meta.url).pathname);
const lib = path.resolve(here, '../../desk/lib');
const api = path.join(here, 'plotly-net/ChartAPI');
const parity = JSON.parse(fs.readFileSync(path.join(here, 'parity.json')));
const problems = [];

const membersOf = (file, re) =>
  new Set([...fs.readFileSync(file, 'utf8').matchAll(re)].map((m) => m[1]));
const chartMembers =
  membersOf(path.join(api, 'Chart.fs'), /static member (?:inline )?(\w+)/g);

const arms = new Set();
for (const f of fs.readdirSync(lib)) {
  if (!/^plot(-[a-z0-9]+)?\.hoon$/.test(f)) continue;
  const text = fs.readFileSync(path.join(lib, f), 'utf8');
  for (const m of text.matchAll(/^\+\+  ([a-z][a-z0-9-]*)/gm)) arms.add(m[1]);
}

const checkArms = (where, value) => {
  const list = Array.isArray(value) ? value : [value];
  for (const arm of list) {
    if (!arms.has(arm)) problems.push(`${where}: no arm ${arm}`);
  }
};

for (const m of chartMembers) {
  const v = parity.chart[m];
  if (v === undefined || v === null) problems.push(`Chart.${m}: blank`);
  else if (typeof v === 'object' && !Array.isArray(v)) {
    if (!v.omit) problems.push(`Chart.${m}: omission without a reason`);
  } else checkArms(`Chart.${m}`, v);
}
for (const m of Object.keys(parity.chart)) {
  if (!chartMembers.has(m)) problems.push(`Chart.${m}: not in Chart.fs`);
}

const pending = {};
for (const [m, {unit, arm}] of Object.entries(parity.constructors)) {
  if (arm === null) (pending[unit] ??= []).push(m);
  else checkArms(`constructor ${m}`, arm);
}

const done = Object.values(parity.chart).length;
console.log(`Chart members: ${chartMembers.size} in Chart.fs, ${done} mapped`);
const total = Object.keys(parity.constructors).length;
const left = Object.values(pending).reduce((n, l) => n + l.length, 0);
console.log(`constructors: ${total - left} of ${total} done; pending by unit ` +
  Object.entries(pending).map(([u, l]) => `${u}:${l.length}`).join(' '));
for (const p of problems) console.log(`problem: ${p}`);
console.log(problems.length ? `${problems.length} problems` : 'no blanks');
process.exitCode = problems.length ? 1 : 0;
