# Display Options

Display options describe the document containing a chart. They are distinct
from the chart layout and from the action of producing output.

## Contents

- [Document mold](#document-mold)
- [Renderer references](#renderer-references)
- [Document and chart titles](#document-and-chart-titles)
- [Producing HTML](#producing-html)

## Document mold

`display-options` is a conceptual component mold, reached through
`display-options.generic-chart` in a chart value. It describes document-level
choices rather than observations or axis settings.

| Setting | Meaning |
|---|---|
| Document title | Browser-page title |
| Document description | Metadata describing the page |
| Character encoding | How the document text is encoded |
| Additional head content | Supporting document resources |
| Chart description | Explanatory content accompanying the chart |
| Renderer reference | How the document obtains the rendering runtime |

These are responsibilities, not declared field names or defaults.

## Renderer references

An HTML chart needs a rendering runtime. A document can include a runtime,
refer to a separately served resource, or depend on a containing page that
already supplies it. Whether a saved document works offline depends on that
choice and any other resources it references.

Plot bundles no chart runtime and defines no renderer-reference mold or
selection policy. Merely retaining chart data does not create a self-contained
HTML document.

## Document and chart titles

The document title identifies the browser page. The chart title belongs to
`layout.generic-chart` and labels the visualization itself. A surrounding
chart description can explain sources, units, or interpretation without
putting all of that text inside the plot.

## Producing HTML

Display options are data consumed by an output arm. They do not save a file
or open a browser. See [Output](output.md) for conversion and export arms,
and [Image export](image-export.md) for static formats.

[Reference](../reference.md) · [Users Guide](../users-guide.md)
