# Bar and Column Charts

Category charts display already associated category/value pairs. Both molds
are conceptual; Plot does not yet render them.

## Contents

- [Orientation](#orientation)
- [Grouped series](#grouped-series)
- [Stacked series](#stacked-series)
- [Bars and histograms](#bars-and-histograms)

## Orientation

| Mold | Data shape | Use |
|---|---|---|
| `column.chart` | Categories and values | Vertical bars |
| `bar.chart` | Categories and values | Horizontal bars |

Horizontal bars can accommodate long category labels. The category axis
identifies groups; the value axis shows the measured quantity. Include units
on the value axis.

## Grouped series

Grouped bars place series beside one another within each category. Align
category labels across series and give each series a distinct trace name.
For example, compare orders for two years across the same products.

Combining traces and choosing a grouping layout are separate decisions; a
combined chart alone does not specify how bars should be arranged. See
[Composition](composition.md).

## Stacked series

Stacked bars combine contributions within each category. Use them when the
sum is meaningful and all contributions use compatible units. For a
normalized stack, state whether the axis expresses fractions or percentages.

The stack order should stay consistent across categories. Missing data does
not imply a zero contribution. Negative contributions need a defined stacking
policy; this reference does not assign one.

## Bars and histograms

Use a bar or column mold for values already associated with categories. Use
`histogram.chart` for observations that need to be binned and aggregated.
Neither choice specifies an automatic database query or data-import action.

[Reference](../reference.md) · [Users Guide](../users-guide.md)
