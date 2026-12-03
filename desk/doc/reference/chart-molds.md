# Chart Molds

A chart separates its observations from presentation and output settings.
The molds described here are conceptual and not yet implemented.

## Contents

- [Generic chart](#generic-chart)
- [Trace](#trace)
- [Layout and configuration](#layout-and-configuration)
- [Data preparation](#data-preparation)

## Generic chart

`generic-chart` describes a chart containing one or more traces and shared
presentation settings. `chart` groups the specific chart kinds documented
under [Data and chart types](data-and-chart-types.md).

| Component path | Contents |
|---|---|
| `trace.generic-chart` | Data and visual encoding for a trace |
| `layout.generic-chart` | Axes, titles, legend placement, and subplot positioning |
| `config.generic-chart` | Renderer behavior and interaction settings |
| `display-options.generic-chart` | HTML document settings and renderer references |

A multi-trace chart needs a collection of traces. Exact list fields, optional
values, and union tags remain undefined; the component names above are
structural vocabulary, not a complete noun layout.

## Trace

A trace holds related observations and their visual treatment. Coordinate
sequences, labels, marker sizes, and per-point colors must refer to the same
observations in the same order. A trace name identifies a series in a legend.

One chart kind may require several traces. A band around a line, for example,
can require separate boundary traces. Chart count and trace count therefore
need not match.

## Layout and configuration

`layout` describes shared presentation, including titles, axes, and panels.
Changing a trace's marker color is a trace-level choice; changing an axis
label is a layout choice. See [Styling](styling.md).

`config` describes renderer behavior, such as interaction and toolbar
settings. It does not contain observations. Document metadata belongs in
[Display options](display-options.md), rather than in `config`.

## Data preparation

Keep paired coordinates aligned. Choose units before combining series.
Missing observations are not zero values. Preserve the distinction when
preparing input; Plot has not defined a missing-value representation yet.

A chart value describes the desired visualization. Constructing that value
and rendering it are distinct steps. Rendering needs an implemented command
and renderer; neither is currently available.

[Reference](../reference.md) · [Users Guide](../users-guide.md)
