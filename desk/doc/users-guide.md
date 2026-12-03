# Plot Users Guide

Plot is an Urbit plotting application. This guide introduces charting through
a Gall API of pokes and scries. Chart operations are not implemented yet;
the charting sections explain the source model for that interface.

## Contents

- [Getting started](#getting-started)
- [Pokes and scries](#pokes-and-scries)
- [Your first chart](#your-first-chart)
- [Choosing a chart](#choosing-a-chart)
- [Comparing series](#comparing-series)
- [Displaying and saving](#displaying-and-saving)
- [Troubleshooting](#troubleshooting)
- [Further reading](#further-reading)

## Getting started

The `%plot` Gall agent is the application entry point. Chart commands belong
in pokes; read-only queries belong in scries. The current agent does not
expose chart command marks, payload types, or scry paths. There is no
executable chart quick start yet.

Names use lowercase Hoon terms and member-first dotted paths; see
[Naming](reference/preliminaries.md#naming). Chart kinds are molds;
transformations are arms. These names are documentation vocabulary until
the corresponding definitions are implemented.

## Pokes and scries

A **poke** sends a marked payload to an agent to request an action. A
**scry** reads information the agent exposes at a path without changing its
state or starting work.

| Interaction | Role in a chart API | Current Plot status |
|---|---|---|
| Poke | Submit data, request chart changes, or request rendering | No chart commands defined |
| Scry | Read an exposed chart definition or retained result | No chart paths defined |

A poke acknowledgement reports success or failure of the poke; it does not
carry a chart result. Reading a result through a scry requires the agent to
retain and expose it. Plot currently defines neither that storage nor a
result-delivery protocol. See the [Gall API reference](reference/gall-api.md).

## Your first chart

Choose data, construct a chart, apply styling, then request output.
In a Gall interface, command payloads describe the requested
chart operations and scries read exposed state. Plot has no corresponding
payload types or paths yet.

For example, imagine these measurements:

| Elapsed time (minutes) | Temperature (°C) |
|---|---|
| 0 | 18 |
| 5 | 21 |
| 10 | 23 |
| 15 | 22 |

Use time for x and temperature for y. The mold `point.chart` describes
paired observations. The arms `with-title.chart`, `with-x-axis-style.chart`,
and `with-y-axis-style.chart` describe transformations that add a title and
axis labels. Include units so a reader can interpret the numbers.

A mold describes data; an arm computes a value. In Hoon, transformations
produce new nouns rather than mutating existing nouns. Persisting a changed
chart would require a poke. See [Chart molds](reference/chart-molds.md) and
[Styling](reference/styling.md).

## Choosing a chart

Start with the question the data should answer:

| Question | Mold | Example |
|---|---|---|
| How do two measurements relate? | `point.chart` | Time against temperature |
| How does a measurement change in order? | `line.chart` | A sequence of readings |
| How do categories compare? | `column.chart` or `bar.chart` | Orders by product |
| How are observations distributed? | `histogram.chart` | Delivery times |
| How do groups' distributions compare? | `box-plot.chart` | Delivery times by carrier |
| How does a value vary over a matrix? | `heatmap.chart` | Counts by day and hour |

These molds describe chart choices, not implemented Plot features. See
[Data and chart types](reference/data-and-chart-types.md) and
[Bar and column charts](reference/bar-and-column-charts.md).

Keep paired coordinates aligned. For a time series, prepare observations
in time order; for categories, choose an order that makes comparisons easy.
Do not substitute zero for a missing measurement unless zero is its actual
meaning.

## Comparing series

Give each series a distinct name, such as “Room A” and “Room B”. A series is
represented by a trace. Use compatible units when comparing traces on the
same axes.

`combine.chart` names an arm that combines traces and their layouts.
`grid.chart` names a mold describing a subplot arrangement. Choose a combined
chart for direct comparison, or a grid when panels need separate coordinate
systems. Apply shared layout styling after combining. See
[Multicharts and subplots](reference/composition.md).

## Displaying and saving

HTML output represents a chart for browser rendering. Its document
settings are separate from the chart's axes and title; see
[Display Options](reference/display-options.md).

Static export requires a renderer. PNG, JPEG, and SVG formats are documented
under [Image export](reference/image-export.md). Conversion and export arms
are described under [Output](reference/output.md).
An image does not retain browser interaction.

Plot currently provides neither HTML nor image export, and it does not
persist chart data or documents. No rendering or save poke is defined, and
no scry exposes chart definitions or rendered results. A scry cannot trigger
rendering or saving.

## Troubleshooting

| Symptom | Explanation or action |
|---|---|
| A chart poke is rejected | No chart command marks or payloads are implemented. |
| A chart scry fails | No public chart scry paths are implemented. |
| A documented operation cannot be called through Gall | The Hoon names are documentation vocabulary; no corresponding marks or paths exist yet. |
| A poke acknowledgement contains no chart | Gall acknowledgements are not chart results; Plot has no result protocol yet. |
| No saved chart can be retrieved | The agent does not retain chart data or documents. |

## Further reading

- [Plot reference](reference.md): current capabilities and Hoon naming conventions.
- [Chart molds](reference/chart-molds.md): chart structure and data preparation.
- [About Plot](about.md): credits and licensing.
