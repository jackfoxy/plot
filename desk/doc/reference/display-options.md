# Display Options

Display options describe the document containing a chart. They are distinct
from the chart layout and from the action of producing output.

## Contents

- [Document mold](#document-mold)
- [Renderer reference](#renderer-reference)
- [Document and chart titles](#document-and-chart-titles)
- [Producing HTML](#producing-html)

## Document mold

`display-options:plot` is the `display-options` face of `chart:plot`. It
describes document-level choices rather than observations or axis settings.

| Field | Meaning |
|---|---|
| `title` | Browser-page title |
| `description` | Metadata describing the page |
| `charset` | How the document text is encoded |
| `head` | Additional head content, such as favicons or meta tags |
| `chart-description` | Explanatory content accompanying the chart |
| `renderer` | How the document obtains the rendering runtime |

The exact field names are planned; the responsibilities above are fixed.

## Renderer reference

An HTML chart needs a rendering runtime. Plot's runtime is plotly.js
**4.3.1**, pinned in the desk and served from `/apps/plot/`. The `renderer`
field selects one of:

| Value | Meaning |
|---|---|
| `local` | The document loads the runtime served by the desk. It works offline. |
| `inline` | The runtime is embedded in the document. It works offline, but the file is large. |

A standalone document with `local` depends on the desk serving the runtime.
An `inline` document does not. Plot never loads the runtime from a public
CDN.

## Document and chart titles

The document title identifies the browser page. The chart title belongs to
`layout` and labels the visualization itself. A surrounding chart description
can explain sources, units, or interpretation without putting all of that
text inside the plot.

## Producing HTML

Display options are data consumed by an output arm, `to-chart-html:plot`.
They do not save a file or open a browser. See [Output](output.md).

[Reference](../reference.md) · [Users Guide](../users-guide.md)
