::  plot-core: Plotly.NET's Chart members as gates over chart:plot
::
::    A transform is a gate from chart to chart; +pipe applies a list of
::    them in order. A with- arm merges into what the chart has: nested
::    objects merge, anything else (arrays included) is replaced. Its
::    set- twin replaces the object whole, as Plotly.NET's set members
::    do. Plotly.NET's *Style members are the same arms: the attribute
::    list is the style. Trace transforms reach only the traces whose
::    mold has that attribute; Plotly.NET sets it regardless and
::    plotly.js ignores it.
::
::    Internal steps are untyped, driven by lib/plot-table.hoon, and
::    clammed back to their molds.
::
::  Example:
::    %+  pipe  chart
::    :~  (with-title 'Temperature')
::        (with-x-axis 1 ~[[%title ~[[%text 'Minutes']]]])
::    ==
::
/-  plot
/+  pj=plot-json, theme=plot-theme
|%
+|  %generic
::
++  pipe
  ::  apply transforms in order
  ::
  |=  [c=chart:plot fs=(list transform:plot)]
  ^-  chart:plot
  ?~  fs  c
  $(c (i.fs c), fs t.fs)
::
++  combine
  ::  Chart.combine: traces and frames in order; layouts, configs and
  ::  display options merged left to right
  ::
  |=  charts=(list chart:plot)
  ^-  chart:plot
  =/  tab  tables:pj
  =|  out=chart:plot
  |-  ^-  chart:plot
  ?~  charts  out
  =/  c  i.charts
  %=  $
    charts  t.charts
    out     :*  (weld traces.out traces.c)
                (lay tab layout.out layout.c)
                (cfg tab config.out config.c)
                (weld frames.out frames.c)
                (merge-display display.out display.c)
            ==
  ==
::
++  add-trace
  |=  t=trace:plot
  ^-  transform:plot
  |=(c=chart:plot c(traces (snoc traces.c t)))
::
++  map-traces
  |=  f=$-(trace:plot trace:plot)
  ^-  transform:plot
  |=(c=chart:plot c(traces (turn traces.c f)))
::
++  map-layout
  |=  f=$-(layout:plot layout:plot)
  ^-  transform:plot
  |=(c=chart:plot c(layout (f layout.c)))
::
++  invisible
  ::  Chart.Invisible: an empty trace on hidden axes, for grid gaps
  ::
  ^-  chart:plot
  =/  tab  tables:pj
  =/  off=json
    %-  pairs:enjs:format
    ~[showgrid+b+| showline+b+| showticklabels+b+| zeroline+b+|]
  =/  hidden  ;;(linear-axis:plot (object tab %linear-axis off))
  :*  ~[[%scatter ~]]
      ~[[%x-axis 1 hidden] [%y-axis 1 hidden]]
      ~
      ~
      ~
  ==
::
++  single-stack
  ::  Chart.SingleStack: one column, a row per chart
  ::
  |=  opts=grid-options:plot
  |=  charts=(list chart:plot)
  ^-  chart:plot
  ((grid (lent charts) 1 opts) charts)
::
++  grid
  ::  Chart.Grid: chart i goes to cell i, row by row. Its traces move
  ::  to subplot i+1 of their kind (axes, scene, polar, smith, ternary,
  ::  geo, map) or to the cell's domain; the layout gains layout.grid
  ::  and, from opts, subplot titles as paper annotations.
  ::
  |=  [rows=@ud cols=@ud opts=grid-options:plot]
  |=  charts=(list chart:plot)
  ^-  chart:plot
  =/  tab  tables:pj
  =/  pattern=layout-grid-pattern:sp:plot  %independent
  =.  pattern
    %+  roll  grid.opts
    |=  [a=layout-grid-attr:plot p=_pattern]
    ?:(?=(%pattern -.a) p.a p)
  =/  order=layout-grid-row-order:sp:plot  %top-to-bottom
  =.  order
    %+  roll  grid.opts
    |=  [a=layout-grid-attr:plot o=_order]
    ?:(?=(%row-order -.a) p.a o)
  =/  coupled  =(%coupled pattern)
  =/  x-gap=@rd
    %+  roll  grid.opts
    |=  [a=layout-grid-attr:plot g=_?:(coupled .~0.1 .~0.2)]
    ?:(?=(%x-gap -.a) p.a g)
  =/  y-gap=@rd
    %+  roll  grid.opts
    |=  [a=layout-grid-attr:plot g=_?:(coupled .~0.1 .~0.3)]
    ?:(?=(%y-gap -.a) p.a g)
  =/  cells=(list chart:plot)
    =/  i  0
    |-  ^-  (list chart:plot)
    ?~  charts  ~
    ?:  (gte i (mul rows cols))  ~
    =/  moved
      (regrid tab coupled i +((div i cols)) +((mod i cols)) i.charts)
    [moved $(i +(i), charts t.charts)]
  =/  titles=(list annotation:plot)
    (title-notes opts rows cols order x-gap y-gap)
  =/  base=layout-grid:plot
    :~  [%rows rows]
        [%columns cols]
        [%pattern pattern]
        [%row-order order]
    ==
  =/  out  (combine cells)
  =.  out  ((with-annotations & titles) out)
  =/  both  ;;(layout-grid:plot (merge tab %layout-grid base grid.opts))
  ((with-layout-grid both) out)
