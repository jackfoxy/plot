# Image Export

Static export produces an image of a chart. It requires rendering support,
which Plot does not currently provide.

## Contents

- [Formats](#formats)
- [Dimensions](#dimensions)
- [Rendering and retention](#rendering-and-retention)
- [Related output](#related-output)

## Formats

| Format | Characteristics | Conceptual arm |
|---|---|---|
| PNG | Raster image suitable for fixed pixel dimensions | `save-png.chart` |
| JPEG | Lossy raster image | `save-jpg.chart` |
| SVG | Scalable vector document; some rendering features may still use raster content | `save-svg.chart` |

An image does not preserve interactive hover, zoom, or trace selection.
Retain chart data separately if those interactions or later edits matter.

## Dimensions

Choose width and height for the intended destination. Text and markers must
remain readable at the displayed size. Raster exports need enough pixels
for that size; a larger image does not repair ambiguous labels or units.

No dimensions, scale defaults, background policy, or format-specific options
have been defined for Plot.

## Rendering and retention

Image export needs a renderer capable of producing the requested format.
The source charting system uses additional rendering support for this work;
its package or browser requirements are not a Plot installation procedure.

A Gall poke would request export. A scry could read a retained image only
after storage, paths, and response marks were defined. A scry itself cannot
start the export. Plot currently defines none of these contracts.

## Related output

Use [HTML output](output.md) when a browser-rendered document is required.
See [Display options](display-options.md) for the document settings and
[Gall API](gall-api.md) for the distinction between acknowledgement and result.

[Reference](../reference.md) · [Users Guide](../users-guide.md)
