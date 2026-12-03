// Translate Plotly.NET 6.0.0 + the plotly.js 4.3.1 schema into Hoon.
//
// Writes the translated part of desk/sur/plot.hoon (below its marker line;
// the part above is hand-written) and desk/lib/plot-table.hoon (the
// encoding table). Deterministic: same inputs, same bytes. No network.
//
//   node bin/schema/translate.mjs [--check]
//
// --check prints the report and writes nothing.

import fs from 'node:fs';
import path from 'node:path';
import {buildModel, subplots} from './model.mjs';

const here = path.dirname(new URL(import.meta.url).pathname);
const desk = path.resolve(here, '../../desk');
const names = JSON.parse(fs.readFileSync(path.join(here, 'names.json')));
const {schema, members, styleParams, molds} =
  buildModel(path.join(here, 'plot-schema.json'),
    path.join(here, 'plotly-net'), names.schemaOnly);
const problems = [];
const notes = [];

// +|  Names

const kebab = (s) => {
  const toks = s.match(
    /[A-Z]+(?=[A-Z][a-z])|[A-Z]?[a-z]+|[A-Z]+|\d+(?:[A-Z](?![a-z])|[a-z]+)*/g) ?? [];
  return toks.reduce((out, t) => {
    const low = t.toLowerCase();
    if (/^\d+$/.test(t) && out) return out + low;
    return out ? `${out}-${low}` : low;
  }, '');
};

const vocab = new Set(names.words);
for (const m of members.values()) {
  for (const p of m.params.keys()) {
    for (const w of kebab(p).split('-')) if (w.length > 1) vocab.add(w);
  }
}
for (const w of [...vocab]) if (w.length < 2) vocab.delete(w);
// Drop run-together F# words (`Hoverlabel`) that split into two others.
for (const w of [...vocab]) {
  if (names.words.includes(w)) continue;
  for (let i = 3; i <= w.length - 3; i++) {
    if (vocab.has(w.slice(0, i)) && vocab.has(w.slice(i))) {
      vocab.delete(w);
      break;
    }
  }
}
for (const w of ['x', 'y', 'z', 'u', 'v', 'w']) vocab.add(w);

// Split a lowercase schema key into vocabulary words (fewest words).
function segment(key) {
  const parts = key.split('_').filter(Boolean)
    .flatMap((p) => /[A-Z]/.test(p) ? kebab(p).split('-') : [p]);
  return parts.map((part) => {
    const best = Array(part.length + 1).fill(null);
    best[0] = [];
    for (let i = 0; i < part.length; i++) {
      if (!best[i]) continue;
      for (let j = i + 1; j <= part.length; j++) {
        const w = part.slice(i, j);
        const ok = vocab.has(w) || /^\d+$/.test(w) ||
          (w.endsWith('s') && vocab.has(w.slice(0, -1)));
        if (!ok) continue;
        const cand = [...best[i], w];
        const cost = (ws) => ws.reduce((n, x) => n + (x.length < 3 ? 2 : 1), 0);
        if (!best[j] || cost(cand) < cost(best[j])) best[j] = cand;
      }
    }
    const words = best[part.length] ?? [part];
    return words.reduce((out, w) =>
      /^\d+$/.test(w) && out ? out + w : (out ? `${out}-${w}` : w), '');
  }).join('-');
}

const validTerm = (t) => /^[a-z]([a-z0-9]|-(?!-))*$/.test(t) &&
  !t.endsWith('-');

// Hoon mold name for a model id.
const moldNames = new Map();
for (const m of molds.values()) {
  let name;
  if (names.molds[m.id]) name = names.molds[m.id];
  else if (m.id.startsWith('trace/') && m.id.split('/').length === 2) {
    name = m.id.slice(6);
  } else if (m.fsharp) name = kebab(m.fsharp);
  else name = segment(m.id.split('/').at(-1));
  if (!validTerm(name)) problems.push(`bad mold name ${name} (${m.id})`);
  if (names.reserved.includes(name)) {
    problems.push(`mold ${m.id} named ${name}, a reserved name`);
  }
  moldNames.set(m.id, name);
}

