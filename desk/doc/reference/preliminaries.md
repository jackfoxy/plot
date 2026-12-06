# Preliminaries

Units 1–18 are complete: the chart data model, serializer, core library,
document runner, workbench, all 86 Plotly.NET constructors plus `quiver`, and
supported ship-side statistics are available. Named figures can be stored,
updated, watched, and previewed live. JSON, HTML, PNG, and SVG downloads
and Sail HTML builders are available. Frame helpers, playback menus, and
frame sliders are implemented. CSV upload, table previews, and declared CSV
sources are available, as are declared relations from the local `%obelisk`
agent. Arbitrary urQL queries are not supported by the source protocol.

## Contents

- [Availability](#availability)
- [Chart definitions](#chart-definitions)
- [Current limits](#current-limits)

## Availability

| Capability | Current status |
|---|---|
| `chart`, 47 trace families, layout, config, frames, display options | Implemented in `sur/plot.hoon` |
| Typed attributes, enums, colors, arrays, axis references | Implemented |
| Attribute-to-renderer mapping table | Implemented in `lib/plot-table.hoon` |
| Core transforms, composition, and templates | Implemented in `lib/plot-core.hoon` and `lib/plot-theme.hoon`; imported through `lib/plot.hoon` |
| Chart JSON encoder and decoder | Implemented in `lib/plot-json.hoon` |
| Chart constructors | All 86 Plotly.NET constructors plus `quiver`, exposed by `lib/plot.hoon`; includes Venn and UpSet set comparisons |
| Frames and animation | Frame, animation-option, menu, and slider helpers in `lib/plot-animate.hoon`; playback in Preview and HTML; see [control limits](animation.md#playback-controls) |
| Histogram, contour-level, box, violin, and category-order precomputations | Implemented for supported cases in `lib/plot-stats.hoon`; called by the runner before encoding |
| Document evaluation, queue, cancellation, CPU limits, diagnostics | Implemented in `lib/plot-build.hoon` and `lib/plot-job.hoon` |
| `%run`, `%cancel`, `%settings`, `/result/[uid]`, `/x/settings` | Implemented in `%plot`; noun command/update marks and settings scry |
| Named-chart commands, scries, and subscriptions | Implemented with revisions and caps; `%plot-update` grows JSON |
| Workbench editor, document file API, Run/Cancel, preview, settings | Implemented through `%plot-web` and urui; Named charts view previews published figures live and read-only |
| JSON and HTML downloads | Ship-built GET routes; `lib/plot-sail.hoon` builds fragments/pages and selects a covering renderer bundle |
| PNG and SVG downloads | Preview buttons export the rendered chart in the browser |
| Geo and tile maps | Constructors, bundled geo assets, blank map styles, local glyphs, and active remote tile/symbol settings |
| CSV data | Upload/edit/preview in the chart store; core documents receive declared CSV files as typed tables |
| Obelisk sources | Declared local relations, converted by aura and combined with CSV tables; no arbitrary urQL queries |
| Browser page and Help documentation integration | Implemented; page built per GET with current settings |

The schema baseline is plotly.js 4.3.1. The schema and source material used
for translation are in `bin/schema/`. The plotly.js 4.3.1 runtime is served
at `/apps/plot/plotly.js` and renders the Preview pane with `Plotly.react`.
The mapping table does not itself encode or render charts;
`lib/plot-json.hoon` uses it to encode and decode figures. The ship prepares
the preview theme and diagnostics before sending them to the browser.

## Chart definitions

All chart molds are in `sur/plot.hoon`: `chart:plot`, `trace:plot`,
`layout:plot`, `config:plot`, and `display-option:plot`. There is no separate
`sur/plotly.hoon` import. Enumerations are grouped in `sp:plot`.

Each trace or style object is a sparse attribute list. Supply the settings
you need; an omitted setting is not an explicit zero or false. When encoding
an attribute list directly, the last duplicate JSON key wins. Core
transforms additionally merge nested objects; arrays replace. See
[Core library](core-library.md).

Chart fields have concrete names: `traces`, `layout`, `config`, `frames`, and
`display`. Trace tags use Plot names, such as `%box-plot`, even when the
renderer uses another spelling. See [Chart molds](chart-molds.md).

## Current limits

Molds check data shape and allowed alternatives. They do not check coordinate
lengths, numeric ranges, matrix dimensions, or whether a shared style option
is supported by a particular trace. Chart validation is still pending.

`[%raw key val]` admits an explicit JSON attribute on trace and style objects.
It bypasses the typed attribute cases; it does not add renderer support.

The application is in development with unversioned saved state: a chart
map and settings. Named-chart commands update the saved map; settings can
be changed through `%settings`. Chart revisions count edits, not schema
versions. Evaluation jobs are transient and cleared on agent reload. Saved
document source lives in Clay; the browser can redraw
cached figures after a page reload while `%plot-web` remains running.
There is no chart migration or upgrade-compatibility contract. The
`%plot-web` agent serves the browser page; `%plot` holds state and serves
nothing over HTTP.

[Reference](../reference.md) · [Users Guide](../users-guide.md)
