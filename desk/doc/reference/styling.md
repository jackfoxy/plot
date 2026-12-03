# Styling

Trace, layout, and configuration style molds are implemented. Supply sparse
attribute lists directly; convenience transform arms are pending.

## Contents

- [Titles and axes](#titles-and-axes)
- [Trace styling](#trace-styling)
- [Layout and interaction](#layout-and-interaction)
- [Defaults and transforms](#defaults-and-transforms)

## Titles and axes

| Location | Attribute | Payload |
|---|---|---|
| Layout | `%title` | `title:plot` |
| Layout | `%x-axis`, `%y-axis` | Axis number followed by `linear-axis:plot` |
| Axis | `%title` | `title:plot` |
| Title | `%text` | `@t` |
| Layout | `%font` | `font:plot` |

For example, `[%title ~[[%text 'Temperature']]]` supplies a chart title.
`[%x-axis 1 ~[[%title ~[[%text 'Minutes']]]]]` labels the first x axis.
A title is an attribute list, not a bare text value.

## Trace styling

Scatter `%mode` is a list of mode flags. `%name` identifies the series and
`%show-legend` takes a boolean. `%visible` uses an enum that also allows
`%legendonly`.

`%marker` accepts `marker:plot`; `%line` accepts `line:plot`. Example marker
attributes are `[%size %one .~8]` and `[%color %one %hex 0x33.66cc]`.
Per-point size uses `%all`; per-point colors can use `%all` or `%data`.
See [Values and data](values-and-data.md).

Shared style molds include attributes used by several trace families.
A valid marker noun does not imply every marker setting applies to every
trace. Runtime applicability checks are pending.

## Layout and interaction

Layout includes `%width`, `%height`, `%margin`, `%paper-bg-color`,
`%plot-bg-color`, `%show-legend`, and numbered `%legend` entries. Size values
use `@rd`. Axis ranges and scales belong to `linear-axis:plot`.

`config:plot` covers renderer interaction. `%responsive` and `%static-plot`
are boolean settings; `%scroll-zoom` takes a list of allowed flags.
Configuration is represented but not yet consumed by a renderer.

## Defaults and transforms

Omitted attributes leave choices unspecified. Plot has no implemented theme
or layout-merging engine. The intended duplicate rule is last entry wins
when serialization is added.

`with-title`, axis-style helpers, and other chart transforms are planned,
not callable arms. Use the concrete title, axis, and trace attributes above.
Choose matching scales and units when comparing series.

[Reference](../reference.md) · [Users Guide](../users-guide.md)