// Molds that share a Hoon name are one mold: merge their attributes.
const hoon = new Map();
for (const m of molds.values()) {
  const name = moldNames.get(m.id);
  const into = hoon.get(name);
  if (!into) {
    hoon.set(name, {name, ids: [m.id], fsharp: m.fsharp, trace: m.trace,
      member: m.member,
      wheres: [...m.wheres], attrs: new Map(m.attrs)});
    continue;
  }
  if (m.trace || into.trace) problems.push(`trace mold ${name} collides`);
  notes.push(`merged ${m.id} into ${name}`);
  into.ids.push(m.id);
  into.wheres.push(...m.wheres);
  for (const [k, s] of m.attrs) {
    const t = into.attrs.get(k);
    if (!t) {
      into.attrs.set(k, s);
      continue;
    }
    into.attrs.set(k, {...t, params: [...new Set([...t.params, ...s.params])],
      ftypes: [...t.ftypes, ...s.ftypes], specs: [...t.specs, ...s.specs],
      wheres: [...t.wheres, ...s.wheres]});
  }
}

// The F# name a key most often has, for keys F# misses in some molds.
const baseParam = (slot) => {
  const bases = slot.params.map((p) =>
    p.replace(/^Multi(?=[A-Z])/, '').replace(/Encoded$/, ''));
  const known = bases.filter((b) => slot.params.includes(b));
  const pool = known.length ? known : bases;
  return [...pool].sort((a, b) => a.length - b.length || (a < b ? -1 : 1))[0];
};
const keyVotes = new Map();
for (const m of hoon.values()) {
  for (const slot of m.attrs.values()) {
    if (!slot.params.length) continue;
    const t = kebab(baseParam(slot));
    const v = keyVotes.get(slot.key) ?? new Map();
    v.set(t, (v.get(t) ?? 0) + 1);
    keyVotes.set(slot.key, v);
  }
}
const keyTag = (key) => {
  const v = keyVotes.get(key);
  if (!v) return null;
  return [...v].sort((a, b) => b[1] - a[1] || (a[0] < b[0] ? -1 : 1))[0][0];
};

// Tag for each attribute.
function tagOf(mold, slot) {
  const fixed = names.tags[`${mold.name}.${slot.key}`] ??
    names.keyTags[slot.key];
  if (fixed) return fixed;
  if (slot.params.length) return kebab(baseParam(slot));
  return keyTag(slot.key) ?? segment(slot.key);
}

for (const m of hoon.values()) {
  const used = new Map();
  for (const slot of m.attrs.values()) {
    let tag = tagOf(m, slot);
    if (used.has(tag)) {
      const alt = segment(slot.key);
      notes.push(`${m.name}: ${slot.key} and ${used.get(tag)} both ` +
        `${tag}; ${slot.key} becomes ${alt}`);
      tag = alt;
    }
    if (used.has(tag) || !validTerm(tag) || tag === 'raw') {
      problems.push(`${m.name}.${slot.key}: bad or duplicate tag ${tag}`);
    }
    used.set(tag, slot.key);
    slot.tag = tag;
  }
}

// +|  Enumerations

const enums = new Map();   // name -> {values: Map(term -> json), flags}
const numeric = (v) => typeof v === 'number' ||
  (typeof v === 'string' && /^-?\d+(\.\d+)?$/.test(v));
const regexRef = (v) => {
  if (typeof v !== 'string' || v.length < 3 || !/^\/.*\/$/.test(v)) {
    return null;
  }
  if (v.includes(')?y(')) return 'xy';
  return v.startsWith('/^x') ? 'x' : v.startsWith('/^y') ? 'y' : 'other';
};