::
++  regrid
  ::  Chart.Grid's step for one cell: move a chart onto subplot i+1
  ::
  |=  [tab=_tables:pj coupled=? i=@ud row=@ud col=@ud c=chart:plot]
  ^-  chart:plot
  =/  kinds=(set @tas)  (silt (turn traces.c (cury family tab)))
  ?:  (gth ~(wyt in kinds) 1)
    ~|  "plot grid: cell {<row>},{<col>} mixes subplot types {<kinds>}"
    !!
  =/  kind=@tas  ?~(kinds %none n.kinds)
  =/  id  +(i)
  =/  cell=json
    =,  enjs:format
    (pairs ~[row+(numb (dec row)) column+(numb (dec col))])
  ?:  =(%none kind)  c
  ?:  =(%domain kind)
    c(traces (turn traces.c (put-key tab 'domain' cell)))
  ?:  =(%cartesian kind)
    =^  x  layout.c  (take-subplot tab layout.c %x-axis)
    =^  y  layout.c  (take-subplot tab layout.c %y-axis)
    =/  [xa=@ud ya=@ud]  ?:(coupled [col row] [id id])
    =.  traces.c
      %+  turn  traces.c
      |=  t=trace:plot
      %.  ((put-key tab 'xaxis' s+(axis-id:pj 'x' xa)) t)
      (put-key tab 'yaxis' s+(axis-id:pj 'y' ya))
    c(layout (lay tab layout.c ~[[%x-axis id x] [%y-axis id y]]))
  ::  scene, polar, smith, ternary, geo and map: one subplot per cell
  ::
  =^  sub  layout.c  (take-subplot tab layout.c kind)
  =/  mold  (subplot-mold tab kind)
  =/  domain  [%domain [[%row (dec row)] [%column (dec col)] ~]]
  =/  placed  (merge tab mold sub ~[domain])
  =/  key=@t  ?:(?=(?(%scene %geo) kind) kind 'subplot')
  =.  traces.c  (turn traces.c (put-key tab key s+(axis-id:pj kind id)))
  c(layout (lay tab layout.c ~[[kind id placed]]))
::
++  family
  ::  the subplot kind a trace sits on, as its layout tag
  ::
  |=  [tab=_tables:pj t=trace:plot]
  ^-  @tas
  =/  keys  (~(got by keys.tab) -.t)
  ?:  (~(has by keys) 'xaxis')  %cartesian
  ?:  (~(has by keys) 'scene')  %scene
  ?:  (~(has by keys) 'geo')  %geo
  =/  sub  (~(get by keys) 'subplot')
  ?:  ?=([~ * %sub @] sub)
    =/  base  p.kind.u.sub
    ?:  ?=(?(%polar %smith %ternary %map) base)  base
    %none
  ?:  (~(has by keys) 'domain')  %domain
  %none
::
++  take-subplot
  ::  subplot 1 of a kind, merged, and the layout without that kind
  ::
  |=  [tab=_tables:pj l=layout:plot tag=@tas]
  ^-  [(list *) layout:plot]
  =/  mold  (subplot-mold tab tag)
  =/  obj=(list *)
    %+  roll  `(list *)`l
    |=  [a=* o=(list *)]
    ?.  ?=([@ @ *] a)  o
    ?.  &(=(tag -.a) =(1 +<.a))  o
    (merge tab mold o ;;((list *) +>.a))
  [obj (skip l |=(a=layout-attr:plot =(tag -.a)))]
