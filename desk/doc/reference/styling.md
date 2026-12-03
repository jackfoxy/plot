# Styling

Styling data describes appearance. Transform arms return a changed chart.
Neither is implemented yet.

## Contents

- [Styling data](#styling-data)
- [Transform arms](#transform-arms)
- [Applying changes](#applying-changes)

## Styling data

| Field | Responsibility |
|---|---|
| `layout` in `chart:plot` | Axis labels, units, ranges, gridlines, title, and legend placement |
| `traces` in `chart:plot` | Series name, markers, lines, and other data-specific styling |

Use axis labels for quantities and units, trace names for series identity,
and a title for context. A color change alone may not distinguish two series
for every reader; marker shape or line pattern can provide another cue.

## Transform arms

| Arm | Purpose |
|---|---|
| `with-title:plot` | Set the chart title |
| `with-x-axis-style:plot` | Set x-axis presentation |
| `with-y-axis-style:plot` | Set y-axis presentation |
| `with-trace-info:plot` | Set trace identity and legend-related properties |

Each arm takes a `chart:plot` and returns a `chart:plot`.

## Applying changes

In Hoon, a transform computes a new noun; it does not mutate an existing
noun in place. Persisting a changed chart would require an agent action.
A scry only reads the exposed value and cannot apply styling.

No default axis ranges, palettes, fonts, or styling merge rules are defined
for Plot yet. When comparing charts, choose consistent ranges and units so
styling does not obscure differences in the data.

[Reference](../reference.md) · [Users Guide](../users-guide.md)
