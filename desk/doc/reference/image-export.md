# Image Export

The **PNG** and **SVG** buttons in the Preview heading download an image
of the rendered chart. Run a document or select a named chart first.
Image generation happens in the browser through `Plotly.downloadImage`;
there is no image-producing agent action or image scry.

## Contents

- [Formats](#formats)
- [Image settings](#image-settings)
- [Dimensions and retention](#dimensions-and-retention)

## Formats

| Format | Use |
|---|---|
| PNG | Raster output at a fixed pixel size |
| SVG | Scalable output; some rendered content may still be raster |

An exported image does not retain hover, zoom, or trace selection. Keep the
source chart separately for editing and future rendering. For an interactive
copy, use **HTML** instead. The image buttons use the filenames `chart.png`
and `chart.svg`, including for named charts.

For animated charts, PNG and SVG capture the drawn chart as a static image;
they do not export a sequence or playback controls. HTML preserves the
frame definitions and interactive controls. See [Frames and animation](animation.md).

## Image settings

`config:plot` accepts `%to-image-button-options` with a
`to-image-button-options:plot` payload. These settings can be attached with
`with-config:lib` and are serialized into figure JSON for the renderer's
modebar image control. The Preview heading's separate PNG/SVG buttons pass
only their format and the filename `chart`; they do not use these options
as application export settings.

Its format enum includes `%png`, `%jpeg`, `%webp`, `%svg`, and `%full-json`.
The dedicated workbench image buttons expose PNG and SVG only.

## Dimensions and retention

The PNG/SVG buttons pass no size, so an image has the chart's drawn size in
Preview, or the layout's width and height when the chart sets them. There
are no custom export-size controls, and images are downloaded to the browser
rather than retained on the ship. Some trace families, including WebGL
content, may appear as raster images inside an SVG.

See [Output](output.md) for ship-generated
JSON and HTML and browser-generated images.

[Reference](../reference.md) · [Users Guide](../users-guide.md)