::
++  subplot-mold
  |=  [tab=_tables:pj tag=@tas]
  ^-  @tas
  =/  row  (~(got by (~(got by molds.tab) %layout)) tag)
  ?>  ?=(%subplot -.kind.row)
  q.kind.row
::
++  title-notes
  ::  Chart.Grid's subplot titles: centred above each cell, on paper
  ::
  |=  $:  opts=grid-options:plot
          rows=@ud
          cols=@ud
          order=layout-grid-row-order:sp:plot
          x-gap=@rd
          y-gap=@rd
      ==
  ^-  (list annotation:plot)
  ::  round to nearest, as Plotly.NET's floats do; :rd truncates
  =/  rn  ~(. rd %n)
  =/  spans
    |=  [gap=@rd len=@ud keep=?]
    ^-  (list [@rd @rd])
    =/  step  (div:rn .~1 (sub:rn (sun:rn len) gap))
    =/  size  (mul:rn step (sub:rn .~1 gap))
    =/  all
      %+  turn  (gulf 0 (dec len))
      |=(i=@ud =/(s (mul:rn step (sun:rn i)) [s (add:rn s size)]))
    ?:(keep all (flop all))
  =/  xs  (spans x-gap cols &)
  =/  ys  (spans y-gap rows =(%bottom-to-top order))
  =/  spots=(list [@rd @rd])
    %-  zing
    %+  turn  ys
    |=  [* y-end=@rd]
    %+  turn  xs
    |=  [x0=@rd x1=@rd]
    [(div:rn (add:rn x0 x1) .~2) (add:rn y-end title-offset.opts)]
  =/  titles  titles.opts
  |-  ^-  (list annotation:plot)
  ?~  titles  ~
  ?~  spots  ~
  =/  [x=@rd y=@rd]  i.spots
  :_  $(titles t.titles, spots t.spots)
  :~  [%x %n x]
      [%x-ref %paper]
      [%x-anchor %center]
      [%y %n y]
      [%y-ref %paper]
      [%y-anchor %bottom]
      [%text i.titles]
      [%show-arrow |]
      [%font title-font.opts]
  ==
::
+|  %layout
::
++  with-layout
  ::  Chart.withLayout / withLayoutStyle
  ::
  |=  l=layout:plot
  ^-  transform:plot
  =/  tab  tables:pj
  |=(c=chart:plot c(layout (lay tab layout.c l)))
::
++  set-layout
  |=  l=layout:plot
  ^-  transform:plot
  |=(c=chart:plot c(layout l))
::
++  with-title
  ::  Chart.withTitle(title: string)
  ::
  |=  text=@t
  ^-  transform:plot
  (with-layout ~[[%title ~[[%text text]]]])
::
++  with-title-object
  ::  Chart.withTitle(title: Title)
  ::
  |=  t=title:plot
  ^-  transform:plot
  (with-layout ~[[%title t]])
::
++  with-size
  |=  [width=@rd height=@rd]
  ^-  transform:plot
  (with-layout ~[[%width width] [%height height]])
::
++  with-margin
  ::  Chart.withMargin / withMarginSize
  ::
  |=  m=margin:plot
  ^-  transform:plot
  (with-layout ~[[%margin m]])
::
++  with-x-axis
  ::  Chart.withXAxis / withXAxisStyle, for x axis n
  ::
  |=  [n=@ud a=linear-axis:plot]
  ^-  transform:plot
  (with-layout ~[[%x-axis n a]])
::
++  with-y-axis
  |=  [n=@ud a=linear-axis:plot]
  ^-  transform:plot
  (with-layout ~[[%y-axis n a]])
::
++  with-z-axis
  ::  Chart.withZAxis / withZAxisStyle: the z axis of scene n
  ::
  |=  [n=@ud a=linear-axis:plot]
  ^-  transform:plot
  (with-layout ~[[%scene n ~[[%z-axis a]]]])
::
++  set-axis
  ::  Chart.setAxis: replace x or y axis n
  ::
  |=  [tag=?(%x-axis %y-axis) n=@ud a=linear-axis:plot]
  ^-  transform:plot
  (set-subplot tag n a)
::
++  with-x-axis-range-slider
  |=  [n=@ud r=range-slider:plot]
  ^-  transform:plot
  (with-layout ~[[%x-axis n ~[[%range-slider r]]]])
::
++  with-legend
  ::  Chart.withLegend / withLegendStyle, for legend n
  ::
  |=  [n=@ud g=legend:plot]
  ^-  transform:plot
  (with-layout ~[[%legend n g]])
