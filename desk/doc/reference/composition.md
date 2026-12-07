# Composition

Use `combine:lib` for charts sharing axes and `grid:lib` or `single-stack:lib` for separate panels. Import `/+  lib=plot` for these helpers and `/-  plot` for their molds.

## Contents

- [Multiple traces](#multiple-traces)
- [Numbered subplots](#numbered-subplots)
- [Building a grid](#building-a-grid)
- [Grid settings](#grid-settings)
- [Choosing an arrangement](#choosing-an-arrangement)

## Multiple traces

Put the series in the chart's `traces` list and give each a distinct `%name`. Traces with the same axis assignments share axes. `(combine:lib ~[first-chart second-chart])` concatenates their traces and frames in order. Layout, config, and display settings merge from left to right: nested layout/config objects merge, arrays and scalar conflicts use the later value, and display options replace by tag.

Frame concatenation does not rename frames or adjust their target trace indices. After combining animated charts, ensure names remain unique and frame targets match the combined trace order. See [Frames and animation](animation.md).

`(add-trace:lib trace)` returns a transform that appends one trace. `(map-traces:lib gate)` applies a trace-to-trace gate to every trace. Combining charts does not assign them new axes; use a grid for that.

3D constructors all initialize scene 1. Combining their charts overlays the traces in that scene and merges camera settings; a grid assigns separate scenes. See [3D charts](3d-charts.md#scenes-and-cameras).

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

Numbering starts at 1 for renderer references. For Cartesian traces, `[%x-axis 2]` selects the second x axis; layout `[%x-axis 2 attrs]` describes it. Domains and anchors determine the panel placement. Unsigned molds also admit zero, but do not use zero as a renderer subplot number.

## Building a grid

`((grid:lib rows cols options) charts)` places charts in list order, one per cell. `((single-stack:lib options) charts)` builds one column with a row for each chart. `invisible:lib` supplies a chart with an empty scatter trace on hidden axes for a gap.

For example, this complete chart source produces two Cartesian panels:

```hoon
/-  plot
/+  lib=plot
^-  chart:plot
=/  first  ^-  chart:plot
  :*  :~  :-  %scatter
          :~  [%x %rd ~[.~0 .~1]]
              [%y %rd ~[.~2 .~3]]
              [%mode ~[%lines]]
          ==
      ==
      ~
      ~
      ~
      ~
  ==
=/  second  ^-  chart:plot
  :*  ~[[%bar ~[[%x %t ~['A' 'B']] [%y %rd ~[.~4 .~6]]]]]
      ~
      ~
      ~
      ~
  ==
=/  opts  ^-  grid-options:plot
  [~['Trend' 'Totals'] ~ .~0 ~]
((grid:lib 1 2 opts) ~[first second])
```

The independent panels use `x`/`y` and `x2`/`y2`. The helper adds `layout.grid` and title annotations. Encode the result with `en-chart:pj` after importing `/+  pj=plot-json`, or run the document in the workbench to display it in Preview.

`grid-options:plot` has four fields:

| Field | Mold | Purpose |
|---|---|---|
| `titles` | `(list @t)` | Titles in cell order |
| `title-font` | `font:plot` | Title annotation font |
| `title-offset` | `@rd` | Offset above each cell in paper coordinates |
| `grid` | `layout-grid:plot` | Pattern, row order, gaps, and other grid settings |

Use `[~ ~ .~0 ~]` for no titles or additional grid settings. Defaults are `%independent` and `%top-to-bottom`; the default x/y gaps are 0.2/0.3 for independent grids and 0.1/0.1 for coupled grids. `%coupled` assigns trace x axes by column and y axes by row. Title annotations are centered above the cells and precede existing annotations.

Cells can contain Cartesian, scene, polar, Smith, ternary, geographic, tile-map, or domain traces. Each cell must contain just one subplot family; a cell mixing families fails. Different cells can use different families, such as a scene beside a pie. Domain traces receive a row and column; other supported families receive numbered subplot references.

Supply positive dimensions and at most `rows × cols` charts. Extra charts are discarded. Supply at most one title per cell; extra titles are ignored. The helper relocates a cell's first subplot settings and is not a general nested-grid merger. Build each input chart around a single subplot; use explicit layout attributes for more complex arrangements.

UpSet already uses multiple axes and fixed domains for its matrix and two bar panels. Treat it as a complete figure rather than assuming `grid:lib` can relocate its internal arrangement. See [Set comparisons](set-comparisons.md).

## Grid settings

Layout `[%grid attrs]` takes `layout-grid:plot`. Available tags include `%rows`, `%columns`, `%pattern`, `%sub-plots`, `%x-axes`, `%y-axes`, `%domain`, `%row-order`, `%x-gap`, and `%y-gap`.

A basic grid description is:

```hoon
/-  plot
^-  layout-grid:plot
:~  [%rows 1]
    [%columns 2]
    [%pattern %independent]
==
```

Direct grid settings describe arrangement; they do not supply traces. `with-layout-grid:lib` merges those settings without moving traces. Use `grid:lib` for automatic assignments, or set the trace references yourself. The workbench renders the result; general layout validation remains pending.

## Choosing an arrangement

Share axes for direct comparison with compatible units. Separate panels are useful for different coordinate systems or crowded series. Keep scales consistent when values across panels should be compared.

Later charts can override shared layout settings during composition. Style the combined result for settings that should apply to the whole figure. For category series, see [Bar and column charts](bar-and-column-charts.md).

[Reference](../reference.md) · [Users Guide](../users-guide.md)
