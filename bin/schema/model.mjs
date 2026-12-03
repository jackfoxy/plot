// Join the 4.3.1 schema with the Plotly.NET member table.
//
// Walks every schema object from its root (trace, layout, config) and files
// its attributes under a mold. A mold is the F# object type that sets that
// key in the parent's F# member; failing that, the F# type the same key
// carries everywhere else in Plotly.NET; failing that, a schema-derived name.

import fs from 'node:fs';
import {readFSharp, readStyleParams} from './fsharp.mjs';

// Schema trace -> F# style member, Hoon trace name.
export const traces = {
  scatter: ['Trace2DStyle.Scatter', 'scatter'],
  scattergl: ['Trace2DStyle.Scatter', 'scatter-gl'],
  bar: ['Trace2DStyle.Bar', 'bar'],
  funnel: ['Trace2DStyle.Funnel', 'funnel'],
  waterfall: ['Trace2DStyle.Waterfall', 'waterfall'],
  histogram: ['Trace2DStyle.Histogram', 'histogram'],
  box: ['Trace2DStyle.BoxPlot', 'box-plot'],
  violin: ['Trace2DStyle.Violin', 'violin'],
  histogram2d: ['Trace2DStyle.Histogram2D', 'histogram-2d'],
  histogram2dcontour:
    ['Trace2DStyle.Histogram2DContour', 'histogram-2d-contour'],
  heatmap: ['Trace2DStyle.Heatmap', 'heatmap'],
  image: ['Trace2DStyle.Image', 'image'],
  contour: ['Trace2DStyle.Contour', 'contour'],
  ohlc: ['Trace2DStyle.OHLC', 'ohlc'],
  candlestick: ['Trace2DStyle.Candlestick', 'candlestick'],
  splom: ['Trace2DStyle.Splom', 'splom'],
  quiver: [null, 'quiver'],
  scatter3d: ['Trace3DStyle.Scatter3D', 'scatter-3d'],
  surface: ['Trace3DStyle.Surface', 'surface'],
  mesh3d: ['Trace3DStyle.Mesh3D', 'mesh-3d'],
  cone: ['Trace3DStyle.Cone', 'cone'],
  streamtube: ['Trace3DStyle.StreamTube', 'stream-tube'],
  volume: ['Trace3DStyle.Volume', 'volume'],
  isosurface: ['Trace3DStyle.IsoSurface', 'iso-surface'],
  carpet: ['TraceCarpetStyle.Carpet', 'carpet'],
  scattercarpet: ['TraceCarpetStyle.ScatterCarpet', 'scatter-carpet'],
  contourcarpet: ['TraceCarpetStyle.ContourCarpet', 'contour-carpet'],
  pie: ['TraceDomainStyle.Pie', 'pie'],
  funnelarea: ['TraceDomainStyle.FunnelArea', 'funnel-area'],
  sunburst: ['TraceDomainStyle.Sunburst', 'sunburst'],
  treemap: ['TraceDomainStyle.Treemap', 'treemap'],
  icicle: ['TraceDomainStyle.Icicle', 'icicle'],
  parcoords: ['TraceDomainStyle.ParallelCoord', 'parallel-coord'],
  parcats: ['TraceDomainStyle.ParallelCategories', 'parallel-categories'],
  sankey: ['TraceDomainStyle.Sankey', 'sankey'],
  table: ['TraceDomainStyle.Table', 'table'],
  indicator: ['TraceDomainStyle.Indicator', 'indicator'],
  choropleth: ['TraceGeoStyle.ChoroplethMap', 'choropleth'],
  scattergeo: ['TraceGeoStyle.ScatterGeo', 'scatter-geo'],
  scattermap: ['TraceMapboxStyle.ScatterMapbox', 'scatter-map'],
  choroplethmap: ['TraceMapboxStyle.ChoroplethMapbox', 'choropleth-map'],
  densitymap: ['TraceMapboxStyle.DensityMapbox', 'density-map'],
  scatterpolar: ['TracePolarStyle.ScatterPolar', 'scatter-polar'],
  scatterpolargl: ['TracePolarStyle.ScatterPolar', 'scatter-polar-gl'],
  barpolar: ['TracePolarStyle.BarPolar', 'bar-polar'],
  scattersmith: ['TraceSmithStyle.ScatterSmith', 'scatter-smith'],
  scatterternary: ['TraceTernaryStyle.ScatterTernary', 'scatter-ternary'],
};

// Members every F# trace also passes through.
const traceCommon = [
  'TraceStyle.TraceInfo', 'TraceStyle.TextLabel', 'TraceStyle.Selection',
];

// Numbered layout subplots: key -> [F# object, Hoon tag].
export const subplots = {
  xaxis: ['LinearAxis', 'x-axis'],
  yaxis: ['LinearAxis', 'y-axis'],
  scene: ['Scene', 'scene'],
  geo: ['Geo', 'geo'],
  map: ['Mapbox', 'map'],
  polar: ['Polar', 'polar'],
  ternary: ['Ternary', 'ternary'],
  smith: ['Smith', 'smith'],
  coloraxis: ['ColorAxis', 'color-axis'],
  legend: ['Legend', 'legend'],
};