::
++  set-legend
  |=  [n=@ud g=legend:plot]
  ^-  transform:plot
  (set-subplot %legend n g)
::
++  with-layout-grid
  ::  Chart.withLayoutGrid / withLayoutGridStyle
  ::
  |=  g=layout-grid:plot
  ^-  transform:plot
  (with-layout ~[[%grid g]])
::
++  set-layout-grid
  |=  g=layout-grid:plot
  ^-  transform:plot
  =/  tab  tables:pj
  |=  c=chart:plot
  =.  layout.c  (skip layout.c |=(a=layout-attr:plot ?=(%grid -.a)))
  c(layout (lay tab layout.c ~[[%grid g]]))
::
++  with-template
  |=  t=template:plot
  ^-  transform:plot
  (with-layout ~[[%template t]])
::
++  with-color-axis
  |=  [n=@ud a=color-axis:plot]
  ^-  transform:plot
  (with-layout ~[[%color-axis n a]])
::
++  with-scene
  ::  Chart.withScene / withSceneStyle
  ::
  |=  [n=@ud s=scene:plot]
  ^-  transform:plot
  (with-layout ~[[%scene n s]])
::
++  set-scene
  |=  [n=@ud s=scene:plot]
  ^-  transform:plot
  (set-subplot %scene n s)
::
++  with-polar
  |=  [n=@ud p=polar:plot]
  ^-  transform:plot
  (with-layout ~[[%polar n p]])
::
++  set-polar
  |=  [n=@ud p=polar:plot]
  ^-  transform:plot
  (set-subplot %polar n p)
::
++  with-angular-axis
  |=  [n=@ud a=angular-axis:plot]
  ^-  transform:plot
  (with-layout ~[[%polar n ~[[%angular-axis a]]]])
::
++  set-angular-axis
  |=  [n=@ud a=angular-axis:plot]
  ^-  transform:plot
  (set-in-subplot %polar n %angular-axis a)
::
++  with-radial-axis
  |=  [n=@ud a=radial-axis:plot]
  ^-  transform:plot
  (with-layout ~[[%polar n ~[[%radial-axis a]]]])
::
++  set-radial-axis
  |=  [n=@ud a=radial-axis:plot]
  ^-  transform:plot
  (set-in-subplot %polar n %radial-axis a)
::
++  with-ternary
  |=  [n=@ud t=ternary:plot]
  ^-  transform:plot
  (with-layout ~[[%ternary n t]])
::
++  set-ternary
  |=  [n=@ud t=ternary:plot]
  ^-  transform:plot
  (set-subplot %ternary n t)
::
++  with-a-axis
  |=  [n=@ud a=linear-axis:plot]
  ^-  transform:plot
  (with-layout ~[[%ternary n ~[[%a-axis a]]]])
::
++  set-a-axis
  |=  [n=@ud a=linear-axis:plot]
  ^-  transform:plot
  (set-in-subplot %ternary n %a-axis a)
::
++  with-b-axis
  |=  [n=@ud a=linear-axis:plot]
  ^-  transform:plot
  (with-layout ~[[%ternary n ~[[%b-axis a]]]])
::
++  set-b-axis
  |=  [n=@ud a=linear-axis:plot]
  ^-  transform:plot
  (set-in-subplot %ternary n %b-axis a)
::
++  with-c-axis
  |=  [n=@ud a=linear-axis:plot]
  ^-  transform:plot
  (with-layout ~[[%ternary n ~[[%c-axis a]]]])
::
++  set-c-axis
  |=  [n=@ud a=linear-axis:plot]
  ^-  transform:plot
  (set-in-subplot %ternary n %c-axis a)
::
++  with-smith
  |=  [n=@ud s=smith:plot]
  ^-  transform:plot
  (with-layout ~[[%smith n s]])
::
++  set-smith
  |=  [n=@ud s=smith:plot]
  ^-  transform:plot
  (set-subplot %smith n s)
::
++  with-real-axis
  |=  [n=@ud a=real-axis:plot]
  ^-  transform:plot
  (with-layout ~[[%smith n ~[[%real-axis a]]]])
::
++  set-real-axis
  |=  [n=@ud a=real-axis:plot]
  ^-  transform:plot
  (set-in-subplot %smith n %real-axis a)
