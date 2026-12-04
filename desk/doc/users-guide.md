# Plot Users Guide

Plot provides typed chart data for all 47 trace families, chart transforms,
subplot composition, templates, and figure JSON encoding and decoding.
Through Unit 5, the agent also compiles and evaluates chart documents,
returns figure JSON or diagnostics, and supports cancellation and CPU limits.
Chart constructors, the workbench editor and preview, downloads, named-chart
storage, and chart scries remain pending.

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
with `/+  lib=plot` for transforms. Build traces from attribute lists, then
apply transforms to the chart. The chart noun does not display itself.

Sign in to your ship and open `/apps/plot` for the current browser interface.
Documents, Chart, and Preview are empty panes. Help is configured to load
this desk's documentation through `/docs/d/plot/` when the docs viewer is
available; About content is provided as a fallback. Run, saving, and chart
preview are not wired up yet.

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
=/  readings  ^-  scatter:plot
  :~  [%x %rd ~[.~0 .~5 .~10 .~15]]
      [%y %rd ~[.~18 .~21 .~23 .~22]]
      [%mode ~[%lines %markers]]
      [%name 'Room A']
  ==
=/  chart  ^-  chart:plot
  [~[[%scatter readings]] ~ ~ ~ ~]
%+  pipe:lib  chart
:~  (with-title:lib 'Temperature')
    (with-x-axis:lib 1 ~[[%title ~[[%text 'Minutes']]]])
    (with-y-axis:lib 1 ~[[%title ~[[%text 'Degrees C']]]])
    (with-template:lib plotly:templates:lib)
==
```

The five chart fields are traces, layout, configuration, frames, and display
options. This example leaves the last three empty. `pipe:lib` applies its
transforms in order. Submit this source through the agent's `%run` command
to get figure JSON; the browser Run control is still pending.
See [Documents](reference/documents.md).

## Choosing a chart

| Question | Mold | Settings or data |
|---|---|---|
| How do two measurements relate? | `scatter:plot` | `%mode ~[%markers]` |
| How does a measurement change in order? | `scatter:plot` | `%mode ~[%lines]`, ordered coordinates |
| How do categories compare? | `bar:plot` | `%orientation %v` or `%h` |
| How are observations distributed? | `histogram:plot` | Samples and bin settings |
| How do group distributions compare? | `box-plot:plot` or `violin:plot` | Sample values and group labels |
| How does a value vary over a matrix? | `heatmap:plot` | `%z` with `%rd2` data |

For a bubble chart, use `scatter:plot` with marker sizes. There is no
separate point, line-chart, column, or bubble mold. `line:plot` contains line
styling. Convenience constructor arms are still pending.

See [Data and chart types](reference/data-and-chart-types.md) for all trace
families and [Bar and column charts](reference/bar-and-column-charts.md).

## Preparing data

Coordinates use `data:plot`: `%rd` for decimal values, `%t` for labels,
`%da` for dates, and `%rd2` for numeric matrices. Mixed values use `%val`;
`[%null ~]` represents a missing observation. Keep paired coordinates,
labels, sizes, and colors aligned. Missing values are not zero readings.

For example, `[%val ~[[%n .~18] [%null ~] [%n .~23]]]` describes three
positions with the middle reading absent. See [Values and data](reference/values-and-data.md).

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

The figure contains data, layout, config, and optional frames. Document
display options are excluded. This is a library interface; the app has no
JSON download control yet. See [Output](reference/output.md).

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

Figure JSON can be produced by the library now. Download controls for JSON,
standalone HTML, PNG, and SVG are pending. The plotly.js runtime is served
from the desk but is not yet connected to the Preview pane. See
[Output](reference/output.md) and [Image export](reference/image-export.md).

## Troubleshooting

| Symptom | Action or explanation |
|---|---|
| Empty panes or no Run control | Expected; chart editing and rendering are pending. |
| Help cannot load the reference | The docs viewer must serve `/docs/d/plot/`. |
| `%linez` or another unknown enum fails to type-check | Use a supported value, such as `%lines` in a scatter `%mode`. |
| `point:lib` cannot be found | Constructors are pending; use a `%scatter` trace with `%mode ~[%markers]`. |
| `with-title:plot` cannot be found | Import `/+  lib=plot` and call `with-title:lib`; `/-  plot` supplies molds. |
| Earlier style settings disappear | A `set-` arm replaces its target; `with-` merges nested objects, but replaces arrays. |
| Decoded chart differs from its input noun | Attributes are sorted, data forms are normalized, and display options are excluded from figure JSON. |
| `%box` does not fit `trace:plot` | The Plot tag is `%box-plot`; renderer type names can differ. |
| Run poke acknowledged, but no figure arrives | Watch `/result/[uid]` before poking; results arrive as facts, not poke acknowledgements. |
| Document fails to compile or evaluate | Read the returned path, row, column, and text; row 1, column 1 can be a fallback. |
| Document cannot read ship data | Scries are blocked; supply data in the source. |
| Run stops at its CPU limit | Reduce the work or set an appropriate limit within 1–60 seconds. |
| Named-chart poke or scry fails | Named-chart commands and scry paths remain pending. |
| A large type error is slow to print outside the runner | Check smaller trace or style objects; the runner suppresses full expected/actual type renderings. |

## Further reading

- [Reference](reference.md): molds, core transforms, serialization, and pending features.
- [Chart molds](reference/chart-molds.md): exact chart fields and trace wrappers.
- [Values and data](reference/values-and-data.md): arrays, missing values, colors, and references.
- [About Plot](about.md): credits and licensing.
