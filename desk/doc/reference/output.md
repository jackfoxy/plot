# Output

`lib/plot-json.hoon` encodes and decodes plotly.js figure JSON. The document
runner completes supported statistics before returning encoded figures
through `%plot` result subscriptions.
HTML builders, download routes, and browser image exports remain pending.

## Contents

- [Encoding](#encoding)
- [Decoding](#decoding)
- [Script-safe text](#script-safe-text)
- [Planned downloads](#planned-downloads)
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

Both produce `data`, `layout`, and `config`, plus `frames` when nonempty.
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

## Planned downloads

| Download | Preparation | Status |
|---|---|---|
| Figure JSON | Encode the chart on the ship | Encoder available; download route pending |
| Standalone HTML | Build a Sail document on the ship | Pending |
| PNG | Export a rendered preview in the browser | Pending |
| SVG | Export a rendered preview in the browser | Pending |

The full plotly.js runtime is served at `/apps/plot/plotly.js` and renders
the workbench Preview pane. The web agent supplies a theme when the document
has not chosen a template and preserves the last good figure on errors.
See [Display options](display-options.md) and [Image export](image-export.md).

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
supported statistics and applies a theme on the ship without changing the
stored entry. See [Gall API](gall-api.md) for publishing, reading, and watching
named charts, or for submitting a source document and receiving a figure.

[Reference](../reference.md) · [Users Guide](../users-guide.md)