::
++  with-imaginary-axis
  |=  [n=@ud a=imaginary-axis:plot]
  ^-  transform:plot
  (with-layout ~[[%smith n ~[[%imaginary-axis a]]]])
::
++  set-imaginary-axis
  |=  [n=@ud a=imaginary-axis:plot]
  ^-  transform:plot
  (set-in-subplot %smith n %imaginary-axis a)
::
++  with-geo
  ::  Chart.withGeo / withGeoStyle
  ::
  |=  [n=@ud g=geo:plot]
  ^-  transform:plot
  (with-layout ~[[%geo n g]])
::
++  set-geo
  |=  [n=@ud g=geo:plot]
  ^-  transform:plot
  (set-subplot %geo n g)
::
++  with-geo-projection
  |=  [n=@ud p=geo-projection:plot]
  ^-  transform:plot
  (with-layout ~[[%geo n ~[[%projection p]]]])
::
++  with-map
  ::  Chart.withMapbox / withMapboxStyle, on plotly.js 4's tile map
  ::
  |=  [n=@ud m=tile-map:plot]
  ^-  transform:plot
  (with-layout ~[[%map n m]])
::
++  set-map
  |=  [n=@ud m=tile-map:plot]
  ^-  transform:plot
  (set-subplot %map n m)
::
++  with-annotations
  ::  Chart.withAnnotations; append puts the new ones first, as
  ::  Plotly.NET does
  ::
  |=  [append=? items=(list annotation:plot)]
  ^-  transform:plot
  (with-items %annotations append items)
::
++  with-annotation
  |=  a=annotation:plot
  ^-  transform:plot
  (with-annotations & ~[a])
::
++  with-shapes
  |=  [append=? items=(list shape:plot)]
  ^-  transform:plot
  (with-items %shapes append items)
::
++  with-shape
  |=  s=shape:plot
  ^-  transform:plot
  (with-shapes & ~[s])
::
++  with-selections
  |=  [append=? items=(list selection:plot)]
  ^-  transform:plot
  (with-items %selections append items)
::
++  with-selection
  |=  s=selection:plot
  ^-  transform:plot
  (with-selections & ~[s])
::
++  with-layout-images
  |=  [append=? items=(list layout-image:plot)]
  ^-  transform:plot
  (with-items %images append items)
::
++  with-layout-image
  |=  i=layout-image:plot
  ^-  transform:plot
  (with-layout-images & ~[i])
::
++  with-sliders
  |=  [append=? items=(list slider:plot)]
  ^-  transform:plot
  (with-items %sliders append items)
::
++  with-slider
  |=  s=slider:plot
  ^-  transform:plot
  (with-sliders & ~[s])
::
++  with-update-menus
  |=  [append=? items=(list update-menu:plot)]
  ^-  transform:plot
  (with-items %update-menus append items)
::
++  with-update-menu
  |=  u=update-menu:plot
  ^-  transform:plot
  (with-update-menus & ~[u])
::
+|  %traces
::
++  with-marker
  ::  Chart.withMarker / withMarkerStyle
  ::
  |=  m=marker:plot
  ^-  transform:plot
  (with-object %marker %marker m &)
::
++  set-marker
  |=  m=marker:plot
  ^-  transform:plot
  (with-object %marker %marker m |)
::
++  with-line
  ::  Chart.withLine / withLineStyle
  ::
  |=  l=line:plot
  ^-  transform:plot
  (with-object %line %line l &)
::
++  set-line
  |=  l=line:plot
  ^-  transform:plot
  (with-object %line %line l |)
::
++  with-x-error
  ::  Chart.withXError / withXErrorStyle
  ::
  |=  e=error:plot
  ^-  transform:plot
  (with-object %x-error %error e &)
::
++  set-x-error
  |=  e=error:plot
  ^-  transform:plot
  (with-object %x-error %error e |)
::
++  with-y-error
  |=  e=error:plot
  ^-  transform:plot
  (with-object %y-error %error e &)
::
++  set-y-error
  |=  e=error:plot
  ^-  transform:plot
  (with-object %y-error %error e |)
::
++  with-z-error
  |=  e=error:plot
  ^-  transform:plot
  (with-object %z-error %error e &)
::
++  set-z-error
  |=  e=error:plot
  ^-  transform:plot
  (with-object %z-error %error e |)
::
++  with-color-bar
  ::  Chart.withColorBar / withColorBarStyle: the trace's own colorbar
  ::
  |=  b=color-bar:plot
  ^-  transform:plot
  (with-object %color-bar %color-bar b &)
