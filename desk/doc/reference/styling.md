# Styling

Styling molds describe appearance. Transformation arms describe how a chart
value would be changed. Neither is implemented yet.

## Contents

- [Styling data](#styling-data)
- [Transformation arms](#transformation-arms)
- [Applying changes](#applying-changes)

## Styling data

| Component | Responsibility |
|---|---|
| `title.layout.generic-chart` | Overall subject of the chart |
| `layout.generic-chart` | Axis labels, units, ranges, gridlines, and legend placement |
| `trace.generic-chart` | Series name, markers, lines, and other data-specific styling |

Use axis labels for quantities and units, trace names for series identity,
and a title for context. A color change alone may not distinguish two series
for every reader; marker shape or line pattern can provide another cue.

## Transformation arms

| Arm | Purpose |
|---|---|
| `with-title.chart` | Set the chart title |
| `with-x-axis-style.chart` | Set x-axis presentation |
| `with-y-axis-style.chart` | Set y-axis presentation |
| `with-trace-info.chart` | Set trace identity and legend-related properties |

These names describe computation rather than data shapes, so they are arms,
not chart molds. They do not establish callable gates or Gall poke tags.

## Applying changes

In Hoon, a transformation computes a new noun; it does not mutate an existing
noun in place. Persisting a changed chart would require an agent action.
A scry only reads the exposed value and cannot apply styling.

No default axis ranges, palettes, fonts, or styling merge rules are defined
for Plot yet. When comparing charts, choose consistent ranges and units so
styling does not obscure differences in the data.

[Reference](../reference.md) · [Users Guide](../users-guide.md)
