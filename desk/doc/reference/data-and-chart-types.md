# Data and Chart Types

Plot defines 47 trace variants. The tables below describe available molds,
the molds used to build charts. The serializer can encode them for
plotly.js, and the workbench previews evaluated documents. Convenience
constructors remain pending.

## Contents

- [Common chart choices](#common-chart-choices)
- [Trace families](#trace-families)
- [Distributions](#distributions)
- [Matrices](#matrices)
- [Trace names and renderer types](#trace-names-and-renderer-types)

## Common chart choices

| Mold | Data shape | Use |
|---|---|---|
| `scatter:plot` | `%x` and `%y` data, `%mode` flags | Points, lines, and bubble charts |
| `bar:plot` | Categories and values, `%orientation` | Vertical columns or horizontal bars |
| `histogram:plot` | Samples with bin settings | Frequency and density plots |
| `box-plot:plot` | Samples or supplied summary data | Distribution summaries |
| `violin:plot` | Sample observations | Distribution shape |
| `heatmap:plot` | `%z` matrix, optional `%x` and `%y` | Values represented by color |
| `contour:plot` | Coordinates and a value matrix | Contour lines or regions |

A point plot uses `%scatter` with `[%mode ~[%markers]]`; a line plot uses
`[%mode ~[%lines]]`. Bubble sizes belong in the scatter `%marker` settings.
`line:plot` is a style object, not a line-chart trace. Convenience constructors
such as `point` and `column` have not been implemented.

## Trace families

Each tag below pairs with a mold of the same name: `[%scatter attrs]` uses
`scatter:plot`, for example. Tags are Plot names, not necessarily renderer
JSON type strings.

| Family | Trace tags |
|---|---|
| Cartesian points and vectors | `%scatter`, `%scatter-gl`, `%quiver` |
| Bars and change | `%bar`, `%waterfall`, `%funnel` |
| Distributions | `%histogram`, `%histogram-2d`, `%histogram-2d-contour`, `%box-plot`, `%violin` |
| Matrices and images | `%heatmap`, `%contour`, `%image` |
| Finance | `%candlestick`, `%ohlc` |
| Domain and hierarchy | `%pie`, `%funnel-area`, `%sunburst`, `%treemap`, `%icicle`, `%sankey`, `%indicator`, `%table` |
| Multidimensional comparison | `%parallel-categories`, `%parallel-coord`, `%splom` |
| 3D | `%scatter-3d`, `%surface`, `%mesh-3d`, `%cone`, `%stream-tube`, `%iso-surface`, `%volume` |
| Polar | `%scatter-polar`, `%scatter-polar-gl`, `%bar-polar` |
| Ternary and Smith | `%scatter-ternary`, `%scatter-smith` |
| Carpet | `%carpet`, `%scatter-carpet`, `%contour-carpet` |
| Geographic projection | `%scatter-geo`, `%choropleth` |
| Tile maps | `%scatter-map`, `%choropleth-map`, `%density-map` |

The tile-map trace molds replace the older mapbox variants. Geo choropleths
use `%choropleth`; tile-map choropleths use `%choropleth-map`. There are no
`pointcloud` or `heatmapgl` trace variants in the current schema baseline.

## Distributions

Histogram samples use `%x` or `%y`. `%x-bins` and `%y-bins` accept `bins:plot`;
`%n-bins-x` and `%n-bins-y` specify bin counts. `%hist-func` selects aggregation
and `%hist-norm` selects normalization. Choose consistent settings when
comparing groups, and label counts, proportions, or densities accurately.

`box-plot:plot` and `violin:plot` describe distribution traces. Rendering and
statistical computation are not provided by the molds themselves.

## Matrices

A numeric matrix uses `%rd2` data. For example, a heatmap attribute can be
`[%z %rd2 ~[~[.~1 .~2] ~[.~3 .~4]]]`. Use `%val2` when cells may be missing.
Coordinate lengths and matrix dimensions must agree; the mold does not
check their relationship.

Heatmap scale settings include `%color-scale`, `%z-min`, `%z-max`,
`%reverse-scale`, and `%show-scale`. Keep the same scale across panels that
should be compared. See [Values and data](values-and-data.md).

## Trace names and renderer types

`lib/plot-table.hoon` maps Plot tags and attributes to renderer names. For
example, `%box-plot` maps to the renderer's `box`, `%scatter-3d` to
`scatter3d`, and `%parallel-coord` to `parcoords`. Use the Plot tags when
constructing a `trace:plot`. The serializer applies these mappings; see
[Output](output.md).

[Reference](../reference.md) · [Users Guide](../users-guide.md)