::
++  set-color-bar
  |=  b=color-bar:plot
  ^-  transform:plot
  (with-object %color-bar %color-bar b |)
::
++  with-trace-info
  ::  Chart.withTraceInfo: the name is numbered after the first trace
  ::
  |=  info=trace-info:plot
  ^-  transform:plot
  =/  tab  tables:pj
  =/  visible=(map @tas json)  (~(got by enums.tab) %visible)
  |=  c=chart:plot
  =/  i  0
  =/  out=(list trace:plot)
    |-  ^-  (list trace:plot)
    ?~  traces.c  ~
    =/  t  i.traces.c
    =/  keyed=(list [@t json])  ~
    =?  keyed  ?=(^ name.info)
      =/  n  u.name.info
      =?  n  !=(0 i)  (rap 3 ~[n '_' (crip (a-co:co i))])
      [['name' s+n] keyed]
    =?  keyed  ?=(^ visible.info)
      [['visible' (~(got by visible) u.visible.info)] keyed]
    =?  keyed  ?=(^ show-legend.info)
      [['showlegend' b+u.show-legend.info] keyed]
    =?  keyed  ?=(^ legend-rank.info)
      [['legendrank' (real:pj u.legend-rank.info)] keyed]
    =?  keyed  ?=(^ legend-group.info)
      [['legendgroup' s+u.legend-group.info] keyed]
    =.  t  (roll keyed |=([[k=@t j=json] t=_t] ((put-key tab k j) t)))
    =?  t  ?=(^ legend-group-title.info)
      =/  title  u.legend-group-title.info
      ((put-object tab %legend-group-title %title title &) t)
    [t $(i +(i), traces.c t.traces.c)]
  c(traces out)
::
++  with-axis-anchor
  ::  Chart.withAxisAnchor: x and y axis numbers for cartesian traces
  ::
  |=  [x=(unit @ud) y=(unit @ud)]
  ^-  transform:plot
  =/  tab  tables:pj
  %-  map-traces
  |=  t=trace:plot
  =?  t  ?=(^ x)  ((put-key tab 'xaxis' s+(axis-id:pj 'x' u.x)) t)
  =?  t  ?=(^ y)  ((put-key tab 'yaxis' s+(axis-id:pj 'y' u.y)) t)
  t
::
++  with-color-axis-anchor
  |=  n=@ud
  ^-  transform:plot
  =/  tab  tables:pj
  (map-traces (put-key tab 'coloraxis' s+(axis-id:pj 'coloraxis' n)))
::
++  with-legend-anchor
  |=  n=@ud
  ^-  transform:plot
  =/  tab  tables:pj
  (map-traces (put-key tab 'legend' s+(axis-id:pj 'legend' n)))
::
++  with-webgl
  ::  Plotly.NET's UseWebGL: scatter and scatter-polar traces become
  ::  their WebGL kinds, keeping the attributes those accept
  ::
  ^-  transform:plot
  =/  tab  tables:pj
  %-  map-traces
  |=  t=trace:plot
  ?+  -.t  t
    %scatter        (retype tab %scatter-gl t)
    %scatter-polar  (retype tab %scatter-polar-gl t)
  ==
::
+|  %config
::
++  with-config
  ::  Chart.withConfig / withConfigStyle
  ::
  |=  g=config:plot
  ^-  transform:plot
  =/  tab  tables:pj
  |=(c=chart:plot c(config (cfg tab config.c g)))
::
++  set-config
  |=  g=config:plot
  ^-  transform:plot
  |=(c=chart:plot c(config g))
::
+|  %display
::
++  with-display-options
  ::  Chart.withDisplayOptions / withDisplayOptionsStyle
  ::
  |=  d=(list display-option:plot)
  ^-  transform:plot
  |=(c=chart:plot c(display (merge-display display.c d)))
::
++  set-display-options
  |=  d=(list display-option:plot)
  ^-  transform:plot
  |=(c=chart:plot c(display d))
::
++  with-description
  |=  m=marl
  ^-  transform:plot
  (with-display-options ~[[%chart-description m]])
::
++  with-head-tags
  ::  Chart.withHeadTags: replace the additional head tags
  ::
  |=  m=marl
  ^-  transform:plot
  (with-display-options ~[[%additional-head-tags m]])
