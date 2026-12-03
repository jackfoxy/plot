# Preliminaries

Read this chapter for implementation status, Hoon naming, and the difference
between molds, tagged nouns, arms, and Gall actions.

## Contents

- [Availability](#availability)
- [Naming](#naming)
- [Molds, tags, and arms](#molds-tags-and-arms)
- [Chart workflow](#chart-workflow)

## Availability

| Capability | Plot status |
|---|---|
| `%plot` Gall agent with versioned state | Implemented; state contains no chart data |
| Chart command marks and poke payloads | Not implemented |
| Chart scry paths and response types | Not implemented |
| Chart molds, constructors, and styling arms | Not implemented |
| Document compiler (Hoon chart documents) | Not implemented |
| Chart rendering and interaction | Not implemented |
| Browser download of PNG, SVG, JSON, and HTML | Not implemented |
| CSV and `%obelisk` data sources | Not implemented |
| plotly.js runtime | Not bundled; baseline 4.3.1 when added |

Plotly.NET 6.0.0 inspires the chart model. Plot does not vendor Plotly.NET
code. The chart output will follow the plotly.js 4.3.1 schema.

## Naming

- Identifiers use lowercase letters, digits, and hyphens, as Hoon terms do.
  A dot never appears inside an identifier. Dots are not used in names.
- Chart molds and arms are qualified by their core: `chart:plot`,
  `with-title:plot`. The core is `sur/plot.hoon` for molds and `lib/plot.hoon`
  for arms.
- Generated plotly.js molds are qualified by `plotly`: `trace:plotly`,
  `layout:plotly`, `config:plotly`.
- Faces inside a mold are lowercase hyphenated: `display-options`.
- A field of a chart is selected by its face: `layout` in `chart:plot`.

Plotly.NET names map to Plot names as follows:

| Plotly.NET | Plot |
|---|---|
| `GenericChart` | `chart:plot` |
| `Chart.Point` | `point:plot` |
| `Chart.withTitle` | `with-title:plot` |
| `Chart.combine` | `combine:plot` |
| `Chart.Grid` | `grid:plot` |
| `GenericChart.toChartHTML` | `to-chart-html:plot` |

## Molds, tags, and arms

A **mold** describes a noun's structure. A **tag** is the first element of a
tagged noun, which selects one variant of a union mold. An **arm** computes a
value from its inputs. A **Gall action** is a poke with a marked payload.

| Kind | Examples | Meaning |
|---|---|---|
| Chart mold | `chart:plot`, `display-options:plot` | Describes a chart or its document settings |
| Union mold | `trace:plotly` | Lists tagged variants such as `[%scatter ...]` and `[%bar ...]` |
| Constructor arm | `point:plot`, `column:plot` | Builds a `chart:plot` from data |
| Transform arm | `with-title:plot`, `combine:plot`, `grid:plot` | Produces a changed or combined chart |
| Output arm | `to-chart-html:plot`, `to-json:plot` | Converts a chart to a value |

A constructor and the trace tag it creates can share a name in prose, but
they are different things: `point:plot` is an arm, and the trace it builds is
tagged `%scatter`. Arm and mold names do not establish poke marks.

These names are documentation vocabulary until the corresponding code exists.
They are not executable signatures.

## Chart workflow

Choose a constructor arm, supply its data, apply transform arms for layout and
styling, then request rendering through a poke or open the chart in the
workbench. A scry reads only exposed state or retained results and cannot
start rendering. See [Gall API](gall-api.md) and [Documents](documents.md).

[Reference](../reference.md) · [Users Guide](../users-guide.md)
