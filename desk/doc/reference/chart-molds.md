# Chart Molds

`sur/plot.hoon` defines the chart and its components. These molds can be used
to construct chart values, apply core transforms, and encode figure JSON.
The workbench evaluates chart documents and renders their encoded figures
in Preview.

## Contents

- [Chart](#chart)
- [Traces](#traces)
- [Layout and configuration](#layout-and-configuration)
- [Templates](#templates)
- [Run output](#run-output)
- [Named-chart entries](#named-chart-entries)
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
chart has five empty lists; it contains no visible data. Constructors from
`/+  lib=plot` return this same mold; their final argument is a trace
attribute list. See [Data and chart types](data-and-chart-types.md).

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
`%to-image-button-options`. The serializer includes these in figure JSON;
they do not make the current app page interactive.

See [Styling](styling.md), [Composition](composition.md), and
[Display options](display-options.md).

## Templates

`template:plot` contains `data=(list trace:plot)` and `layout=layout:plot`.
Attach it with `[%template template-value]` in the layout or
`((with-template:lib template-value) chart)` after importing `/+  lib=plot`.
It supplies default trace styles and layout settings to the renderer through
figure JSON; it does not rewrite the chart's traces or flatten those defaults
into its layout. `with-template` replaces an earlier template value.
Nine supplied templates are described in [Styling](styling.md).

## Run output

A successful document evaluation returns `output:plot`:
`[figure=json display=(list display-option:plot)]`. The figure contains the
completed chart's renderer data; display options are retained separately
for standalone HTML. The noun `%result` carries this output, while JSON
result conversion exposes only its figure. See [Gall API](gall-api.md#results)
and [Output](output.md).

## Named-chart entries

Named charts store figure JSON rather than a `chart:plot` noun.
`chart-entry:plot` is `[figure=json rev=@ud created=@da updated=@da]`;
`chart-summary:plot` is `[name=@ta rev=@ud created=@da updated=@da]`.
The revision increments on accepted updates and is not a schema version.
`update:plot` carries chart entries, listings of summaries, deletions, and
document results. See [Gall API](gall-api.md#named-chart-storage).

## Frames

A `frame:plot` is an attribute list:

| Tag | Value | Purpose |
|---|---|---|
| `%name` | `@t` | Frame identifier |
| `%group` | `@t` | Frame group |
| `%traces` | `(list @ud)` | Zero-based target trace indices |
| `%baseframe` | `@t` | Base frame name |
| `%data` | `(list trace:plot)` | Trace updates |
| `%layout` | `layout:plot` | Layout updates |
| `%raw` | `key=@t val=json` | Explicit JSON attribute |

The chart holds frames in its `frames` list. The serializer encodes and
decodes them, and `combine:lib` concatenates them in chart order.
`(frame-of:lib name traces)` creates a named frame with trace data;
`with-frames:lib` appends frames to a chart. `play-button:lib` and
`frame-slider:lib` build controls for Preview and HTML playback.
Frame names, trace targets, and compatibility are not validated, and the
statistics pass does not complete frame traces. See
[Frames and animation](animation.md) for a complete example and control limits.

[Reference](../reference.md) · [Users Guide](../users-guide.md)
