# Data and Chart Types

Plot defines 47 trace variants and 19 basic 2D constructors. Import
`/-  plot` for molds and `/+  lib=plot` for constructors. The workbench
previews their chart products; trace attributes remain available directly
for every family.

## Contents

- [Common chart choices](#common-chart-choices)
- [Constructors](#constructors)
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
`point:lib`, `line:lib`, and `bubble:lib` construct these scatter charts.
`line:plot` is a style object, while `line:lib` returns a chart. Likewise,
`bar:plot` is the trace mold for both `bar:lib` and `column:lib`.

## Constructors

Every call below returns `chart:plot`. Qualify arms with `:lib`; `x`, `y`,
`values`, `samples`, `upper`, and `lower` are `data:plot`. The final `opts`
argument is the indicated trace attribute list, or `~` for no extra options.

| Call | `opts` mold | Initial behavior |
|---|---|---|
| `(scatter x y mode opts)` | `scatter:plot` | Supplied mode flags, such as `~[%lines %markers]` |
| `(point x y opts)` | `scatter:plot` | Markers |
| `(line x y opts)` | `scatter:plot` | Lines |
| `(spline x y opts)` | `scatter:plot` | Lines with spline shape |
| `(bubble x y sizes opts)` | `scatter:plot` | Markers with `(list @rd)` sizes |
| `(range x y upper lower mode opts)` | `scatter:plot` | Lower/upper bounds with fill between them, then the middle series |
| `(area x y opts)` | `scatter:plot` | Line filled to zero |
| `(spline-area x y opts)` | `scatter:plot` | Spline filled to zero |
| `(stacked-area x y opts)` | `scatter:plot` | Line in stack group `'stackedarea'`, filled to the preceding series |
| `(bar values opts)` | `bar:plot` | Horizontal bars; `%y` in options supplies category labels |
| `(column values opts)` | `bar:plot` | Vertical bars; `%x` in options supplies category labels |
| `(stacked-bar values opts)` | `bar:plot` | Horizontal bars with layout `%bar-mode %stack` |
| `(stacked-column values opts)` | `bar:plot` | Vertical bars with layout `%bar-mode %stack` |
| `(histogram samples orientation opts)` | `histogram:plot` | Samples on x for `%v`, y for `%h` |
| `(histogram-2d x y opts)` | `histogram-2d:plot` | 2D histogram samples |
| `(histogram-2d-contour x y opts)` | `histogram-2d-contour:plot` | 2D histogram contours, with contour line width initially zero |
| `(box-plot samples orientation opts)` | `box-plot:plot` | Samples on y for `%v`, x for `%h` |
| `(violin samples orientation opts)` | `violin:plot` | Samples on y for `%v`, x for `%h` |
| `(splom dimensions opts)` | `splom:plot` | Scatterplot matrix from `(list dimension:plot)` |

`orientation` is `%v` or `%h`; `mode` is `(list mode:sp:plot)`. A scatterplot
matrix dimension supplies its `%values` and optionally a `%label`.

Options merge into the constructor's attributes: nested objects merge;
scalars and arrays replace. For example, a `%line` color retains a spline's
shape, while a supplied `%mode` replaces the initial mode. Use
`[%mode ~[%lines %markers]]` to add markers to a line. Optional marker and
line settings use their nested trace attributes, not flattened F# parameter
names.

Point, bubble, line, spline, and area helpers add `%text` to their initial
mode when `%text-position` is supplied. Range also does this for `%text-font`.
A later explicit `%mode` still takes precedence. Range returns three traces
in lower, upper, middle order, initially in legend group `'Range'`; its
options style the middle trace. Restyle bounds with trace transforms.

Stacked constructors create one series per call. Combine their charts with
`combine:lib` to form a stack. Apply `with-webgl:lib` for supported GL trace
conversions; use templates or the workbench theme for defaults.

Constructors only build chart nouns. Statistical completion happens when
running a document, or through an explicit `complete:plot-stats` call.
See [Statistics](statistics.md). The remaining 67 convenience constructors,
including heatmap and domain-chart helpers, are pending; their trace molds
are already usable.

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

`box-plot:lib` and `violin:lib` construct distribution charts from samples.
The runner completes supported numeric histogram, box, and violin
calculations before encoding. Unsupported cases are left to plotly.js;
see [Statistics](statistics.md) for exact boundaries. Molds and constructors
do not perform those calculations by themselves.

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
