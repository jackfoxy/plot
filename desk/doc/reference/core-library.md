# Core Library

Import molds with `/-  plot` and the core library with `/+  lib=plot`.
The public library exposes `lib/plot-animate.hoon`, built on
`lib/plot-composite.hoon`, `lib/plot-map.hoon`, then `lib/plot-polar.hoon`,
`lib/plot-3d.hoon`, `lib/plot-domain.hoon`, `lib/plot-2d.hoon`, and
`lib/plot-core.hoon`. All constructors, core transforms, and templates
share the same `lib` import. Map preparation helpers are described in
[Geo and map charts](geo-and-map-charts.md#library-preparation).
See [Data and chart types](data-and-chart-types.md) for constructor signatures. Import `/+  pj=plot-json` separately for
[serialization](output.md), and `/+  stats=plot-stats` for explicit
[statistical completion](statistics.md) outside the document runner.

CSV helpers are a separate import, `/+  csv=plot-csv`: `parse` reads CSV
text and `column` retrieves a named column from one `csv-table:plot`.
They are not the chart constructor `column:lib`. See
[CSV data sources](csv-data.md) for the core-document source protocol.
`column:csv` also reads columns from [Obelisk tables](obelisk-data.md).
Documents declare relations without importing `plot-obelisk`; that adapter
is used by the agent to read and convert relation replies.

## Contents

- [Transforms and merging](#transforms-and-merging)
- [Chart operations](#chart-operations)
- [Animation helpers](#animation-helpers)
- [Layout transforms](#layout-transforms)
- [Subplot transforms](#subplot-transforms)
- [Trace transforms](#trace-transforms)
- [Configuration and display](#configuration-and-display)
- [Colors and templates](#colors-and-templates)
- [Plotly.NET correspondence](#plotlynet-correspondence)

## Transforms and merging

`transform:plot` is `$-(chart:plot chart:plot)`: a gate taking a chart and
returning a chart. Most style arms take settings and return this gate.
Apply it directly as `((with-title:lib 'Orders') chart)` or pass transforms
to `(pipe:lib chart transforms)`, which applies them in list order.

`with-` transforms merge nested typed objects. Scalars, arrays, and template
values replace earlier values; numbered subplot objects merge by tag and number. `%raw`
attributes replace by JSON key. Available `set-` counterparts replace the
whole target object. For example, setting marker size with `with-marker`
retains its earlier color; `set-marker` discards the earlier marker object.
Supplying an empty list to a merging arm does not clear an existing object.

Direct serialization has a separate rule: duplicate JSON keys in an
attribute list use the last entry, without recursively merging those
entries. Use transforms when you want nested merging.

Below, molds are from `sur/plot.hoon`, arms are addressed as `arm:lib`, and
`n` is a subplot number starting at 1. Style arms return a transform unless
stated otherwise.

## Chart operations

| Call | Result |
|---|---|
| `(pipe chart transforms)` | Chart after applying `(list transform:plot)` in order |
| `(combine charts)` | Chart with traces and frames concatenated; layout, config, and display merged left to right |
| `(add-trace trace)` | Transform appending one trace |
| `(map-traces gate)` | Transform applying a `trace:plot` → `trace:plot` gate to every trace |
| `(map-layout gate)` | Transform applying a `layout:plot` → `layout:plot` gate |
| `((grid rows cols options) charts)` | Chart arranged in a grid |
| `((single-stack options) charts)` | Chart arranged in one column |
| `invisible` | Chart with an empty scatter trace and hidden axes, for grid gaps |

See [Composition](composition.md) for grid options, examples, and limits.
Set comparisons use `venn`, `upset`, and the `membership` helper; see
[Set comparisons](set-comparisons.md) for their argument types and counting
rules. They compute counts during construction, not in the statistics pass.

## Animation helpers

| Call | Product |
|---|---|
| `(frame-of name traces)` | Named `frame:plot` from `@t` and `(list trace:plot)` |
| `(with-frames frames)` | Transform appending frames after existing frames |
| `(animation duration easing)` | JSON animate options; `duration=@ud` in milliseconds and `easing=@t` |
| `(play-button names duration)` | `update-menu:plot` with Play/Pause labels |
| `(frame-slider names duration)` | `slider:plot` with one step per frame name |
| `(frame-names names)` | JSON array from `(list @t)` |

Attach controls with `with-update-menu` and `with-slider`; they are not
chart transforms themselves. The frame helper needs a chart's `traces`
field, not a chart noun. See [Frames and animation](animation.md) for
examples, append behavior, and the current Pause-button limitation.

## Layout transforms

| Call | Settings |
|---|---|
| `(with-layout attrs)`, `(set-layout attrs)` | `layout:plot` |
| `(with-title text)` | `@t` title text |
| `(with-title-object attrs)` | `title:plot` |
| `(with-size width height)` | Two `@rd` dimensions |
| `(with-margin attrs)` | `margin:plot` |
| `(with-x-axis n attrs)`, `(with-y-axis n attrs)` | `linear-axis:plot` |
| `(with-z-axis n attrs)` | `linear-axis:plot` for scene `n` |
| `(set-axis tag n attrs)` | Replace `%x-axis` or `%y-axis` with `linear-axis:plot` |
| `(with-x-axis-range-slider n attrs)` | `range-slider:plot` |
| `(with-legend n attrs)`, `(set-legend n attrs)` | `legend:plot` |
| `(with-layout-grid attrs)`, `(set-layout-grid attrs)` | `layout-grid:plot` |
| `(with-template template)` | `template:plot` |
| `(with-color-axis n attrs)` | `color-axis:plot` |

Array helpers take an explicit `append` boolean:

| Plural arm | Item mold | Single-item arm |
|---|---|---|
| `with-annotations` | `annotation:plot` | `with-annotation` |
| `with-shapes` | `shape:plot` | `with-shape` |
| `with-selections` | `selection:plot` | `with-selection` |
| `with-layout-images` | `layout-image:plot` | `with-layout-image` |
| `with-sliders` | `slider:plot` | `with-slider` |
| `with-update-menus` | `update-menu:plot` | `with-update-menu` |

Call a plural arm as `(with-annotations:lib append items)`. `&` keeps
existing items with the **new items first**; `|` replaces the list. The
single-item arms take one item and keep existing items, also new first.

## Subplot transforms

Each listed `with-` arm has a corresponding `set-` arm. Calls take
`n=@ud` followed by the attribute list, for example
`(with-scene:lib 1 attrs)`.

| Merging arm | Attribute mold | Target |
|---|---|---|
| `with-scene` | `scene:plot` | 3D scene |
| `with-polar` | `polar:plot` | Polar subplot |
| `with-angular-axis` | `angular-axis:plot` | Axis within polar subplot |
| `with-radial-axis` | `radial-axis:plot` | Axis within polar subplot |
| `with-ternary` | `ternary:plot` | Ternary subplot |
| `with-a-axis`, `with-b-axis`, `with-c-axis` | `linear-axis:plot` | Axis within ternary subplot |
| `with-smith` | `smith:plot` | Smith subplot |
| `with-real-axis` | `real-axis:plot` | Axis within Smith subplot |
| `with-imaginary-axis` | `imaginary-axis:plot` | Axis within Smith subplot |
| `with-geo` | `geo:plot` | Geographic subplot |
| `with-map` | `tile-map:plot` | Tile-map subplot |

`(with-geo-projection:lib n attrs)` merges a `geo-projection:plot` into
geographic subplot `n`. Subplot transforms change layout settings; use
trace attributes or `grid` to assign traces to those subplots.

The 3D constructors initialize scene 1 with a perspective camera. Style its
x/y axes inside `scene:plot`; `with-x-axis` and `with-y-axis` change
Cartesian axes. `with-z-axis` changes the z axis of the numbered scene.
See [3D charts](3d-charts.md#scenes-and-cameras) for camera and scene examples.

## Trace transforms

These apply to every trace whose mold supports the target attribute.
Unsupported trace families are left unchanged. Shared style molds still
require choosing settings appropriate to the trace.

| Merging arm | Payload | Replacing arm |
|---|---|---|
| `with-marker` | `marker:plot` | `set-marker` |
| `with-line` | `line:plot` | `set-line` |
| `with-x-error`, `with-y-error`, `with-z-error` | `error:plot` | `set-x-error`, `set-y-error`, `set-z-error` |
| `with-color-bar` | `color-bar:plot` | `set-color-bar` |

`with-color-bar` targets a trace's own colorbar, not one nested in its marker.

`(with-trace-info:lib info)` takes `trace-info:plot`. Each field is a unit:
`~` leaves it unchanged, `[~ value]` supplies a value.

| Field | Value mold |
|---|---|
| `name` | `@t` |
| `visible` | `visible:sp:plot` |
| `show-legend` | `?` |
| `legend-rank` | `@rd` |
| `legend-group` | `@t` |
| `legend-group-title` | `title:plot` |

A supplied name becomes `name`, `name_1`, `name_2`, and so on across traces.
The legend group title merges with its existing object.

`(with-axis-anchor:lib x y)` takes two `(unit @ud)` values for Cartesian
axis assignments; `~` leaves that assignment unchanged.
`(with-color-axis-anchor:lib n)` and `(with-legend-anchor:lib n)` select
numbered references on traces that support them.

`with-webgl:lib` is already a transform: `(with-webgl:lib chart)` converts
scatter and scatter-polar traces to their GL variants, retaining attributes
accepted by the target trace mold. Other trace types are unchanged.

## Configuration and display

`with-config` and `set-config` take `config:plot`. `with-display-options`
and `set-display-options` take `(list display-option:plot)`; merging display
options replaces an earlier option of the same tag.

`with-description` takes `marl` for the chart description. `with-head-tags`
replaces the additional head markup; `with-additional-head-tags` appends
new markup after existing markup. Both take `marl`. These store display
settings used by `page:plot-sail` and the workbench HTML download.
See [Display options](display-options.md).

## Colors and templates

| Call | Product |
|---|---|
| `(from-keyword keyword)` | `color:plot` from `color-keyword:sp:plot` |
| `(from-hex text)` | Hex color; accepts `#rrggbb`, `rrggbb`, or `0xrrggbb` text |
| `(from-rgb r g b)` | RGB color from unsigned channels |
| `(from-argb a r g b)` | RGBA color; unsigned alpha 0–255 is converted to a decimal |
| `(from-string text)` | CSS color |
| `(from-colors colors)` | `colors:plot` with one color per point |
| `(from-color-scale-values values)` | `colors:plot` from `(list @rd)` |

Named colorscales and custom stops use `scale:plot`; see
[Values and data](values-and-data.md). The nine templates and two colorways
are exposed through `templates:lib`; see [Styling](styling.md).

## Plotly.NET correspondence

`bin/schema/parity.json` accounts for all 106 `Chart` members. Attribute
lists serve as styles, so corresponding `*Style` members share the same
Hoon arm. `saveHtml` corresponds to `page:plot-sail` and the HTML download;
`show` is omitted because the Preview pane renders charts; `withMathTex`
is omitted because MathJax is not vendored. All 86 Plotly.NET convenience
constructors have corresponding
arms. UpSet's optional `SetData` charts are not ported; see
[Set comparisons](set-comparisons.md#upset-charts). `quiver:lib` is an
additional constructor for the plotly.js quiver trace, outside that parity
count. Molds such as
`scatter:plot` describe trace attributes, while constructors return complete `chart:plot` values.

[Reference](../reference.md) · [Users Guide](../users-guide.md)
