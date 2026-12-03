// Read the vendored Plotly.NET 6.0.0 sources into a member table.
//
// For every `type X` and each of its `static member m (...)`, record the
// optional parameters (?Name: Type) and the DynObj calls that set a JSON
// key from them. Objects are read from `X.style` (or `X.init`); traces from
// `Trace*Style.Member`.

import fs from 'node:fs';
import path from 'node:path';

const setters = [
  'withOptionalProperty', 'withOptionalPropertyBy',
  'withOptionalSingleOrMultiProperty', 'withOptionalSingleOrMultiPropertyBy',
  'withOptionalSingleOrAnyProperty', 'setOptionalProperty',
  'setOptionalPropertyBy',
];
const setterRe = new RegExp(
  'DynObj\\.(' + setters.join('|') + ')\\s*"([^"]+)"\\s*' +
  '(?:\\(\\s*([A-Za-z_]\\w*)\\s*,\\s*([A-Za-z_]\\w*)\\s*\\)|([A-Za-z_]\\w*))',
  'g');

function walk(dir) {
  return fs.readdirSync(dir, {withFileTypes: true}).flatMap((e) => {
    const p = path.join(dir, e.name);
    if (e.isDirectory()) return walk(p);
    return e.name.endsWith('.fs') ? [p] : [];
  }).sort();
}

// The parameter block of a member: the balanced parentheses that follow it.
function paramBlock(text, from) {
  const open = text.indexOf('(', from);
  if (open < 0) return null;
  const head = text.slice(from, open);
  if (/[=]/.test(head)) return null;
  let depth = 0;
  for (let i = open; i < text.length; i++) {
    if (text[i] === '(') depth++;
    else if (text[i] === ')' && --depth === 0) {
      return {body: text.slice(open + 1, i), end: i + 1};
    }
  }
  return null;
}

function parseParams(block) {
  const out = new Map();
  const re = /\?([A-Za-z_]\w*)\s*(?::\s*([^,\n]+?))?\s*(?=,|\n|$)/g;
  let m;
  while ((m = re.exec(block))) out.set(m[1], (m[2] ?? 'obj').trim());
  return out;
}

export function readFSharp(root) {
  const members = new Map();
  for (const file of walk(root)) {
    const text = fs.readFileSync(file, 'utf8').replace(/\/\/\/[^\n]*/g, '');
    const types = [...text.matchAll(/^(?:type|and)\s+([A-Za-z_]\w*)/gm)];
    types.forEach((t, i) => {
      const start = t.index;
      const end = i + 1 < types.length ? types[i + 1].index : text.length;
      const body = text.slice(start, end);
      const heads = [...body.matchAll(/static member\s+([A-Za-z_]\w*)/g)];
      heads.forEach((h, j) => {
        const stop = j + 1 < heads.length ? heads[j + 1].index : body.length;
        const block = paramBlock(body, h.index + h[0].length);
        if (!block) return;
        const params = parseParams(block.body);
        if (params.size === 0) return;
        const code = body.slice(block.end, stop);
        const keys = [];
        for (const s of code.matchAll(setterRe)) {
          const names = s[5] ? [s[5]] : [s[3], s[4]];
          keys.push({key: s[2], params: names, setter: s[1]});
        }
        if (keys.length === 0) return;
        members.set(`${t[1]}.${h[1]}`, {
          type: t[1], member: h[1], params, keys,
          file: path.relative(root, file),
        });
      });
    });
  }
  return members;
}

// StyleParam DUs: name -> [{name: F# case, value: plotly string}].
export function readStyleParams(root) {
  const file = path.join(root, 'CommonAbstractions/StyleParams.fs');
  const text = fs.readFileSync(file, 'utf8').replace(/\/\/[^\n]*/g, '');
  const heads = [...text.matchAll(/^\s{4}(?:type|and)\s+([A-Za-z_]\w*)/gm)];
  const out = new Map();
  const caseRe =
    /\|\s*([A-Za-z_]\w*)\s*->\s*(?:box\s+)?(?:"""(.*?)"""|"([^"]*)")/g;
  heads.forEach((h, i) => {
    const end = i + 1 < heads.length ? heads[i + 1].index : text.length;
    const body = text.slice(h.index, end);
    const seen = new Set();
    const cases = [];
    for (const m of body.matchAll(caseRe)) {
      const value = m[2] ?? m[3];
      if (seen.has(value)) continue;
      seen.add(value);
      cases.push({name: m[1], value});
    }
    out.set(h[1], cases);
  });
  return out;
}
