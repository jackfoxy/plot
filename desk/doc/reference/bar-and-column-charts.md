# Bar and Column Charts

`bar:lib` constructs horizontal bars; `column:lib` constructs vertical columns. Both return a `chart:plot` containing a `%bar` trace. Import `/+  lib=plot` for constructors and `/-  plot` for molds.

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

Constructors take values first and a `bar:plot` options list second. Supply category labels through `%y` for horizontal bars or `%x` for columns. For example, this document returns a vertical bar chart:

```hoon
/-  plot
/+  lib=plot
^-  chart:plot
%+  column:lib  [%rd ~[.~12 .~8]]
:~  [%x %t ~['Apples' 'Pears']]
    [%name 'Orders']
==
```

Options merge into constructor defaults and can override them. For direct trace construction, wrap a `bar:plot` attribute list with `%bar` and place it in a chart's `traces`. There is no `column:plot` mold.

## Grouped series

Place one `%bar` trace per series in `traces`, or combine single-series charts with `combine:lib`. Add `[%bar-mode %group]` to `layout`, or apply `(with-layout:lib ~[[%bar-mode %group]])`, for grouped bars. `%offset-group` and `%alignment-group` are trace attributes for coordinating related series. Keep category labels aligned.

## Stacked series

`stacked-bar:lib` and `stacked-column:lib` take the same arguments as `bar:lib` and `column:lib`, with layout `%bar-mode %stack` set. Combine one chart per series with `combine:lib`. Layout `%bar-mode` accepts `%stack`, `%relative`, `%group`, or `%overlay`. Use stacking when the sum is meaningful and values share units. For negative and positive contributions, choose a stacking mode appropriate to that data.

`%bar-norm` selects normalization; `%bar-gap` and `%bar-group-gap` control spacing. The serializer passes these attributes to the renderer in figure JSON. The workbench preview renders the resulting figure. Missing observations remain distinct from zero contributions.

## Bars and histograms

Bar values are already associated with categories. `histogram:plot` describes samples to aggregate into bins. The runner converts supported histograms to `%bar` traces with computed centers and sizes; the source still describes a histogram. Neither trace imports data or runs a database query. See [Data and chart types](data-and-chart-types.md) and [Statistics](statistics.md).

To order categories by their values, set `%category-order` on the category axis, for example `[%category-order %total-descending]` on x for columns. The statistics pass resolves supported scatter/bar cases into an explicit `%category-array` on the ship.

[Reference](../reference.md) · [Users Guide](../users-guide.md)