// Candidate terms for a value: its own spelling, the F# case, names.json.
function termsOf(v, du) {
  if (typeof v === 'boolean') return [v ? 'true' : 'false'];
  const out = [];
  const own = String(v).toLowerCase().replace(/[^a-z0-9]+/g, '-')
    .replace(/^-+|-+$/g, '');
  const fcase = du && (styleParams.get(du) ?? [])
    .find((c) => c.value === String(v));
  if (numeric(v) && fcase) out.push(kebab(fcase.name));
  if (/[A-Z]/.test(String(v)) && /^[A-Za-z0-9]+$/.test(String(v))) {
    out.push(kebab(String(v)));
  }
  if (validTerm(own) && String(v) === String(v).toLowerCase()) out.push(own);
  if (fcase) out.push(kebab(fcase.name));
  if (String(v) in names.terms) out.push(names.terms[String(v)]);
  if (validTerm(own)) out.push(own);
  if (/^-?\d/.test(own)) out.push(`n${own.replace(/-/g, '')}`);
  return [...new Set(out)];
}

function jsonOf(v) {
  if (typeof v === 'boolean') return {b: v};
  if (typeof v === 'number') return {n: v};
  return {s: v};
}

function addEnum(name, values, flags, du = null) {
  const e = enums.get(name) ?? {values: new Map(), flags};
  if (e.flags !== flags) {
    problems.push(`enum ${name} used as both flags and enumerated`);
  }
  const strs = values.filter((v) => !numeric(v));
  const keep = strs.length ? strs : values;
  for (const v of keep) {
    const j = JSON.stringify(jsonOf(v));
    const taken = [...e.values].find(([, x]) => JSON.stringify(x) === j);
    if (taken) continue;
    const t = termsOf(v, du).find((c) => !e.values.has(c));
    if (!t) {
      problems.push(`enum ${name}: no term for ${JSON.stringify(v)}`);
      continue;
    }
    e.values.set(t, jsonOf(v));
  }
  enums.set(name, e);
  return name;
}

// F# StyleParam DU named by a slot's F# parameter types, if any.
function styleParam(slot) {
  for (const t of slot.ftypes) {
    const m = t.match(/StyleParam\.([A-Za-z_]\w*)/);
    if (m && styleParams.has(m[1])) return m[1];
  }
  return null;
}

// +|  Kinds

const K = (k, extra = {}) => ({k, ...extra});

// Kind of one schema item (inside info_array), enum names derived from base.
function itemKind(spec, base) {
  switch (spec.valType) {
    case 'number': case 'angle': return K('rd');
    case 'integer': return K(spec.min >= 0 ? 'ud' : 'sd');
    case 'boolean': return K('f');
    case 'string': return K('t');
    case 'color': return K('color');
    case 'any': return K('val');
    case 'subplotid': return K('sub', {base: spec.dflt ?? 'x'});
    case 'enumerated': return enumKind([spec], base, null);
    default:
      problems.push(`${base}: item type ${spec.valType}`);
      return K('json');
  }
}

function enumKind(specs, name, du) {
  const values = specs.flatMap((s) => s.values ?? []);
  const refs = new Set(values.map(regexRef).filter(Boolean));
  const plain = values.filter((v) => !regexRef(v));
  if (du && !plain.length) {
    plain.push(...names.values[du] ??
      styleParams.get(du).map((c) => c.value));
  }
  if (refs.has('other')) problems.push(`${name}: unknown pattern value`);
  addEnum(name, plain.length ? plain : [''], false, du);
  if (refs.has('xy') && refs.size > 1) {
    problems.push(`${name}: mixed references`);
  }
  if (refs.size) {
    return K('ref', {name, ref: refs.size > 1 ? 'axis' : [...refs][0]});
  }
  return K('enum', {name});
}

