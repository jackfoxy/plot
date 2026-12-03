// Check desk/sur/plot.hoon and desk/lib/plot-table.hoon against the
// pinned 4.3.1 schema. Reads only those three files. No network.
//
//   node bin/schema/coverage.mjs
//
// Reports schema attributes the table cannot reach, table rows without a
// mold case, mold cases without a table row, and dangling mold or
// enumeration names. Exit 1 on any gap.

import fs from 'node:fs';
import path from 'node:path';

const here = path.dirname(new URL(import.meta.url).pathname);
const desk = path.resolve(here, '../../desk');
const schema = JSON.parse(fs.readFileSync(path.join(here, 'plot-schema.json')));
const sur = fs.readFileSync(path.join(desk, 'sur/plot.hoon'), 'utf8');
const tab = fs.readFileSync(path.join(desk, 'lib/plot-table.hoon'), 'utf8');
const gaps = [];

// +|  Read the table

const arm = (name) => {
  const start = tab.indexOf(`++  ${name}\n`);
  const end = tab.indexOf('\n++  ', start + 1);
  return tab.slice(start, end < 0 ? undefined : end);
};
const traces = new Map([...arm('traces').matchAll(
  /\[%([a-z0-9-]+) '([a-z0-9]+)'\]/g)].map((m) => [m[2], m[1]]));

const molds = new Map();
let current = null;
const body = arm('molds').split('\n');
for (let i = 0; i < body.length; i++) {
  const head = body[i].match(/^\s+(?::~\s+)?:-\s+%([a-z0-9-]+)$/);
  if (head) {
    current = new Map();
    molds.set(head[1], current);
    continue;
  }
  let row = body[i].match(/\[%([a-z0-9-]+) '((?:[^'\\]|\\.)*)' (.*)\]$/);
  if (!row) {
    const split = body[i].match(/:\+\s+%([a-z0-9-]+)\s+'((?:[^'\\]|\\.)*)'$/);
    if (split) row = [null, split[1], split[2], body[++i].trim()];
  }
  if (row && current) {
    current.set(row[2].replace(/\\(.)/g, '$1'), {tag: row[1], kind: row[3]});
  }
}
const enumNames = new Set([...arm('enums').matchAll(
  /^\s+(?::~\s+)?:-\s+%([a-z0-9-]+)$/gm)].map((m) => m[1]));

// +|  Walk the schema

const meta = new Set(['role', 'editType', 'description', 'impliedEdits']);
const isAttr = (v) => v && typeof v === 'object' && 'valType' in v;

function walk(moldName, spec, where) {
  const table = molds.get(moldName);
  if (!table) {
    gaps.push(`${where}: no table for mold ${moldName}`);
    return;
  }
  for (const [key, v] of Object.entries(spec)) {
    if (key.startsWith('_') || meta.has(key) || key === 'items') continue;
    if (!v || typeof v !== 'object') continue;
    if (!isAttr(v) && v.role !== 'object' && !('items' in v)) continue;
    const row = table.get(key);
    if (!row) {
      gaps.push(`${where}.${key}: no row in ${moldName}`);
      continue;
    }
    if (isAttr(v)) continue;
    const ref = row.kind.match(/^\[%(obj|arr|subplot)(?: '[a-z]+')? %([a-z0-9-]+)\]/);
    if (!ref) {
      gaps.push(`${where}.${key}: object, but kind ${row.kind}`);
      continue;
    }
    const item = v.items && !isAttr(v.items) ?
      Object.values(v.items)[0] : v;
    walk(ref[2], item, `${where}.${key}`);
  }
}

for (const [t, spec] of Object.entries(schema.traces)) {
  const name = traces.get(t);
  if (!name) {
    gaps.push(`trace ${t}: no row in traces`);
    continue;
  }
  const attrs = {...spec.attributes};
  delete attrs.type;
  walk(name, attrs, t);
  if (spec.layoutAttributes) walk('layout', spec.layoutAttributes, 'layout');
}
walk('layout', schema.layout.layoutAttributes, 'layout');
walk('config', schema.config, 'config');

// +|  Table against molds

const block = (name) => {
  const start = sur.indexOf(`\n+$  ${name}-attr\n`);
  if (start < 0) return null;
  const end = sur.indexOf('\n  ==\n', start);
  return sur.slice(start, end);
};
for (const [name, table] of molds) {
  const text = block(name);
  if (!text) {
    gaps.push(`mold ${name}: no ${name}-attr in sur`);
    continue;
  }
  const tags = new Set([...text.matchAll(/(?:\[|\$:\s+)%([a-z0-9-]+)/g)]
    .map((m) => m[1]));
  tags.delete('raw');
  for (const {tag, kind} of table.values()) {
    if (!tags.delete(tag)) gaps.push(`${name}: row %${tag} has no case`);
    for (const m of kind.matchAll(/\[%(?:enum|flags|open|ref) %([a-z0-9-]+)/g)) {
      if (!enumNames.has(m[1])) gaps.push(`${name}.${tag}: no enum ${m[1]}`);
      if (!sur.includes(`  +$  ${m[1]}\n`) && !sur.includes(`  +$  ${m[1]}  `)) {
        gaps.push(`${name}.${tag}: no mold ${m[1]}:sp`);
      }
    }
    for (const m of kind.matchAll(/\[%(?:obj|arr|subplot)(?: '[a-z]+')? %([a-z0-9-]+)\]/g)) {
      if (!molds.has(m[1])) gaps.push(`${name}.${tag}: no table ${m[1]}`);
    }
  }
  for (const t of tags) gaps.push(`${name}: case %${t} has no row`);
}

let attrs = 0;
for (const t of molds.values()) attrs += t.size;
console.log(`molds ${molds.size}, rows ${attrs}, enumerations ` +
  `${enumNames.size}, traces ${traces.size}`);
for (const g of gaps) console.log(`gap: ${g}`);
console.log(gaps.length ? `${gaps.length} gaps` : 'no gaps');
process.exitCode = gaps.length ? 1 : 0;
