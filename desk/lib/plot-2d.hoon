::  plot-2d: Plotly.NET's 2D chart constructors (ChartAPI/Chart2D)
::
::    Each constructor takes the F# overload's required arguments, then
::    the trace's own attribute list for F#'s optional parameters:
::    Plotly.NET's flattened ones (MarkerColor, LineWidth …) are the
::    nested attributes ([%marker ~[[%color …]]]). The caller's list is
::    merged into the constructor's, as the with- transforms merge: a
::    nested object merges, anything else replaces. So a line keeps its
::    spline shape when the caller sets its color, and a mode given in
::    the list replaces the constructor's.
::
::    F#'s UseDefaults is the workbench theme; UseWebGL is +with-webgl.
::    Histograms, contours, box plots and violins stay as given here;
::    the ship computes their bins, levels and statistics when the
::    figure is completed (lib/plot-stats.hoon). Pareto, Residual and
::    PointDensity build their traces here, as Plotly.NET does.
::
::  Example:
::    (line:lib [%rd ~[.~1 .~2 .~3]] [%rd ~[.~4 .~1 .~5]] ~[[%name 'a']])
::
/-  plot
/+  *plot-core, pj=plot-json
|%
+|  %scatter
::
++  scatter
  ::  Chart.Scatter: x, y and the drawing mode
  ::
  |=  [x=data:plot y=data:plot mode=(list mode:sp:plot) opts=scatter:plot]
  ^-  chart:plot
  (one (trace-of %scatter ~[[%x x] [%y y] [%mode mode]] opts))
::
++  point
  ::  Chart.Point: markers, and text once a text position is set
  ::
  |=  [x=data:plot y=data:plot opts=scatter:plot]
  ^-  chart:plot
  =/  mode  (show-text ~[%markers] opts)
  (one (trace-of %scatter ~[[%x x] [%y y] [%mode mode]] opts))
