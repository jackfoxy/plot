# Output

Chart serialization, HTML generation, and downloads are not implemented.
The available chart and display molds describe the input to that work.

## Contents

- [Current data](#current-data)
- [Planned downloads](#planned-downloads)
- [Keeping editable input](#keeping-editable-input)
- [Related chapters](#related-chapters)

## Current data

A `chart:plot` contains traces, layout, config, frames, and display options.
`lib/plot-table.hoon` supplies mappings from typed tags to renderer names and
value kinds. It is a lookup table, not an encoder or a rendering library.

No `to-json` or `to-chart-html` output arm exists yet. Constructing a valid
chart noun does not create downloadable JSON or HTML.

## Planned downloads

| Download | Preparation |
|---|---|
| Figure JSON | Encode the chart on the ship |
| Standalone HTML | Build the document on the ship using display options |
| PNG | Export a rendered preview in the browser |
| SVG | Export a rendered preview in the browser |

The browser will receive completed chart data for rendering. Data shaping,
validation, and HTML generation belong on the ship. These are planned
capabilities, not controls available in the current page.

## Keeping editable input

An image does not preserve chart data or interaction. Keep chart source for
future edits; figure JSON will be a separate interchange output. Document
storage and named-chart storage are both pending.

## Related chapters

See [Display options](display-options.md) for the implemented document tags,
[Image export](image-export.md) for planned image downloads, and
[Gall API](gall-api.md) for the current absence of chart submission and
retrieval endpoints.

[Reference](../reference.md) · [Users Guide](../users-guide.md)
