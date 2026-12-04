# Preliminaries

The chart data model is implemented. The remaining chart workflow—encoding,
evaluation, rendering, storage, and exports—is pending.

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
| Constructors and transform arms | Pending |
| Chart JSON encoder and decoder | Pending |
| Document evaluation, chart commands, scries, subscriptions | Pending |
| Rendering, downloads, chart storage, data import | Pending |
| Browser page and Help documentation integration | Implemented; chart panes remain empty |

The schema baseline is plotly.js 4.3.1. The schema and source material used
for translation are in `bin/schema/`. The plotly.js 4.3.1 runtime is served
at `/apps/plot/plotly.js`, but no pane uses it yet. The mapping table does not
itself encode or render charts.

## Chart definitions

All chart molds are in `sur/plot.hoon`: `chart:plot`, `trace:plot`,
`layout:plot`, `config:plot`, and `display-option:plot`. There is no separate
`sur/plotly.hoon` import. Enumerations are grouped in `sp:plot`.

Each trace or style object is a sparse attribute list. Supply the settings
you need; an omitted setting is not an explicit zero or false. The intended
serialization rule is that the last duplicate attribute wins. Until the
encoder exists, the noun simply retains all supplied entries.

Chart fields have concrete names: `traces`, `layout`, `config`, `frames`, and
`display`. Trace tags use Plot names, such as `%box-plot`, even when the
renderer uses another spelling. See [Chart molds](chart-molds.md).

## Current limits

Molds check data shape and allowed alternatives. They do not check coordinate
lengths, numeric ranges, matrix dimensions, or whether a shared style option
is supported by a particular trace. Chart validation is still pending.

`[%raw key val]` admits an explicit JSON attribute on trace and style objects.
It bypasses the typed attribute cases; it does not add renderer support.

The application is in development with unversioned, currently empty state.
It has no chart migration or upgrade-compatibility contract. The intended
`%plot-web` agent serves the browser page; `%plot` holds state and serves
nothing over HTTP.

[Reference](../reference.md) · [Users Guide](../users-guide.md)