::
++  with-additional-head-tags
  ::  Chart.withAdditionalHeadTags: add to them
  ::
  |=  m=marl
  ^-  transform:plot
  |=  c=chart:plot
  =/  old=marl
    %-  zing
    %+  turn  display.c
    |=  d=display-option:plot
    ?.(?=(%additional-head-tags -.d) ~ p.d)
  c(display (merge-display display.c ~[[%additional-head-tags (weld old m)]]))
::
+|  %colors
::
++  templates  theme
::
++  from-keyword
  |=  k=color-keyword:sp:plot
  ^-  color:plot
  [%name k]
::
++  from-hex
  ::  Color.fromHex: "#rrggbb", "rrggbb" or "0xrrggbb"
  ::
  |=  t=@t
  ^-  color:plot
  =/  prefix  (punt ;~(pose hax (jest '0x')))
  =/  digits  (rush t ;~(pfix prefix (bass 16 (plus hit))))
  ~|  "plot: not a hex color {<t>}"
  [%hex (need digits)]
::
++  from-rgb
  |=  [r=@ud g=@ud b=@ud]
  ^-  color:plot
  [%rgb r g b]
::
++  from-argb
  ::  Color.fromARGB: alpha 0-255
  ::
  |=  [a=@ud r=@ud g=@ud b=@ud]
  ^-  color:plot
  [%rgba r g b (~(div rd %n) (sun:rd a) .~255)]
::
++  from-string
  |=  t=@t
  ^-  color:plot
  [%css t]
::
++  from-colors
  ::  Color.fromColors: one color per point
  ::
  |=  l=(list color:plot)
  ^-  colors:plot
  [%all l]
::
++  from-color-scale-values
  ::  Color.fromColorScaleValues: numbers mapped through the colorscale
  ::
  |=  l=(list @rd)
  ^-  colors:plot
  [%data %rd l]
::
+|  %helpers
::
++  lay
  ::  merge attributes into a layout
  ::
  |=  [tab=_tables:pj a=layout:plot b=(list *)]
  ^-  layout:plot
  ;;(layout:plot (merge tab %layout a b))
::
++  cfg
  |=  [tab=_tables:pj a=config:plot b=config:plot]
  ^-  config:plot
  ;;(config:plot (merge tab %config a b))
::
++  merge-display
  ::  display options: a later one replaces an earlier of its kind
  ::
  |=  [a=(list display-option:plot) b=(list display-option:plot)]
  ^-  (list display-option:plot)
  ?~  b  a
  =/  tag  -.i.b
  $(a (snoc (skip a |=(d=display-option:plot =(tag -.d))) i.b), b t.b)
::
++  object
  ::  JSON as an untyped object of a mold, by the table
  ::
  |=  [tab=_tables:pj mold=@tas j=json]
  ^-  (list *)
  ;;((list *) (object:~(. de:pj tab) mold j))
::
++  merge
  ::  b's attributes into a's. A nested object merges into the earlier
  ::  attribute of its tag (and subplot number); anything else replaces
  ::  every earlier one. Merged attributes keep their place.
  ::
  |=  [tab=_tables:pj mold=@tas a=(list *) b=(list *)]
  ^-  (list *)
  =/  rows  (~(got by molds.tab) mold)
  |-  ^-  (list *)
  ?~  b  a
  $(a (merge-one tab rows a i.b), b t.b)
::
++  merge-one
  |=  [tab=_tables:pj rows=(map @tas [key=@t =kind:plot]) a=(list *) new=*]
  ^-  (list *)
  ?>  ?=([@ *] new)
  =/  row  (~(get by rows) -.new)
  =/  kind=(unit kind:plot)  (bind row |=([@t k=kind:plot] k))
  =/  same
    |=  old=*
    ^-  ?
    ?.  ?=([@ *] old)  |
    ?.  =(-.old -.new)  |
    ?:  =(%raw -.new)
      &(?=([@ *] +.old) ?=([@ *] +.new) =(-.+.old -.+.new))
    ?.  ?=([~ %subplot *] kind)  &
    &(?=([@ *] +.old) ?=([@ *] +.new) =(-.+.old -.+.new))
  =/  at  (find-same a same)
  ?:  &(?=(^ at) ?=([~ %obj *] kind))
    =/  old  (snag u.at a)
    ?>  ?=([@ *] old)
    =/  merged  (merge tab p.u.kind ;;((list *) +.old) ;;((list *) +.new))
    (snap a u.at `*`[-.new merged])
  ?:  &(?=(^ at) ?=([~ %subplot *] kind))
    =/  old  (snag u.at a)
    ?>  &(?=([@ @ *] old) ?=([@ @ *] new))
    =/  merged  (merge tab q.u.kind ;;((list *) +>.old) ;;((list *) +>.new))
    (snap a u.at `*`[-.new +<.new merged])
  (snoc (skip a same) new)
