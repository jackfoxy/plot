# 3D Charts

Import `/+  lib=plot` for the ten 3D constructors and `/-  plot` for their
molds. Each constructor returns a one-trace `chart:plot` with scene 1 and
a perspective camera. Trace options merge into the constructor's defaults;
use `~` for no extra options. These constructors prepare data and settings
without a new statistical completion pass.

## Contents

- [Points, lines, and bubbles](#points-lines-and-bubbles)
- [Surfaces and meshes](#surfaces-and-meshes)
- [Vector fields](#vector-fields)
- [Volumes and isosurfaces](#volumes-and-isosurfaces)
- [Scenes and cameras](#scenes-and-cameras)
- [Preview and export](#preview-and-export)

## Points, lines, and bubbles

`scatter-3d:lib` takes x, y, z, mode flags, and `scatter-3d:plot` options.
`point-3d:lib` and `line-3d:lib` take x, y, z, and the same options, starting
with markers or lines respectively. `bubble-3d:lib` takes x, y, z, a
`(list @rd)` of marker sizes, and options. All four produce `%scatter-3d`
traces; there are no separate point, line, or bubble trace molds.

Coordinates use `data:plot`, normally `%rd` lists. Keep x, y, z, and any
per-point sizes aligned. Use `[%mode ~[%lines %markers]]` in options to add
markers to a line. Point, line, and bubble constructors add `%text` to their
default mode when `%text-position` is supplied; an explicit `%mode` option
overrides that default. The scatter constructor uses its supplied mode.

This complete document draws a path with markers:

```hoon
/-  plot
/+  lib=plot
^-  chart:plot
%:  line-3d:lib
  [%rd ~[.~0 .~1 .~2 .~3]]
  [%rd ~[.~0 .~1 .~0 .~1]]
  [%rd ~[.~0 .~1 .~2 .~3]]
  ~[[%mode ~[%lines %markers]] [%name 'Path']]
==
```

Marker and line styles belong in nested `%marker` and `%line` options.
For bubbles, a supplied `%marker` object merges with the initial size
array; an explicit `%size` replaces that array.

## Surfaces and meshes

`surface:lib` takes a z matrix as `data:plot` followed by `surface:plot`
options. Use `%rd2` with rectangular rows of heights. Optional `%x` and
`%y` coordinates go in the options; with one-dimensional coordinates, x
corresponds to columns and y to rows. Without them, the renderer uses grid
indices.

```hoon
/-  plot
/+  lib=plot
^-  chart:plot
=/  heights  ^-  data:plot
  :-  %rd2
  :~  ~[.~0 .~1 .~0]
      ~[.~1 .~2 .~1]
      ~[.~0 .~1 .~0]
  ==
(surface:lib heights ~)
```

`mesh-3d:lib` takes vertex x, y, z arrays and `mesh-3d:plot` options.
For explicit triangles, supply `%i`, `%j`, and `%k` as data arrays of
zero-based vertex indices. Each aligned triple identifies one triangle;
keep the three index arrays equally long and every index within the vertex
count. For example, this mesh contains one triangle:

```hoon
/-  plot
/+  lib=plot
^-  chart:plot
%:  mesh-3d:lib
  [%rd ~[.~0 .~1 .~0]]
  [%rd ~[.~0 .~0 .~1]]
  [%rd ~[.~0 .~0 .~1]]
  :~  [%i %rd ~[.~0]]
      [%j %rd ~[.~1]]
      [%k %rd ~[.~2]]
  ==
==
```

Without explicit triangles, plotly.js triangulates the vertices; the
`%alpha-hull` option controls that behavior. Color, intensity, lighting,
and opacity belong in trace options. Constructors do not validate matrix
dimensions or triangle indices.

## Vector fields

`cone:lib` and `stream-tube:lib` take x, y, z positions, u, v, w vector
components, and their respective `cone:plot` or `stream-tube:plot` options.
All six inputs are `data:plot`; use aligned numeric arrays describing the
same samples. Cones show vectors at the supplied positions. Stream tubes
follow a vector field sampled on a grid; they do not take a precomputed
list of tube vertices.

Supply stream-tube starting positions in `[%starts attrs]`, where
`attrs` is `stream-tube-starts:plot` containing `%x`, `%y`, and `%z` data.
This corresponds to Plotly.NET's `TubeStarts` parameter. Tube construction
and rendering happen in plotly.js. Use `quiver:lib` for two-dimensional
vectors instead.

## Volumes and isosurfaces

`volume:lib` and `iso-surface:lib` take x, y, z, value, and their respective
trace options. Each of the four arrays is `data:plot`: flattened grid
coordinates and one scalar value per point, in matching order. These are
one-dimensional sample arrays, unlike a surface's matrix of heights.

Use `%iso-min` and `%iso-max` to select the scalar interval, and nested
`%surface` options for surface settings such as `%count`. Opacity, colors,
caps, and slices also belong in the trace options. The constructors do not
sample a function or check that the supplied coordinates form a valid grid.
See [Data and chart types](data-and-chart-types.md#constructors) for all ten
constructor signatures.

## Scenes and cameras

The constructors create scene 1 with a perspective camera. To change it,
apply `(with-scene:lib 1 attrs)`, where `attrs` is `scene:plot`. Camera
settings are a nested `camera:plot` object with `%eye`, `%center`, `%up`,
and `%projection`. For example, this transform selects an orthographic
camera and labels all three axes:

```hoon
=/  camera  ^-  camera:plot
  ~[[%projection ~[[%projection-type %orthographic]]]]
=/  scene  ^-  scene:plot
  :~  [%camera camera]
      [%x-axis ~[[%title ~[[%text 'X']]]]]
      [%y-axis ~[[%title ~[[%text 'Y']]]]]
      [%z-axis ~[[%title ~[[%text 'Height']]]]]
  ==
(with-scene:lib 1 scene)
```

Apply the returned gate to a chart or include it in `pipe:lib`. Scene x/y
axes belong inside `%scene`; `with-x-axis:lib` and `with-y-axis:lib` target
Cartesian axes outside the scene. `with-z-axis:lib` is a shortcut for a
scene's z axis. Set `%aspect-mode` or `%aspect-ratio` in the scene to control
its proportions.

Combining default 3D charts overlays their traces in scene 1. Use `grid:lib`
for separate scenes. A trace's `[%scene n]` option selects scene n, but does
not move the constructor's scene-1 layout settings; configure scene n or
let the grid helper relocate the settings. See [Composition](composition.md).

## Preview and export

3D charts render with WebGL in Preview. The workbench releases WebGL
contexts whose canvases are removed when a chart is replaced or cleared.
In dark mode the workbench's `plot-dark` template styles scenes, their
axes, and colorbars. Plotly.NET's `dark` template, applied by a document,
styles only Cartesian axes: a scene then has no background planes and grid
lines close to the page color. See [Styling](styling.md).

The usual JSON, HTML, PNG, and SVG downloads apply. A figure containing only
these 3D traces uses the `gl3d` bundle for HTML export; mixed families may
require the full bundle. Default inline HTML includes the renderer and can
draw these charts offline with WebGL available. SVG exports can contain
rasterized 3D content. See [Output](output.md) and [Image export](image-export.md).

[Reference](../reference.md) · [Users Guide](../users-guide.md)
