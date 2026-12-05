::  plot-map: Plotly.NET's geo and tile-map chart constructors
::  (ChartAPI/ChartMap), and the ship's offline rules for maps
::
::    Constructors as in lib/plot-2d.hoon: the F# overload's required
::    arguments, then the trace's attribute list for F#'s optional
::    parameters. Plotly.NET's *Mapbox charts are the plotly.js 4.3.1
::    *map traces (MapLibre); its ChoroplethMap is the geo +choropleth.
::    F# gives every tile map the OpenStreetMap style; here the style
::    is left to +offline, which draws without the network.
::
::    +offline runs on every figure before it leaves the ship. A map
::    subplot with no style, or plotly's white-bg, gets a blank style
::    whose glyphs (text labels) come from the desk. Anything else that
::    reaches the network needs its Settings option: a named or remote
::    style, remote layer sources and GeoJSON URLs (Remote tile
::    styles), map marker symbols other than circle (Remote map
::    symbols). Without it the figure is refused, with the reason.
::
::  Example:
::    (point-map:lib [%rd ~[.~-0.13 .~2.35]] [%rd ~[.~51.5 .~48.9]] ~)
::
/-  plot
/+  *plot-polar
|%
+|  %geo
::
++  scatter-geo
  ::  Chart.ScatterGeo: longitudes, latitudes and the drawing mode
  ::
  |=  $:  lon=data:plot
          lat=data:plot
          mode=(list mode:sp:plot)
          opts=scatter-geo:plot
      ==
  ^-  chart:plot
  (one (trace-of %scatter-geo ~[[%lon lon] [%lat lat] [%mode mode]] opts))
::
++  point-geo
  ::  Chart.PointGeo
  ::
  |=  [lon=data:plot lat=data:plot opts=scatter-geo:plot]
  ^-  chart:plot
  (scatter-geo lon lat (show-text ~[%markers] opts) opts)
::
++  line-geo
  ::  Chart.LineGeo: lines; markers by a mode in opts
  ::
  |=  [lon=data:plot lat=data:plot opts=scatter-geo:plot]
  ^-  chart:plot
  (scatter-geo lon lat (show-text ~[%lines] opts) opts)
::
++  bubble-geo
  ::  Chart.BubbleGeo: markers sized by `sizes`
  ::
  |=  $:  lon=data:plot
          lat=data:plot
          sizes=(list @rd)
          opts=scatter-geo:plot
      ==
  ^-  chart:plot
  =/  own=scatter-geo:plot
    :~  [%lon lon]
        [%lat lat]
        [%mode (show-text ~[%markers] opts)]
        [%marker (sized sizes)]
    ==
  (one (trace-of %scatter-geo own opts))
::
++  choropleth
  ::  Chart.ChoroplethMap: a value per location, colored on a geo map;
  ::  locations are country codes unless opts set a location mode
  ::
  |=  [locations=data:plot z=data:plot opts=choropleth:plot]
  ^-  chart:plot
  (one (trace-of %choropleth ~[[%locations locations] [%z z]] opts))
::
+|  %tile-map
::
++  scatter-map
  ::  Chart.ScatterMapbox: longitudes, latitudes and the drawing mode
  ::
  |=  $:  lon=data:plot
          lat=data:plot
          mode=(list mode:sp:plot)
          opts=scatter-map:plot
      ==
  ^-  chart:plot
  (one (trace-of %scatter-map ~[[%lon lon] [%lat lat] [%mode mode]] opts))
::
++  point-map
  ::  Chart.PointMapbox
  ::
  |=  [lon=data:plot lat=data:plot opts=scatter-map:plot]
  ^-  chart:plot
  (scatter-map lon lat (show-text ~[%markers] opts) opts)
::
++  line-map
  ::  Chart.LineMapbox: lines; markers by a mode in opts
  ::
  |=  [lon=data:plot lat=data:plot opts=scatter-map:plot]
  ^-  chart:plot
  (scatter-map lon lat (show-text ~[%lines] opts) opts)
::
++  bubble-map
  ::  Chart.BubbleMapbox: markers sized by `sizes`
  ::
  |=  $:  lon=data:plot
          lat=data:plot
          sizes=(list @rd)
          opts=scatter-map:plot
      ==
  ^-  chart:plot
  =/  own=scatter-map:plot
    :~  [%lon lon]
        [%lat lat]
        [%mode (show-text ~[%markers] opts)]
        [%marker (sized sizes)]
    ==
  (one (trace-of %scatter-map own opts))
::
++  choropleth-map
  ::  Chart.ChoroplethMapbox: a value per feature of `geojson`, matched
  ::  by feature id unless opts set a feature id key
  ::
  |=  $:  locations=data:plot
          z=data:plot
          geojson=json
          opts=choropleth-map:plot
      ==
  ^-  chart:plot
  =/  own=choropleth-map:plot
    ~[[%locations locations] [%z z] [%geo-json geojson]]
  (one (trace-of %choropleth-map own opts))
