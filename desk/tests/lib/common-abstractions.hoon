::  common-abstractions: Plotly.NET tests/CoreTests/CommonAbstractions
::  (Colors, ColorKeywords, StyleParams, EncodedTypedArray), ported to %plot
::
::    A color is checked where it lands: as a scatter marker color. %plot
::    writes colors as given (keywords by name, rgb() and rgba() without
::    spaces, hex as #rrggbb), where Plotly.NET writes "rgba(r, g, b, 1.0)".
::
::    Not ported: ARGB.toWebHex and toHex, and ColorKeyword's RGB table and
::    name parsing (%plot has no keyword-to-RGB table; keywords stay names).
::    Typed arrays: %plot writes %rd as f8 and @sd as i4, and passes a
::    [%bdata …] value through, so the dtype cases are the ones it can
::    produce; the per-trace Encoded properties of Plotly.NET are %plot's
::    ordinary data attributes and are covered by the chart tests.
::
/-  plot
/+  test, pj=plot-json, lib=plot
/=  tc  /tests/lib/plot-test-charts
|%
++  color-json
  ::  a marker color as %plot encodes it
  ::
  |=  c=colors:plot
  ^-  json
  =/  chart
    (point:lib (nums:tc '[1]') (nums:tc '[1]') ~[[%marker ~[[%color c]]]])
  (field:tc 'color' (field:tc 'marker' (trace-of:tc 0 chart)))
::
++  test-colors-from-string
  (json-is:tc '"red"' (color-json %one (from-string:lib 'red')))
::
++  test-colors-from-argb
  %+  json-is:tc  '"rgba(255,255,255,1)"'
                  (color-json %one (from-argb:lib 255 255 255 255))
::
++  test-colors-from-rgb
  (json-is:tc '"rgb(255,255,255)"' (color-json %one (from-rgb:lib 255 255 255)))
::
++  test-colors-from-hex
  (json-is:tc '"#ffffff"' (color-json %one (from-hex:lib '#FFFFFF')))
::
++  test-colors-from-keyword
  (json-is:tc '"cyan"' (color-json %one (from-keyword:lib %cyan)))
::
++  test-colors-from-colors
  %+  json-is:tc  '["red","rgba(255,255,255,1)","#ffffff","cyan"]'
  %-  color-json
  %-  from-colors:lib
  :~  (from-string:lib 'red')
      (from-argb:lib 255 255 255 255)
      (from-hex:lib '#FFFFFF')
      (from-keyword:lib %cyan)
  ==
::
++  test-colors-from-color-scale-values
  %+  json-is:tc  '[1,2,3,4,5,6]'
  (color-json (from-color-scale-values:lib (vals:tc (nums:tc '[1,2,3,4,5,6]'))))
::
++  test-color-keywords-by-name
  ::  the corrected keywords encode as their CSS names
  ::
  =/  names=(list [color-keyword:sp:plot @t])
    :~  [%darkolivegreen 'darkolivegreen']
        [%honeydew 'honeydew']
        [%hotpink 'hotpink']
        [%lightsalmon 'lightsalmon']
        [%lightseagreen 'lightseagreen']
        [%lightskyblue 'lightskyblue']
        [%lightslategray 'lightslategray']
        [%lightslategrey 'lightslategrey']
        [%skyblue 'skyblue']
    ==
  %-  zing
  %+  turn  names
  |=  [k=color-keyword:sp:plot css=@t]
  %+  expect-eq:test  !>(`json`s+css)
  !>((color-json %one (from-keyword:lib k)))
::
++  test-style-params-colorscale
  =/  chart
    %+  heatmap:lib  (rows:tc '[[1]]')
    ~[[%color-scale %stops ~[[.~0 [%name %red]] [.~1 [%name %blue]]]]]
  %+  json-is:tc  '[[0.0,"red"],[1.0,"blue"]]'
  (field:tc 'colorscale' (trace-of:tc 0 chart))
::
::  typed arrays: en-chart writes them; en-chart-decimal plain arrays
::
++  bdata-x
  |=  d=data:plot
  ^-  json
  =/  fig  (en-chart:pj (point:lib d d ~))
  ?>  ?=([%o *] fig)
  =/  ts  (~(got by p.fig) 'data')
  ?>  ?=([%a * *] ts)
  (field:tc 'x' i.p.ts)
::
++  test-typed-array-float64
  %+  json-is:tc  '{"bdata":"AAAAAAAA8D8AAAAAAAAAQAAAAAAAAAhA","dtype":"f8"}'
  (bdata-x (nums:tc '[1.0,2.0,3.0]'))
::
++  test-typed-array-int32
  %+  json-is:tc  '{"bdata":"AQAAAAIAAAADAAAABAAAAA==","dtype":"i4"}'
  (bdata-x [%sd ~[--1 --2 --3 --4]])
::
++  test-typed-array-init-no-shape
  (json-is:tc '{"bdata":"AAAA","dtype":"f4"}' (bdata-x [%bdata 'f4' ~ 'AAAA']))
::
++  test-typed-array-init-shape
  %+  json-is:tc  '{"bdata":"AAAA","dtype":"f4","shape":"2,3"}'
  (bdata-x [%bdata 'f4' ~[2 3] 'AAAA'])
::
++  test-typed-array-init-single-dim-shape
  %+  json-is:tc  '{"bdata":"AAAA","dtype":"u1c","shape":"4"}'
  (bdata-x [%bdata 'u1c' ~[4] 'AAAA'])
::
++  test-typed-array-matrix-shape
  =/  fig  (en-chart:pj (heatmap:lib (rows:tc '[[1.0,2.0],[3.0,4.0]]') ~))
  ?>  ?=([%o *] fig)
  =/  ts  (~(got by p.fig) 'data')
  ?>  ?=([%a * *] ts)
  %+  json-is:tc
    '''
    {"bdata":"AAAAAAAA8D8AAAAAAAAAQAAAAAAAAAhAAAAAAAAAEEA=","dtype":"f8",
    "shape":"2,2"}
    '''
  (field:tc 'z' i.p.ts)
::
++  test-typed-array-plain-decimal
  %+  json-is:tc  '[1.0,2.0,3.0]'
  %+  field:tc  'x'
                %+  trace-of:tc  0
                                 %^  point:lib  (nums:tc '[1.0,2.0,3.0]')
                                                (nums:tc '[4.0,5.0,6.0]')
                                                ~
--
