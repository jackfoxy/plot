# Bar and Column Charts

Both orientations use `bar:plot`. Trace and grouping settings can be
composed, encoded, and previewed in the workbench. Convenience constructors
remain pending.

## Contents

- [Orientation](#orientation)
- [Grouped series](#grouped-series)
- [Stacked series](#stacked-series)
- [Bars and histograms](#bars-and-histograms)

## Orientation

| Mold | Data shape | Use |
|---|---|---|
| `bar:plot` with `%orientation %v` | `%x` categories, `%y` values | Vertical columns |
| `bar:plot` with `%orientation %h` | `%y` categories, `%x` values | Horizontal bars |

For example, this is a vertical bar attribute list:

```hoon
/-  plot
^-  bar:plot
:~  [%x %t ~['Apples' 'Pears']]
    [%y %rd ~[.~12 .~8]]
    [%orientation %v]
    [%name 'Orders']
==
```

Wrap it with `%bar` to place it in a chart's `traces`. `column:plot` is not
a mold; a `column:lib` constructor is not implemented either.

## Grouped series

Place one `%bar` trace per series in `traces`, or combine single-series
charts with `combine:lib`. Add `[%bar-mode %group]` to `layout`, or apply
`(with-layout:lib ~[[%bar-mode %group]])`, for grouped bars. `%offset-group` and `%alignment-group` are trace
attributes for coordinating related series. Keep category labels aligned.

## Stacked series

Layout `%bar-mode` accepts `%stack`, `%relative`, `%group`, or `%overlay`.
Use stacking when the sum is meaningful and values share units. For negative
and positive contributions, choose a stacking mode appropriate to that data.

`%bar-norm` selects normalization; `%bar-gap` and `%bar-group-gap` control
spacing. The serializer passes these attributes to the renderer in figure JSON.
The workbench preview renders the resulting figure. Missing observations remain distinct
from zero contributions.

## Bars and histograms

Bar values are already associated with categories. `histogram:plot` describes
samples to aggregate into bins. Neither trace imports data or runs a database
query. See [Data and chart types](data-and-chart-types.md).

[Reference](../reference.md) · [Users Guide](../users-guide.md)