function infoKind(spec, base) {
  const it = spec.items;
  if (Array.isArray(it)) {
    if (spec.freeArray) {
      const kinds = it.map((s, i) => itemKind(s, `${base}-${i}`));
      const same = kinds.every((k) => JSON.stringify(k) ===
        JSON.stringify(kinds[0]));
      return K('list', {of: same ? kinds[0] : K('val')});
    }
    return K('tuple', {of: it.map((s, i) => itemKind(s, `${base}-${i}`))});
  }
  const one = itemKind(it, base);
  if (spec.dimensions === 2) return K('list', {of: K('list', {of: one})});
  if (spec.dimensions === '1-2') return K('json');
  return K('list', {of: one});
}

function slotKind(mold, slot) {
  const objs = slot.specs.filter((s) => s.object);
  if (objs.length) {
    const ids = new Set(objs.map((s) => moldNames.get(s.object)));
    const arrays = new Set(objs.map((s) => s.array));
    if (ids.size > 1 || arrays.size > 1 || objs.length < slot.specs.length) {
      problems.push(`${mold.name}.${slot.key}: mixed objects ${[...ids]}`);
    }
    return K(objs[0].array ? 'arr' : 'obj',
      {mold: moldNames.get(objs[0].object)});
  }
  const id = `${mold.ids[0].replace(/^trace\//, '')}.${slot.key}`;
  if (names.json.some((j) => j === `${mold.fsharp}.${slot.key}` ||
      j === id)) {
    return K('json');
  }
  const specs = slot.specs;
  const types = new Set(specs.map((s) => s.valType));
  const many = specs.some((s) => s.arrayOk);
  const wrap = (k) => many ? K('many', {of: k}) : k;
  const du0 = styleParam(slot);
  const du = du0 && !(flagDUs.has(du0) &&
    slot.specs.every((s) => s.valType !== 'flaglist')) ? du0 : null;
  const enumName = du ? names.enums[du] ?? kebab(du) :
    `${mold.name}-${slot.tag}`;
  const one = (t) => types.size === 1 && types.has(t);
  if (types.size > 1) {
    notes.push(`${mold.name}.${slot.key}: ${[...types].join(' | ')}`);
  }

  if (one('any')) {
    if (du && styleParams.get(du).length) {
      const list = slot.ftypes.some((t) => /^seq</.test(t));
      const e = enumKind([], enumName, du);
      return list ? K('list', {of: e}) : wrap(e);
    }
    return wrap(K('val'));
  }
  if (types.has('any')) return wrap(K('val'));
  if (types.has('info_array')) {
    if (!one('info_array')) return wrap(K('val'));
    return infoKind(specs[0], enumName);
  }
  if (one('subplotid')) {
    return K('sub', {base: specs[0].dflt ?? slot.key});
  }
  if (one('colorscale')) return K('scale');
  if (types.has('data_array')) {
    if (types.has('color') || types.has('colorlist')) return K('colors');
    if (types.size > 1) {
      notes.push(`${mold.name}.${slot.key}: data wins over ` +
        `${[...types].join(' ')}`);
    }
    return K('data');
  }
  if (types.has('colorlist')) {
    return types.has('color') ? K('colors') : K('colorlist');
  }
  if (types.has('color')) {
    if (!one('color')) return wrap(K('val'));
    return many ? K('colors') : K('color');
  }
  if (types.has('flaglist')) {
    if (!one('flaglist')) return wrap(K('val'));
    const values = specs.flatMap((s) => [...s.flags, ...(s.extras ?? [])]);
    addEnum(enumName, values, true, du);
    return K('flags', {name: enumName});
  }
  if (types.has('enumerated')) {
    const others = [...types].filter((t) => t !== 'enumerated');
    const specsE = specs.filter((s) => s.valType === 'enumerated');
    if (others.length === 0) return wrap(enumKind(specsE, enumName, du));
    if (others.every((t) => t === 'boolean')) {
      const withBool = specsE.map((s) => ({...s,
        values: [...s.values, true, false]}));
      return wrap(enumKind(withBool, enumName, du));
    }
    const e = enumKind(specsE, enumName, du);
    if (others.every((t) => t === 'string')) {
      return wrap(K('open', {name: e.name, of: K('t')}));
    }
    if (others.every((t) => ['number', 'integer'].includes(t))) {
      return wrap(K('open', {name: e.name, of: K('rd')}));
    }
    problems.push(`${mold.name}.${slot.key}: enum with ${others}`);
    return wrap(K('val'));
  }
  const numericTypes = ['number', 'integer', 'angle'];
  if ([...types].every((t) => numericTypes.includes(t))) {
    if (types.has('number') || types.has('angle')) return wrap(K('rd'));
    const signed = specs.some((s) => !(s.min >= 0));
    return wrap(K(signed ? 'sd' : 'ud'));
  }
  if (one('string')) return wrap(K('t'));
  if (one('boolean')) return wrap(K('f'));
  problems.push(`${mold.name}.${slot.key}: no kind for ${[...types]}`);
  return wrap(K('val'));
}