::
++  line
  ::  Chart.Line: lines; markers by a mode in opts (F# ShowMarkers)
  ::
  |=  [x=data:plot y=data:plot opts=scatter:plot]
  ^-  chart:plot
  (one (trace-of %scatter (lines x y | opts) opts))
::
++  spline
  ::  Chart.Spline: lines with the spline shape; the line's smoothing
  ::  is F#'s Smoothing
  ::
  |=  [x=data:plot y=data:plot opts=scatter:plot]
  ^-  chart:plot
  (one (trace-of %scatter (lines x y & opts) opts))
::
++  bubble
  ::  Chart.Bubble: markers sized by `sizes`
  ::
  |=  [x=data:plot y=data:plot sizes=(list @rd) opts=scatter:plot]
  ^-  chart:plot
  =/  own=scatter:plot
    :~  [%x x]
        [%y y]
        [%mode (show-text ~[%markers] opts)]
        [%marker ~[[%size %all sizes]]]
    ==
  (one (trace-of %scatter own opts))
::
++  range
  ::  Chart.Range: the lower and upper bounds, filled between, then the
  ::  middle trace, in one legend group. `opts` styles the middle trace;
  ::  restyle the bounds with transforms.
  ::
  |=  $:  x=data:plot
          y=data:plot
          upper=data:plot
          lower=data:plot
          mode=(list mode:sp:plot)
          opts=scatter:plot
      ==
  ^-  chart:plot
  =/  texts=?
    %+  lien  `(list *)`opts
    |=(a=* ?=([?(%text-position %text-font) *] a))
  =/  m=(list mode:sp:plot)  ?:(texts (snoc mode %text) mode)
  =/  shade=color:plot  [%rgba 0 0 0 .~0.5]
  =/  bound
    |=  [ys=data:plot name=@t extra=scatter:plot]
    ^-  trace:plot
    :-  %scatter
    %+  weld
      ^-  scatter:plot
      :~  [%x x]
          [%y ys]
          [%mode m]
          [%name name]
          [%show-legend &]
          [%legend-group 'Range']
          [%marker ~[[%color %one shade]]]
      ==
    extra
  =/  middle=scatter:plot
    :~  [%x x]
        [%y y]
        [%mode m]
        [%legend-group 'Range']
        [%legend-group-title ~[[%text 'Range']]]
    ==
  :*  :~  (bound lower 'lower' ~)
          (bound upper 'upper' ~[[%fill %tonexty]])
          (trace-of %scatter middle opts)
      ==
      ~  ~  ~  ~
  ==
::
+|  %area
::
++  area
  ::  Chart.Area: a line filled to y = 0
  ::
  |=  [x=data:plot y=data:plot opts=scatter:plot]
  ^-  chart:plot
  =/  own=scatter:plot  (snoc (lines x y | opts) [%fill %tozeroy])
  (one (trace-of %scatter own opts))
::
++  spline-area
  ::  Chart.SplineArea: a spline filled to y = 0
  ::
  |=  [x=data:plot y=data:plot opts=scatter:plot]
  ^-  chart:plot
  =/  own=scatter:plot  (snoc (lines x y & opts) [%fill %tozeroy])
  (one (trace-of %scatter own opts))
::
++  stacked-area
  ::  Chart.StackedArea: a line in the stack group `stackedarea`
  ::
  |=  [x=data:plot y=data:plot opts=scatter:plot]
  ^-  chart:plot
  =/  stack=scatter:plot  ~[[%fill %tonexty] [%stack-group 'stackedarea']]
  =/  own=scatter:plot  (weld (lines x y | opts) stack)
  (one (trace-of %scatter own opts))
::
+|  %bar
::
++  bar
  ::  Chart.Bar: horizontal bars of `values`; keys are [%y …] in opts
  ::
  |=  [values=data:plot opts=bar:plot]
  ^-  chart:plot
  (one (trace-of %bar ~[[%x values] [%orientation %h]] opts))
::
++  column
  ::  Chart.Column: vertical bars of `values`; keys are [%x …] in opts
  ::
  |=  [values=data:plot opts=bar:plot]
  ^-  chart:plot
  (one (trace-of %bar ~[[%y values] [%orientation %v]] opts))
::
++  stacked-bar
  ::  Chart.StackedBar: +bar with the layout's bar mode stack
  ::
  |=  [values=data:plot opts=bar:plot]
  ^-  chart:plot
  (stacked (bar values opts))
::
++  stacked-column
  ::  Chart.StackedColumn: +column with the layout's bar mode stack
  ::
  |=  [values=data:plot opts=bar:plot]
  ^-  chart:plot
  (stacked (column values opts))
::
+|  %distribution
::
++  histogram
  ::  Chart.Histogram: `data` along the orientation's axis
  ::
  |=  [data=data:plot o=orientation:sp:plot opts=histogram:plot]
  ^-  chart:plot
  =/  own=histogram:plot
    ?-  o
      %v  ~[[%x data] [%orientation o]]
      %h  ~[[%y data] [%orientation o]]
    ==
  (one (trace-of %histogram own opts))
::
++  histogram-2d
  ::  Chart.Histogram2D
  ::
  |=  [x=data:plot y=data:plot opts=histogram-2d:plot]
  ^-  chart:plot
  (one (trace-of %histogram-2d ~[[%x x] [%y y]] opts))
::
++  histogram-2d-contour
  ::  Chart.Histogram2DContour: contour lines hidden (F#'s
  ::  ShowContourLines false gives them width 0)
  ::
  |=  [x=data:plot y=data:plot opts=histogram-2d-contour:plot]
  ^-  chart:plot
  =/  own=histogram-2d-contour:plot
    ~[[%x x] [%y y] [%line ~[[%width %one .~0]]]]
  (one (trace-of %histogram-2d-contour own opts))
::
++  box-plot
  ::  Chart.BoxPlot: the values of one box, along the orientation
  ::
  |=  [data=data:plot o=orientation:sp:plot opts=box-plot:plot]
  ^-  chart:plot
  =/  own=box-plot:plot
    ?-  o
      %v  ~[[%y data] [%orientation o]]
      %h  ~[[%x data] [%orientation o]]
    ==
  (one (trace-of %box-plot own opts))
::
++  violin
  ::  Chart.Violin: the values of one violin, along the orientation
  ::
  |=  [data=data:plot o=orientation:sp:plot opts=violin:plot]
  ^-  chart:plot
  =/  own=violin:plot
    ?-  o
      %v  ~[[%y data] [%orientation o]]
      %h  ~[[%x data] [%orientation o]]
    ==
  (one (trace-of %violin own opts))
::
++  splom
  ::  Chart.Splom: a scatter plot matrix of the dimensions
  ::
  |=  [dimensions=(list dimension:plot) opts=splom:plot]
  ^-  chart:plot
  (one (trace-of %splom ~[[%dimensions dimensions]] opts))
::
+|  %heatmap
::
++  heatmap
  ::  Chart.Heatmap: z as rows; F#'s ReverseYAxis is +with-y-axis with
  ::  [%auto-range %reversed]
  ::
  |=  [z=data:plot opts=heatmap:plot]
  ^-  chart:plot
  (one (trace-of %heatmap ~[[%z z]] opts))
::
++  annotated-heatmap
  ::  Chart.AnnotatedHeatmap: a heatmap with a text annotation on each
  ::  cell, placed by row and column index as in Plotly.NET
  ::
  |=  [z=data:plot texts=(list (list @t)) opts=heatmap:plot]
  ^-  chart:plot
  ?>  ?=(?(%rd2 %val2) -.z)
  ~|  'incompatible dims'
  ?>  =((lent p.z) (lent texts))
  =/  notes=(list annotation:plot)
    %-  zing
    %+  turn  (gulf 0 (dec (max 1 (lent texts))))
    |=  row=@ud
    ^-  (list annotation:plot)
    ?.  (lth row (lent texts))  ~
    =/  cells  (snag row texts)
    %+  turn  (gulf 0 (dec (max 1 (lent cells))))
    |=  col=@ud
    ^-  annotation:plot
    :~  [%x %n (sun:rd col)]
        [%y %n (sun:rd row)]
        [%text (snag col cells)]
        [%show-arrow |]
    ==
  %.  (heatmap z opts)
  (with-annotations | notes)
::
++  image
  ::  Chart.Image from pixels: z as RGBA rows, as Plotly.NET writes it
  ::  (alpha 0 to 255, which plotly clips to 1)
  ::
  |=  [pixels=(list (list argb:plot)) opts=image:plot]
  ^-  chart:plot
  =/  z=json
    :-  %a
    %+  turn  pixels
    |=  row=(list argb:plot)
    ^-  json
    :-  %a
    %+  turn  row
    |=  p=argb:plot
    ^-  json
    a+(turn ~[r.p g.p b.p a.p] numb:enjs:format)
  (one (trace-of %image ~[[%z %json z] [%color-model %rgba]] opts))
::
++  contour
  ::  Chart.Contour: contour lines hidden, as F#'s ShowContourLines
  ::  false gives them width 0; levels are computed on the ship
  ::
  |=  [z=data:plot opts=contour:plot]
  ^-  chart:plot
  (one (trace-of %contour ~[[%z z] [%line ~[[%width %one .~0]]]] opts))
::
+|  %finance
::
++  ohlc
  ::  Chart.OHLC; x is [%x …] in opts
  ::
  |=  $:  open=data:plot
          high=data:plot
          low=data:plot
          close=data:plot
          opts=ohlc:plot
      ==
  ^-  chart:plot
  =/  own=ohlc:plot
    ~[[%open open] [%high high] [%low low] [%close close]]
  (one (trace-of %ohlc own opts))
::
++  candlestick
  ::  Chart.Candlestick
  ::
  |=  $:  open=data:plot
          high=data:plot
          low=data:plot
          close=data:plot
          x=data:plot
          opts=candlestick:plot
      ==
  ^-  chart:plot
  =/  own=candlestick:plot
    ~[[%open open] [%high high] [%low low] [%close close] [%x x]]
  (one (trace-of %candlestick own opts))
::
+|  %funnel
::
++  funnel
  ::  Chart.Funnel
  ::
  |=  [x=data:plot y=data:plot opts=funnel:plot]
  ^-  chart:plot
  (one (trace-of %funnel ~[[%x x] [%y y]] opts))
::
++  stacked-funnel
  ::  Chart.StackedFunnel: +funnel with the layout's funnel mode stack
  ::
  |=  [x=data:plot y=data:plot opts=funnel:plot]
  ^-  chart:plot
  =/  c  (funnel x y opts)
  c(layout (snoc layout.c [%funnel-mode %stack]))
::
++  waterfall
  ::  Chart.Waterfall; measures are [%measure …] in opts
  ::
  |=  [x=data:plot y=data:plot opts=waterfall:plot]
  ^-  chart:plot
  (one (trace-of %waterfall ~[[%x x] [%y y]] opts))
::
+|  %computed
::
++  point-density
  ::  Chart.PointDensity: a filled 2D contour histogram of the points
  ::  (opts style it), under the points at opacity 0.3
  ::
  |=  [x=data:plot y=data:plot opts=histogram-2d-contour:plot]
  ^-  chart:plot
  =/  own=histogram-2d-contour:plot
    :~  [%x x]
        [%y y]
        [%contours ~[[%coloring %fill]]]
        [%line ~[[%width %one .~0]]]
    ==
  =/  points=trace:plot
    [%scatter ~[[%x x] [%y y] [%mode ~[%markers]] [%opacity .~0.3]]]
  [~[(trace-of %histogram-2d-contour own opts) points] ~ ~ ~ ~]
::
++  pareto
  ::  Chart.Pareto: columns by value, largest first, and their running
  ::  percentage on a second axis. opts style the columns; F#'s Label
  ::  and ShowGrid are +with-y-axis titles and grids
  ::
  |=  [pairs=(list [key=@t value=@rd]) opts=bar:plot]
  ^-  chart:plot
  =/  rn  ~(. rd %n)
  =/  sorted
    (sort pairs |=([a=[@t x=@rd] b=[@t y=@rd]] (gth:rn x.a y.b)))
  =/  keys=(list @t)  (turn sorted head)
  =/  values=(list @rd)  (turn sorted tail)
  =/  total=@rd  (roll values |=([v=@rd acc=@rd] (add:rn acc v)))
  =/  running=(list @rd)
    =|  acc=(list @rd)
    =/  sum  .~0
    =/  rest  values
    |-  ^-  (list @rd)
    ?~  rest  (flop acc)
    =/  next  (add:rn sum i.rest)
    $(rest t.rest, sum next, acc [next acc])
  =/  percent=(list @rd)
    (turn running |=(v=@rd (mul:rn (div:rn v total) .~100)))
  =/  bars  (column [%rd values] (weld `bar:plot`~[[%x %t keys]] opts))
  =/  marker=marker:plot
    ~[[%size %one .~8] [%symbol %one %cross] [%angle %one .~45]]
  =/  cumulative=scatter:plot
    :~  [%name 'Cumulative %']
        [%show-legend &]
        [%mode ~[%lines %markers]]
        [%marker marker]
        [%y-axis 2]
    ==
  =/  lines  (line [%t keys] [%rd percent] cumulative)
  %+  pipe  (combine ~[bars lines])
  :~  %+  with-y-axis  1
      :~  [%show-grid |]
          [%range [%n .~0] [%n (mul:rn total .~1.05)]]
      ==
      %+  with-y-axis  2
      :~  [%title ~[[%text '%']]]
          [%side %right]
          [%range [%n .~0] [%n (mul:rn .~100 .~1.05)]]
          [%overlaying [%y 1 |]]
      ==
  ==
::
++  residual
  ::  Chart.Residual: each point joined to its reference value, and the
  ::  reference line; opts style the data trace
  ::
  |=  [x=data:plot y=data:plot reference=data:plot opts=scatter:plot]
  ^-  chart:plot
  ?>  &(?=(%rd -.y) ?=(%rd -.reference))
  =/  ys=(list @rd)  p.y
  =/  refs=(list @rd)  p.reference
  =/  n  (min (lent ys) (lent refs))
  =/  yy=(list @rd)
    %-  zing
    %+  turn  (gulf 0 (dec (max 1 n)))
    |=  i=@ud
    ^-  (list @rd)
    ?.  (lth i n)  ~
    ~[(snag i refs) (snag i ys) (snag i refs)]
  =/  sizes=(list @rd)
    (zing (reap n `(list @rd)`~[.~0 .~10 .~0]))
  =/  texts=?
    %+  lien  `(list *)`opts
    |=(a=* ?=([?(%text-position %text-font) *] a))
  =/  own=scatter:plot
    :~  [%x (thrice x)]
        [%y %rd yy]
        [%mode ?:(texts ~[%lines %markers %text] ~[%lines %markers])]
        [%opacity .~1]
        [%marker ~[[%size %all sizes] [%opacity %one .~1]]]
    ==
  =/  ref=trace:plot
    :-  %scatter
    :~  [%x x]
        [%y reference]
        [%mode ~[%lines]]
        [%name 'Reference Line']
        [%visible %true]
        [%marker ~[[%color %one %rgba 0 0 0 .~1] [%size %one .~10]]]
    ==
  [~[(trace-of %scatter own opts) ref] ~ ~ ~ ~]
::
++  thrice
  ::  each value three times, for Chart.Residual's x
  ::
  |=  d=data:plot
  ^-  data:plot
  =/  three
    |=  a=(list *)
    ^-  (list *)
    (zing (turn a |=(b=* `(list *)`~[b b b])))
  ?+  -.d  ~|('residual: x must be a list of values' !!)
    %rd   [%rd ;;((list @rd) (three p.d))]
    %sd   [%sd ;;((list @sd) (three p.d))]
    %da   [%da ;;((list @da) (three p.d))]
    %t    [%t ;;((list @t) (three p.d))]
    %f    [%f ;;((list ?) (three p.d))]
    %val  [%val ;;((list val:plot) (three p.d))]
  ==
::
+|  %quiver
::
++  quiver
  ::  the 4.3.1 quiver trace (not in Plotly.NET): arrows (u, v) at x, y
  ::
  |=  [x=data:plot y=data:plot u=data:plot v=data:plot opts=quiver:plot]
  ^-  chart:plot
  (one (trace-of %quiver ~[[%x x] [%y y] [%u u] [%v v]] opts))
::
+|  %helpers
::
++  trace-of
  ::  a trace: the constructor's attributes with the caller's merged in
  ::
  |=  [kind=@tas own=(list *) opts=(list *)]
  ^-  trace:plot
  ;;(trace:plot [kind (merge tables:pj kind own opts)])
::
++  one
  |=  t=trace:plot
  ^-  chart:plot
  [~[t] ~ ~ ~ ~]
::
++  lines
  ::  Chart.Line's and Chart.Spline's own attributes
  ::
  |=  [x=data:plot y=data:plot spline=? opts=(list *)]
  ^-  scatter:plot
  =/  mode  (show-text ~[%lines] opts)
  =/  own=scatter:plot  ~[[%x x] [%y y] [%mode mode]]
  ?.  spline  own
  (snoc own [%line ~[[%shape %spline]]])
::
++  show-text
  ::  StyleParam.ModeUtils.showText: text joins the mode once a text
  ::  position is set
  ::
  |=  [mode=(list mode:sp:plot) opts=(list *)]
  ^-  (list mode:sp:plot)
  ?.  (lien opts |=(a=* ?=([%text-position *] a)))  mode
  (snoc mode %text)
::
++  stacked
  |=  c=chart:plot
  ^-  chart:plot
  c(layout (snoc layout.c [%bar-mode %stack]))
--
