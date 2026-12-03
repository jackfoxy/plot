# Chart Molds

`sur/plot.hoon` defines the chart and its components. These molds can be used
now to construct chart values; producing a rendered chart remains pending.

## Contents

- [Chart](#chart)
- [Traces](#traces)
- [Layout and configuration](#layout-and-configuration)
- [Templates](#templates)
- [Frames](#frames)

## Chart

| Face | Mold | Contents |
|---|---|---|
| `traces` | `(list trace:plot)` | Ordered series or other trace objects |
| `layout` | `layout:plot` | Axes, title, legend, and subplot arrangement |
| `config` | `config:plot` | Renderer and interaction settings |
| `frames` | `(list frame:plot)` | Animation frame descriptions |
| `display` | `(list display-option:plot)` | Standalone-document settings |

All five fields are present. Empty lists omit settings or content. The empty
chart has five empty lists; it contains no visible data.

## Traces

Each `trace:plot` is a tag paired with its attribute list, for example
`[%scatter attrs]`, `[%bar attrs]`, or `[%box-plot attrs]`. The corresponding
payload molds are `scatter:plot`, `bar:plot`, and `box-plot:plot`.

A scatter trace can describe points, lines, or both through `%mode`. Several
traces can share a chart; each retains its own data and styling. See
[Data and chart types](data-and-chart-types.md) for all 47 trace tags.

A trace name identifies a series. Coordinate sequences, labels, sizes, and
per-point colors must refer to the same observations in the same order.

## Layout and configuration

`layout:plot` is a list of `layout-attr:plot`. It includes titles, axes,
legends, subplot containers, templates, and chart-wide presentation.

`config:plot` is a list of `config-attr:plot`. It includes `%responsive`,
`%static-plot`, `%editable`, `%display-mode-bar`, `%scroll-zoom`, and
`%to-image-button-options`. These settings describe future renderer behavior;
they do not make the current page interactive.

See [Styling](styling.md), [Composition](composition.md), and
[Display options](display-options.md).

## Templates

`template:plot` contains `data=(list trace:plot)` and `layout=layout:plot`.
Attach it with `[%template template-value]` in the layout. It describes
default trace styles and layout settings. Template application and merging
are not implemented yet.

## Frames

A `frame:plot` is an attribute list:

| Tag | Value | Purpose |
|---|---|---|
| `%name` | `@t` | Frame identifier |
| `%group` | `@t` | Frame group |
| `%traces` | `(list @ud)` | Target trace indices |
| `%baseframe` | `@t` | Base frame name |
| `%data` | `(list trace:plot)` | Trace updates |
| `%layout` | `layout:plot` | Layout updates |
| `%raw` | `key=@t val=json` | Explicit JSON attribute |

The chart holds frames in its `frames` list. Animation playback and frame
validation are not implemented.

[Reference](../reference.md) · [Users Guide](../users-guide.md)
