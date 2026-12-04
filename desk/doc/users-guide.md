# Plot Users Guide

Plot now provides typed chart data, all 47 trace families, layout and style
settings, frames, and display options. You can build chart nouns using
`sur/plot.hoon`. Rendering, document execution, and chart pokes and scries
are not yet available.

## Contents

- [Getting started](#getting-started)
- [Your first chart](#your-first-chart)
- [Choosing a chart](#choosing-a-chart)
- [Preparing data](#preparing-data)
- [Styling and comparing series](#styling-and-comparing-series)
- [Pokes and scries](#pokes-and-scries)
- [Displaying and saving](#displaying-and-saving)
- [Troubleshooting](#troubleshooting)
- [Further reading](#further-reading)

## Getting started

Import `sur/plot.hoon` to construct a `chart:plot` value. Start with the
example below; it uses the implemented molds without a constructor library.
The chart noun describes the plot but does not display it.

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
^-  chart:plot
=/  readings  ^-  scatter:plot
  :~  [%x %rd ~[.~0 .~5 .~10 .~15]]
      [%y %rd ~[.~18 .~21 .~23 .~22]]
      [%mode ~[%lines %markers]]
      [%name 'Room A']
  ==
=/  axes  ^-  layout:plot
  :~  [%title ~[[%text 'Temperature']]]
      [%x-axis 1 ~[[%title ~[[%text 'Minutes']]]]]
      [%y-axis 1 ~[[%title ~[[%text 'Degrees C']]]]]
  ==
[~[[%scatter readings]] axes ~ ~ ~]
```

The five chart fields are traces, layout, configuration, frames, and display
options. This example leaves the last three empty. It is chart source for
normal Hoon tooling, not a command to paste into a working Plot Run editor.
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

Use `%name` on a trace, `%title` in the layout, and numbered `%x-axis` and
`%y-axis` entries for labels and units. Trace `%marker` and `%line` attributes
control point and line appearance. See [Styling](reference/styling.md).

Put multiple traces in the chart's `traces` list to compare series. Use the
same axis numbers for shared axes; use separate numbered axes or scenes for
separate panels. `%grid` describes a subplot arrangement. See
[Composition](reference/composition.md).

## Pokes and scries

There is no chart command mark, result subscription, or chart scry path yet.
A valid chart noun cannot currently be submitted to `%plot` for rendering
or storage. The agent's current state is empty.

The planned API will run chart documents and manage named charts. Its
commands and result-delivery contract are separate from the implemented
chart molds. See [Gall API](reference/gall-api.md).

## Displaying and saving

The chart's `display` field accepts document titles, descriptions, and runtime
reference choices. These settings are implemented as data; HTML generation
is pending. See [Display options](reference/display-options.md).

The intended downloads are figure JSON and HTML prepared on the ship, and
PNG and SVG produced from the rendered preview in the browser. None is
available yet. The plotly.js runtime is served from the desk but is not yet
connected to the Preview pane. See [Output](reference/output.md) and
[Image export](reference/image-export.md).

## Troubleshooting

| Symptom | Action or explanation |
|---|---|
| Empty panes or no Run control | Expected; chart editing and rendering are pending. |
| Help cannot load the reference | The docs viewer must serve `/docs/d/plot/`. |
| `%linez` or another unknown enum fails to type-check | Use a supported value, such as `%lines` in a scatter `%mode`. |
| `point:plot` or `with-title:plot` cannot be found | Constructor and transform arms are not implemented. Use trace and layout attributes. |
| `%box` does not fit `trace:plot` | The Plot tag is `%box-plot`; renderer type names can differ. |
| Chart poke or scry fails | Chart API marks and paths are not implemented. |
| A large type error is slow to print | Check the smaller trace or style object first; full chart/layout type reports can be very large. |

## Further reading

- [Reference](reference.md): implemented molds and pending chart features.
- [Chart molds](reference/chart-molds.md): exact chart fields and trace wrappers.
- [Values and data](reference/values-and-data.md): arrays, missing values, colors, and references.
- [About Plot](about.md): credits and licensing.