::
++  density-map
  ::  Chart.DensityMapbox: a heat map of points; weights are [%z …]
  ::  and the radius [%radius …] in opts
  ::
  |=  [lon=data:plot lat=data:plot opts=density-map:plot]
  ^-  chart:plot
  (one (trace-of %density-map ~[[%lon lon] [%lat lat]] opts))
::
+|  %offline
::
++  glyph-url
  ::  the desk's glyph route, as MapLibre fills it in
  ::
  '/apps/plot/glyphs/{fontstack}/{range}.pbf'
::
++  blank-id  'plot-blank'
::
++  blank
  ::  plotly's white-bg style in `color`, with the desk's glyphs
  ::
  |=  color=@t
  ^-  json
  =,  enjs:format
  =/  paint  (pairs ~[['background-color' s+color]])
  =/  layer  (pairs ~[id+s+blank-id type+s+'background' paint+paint])
  =/  sources  (pairs ~[[blank-id placeholder]])
  (pairs ~[version+n+'8' sources+sources glyphs+s+glyph-url layers+a+~[layer]])
::
++  placeholder
  ::  an unused source: plotly.js 4.3.1's Plotly.react drops an empty
  ::  `sources` object from a style, and MapLibre then refuses it
  ::
  ^-  json
  =,  enjs:format
  =/  point  (pairs ~[type+s+'Point' coordinates+a+~[n+'0' n+'0']])
  (pairs ~[type+s+'geojson' data+point])
::
++  map-types
  ^-  (list @t)
  ~['scattermap' 'choroplethmap' 'densitymap']
::
++  geo-types
  ^-  (list @t)
  ~['scattergeo' 'choropleth']
::
++  offline
  ::  the figure as it draws without the network, or why it cannot:
  ::  the setting it needs, and what a document would have written
  ::
  |=  [figure=json tiles=? symbols=?]
  ^-  (each json [why=@t term=(unit @t)])
  ?.  ?=([%o *] figure)  [%& figure]
  =/  traces  (traces-of figure)
  =/  bad  (trace-need traces tiles symbols)
  ?^  bad  [%| u.bad]
  =/  layout=(map @t json)
    =/  l  (~(get by p.figure) 'layout')
    ?.(?=([~ %o *] l) ~ p.u.l)
  =/  ids=(list @t)  ~(tap in (map-ids traces layout))
  ?~  ids  [%& figure]
  =/  left=(list @t)  ids
  |-  ^-  (each json [why=@t term=(unit @t)])
  ?~  left  [%& o+(~(put by p.figure) 'layout' o+layout)]
  =/  got  (subplot (~(gut by layout) i.left o+~) tiles)
  ?:  ?=(%| -.got)  got
  $(left t.left, layout (~(put by layout) i.left p.got))
::
++  shade
  ::  the blank map styles in `color`, for the dark theme
  ::
  |=  [figure=json color=@t]
  ^-  json
  ?.  ?=([%o *] figure)  figure
  =/  l  (~(get by p.figure) 'layout')
  ?.  ?=([~ %o *] l)  figure
  =/  layout=(map @t json)
    %-  ~(urn by p.u.l)
    |=  [key=@t sub=json]
    ?.  (is-map-id key)  sub
    ?.  ?=([%o *] sub)  sub
    =/  style  (~(get by p.sub) 'style')
    ?.  &(?=([~ %o *] style) (is-blank u.style))  sub
    o+(~(put by p.sub) 'style' (blank color))
  o+(~(put by p.figure) 'layout' o+layout)
::
++  needs-geo
  ::  whether the figure draws a geo map, and so needs the geo assets
  ::
  |=  figure=json
  ^-  ?
  %+  lien  (traces-of figure)
  |=  t=json
  ?=(^ (find ~[(type-of t)] geo-types))
::
+|  %offline-helpers
::
++  traces-of
  |=  figure=json
  ^-  (list json)
  ?.  ?=([%o *] figure)  ~
  =/  d  (~(get by p.figure) 'data')
  ?.(?=([~ %a *] d) ~ p.u.d)
::
++  type-of
  |=  t=json
  ^-  @t
  ?.  ?=([%o *] t)  'scatter'
  =/  type  (~(get by p.t) 'type')
  ?.(?=([~ %s *] type) 'scatter' p.u.type)
::
++  remote
  ::  a URL with a scheme or host, which the browser fetches remotely
  ::
  |=  url=@t
  ^-  ?
  =/  u  (trip url)
  |(?=(^ (find "://" u)) =("//" (scag 2 u)))
::
++  is-map-id
  ::  map, map2, map3 …
  ::
  |=  key=@t
  ^-  ?
  ?.  =('map' (end [3 3] key))  |
  =/  rest  (rsh [3 3] key)
  |(=('' rest) ?=(^ (rush rest dem)))
