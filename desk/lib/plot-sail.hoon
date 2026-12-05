::  plot-sail: a figure as HTML, in Sail
::
::    +fragment is a chart's container and the data it draws from, for
::    a page that already loads plotly.js; +page is a standalone
::    document, laid out as Plotly.NET's toEmbeddedHTML lays it out:
::    head (charset, title, description, favicon, extra head tags),
::    then the chart, then its description.
::
::    The figure rides in a <script type="application/json"> as
::    script-safe JSON, and one fixed script (+init-js) draws every
::    container on the page, so no script is built from data. Large
::    texts (the figure and an inline bundle) are spliced into the
::    rendered markup in place of empty marker elements, rather than
::    rendered through a tape.
::
::    +bundle-for picks the smallest plotly.js 4.3.1 partial bundle on
::    the desk that draws every trace type in a figure, else the full
::    one. A partial bundle draws scatter besides its listed types.
::
::    A geo figure's page carries plotly's geo assets before the bundle,
::    with +geo-glue between them, so its maps draw without the network.
::
::  Example:
::    =/  b  (bundle-for fig)
::    (page fig display [b js-of-b] ~)
::
/-  plot
/+  pj=plot-json
|%
+|  %bundles
::
++  bundles
  ::  the partial bundles kept on the desk, smallest first: name, bytes
  ::  and the trace types each draws besides scatter
  ::
  ^-  (list [name=@ta size=@ud types=(list @t)])
  :~  :+  %finance  1.298.119
      :~  'bar'  'histogram'  'funnel'  'waterfall'  'pie'  'funnelarea'
          'indicator'  'ohlc'  'candlestick'
      ==
      :+  %cartesian  1.390.985
      :~  'bar'  'box'  'heatmap'  'histogram'  'histogram2d'
          'histogram2dcontour'  'contour'  'scatterternary'  'violin'
          'image'  'pie'
      ==
      [%geo 1.400.362 ~['scattergeo' 'choropleth']]
      [%gl2d 1.489.342 ~['scattergl' 'splom' 'parcoords']]
      :+  %gl3d  1.753.664
      :~  'scatter3d'  'surface'  'isosurface'  'volume'  'mesh3d'  'cone'
          'streamtube'
      ==
  ==
::
++  bundle-for
  ::  the smallest bundle that draws every trace type, or %full
  ::
  |=  figure=json
  ^-  @ta
  =/  types  (trace-types figure)
  =/  fits
    %+  skim  bundles
    |=  [@ta @ud has=(list @t)]
    %+  levy  types
    |=(t=@t |(=('scatter' t) ?=(^ (find ~[t] has))))
  ?~(fits %full name.i.fits)
::
++  trace-types
  ::  the trace types a figure and its frames draw
  ::
  |=  figure=json
  ^-  (list @t)
  ?.  ?=([%o *] figure)  ~
  =/  in
    |=  traces=json
    ^-  (list @t)
    ?.  ?=([%a *] traces)  ~
    %+  turn  p.traces
    |=  t=json
    ^-  @t
    ?.  ?=([%o *] t)  'scatter'
    =/  type  (~(get by p.t) 'type')
    ?.(?=([~ %s *] type) 'scatter' p.u.type)
  =/  frames=(list json)
    =/  f  (~(get by p.figure) 'frames')
    ?.(?=([~ %a *] f) ~ p.u.f)
  =/  framed=(list @t)
    %-  zing
    %+  turn  frames
    |=  f=json
    ^-  (list @t)
    ?.  ?=([%o *] f)  ~
    (in (~(gut by p.f) 'data' ~))
  (weld (in (~(gut by p.figure) 'data' ~)) framed)
::
+|  %html
::
++  fragment
  ::  a chart's container and its data, for a page that loads plotly.js
  ::  and +init-js; ids are prefixed by `id`
  ::
  |=  [id=@t figure=json]
  ^-  @t
  =/  data-id=tape  "{(trip id)}-figure"
  =/  markup=manx
    ;div
      ;div.plot-chart(id "{(trip id)}", data-plot-figure "{data-id}");
      ;script(type "application/json", id "{data-id}");
    ==
  %+  fill  (crip (en-xml:html markup))
  ~[[(figure-tag data-id) (script-safe:pj figure)]]
