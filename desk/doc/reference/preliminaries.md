# Preliminaries

Read this chapter for implementation status, Hoon naming, and the distinction
between molds, arms, and Gall actions.

## Contents

- [Availability](#availability)
- [Naming](#naming)
- [Molds and arms](#molds-and-arms)
- [Chart workflow](#chart-workflow)

## Availability

| Capability | Plot status |
|---|---|
| `%plot` Gall agent with versioned state | Implemented; state contains no chart data |
| Chart command marks and poke payloads | Not defined |
| Chart scry paths and response types | Not defined |
| Chart constructors and styling | Not implemented |
| Chart language or parser | Not implemented |
| Chart rendering or interaction | Not implemented |
| File operations, data import, and chart persistence | Not implemented |
| HTML and image export | Not implemented |
| Chart pokes, subscriptions, scries, and generators | Not implemented |

Neither Plotly.NET nor a Plotly.js runtime is bundled. The existing browser
interface does not expose a chart API.
The names below do not define an executable API or promise full parity.

## Naming

Use lowercase terms with hyphens: `generic-chart`, `box-plot`,
`with-x-axis-style`, and `save-png`. Acronyms become lowercase words.

Shared molds belong in `sur/plot.hoon`. An imported mold can be qualified
through its core with a colon, for example `generic-chart:plot`. Dotted
paths put the selected member first and the containing noun or core last:
`layout.generic-chart`, then `title.layout.generic-chart` for a nested field.
A dot selects a member; it does not itself declare a mold.

This reference uses dotted names for conceptual sub-molds, such as
`point.chart` and `grid.chart`. Their definitions are not yet present in
`sur/plot.hoon`. Component paths such as `layout.generic-chart` describe
parts of a chart value; they are not actions.

## Molds and arms

A **mold** describes a noun's structure. A chart kind, layout, or output
specification belongs in the data model. An **arm** computes a result or
transforms a value. A poke requests an agent action using a marked payload;
neither an arm name nor a mold name automatically defines a poke mark.

| Kind | Examples | Meaning |
|---|---|---|
| Chart mold | `point.chart`, `bar.chart`, `grid.chart` | Describes chart data or an arrangement |
| Component mold | `layout`, `config`, `display-options` | Describes presentation or renderer settings |
| Transform arm | `with-title.chart`, `combine.chart` | Produces a changed or combined chart |
| Output arm | `to-chart-html.generic-chart`, `save-svg.chart` | Converts or exports a chart |

These names distinguish concepts for documentation. They are not executable
signatures, declared payload molds, or an implemented wire protocol.

## Chart workflow

Choose a chart mold, supply its data, describe layout and styling, then
request rendering through a poke. A scry reads only exposed state or retained
results. It cannot initiate rendering. See [Gall API](gall-api.md).

Plotly.NET inspired the chart model. The local chapters adapt chart data,
layout, composition, and output concepts to Hoon terminology. They do not
claim runtime compatibility or complete feature parity.

[Reference](../reference.md) · [Users Guide](../users-guide.md)
