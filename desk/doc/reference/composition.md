# Composition

Composition relates multiple traces or charts. A grid is an arrangement of
charts; combining charts is computation. These arms are planned and not yet
implemented.

## Contents

- [Composition arms](#composition-arms)
- [Shared axes and separate panels](#shared-axes-and-separate-panels)
- [Category composition](#category-composition)

## Composition arms

| Arm | Result |
|---|---|
| `combine:plot` | A `chart:plot` containing the traces of its inputs and a combined layout |
| `grid:plot` | A `chart:plot` whose charts are placed in rows and columns as separate panels |
| `with-layout-grid-style:plot` | A chart with changed grid presentation |
| `with-size:plot` | A chart with changed overall dimensions |

`grid:plot` takes its charts and the row and column counts. Its panel titles
and coordinate-system assignments belong to the arrangement. Each panel must
fit within the grid's rows and columns; empty-panel rules are not yet defined.

These arms are not poke actions. A poke that renders a combined chart uses
the Gall API in [Gall API](gall-api.md).

## Shared axes and separate panels

Combine traces when they should be compared directly on compatible axes.
Use `grid:plot` when coordinate systems or units differ. A grid can also
separate crowded series while retaining a consistent scale.

Apply shared presentation choices to the combined chart. Conflicting titles,
axis settings, or renderer options need explicit resolution; Plot has no
layout merge policy yet.

## Category composition

For multiple category series, choose whether bars are grouped or stacked.
Both require aligned categories. See [Bar and column charts](bar-and-column-charts.md).

[Reference](../reference.md) · [Users Guide](../users-guide.md)
