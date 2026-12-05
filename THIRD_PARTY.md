# Third-party sources

- urui: copied using its sync tool; revision and hashes in `.urui-sync.json`.
  Its MIT+n license is preserved verbatim in `LICENSES/urui.txt`.
- Ace: bundled by urui; notice in `desk/web/ace/license.txt`.
- Markdown parser: bundled by urui from tinnus-napbus/urbit-markdown;
  existing source notices are retained.
- Standard Urbit libraries and marks: copied from the local graph-viz desk;
  source notices are retained. These are dependencies, not Plot implementation.
- Plotly.NET 6.0.0: F# sources vendored in `bin/schema/plotly-net/` as
  translator input, with their MIT license beside them. The translated part
  of `desk/sur/plot.hoon` and `desk/lib/plot-table.hoon` derive from them.
- plotly.js 4.3.1: `dist/plot-schema.json` vendored as
  `bin/schema/plot-schema.json`; the translated molds also derive from it.
  MIT license in `LICENSES/plotly-js.txt`.
- plotly.js 4.3.1 runtime: `dist/plotly.min.js` vendored unmodified as
  `desk/web/plotly/plotly.js` (renamed only), license beside it.
- plotly.js 4.3.1 partial bundles: `dist/plotly-finance.min.js`,
  `plotly-cartesian.min.js`, `plotly-geo.min.js`, `plotly-gl2d.min.js` and
  `plotly-gl3d.min.js` vendored unmodified as `finance.js`, `cartesian.js`,
  `geo.js`, `gl2d.js` and `gl3d.js` in `desk/web/plotly/` (renamed only);
  same license.
- plotly.js 4.3.1 geographic assets: `dist/plotly-geo-assets.js` vendored
  unmodified as `desk/web/plotly/geo-assets.js` (renamed only); same MIT
  license as the runtime, in `LICENSES/plotly-js.txt`.
- Open Sans map glyphs: Regular, Bold, Italic, and Bold Italic, ranges
  `0-255`, `256-511`, and `8192-8447`, from `fonts.openmaptiles.org`,
  vendored unmodified under `desk/web/glyphs/`. The Open Sans Apache 2.0
  license from `openmaptiles/fonts` is preserved in
  `desk/web/glyphs/license.txt` and `LICENSES/open-sans-glyphs.txt`.

The root MIT license applies to original Plot code, not a relicensing of
these third-party components.
