# Plot Reference

This reference describes chart molds, constructor and transform arms, chart
documents, and the Gall API. The chart model follows Plotly.NET and is written
in Hoon terms. Chart features remain unimplemented. Start with
[Preliminaries](reference/preliminaries.md) or the [Users Guide](users-guide.md).

## Contents

- [Preliminaries](reference/preliminaries.md): availability, naming, molds, tags, and arms.
- [Chart molds](reference/chart-molds.md): the chart, its traces, layout, and configuration.
- [Data and chart types](reference/data-and-chart-types.md): constructors for coordinate, category, distribution, and matrix charts.
- [Bar and column charts](reference/bar-and-column-charts.md): orientation, grouping, and stacking.
- [Styling](reference/styling.md): styling fields and transform arms.
- [Composition](reference/composition.md): grids and composition arms.
- [Display options](reference/display-options.md): HTML document settings and the plotly.js 4.3.1 runtime.
- [Output](reference/output.md): output arms and browser exports.
- [Image export](reference/image-export.md): PNG and SVG exports from the preview.
- [Documents](reference/documents.md): Hoon chart documents, imports, limits, and errors.
- [Gall API](reference/gall-api.md): pokes, scries, results, and errors.

## Credits

Plotly.NET inspires the chart model. These chapters adapt its concepts to
Hoon; they do not claim complete API parity. See [About Plot](about.md) for
credits and licensing.
