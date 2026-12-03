# Composition

A `chart:plot` can hold multiple traces. Numbered axes, scenes, domains, and
grid settings are implemented; automatic composition helpers are pending.

## Contents

- [Multiple traces](#multiple-traces)
- [Numbered subplots](#numbered-subplots)
- [Grid settings](#grid-settings)
- [Choosing an arrangement](#choosing-an-arrangement)

## Multiple traces

Put the series in the chart's `traces` list and give each a distinct `%name`.
Traces with the same axis assignments share axes. Plot does not merge
separately constructed charts for you yet.

## Numbered subplots

| Layout attribute | Payload after subplot number |
|---|---|
| `%x-axis`, `%y-axis` | `linear-axis:plot` |
| `%scene` | `scene:plot` |
| `%geo` | `geo:plot` |
| `%map` | `tile-map:plot` |
| `%polar` | `polar:plot` |
| `%ternary` | `ternary:plot` |
| `%smith` | `smith:plot` |
| `%color-axis` | `color-axis:plot` |
| `%legend` | `legend:plot` |

Numbering starts at 1 for renderer references. For Cartesian traces,
`[%x-axis 2]` selects the second x axis; layout `[%x-axis 2 attrs]` describes
it. Domains and anchors determine the panel placement. Unsigned molds also
admit zero, but do not use zero as a renderer subplot number.

## Grid settings

Layout `[%grid attrs]` takes `layout-grid:plot`. Available tags include
`%rows`, `%columns`, `%pattern`, `%sub-plots`, `%x-axes`, `%y-axes`, `%domain`,
`%row-order`, `%x-gap`, and `%y-gap`.

A basic grid description is:

```hoon
/-  plot
^-  layout-grid:plot
:~  [%rows 1]
    [%columns 2]
    [%pattern %independent]
==
```

Grid settings describe arrangement; they do not supply traces. Each trace
still needs the appropriate subplot assignment. Grid construction,
validation, and rendering are pending.

## Choosing an arrangement

Share axes for direct comparison with compatible units. Separate panels are
useful for different coordinate systems or crowded series. Keep scales
consistent when values across panels should be compared.

`combine` and `grid` convenience arms are not implemented. Layout conflict
resolution and automatic axis assignment are likewise pending. For category
series, see [Bar and column charts](bar-and-column-charts.md).

[Reference](../reference.md) · [Users Guide](../users-guide.md)
