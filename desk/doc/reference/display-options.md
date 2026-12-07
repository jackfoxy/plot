# Display Options

The `display` field of `chart:plot` is a list of `display-option:plot` values. `page:plot-sail` uses these options for standalone HTML, including the workbench's **HTML** download. Figure JSON excludes the display field; document-run results carry it separately in `output:plot`.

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

For example, `~[[%document-title 'Room temperatures']]` supplies one display option. There is no `display-options:plot` record; use the chart's `display` list and the tags above. After importing `/+  lib=plot`, apply `(with-display-options:lib options)` to replace options by tag, or `(set-display-options:lib options)` to replace the entire display list. `with-description:lib` accepts chart-description markup; `with-head-tags:lib` replaces additional head markup, while `with-additional-head-tags:lib` appends to it. These markup helpers take `marl`.

## Renderer reference

| Value | Behavior |
|---|---|
| `%link` | Load `/apps/plot/plotly/<bundle>.js`, a path without a host |
| `%inline` | Embed the selected renderer; default when the option is absent |
| `%none` | Omit the renderer script; provide plotly.js before initialization |

The export selects the smallest vendored bundle covering the figure and its frames, or `full` if no partial covers them. The Preview pane continues to use the full runtime at `/apps/plot/plotly.js`. Inline HTML includes the renderer, figure, and any supplied geo assets, but does not embed map glyphs or other resources referenced by custom markup or chart data. Linked HTML names the bundle by a path with no host, so it loads only when the page is served from the ship to a logged-in browser; a downloaded linked page opened as a file has no renderer.

## Document and chart titles

`%document-title` identifies the browser page. The layout's `%title` labels the plot. `%chart-description` can explain sources, units, or interpretation outside the plotted region.

## Producing HTML

Use **HTML** in Preview to download a page built on the ship from the last successful document output. It retains that run's display options; run again after changing them. Named charts have no display list and use page defaults. Display options do not change the workbench page itself.

For library use, import `/+  sail=plot-sail` and call `(page:sail figure display [name js] geo)` with the renderer bundle's name and source text. `geo` is `(unit @t)`: geographic asset text in a unit for geo charts, or `~` otherwise. The export route supplies this automatically. Inline/linked pages put geo assets and the fixed glue script before the renderer; `%none` leaves those resources to the containing page. The page includes the chart followed by its description. An omitted charset defaults to `utf-8`; an omitted document title is empty. The last option of each tag wins. See [Output](output.md#html-builders) for fragments, initialization, and bundle selection.

[Reference](../reference.md) · [Users Guide](../users-guide.md)
