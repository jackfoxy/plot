# Display Options

The `display` field of `chart:plot` is a list of `display-option:plot` values.
These options and their core transforms are implemented; standalone HTML
generation is pending. Figure JSON excludes the display field.

## Contents

- [Document options](#document-options)
- [Renderer reference](#renderer-reference)
- [Document and chart titles](#document-and-chart-titles)
- [Producing HTML](#producing-html)

## Document options

| Tag | Payload | Meaning |
|---|---|---|
| `%document-title` | `@t` | Browser-page title |
| `%document-charset` | `@t` | Document character encoding |
| `%document-description` | `@t` | Page metadata |
| `%document-favicon` | `manx` | Favicon markup |
| `%additional-head-tags` | `marl` | Additional document-head markup |
| `%chart-description` | `marl` | Explanatory markup accompanying the chart |
| `%plot-js-reference` | `%link`, `%inline`, or `%none` | Runtime inclusion choice |

For example, `~[[%document-title 'Room temperatures']]` supplies one display
option. There is no `display-options:plot` record; use the chart's `display`
list and the tags above. After importing `/+  lib=plot`, apply
`(with-display-options:lib options)` to replace options by tag, or
`(set-display-options:lib options)` to replace the entire display list.
`with-description:lib` accepts chart-description markup; `with-head-tags:lib`
replaces additional head markup, while `with-additional-head-tags:lib`
appends to it. These markup helpers take `marl`.

## Renderer reference

| Value | Intended use |
|---|---|
| `%link` | Reference a separately served renderer |
| `%inline` | Include the renderer in the generated document |
| `%none` | Leave runtime provision to the containing page |

Only the choices are defined. The HTML builder, resource URL, and embedded
bundle are not implemented. The full plotly.js 4.3.1 runtime is served at
`/apps/plot/plotly.js`; geographic charts additionally need the geo-assets
file, which is not bundled yet.

## Document and chart titles

`%document-title` identifies the browser page. The layout's `%title` labels
the plot. `%chart-description` can explain sources, units, or interpretation
outside the plotted region.

## Producing HTML

Display options do not produce a document by themselves. The intended
implementation will prepare HTML on the ship and deliver it for download.
See [Output](output.md).

[Reference](../reference.md) · [Users Guide](../users-guide.md)
