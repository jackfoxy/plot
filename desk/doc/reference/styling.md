# Styling

Supply sparse attribute lists directly, or apply core transforms after
importing `/+  lib=plot`. The core merges styles on the ship before the
serializer prepares figure JSON for the workbench Preview pane.

## Contents

- [Titles and axes](#titles-and-axes)
- [Trace styling](#trace-styling)
- [Layout and interaction](#layout-and-interaction)
- [Merging and replacing](#merging-and-replacing)
- [Templates](#templates)

## Titles and axes

| Setting | Attribute form | Transform |
|---|---|---|
| Title text | `[%title ~[[%text text]]]` | `(with-title:lib text)` |
| Title style | `[%title attrs]` | `(with-title-object:lib attrs)` |
| X axis | `[%x-axis n attrs]` | `(with-x-axis:lib n attrs)` |
| Y axis | `[%y-axis n attrs]` | `(with-y-axis:lib n attrs)` |
| Font | `[%font attrs]` | `(with-layout:lib ~[[%font attrs]])` |

Title attributes use `title:plot`; Cartesian axes use `linear-axis:plot`.
Numbering begins at 1. A title attribute takes an attribute list;
`with-title:lib` is the shortcut taking bare `@t` text.

For example, this transform labels the first x axis:

```hoon
(with-x-axis:lib 1 ~[[%title ~[[%text 'Minutes']]]])
```

Apply the returned gate to a chart, or include it in `pipe:lib`.

For 3D charts, set `%x-axis`, `%y-axis`, and `%z-axis` inside the scene
with `with-scene:lib`. `with-z-axis:lib` also targets a scene, while
`with-x-axis:lib` and `with-y-axis:lib` target Cartesian axes. Camera and
aspect settings belong in the scene too; see [3D charts](3d-charts.md#scenes-and-cameras).

## Trace styling

Scatter `%mode` is a list of mode flags. `%name` identifies the series and
`%show-legend` takes a boolean. `%visible` uses an enum that also allows
`%legendonly`.

`with-marker:lib` takes `marker:plot`; `with-line:lib` takes `line:plot`.
Example marker attributes are `[%size %one .~8]` and
`[%color %one %hex 0x33.66cc]`. Per-point size uses `%all`; per-point colors
can use `%all` or `%data`. See [Values and data](values-and-data.md).

Trace transforms apply to all traces whose mold supports the target
attribute. To style only one series, style its chart before combining it
with others. Shared style molds include attributes used by several trace
families; a valid marker noun does not imply every setting applies to every
trace. General runtime applicability checks remain pending.

`with-trace-info:lib` sets optional names, visibility, and legend metadata.
`with-webgl:lib` converts scatter and scatter-polar traces to their GL
variants, retaining supported attributes. See [Core library](core-library.md)
for signatures, error-bar transforms, and colorbar transforms.

## Layout and interaction

`with-size:lib` takes two `@rd` values for width and height; `with-margin:lib`
takes `margin:plot`. Background colors and other layout settings can be
supplied through `with-layout:lib`. Axis ranges and scales belong to
`linear-axis:plot`.

`with-config:lib` merges `config:plot` settings; `set-config:lib` replaces
all of them. `%responsive` and `%static-plot` take booleans; `%scroll-zoom`
takes a list of allowed flags. Configuration is included in figure JSON,
and is consumed by the workbench preview.

## Merging and replacing

Omitted attributes leave choices unspecified. `with-` transforms merge
nested objects and replace scalars and arrays. A corresponding `set-` arm
replaces the target object entirely. For a chart named `chart`:

```hoon
%+  pipe:lib  chart
:~  (with-marker:lib ~[[%color %one %hex 0x33.66cc]])
    (with-marker:lib ~[[%size %one .~8]])
==
```

The marker has both color and size. Using `set-marker:lib` for the second
transform removes the earlier color. Directly encoding two duplicate
`%marker` attributes instead keeps only the last object.

List helpers such as `with-annotations:lib` accept an `append` flag:
`&` keeps existing items with new items first, while `|` replaces the list.
See [Core library](core-library.md) for the complete list of transforms.

## Templates

`templates:lib` exposes nine typed templates from `lib/plot-theme.hoon`:

| Template arm | Appearance |
|---|---|
| `light` | White background and visible axis lines |
| `light-mirrored` | Light with mirrored axes |
| `dark` | Dark background |
| `dark-mirrored` | Dark with mirrored axes |
| `fslab` | FsLab colors and styling |
| `transparent` | Transparent background |
| `transparent-mirrored` | Transparent with mirrored axes |
| `plotly` | Plotly.NET's Plotly defaults |
| `plot-dark` | Plot's dark template: `dark` extended to scenes, polar/ternary/Smith/geo subplots, and colorbars |

For example, apply `(with-template:lib plotly:templates:lib)` in a pipeline.
The template is serialized under `layout.template`; the renderer resolves
its defaults. `with-template` replaces the existing template rather than
merging its contents. No template is attached automatically to a manually
constructed chart by the core library. The workbench adds the `plotly`
template in light mode or `plot-dark` in dark mode only when `layout.template`
is absent. An explicit document template is preserved across theme changes.

Plotly.NET's `dark` template styles only the paper, the font, and the first
Cartesian axes; 3D scenes, polar, ternary, Smith, and geographic subplots,
colorbars, and carpet and table parts keep the renderer's light defaults.
`plot-dark` keeps `dark`'s colors and Cartesian axes and also styles those
subplots, colorbars, range sliders and selectors, slider and menu defaults,
annotation arrows, shapes, error bars, connectors, Sankey links, gauges,
carpet axes, and tables. Use it with `with-template:lib` to keep a dark
look outside the workbench.

Tile-map backgrounds are handled separately: the workbench shades Plot's
blank map style dark when it applies the automatic dark theme. The
`plot-dark` template does not select a remote map style. An explicit figure
template bypasses automatic theme application, including blank-map shading.
Use `shade:lib` when preparing a blank map directly; see
[Geo and map charts](geo-and-map-charts.md#library-preparation).

`plotly:colorways:templates:lib` and `fslab:colorways:templates:lib` return
`(list color:plot)` palettes. Use one in a layout `%colorway` attribute.
Named colorscales and color constructors are described in
[Values and data](values-and-data.md) and [Core library](core-library.md).

[Reference](../reference.md) · [Users Guide](../users-guide.md)
