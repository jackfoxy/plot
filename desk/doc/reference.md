# Plot Reference

Plot's chart data model is implemented in `sur/plot.hoon`: 47 trace families,
typed attributes, styling, layouts, configuration, frames, and display
options. Constructors, serialization, rendering, document execution, and the
chart Gall API remain pending. Start with the [Users Guide](users-guide.md)
for a chart-source example.

## Contents

- [Preliminaries](reference/preliminaries.md): current capabilities and limits.
- [Chart molds](reference/chart-molds.md): exact chart fields, traces, templates, and frames.
- [Values and data](reference/values-and-data.md): arrays, missing values, colors, and axis references.
- [Data and chart types](reference/data-and-chart-types.md): all 47 trace tags and common chart choices.
- [Bar and column charts](reference/bar-and-column-charts.md): orientation, grouping, and stacking.
- [Styling](reference/styling.md): title, axis, marker, line, and interaction attributes.
- [Composition](reference/composition.md): multiple traces, numbered subplots, and grids.
- [Display options](reference/display-options.md): implemented standalone-document tags.
- [Documents](reference/documents.md): chart source using the current molds.
- [Output](reference/output.md): current data and planned downloads.
- [Image export](reference/image-export.md): schema options and planned PNG/SVG exports.
- [Gall API](reference/gall-api.md): current agent behavior and pending chart contracts.

## Credits

Plotly.NET inspires the chart model; the typed attributes target the plotly.js
4.3.1 schema. See [About Plot](about.md) and the
[original license](plotly-net-license.md).
