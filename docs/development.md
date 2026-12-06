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

`lib/plot.hoon` exposes `plot-animate`, built on `plot-composite`, `plot-map`,
`plot-polar`, `plot-3d`, `plot-domain`, `plot-2d`, and `plot-core`: all 86 Plotly.NET
constructors plus `quiver`, and the existing transforms and templates.
All are reached through `/+  lib=plot`.
`plot-animate` adds `frame-of`, `with-frames`, `animation`, `play-button`,
and `frame-slider`, plus JSON name-array helper `frame-names`. Frames take
trace lists, not charts; `with-frames` appends after existing frames.
Controls are typed layout values attached with the existing menu/slider
transforms. Their durations are milliseconds; animation options use equal
frame/transition durations, redraw enabled, and immediate mode. Built-in
controls use linear easing and do not set `sliders[].transition`.
The renderer plays the encoded frames in Preview and HTML without another
ship request. Statistics completion, map network preparation, and geo-asset
detection do not traverse frame contents; bundle selection does.
The current Pause helper emits `[null, options]` with duration 0. The
vendored renderer interprets null as all registered frames, so this does
not freeze playback. Keep that limitation visible in the animation docs.
`plot-domain` adds 11 domain constructors with no new statistical
completion pass; plotly.js renders their supplied data and layout.
`plot-3d` adds ten constructors, each with scene 1 and a perspective camera.
Scene and camera overrides use the existing `with-scene` transform; vector
fields, meshes, and scalar fields are rendered without new ship-side
calculations. The typed data and options are passed through to plotly.js.
`plot-polar` adds 21 polar, Smith, ternary, and carpet constructors;
`plot-map` adds 11 geo/tile-map constructors. `contour-carpet` uses the
existing contour-level completion. Map constructors leave the basemap
style to `offline:plot-map` rather than choosing remote OpenStreetMap tiles.
`plot-composite` adds Venn and UpSet. Its `membership` helper deduplicates
each cord list and counts exact membership regions across the union.
Venn uses fixed circle shapes and a text scatter trace; UpSet sorts and
filters regions by count, then builds bars and a dot matrix on fixed axis
domains. These calculations run in the constructor, before encoding or
the separate statistics pass. UpSet has no trace options or optional
Plotly.NET `SetData` charts. Venn's options style its text trace.
Where supplied, constructor options merge into defaults as typed trace attributes.
`plot-build` calls
`complete:plot-stats` after its chart product check and before JSON encoding,
under the evaluation CPU limit. Supported histogram, contour-level, box,
violin, and category-order calculations run on the ship; unsupported cases
remain renderer calculations. Pareto sorting/cumulative percentages and
residual-series construction happen in their constructor gates; image
constructors convert `argb:plot` pixel rows into RGBA data. The serializer
alone does not run the completion pass. See `desk/doc/reference/statistics.md`
for scope and fallbacks.

After encoding, `plot-build` calls `offline:plot-map` with the current
remote tile/symbol settings. It reports refusals as located errors, searching
for the first matching `%term` or quoted value, with a 1:1 fallback.
`served:plot-web` rechecks cached and named figures and export downloads
before theming. Named storage stays unchanged. Missing/white-bg map styles
become blank styles with the desk glyph URL. The blank style includes an
unused GeoJSON source because plotly.js 4.3.1 drops an empty `sources`
object during `Plotly.react`, which MapLibre then rejects. `shade:plot-map`
recolors that style for the automatic dark theme; `plot-dark` supplies no
remote map style. These checks inspect top-level traces and map layout,
not arbitrary embedded scripts or every browser request.

`scatter-geo`, `choropleth`, and `choropleth-map` have `json` `%geo-json`
attributes, generated from `bin/schema/names.json`, so callers can supply
whole FeatureCollections. Keep those mappings in the schema inputs.

The browser draw helper records Preview's canvases before `Plotly.react`
or `Plotly.purge`. After replacement or clearing, it releases detached
canvases' WebGL contexts with `WEBGL_lose_context` when available. This
prevents removed 3D scenes from retaining contexts across tab switches;
connected canvases are left intact.

`%plot` handles local `%run`, `%cancel`, and `%settings` commands and sends
noun `%plot-update` results on `/result/[uid]`. Watch before poking. The
runner pins imports to one `%plot` revision, blocks document scries, and
bounds Hoon preparation, declaration evaluation, and chart evaluation/
encoding separately with the CPU limit, including statistical completion.

`sur/plot.hoon` adds `csv-source` (`[name=@tas path=path]`) and `csv-table`
(`(map @t data)`), avoiding collisions with document `source` and trace
`table`. `obelisk-source` adds `[name database namespace relation]`, all
`@tas`. `declared:plot-build` evaluates the body and reads its optional
`sources` and `relations` arms, returning the pair of declaration lists;
chart-valued documents declare nothing. After imports have loaded,
`%plot` chooses a Clay revision for all declared CSV scries, parses the
files with `csv-tables`, and obtains any declared relations before calling
`run` with the resulting table map.
This revision is selected separately from the earlier import revision.
File reads check existence with `%cu` before `%cx`; a missing CSV becomes
`cannot read <path>` instead of aborting the event without reporting a result.
The body is evaluated again in `run`; a core's `chart` gate receives
`(map @tas csv-table)` under the same virtualized evaluation mechanism.
Declared CSV reads and parsing are outside the explicit `%jinx` guards.

