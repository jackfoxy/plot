# Data and Chart Types

Choose a constructor arm by the structure of the data and the comparison to
communicate. These arms are planned and not yet implemented.

## Contents

- [Constructors](#constructors)
- [Coordinates and sequences](#coordinates-and-sequences)
- [Categories](#categories)
- [Distributions](#distributions)
- [Matrices](#matrices)

## Constructors

| Constructor arm | Trace tag | Data shape | Use |
|---|---|---|---|
| `point:plot` | `%scatter`, markers only | Paired x and y observations | Individual points |
| `line:plot` | `%scatter`, lines only | Paired x and y observations | Connected observations |
| `scatter:plot` | `%scatter` | Coordinates plus a mode | Explicit point and line configuration |
| `bubble:plot` | `%scatter`, sized markers | Coordinates and sizes | A third quantity encoded by size |
| `column:plot` | `%bar`, vertical | Categories and values | Vertical bars |
| `bar:plot` | `%bar`, horizontal | Categories and values | Horizontal bars |
| `histogram:plot` | `%histogram` | Observations to bin | Frequency or normalized distribution |
| `box-plot:plot` | `%box` | Sample observations | Distribution summary |
| `violin:plot` | `%violin` | Sample observations | Distribution shape |
| `heatmap:plot` | `%heatmap` | A matrix, with optional coordinates | Values represented by color |

Each constructor returns a `chart:plot`. The trace tag is the plotly.js trace
type it produces.

## Coordinates and sequences

`point:plot` describes independent paired observations. `line:plot`
describes connected observations; order the data before using a line.
`scatter:plot` describes coordinates with an explicit marker or line mode.
`bubble:plot` adds a size per observation. Keep sizes nonnegative and state
what they measure.

For example, elapsed times 0, 5, and 10 paired with temperatures 18, 21, and
23 form three observations. A point chart emphasizes measurements; a line
chart emphasizes their progression.

## Categories

`column:plot` uses vertical bars; `bar:plot` uses horizontal bars. Each
category has a corresponding value. Choose a meaningful category order and
keep that order consistent across series. See
[Bar and column charts](bar-and-column-charts.md) for grouping and stacking.

## Distributions

`histogram:plot` describes samples to aggregate into bins. Bin width and
normalization affect interpretation: counts, proportions, and densities
are different quantities. Label the result accordingly.

`box-plot:plot` summarizes groups of observations through a median, quartiles,
and whiskers. Whisker rules and outlier handling must be explicit when an
implementation defines them; Plot defines no defaults yet.

`violin:plot` describes a distribution through an estimated density shape.
The shape depends on estimation choices. Use the same choices when comparing
groups, and retain group labels and sample counts where useful.

## Matrices

`heatmap:plot` describes a matrix of values using color. Row and column
coordinates must match the matrix dimensions. Label the axes and color scale
with their meanings and units; check the intended row orientation before
interpreting the result.

A missing cell and a cell containing zero are different observations. No
implicit fill or missing-cell convention is defined by this documentation.

[Reference](../reference.md) · [Users Guide](../users-guide.md)
