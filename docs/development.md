# Development boundaries

`sur/plot.hoon` owns every mold: application state and the hand-written
value molds above its `::  ---- translated:` line, the translated chart
molds below it. Never edit below the line; change `bin/schema/` inputs and
rerun `bin/schema/translate.mjs`, then `bin/schema/coverage.mjs`. Import it
faced (`/-  plot`), never `*plot`: it defines thousands of names.

`app/plot.hoon` owns chart state and the noun API; it binds no routes.
`app/plot-web.hoon` owns HTTP at `/apps/plot`. The page is built for each GET
with current settings; it is not cached. Other static assets use Eyre's
authenticated response cache, refreshed on load. `doc.toc` is served with
its documentation hash. `lib/plot-web.hoon` owns the shell configuration,
request parsers, and themed replies; `lib/plot-web-js.hoon` supplies browser
rendering, resize, and control wiring. Chart transforms, serialization,
document compilation, and queue operations live in separate libraries;
`sur/plot.hoon` owns their domain molds.

`lib/plot.hoon` exposes `plot-3d`, built on `plot-domain`, then `plot-2d`
and `plot-core`: 52 Plotly.NET constructors plus `quiver`, and the existing
transforms and templates. All are reached through `/+  lib=plot`.
`plot-domain` adds 11 domain constructors with no new statistical
completion pass; plotly.js renders their supplied data and layout.
`plot-3d` adds ten constructors, each with scene 1 and a perspective camera.
Scene and camera overrides use the existing `with-scene` transform; vector
fields, meshes, and scalar fields are rendered without new ship-side
calculations. The typed data and options are passed through to plotly.js.
Constructor options merge into defaults as typed trace attributes.
`plot-build` calls
`complete:plot-stats` after its chart product check and before JSON encoding,
under the evaluation CPU limit. Supported histogram, contour-level, box,
violin, and category-order calculations run on the ship; unsupported cases
remain renderer calculations. Pareto sorting/cumulative percentages and
residual-series construction happen in their constructor gates; image
constructors convert `argb:plot` pixel rows into RGBA data. The serializer
alone does not run the completion pass. See `desk/doc/reference/statistics.md`
for scope and fallbacks.

The browser draw helper records Preview's canvases before `Plotly.react`
or `Plotly.purge`. After replacement or clearing, it releases detached
canvases' WebGL contexts with `WEBGL_lose_context` when available. This
prevents removed 3D scenes from retaining contexts across tab switches;
connected canvases are left intact.

`%plot` handles local `%run`, `%cancel`, and `%settings` commands and sends
noun `%plot-update` results on `/result/[uid]`. Watch before poking. The
runner pins imports to one `%plot` revision, blocks document scries, and
bounds its parse and compile/evaluate/encode steps, including statistical
completion, with the CPU limit.
`/x/settings` scries the saved settings. `%plot-web` handles authenticated
POST `/files`, `/run`, `/cancel`, `/figure`, `/settings`, `/named`, and
`/watch` routes under `/apps/plot`. The urui `chart` store reads and writes
`.hoon` documents under
`/charts` in the `%plot` desk. The workbench edits, runs, saves, and previews
charts with `Plotly.react`; themes and diagnostics are prepared on the ship.
Superseded or inactive-tab results are answered `stale` by `%plot-web`.
`lib/plot-named.hoon` owns named-chart validation, revision checks, JSON
merge patches, and update JSON. `%plot` stores figures as supplied and
handles `%put`, `%patch`, `%add-traces`, and `%delete`. Watch `/charts` or
`/chart/[name]`; scry `/x/charts` or `/x/chart/[name]`. Chart scries use
`%plot-update`, which grows noun and JSON output; `%plot-command` stays noun.

`%plot-web` follows `/charts` and serves the Named charts explorer view.
`/named` holds a listing request until its change counter advances; `/watch`
holds a named figure request until a newer revision is available. Both
expire idle after 25 seconds. The web agent completes and themes named
figures for read-only preview without changing stored JSON. Unknown HTTP
routes are rejected; the page, API, and assets require authentication.

Runs return `output:plot`: completed figure JSON and the chart's display
options. Noun `%result` facts carry this pair; JSON updates and HTTP run
replies expose only the figure. `%plot-web` caches the output and download
name for each document tab. GET `/apps/plot/export.json` and `/export.html`
export the active document's last good output or current named chart,
themed, as attachments; no exportable selection returns 204. Both accept
`?theme=light` or `?theme=dark`, defaulting to light.

`lib/plot-sail.hoon` owns `fragment`, `page`, the fixed `init-js`, and
`bundle-for`. Sail builds the markup; script-safe figure JSON and the inline
runtime are inserted afterward without converting large texts to tapes.
The page honors display options and defaults to an inline renderer.
Bundle selection covers trace types in the figure and its frames, choosing
the smallest of the unmodified finance, cartesian, geo, gl2d, and gl3d
partials in `desk/web/plotly/`, or the full runtime. The bundle URLs under
`/apps/plot/plotly/` are cached static assets. The workbench still loads the
full runtime. Preview's PNG/SVG controls call `Plotly.downloadImage` in the
browser; JSON/HTML downloads are built on the ship.

Ship-side statistics are checked against plotly.js's own calculations:
development scripts, kept outside this repository, build original and
completed figures on a fake ship and draw both with the vendored bundle
offline.
Through Unit 8, 44 cases (bins, matrices, contour levels and drawn paths,
box statistics and shown points, violin density, axis ranges, categories,
bar gaps, z ranges) agree to a relative tolerance of `1e-12`. This covers
the checked cases, not every schema option.

Agent state is unversioned: `on-load` keeps saved charts and settings when
they fit the mold, otherwise starts with defaults. Active and queued jobs
are transient and cleared on agent reload. `%plot-web` keeps one last good
output and download name for each of up to 16 tabs in memory. Browser page
reloads can redraw these figures; reloading the agent clears them. See the desk's document
and Gall API references for limits and result delivery.

Urui source is copied, not symlinked. Update it using the upstream sync tool;
do not edit framework copies in this repository. Preserve dependency licenses.
