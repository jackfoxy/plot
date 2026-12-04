# Plot Users Guide

Plot provides typed chart data for all 47 trace families, chart transforms,
subplot composition, templates, and figure JSON encoding and decoding.
Through Unit 9, 42 Plotly.NET constructors plus `quiver` cover 2D, matrix,
image, financial, derived, and domain charts. The workbench opens, edits,
runs, saves, and previews Hoon documents; the runner computes supported
histogram, contour, box, violin, and category-order calculations on the ship.
Further constructors, dedicated chart downloads, named-chart storage, and
chart scries remain pending.

## Contents

- [Getting started](#getting-started)
- [Your first chart](#your-first-chart)
- [Choosing a chart](#choosing-a-chart)
- [Preparing data](#preparing-data)
- [Styling and comparing series](#styling-and-comparing-series)
- [Encoding a figure](#encoding-a-figure)
- [Pokes and scries](#pokes-and-scries)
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
The map preferences are stored for future map support.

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

Constructors take data first and an attribute list last; `~` means no extra
options. Use `bubble:lib` for sized markers, `range:lib` for bounds around
a middle series, or the area and stacked constructors for filled charts.
`line:lib` builds a chart; `line:plot` is the line-style mold. Similarly,
`column:lib` builds a vertical `%bar` trace; there is no `column:plot` mold.

Use `image:lib` for pixel rows, `funnel:lib` or `stacked-funnel:lib` for
stages, `waterfall:lib` for changes, and `point-density:lib` to overlay
points on a density contour. See [Data and chart types](reference/data-and-chart-types.md)
for all constructor signatures and examples,
[Domain charts](reference/domain-charts.md) for hierarchy, flow, table, and
indicator data, and [Bar and column charts](reference/bar-and-column-charts.md).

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

## Styling and comparing series

Use `%name` on a trace and `with-title:lib`, `with-x-axis:lib`, and
`with-y-axis:lib` for labels and units. `with-marker:lib` and `with-line:lib`
style applicable traces. These transforms merge nested objects; arrays and
scalar settings replace earlier values. Available `set-` arms replace the
target object entirely. See [Styling](reference/styling.md).

Use `combine:lib` to combine charts on shared axes, or `grid:lib` and
`single-stack:lib` to arrange charts in panels. Eight templates are available
through `templates:lib`, including `light`, `dark`, and `plotly`. See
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
optional frames. Document display options are excluded. This is a library
interface; the app has no JSON download control yet. See [Output](reference/output.md).

## Pokes and scries

The local `%plot` agent accepts `%run`, `%cancel`, and `%settings` through
noun `%plot-command` pokes. To run a document:

1. Subscribe to `/result/[uid]` and wait for the watch acknowledgement.
2. Submit `%run` with that request identifier, a document path, and its text.
3. Receive one `%plot-update` fact containing figure JSON or diagnostics;
   the subscription then closes with a kick.

The path identifies the document; submitting text does not save a file.
Use a new identifier for each run. The runner accepts up to 256 KiB of
source and 8 MiB of figure JSON. Its CPU limit defaults to five seconds and
can be set from one second to one minute. A newer run replaces queued runs
for the same document path. `%cancel` removes a matching job when the agent
processes the command; jobs do not survive an agent reload.

Imports come from the `%plot` desk at a pinned revision. Documents cannot
scry ship data. Named-chart storage and chart scries remain pending. See
[Documents](reference/documents.md) and [Gall API](reference/gall-api.md)
for payloads, settings, queue behavior, and errors.

## Displaying and saving

The chart's `display` field accepts document titles, descriptions, and runtime
reference choices. These settings are implemented as data; HTML generation
is pending. See [Display options](reference/display-options.md).

Preview renders the returned figure with the desk's plotly.js runtime and
resizes with its pane. Unless the document specifies a template, the ship
adds the `plotly` template in light mode or `dark` in dark mode. Explicit
document templates take precedence over the workbench theme.

Tab switches, theme changes, and page reloads can redraw the last good
figure without rerunning. The agent keeps one figure per tab for up to 16
tabs; this cache is lost on agent reload. Save the document source for
lasting edits. Named-chart storage and dedicated JSON, standalone HTML,
PNG, and SVG download controls remain pending. See [Output](reference/output.md)
and [Image export](reference/image-export.md).

## Troubleshooting

| Symptom | Action or explanation |
|---|---|
| Preview says No chart | Open or create a document and select Run; the tab has no cached successful figure. |
| Preview stays unchanged after an error | The last good figure is kept; fix the reported source location and run again. |
| Changing theme does not change the chart | A template explicitly set by the document takes precedence. |
| Help cannot load the reference | The docs viewer must serve `/docs/d/plot/`. |
| `%linez` or another unknown enum fails to type-check | Use a supported value, such as `%lines` in a scatter `%mode`. |
| `point:plot` or `column:plot` cannot be found | Import `/+  lib=plot` and use `point:lib` or `column:lib`; `/-  plot` supplies molds. |
| `with-title:plot` cannot be found | Import `/+  lib=plot` and call `with-title:lib`; `/-  plot` supplies molds. |
| Earlier style settings disappear | A `set-` arm replaces its target; `with-` merges nested objects, but replaces arrays. |
| Decoded chart differs from its input noun | Attributes are sorted, data forms are normalized, and display options are excluded from figure JSON. |
| `%box` does not fit `trace:plot` | The Plot tag is `%box-plot`; renderer type names can differ. |
| Run poke acknowledged, but no figure arrives | Watch `/result/[uid]` before poking; results arrive as facts, not poke acknowledgements. |
| Document fails to compile or evaluate | Read the returned path, row, column, and text; row 1, column 1 can be a fallback. |
| Document cannot read ship data | Scries are blocked; supply data in the source. |
| Run stops at its CPU limit | Reduce the work or set an appropriate limit within 1–60 seconds; statistics also run under this limit. |
| Histogram result contains bar traces | The runner precomputes supported bins and sends bars for rendering. |
| Named-chart poke or scry fails | Named-chart commands and scry paths remain pending. |
| A large type error is slow to print outside the runner | Check smaller trace or style objects; the runner suppresses full expected/actual type renderings. |

## Further reading

- [Reference](reference.md): molds, core transforms, serialization, and pending features.
- [Chart molds](reference/chart-molds.md): exact chart fields and trace wrappers.
- [Values and data](reference/values-and-data.md): arrays, missing values, colors, and references.
- [About Plot](about.md): credits and licensing.
