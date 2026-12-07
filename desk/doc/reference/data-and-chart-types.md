# Data and Chart Types

Plot defines 47 trace variants and 87 constructors: 86 from Plotly.NET plus `quiver`. Import `/-  plot` for molds and `/+  lib=plot` for constructors. The workbench previews their chart products; trace attributes remain available directly for every family.

## Contents

- [Common chart choices](#common-chart-choices)
- [Constructors](#constructors)
- [Trace families](#trace-families)
- [Distributions](#distributions)
- [Matrices](#matrices)
- [Images](#images)
- [Finance and changes](#finance-and-changes)
- [Derived charts and vectors](#derived-charts-and-vectors)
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
| `scatter-3d:plot` | Aligned `%x`, `%y`, and `%z` data | 3D points, paths, and bubbles |
| `surface:plot` | `%z` matrix, optional `%x` and `%y` | Heights over a grid |
| `mesh-3d:plot` | Vertex coordinates, optional `%i`/`%j`/`%k` indices | Triangular surfaces |
| `cone:plot`, `stream-tube:plot` | Positions and u/v/w vector components | 3D vector fields |
| `volume:plot`, `iso-surface:plot` | Flattened grid coordinates and scalar values | 3D scalar fields |

A point plot uses `%scatter` with `[%mode ~[%markers]]`; a line plot uses `[%mode ~[%lines]]`. Bubble sizes belong in the scatter `%marker` settings. `point:lib`, `line:lib`, and `bubble:lib` construct these scatter charts. `line:plot` is a style object, while `line:lib` returns a chart. Likewise, `bar:plot` is the trace mold for both `bar:lib` and `column:lib`.

## Constructors

Every call below returns `chart:plot`. Qualify arms with `:lib`; `x`, `y`, `values`, `samples`, `upper`, `lower`, `z`, `open`, `high`, `low`, `close`, `reference`, `u`, `v`, and `w` are `data:plot` (some constructors require narrower forms, described below). Where present, the final `opts` argument is the indicated trace attribute list, or `~` for no extra options. UpSet instead ends with a minimum region size and has no trace-options argument.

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
| `(heatmap z opts)` | `heatmap:plot` | Standard heatmap trace; no GL variant |
| `(annotated-heatmap z texts opts)` | `heatmap:plot` | Heatmap with `(list (list @t))` cell annotations at row/column indices |
| `(contour z opts)` | `contour:plot` | Contour matrix; line width initially zero |
| `(image pixels opts)` | `image:plot` | Image from `(list (list argb:plot))` pixel rows |
| `(ohlc open high low close opts)` | `ohlc:plot` | OHLC series; x coordinates supplied by `%x` in options |
| `(candlestick open high low close x opts)` | `candlestick:plot` | Candlestick series with explicit x coordinates |
| `(funnel x y opts)` | `funnel:plot` | Funnel stages |
| `(stacked-funnel x y opts)` | `funnel:plot` | Funnel with layout `%funnel-mode %stack` |
| `(waterfall x y opts)` | `waterfall:plot` | Changes; supply `%measure` in options as needed |
| `(point-density x y opts)` | `histogram-2d-contour:plot` | Filled density contour beneath scatter points at opacity 0.3; options style the density |
| `(pareto pairs opts)` | `bar:plot` | Descending columns from `(list [key=@t value=@rd])`, with cumulative percentage on y2 |
| `(residual x y reference opts)` | `scatter:plot` | Observations joined to reference values, plus a reference line; options style the observation trace |
| `(quiver x y u v opts)` | `quiver:plot` | Vector arrows with components u/v at x/y positions |
| `(pie values opts)` | `pie:plot` | Pie sections; `%labels` in options supplies labels |
| `(doughnut values opts)` | `pie:plot` | Pie with `%hole .~0.4`, overridable in options |
| `(funnel-area values opts)` | `funnel-area:plot` | Funnel-area sections; labels in options |
| `(sunburst labels parents opts)` | `sunburst:plot` | Hierarchical sectors |
| `(treemap labels parents opts)` | `treemap:plot` | Hierarchical rectangles |
| `(icicle labels parents opts)` | `icicle:plot` | Hierarchical bands |
| `(parallel-coord dimensions opts)` | `parallel-coord:plot` | Parallel numeric axes from `(list dimension:plot)` |
| `(parallel-categories dimensions opts)` | `parallel-categories:plot` | Parallel categorical dimensions from `(list dimension:plot)` |
| `(sankey nodes links opts)` | `sankey:plot` | Flow diagram from `sankey-nodes:plot` and `sankey-links:plot` |
| `(table header cells opts)` | `table:plot` | Table from `header:plot` and `table-cells:plot` |
| `(indicator value mode opts)` | `indicator:plot` | `@rd` value with `(list indicator-mode:sp:plot)` display flags |
| `(scatter-3d x y z mode opts)` | `scatter-3d:plot` | 3D scatter with supplied mode flags |
| `(point-3d x y z opts)` | `scatter-3d:plot` | 3D markers |
| `(line-3d x y z opts)` | `scatter-3d:plot` | 3D lines |
| `(bubble-3d x y z sizes opts)` | `scatter-3d:plot` | 3D markers with `(list @rd)` sizes |
| `(surface z opts)` | `surface:plot` | Surface heights as `%rd2` rows; x/y coordinates in options |
| `(mesh-3d x y z opts)` | `mesh-3d:plot` | Vertices; triangle indices in `%i`, `%j`, `%k` options |
| `(cone x y z u v w opts)` | `cone:plot` | Vectors at x/y/z positions |
| `(stream-tube x y z u v w opts)` | `stream-tube:plot` | Tubes through a sampled vector field; starting points in `%starts` |
| `(volume x y z value opts)` | `volume:plot` | Scalar `value` data at grid coordinates |
| `(iso-surface x y z value opts)` | `iso-surface:plot` | Surfaces of equal scalar `value` on a grid |
| `(scatter-polar r theta mode opts)` | `scatter-polar:plot` | Polar scatter with supplied mode flags |
| `(point-polar r theta opts)` | `scatter-polar:plot` | Polar markers |
| `(line-polar r theta opts)` | `scatter-polar:plot` | Polar lines |
| `(spline-polar r theta opts)` | `scatter-polar:plot` | Polar lines with spline shape |
| `(bubble-polar r theta sizes opts)` | `scatter-polar:plot` | Polar markers sized by `(list @rd)` |
| `(bar-polar r theta opts)` | `bar-polar:plot` | Bars of length r at each angle |
| `(scatter-smith real imag mode opts)` | `scatter-smith:plot` | Normalized impedances with supplied mode |
| `(point-smith real imag opts)` | `scatter-smith:plot` | Smith markers |
| `(line-smith real imag opts)` | `scatter-smith:plot` | Smith lines |
| `(bubble-smith real imag sizes opts)` | `scatter-smith:plot` | Smith markers sized by `(list @rd)` |
| `(scatter-ternary a b c mode opts)` | `scatter-ternary:plot` | Three components with supplied mode |
| `(point-ternary a b c opts)` | `scatter-ternary:plot` | Ternary markers |
| `(line-ternary a b c opts)` | `scatter-ternary:plot` | Ternary lines |
| `(bubble-ternary a b c sizes opts)` | `scatter-ternary:plot` | Ternary markers sized by `(list @rd)` |
| `(carpet id opts)` | `carpet:plot` | Named carpet; a/b/x/y coordinates in options |
| `(scatter-carpet a b mode id opts)` | `scatter-carpet:plot` | Scatter on the named carpet |
| `(point-carpet a b id opts)` | `scatter-carpet:plot` | Carpet markers |
| `(line-carpet a b id opts)` | `scatter-carpet:plot` | Carpet lines |
| `(spline-carpet a b id opts)` | `scatter-carpet:plot` | Carpet lines with spline shape |
| `(bubble-carpet a b sizes id opts)` | `scatter-carpet:plot` | Carpet markers sized by `(list @rd)` |
| `(contour-carpet z id opts)` | `contour-carpet:plot` | Contours on the named carpet; a/b in options or from the carpet |
| `(scatter-geo lon lat mode opts)` | `scatter-geo:plot` | Geographic points/lines with supplied mode |
| `(point-geo lon lat opts)` | `scatter-geo:plot` | Geographic markers |
| `(line-geo lon lat opts)` | `scatter-geo:plot` | Geographic lines |
| `(bubble-geo lon lat sizes opts)` | `scatter-geo:plot` | Geographic markers sized by `(list @rd)` |
| `(choropleth locations z opts)` | `choropleth:plot` | Values by location on a geo subplot |
| `(scatter-map lon lat mode opts)` | `scatter-map:plot` | Tile-map points/lines with supplied mode |
| `(point-map lon lat opts)` | `scatter-map:plot` | Tile-map markers |
| `(line-map lon lat opts)` | `scatter-map:plot` | Tile-map lines |
| `(bubble-map lon lat sizes opts)` | `scatter-map:plot` | Tile-map markers sized by `(list @rd)` |
| `(choropleth-map locations z geojson opts)` | `choropleth-map:plot` | Values by GeoJSON feature on a tile map |
| `(density-map lon lat opts)` | `density-map:plot` | Density from positions; weights and radius in options |
| `(venn sets labels opts)` | `scatter:plot` | Fixed two/three-set circles with exact region counts; options style the text trace |
| `(upset sets labels min)` | None | Exact regions of at least `min` elements, with a membership matrix and size bars |

`orientation` is `%v` or `%h`; `mode` is `(list mode:sp:plot)`. A scatterplot matrix dimension supplies its `%values` and optionally a `%label`. Hierarchy `labels` and `parents` are `data:plot`, normally `%t` lists. See [Domain charts](domain-charts.md) for examples, nested style options, and the data relationships required by the eleven domain constructors.

All ten 3D constructors initialize scene 1 with a perspective camera. Their coordinate, vector, and scalar-value arguments use `data:plot`; the `value` argument of `indicator` remains a single `@rd`. Use `with-scene:lib` for scene axes and camera settings. See [3D charts](3d-charts.md) for matrix, mesh, and grid inputs, scene styling, and examples.

Polar r/theta, Smith real/imaginary parts, ternary a/b/c, carpet coordinates, and geographic lon/lat/locations/z use `data:plot`. Carpet `id` is `@t`; combine the base carpet with traces referring to that same ID. Ternary totals use `%sum` in options. Polar, Smith, and ternary layout settings use their corresponding `with-` subplot transforms.

Map coordinates are longitude first, then latitude. `choropleth` is the geo constructor corresponding to Plotly.NET's `ChoroplethMap`; `choropleth-map` corresponds to `ChoroplethMapbox`. Its `geojson` argument is a `json` noun. See [Geo and map charts](geo-and-map-charts.md) for examples, map network settings, local text glyphs, and export limits.

Set-comparison `sets` is `(list (list @t))`, and its `labels` is `(list @t)`, with one label per set. Duplicate elements count once per set. Venn requires two or three sets; UpSet takes an unsigned minimum size and fails if no nonempty region meets it. Counts represent exact membership, not inclusive intersections. See [Set comparisons](set-comparisons.md) for examples and layout limits.

Options merge into the constructor's attributes: nested objects merge; scalars and arrays replace. For example, a `%line` color retains a spline's shape, while a supplied `%mode` replaces the initial mode. Use `[%mode ~[%lines %markers]]` to add markers to a line. Optional marker and line settings use their nested trace attributes, not flattened F# parameter names.

Point, bubble, line, spline, and area helpers add `%text` to their initial mode when `%text-position` is supplied. Range also does this for `%text-font`. A later explicit `%mode` still takes precedence. Range returns three traces in lower, upper, middle order, initially in legend group `'Range'`; its options style the middle trace. Restyle bounds with trace transforms.

Stacked constructors create one series per call. Combine their charts with `combine:lib` to form a stack. Apply `with-webgl:lib` for supported GL trace conversions; use templates or the workbench theme for defaults.

Constructors return chart nouns; derived constructors also prepare their series and layout. The separate histogram, contour-level, box, violin, and category-order completion pass happens when running a document or through an explicit `complete:plot-stats` call. See [Statistics](statistics.md). All 86 Plotly.NET constructors are implemented; `quiver` is additional. UpSet does not include Plotly.NET's optional `SetData` charts. Domain and 3D constructors add no new statistical completion step.

## Trace families

Each tag below pairs with a mold of the same name: `[%scatter attrs]` uses `scatter:plot`, for example. Tags are Plot names, not necessarily renderer JSON type strings.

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

The tile-map trace molds replace the older mapbox variants. Geo choropleths use `%choropleth`; tile-map choropleths use `%choropleth-map`. There are no `pointcloud` or `heatmapgl` trace variants in the current schema baseline.

## Distributions

Histogram samples use `%x` or `%y`. `%x-bins` and `%y-bins` accept `bins:plot`; `%n-bins-x` and `%n-bins-y` specify bin counts. `%hist-func` selects aggregation and `%hist-norm` selects normalization. Choose consistent settings when comparing groups, and label counts, proportions, or densities accurately.

`box-plot:lib` and `violin:lib` construct distribution charts from samples. The runner completes supported numeric histogram, box, and violin calculations before encoding. Unsupported cases are left to plotly.js; see [Statistics](statistics.md) for exact boundaries. Molds and constructors do not perform those calculations by themselves.

## Matrices

A numeric matrix uses `%rd2` data. For example, a heatmap attribute can be `[%z %rd2 ~[~[.~1 .~2] ~[.~3 .~4]]]`. Use `%val2` when cells may be missing. Coordinate lengths and matrix dimensions must agree; the mold does not check their relationship.

Heatmap scale settings include `%color-scale`, `%z-min`, `%z-max`, `%reverse-scale`, and `%show-scale`. Keep the same scale across panels that should be compared. See [Values and data](values-and-data.md).

`heatmap:lib` and `contour:lib` take z data followed by their trace options. `annotated-heatmap:lib` also takes a matrix of text:

```hoon
/-  plot
/+  lib=plot
^-  chart:plot
%^  annotated-heatmap:lib
  [%rd2 ~[~[.~1 .~2] ~[.~3 .~4]]]
  ~[~['one' 'two'] ~['three' 'four']]
~
```

Annotated heatmaps require `%rd2` or `%val2` z data. Supply one text per cell. The current constructor checks the number of rows; callers must ensure each text row matches its data row. Annotations use zero-based column/row indices rather than supplied x/y coordinate values.

Contour lines start with width zero, matching Plotly.NET's default. To show them, supply `[%line ~[[%width %one .~1]]]`. The runner computes supported automatic contour levels, including contours produced by 2D histograms; see [Statistics](statistics.md). For reversed matrix y axes, apply `(with-y-axis:lib 1 ~[[%auto-range %reversed]])`.

## Images

`image:lib` takes rows of `argb:plot` pixels and `image:plot` options. Each pixel is `[a r g b]` with unsigned channels intended to be 0–255. For example, `[255 255 0 0]` is opaque red. The constructor writes RGBA arrays into `%z` and sets `%color-model %rgba`.

Alpha is passed through as 0–255 to match Plotly.NET; it is not divided by
255. The renderer clips RGBA alpha above 1, so intermediate byte alpha values do not produce proportional transparency. See [Values and data](values-and-data.md#image-pixels) for the mold and alternatives.

## Finance and changes

Keep open, high, low, close, and x series aligned. `ohlc:lib` takes four price series and gets x from its options; `candlestick:lib` takes x as the fifth data argument. Both accept typed trace options for styling.

`funnel:lib` and `stacked-funnel:lib` take x, y, then options. Combine one stacked funnel chart per series with `combine:lib`; its layout sets `%funnel-mode %stack`. `waterfall:lib` takes x, y, then options, including `%measure` when you need relative, absolute, or total steps.

## Derived charts and vectors

`point-density:lib` returns a filled 2D contour histogram followed by scatter points at opacity 0.3. Its options apply to the density trace; the runner bins supported data and completes contour levels before encoding.

`pareto:lib` sorts label/value pairs by descending value, creates columns, and calculates a running percentage line on y2 overlaying y. Its options style the columns. The first y range is 0 to 1.05 times the total, and y2 is 0 to 105. Use positive contributions with a nonzero total for a meaningful cumulative percentage; the constructor does not validate that condition. Axis titles and grids can be changed with `with-y-axis:lib`.

`residual:lib` requires `%rd` for y and reference data. Its x data must be a one-dimensional `%rd`, `%sd`, `%da`, `%t`, `%f`, or `%val` list. It constructs reference/observed/reference triplets with marker sizes 0/10/0, followed by a separate reference-line trace. Options style the first trace. Supply matching lengths: construction uses the shorter y/reference length and does not validate x alignment. This is a plot of observations connected to their reference values, not a scatter of pre-subtracted residuals around zero.

`quiver:lib` creates the native `%quiver` trace with x/y positions and u/v components. Keep all four series aligned. It is a Plot addition rather than a Plotly.NET constructor.

## Trace names and renderer types

`lib/plot-table.hoon` maps Plot tags and attributes to renderer names. For example, `%box-plot` maps to the renderer's `box`, `%scatter-3d` to `scatter3d`, and `%parallel-coord` to `parcoords`. Use the Plot tags when constructing a `trace:plot`. The serializer applies these mappings; see [Output](output.md).

[Reference](../reference.md) · [Users Guide](../users-guide.md)