::
++  is-blank
  |=  style=json
  ^-  ?
  ?.  ?=([%o *] style)  |
  =/  layers  (~(get by p.style) 'layers')
  ?.  ?=([~ %a [%o *] ~] layers)  |
  =(`s+blank-id (~(get by p.i.p.u.layers) 'id'))
::
++  map-ids
  ::  the map subplots the layout styles and the traces draw on
  ::
  |=  [traces=(list json) layout=(map @t json)]
  ^-  (set @t)
  =/  laid=(set @t)  (silt (skim ~(tap in ~(key by layout)) is-map-id))
  %-  ~(gas in laid)
  %+  murn  traces
  |=  t=json
  ^-  (unit @t)
  ?.  ?=([%o *] t)  ~
  ?~  (find ~[(type-of t)] map-types)  ~
  =/  sub  (~(get by p.t) 'subplot')
  `?.(?=([~ %s *] sub) 'map' p.u.sub)
::
++  trace-need
  ::  the first trace that reaches the network without its setting
  ::
  |=  [traces=(list json) tiles=? symbols=?]
  ^-  (unit [why=@t term=(unit @t)])
  ?~  traces  ~
  =/  t  i.traces
  ?.  ?=([%o *] t)  $(traces t.traces)
  =/  geo  (~(get by p.t) 'geojson')
  ?:  &(!tiles ?=([~ %s *] geo) (remote p.u.geo))
    :-  ~
    :_  ~
    %+  rap  3
    :~  'the GeoJSON at '  p.u.geo
        ' is remote: turn on Remote tile styles in Settings'
    ==
  ?:  |(symbols !=('scattermap' (type-of t)))  $(traces t.traces)
  =/  marker  (~(get by p.t) 'marker')
  =/  symbol=(unit json)
    ?.(?=([~ %o *] marker) ~ (~(get by p.u.marker) 'symbol'))
  =/  names=(list @t)
    ?+  symbol  ~
      [~ %s *]  ~[p.u.symbol]
      [~ %a *]  (murn p.u.symbol |=(j=json ?.(?=(%s -.j) ~ `p.j)))
    ==
  =/  odd  (skip names |=(n=@t =('circle' n)))
  ?~  odd  $(traces t.traces)
  :-  ~
  :_  `i.odd
  %+  rap  3
  :~  'the map marker symbol '  i.odd
      ' is a remote icon: turn on Remote map symbols in Settings'
  ==
::
++  subplot
  ::  one map subplot, drawn offline: a blank style unless it names
  ::  one, and the desk's glyphs
  ::
  |=  [sub=json tiles=?]
  ^-  (each json [why=@t term=(unit @t)])
  =/  m=(map @t json)  ?.(?=([%o *] sub) ~ p.sub)
  =/  layers=(list json)
    =/  l  (~(get by m) 'layers')
    ?.(?=([~ %a *] l) ~ p.u.l)
  ?:  &(!tiles (lien layers far-layer))
    :-  %|
    :_  ~
    'a map layer loads remote tiles: turn on Remote tile styles in Settings'
  =/  style  (~(get by m) 'style')
  ?:  |(?=(~ style) =(`s+'white-bg' style))
    [%& o+(~(put by m) 'style' (blank '#ffffff'))]
  ?:  ?=([~ %s *] style)
    ?:  tiles  [%& o+m]
    :-  %|
    :_  `p.u.style
    %+  rap  3
    :~  'the map style '  p.u.style
        ' loads remote tiles: turn on Remote tile styles in Settings'
    ==
  ?.  ?=([~ %o *] style)  [%& o+m]
  ::  a style object: remote sources or sprites need the setting;
  ::  without it, its glyphs come from the desk
  =/  s=(map @t json)  p.u.style
  =/  far
    ?|  (far-json (~(gut by s) 'sources' ~))
        (far-json (~(gut by s) 'sprite' ~))
    ==
  ?:  tiles  [%& o+m]
  ?:  far
    :-  %|
    :_  ~
    'the map style loads remote tiles: turn on Remote tile styles in Settings'
  =.  s  (~(put by s) 'glyphs' s+glyph-url)
  =?  s  =(`o+~ (~(get by s) 'sources'))
    (~(put by s) 'sources' (pairs:enjs:format ~[[blank-id placeholder]]))
  [%& o+(~(put by m) 'style' o+s)]
::
++  far-layer
  ::  a layout map layer whose source the browser fetches remotely
  ::
  |=  layer=json
  ^-  ?
  ?.  ?=([%o *] layer)  |
  =/  source  (~(get by p.layer) 'source')
  ?+  source  |
    [~ %s *]  (remote p.u.source)
    [~ %a *]  (lien p.u.source |=(j=json &(?=(%s -.j) (remote p.j))))
  ==
::
++  far-json
  ::  any remote URL anywhere in `j`
  ::
  |=  j=json
  ^-  ?
  ?+  j  |
    [%s *]  (remote p.j)
    [%a *]  (lien p.j far-json)
    [%o *]  (lien ~(val by p.j) far-json)
  ==
--
