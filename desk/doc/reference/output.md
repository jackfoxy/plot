# Output

`lib/plot-json.hoon` encodes and decodes plotly.js figure JSON. The document
runner completes supported statistics before returning encoded figures
and display options through `%plot` result subscriptions. The workbench
downloads JSON and HTML prepared on the ship, and PNG/SVG images from the
rendered preview. `lib/plot-sail.hoon` builds HTML fragments and pages.

## Contents

- [Encoding](#encoding)
- [Decoding](#decoding)
- [Script-safe text](#script-safe-text)
- [Downloads](#downloads)
- [HTML builders](#html-builders)
- [Renderer bundles](#renderer-bundles)
- [Keeping editable input](#keeping-editable-input)

## Encoding

Import `/+  pj=plot-json`. These arms take a `chart:plot` and return `json`:

| Call | Numeric output |
|---|---|
| `(en-chart:pj chart)` | Compact base64 typed arrays where supported |
| `(en-chart-decimal:pj chart)` | Plain decimal arrays |

These encoders serialize the chart as supplied; they do not invoke the
statistics pass. To match document-runner output, import
`/+  stats=plot-stats` and call `(en-chart:pj (complete:stats chart))`.
This can change trace types, such as histogram to bar, and supply explicit
contour levels while preserving the supported renderer calculation. See [Statistics](statistics.md).

For maps, the runner also applies `offline:plot-map` after encoding, using
the remote tile/symbol settings. Plain encoders leave map styles and URLs
as supplied. See [Geo and map charts](geo-and-map-charts.md#library-preparation).

Both produce `data`, `layout`, and `config`, plus `frames` when nonempty.
Frames retain their supplied trace data; the statistics pass processes the
base chart only. Playback menus and sliders are encoded in `layout`.
The chart's `display` field is excluded. The table-driven encoder maps
trace tags, attribute names, enums, flag lists, colors, scales, and subplot
references to their renderer representations. Axis 1 becomes `x`/`xaxis`;
axis 2 becomes `x2`/`xaxis2`. The last duplicate JSON key wins, including
collisions between typed and `%raw` attributes; the trace's `type` is set
from its tag.

The default encoder uses `f8` for `%rd` arrays, `i4` for `%sd` arrays whose
values fit signed 32-bit integers, and shaped `f8` for rectangular `%rd2`
matrices. Larger signed integers and ragged matrices use ordinary arrays.
Per-point `@rd` settings such as marker sizes also use typed arrays.
Explicit `%bdata` and `%json` data pass through in either encoding mode.
Decimal numeric output represents NaN and infinities as JSON null.

Dates become strings in `YYYY-MM-DD HH:MM:SS` form, with fractional seconds
when present, to microsecond precision. See [Values and data](values-and-data.md).

## Decoding

`(de-chart:pj figure)` takes a `json` noun, not JSON text, and returns
`(each chart:plot tang)`:

| Result | Meaning |
|---|---|
| `[%& chart]` | Decoded chart |
| `[%| error-tang]` | Figure could not be decoded |

The figure must be an object. Missing `data`, `layout`, `config`, and
`frames` default to empty lists. Every supplied trace must have a recognized
string `type`; an unknown trace type fails decoding. Unknown top-level
figure keys are not retained, and the decoded chart's display list is empty.

Within trace, layout, style, and frame attribute objects, unknown keys and
values that cannot be read as their expected kind are retained as
`[%raw key value]`. The decoder sorts attributes by tag, and raw attributes
by key. This preserves otherwise unreadable properties without claiming
that the renderer supports them.

Data arrays take the narrowest supported form: numbers become `%rd`, strings
that all parse as plot dates become `%da`, other strings become `%t`, flags
become `%f`, and mixed scalar data becomes `%val`. Matrices use `%rd2` or
`%val2`. Supported typed arrays decode to numeric lists: `f8` vectors and
matrices, and `i4` vectors; other typed-array forms remain `%bdata`.

Round trips preserve supported figure values, not necessarily the original
chart noun or text. Duplicate keys collapse, attribute order and data forms
normalize, dates have limited precision, and display options are absent.
Plain numeric JSON may re-encode as typed arrays with `en-chart`; use
`en-chart-decimal` when you want ordinary arrays.

## Script-safe text

`(script-safe:pj figure)` returns an `@t` JSON string with every `<` escaped
as `\u003c`. For example, text containing `</script>` cannot terminate a
script element. The JSON value is unchanged. This arm produces JSON text,
not an HTML page or a renderer call.

Given a chart value, the complete expression is:

```hoon
(script-safe:pj (en-chart:pj chart))
```

Use `(en:json:html figure)` for ordinary JSON text when script embedding is
not needed. Neither operation creates a download control.

## Downloads

Use **JSON**, **HTML**, **PNG**, or **SVG** in the Preview heading after
running a document or selecting a named chart.

| Download | Preparation |
|---|---|
| Figure JSON | Ship-generated figure at `GET /apps/plot/export.json` |
| Standalone HTML | Ship-generated Sail page at `GET /apps/plot/export.html` |
| PNG | Browser image of the drawn chart |
| SVG | Browser image of the drawn chart; some content may remain raster |

JSON and HTML use the active document's last successful output, or the
current named chart, with the requested theme. They do not run edited
source. Named-chart exports complete statistics without changing the stored
entry; use a chart scry to retrieve the original stored JSON. HTML preserves
a document's display options; named charts use the default page options.
JSON and HTML preserve stored frame definitions and controls, not the
browser's current playback position. HTML can play those frames using
the chart's menu or slider. See [Frames and animation](animation.md).
Both export routes recheck current map settings and prepare blank map
styles before theming. A refusal returns HTTP 409 with a text reason.

Both GET routes accept `?theme=light` or `?theme=dark`, defaulting to light;
the buttons send the current theme. They require an authenticated ship
session and return attachments, or HTTP 204 when no exportable chart is
selected. File names use the document name from its last successful run,
`chart` for drafts, or the named chart's name. Images use `chart.png` and
`chart.svg`. See [Gall API](gall-api.md#export-downloads).

The full plotly.js runtime is served at `/apps/plot/plotly.js` and renders
the workbench Preview pane. The web agent supplies a theme when the document
has not chosen a template and preserves the last good figure on errors.
See [Display options](display-options.md) and [Image export](image-export.md).

## HTML builders

Import `/+  sail=plot-sail`. `fragment` and `page` return HTML as `@t`:

| Call | Product |
|---|---|
| `(fragment:sail id figure)` | Chart container and script-safe JSON data element; `id` is `@t`, `figure` is `json` |
| `(page:sail figure display [name js] geo)` | Complete HTML document with display options and the supplied renderer bundle |
| `(bundle-for:sail figure)` | Bundle name as `@ta`, chosen from the figure's trace types |

For `page`, `display` is `(list display-option:plot)`, `name` is the bundle
name, and `js` is its source text as `@t`. The fourth argument, `geo`, is
`(unit @t)`: `~` for no geographic assets, or the asset source text wrapped
in a unit for a geo figure. Call `bundle-for` and supply the
corresponding vendored bundle; the library does not fetch it. The HTTP export
route performs that selection and supplies the text automatically.

When `geo` is present, `%inline` embeds those assets and `%link` references
`/apps/plot/plotly/geo-assets.js`. Both insert `geo-glue:sail` between the
assets and renderer bundle. `%none` omits both scripts; the containing page
must provide the renderer and any needed geographic assets. The builder
does not infer or fetch `geo` from the figure.

A fragment does not load or initialize the renderer. Give each fragment a
distinct ID, load plotly.js, and run the fixed `init-js:sail` script after
the fragments. It draws every container with a `data-plot-figure` attribute
from its associated JSON element. A page includes this initialization
script itself. Neither builder completes statistics, prepares map styles,
checks map network settings, or applies a theme;
prepare the figure before calling it.

Page display options set the charset (default `utf-8`), title, description
metadata, favicon, additional head markup, and description below the chart.
The last display option of each kind wins. `%plot-js-reference` defaults to
`%inline`; `%link` references the ship's bundle URL, and `%none` omits the
renderer script. See [Display options](display-options.md).

Figures are embedded as script-safe JSON, so a title containing `</script>`
remains data. Markup comes from Sail and initialization uses a fixed script.
The figure and inline bundle are inserted into the rendered markup without
converting those large texts to tapes.

## Renderer bundles

`bundle-for` checks trace types in both `data` and `frames`. It picks the
smallest covering vendored plotly.js 4.3.1 partial, falling back to `full`
when none covers every type. All five partials also support `scatter`.

| Bundle | Additional trace types |
|---|---|
| `finance` | bar, histogram, funnel, waterfall, pie, funnelarea, indicator, ohlc, candlestick |
| `cartesian` | bar, box, heatmap, histogram, histogram2d, histogram2dcontour, contour, scatterternary, violin, image, pie |
| `geo` | scattergeo, choropleth |
| `gl2d` | scattergl, splom, parcoords |
| `gl3d` | scatter3d, surface, isosurface, volume, mesh3d, cone, streamtube |

For example, scatter and pie together use `finance`, box uses `cartesian`,
and a figure combining splom and sankey needs `full`. Selection uses the
prepared figure, so statistical completion can affect the choice.
Bundles are served at `/apps/plot/plotly/<name>.js`, including `full.js`.

Default HTML embeds the selected renderer and figure, so charts requiring
no other assets can open offline. Linked HTML refers to the bundle by a
path with no host, so it draws only when served from the ship to a
logged-in browser, not as a downloaded file. Geo exports now include their
geographic assets alongside the renderer and can draw offline in inline
mode. Blank tile maps without text can also draw offline; map text still
uses the ship-relative glyph route and does not work from a downloaded file.
Remote tiles, symbols, GeoJSON URLs, and resources in custom markup are
not embedded. See [Geo and map charts](geo-and-map-charts.md#preview-and-export).

## Keeping editable input

Keep chart source for future edits and to preserve display options. Figure
JSON is renderer interchange data; images do not preserve chart data or
interaction. Save document source as `.hoon` files under `/charts` in the
`%plot` desk. The transient document-preview cache is not a substitute for
saving source. Named charts persist a publisher's figure JSON in `%plot`
state, without saving Hoon source or display options.

`%put`, `%patch`, and `%add-traces` validate figures but store the supplied
JSON without statistical completion or theming. Chart scries and Gall
updates return that stored form. The named-chart workbench preview completes
supported statistics, applies map settings, and themes the result without changing the
stored entry. See [Gall API](gall-api.md) for publishing, reading, and watching
named charts, or for submitting a source document and receiving a figure.

[Reference](../reference.md) · [Users Guide](../users-guide.md)
