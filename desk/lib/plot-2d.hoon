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
::    Histograms, box plots and violins stay as given here; the ship
::    computes their statistics when the figure is completed
::    (lib/plot-stats.hoon).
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
