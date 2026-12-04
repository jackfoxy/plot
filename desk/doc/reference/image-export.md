# Image Export

The Preview pane renders charts with the vendored plotly.js runtime.
Dedicated Plot PNG/SVG download controls and image-producing agent actions
remain pending. Renderer modebar behavior is separate from those planned
controls; figure JSON encoding is available as a library operation.

## Contents

- [Planned formats](#planned-formats)
- [Image settings](#image-settings)
- [Dimensions and retention](#dimensions-and-retention)

## Planned formats

| Format | Use |
|---|---|
| PNG | Raster output at a fixed pixel size |
| SVG | Scalable output; some rendered content may still be raster |

An exported image does not retain hover, zoom, or trace selection. Keep the
source chart separately for editing and future rendering.

## Image settings

`config:plot` accepts `%to-image-button-options` with a
`to-image-button-options:plot` payload. These settings can be attached with
`with-config:lib` and are serialized into figure JSON; they do not establish
which download controls Plot exposes.

Its format enum includes `%png`, `%jpeg`, `%webp`, `%svg`, and `%full-json`.
Those alternatives are schema coverage, not implemented Plot export features.

## Dimensions and retention

Choose dimensions that keep labels and markers readable. Plot has not wired
export sizes or image retention into the application. Do not assume an image
can be retrieved through a scry; no such path exists.

See [Output](output.md) for the planned distinction between ship-generated
JSON and HTML and browser-generated images.

[Reference](../reference.md) · [Users Guide](../users-guide.md)