// Schema bookkeeping keys, never attributes.
const skip = new Set([
  'role', 'editType', 'description', 'impliedEdits', 'uid_', 'items',
]);

const isAttr = (v) => v && typeof v === 'object' && 'valType' in v;
const isObject = (v) =>
  v && typeof v === 'object' && !('valType' in v) &&
  (v.role === 'object' || 'items' in v);

// The element spec of an array container (`annotations.items.annotation`).
function arrayItem(v) {
  if (!v.items || isAttr(v.items)) return null;
  const names = Object.keys(v.items);
  return names.length === 1 ? [names[0], v.items[names[0]]] : null;
}

export function buildModel(schemaPath, fsRoot, schemaOnly = []) {
  const schema = JSON.parse(fs.readFileSync(schemaPath, 'utf8'));
  const members = readFSharp(fsRoot);
  const styleParams = readStyleParams(fsRoot);
  const fsObject = (type) =>
    members.get(`${type}.style`) ?? members.get(`${type}.init`) ?? null;
  const objectOf = (ftype) => {
    const bare = ftype.replace(/^seq<(.*)>$/, '$1').trim();
    return fsObject(bare) ? bare : null;
  };

  // key -> the F# object type it carries across all of Plotly.NET
  const tally = new Map();
  for (const m of members.values()) {
    for (const k of m.keys) {
      for (const p of k.params) {
        const t = m.params.has(p) && objectOf(m.params.get(p));
        if (!t) continue;
        const c = tally.get(k.key) ?? new Map();
        c.set(t, (c.get(t) ?? 0) + 1);
        tally.set(k.key, c);
      }
    }
  }
  const keyType = new Map([...tally].map(([key, c]) => {
    const ranked = [...c].sort((a, b) => b[1] - a[1]);
    const tie = ranked.length > 1 && ranked[0][1] === ranked[1][1];
    return [key, tie ? null : ranked[0][0]];
  }));

  const molds = new Map();
  const mold = (id, fsharp) => {
    if (!molds.has(id)) {
      molds.set(id, {id, fsharp, attrs: new Map(), wheres: []});
    }
    return molds.get(id);
  };

  // key -> {params, ftypes} for the given F# members
  const keyIndex = (fmembers) => {
    const idx = new Map();
    for (const m of fmembers) {
      for (const k of m.keys) {
        const e = idx.get(k.key) ?? {params: [], ftypes: []};
        for (const p of k.params) {
          if (m.params.has(p) && !e.params.includes(p)) {
            e.params.push(p);
            e.ftypes.push(m.params.get(p));
          }
        }
        idx.set(k.key, e);
      }
    }
    return idx;
  };

  function visit(id, fsharp, spec, fmembers, where) {
    const m = mold(id, fsharp);
    m.wheres.push(where);
    const idx = keyIndex(fmembers);
    for (const [key, v] of Object.entries(spec)) {
      if (key.startsWith('_') || skip.has(key)) continue;
      if (!isAttr(v) && !isObject(v)) continue;
      const f = idx.get(key) ?? {params: [], ftypes: []};
      const slot = m.attrs.get(key) ??
        {key, params: [], ftypes: [], specs: [], wheres: []};
      f.params.forEach((p, i) => {
        if (slot.params.includes(p)) return;
        slot.params.push(p);
        slot.ftypes.push(f.ftypes[i]);
      });
      slot.wheres.push(`${where}.${key}`);
      m.attrs.set(key, slot);
      if (isAttr(v)) {
        slot.specs.push(v);
        continue;
      }
      const item = arrayItem(v);
      const child = item ? item[1] : v;
      const ftype = schemaOnly.includes(`${id}.${key}`) ? null :
        f.ftypes.map(objectOf).find(Boolean) ?? keyType.get(key) ?? null;
      const cid = ftype ?? `${id}/${key}`;
      slot.specs.push({object: cid, array: !!item});
      visit(cid, ftype, child, ftype ? [fsObject(ftype)] : [],
        `${where}.${key}${item ? `[]` : ''}`);
    }
  }

  for (const t of Object.keys(schema.traces)) {
    const [member, name] = traces[t] ?? [];
    if (!name) throw new Error(`no trace entry for ${t}`);
    const fm = [member, ...traceCommon].map((n) => n && members.get(n))
      .filter(Boolean);
    const attrs = {...schema.traces[t].attributes};
    delete attrs.type;
    visit(`trace/${name}`, null, attrs, fm, t);
    mold(`trace/${name}`).trace = t;
    mold(`trace/${name}`).member = member;
    const owned = schema.traces[t].layoutAttributes;
    if (owned) {
      visit('Layout', 'Layout', owned, [fsObject('Layout')], 'layout');
    }
  }
  const layout = schema.layout.layoutAttributes;
  const plain = Object.fromEntries(Object.entries(layout)
    .filter(([k]) => !(k in subplots) && k !== 'template'));
  visit('Layout', 'Layout', plain, [fsObject('Layout')], 'layout');
  for (const [k, [type]] of Object.entries(subplots)) {
    visit(type, type, layout[k], [fsObject(type)], `layout.${k}`);
  }
  visit('Config', 'Config', schema.config, [fsObject('Config')], 'config');
  return {schema, members, styleParams, molds};
}
