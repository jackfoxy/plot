# Geo and Map Charts

Plot provides five geographic constructors and six tile-map constructors
through `/+  lib=plot`. Import `/-  plot` for molds. Coordinates are supplied
as longitude followed by latitude, in degrees, using `data:plot`. Keep
coordinate, value, label, and size arrays aligned. Options are the trace's
attribute list; `~` means no additional options.

## Contents

- [Choosing a map](#choosing-a-map)
- [Geographic charts](#geographic-charts)
- [Tile maps](#tile-maps)
- [GeoJSON](#geojson)
- [Network settings](#network-settings)
- [Text and glyphs](#text-and-glyphs)
- [Preview and export](#preview-and-export)
- [Library preparation](#library-preparation)

## Choosing a map

| Family | Constructors | Layout |
|---|---|---|
| Geographic projection | `scatter-geo`, `point-geo`, `line-geo`, `bubble-geo`, `choropleth` | `geo:plot`, styled with `with-geo:lib` |
| Tile map (MapLibre) | `scatter-map`, `point-map`, `line-map`, `bubble-map`, `choropleth-map`, `density-map` | `tile-map:plot`, styled with `with-map:lib` |

Geographic charts use the desk's bundled geographic assets. Tile maps
default to a blank background with local text glyphs; they do not download
street tiles unless you select a remote style and enable it in Settings.

Plotly.NET's `ChoroplethMap` corresponds to `choropleth:lib`, on a geo
subplot. Its `ChoroplethMapbox` corresponds to `choropleth-map:lib`, on a
tile-map subplot. The other `*Mapbox` constructors similarly use `*-map`
names here and the renderer's `scattermap`, `choroplethmap`, or `densitymap`
trace types. See [Data and chart types](data-and-chart-types.md#constructors)
for every signature.

## Geographic charts

`scatter-geo:lib` takes longitude, latitude, mode flags, and options.
`point-geo:lib` and `line-geo:lib` take longitude, latitude, and options;
`bubble-geo:lib` adds a `(list @rd)` of sizes before options. All four use
`scatter-geo:plot`. Point and bubble start with markers, line with lines.
Setting `%text-position` adds text to those default modes; an explicit
`%mode` overrides the default.

```hoon
/-  plot
/+  lib=plot
^-  chart:plot
%^  point-geo:lib
  [%rd ~[.~-0.13 .~2.35]]
  [%rd ~[.~51.5 .~48.9]]
~[[%name 'Cities']]
```

Use `with-geo:lib` for projection, scope, coastlines, and land styling.
The trace's `%geo` number selects the subplot. Use `line-geo:lib` for
connected positions and an explicit `[%mode ~[%lines %markers]]` to show
the vertices too.

`choropleth:lib` takes locations, z values, and `choropleth:plot` options.
Country codes are the default location identifiers; this document colors
three countries:

```hoon
/-  plot
/+  lib=plot
^-  chart:plot
%^  choropleth:lib
  [%t ~['USA' 'CAN' 'MEX']]
  [%rd ~[.~3 .~2 .~1]]
~
```

Use `%location-mode` for another supported identifier convention. To color
your own GeoJSON features on a geo projection, set `%geo-json` and
`[%location-mode %geojson-id]`; without the location mode, plotly ignores the
GeoJSON and matches the built-in country codes. Set `%feature-id-key` when
the location value is not the feature's `id`. Color scales and colorbar
settings belong in the trace options.

## Tile maps

`scatter-map:lib`, `point-map:lib`, `line-map:lib`, and `bubble-map:lib`
follow the geographic constructor argument order, with `scatter-map:plot`
options. Unlike Plotly.NET's default OpenStreetMap style, these constructors
leave style selection to Plot's map preparation. Missing style or
`%white-bg` produces a blank map with desk-hosted glyphs.

This document draws two labeled points without external tile or symbol
requests:

```hoon
/-  plot
/+  lib=plot
^-  chart:plot
=/  chart
  %^  point-map:lib
    [%rd ~[.~-0.13 .~2.35]]
    [%rd ~[.~51.5 .~48.9]]
  :~  [%text %all ~['London' 'Paris']]
      [%text-position %top-center]
  ==
=/  view  ^-  tile-map:plot
  :~  [%center ~[[%lon .~1] [%lat .~50]]]
      [%zoom .~4]
  ==
((with-map:lib 1 view) chart)
```

Set `%center`, `%zoom`, `%bearing`, and `%pitch` with `with-map:lib`.
`%center` takes longitude and latitude attributes, such as
`[%center ~[[%lon .~1] [%lat .~50]]]`. A trace's `%sub-plot` selects the
numbered map; layout uses `[%map n attrs]`. Use `grid:lib` to assign panels.

`density-map:lib` takes longitude, latitude, and `density-map:plot`
options. Supply weights with `%z` and influence radius with `%radius`.
`choropleth-map:lib` takes locations, z values, a GeoJSON noun, and
`choropleth-map:plot` options. Both render on a tile-map subplot.

## GeoJSON

`%geo-json` in `scatter-geo:plot`, `choropleth:plot`, and
`choropleth-map:plot` now takes `json`, including a complete object.
It is not a `val` scalar or JSON text. Parse text with `de:json:html` when
needed and handle its unit result before calling a constructor.

For example, this FeatureCollection supplies one polygon with ID `area-a`:

```json
{
  "type": "FeatureCollection",
  "features": [{
    "type": "Feature",
    "id": "area-a",
    "properties": {},
    "geometry": {
      "type": "Polygon",
      "coordinates": [[[0, 0], [1, 0], [1, 1], [0, 1], [0, 0]]]
    }
  }]
}
```

With that parsed object bound as `geojson`, call
`(choropleth-map:lib [%t ~['area-a']] [%rd ~[.~5]] geojson ~)`.
Locations match feature IDs by default. Set `%feature-id-key` to use
another property, and keep locations aligned with z values. Inline objects
work without a remote GeoJSON fetch. A remote GeoJSON URL is a JSON string
and needs **Remote tile styles** enabled.

## Network settings

Both map network settings are off by default in **Settings** (**F2**):

| Setting | What it permits |
|---|---|
| **Remote tile styles** | Named styles other than `white-bg`, style URLs, remote style sources/sprites, remote map-layer sources, and remote GeoJSON URLs |
| **Remote map symbols** | Scatter-map marker symbols other than `circle` |

For street tiles, select a style such as `[%style %carto-positron]` through
`with-map:lib` and enable **Remote tile styles**. Enabling the setting alone
does not choose a basemap. Non-circle marker symbols need their own setting
even if remote tile styles are enabled; text labels using desk glyphs do
not require remote symbols.

For a custom style object or URL, use a raw layout attribute such as
`[%raw 'style' style-json]` inside `with-map:lib`; the typed `%style` accepts
named styles. With remote tile styles off, accepted style objects have
their glyph URL pointed at the desk, and remote sources/sprites are refused.
With the setting on, a supplied style's glyph URL is retained.

The runner reports a refused resource as a located error, using the first
matching `%term` or quoted value when available, otherwise row 1, column 1.
Cached figures, named previews, and JSON/HTML exports are checked against
current settings too. Named-chart storage still accepts readable figures
as supplied; a stored map can therefore be refused for preview or export.
These checks cover map fields in the figure's top-level traces and layout;
they are not a general browser network policy.

## Text and glyphs

The desk supplies Open Sans Regular, Bold, Italic, and Bold Italic in ranges
0–255, 256–511, and 8192–8447. Map styles use
`/apps/plot/glyphs/{fontstack}/{range}.pbf`. The route chooses the first
available font in the comma-separated stack, or an Open Sans fallback
based on the first font's weight and slant. An unavailable range returns
an empty glyph response; characters outside the subset may be missing.

These are map glyphs, not a general browser font installation. The glyph
files retain their Apache 2.0 license in `desk/web/glyphs/license.txt`.

## Preview and export

The workbench loads `/apps/plot/plotly/geo-assets.js` on the first geo
figure, then reuses it. Tile maps do not need that file. Blank tile maps
receive a dark background when the workbench applies its dark theme;
an explicit figure template bypasses automatic theme application.

HTML exports of geo figures include geographic assets before the selected
renderer: embedded for `%inline`, linked for `%link`. Default inline geo
exports can draw from disk without external requests. Default blank tile
maps without text can also draw offline, but their text glyphs are not
embedded: a downloaded file cannot reach the ship-relative glyph route.
Remote tiles, symbols, GeoJSON, and custom resources still require their
sources. See [Output](output.md).

## Library preparation

`(offline:lib figure tiles symbols)` takes figure JSON and the two setting
booleans. It returns `(each json [why=@t term=(unit @t)])`: the prepared
figure, or a refusal reason and optional source-search term. This pass adds
blank map styles and applies the map network rules. Constructors and plain
JSON encoding do not call it; the document runner and web replies do.

`(needs-geo:lib figure)` detects geo traces in the top-level `data` array.
`(shade:lib figure color)` recolors Plot's blank map styles, with `color`
as a CSS-color cord. Neither helper mutates a stored named chart.

[Reference](../reference.md) · [Users Guide](../users-guide.md)
