::  plot-polar: Plotly.NET's polar, smith, ternary and carpet chart
::  constructors (ChartAPI/ChartPolar, ChartSmith, ChartTernary,
::  ChartCarpet)
::
::    As in lib/plot-2d.hoon: the F# overload's required arguments, then
::    the trace's attribute list for F#'s optional parameters, merged
::    into the constructor's own. The point, line, spline and bubble
::    forms keep Plotly.NET's mode rules: text joins the mode once a
::    text position is set, and line markers come from a mode in opts
::    (F# ShowMarkers). F#'s BubblePolar computes that rule and then
::    ignores it; here it applies, as in every other bubble. F#'s
::    UseWebGL is +with-webgl.
::
::    A carpet trace is named by its `id`; the carpet scatters and
::    contours drawn on it name the same id. Combine them with the
::    carpet: (combine:lib ~[(carpet:lib 'c' opts) (point-carpet …)]).
::
::  Example:
::    (line-polar:lib [%rd ~[.~1 .~2 .~3]] [%rd ~[.~0 .~90 .~180]] ~)
::
/-  plot
/+  *plot-3d
|%
+|  %polar
::
++  scatter-polar
  ::  Chart.ScatterPolar: radii, angles and the drawing mode
  ::
  |=  $:  r=data:plot
          theta=data:plot
          mode=(list mode:sp:plot)
          opts=scatter-polar:plot
      ==
  ^-  chart:plot
  (one (trace-of %scatter-polar ~[[%r r] [%theta theta] [%mode mode]] opts))
::
++  point-polar
  ::  Chart.PointPolar: markers, and text once a text position is set
  ::
  |=  [r=data:plot theta=data:plot opts=scatter-polar:plot]
  ^-  chart:plot
  =/  mode  (show-text ~[%markers] opts)
  (one (trace-of %scatter-polar ~[[%r r] [%theta theta] [%mode mode]] opts))
::
++  line-polar
  ::  Chart.LinePolar: lines; markers by a mode in opts
  ::
  |=  [r=data:plot theta=data:plot opts=scatter-polar:plot]
  ^-  chart:plot
  =/  own=scatter-polar:plot
    ~[[%r r] [%theta theta] [%mode (show-text ~[%lines] opts)]]
  (one (trace-of %scatter-polar own opts))
::
++  spline-polar
  ::  Chart.SplinePolar: lines with the spline shape; the line's
  ::  smoothing is F#'s Smoothing
  ::
  |=  [r=data:plot theta=data:plot opts=scatter-polar:plot]
  ^-  chart:plot
  =/  own=scatter-polar:plot
    :~  [%r r]
        [%theta theta]
        [%mode (show-text ~[%lines] opts)]
        [%line spline-line]
    ==
  (one (trace-of %scatter-polar own opts))
::
++  bubble-polar
  ::  Chart.BubblePolar: markers sized by `sizes`
  ::
  |=  $:  r=data:plot
          theta=data:plot
          sizes=(list @rd)
          opts=scatter-polar:plot
      ==
  ^-  chart:plot
  =/  own=scatter-polar:plot
    :~  [%r r]
        [%theta theta]
        [%mode (show-text ~[%markers] opts)]
        [%marker (sized sizes)]
    ==
  (one (trace-of %scatter-polar own opts))
::
++  bar-polar
  ::  Chart.BarPolar: a bar per angle, `r` long
  ::
  |=  [r=data:plot theta=data:plot opts=bar-polar:plot]
  ^-  chart:plot
  (one (trace-of %bar-polar ~[[%r r] [%theta theta]] opts))
::
+|  %smith
::
++  scatter-smith
  ::  Chart.ScatterSmith: normalized impedances, real and imaginary
  ::  parts, and the drawing mode
  ::
  |=  $:  real=data:plot
          imag=data:plot
          mode=(list mode:sp:plot)
          opts=scatter-smith:plot
      ==
  ^-  chart:plot
  =/  own=scatter-smith:plot  ~[[%real real] [%imag imag] [%mode mode]]
  (one (trace-of %scatter-smith own opts))
::
++  point-smith
  ::  Chart.PointSmith
  ::
  |=  [real=data:plot imag=data:plot opts=scatter-smith:plot]
  ^-  chart:plot
  (scatter-smith real imag (show-text ~[%markers] opts) opts)
::
++  line-smith
  ::  Chart.LineSmith: lines; markers by a mode in opts
  ::
  |=  [real=data:plot imag=data:plot opts=scatter-smith:plot]
  ^-  chart:plot
  (scatter-smith real imag (show-text ~[%lines] opts) opts)
::
++  bubble-smith
  ::  Chart.BubbleSmith: markers sized by `sizes`
  ::
  |=  $:  real=data:plot
          imag=data:plot
          sizes=(list @rd)
          opts=scatter-smith:plot
      ==
  ^-  chart:plot
  =/  own=scatter-smith:plot
    :~  [%real real]
        [%imag imag]
        [%mode (show-text ~[%markers] opts)]
        [%marker (sized sizes)]
    ==
  (one (trace-of %scatter-smith own opts))
::
+|  %ternary
::
++  scatter-ternary
  ::  Chart.ScatterTernary: the three components and the drawing mode;
  ::  their total is [%sum …] in opts
  ::
  |=  $:  a=data:plot
          b=data:plot
          c=data:plot
          mode=(list mode:sp:plot)
          opts=scatter-ternary:plot
      ==
  ^-  chart:plot
  =/  own=scatter-ternary:plot  ~[[%a a] [%b b] [%c c] [%mode mode]]
  (one (trace-of %scatter-ternary own opts))
::
++  point-ternary
  ::  Chart.PointTernary
  ::
  |=  [a=data:plot b=data:plot c=data:plot opts=scatter-ternary:plot]
  ^-  chart:plot
  (scatter-ternary a b c (show-text ~[%markers] opts) opts)
::
++  line-ternary
  ::  Chart.LineTernary: lines; markers by a mode in opts
  ::
  |=  [a=data:plot b=data:plot c=data:plot opts=scatter-ternary:plot]
  ^-  chart:plot
  (scatter-ternary a b c (show-text ~[%lines] opts) opts)
::
++  bubble-ternary
  ::  Chart.BubbleTernary: markers sized by `sizes`
  ::
  |=  $:  a=data:plot
          b=data:plot
          c=data:plot
          sizes=(list @rd)
          opts=scatter-ternary:plot
      ==
  ^-  chart:plot
  =/  own=scatter-ternary:plot
    :~  [%a a]
        [%b b]
        [%c c]
        [%mode (show-text ~[%markers] opts)]
        [%marker (sized sizes)]
    ==
  (one (trace-of %scatter-ternary own opts))
::
+|  %carpet
::
++  carpet
  ::  Chart.Carpet: a carpet named `id`; its a, b, x and y are in opts
  ::
  |=  [id=@t opts=carpet:plot]
  ^-  chart:plot
  (one (trace-of %carpet ~[[%carpet id]] opts))
::
++  scatter-carpet
  ::  Chart.ScatterCarpet: points at carpet coordinates a and b on the
  ::  carpet `id`
  ::
  |=  $:  a=data:plot
          b=data:plot
          mode=(list mode:sp:plot)
          id=@t
          opts=scatter-carpet:plot
      ==
  ^-  chart:plot
  =/  own=scatter-carpet:plot  ~[[%a a] [%b b] [%mode mode] [%carpet id]]
  (one (trace-of %scatter-carpet own opts))
::
++  point-carpet
  ::  Chart.PointCarpet
  ::
  |=  [a=data:plot b=data:plot id=@t opts=scatter-carpet:plot]
  ^-  chart:plot
  (scatter-carpet a b (show-text ~[%markers] opts) id opts)
::
++  line-carpet
  ::  Chart.LineCarpet: lines; markers by a mode in opts
  ::
  |=  [a=data:plot b=data:plot id=@t opts=scatter-carpet:plot]
  ^-  chart:plot
  (scatter-carpet a b (show-text ~[%lines] opts) id opts)
::
++  spline-carpet
  ::  Chart.SplineCarpet: lines with the spline shape; the line's
  ::  smoothing is F#'s Smoothing
  ::
  |=  [a=data:plot b=data:plot id=@t opts=scatter-carpet:plot]
  ^-  chart:plot
  =/  own=scatter-carpet:plot
    :~  [%a a]
        [%b b]
        [%mode (show-text ~[%lines] opts)]
        [%carpet id]
        [%line spline-line]
    ==
  (one (trace-of %scatter-carpet own opts))
::
++  bubble-carpet
  ::  Chart.BubbleCarpet: markers sized by `sizes`
  ::
  |=  $:  a=data:plot
          b=data:plot
          sizes=(list @rd)
          id=@t
          opts=scatter-carpet:plot
      ==
  ^-  chart:plot
  =/  own=scatter-carpet:plot
    :~  [%a a]
        [%b b]
        [%mode (show-text ~[%markers] opts)]
        [%carpet id]
        [%marker (sized sizes)]
    ==
  (one (trace-of %scatter-carpet own opts))
::
++  contour-carpet
  ::  Chart.ContourCarpet: contours of `z` on the carpet `id`; its a and
  ::  b are in opts, else the carpet's. Levels are computed on the
  ::  ship, as for +contour.
  ::
  |=  [z=data:plot id=@t opts=contour-carpet:plot]
  ^-  chart:plot
  (one (trace-of %contour-carpet ~[[%z z] [%carpet id]] opts))
::
+|  %helpers
::
++  spline-line
  ^-  line:plot
  ~[[%shape %spline]]
::
++  sized
  |=  sizes=(list @rd)
  ^-  marker:plot
  ~[[%size %all sizes]]
--
