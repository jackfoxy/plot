# Composition

Composition relates multiple traces or charts. A subplot arrangement is data;
combining chart values is computation. These concepts are not implemented.

## Contents

- [Arrangement molds](#arrangement-molds)
- [Composition arms](#composition-arms)
- [Shared axes and separate panels](#shared-axes-and-separate-panels)
- [Category composition](#category-composition)

## Arrangement molds

| Mold | Data shape | Use |
|---|---|---|
| `grid.chart` | Charts arranged in rows and columns | Separate subplot panels |

A grid describes placement, not an action. Its dimensions must accommodate
its charts. Panel titles and coordinate-system assignments belong to the
arrangement. Exact fields and empty-panel rules remain undefined.

## Composition arms

| Arm | Result |
|---|---|
| `combine.chart` | A chart containing input traces and a combined layout |
| `with-layout-grid-style.chart` | A chart with changed grid presentation |
| `with-size.chart` | A chart with changed overall dimensions |

These arms describe transformations of chart values. They are not mold names
or implemented poke actions.

## Shared axes and separate panels

Combine traces when they should be compared directly on compatible axes.
Use separate panels when coordinate systems or units differ. A grid can also
separate crowded series while retaining a consistent scale.

Apply shared presentation choices to the combined chart. Conflicting titles,
axis settings, or renderer options need explicit resolution; Plot has no
layout merge policy yet.

## Category composition

For multiple category series, choose whether bars are grouped or stacked.
Both require aligned categories. See [Bar and column charts](bar-and-column-charts.md).
For retained chart definitions and output retrieval, see [Gall API](gall-api.md).

[Reference](../reference.md) · [Users Guide](../users-guide.md)