// StyleParam DUs some slot uses as a flaglist: their enumerated uses get
// schema names, so one name never means both.
const flagDUs = new Set();
for (const m of hoon.values()) {
  for (const slot of m.attrs.values()) {
    const du = styleParam(slot);
    if (du && slot.specs.some((s) => s.valType === 'flaglist')) {
      flagDUs.add(du);
    }
  }
}

for (const m of hoon.values()) {
  for (const slot of m.attrs.values()) slot.kind = slotKind(m, slot);
}

// Plotly palette names, from the schema's colorscale description.
const palette = schema.traces.scatter.attributes.marker.colorscale
  .description.match(/following list: ([A-Za-z,]+)\./)[1].split(',');
addEnum('colorscale', palette, false);
const keywordFile = fs.readFileSync(path.join(here,
  'plotly-net/CommonAbstractions/ColorKeyword.fs'), 'utf8');
const keywords = [...keywordFile.split('static member')[0]
  .matchAll(/^\s+\|\s+([A-Z][A-Za-z]+)\s*$/gm)].map((m) => m[1].toLowerCase());
addEnum('color-keyword', keywords, false);

// +|  Emit

const mold = (k) => {
  switch (k.k) {
    case 't': return '@t';
    case 'rd': return '@rd';
    case 'ud': return '@ud';
    case 'sd': return '@sd';
    case 'f': return '?';
    case 'val': return 'val';
    case 'json': return 'json';
    case 'data': return 'data';
    case 'color': return 'color';
    case 'colors': return 'colors';
    case 'colorlist': return '(list color)';
    case 'scale': return 'scale';
    case 'enum': return `${k.name}:sp`;
    case 'flags': return `(list ${k.name}:sp)`;
    case 'open':
      return k.of.k === 't' ? `(open ${k.name}:sp)` : `(open-num ${k.name}:sp)`;
    case 'ref': return `$@(${k.name}:sp ${k.ref}-ref)`;
    case 'many': return `(many ${mold(k.of)})`;
    case 'list': return `(list ${mold(k.of)})`;
    case 'tuple': {
      const faces = 'pqrstuvw';
      return `[${k.of.map((e, i) => `${faces[i]}=${mold(e)}`).join(' ')}]`;
    }
    case 'sub': return '@ud';
    case 'obj': return k.mold;
    case 'arr': return `(list ${k.mold})`;
    default: throw new Error(`mold for ${k.k}`);
  }
};

const kindNoun = (k) => {
  switch (k.k) {
    case 'enum': case 'flags': return `[%${k.k} %${k.name}]`;
    case 'open': return `[%open %${k.name} ${kindNoun(k.of)}]`;
    case 'ref': return `[%ref %${k.name} %${k.ref}]`;
    case 'many': case 'list': return `[%${k.k} ${kindNoun(k.of)}]`;
    case 'tuple': return `[%tuple ~[${k.of.map(kindNoun).join(' ')}]]`;
    case 'sub': return `[%sub '${k.base}']`;
    case 'obj': case 'arr': return `[%${k.k} %${k.mold}]`;
    case 'subplot': return `[%subplot '${k.key}' %${k.mold}]`;
    default: return `[%${k.k} ~]`;
  }
};

