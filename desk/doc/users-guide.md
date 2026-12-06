# Plot Users Guide

Plot provides typed chart data for all 47 trace families, chart transforms,
subplot composition, templates, and figure JSON encoding and decoding.
Through Unit 18, all 86 Plotly.NET constructors plus `quiver` cover 2D, matrix,
image, financial, derived, domain, 3D, polar, Smith, ternary, carpet,
geographic/map charts, and set comparisons. The workbench opens, edits,
runs, saves, and previews Hoon documents; the runner computes supported
histogram, contour, box, violin, and category-order calculations on the ship.
Local agents can publish persistent named charts, which the workbench
previews live and read-only. JSON, standalone HTML, PNG, and SVG downloads
are available from Preview. Frame helpers and playback controls are available;
CSV upload, table previews, declared CSV sources, and local Obelisk
relation sources are available.

## Contents

- [Getting started](#getting-started)
- [Your first chart](#your-first-chart)
- [Choosing a chart](#choosing-a-chart)
- [Maps](#maps)
- [Animation](#animation)
- [Preparing data](#preparing-data)
- [CSV files](#csv-files)
- [Obelisk relations](#obelisk-relations)
- [Styling and comparing series](#styling-and-comparing-series)
- [Encoding a figure](#encoding-a-figure)
- [Pokes and scries](#pokes-and-scries)
- [Named charts](#named-charts)
- [Displaying and saving](#displaying-and-saving)
- [Troubleshooting](#troubleshooting)
- [Further reading](#further-reading)

## Getting started

Import `sur/plot.hoon` with `/-  plot` for the molds and `lib/plot.hoon`
with `/+  lib=plot` for constructors and transforms. Build a chart with a
constructor or trace attribute lists, then apply transforms. The chart noun
does not display itself.

Sign in to your ship and open `/apps/plot`.

1. Create a new chart from the Chart pane or open a saved document from
   the **Charts** tab of the **Plot explorer**. New charts start with a
   temperature example.
2. Edit the Hoon source, then select **Run** or press **Ctrl-Enter**.
   The figure appears in Preview; errors show text and an editor diagnostic.
3. Use **Save** (**Ctrl-S**) or **Save As** (**Ctrl-Shift-S**) to keep the
   source as a `.hoon` file under `/charts` in the `%plot` desk.

Run evaluates the current editor text without saving it. **Cancel** stops
an outstanding run when the agent can process the request. An error keeps
the last successful preview. Settings (**F2**) offers auto-run after edits,
a CPU limit in whole seconds from 1 to 60, and map network preferences.
Remote tile styles and non-circle map symbols each require their Settings
option. Both default off; blank maps and desk-hosted text glyphs work
without them.

Help (**F1**) loads this desk's documentation through `/docs/d/plot/` when
the docs viewer is available, with About content as a fallback.

## Your first chart

These readings pair elapsed time with temperature:

| Minutes | Degrees C |
|---|---|
| 0 | 18 |
| 5 | 21 |
| 10 | 23 |
| 15 | 22 |

The following document produces one named trace with lines and markers,
plus a title and two axis labels:

```hoon
/-  plot
/+  lib=plot
^-  chart:plot
=/  chart
  %^  line:lib
    [%rd ~[.~0 .~5 .~10 .~15]]
    [%rd ~[.~18 .~21 .~23 .~22]]
  ~[[%mode ~[%lines %markers]] [%name 'Room A']]
%+  pipe:lib  chart
:~  (with-title:lib 'Temperature')
    (with-x-axis:lib 1 ~[[%title ~[[%text 'Minutes']]]])
    (with-y-axis:lib 1 ~[[%title ~[[%text 'Degrees C']]]])
    (with-template:lib plotly:templates:lib)
==
```

The five chart fields are traces, layout, configuration, frames, and display
options. This example leaves the last three empty. `pipe:lib` applies its
transforms in order. Paste the source into a chart document and select
**Run**, or submit it through the agent's `%run` command to get figure JSON.
See [Documents](reference/documents.md).

## Choosing a chart

| Question | Constructor or mold | Data |
|---|---|---|
| How do two measurements relate? | `point:lib` | x and y coordinates |
| How does a measurement change in order? | `line:lib` or `spline:lib` | Ordered x and y coordinates |
| How do categories compare? | `column:lib` or `bar:lib` | Values, with category labels in options |
| How are observations distributed? | `histogram:lib` | Samples, orientation, and bin options |
| How do group distributions compare? | `box-plot:lib` or `violin:lib` | Samples, orientation, and group options |
| How does a value vary over a matrix? | `heatmap:lib`, `annotated-heatmap:lib`, or `contour:lib` | Matrix values; cell text for annotations |
| How do open/high/low/close values change? | `candlestick:lib` or `ohlc:lib` | Price series and coordinates |
| Which categories contribute most? | `pareto:lib` | Label/value pairs |
| How do observations compare with a reference? | `residual:lib` | x, observed y, and reference y |
| How does a vector field vary? | `quiver:lib` | x/y positions and u/v components |
| How do parts contribute to a whole? | `pie:lib`, `doughnut:lib`, or `funnel-area:lib` | Values with labels in options |
| How is a hierarchy divided? | `sunburst:lib`, `treemap:lib`, or `icicle:lib` | Labels, parents, and optional values |
| How do several dimensions relate? | `parallel-coord:lib` or `parallel-categories:lib` | Dimension attribute lists |
| How do quantities flow between nodes? | `sankey:lib` | Nodes and indexed links |
| How can I show exact values or a headline metric? | `table:lib` or `indicator:lib` | Header/cell columns, or a number and display modes |
| How do measurements relate in three dimensions? | `point-3d:lib`, `line-3d:lib`, or `bubble-3d:lib` | x/y/z coordinates; per-point sizes for bubbles |
| How does height vary across a grid? | `surface:lib` | Rows of heights; optional x/y coordinates |
| How can I draw a triangular surface? | `mesh-3d:lib` | Vertices and optional triangle indices |
| How does a 3D vector field flow? | `cone:lib` or `stream-tube:lib` | x/y/z positions and u/v/w components |
| Where does a scalar field reach a value? | `volume:lib` or `iso-surface:lib` | Grid coordinates and scalar values |
| Where are locations on a geographic projection? | `point-geo:lib`, `line-geo:lib`, or `choropleth:lib` | Longitude/latitude or location IDs and values |
| How can I show locations on a tile map? | `point-map:lib`, `choropleth-map:lib`, or `density-map:lib` | Longitude/latitude or GeoJSON features and values |
| How do two or three sets overlap? | `venn:lib` | Lists of element identifiers, one label per set, and text options |
| Which set combinations contain the most elements? | `upset:lib` | Lists of element identifiers, labels, and a minimum region size |

Most constructors take data first and an attribute list last; `~` means
no extra options. UpSet takes a minimum region size instead. Use `bubble:lib`
for sized markers, `range:lib` for bounds around
a middle series, or the area and stacked constructors for filled charts.
`line:lib` builds a chart; `line:plot` is the line-style mold. Similarly,
`column:lib` builds a vertical `%bar` trace; there is no `column:plot` mold.

Use `image:lib` for pixel rows, `funnel:lib` or `stacked-funnel:lib` for
stages, `waterfall:lib` for changes, and `point-density:lib` to overlay
points on a density contour. See [Data and chart types](reference/data-and-chart-types.md)
for all constructor signatures and examples,
[Domain charts](reference/domain-charts.md) for hierarchy, flow, table, and
indicator data, and [Bar and column charts](reference/bar-and-column-charts.md).

3D constructors create scene 1 with a perspective camera. Use
`with-scene:lib` to set its axes and camera, and `grid:lib` for separate
3D panels. These charts render with WebGL and support the usual downloads.
See [3D charts](reference/3d-charts.md) for complete source examples and
data-shape guidance.

Set comparisons take plain lists of cords as element identifiers and
one label per set. Duplicate identifiers count once within each set.
Venn shows fixed circles with counts; circle area does not encode set size.
UpSet shows exact membership regions, filtered by a minimum count, with
the full input-set sizes alongside. See [Set comparisons](reference/set-comparisons.md)
for complete documents and how to read the counts.

## Maps

Geo charts use bundled geographic assets; tile maps start with a blank
background and local text glyphs. Both take longitude before latitude.
Use `with-geo:lib` for projections and `with-map:lib` for map center, zoom,
and style. `choropleth:lib` colors geographic locations;
`choropleth-map:lib` colors supplied GeoJSON features on a tile map.

In **Settings** (**F2**), **Remote tile styles** permits a chosen remote
basemap, map sources, or GeoJSON URL. **Remote map symbols** permits marker
icons other than circles. Neither is needed for default blank maps with
text labels. A chart requesting a disabled resource is refused with a
message identifying the required setting; document errors include a source
location when available. The same settings apply to named previews and
JSON/HTML downloads.

Inline HTML exports embed geo assets. Map text glyphs remain ship-hosted,
so labels that work in Preview may be absent from HTML opened from disk.
Only the bundled glyph ranges are available locally. See
[Geo and map charts](reference/geo-and-map-charts.md) for examples and limits.

## Animation

Build named frames with `frame-of:lib`, passing the traces from each chart,
and append them with `with-frames:lib`. Add `play-button:lib` through
`with-update-menu:lib` and `frame-slider:lib` through `with-slider:lib`.
Use the same frame names in the controls; durations are milliseconds.
See [Frames and animation](reference/animation.md#animated-scatter-example)
for a complete animated scatter document.

After **Run**, use **Play** inside the chart or choose a slider step.
Playback happens in the browser without another run. HTML retains the
interactive frames and controls; PNG and SVG remain static images.
The current **Pause** button runs through registered frames at zero duration
instead of freezing the current frame; use the slider to select a frame.
The ship does not complete statistics inside frames, so prepare their data
consistently with the base chart.

## Preparing data

Coordinates use `data:plot`: `%rd` for decimal values, `%t` for labels,
`%da` for dates, and `%rd2` for numeric matrices. Mixed values use `%val`;
`[%null ~]` represents a missing observation. Keep paired coordinates,
labels, sizes, and colors aligned. Missing values are not zero readings.

For example, `[%val ~[[%n .~18] [%null ~] [%n .~23]]]` describes three
positions with the middle reading absent. See [Values and data](reference/values-and-data.md).

Running a document completes supported statistics before encoding: histograms
become bars or binned matrices, contours receive explicit levels, boxes
receive summary statistics, and violins receive bandwidth and span. Cases outside the supported precomputations
remain renderer calculations; missing values are not silently made zero.
See [Statistics](reference/statistics.md) for coverage and fallbacks.

## CSV files

Use **Upload a CSV table** in the **Plot explorer** to add a local `.csv`
file of at most 256 KiB. Use a lower-case filename such as `sales.csv`;
its stem must be a valid Hoon term using letters, digits, and hyphens.
The file is saved under `/charts`. Uploading a name already present can
replace that file without an overwrite dialog.

Upload opens a plain-text response. Return to the workbench and reload to
refresh the **Charts** tab. CSV files open in the existing Chart editor
as plain text. **Run** displays the current text as a table; **Save** keeps
the edited CSV. The bundled `sales.csv` demonstrates numeric columns,
missing values, and quoted text.

To chart a saved CSV, use a Hoon core document with `sources` declarations
and a `chart` gate. The agent reads the declared files and passes a map of
tables to that gate. Import `/+  csv=plot-csv` and use `column:csv` with
one table and a header string to get chart data. See
[CSV data sources](reference/csv-data.md#chart-a-saved-csv) for a complete
example using `/charts/sales/csv`.

Save CSV edits before running the consuming Hoon document. Unsaved text
in another tab is not read, and saving a CSV does not automatically rerun
its charts. Numeric columns become numeric arrays; empty cells remain
null, and a nonnumeric value makes that column text. Header names match
exactly, including case and spaces.

## Obelisk relations

With `%obelisk` installed and running on the same ship, a Hoon document
can chart a saved database relation. Add a `relations` arm returning
`(list obelisk-source:plot)`. Each entry is
`[name database namespace relation]`; for example,
`~[[%orders %shop %dbo %orders]]` reads `shop.dbo.orders` as `%orders`.
That relation must already exist in Obelisk.

The document's `chart` gate receives the same `(map @tas csv-table:plot)`
used for CSV sources. Retrieve the table by alias, then use `column:csv`
with a column-name cord. CSV files and multiple relations can share one
document; give each relation a unique alias. See
[Obelisk data sources](reference/obelisk-data.md#chart-a-relation) for a
complete chart example and the supported numeric, text, date, and boolean
column types.

Run the document again after database changes. Relation reads happen once
per run, so cached previews do not refresh automatically. Plot reads whole
relations; it does not accept arbitrary urQL query text. Plain charts and
CSV-only documents continue to work without Obelisk. Missing or stopped
Obelisk, unavailable relations, and unsupported column types produce
document diagnostics.

## Styling and comparing series

Use `%name` on a trace and `with-title:lib`, `with-x-axis:lib`, and
`with-y-axis:lib` for labels and units. `with-marker:lib` and `with-line:lib`
style applicable traces. These transforms merge nested objects; arrays and
scalar settings replace earlier values. Available `set-` arms replace the
target object entirely. See [Styling](reference/styling.md).

Use `combine:lib` to combine charts on shared axes, or `grid:lib` and
`single-stack:lib` to arrange charts in panels. Nine templates are available
through `templates:lib`, including `light`, `dark`, `plotly`, and `plot-dark`. See
[Composition](reference/composition.md) and [Core library](reference/core-library.md).

## Encoding a figure

Import `/+  pj=plot-json` alongside the chart library. Given a `chart:plot`
value named `chart`, `(en-chart:pj chart)` returns figure JSON with compact
numeric arrays; `(en-chart-decimal:pj chart)` uses plain numeric arrays.
`(script-safe:pj (en-chart:pj chart))` returns JSON text suitable for a
script element. `(de-chart:pj figure)` returns either `[%& chart]` or
`[%| error-tang]`.

Direct encoders serialize the chart as supplied; they do not compute
statistics. To match the runner, import `/+  stats=plot-stats` and encode
`(complete:stats chart)`. The figure contains data, layout, config, and
optional frames. Document display options are excluded from figure JSON.
Use **JSON** in Preview to download the prepared figure instead of calling
the encoder directly. See [Output](reference/output.md).

Map figures also pass through `offline:lib` in the runner and workbench;
plain encoding does not supply blank map styles or check network settings.
See [Geo and map charts](reference/geo-and-map-charts.md#library-preparation).

## Pokes and scries

The local `%plot` agent accepts `%run`, `%cancel`, and `%settings` through
noun `%plot-command` pokes. To run a document:

1. Subscribe to `/result/[uid]` and wait for the watch acknowledgement.
2. Submit `%run` with that request identifier, a document path, and its text.
3. Receive one `%plot-update` fact containing an `output:plot` (figure JSON
   and display options) or diagnostics;
   the subscription then closes with a kick.

The path identifies the document; submitting text does not save a file.
Use a new identifier for each run. Hoon evaluation accepts up to 256 KiB of
source and 8 MiB of figure JSON. Its CPU limit defaults to five seconds and
can be set from one second to one minute. A newer run replaces queued runs
for the same document path. `%cancel` removes a matching job when the agent
processes the command; jobs do not survive an agent reload.

Imports come from the `%plot` desk at a pinned revision. Documents cannot
scry ship data themselves, but may declare CSV files and local Obelisk
relations for the agent to read. CSV files share a revision selected after
import loading; relation reads are independent of that revision. A `%run` path
ending in `csv` previews the supplied text as a table; its byte limits
differ from Hoon evaluation. See [CSV data sources](reference/csv-data.md).
Local agents can separately publish named charts with
`%put`, `%patch`, `%add-traces`, and `%delete`, watch `/charts` or
`/chart/[name]`, and scry `/x/charts` or `/x/chart/[name]`. See
[Documents](reference/documents.md) and [Gall API](reference/gall-api.md)
for payloads, settings, queue behavior, and errors.

## Named charts

Open **Named charts** in the **Plot explorer** to see figures published by
local agents. Select a chart to preview it; its name and revision appear
in the status, and updates arrive live. This view is read-only: it does
not load editable Hoon source. Use **Run**, or select a different document
tab, to return Preview to the document workflow; selecting the tab that is
already open does not.

The publishing agent stores figure JSON with `%put`. `%patch` and
`%add-traces` require the current revision; a conflicting update is refused
so the caller can read the latest entry and retry. Named figures persist
in `%plot` state, separately from `.hoon` files and cached previews.
The store holds up to 100 charts, with names of at most 64 bytes and figures
of at most 8 MiB. A document run does not publish a named chart automatically.

The browser receives a statistically completed and themed view of the stored
figure. The stored JSON and its revision are unchanged by previewing.
See [Gall API](reference/gall-api.md#named-chart-storage) for publishing,
revision rules, and JSON update formats.

## Displaying and saving

The chart's `display` field supplies document titles, descriptions, and
runtime reference choices for HTML downloads. Run the document again after
changing these options. See [Display options](reference/display-options.md).

Preview renders the returned figure with the desk's plotly.js runtime and
resizes with its pane. Unless the document specifies a template, the ship
adds the `plotly` template in light mode or `plot-dark` in dark mode. Explicit
document templates take precedence over the workbench theme.

Tab switches, theme changes, and page reloads can redraw the last good
figure without rerunning. The agent keeps one figure per tab for up to 16
tabs; this cache is lost on agent reload. Save the document source for
lasting edits. Named charts instead retain the publisher's figure JSON
in `%plot` state.

Use the buttons in the Preview heading to download the chart:

| Button | Download |
|---|---|
| **JSON** | Figure data, layout, configuration, and optional frames, prepared on the ship |
| **HTML** | Interactive page with the selected renderer embedded by default |
| **PNG** | Raster image of the rendered chart |
| **SVG** | Scalable image; some chart content may remain raster |

JSON and HTML use the selected document's last successful run or the
current named chart, with the workbench theme. Edits need a successful
**Run** before they appear in downloads. HTML retains a document's display
options; JSON does not. Named-chart downloads use the completed, themed
figure without changing its stored revision.

JSON/HTML filenames use the document's name, `chart` for a draft, or the
named chart's name. Images use `chart.png` or `chart.svg`. Default HTML can
open offline when the chart needs no additional assets. A linked renderer
loads only when the page is served from the ship to a logged-in browser, not
from a downloaded file; external images still need their resources. See [Output](reference/output.md)
and [Image export](reference/image-export.md).

## Troubleshooting

| Symptom | Action or explanation |
|---|---|
| Preview says No chart | Open or create a document and select Run; the tab has no cached successful figure. |
| Preview stays unchanged after an error | The last good figure is kept; fix the reported source location and run again. |
| Download contains earlier edits | Run successfully again; JSON/HTML use the last successful output. |
| JSON/HTML button downloads nothing | Run a document or select an existing named chart; no exportable selection returns HTTP 204. |
| Map requests Remote tile styles or Remote map symbols | Enable the named setting if desired, or use a blank style, inline GeoJSON, and circle markers. |
| Map export returns HTTP 409 | The selected figure conflicts with current map network settings. |
| Map text is missing | Check the bundled glyph ranges; exported HTML opened from disk cannot reach the ship's glyph route. |
| Downloaded HTML cannot load its renderer | Use the default `%inline` reference for a portable renderer; `%link` works only when the page is served from the ship, and `%none` needs a supplied runtime. |
| Changing theme does not change the chart | A template explicitly set by the document takes precedence. |
| A subplot or colorbar stays light in dark mode | The document sets a template, such as `dark`, which styles only Cartesian axes; remove it to use the workbench theme, or use `plot-dark:templates:lib`. |
| X/y axis labels do not change on a 3D chart | Set `%x-axis` and `%y-axis` inside `with-scene:lib`; Cartesian axis transforms target other axes. |
| Help cannot load the reference | The docs viewer must serve `/docs/d/plot/`. |
| `%linez` or another unknown enum fails to type-check | Use a supported value, such as `%lines` in a scatter `%mode`. |
| `point:plot` or `column:plot` cannot be found | Import `/+  lib=plot` and use `point:lib` or `column:lib`; `/-  plot` supplies molds. |
| `with-title:plot` cannot be found | Import `/+  lib=plot` and call `with-title:lib`; `/-  plot` supplies molds. |
| Earlier style settings disappear | A `set-` arm replaces its target; `with-` merges nested objects, but replaces arrays. |
| Decoded chart differs from its input noun | Attributes are sorted, data forms are normalized, and display options are excluded from figure JSON. |
| Venn fails on its inputs | Supply exactly two or three sets and the same number of labels. |
| Venn label or count is absent | Empty regions have no text; a set label appears only in its nonempty exclusive region. |
| UpSet reports no intersection reaches the minimum size | Lower the minimum or supply nonempty sets; counts are for exact membership regions. |
| `frame-of:lib` rejects a chart value | Pass `traces.chart`, not the complete chart or a list of charts. |
| Frames are present but no controls appear | Attach the menu and slider helpers; `with-frames` only adds frame definitions. |
| Pause jumps through frames | This is the current helper's null-frame behavior; select the desired slider step. |
| `%box` does not fit `trace:plot` | The Plot tag is `%box-plot`; renderer type names can differ. |
| Run poke acknowledged, but no figure arrives | Watch `/result/[uid]` before poking; results arrive as facts, not poke acknowledgements. |
| Document fails to compile or evaluate | Read the returned path, row, column, and text; row 1, column 1 can be a fallback. |
| Document cannot read ship data | Scries are blocked; supply inline data or declare saved CSV files and local Obelisk relations. |
| CSV-backed chart uses old values | Save the CSV, then rerun the Hoon document; unsaved edits and cached previews are not refreshed automatically. |
| CSV reports a repeated header or wrong field count | Give columns distinct names and keep each row the same width as the header. |
| CSV column lookup fails | Retrieve one table by its source alias, then call `column:csv` with the exact header cord, such as `'sales'`. |
| Uploaded CSV is not listed | Return from the text response and reload the workbench to refresh Charts. |
| Obelisk is not installed or not running | Start it locally for relation-backed charts; other documents do not require it. |
| Obelisk cannot read a relation | Check its database, namespace, relation name, and access. |
| Obelisk rejects a column type | Every column must have a supported aura, even columns the chart does not use. |
| Relation-backed chart uses old values | Run the Hoon document again after changing database data. |
| Source is declared twice | Give each relation an alias distinct from all other relations and CSV sources. |
| Run stops at its CPU limit | Reduce the work or set an appropriate limit within 1–60 seconds; statistics also run under this limit. |
| Histogram result contains bar traces | The runner precomputes supported bins and sends bars for rendering. |
| Named-chart patch reports a revision conflict | Read the latest entry, recompute the change, and submit its current revision. |
| Named-chart publish fails | Check local-ship access, the name and figure size limits, and that Plot can decode the figure. |
| Named charts is empty | A local agent must publish a figure with `%put`; saving or running a source document does not publish it. |
| Named chart reports deleted | Its publisher removed it; select another chart or return to a document. |
| A large type error is slow to print outside the runner | Check smaller trace or style objects; the runner suppresses full expected/actual type renderings. |

## Further reading

- [Reference](reference.md): molds, core transforms, serialization, and pending features.
- [Chart molds](reference/chart-molds.md): exact chart fields and trace wrappers.
- [Values and data](reference/values-and-data.md): arrays, missing values, colors, and references.
- [3D charts](reference/3d-charts.md): 3D data shapes, scene styling, cameras, and examples.
- [About Plot](about.md): credits and licensing.
