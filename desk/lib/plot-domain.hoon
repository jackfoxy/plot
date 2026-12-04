::  plot-domain: Plotly.NET's domain chart constructors
::  (ChartAPI/ChartDomain)
::
::    As in lib/plot-2d.hoon, on which this core is built: the F#
::    overload's required arguments, then the trace's attribute list for
::    F#'s optional parameters, merged into the constructor's own. F#'s
::    empty marker, line, pattern, tiling and pathbar objects are not
::    emitted.
::
::  Example:
::    (pie:lib [%rd ~[.~3 .~1 .~2]] ~[[%labels %t ~['a' 'b' 'c']]])
::
/-  plot
/+  *plot-2d
|%
++  pie
  ::  Chart.Pie: sections by value; labels are [%labels …] in opts
  ::
  |=  [values=data:plot opts=pie:plot]
  ^-  chart:plot
  (one (trace-of %pie ~[[%values values]] opts))
::
++  doughnut
  ::  Chart.Doughnut: a pie with a hole of 0.4 unless opts set one
  ::
  |=  [values=data:plot opts=pie:plot]
  ^-  chart:plot
  (one (trace-of %pie ~[[%values values] [%hole .~0.4]] opts))
::
++  funnel-area
  ::  Chart.FunnelArea
  ::
  |=  [values=data:plot opts=funnel-area:plot]
  ^-  chart:plot
  (one (trace-of %funnel-area ~[[%values values]] opts))
::
++  sunburst
  ::  Chart.Sunburst: each label's parent, '' for a root
  ::
  |=  [labels=data:plot parents=data:plot opts=sunburst:plot]
  ^-  chart:plot
  (one (trace-of %sunburst ~[[%labels labels] [%parents parents]] opts))
::
++  treemap
  ::  Chart.Treemap
  ::
  |=  [labels=data:plot parents=data:plot opts=treemap:plot]
  ^-  chart:plot
  (one (trace-of %treemap ~[[%labels labels] [%parents parents]] opts))
::
++  icicle
  ::  Chart.Icicle
  ::
  |=  [labels=data:plot parents=data:plot opts=icicle:plot]
  ^-  chart:plot
  (one (trace-of %icicle ~[[%labels labels] [%parents parents]] opts))
::
++  parallel-coord
  ::  Chart.ParallelCoord
  ::
  |=  [dimensions=(list dimension:plot) opts=parallel-coord:plot]
  ^-  chart:plot
  (one (trace-of %parallel-coord ~[[%dimensions dimensions]] opts))
::
++  parallel-categories
  ::  Chart.ParallelCategories
  ::
  |=  [dimensions=(list dimension:plot) opts=parallel-categories:plot]
  ^-  chart:plot
  =/  own=parallel-categories:plot  ~[[%dimensions dimensions]]
  (one (trace-of %parallel-categories own opts))
::
++  sankey
  ::  Chart.Sankey: nodes and the links between them
  ::
  |=  $:  nodes=sankey-nodes:plot
          links=sankey-links:plot
          opts=sankey:plot
      ==
  ^-  chart:plot
  (one (trace-of %sankey ~[[%node nodes] [%link links]] opts))
::
++  table
  ::  Chart.Table: a header and cells
  ::
  |=  [header=header:plot cells=table-cells:plot opts=table:plot]
  ^-  chart:plot
  (one (trace-of %table ~[[%header header] [%cells cells]] opts))
::
++  indicator
  ::  Chart.Indicator: a value shown as number, delta or gauge
  ::
  |=  [value=@rd mode=(list indicator-mode:sp:plot) opts=indicator:plot]
  ^-  chart:plot
  (one (trace-of %indicator ~[[%value value] [%mode mode]] opts))
--
