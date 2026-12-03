# Output

Output arms describe conversion and export. They are computations, not molds
or currently implemented Gall actions.

## Contents

- [Output arms](#output-arms)
- [HTML documents](#html-documents)
- [Static images](#static-images)
- [Gall delivery](#gall-delivery)

## Output arms

| Arm | Purpose |
|---|---|
| `show.chart` | Open a chart in a browser |
| `save-html.chart` | Save an HTML chart document |
| `to-chart-html.generic-chart` | Obtain chart HTML as a string |
| `save-png.chart` | Export a PNG image |
| `save-jpg.chart` | Export a JPEG image |
| `save-svg.chart` | Export an SVG image |

`to-chart-html.generic-chart` describes conversion to a value. Saving that
value or displaying it requires additional effects. A Gall agent cannot
open a user's browser simply by returning a chart noun; browser display also
needs a client that consumes the result.

## HTML documents

HTML output combines chart data with document settings and a renderer
reference. See [Display options](display-options.md). Retaining HTML is not
the same as retaining the editable chart definition.

## Static images

PNG, JPEG, and SVG serve different output needs. See
[Image export](image-export.md) for dimensions and rendering requirements.
The export arm names do not specify a filesystem or Clay path.

## Gall delivery

Rendering is work requested through a poke, not a side effect of a scry.
The poke acknowledgement contains no rendered chart. Reading output through
a scry requires the agent to retain it and expose a path and response type.

Plot currently has no output marks, retention policy, export destinations,
or chart rendering commands. See [Gall API](gall-api.md).

[Reference](../reference.md) · [Users Guide](../users-guide.md)
