# Plot Users Guide

Plot is an Urbit plotting application. The `%plot` Gall agent holds chart
state and runs chart documents. The `%plot-web` agent serves the workbench.
Chart features are planned and not yet implemented; this guide describes the
planned behavior and marks what exists now.

## Contents

- [Getting started](#getting-started)
- [The workbench](#the-workbench)
- [Pokes and scries](#pokes-and-scries)
- [Your first chart](#your-first-chart)
- [Choosing a chart](#choosing-a-chart)
- [Comparing series](#comparing-series)
- [Displaying and saving](#displaying-and-saving)
- [Troubleshooting](#troubleshooting)
- [Further reading](#further-reading)

## Getting started

Sign in to your ship and open `/apps/plot`. The page requires an
authenticated session. Today it shows the workbench shell with empty panes
and a Help dialog.

Names use lowercase Hoon terms with hyphens; see
[Naming](reference/preliminaries.md#naming). Constructors and transforms are
arms such as `point:plot` and `with-title:plot`. Charts are values of the
`chart:plot` mold.

## The workbench

The page has three panes, planned as:

| Pane | Planned content |
|---|---|
| Documents | Chart documents in the `%plot` desk, with a starter document |
| Chart | Hoon editor with Run, Cancel, and error markers |
| Preview | Rendered chart, updated after each successful run |

Help opens this guide and the reference. Panes are empty in the current
version.

## Pokes and scries

A **poke** sends a marked payload to an agent to request an action. A
**scry** reads information the agent exposes at a path without changing its
state or starting work.

| Interaction | Planned role | Current status |
|---|---|---|
| Poke | Run a document, store a named chart, or cancel a run | No chart commands |
| Scry | Read a named chart or the list of charts | No chart paths |

A poke acknowledgement reports success or failure; it does not carry a chart.
Results arrive on a subscription that the caller opens. See the
[Gall API reference](reference/gall-api.md).

## Your first chart

Choose data, build a chart, apply styling, then display it. In the planned
workbench, a chart document does all of this in one Hoon expression:

```hoon
/-  plotly
/+  plot
%+  pipe:plot
  (point:plot [%rd ~[.~0 .~5 .~10]] [%rd ~[.~18 .~21 .~23]] ~)
:~  (with-title:plot 'Temperature')
    (with-x-axis-style:plot 'Minutes')
==
```

For example, imagine these measurements:

| Elapsed time (minutes) | Temperature (°C) |
|---|---|
| 0 | 18 |
| 5 | 21 |
| 10 | 23 |
| 15 | 22 |

Use time for x and temperature for y. `point:plot` builds the observations.
`with-title:plot` and `with-x-axis-style:plot` each take a chart and return a
new one. Include units so a reader can interpret the numbers.

Transforms do not change the chart they receive; each returns a new value.
See [Documents](reference/documents.md) and
[Chart molds](reference/chart-molds.md).

## Choosing a chart

Start with the question the data should answer:

| Question | Constructor | Example |
|---|---|---|
| How do two measurements relate? | `point:plot` | Time against temperature |
| How does a measurement change in order? | `line:plot` | A sequence of readings |
| How do categories compare? | `column:plot` or `bar:plot` | Orders by product |
| How are observations distributed? | `histogram:plot` | Delivery times |
| How do groups' distributions compare? | `box-plot:plot` | Delivery times by carrier |
| How does a value vary over a matrix? | `heatmap:plot` | Counts by day and hour |

See [Data and chart types](reference/data-and-chart-types.md) and
[Bar and column charts](reference/bar-and-column-charts.md).

Keep paired coordinates aligned. For a time series, prepare observations
in time order; for categories, choose an order that makes comparisons easy.
Do not substitute zero for a missing measurement unless zero is its actual
meaning.

## Comparing series

Give each series a distinct name, such as “Room A” and “Room B”. A series is
represented by a trace. Use compatible units when comparing traces on the
same axes.

`combine:plot` puts the traces of several charts into one chart with a
combined layout. `grid:plot` places charts in rows and columns as separate
panels. Choose a combined chart for direct comparison, or a grid when panels
need separate coordinate systems. Apply shared layout styling after
combining. See [Composition](reference/composition.md).

## Displaying and saving

The preview shows the chart rendered by the plotly.js 4.3.1 runtime served by
the desk. The runtime and the preview work offline.

The workbench offers downloads of PNG, SVG, figure JSON, and a standalone
HTML document. The browser produces them from the current preview. An image
does not keep hover, zoom, or trace selection; keep the JSON if you want to
edit later. See [Output](reference/output.md),
[Image export](reference/image-export.md), and
[Display options](reference/display-options.md).

Plot does not save charts in the first release. Chart documents are saved in
the `%plot` desk as Clay files, through the Documents pane.

## Troubleshooting

| Symptom | Explanation or action |
|---|---|
| A chart poke is rejected | No chart commands are implemented yet. |
| A chart scry fails | No public chart paths are implemented yet. |
| A document reports `syntax` or `type` | Fix the source or the product; see [Documents](reference/documents.md). |
| A document reports `limit` | The document is too large or too slow. Simplify it. |
| A run was replaced or cancelled | A newer run or a cancel command stopped it. Run it again. |
| Help does not show the reference | The reference loads when the docs viewer is installed. |

## Further reading

- [Plot reference](reference.md): molds, arms, documents, and the Gall API.
- [Chart molds](reference/chart-molds.md): chart structure and data preparation.
- [About Plot](about.md): credits and licensing.
