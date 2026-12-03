# Image Export

Image export produces a PNG, SVG, or JPEG of a chart in the browser. It
requires the rendered preview; Plot does not export images on the ship.
These exports are planned and not yet implemented.

## Contents

- [Formats](#formats)
- [Dimensions](#dimensions)
- [Retention](#retention)
- [Related output](#related-output)

## Formats

| Format | Characteristics | Browser control |
|---|---|---|
| PNG | Raster image at fixed pixel dimensions | Download PNG |
| SVG | Scalable vector document; some features may stay raster | Download SVG |

JPEG is not offered in the first release; it is a lossy raster format and
adds no capability over PNG for charts.

An image does not preserve interactive hover, zoom, or trace selection.
Retain the figure JSON separately if those interactions or later edits matter.

## Dimensions

Choose width and height for the intended destination. Text and markers must
remain readable at the displayed size. Raster exports need enough pixels
for that size; a larger image does not repair ambiguous labels or units.

Plot uses the preview's current size as the export size. Fixed export sizes
are not defined yet.

## Retention

Plot does not store exported images. Each download is produced from the
current preview and delivered to the browser. A scry cannot produce or read an
image.

## Related output

Use the standalone HTML export when a browser-rendered document is required.
See [Display options](display-options.md) for document settings and
[Output](output.md) for the output arms.

[Reference](../reference.md) · [Users Guide](../users-guide.md)