::
++  find-same
  |=  [a=(list *) same=$-(* ?)]
  ^-  (unit @ud)
  =/  i  0
  |-  ^-  (unit @ud)
  ?~  a  ~
  ?:  (same i.a)  `i
  $(a t.a, i +(i))
::
++  set-subplot
  ::  replace subplot n of a kind whole
  ::
  |=  [tag=@tas n=@ud obj=(list *)]
  ^-  transform:plot
  =/  tab  tables:pj
  |=  c=chart:plot
  =/  kept
    %+  skip  `(list *)`layout.c
    |=(a=* &(?=([@ @ *] a) =(tag -.a) =(n +<.a)))
  c(layout ;;(layout:plot (snoc kept [tag n obj])))
::
++  set-in-subplot
  ::  replace one object (an axis) inside subplot n whole
  ::
  |=  [tag=@tas n=@ud inner=@tas obj=(list *)]
  ^-  transform:plot
  =/  tab  tables:pj
  |=  c=chart:plot
  =/  mold  (subplot-mold tab tag)
  =/  sub=(list *)
    %+  roll  `(list *)`layout.c
    |=  [a=* o=(list *)]
    ?.  &(?=([@ @ *] a) =(tag -.a) =(n +<.a))  o
    (merge tab mold o ;;((list *) +>.a))
  =.  sub  (snoc (skip sub |=(a=* &(?=([@ *] a) =(inner -.a)))) [inner obj])
  ((set-subplot tag n sub) c)
::
++  with-items
  ::  an array attribute of the layout, new items first when appending
  ::
  |=  [tag=@tas append=? items=(list *)]
  ^-  transform:plot
  =/  tab  tables:pj
  |=  c=chart:plot
  =/  old=(list *)
    ?.  append  ~
    %-  zing
    %+  turn  `(list *)`layout.c
    |=(a=* ?.(&(?=([@ *] a) =(tag -.a)) ~ ;;((list *) +.a)))
  c(layout (lay tab layout.c ~[[tag (weld items old)]]))
::
++  with-object
  ::  a trace object (marker, line …) into every trace that has it
  ::
  |=  [tag=@tas mold=@tas obj=(list *) combine=?]
  ^-  transform:plot
  =/  tab  tables:pj
  (map-traces (put-object tab tag mold obj combine))
::
++  put-object
  |=  [tab=_tables:pj tag=@tas mold=@tas obj=(list *) combine=?]
  |=  t=trace:plot
  ^-  trace:plot
  =/  row  (~(get by (~(got by molds.tab) -.t)) tag)
  ?.  ?=([~ * %obj *] row)  t
  ?.  =(mold p.kind.u.row)  t
  =/  attrs=(list *)  +.t
  =?  attrs  !combine
    (skip attrs |=(a=* &(?=([@ *] a) =(tag -.a))))
  ;;(trace:plot [-.t (merge tab -.t attrs ~[[tag obj]])])
::
++  put-key
  ::  a JSON value under a plotly key, in every trace that has the key;
  ::  the trace's own kind for that key reads it
  ::
  |=  [tab=_tables:pj key=@t j=json]
  |=  t=trace:plot
  ^-  trace:plot
  =/  row  (~(get by (~(got by keys.tab) -.t)) key)
  ?~  row  t
  =/  got  (mule |.((value:~(. de:pj tab) kind.u.row j)))
  ?:  ?=(%| -.got)  t
  ;;(trace:plot [-.t (merge tab -.t +.t ~[[tag.u.row p.got]])])
::
++  retype
  ::  a trace as another kind, keeping the attributes that kind accepts
  ::
  |=  [tab=_tables:pj to=@tas t=trace:plot]
  ^-  trace:plot
  =/  from  (~(got by molds.tab) -.t)
  =/  rows  (~(got by molds.tab) to)
  =/  kept
    %+  skim  `(list *)`+.t
    |=  a=*
    ?.  ?=([@ *] a)  |
    ?:  =(%raw -.a)  &
    =(`(~(got by from) -.a) (~(get by rows) -.a))
  ;;(trace:plot [to kept])
--