const byTag = (m) => [...m.attrs.values()]
  .sort((a, b) => a.tag < b.tag ? -1 : a.tag > b.tag ? 1 : 0);

// One `$%` case, tall when it will not fit in 80 columns.
const caseLines = (indent, tag, type, face = 'p') => {
  const wide = `${indent}[%${tag} ${face}=${type}]`;
  if (wide.length <= 80) return [wide];
  return [`${indent}$:  %${tag}`, `${indent}    ${face}=${type}`,
    `${indent}==`];
};

const order = [...hoon.values()].sort((a, b) => {
  const rank = (m) => m.trace ? 0 : m.name === 'layout' ? 2 :
    m.name === 'config' ? 3 : 1;
  return rank(a) - rank(b) || (a.trace && b.trace ? 0 :
    a.name < b.name ? -1 : 1);
});

// Layout gains its numbered subplots and template.
const layout = hoon.get('layout');
const extra = new Map();
extra.set('layout', [
  ...Object.entries(subplots).map(([key, [type, tag]]) =>
    ({tag, key, kind: K('subplot', {key, mold: moldNames.get(type)}),
      subplot: true})),
  {tag: 'template', key: 'template', kind: K('template')},
]);

function moldBlock(m) {
  const out = ['::'];
  const from = m.fsharp ? `F# ${m.fsharp}` :
    m.member ? `F# ${m.member}` : 'schema only';
  out.push(`::  ${from}: ${m.wheres[0]}${m.wheres.length > 1 ?
    ` and ${m.wheres.length - 1} more` : ''}`.slice(0, 80));
  out.push('::');
  out.push(`+$  ${m.name}  (list ${m.name}-attr)`);
  out.push(`+$  ${m.name}-attr`);
  const cases = [];
  for (const slot of byTag(m)) {
    cases.push(...caseLines('', slot.tag, mold(slot.kind)));
  }
  for (const e of extra.get(m.name) ?? []) {
    if (e.subplot) cases.push(`[%${e.tag} n=@ud p=${e.kind.mold}]`);
    else cases.push(`[%${e.tag} p=template]`);
  }
  cases.push('[%raw key=@t val=json]');
  cases.forEach((c, i) => out.push(`${i ? '      ' : '  $%  '}${c}`));
  out.push('  ==');
  return out;
}

const traceMolds = order.filter((m) => m.trace);
// sur/plot.hoon is hand-written down to the marker; keep that part.
const marker = '::  ---- translated:';
const surPath = path.join(desk, 'sur/plot.hoon');
const current = fs.readFileSync(surPath, 'utf8');
const cut = current.indexOf(marker);
if (cut < 0) throw new Error(`no "${marker}" line in sur/plot.hoon`);
const markerEnd = current.indexOf('\n::\n', cut);
const sur = [current.slice(0, markerEnd).trimEnd()];
sur.push('::', '+|  %traces', '::', '+$  trace');
traceMolds.forEach((m, i) => {
  sur.push(`${i ? '      ' : '  $%  '}[%${m.name} p=${m.name}]`);
});
sur.push('  ==');
for (const m of traceMolds) sur.push(...moldBlock(m));
sur.push('::', '+|  %objects');
for (const m of order.filter((x) => !x.trace)) sur.push(...moldBlock(m));
sur.push('::', '+|  %enumerations', '::', '++  sp',
  '  ::  Enumerations, after Plotly.NET\'s StyleParam module', '  ::',
  '  |%');
for (const name of [...enums.keys()].sort()) {
  const terms = [...enums.get(name).values.keys()];
  const wide = `  +$  ${name}  ?(${terms.map((t) => `%${t}`).join(' ')})`;
  if (wide.length <= 80) {
    sur.push(wide);
    continue;
  }
  sur.push(`  +$  ${name}`);
  terms.forEach((t, i) => sur.push(`${i ? '      ' : '    $?  '}%${t}`));
  sur.push('    ==');
}
sur.push('  --', '--', '');

