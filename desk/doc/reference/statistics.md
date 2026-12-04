# Statistics

`lib/plot-stats.hoon` completes supported calculations on the ship before
plotly.js renders a chart. It follows the pinned plotly.js 4.3.1 calculation
behavior and leaves unsupported cases for the renderer.

## Contents

- [When calculations run](#when-calculations-run)
- [Completed forms](#completed-forms)
- [Supported settings](#supported-settings)
- [Renderer fallbacks](#renderer-fallbacks)
- [Numeric behavior](#numeric-behavior)

## When calculations run

The document runner checks the chart product, calls `complete:plot-stats`,
then encodes the completed chart. This pass runs under the evaluation CPU
limit and applies to manually assembled traces as well as constructors.
The resulting figure can contain different trace types from the source.

Constructors and `en-chart`/`en-chart-decimal` do not call this pass. For
explicit library use, import `/+  stats=plot-stats` and call
`(complete:stats chart)`, which returns a `chart:plot`. Encode that product
with `en-chart:pj` after importing `/+  pj=plot-json`. Plain encoding remains
useful when you want plotly.js to calculate the original trace itself.

## Completed forms

| Source | Completed figure |
|---|---|
| `%histogram` | `%bar` with bin centers, sizes, aggregated values, and bin-range hover text; default bar gap zero where applicable |
| `%histogram-2d` | `%heatmap` with a binned z matrix and x/y origin and step |
| `%histogram-2d-contour` | `%contour` with a binned matrix, including the contour calculation's extra edge bins |
| `%box-plot` | Quartiles, fences, notch span, mean, and standard deviation, with shown points grouped per box |
| `%violin` | Bandwidth and span set explicitly, with `%span-mode %manual`; the renderer still computes the density |
| Axis category order by value | `%category-order %array` and an explicit `%category-array` |

Box completion sets sample-data defaults for points, mean display, and
notches explicitly because the renderer's precomputed-box defaults differ.
The original chart source remains the editable description; keep it even
when the returned JSON contains computed values.

## Supported settings

The numeric calculation paths accept finite `%rd` and `%sd` sample data
on supported linear axes. Histogram completion covers automatic bins and
supported explicit bins, `%hist-func` aggregation, `%hist-norm`
normalization, cumulative settings, and empty end-bin trimming. Histograms
sharing a subplot and direction share bins under non-overlay bar modes
when the group is supported; overlay histograms are binned individually.

Box calculations support the linear, inclusive, and exclusive quartile
methods, fences, notch spans, mean, and standard deviation. Eligible
numeric positions can form several boxes. Violin completion handles one
position with at least three finite samples and nonzero spread. It uses
the supplied bandwidth or the automatic bandwidth rule, and converts soft
or hard span selection to an explicit span.

Category ordering supports ascending or descending total/sum, minimum,
maximum, mean, geometric mean, and median. Eligible axes use text categories
with numeric values across scatter/bar traces. For example,
`[%category-order %total-descending]` on a column chart's x axis sorts by
aggregated category totals.

## Renderer fallbacks

These are boundaries of ship-side completion, not a rejection of the
original chart. Cases left to plotly.js include:

- Sample data outside finite `%rd`/`%sd`, and unsupported date, log, or
  category bin/value axes.
- Explicit histogram bin-group attributes; alignment groups in grouped
  histograms; explicit start/end bounds across a shared histogram group;
  overlay histograms with no spread and no explicit bin size.
- Boxes with `%box-points %false`, existing quartile statistics, selected
  points, or per-point text/hover text.
- Violins at multiple positions, manual span mode, fewer than three samples,
  or zero sample spread.
- Category ordering involving trace families other than scatter/bar, or
  categories/data that do not meet the supported forms.

If a guarded calculation fails, the affected trace or histogram group is
kept in its original form; a failed category-order calculation leaves the
axis unchanged. This is not general chart validation: data lengths, units,
and other relationships remain the caller's responsibility. CPU-limit
aborts still stop the document run rather than falling back to the browser.

## Numeric behavior

Calculations use IEEE round-to-nearest to match JavaScript arithmetic.
Selected logarithm thresholds and powers of ten follow V8's values;
computed fractional powers can differ in the final floating-point digit.
Do not assume bit-identical JSON between original and completed charts.

The Unit 7 development checks compared 38 original/completed figure cases
with the vendored renderer, including bins, matrices, box statistics,
shown points, violin density, axis ranges, categories, and bar gaps, with
agreement to a relative tolerance of `1e-12`. This evidence covers the
checked cases, not every schema option.

[Reference](../reference.md) · [Users Guide](../users-guide.md)
