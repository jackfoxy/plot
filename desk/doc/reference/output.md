# Output

Output arms convert a chart to a value. The workbench performs the export
actions in the browser. These arms are planned and not yet implemented.

## Contents

- [Output arms](#output-arms)
- [HTML documents](#html-documents)
- [Browser exports](#browser-exports)
- [Gall delivery](#gall-delivery)

## Output arms

| Arm | Purpose |
|---|---|
| `to-chart-html:plot` | Convert a chart to a standalone HTML document, as a cord |
| `to-json:plot` | Convert a chart to plotly.js figure JSON, as a cord |

Neither arm writes a file or opens a browser. A Gall agent returns the cord
to a caller; a client decides what to do with it.

## HTML documents

`to-chart-html:plot` combines chart data with `display-options` and a runtime
reference. See [Display options](display-options.md). Retaining HTML is not
the same as retaining the editable chart definition.

## Browser exports

The workbench offers these downloads. They run in the browser, not on the ship:

| Export | Source |
|---|---|
| PNG | Rendered preview |
| SVG | Rendered preview |
| Figure JSON | `to-json:plot` |
| Standalone HTML | `to-chart-html:plot` |

An image does not preserve interactive hover, zoom, or trace selection. See
[Image export](image-export.md).

## Gall delivery

Rendering is work requested through a poke, not a side effect of a scry.
The poke acknowledgement contains no rendered chart. Reading output through
a scry requires the agent to retain it and expose a path and response type.
Plot currently defines none of these. See [Gall API](gall-api.md).

[Reference](../reference.md) · [Users Guide](../users-guide.md)