// The table.
const cord = (s) => `'${s.replace(/\\/g, '\\\\').replace(/'/g, "\\'")}'`;
const jsonNoun = (j) => 's' in j ? `s+${cord(j.s)}` :
  'b' in j ? `b+${j.b ? '&' : '|'}` : `n+'${j.n}'`;
const tab = [
  '::  plot-table: how the walker encodes each plot attribute',
  '::',
  '::    Written by bin/schema/translate.mjs with sur/plot.hoon. For each',
  '::    mold: tag, JSON key, kind. For each enumeration: term, JSON value.',
  '::',
  '/-  plot',
  '|%',
  '++  traces',
  '  ::  trace tag -> plotly `type`',
  '  ::',
  '  ^-  (list [tag=@tas type=@t])',
];
traceMolds.forEach((m, i) => {
  tab.push(`${i ? '      ' : '  :~  '}[%${m.name} ${cord(m.trace)}]`);
});
tab.push('  ==', '::', '++  molds', '  ::  mold -> tag, JSON key, kind',
  '  ::',
  '  ^-  (list [mold=@tas attrs=(list [tag=@tas key=@t =kind:plot])])');
order.forEach((m, i) => {
  tab.push(`${i ? '      ' : '  :~  '}:-  %${m.name}`);
  const rows = byTag(m).map((s) =>
    `[%${s.tag} ${cord(s.key)} ${kindNoun(s.kind)}]`);
  for (const e of extra.get(m.name) ?? []) {
    rows.push(`[%${e.tag} ${cord(e.key)} ${kindNoun(e.kind)}]`);
  }
  rows.forEach((r, j) => {
    const line = `${j ? '          ' : '      :~  '}${r}`;
    if (line.length <= 80) return tab.push(line);
    const pad = j ? '          ' : '      :~  ';
    const mm = r.match(/^\[(%\S+) ('(?:[^'\\]|\\.)*') (.*)\]$/);
    tab.push(`${pad}:+  ${mm[1]}  ${mm[2]}`, `${' '.repeat(pad.length + 4)}` +
      mm[3]);
  });
  tab.push('      ==');
});
tab.push('  ==', '::', '++  enums', '  ::  enumeration -> term, JSON value',
  '  ::', '  ^-  (list [name=@tas values=(list [term=@tas val=json])])');
[...enums.keys()].sort().forEach((name, i) => {
  tab.push(`${i ? '      ' : '  :~  '}:-  %${name}`);
  [...enums.get(name).values].forEach(([t, j], k) => {
    tab.push(`${k ? '          ' : '      :~  '}[%${t} ${jsonNoun(j)}]`);
  });
  tab.push('      ==');
});
tab.push('  ==', '--', '');

const long = [...sur, ...tab].flatMap((l) => l.split('\n'))
  .filter((l) => l.length > 80);
if (long.length) problems.push(`${long.length} lines over 80 columns`);

const attrCount = [...hoon.values()].reduce((n, m) => n + m.attrs.size, 0);
console.log(`molds ${hoon.size}, attributes ${attrCount}, ` +
  `enumerations ${enums.size}`);
if (process.argv.includes('--notes')) for (const n of notes) console.log(n);
if (process.argv.includes('--tags')) {
  for (const m of hoon.values()) {
    for (const s of m.attrs.values()) {
      if (!s.params.length) console.log(`${m.name}.${s.key} %${s.tag}`);
    }
  }
}
for (const p of problems) console.log(`problem: ${p}`);
if (process.argv.includes("--enum")) console.log(enums.get(process.argv.at(-1)));
if (!process.argv.includes('--check')) {
  fs.writeFileSync(surPath, sur.join('\n'));
  fs.writeFileSync(path.join(desk, 'lib/plot-table.hoon'), tab.join('\n'));
}
process.exitCode = problems.length ? 1 : 0;