`lib/plot-obelisk.hoon` checks local `%obelisk` liveness via `%gu`; documents
without `relations` skip that dependency. The agent watches
`/obelisk/<database>/<namespace>/<relation>` on one
`/relation/<token>/<index>` wire per declaration. Obelisk's read path
returns one relation fact and a kick. Use this path rather than its shared
`/server` command replies; Plot submits no urQL text. This avoids the
cross-agent `%gx` scry that failed to answer inside the Plot agent event.

The `%relations` work state keeps CSV tables, declarations, imports, and
replies indexed by declaration. `take-relation` ignores stale job tokens,
reports nacks and kicks before a fact, and converts successful replies.
`merge:plot-build` adds relation tables after CSV tables, rejecting any
relation alias already present. Repeated CSV aliases still use the last
file. Once all replies arrive, `%tabled` schedules `run` on a Behn tick
under `%jinx`. Relation conversion in `on-agent` is outside that guard;
waiting has no runner timeout. Relations have no shared snapshot timestamp
or explicit size cap. Cancellation clears the active job, and later
replies cannot complete it.

The adapter checks a local subset of Obelisk's relation mold in
`sur/plot.hoon`: one column set and indexed rows. Numeric auras `%ud`,
`%sd`, and `%rd` convert to `%rd`; `%t`, `%ta`, and `%tas` to `%t`; `%da`
and `%f` retain date/boolean arrays. A cell missing from a reply produces
`%val` with nulls; Obelisk returns defaults for columns added later. Every
column is converted; unsupported auras fail by column name.
The result is `csv-table`, so documents read it with `column:csv` from their
own `/+  csv=plot-csv` import. See the [Obelisk reference](../desk/doc/reference/obelisk-data.md).

`lib/plot-csv.hoon` owns quoting, row-width/header checks, column inference,
and accessors. It emits `%rd` or `%t`, using `%val` when cells are missing;
all nonempty cells must parse numerically for a numeric column. Headers
are exact cords. `mar/csv.hoon` stores CSV as a cord and converts text/MIME.
The current sample is `desk/charts/sales.csv`. A source path ending in
`csv` takes the CPU-limited `csv-run` shortcut at job start: parse the
submitted text and construct a table trace in header order. It does not
apply the Hoon source/figure byte caps or read the file from that path.

`/x/settings` scries the saved settings. `%plot-web` handles authenticated
POST `/files`, `/run`, `/cancel`, `/figure`, `/settings`, `/named`, and
`/watch` as JSON, plus multipart POST `/upload`, under `/apps/plot`.
The urui `chart` store reads and writes `.hoon` and `.csv` files under
`/charts` in the `%plot` desk. The workbench edits, runs, saves, and previews
charts with `Plotly.react`; themes and diagnostics are prepared on the ship.
Superseded or inactive-tab results are answered `stale` by `%plot-web`.

CSV uses the existing document store/editor, a `%cord` codec, and
`ace/mode/text`. `upload-form` posts a `file` part to `/upload`;
`lib/multipart.hoon` decodes it. The route validates a `.csv` filename,
`@tas` stem, and 256 KiB file limit, then uses `feel:space:userlib` and a
Clay `%info` card to write `/charts/<stem>/csv`. It can replace an existing
file and does not parse CSV or use the urui save-conflict protocol. HTTP 200
is plain text sent with the write card, without waiting for a Clay ack.
The form navigates to that response; the user reloads the workbench to
refresh the tree.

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

`page:plot-sail` takes a fourth argument, `(unit @t)`, for geo assets. Geo
HTML puts those assets and `geo-glue` before the renderer, inline or linked.
The unmodified `plotly-geo-assets.js` is vendored as
`desk/web/plotly/geo-assets.js`, cached at `/apps/plot/plotly/geo-assets.js`.
Workbench figure replies carry a `geo` boolean; JS loads the assets on the
first geo figure, retaining the renderer reference while the asset script
replaces `window.Plotly`, then restores it and sets `window.PlotlyGeoAssets`.

GET `/apps/plot/glyphs/{fontstack}/{range}.pbf` reads glyph octets from Clay
through `mar/pbf.hoon`. `glyph:plot-web` resolves the font stack to the
bundled Open Sans faces and ranges; missing ranges/files return empty
HTTP 200 responses. Glyphs are unmodified third-party assets in
`desk/web/glyphs/` with their Apache 2.0 license. They are not embedded in
HTML exports, so map text in a downloaded file cannot reach the glyph
route. Geo HTML and default blank maps without text can render offline.
Export refusals under current map settings return HTTP 409 with text.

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