::
++  page
  ::  a standalone HTML document of a figure; `bundle` is the plotly.js
  ::  name and text that %inline (the default) puts in the page and
  ::  %link refers to; `geo`, the geo assets for a geo figure
  ::
  |=  $:  figure=json
          display=(list display-option:plot)
          bundle=[name=@ta js=@t]
          geo=(unit @t)
      ==
  ^-  @t
  =/  title=@t  (fall (bind (option display %document-title) text-of) '')
  =/  charset=tape
    (trip (fall (bind (option display %document-charset) text-of) 'utf-8'))
  =/  about=(unit @t)  (bind (option display %document-description) text-of)
  =/  favicon=marl
    (fall (bind (option display %document-favicon) manx-of) ~)
  =/  tags=marl
    (fall (bind (option display %additional-head-tags) marl-of) ~)
  =/  below=marl
    (fall (bind (option display %chart-description) marl-of) ~)
  =/  reference=?(%link %inline %none)
    (fall (bind (option display %plot-js-reference) reference-of) %inline)
  =/  bundle-url=tape  "/apps/plot/plotly/{(trip name.bundle)}.js"
  =/  geo-url=tape  "/apps/plot/plotly/geo-assets.js"
  =/  glue=manx  ;script: {(trip geo-glue)}
  =/  assets=marl
    ?~  geo  ~
    ?-  reference
      %none    ~
      %inline  ~[;script#plot-geo; glue]
      %link    ~[;script(src "{geo-url}"); glue]
    ==
  =/  script=marl
    %+  weld  assets
    ^-  marl
    ?-  reference
      %none    ~
      %inline  ~[;script#plot-js;]
      %link    ~[;script(src "{bundle-url}");]
    ==
  =/  markup=manx
    ;html
      ;head
        ;meta(charset "{charset}");
        ;title: {(trip title)}
        ;*  ?~  about  ~
            ~[;meta(name "description", content "{(trip u.about)}");]
        ;*  favicon
        ;*  tags
        ;style: {(trip page-css)}
        ;*  script
      ==
      ;body
        ;div.plot-chart(id "plot-chart", data-plot-figure "plot-chart-figure");
        ;script(type "application/json", id "plot-chart-figure");
        ;script: {(trip init-js)}
        ;*  below
      ==
    ==
  =/  text=@t  (crip (weld "<!doctype html>" (en-xml:html markup)))
  =/  fills=(list [@t @t])
    ~[[(figure-tag "plot-chart-figure") (script-safe:pj figure)]]
  =?  fills  ?=(%inline reference)
    [['<script id="plot-js">' js.bundle] fills]
  =?  fills  &(?=(%inline reference) ?=(^ geo))
    [['<script id="plot-geo">' (need geo)] fills]
  (fill text fills)
::
++  geo-glue
  ::  plotly.js 4.3.1's geo assets set window.Plotly, where the bundle
  ::  looks for window.PlotlyGeoAssets; move them there before the
  ::  bundle sets window.Plotly
  ::
  ^-  @t
  'window.PlotlyGeoAssets = window.Plotly;'
::
++  init-js
  ::  draws every chart container on the page from its JSON
  ::
  ^-  @t
  '''
  document.querySelectorAll('[data-plot-figure]').forEach(function (div) {
    var data = document.getElementById(div.dataset.plotFigure);
    Plotly.newPlot(div, JSON.parse(data.textContent));
  });
  '''
::
++  page-css
  ^-  @t
  'body { margin: 0; } .plot-chart { width: 100vw; height: 100vh; }'
::
+|  %helpers
::
++  option
  ::  the last display option of a kind
  ::
  |=  [display=(list display-option:plot) tag=@tas]
  ^-  (unit *)
  =/  hits  (skim `(list *)`display |=(o=* &(?=([@ *] o) =(tag -.o))))
  ?~(hits ~ `(rear hits))
::
++  text-of  |=(o=* ^-(@t ;;(@t +.o)))
++  manx-of  |=(o=* ^-(marl ~[;;(manx +.o)]))
++  marl-of  |=(o=* ^-(marl ;;(marl +.o)))
++  reference-of  |=(o=* ;;(?(%link %inline %none) +.o))
::
++  figure-tag
  ::  the opening tag of a figure's JSON element, as en-xml writes it
  ::
  |=  id=tape
  ^-  @t
  (crip "<script type=\"application/json\" id=\"{id}\">")
::
++  fill
  ::  `text` with each `with` put right after its opening tag, which
  ::  must be present, without walking the large texts as tapes
  ::
  |=  [text=@t fills=(list [tag=@t with=@t])]
  ^-  @t
  =/  small=tape  (trip text)
  =/  at=(list [pos=@ud with=@t])
    %+  sort
      %+  turn  fills
      |=  [tag=@t with=@t]
      =/  pos  (find (trip tag) small)
      ?~  pos  ~|(plot-sail+missing+tag !!)
      [(add u.pos (met 3 tag)) with]
    |=([a=[p=@ud *] b=[p=@ud *]] (lth p.a p.b))
  =|  out=(list @t)
  =/  from  0
  |-  ^-  @t
  ?~  at  (rap 3 (flop [(rsh [3 from] text) out]))
  =/  piece  (cut 3 [from (sub pos.i.at from)] text)
  $(at t.at, from pos.i.at, out [with.i.at piece out])
--
