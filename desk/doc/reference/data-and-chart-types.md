# Data and Chart Types

Choose a mold by the structure of the data and the comparison to communicate.
These chart molds are documentation vocabulary, not implemented definitions.

## Contents

- [Chart molds](#chart-molds)
- [Coordinates and sequences](#coordinates-and-sequences)
- [Categories](#categories)
- [Distributions](#distributions)
- [Matrices](#matrices)

## Chart molds

| Mold | Data shape | Use |
|---|---|---|
| `point.chart` | Paired x and y observations | Individual points |
| `line.chart` | Paired x and y observations | Connected observations |
| `scatter.chart` | Coordinates plus a mode | Explicit point/line configuration |
| `bubble.chart` | Coordinates and sizes | A third quantity encoded by size |
| `column.chart` | Categories and values | Vertical bars |
| `bar.chart` | Categories and values | Horizontal bars |
| `histogram.chart` | Observations to bin | Frequency or normalized distribution |
| `box-plot.chart` | Sample observations | Distribution summary |
| `violin.chart` | Sample observations | Distribution shape |
| `heatmap.chart` | A matrix, with optional coordinates | Values represented by color |

## Coordinates and sequences

`point.chart` describes independent paired observations. `line.chart`
describes connected observations; order the data before using a line.
`scatter.chart` describes coordinates with an explicit marker or line mode.
`bubble.chart` adds a size per observation. Keep sizes nonnegative and state
what they measure.

For example, elapsed times 0, 5, and 10 paired with temperatures 18, 21, and
23 form three observations. A point chart emphasizes measurements; a line
chart emphasizes their progression.

## Categories

`column.chart` uses vertical bars; `bar.chart` uses horizontal bars. Each
category has a corresponding value. Choose a meaningful category order and
keep that order consistent across series. See
[Bar and column charts](bar-and-column-charts.md) for grouping and stacking.

## Distributions

`histogram.chart` describes samples to aggregate into bins. Bin width and
normalization affect interpretation: counts, proportions, and densities
are different quantities. Label the result accordingly.

`box-plot.chart` summarizes groups of observations through a median, quartiles,
and whiskers. Whisker rules and outlier handling must be explicit when an
implementation defines them; no Plot defaults exist yet.

`violin.chart` describes a distribution through an estimated density shape.
The shape depends on estimation choices. Use the same choices when comparing
groups, and retain group labels and sample counts where useful.

## Matrices

`heatmap.chart` describes a matrix of values using color. Row and column
coordinates must match the matrix dimensions. Label the axes and color scale
with their meanings and units; check the intended row orientation before
interpreting the result.

A missing cell and a cell containing zero are different observations. No
implicit fill or missing-cell convention is defined by this documentation.

[Reference](../reference.md) · [Users Guide](../users-guide.md)
