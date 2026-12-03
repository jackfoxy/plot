# Chart Molds

A chart separates its traces from layout, configuration, and document
settings. The molds described here are planned and not yet implemented.

## Contents

- [Chart](#chart)
- [Traces](#traces)
- [Layout and configuration](#layout-and-configuration)
- [Data preparation](#data-preparation)

## Chart

`chart:plot` is the value a constructor returns and a transform arm changes.
It has these faces:

| Face | Contents |
|---|---|
| `traces` | List of `trace:plotly` values, one per series |
| `layout` | `layout:plotly`: axes, titles, legend placement, subplot positions |
| `config` | `config:plotly`: renderer behavior and interaction settings |
| `display-options` | `display-options:plot`: HTML document settings and renderer reference |
| `frames` | Animation frames; optional |

A chart with several series holds several traces. Exact list fields, optional
values, and union tags for each trace kind are defined by the generated
`plotly` molds, not written by hand.

## Traces

`trace:plotly` is a union. Each variant is tagged with its plotly.js trace
type, for example `[%scatter ...]`, `[%bar ...]`, or `[%histogram ...]`. The
tag selects the variant; the remaining fields hold its data and style.

Constructor arms such as `point:plot` build one or more traces and return a
`chart:plot`. A band around a line, for example, can need separate boundary
traces, so the number of charts and traces need not match.

Coordinate sequences, labels, marker sizes, and per-point colors must refer
to the same observations in the same order. A trace name identifies a series
in a legend.

## Layout and configuration

`layout:plotly` describes shared presentation, including titles, axes, and
panels. Changing a marker color changes a trace; changing an axis label
changes the layout. See [Styling](styling.md).

`config:plotly` describes renderer behavior, such as interaction and toolbar
settings. It does not contain observations. Document metadata belongs in
`display-options:plot`. See [Display options](display-options.md).

## Data preparation

Keep paired coordinates aligned. Choose units before combining series.
Missing observations are not zero values. Plot has not defined a
missing-value representation yet; plotly.js represents a missing value as
`null` in JSON.

A chart value describes the desired visualization. Constructing that value
and rendering it are distinct steps. Rendering needs an implemented command
and renderer; neither is currently available.

[Reference](../reference.md) · [Users Guide](../users-guide.md)
