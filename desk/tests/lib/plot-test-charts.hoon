::  plot-test-charts: shared fixtures for the %plot tests
::
::    Ports Plotly.NET's tests/Common/FSharpTestBase (TestCharts and
::    TestUtils) to %plot. It has no test- arms; the test files import it
::    with /=  tc  /tests/lib/plot-test-charts.
::
::    A figure is compared as JSON after +norm: numbers in one canonical
::    form, and empty objects and arrays dropped (Plotly.NET writes
::    "marker":{}, "annotations":[] and the like; %plot leaves them
::    out). The expected texts are Plotly.NET's, changed only where
::    %plot encodes on purpose differently: marker
::    symbols by name, dates as YYYY-MM-DD HH:MM:SS, keyword colors by
::    name, and box and violin traces with their orientation.
::
::    Data that Plotly.NET draws from System.Random is taken from its
::    expected output. Where that output is cut short (random histograms),
::    the fixture holds only the published values.
::
/-  plot
/+  test, pj=plot-json, lib=plot, sail=plot-sail
|%
+|  %compare
::
++  norm
  ::  canonical JSON: numbers as @rd text, no empty objects or arrays as
  ::  values
  ::
  |=  j=json
  ^-  json
  ?+  j  j
    [%n *]  n+(crip (r-co:co (rlyd (ne:dejs:format j))))
    [%a *]  a+(turn p.j norm)
  ::
      [%o *]
    :-  %o
    %-  malt
    %+  murn  ~(tap by p.j)
    |=  [k=@t v=json]
    ^-  (unit [@t json])
    =/  w  (norm v)
    ?:  |(=([%o ~] w) =([%a ~] w))  ~
    `[k w]
  ==
::
++  parse
  ::  expected JSON text, normalized
  ::
  |=  t=@t
  ^-  json
  (norm (need (de:json:html t)))
::
++  figure
  ::  a chart as normalized figure JSON, with plain arrays
  ::
  |=  c=chart:plot
  ^-  json
  (norm (en-chart-decimal:pj c))
::
++  part
  ::  one top-level member of a chart's figure; {} when absent
  ::
  |=  [key=@t c=chart:plot]
  ^-  json
  =/  f  (figure c)
  ?>  ?=([%o *] f)
  (~(gut by p.f) key [%o ~])
::
++  data-of  |=(c=chart:plot (part 'data' c))
++  layout-of  |=(c=chart:plot (part 'layout' c))
++  config-of  |=(c=chart:plot (part 'config' c))
::
++  trace-of
  ::  trace i of a chart's figure
  ::
  |=  [i=@ud c=chart:plot]
  ^-  json
  =/  d  (data-of c)
  ?>  ?=([%a *] d)
  (snag i p.d)
::
++  field
  ::  a member of a JSON object; ~ when absent
  ::
  |=  [key=@t j=json]
  ^-  json
  ?>  ?=([%o *] j)
  (~(gut by p.j) key ~)
::
++  data-is
  ::  the figure's data array is the expected JSON array
  ::
  |=  [expected=@t c=chart:plot]
  ^-  tang
  (expect-eq:test !>((parse expected)) !>((data-of c)))
::
++  layout-is
  |=  [expected=@t c=chart:plot]
  ^-  tang
  (expect-eq:test !>((parse expected)) !>((layout-of c)))
::
++  config-is
  |=  [expected=@t c=chart:plot]
  ^-  tang
  (expect-eq:test !>((parse expected)) !>((config-of c)))
::
++  figure-is
  |=  [expected=@t c=chart:plot]
  ^-  tang
  (expect-eq:test !>((parse expected)) !>((figure c)))
::
++  empty-layout
  |=  c=chart:plot
  ^-  tang
  (layout-is '{}' c)
::
++  json-is
  ::  any JSON value is the expected JSON text
  ::
  |=  [expected=@t actual=json]
  ^-  tang
  (expect-eq:test !>((parse expected)) !>((norm actual)))
::
++  starts-with
  ::  array `key` of trace i begins with the expected JSON values
  ::
  |=  [i=@ud key=@t expected=@t c=chart:plot]
  ^-  tang
  =/  want  (parse expected)
  ?>  ?=([%a *] want)
  =/  got  (field key (trace-of i c))
  ?>  ?=([%a *] got)
  (expect-eq:test !>(want) !>(a+(scag (lent p.want) p.got)))
::
++  ends-with
  |=  [i=@ud key=@t expected=@t c=chart:plot]
  ^-  tang
  =/  want  (parse expected)
  ?>  ?=([%a *] want)
  =/  got  (field key (trace-of i c))
  ?>  ?=([%a *] got)
  =/  n  (lent p.got)
  =/  m  (lent p.want)
  (expect-eq:test !>(want) !>(a+(slag (sub n (min n m)) p.got)))
::
++  type-is
  |=  [i=@ud type=@t c=chart:plot]
  ^-  tang
  (expect-eq:test !>(s+type) !>((field 'type' (trace-of i c))))
::
+|  %html
::
++  page-of
  ::  a chart's standalone page; the bundle text stands in for plotly.js
  ::
  |=  c=chart:plot
  ^-  @t
  (page:sail (en-chart:pj c) display.c [%full 'PLOTLY-JS-BUNDLE'] ~)
::
++  html-has
  ::  the page contains every text
  ::
  |=  [texts=(list @t) c=chart:plot]
  ^-  tang
  =/  page=tape  (trip (page-of c))
  %-  zing
  %+  turn  texts
  |=  t=@t
  (expect:test !>(?=(^ (find (trip t) page))))
::
++  html-lacks
  |=  [texts=(list @t) c=chart:plot]
  ^-  tang
  =/  page=tape  (trip (page-of c))
  %-  zing
  %+  turn  texts
  |=  t=@t
  (expect:test !>(?=(~ (find (trip t) page))))
::
+|  %data
::
++  nums
  ::  numbers from JSON array text, kept exact
  ::
  |=  t=@t
  ^-  data:plot
  =/  j  (need (de:json:html t))
  ?>  ?=([%a *] j)
  [%rd (turn p.j ne:dejs:format)]
::
++  rows
  ::  a matrix from JSON text
  ::
  |=  t=@t
  ^-  data:plot
  =/  j  (need (de:json:html t))
  ?>  ?=([%a *] j)
  :-  %rd2
  %+  turn  p.j
  |=  r=json
  ?>  ?=([%a *] r)
  (turn p.r ne:dejs:format)
::
++  raw
  ::  JSON text as a raw value
  ::
  |=  t=@t
  ^-  json
  (need (de:json:html t))
::
++  texts  |=(l=(list @t) ^-(data:plot [%t l]))
::
++  count
  ::  a to b as numbers
  ::
  |=  [a=@ud b=@ud]
  ^-  data:plot
  [%rd (turn (gulf a b) sun:rd)]
::
++  vals
  ::  the numbers of a data value
  ::
  |=  d=data:plot
  ^-  (list @rd)
  ?>  ?=(%rd -.d)
  p.d
::
++  one-trace
  |=  t=trace:plot
  ^-  chart:plot
  [~[t] ~ ~ ~ ~]
::
++  rn
  ::  rounds to nearest, as F#'s floats do; :rd truncates
  ::
  ~(. rd %n)
::
++  linspace
  ::  TestUtils linspace: min + bw * i, bw = (max - min) / (n - 1)
  ::
  |=  [min=@rd max=@rd n=@ud]
  ^-  (list @rd)
  =/  bw  (div:rn (sub:rn max min) (sub:rn (sun:rd n) .~1))
  %+  turn  (gulf 0 (dec n))
  |=(i=@ud (add:rn min (mul:rn bw (sun:rd i))))
::
+|  %patterns
::
::  A Plotly.NET substring check, as a pattern: some object in the
::  figure has the pattern's members. "__bdata__" stands for an encoded
::  typed array; a pattern array is a prefix of the value.
::
++  fits
  |=  [pat=json val=json]
  ^-  ?
  ?:  =(pat s+'__bdata__')
    &(?=([%o *] val) (~(has by p.val) 'bdata'))
  ?:  ?=([%o *] pat)
    ?.  ?=([%o *] val)  |
    %+  levy  ~(tap by p.pat)
    |=  [k=@t v=json]
    =/  got  (~(get by p.val) k)
    ?~  got  |
    (fits v u.got)
  ?:  ?=([%a *] pat)
    ?.  ?=([%a *] val)  |
    =/  ps  p.pat
    =/  vs  p.val
    |-  ^-  ?
    ?~  ps  &
    ?~  vs  |
    ?.  (fits i.ps i.vs)  |
    $(ps t.ps, vs t.vs)
  =(pat val)
::
++  somewhere
  |=  [pat=json j=json]
  ^-  ?
  ?:  (fits pat j)  &
  ?+  j  |
    [%a *]  (lien p.j |=(e=json (somewhere pat e)))
    [%o *]  (lien ~(val by p.j) |=(e=json (somewhere pat e)))
  ==
::
++  has-pattern
  ::  the chart's figure, typed arrays encoded, has the pattern somewhere
  ::
  |=  [pat=@t c=chart:plot]
  ^-  tang
  =/  fig  (norm (en-chart:pj c))
  =/  found  (somewhere (parse pat) fig)
  ?:  found  ~
  ~[leaf+"pattern not found: {(trip pat)}"]
::
+|  %chart-2d
::
::  Chart2DTestCharts
::
++  x10  (count 1 10)
++  y10  (nums '[2.0,1.5,5.0,1.5,3.0,2.5,2.5,1.5,3.5,1.0]')
++  y-area  (nums '[5.0,2.5,5.0,7.5,5.0,2.5,7.5,4.5,5.5,5.0]')
++  labels  (texts ~['a' 'b' 'c' 'd' 'e' 'f' 'g' 'h' 'i' 'j'])
++  bins
  %-  texts
  ~['bin1' 'bin2' 'bin1' 'bin2' 'bin1' 'bin2' 'bin1' 'bin1' 'bin2' 'bin1']
++  y-box  y10
++  y-box-long
  %-  nums
      '''
      [2.0,1.5,5.0,1.5,2.0,2.5,2.1,2.5,1.5,1.0,2.0,1.5,5.0,1.5,3.0,2.5,2.5,1.5,
      3.5,1.0]
      '''
++  products  (texts ~['Product A' 'Product B' 'Product C'])
::
++  point-plain
  ::  Chart.Point([0. .. 10.], [0. .. 10.])
  ::
  ^-  chart:plot
  (point:lib (count 0 10) (count 0 10) ~)
::
++  point-axis-labels-title
  ^-  chart:plot
  %+  pipe:lib  point-plain
  :~  (with-title:lib 'Hello world!')
      (with-x-axis:lib 1 ~[[%title ~[[%text 'xAxis']]] [%show-grid |]])
      (with-y-axis:lib 1 ~[[%title ~[[%text 'yAxis']]] [%show-grid |]])
  ==
::
++  point-text-labels
  ^-  chart:plot
  %^  point:lib  x10  y10
  :~  [%name 'points']
      [%text %all ~['a' 'b' 'c' 'd' 'e' 'f' 'g' 'h' 'i' 'j']]
      [%text-position %one %top-right]
  ==
::
++  line-simple
  ::  Chart.Line([ for x in 1.0 .. 100.0 -> (x, x ** 2.0) ])
  ::
  ^-  chart:plot
  %^  line:lib  (count 1 100)
    [%rd (turn (gulf 1 100) |=(i=@ud (sun:rd (mul i i))))]
  ~
::
++  line-styled
  ^-  chart:plot
  %.  %^  line:lib  x10  y10
      :~  [%name 'line']
          [%mode ~[%lines %markers]]
          [%marker ~[[%symbol %one %square]]]
      ==
  (with-line:lib ~[[%width %one .~2] [%dash %one %dot]])
::
++  spline-simple
  ^-  chart:plot
  (spline:lib x10 y10 ~[[%name 'spline']])
::
++  bubble-simple
  ^-  chart:plot
  %:  bubble:lib
    (nums '[2,4,6]')
    (nums '[4,1,6]')
    (vals (nums '[19,26,55]'))
    ~
  ==
::
++  range-up
  '''
  [2.338369840913624,1.7844184475412679,5.2629626417825754,2.125375844363764,
  3.4634618528482792,3.4283738280312965,2.6463105539541276,2.4505998873853123,
  4.096133255211699,1.1174599459010455]
  '''
::
++  range-lo
  '''
  [1.0244410755226578,1.1291130737537114,4.930085632917511,1.4292117752736488,
  2.5179894182449156,2.3470285278032668,1.5358344954605374,1.4046562835130172,
  2.6874669190437843,0.7493837949584163]
  '''
::
++  range-styled
  ::  RangeColor styles the two bounds: their fill and marker color
  ::
  ^-  chart:plot
  =/  c=chart:plot
    %:  range:lib
      x10
      y10
      (nums range-up)
      (nums range-lo)
      ~[%lines %markers]
      ~[[%marker ~[[%color %one [%css 'grey']]]]]
    ==
  =/  blue=color:plot  [%css 'lightblue']
  =/  bound
    |=  t=trace:plot
    ^-  trace:plot
    ?>  ?=(%scatter -.t)
    :-  %scatter
    %+  weld  p.t
    `scatter:plot`~[[%fill-color blue] [%marker ~[[%color %one blue]]]]
  =/  ts  traces.c
  ?>  ?=([* * * ~] ts)
  c(traces ~[(bound i.ts) (bound i.t.ts) i.t.t.ts])
::
++  area-simple
  ^-  chart:plot
  (area:lib x10 y-area ~)
::
++  spline-area-simple
  ^-  chart:plot
  (spline-area:lib x10 y-area ~)
::
++  stacked-area-two
  ^-  chart:plot
  %-  combine:lib
  :~  (stacked-area:lib x10 y-area ~)
      (stacked-area:lib x10 [%rd (flop (vals y-area))] ~)
  ==
::
++  funnel-simple
  ^-  chart:plot
  =/  connector=funnel-connector:plot
    :~  :-  %line
        :~  [%color %one [%css 'royalblue']]
            [%dash %one %dot]
            [%width %one .~3]
        ==
    ==
  =/  outline=line:plot  ~[[%width %one .~2] [%color %one [%css '3E4E88']]]
  %.  %^  funnel:lib
        (nums '[1200.0,909.4,600.6,300.0,80.0]')
        %-  texts
        :~  'Sales person A'  'Sales person B'  'Sales person C'
            'Sales person D'  'Sales person E'
        ==
      :~  [%marker ~[[%color %one [%css '59D4E8']] [%outline outline]]]
          [%connector connector]
      ==
  (with-margin:lib ~[[%left .~100]])
::
++  bar-simple
  ^-  chart:plot
  (bar:lib (nums '[20,14,23]') ~[[%y products]])
::
++  stacked-bar-two
  ^-  chart:plot
  %-  combine:lib
  :~  (stacked-bar:lib (nums '[20,14,23]') ~[[%y products] [%name 'old']])
      (stacked-bar:lib (nums '[8,21,13]') ~[[%y products] [%name 'new']])
  ==
::
++  column-simple
  ^-  chart:plot
  (column:lib (nums '[20,14,23]') ~[[%x products]])
::
++  stacked-column-two
  ^-  chart:plot
  %-  combine:lib
  :~  (stacked-column:lib (nums '[20,14,23]') ~[[%x products] [%name 'old']])
      (stacked-column:lib (nums '[8,21,13]') ~[[%x products] [%name 'new']])
  ==
::
++  histogram-head
  ::  the published start of the 501 random samples
  ::
  '''
  [0.33836984091362443,0.2844184475412678,0.2629626417825756,
  0.6253758443637638,0.46346185284827923,0.9283738280312968,
  0.1463105539541275,0.9505998873853124,0.5961332552116985]
  '''
::
++  histogram-tail
  '''
  [0.7608672612164483,0.8280196519699039,0.040246858280267035,
  0.0017312127173557937]
  '''
::
++  histogram-simple
  ::  the samples are only the published ones: System.Random(5) is not
  ::  reproduced
  ::
  ^-  chart:plot
  =/  xs  (weld (vals (nums histogram-head)) (vals (nums histogram-tail)))
  %.  (histogram:lib [%rd xs] %v ~)
  (with-size:lib .~500 .~500)
::
++  normal-head
  '''
  [-1.566002360265054,-1.833996340961623,-1.0330391275776571,
  -0.8476993487909306,-0.8471270832604864,-1.021055309868153,
  -0.5368298779218124,-0.9982579324563884,-0.6367576994858231,
  -1.433590036163408,-1.3735531103452598]
  '''
::
++  histogram-2d-normal
  ^-  chart:plot
  (histogram-2d:lib (nums normal-head) (nums normal-head) ~)
::
++  box-simple
  ^-  chart:plot
  (box-plot:lib y-box %v ~[[%x bins] [%jitter .~0.1] [%box-points %all]])
::
++  box-horizontal
  ^-  chart:plot
  (box-plot:lib y-box %h ~[[%y bins] [%jitter .~0.1] [%box-points %all]])
::
++  box-two-horizontal
  ^-  chart:plot
  %-  combine:lib
  :~  %^  box-plot:lib  y-box
                        %h
                        ~[[%name 'bin1'] [%jitter .~0.1] [%box-points %all]]
      %^  box-plot:lib  y-box-long  %h
      ~[[%name 'bin2'] [%jitter .~0.1] [%box-points %all]]
  ==
::
++  violin-simple
  ^-  chart:plot
  (violin:lib y-box %v ~[[%x bins] [%points %all]])
::
++  violin-horizontal
  ^-  chart:plot
  %^  violin:lib  y-box  %h
  :~  [%y bins]
      [%jitter .~0.1]
      [%points %all]
      [%mean-line ~[[%visible &]]]
  ==
::
++  violin-two-horizontal
  ^-  chart:plot
  %-  combine:lib
  :~  (violin:lib y-box %h ~[[%name 'bin1'] [%jitter .~0.1] [%points %all]])
      %^  violin:lib  y-box-long
                      %h
                      ~[[%name 'bin2'] [%jitter .~0.1] [%points %all]]
  ==
::
++  histogram-2d-contour-normal
  ^-  chart:plot
  %-  combine:lib
  :~  %^  histogram-2d-contour:lib  (nums normal-head)  (nums normal-head)
      ~[[%line ~[[%width %one .~0]]]]
      (point:lib (nums normal-head) (nums normal-head) ~[[%opacity .~0.3]])
  ==
::
++  heatmap-matrix
  (rows '[[1.0,1.5,0.7,2.7],[2.0,0.5,1.2,1.4],[0.1,2.6,2.4,3.0]]')
::
++  heatmap-custom
  ^-  chart:plot
  %+  pipe:lib
    %+  heatmap:lib  heatmap-matrix
    :~  [%x (texts ~['Tp0' 'Tp30' 'Tp60' 'Tp160'])]
        [%y (texts ~['p3' 'p2' 'p1'])]
        [%color-scale %stops ~[[.~0 [%css '#3D9970']] [.~1 [%css '#001f3f']]]]
        [%show-scale &]
    ==
  :~  (with-size:lib .~700 .~500)
      (with-margin:lib ~[[%left .~200]])
  ==
::
++  heatmap-custom-colorbar
  ^-  chart:plot
  %.  heatmap-custom
  (with-color-bar:lib ~[[%title ~[[%text 'Im the Colorbar']]]])
::
++  heatmap-annotated
  ^-  chart:plot
  %.  %^  annotated-heatmap:lib
        (rows '[[1,2,3,4,5],[6,7,8,9,10],[11,12,13,14,15]]')
        :~  ~['1,1' '1,2' '1,3']
            ~['2,1' '2,2' '2,3']
            ~['3,1' '3,2' '3,3']
        ==
      ~[[%x (texts ~['C1' 'C2' 'C3'])] [%y (texts ~['R1' 'R2' 'R3'])]]
  (with-y-axis:lib 1 ~[[%auto-range %reversed]])
::
++  image-colors
  %-  raw
  '''
  [[[0,0,255],[255,255,0],[0,0,255]],[[255,0,0],[255,0,255],[255,0,255]],[[0,
  255,0],[0,255,255],[255,0,0]]]
  '''
::
++  image-raw
  ^-  chart:plot
  %.  (one-trace [%image ~[[%z %json image-colors]]])
  (with-title:lib 'Image chart from raw color component arrays')
::
++  image-hsl
  ^-  chart:plot
  %.  (one-trace [%image ~[[%z %json image-colors] [%color-model %hsl]]])
  (with-title:lib 'HSL color model')
::
++  image-argb
  ::  ARGB.fromKeyword: AliceBlue, CornSilk, LavenderBlush; DarkGray, Snow,
  ::  MidnightBlue; LightSteelBlue, DarkKhaki, LightSkyBlue
  ::
  ^-  chart:plot
  %.  %+  image:lib
        :~  ~[[255 240 248 255] [255 255 248 220] [255 255 240 245]]
            ~[[255 169 169 169] [255 255 250 250] [255 25 25 112]]
            ~[[255 176 196 222] [255 189 183 107] [255 135 206 250]]
        ==
      ~
  (with-title:lib 'ARGB image chart')
::
++  image-base64
  ::  the source is shortened: the test logo is not on the desk
  ::
  ^-  chart:plot
  %.  (one-trace [%image ~[[%source 'data:image/jpg;base64,iVBORw0KGgo=']]])
  (with-title:lib 'This is Plotly.NET:')
::
++  contour-peak-sink
  ::  f x y = -(5x / (x^2 + y^2 + 1)) on a 100 by 100 grid
  ::
  ^-  chart:plot
  =/  pi  .~3.141592653589793
  =/  ends  (mul:rn .~2 pi)
  =/  xs  (linspace (sub:rn .~0 ends) ends 100)
  =/  f
    |=  [x=@rd y=@rd]
    ^-  @rd
    =/  d  (add:rn (add:rn (mul:rn x x) (mul:rn y y)) .~1)
    (sub:rn .~0 (div:rn (mul:rn .~5 x) d))
  =/  z=(list (list @rd))
    (turn xs |=(y=@rd (turn xs |=(x=@rd (f x y)))))
  %.  (contour:lib [%rd2 z] ~)
  (with-size:lib .~600 .~600)
::
++  candle-dates
  ^-  (list @da)
  %+  turn  (gulf 40 50)
  |=(m=@ud (add ~2020.1.17..13.00.00 (mul m ~m1)))
::
++  candle-open
  %-  nums
      '''
      [0.68888,0.68883,0.68878,0.68886,0.68879,0.68875,0.68869,0.68883,0.68898,
      0.68889,0.68891]
      '''
++  candle-high
  %-  nums
      '''
      [0.68888,0.68884,0.68889,0.68886,0.68879,0.68877,0.68887,0.68899,0.689,
      0.68893,0.68896]
      '''
++  candle-low
  %-  nums
      '''
      [0.68879,0.68875,0.68878,0.68876,0.68873,0.68867,0.68869,0.68883,0.68885,
      0.68881,0.68886]
      '''
++  candle-close
  %-  nums
      '''
      [0.6888,0.68877,0.68886,0.68879,0.68874,0.68868,0.68883,0.68899,0.68889,
      0.68893,0.68891]
      '''
::
++  ohlc-simple
  ::  Plotly.NET adds an empty rangeslider to x axis 1, which +norm drops
  ::
  ^-  chart:plot
  %:  ohlc:lib
    candle-open  candle-high  candle-low  candle-close
    ~[[%x [%da candle-dates]]]
  ==
::
++  ohlc-no-slider
  ^-  chart:plot
  %.  ohlc-simple
  (with-x-axis-range-slider:lib 1 ~[[%visible |]])
::
++  candlestick-simple
  ^-  chart:plot
  %:  candlestick:lib
    candle-open  candle-high  candle-low  candle-close
    [%da candle-dates]
    ~
  ==
::
++  candlestick-no-slider
  ^-  chart:plot
  %.  candlestick-simple
  (with-x-axis-range-slider:lib 1 ~[[%visible |]])
::
++  splom-simple
  ^-  chart:plot
  %+  splom:lib
    :~  ~[[%label 'A'] [%values (nums '[1.0,4.0,3.4,0.7]')]]
        ~[[%label 'B'] [%values (nums '[3.0,1.5,1.7,2.3]')]]
        ~[[%label 'C'] [%values (nums '[2.0,4.0,3.1,5.0]')]]
        ~[[%label 'D'] [%values (nums '[4.0,2.0,2.0,4.0]')]]
    ==
  ~[[%marker ~[[%color %one [%css 'blue']]]]]
::
++  density-x
  '''
  [0.33836984091362443,0.2844184475412678,0.2629626417825756,0.6253758443637638,
  0.46346185284827923,0.9283738280312968,0.1463105539541275,0.9505998873853124,
  0.5961332552116985,0.11745994590104555,0.975558924477342,0.37088692624628866,
  0.0699143670824889,0.07078822472635109,0.48201058175508427,
  0.15297147219673332,
  0.9641655045394625,0.09534371648698287,0.8125330809562156,0.2506162050415837,
  0.48126059979259067,0.07473527084790882,0.8369272271343168,0.7793545950107996,
  0.18997055114711195,0.7421991949631829,0.2328434778530353,0.7856600809775572,
  0.9278804142623583,0.10790790343094053,0.03301328235911824,0.770361295794305,
  0.30779169793603556,0.11389689665003536,0.388590590743623,0.9796536713743832,
  0.17214082375734152,0.7884985966554371,0.1994013894346549,0.7964705586416976,
  0.3436089406458703,0.10509170037931376,0.9796912223006092,0.8392714871276503,
  0.5432778380547081,0.1979652751227679,0.038267011306372944,0.5355382620056803,
  0.6352935864754456,0.8821615948724382,0.9909701128448221,0.9722291035448336,
  0.2536179266188377,0.5066026125599642,0.19606175189654423,0.2636345700657156,
  0.447491220406951,0.48360804677177593,0.4354052932166519,0.7212626578850964,
  0.6955303501782615,0.3606504729765702,0.022719473122954123,
  0.48822535178075793,
  0.08444666354192731,0.20519762868303695,0.06309522831025312,
  0.9560174704324536,
  0.682197633982728,0.5023569103807011,0.9808306484393918,0.17566690788402545,
  0.8959423270523279,0.016062522314518,0.9070072643957134,0.37616889941327686,
  0.0950440485472996,0.9976557400066665,0.2360767569560915,0.9920052760243441,
  0.70393218365681,0.6973052158473549,0.15036649450211156,0.04571881938992013,
  0.11693779058611849,0.060784178814284585,0.5167433691754674,
  0.8011890853760714,
  0.9178351447534912,0.1249560206779074,0.5321624509674322,0.6885327769855656,
  0.35309330343878514,0.47813873154955855,0.10094020846343608,
  0.9829584676693001,
  0.08237222725635963,0.4914658705198513,0.754824823585723,0.33808020937167116,
  0.1348700468125148]
  '''
::
++  density-y
  '''
  [0.0822495408739194,0.8533406280229523,0.13293667609474466,0.9013309464330463,
  0.8153032049607966,0.07628677649250569,0.2375554043043197,0.5995953481642508,
  0.8198928524832674,0.16859052151841603,0.44983548040028454,
  0.24753128981568445,
  0.44340001719230787,0.017330474228286406,0.9982251343309065,
  0.21028397847445868,
  0.977000653733034,0.37128756119463946,0.023662484727642725,0.6884542595075696,
  0.2619061429341818,0.03818232567896243,0.5572416133048207,0.9701944594132688,
  0.29229787145382624,0.8225736044452403,0.4178035955027694,0.9151223138510819,
  0.9240487967264135,0.29379667215691724,0.6035781780274483,0.24283091642094354,
  0.8979965475844204,0.8571352292118293,0.6216826427828905,0.8439645878244026,
  0.0174298184073669,0.1443878729568738,0.30163458562532186,0.9844974023217788,
  0.2791879648711476,0.20159373721182056,0.09794229227022375,0.9563654991594914,
  0.0823269705671477,0.44100148716988113,0.9096932862464773,0.4608082573212722,
  0.10271507413252959,0.7726744891948414,0.10537157352332564,
  0.12017830932521183,
  0.7311623388580802,0.6496259498641016,0.872963903878333,0.04406721519495697,
  0.29609901471813166,0.16274221668147584,0.6090330749792201,0.9927296005155564,
  0.6584831809897363,0.3224330904532378,0.6755465514378374,0.5260961803263501,
  0.5650123434909677,0.20700456397934097,0.34953474223126413,0.5862647879804787,
  0.3956478314453959,0.15426054650650387,0.19285416006709177,0.8326127807761602,
  0.06965297556931757,0.03916508240586383,0.409266294636422,0.06031240572236125,
  0.9402400334087387,0.6008761141453293,0.8878674888461211,0.8512963842839452,
  0.912880318198763,0.9569953381814972,0.8124072397185523,0.15137430753157208,
  0.1884250986335916,0.4833998687022365,0.5116685775628633,0.24837059772031875,
  0.9841713253334963,0.5776154275879336,0.547865573106271,0.8546876017258911,
  0.5353547979776537,0.30890498510976555,0.3260142213320426,0.9567548744179099,
  0.5260471857739832,0.5718461119438736,0.3913531556685237,0.8753224065878067,
  0.09146674493861699]
  '''
::
++  point-density-simple
  ^-  chart:plot
  (point-density:lib (nums density-x) (nums density-y) ~)
::
++  point-density-styled
  ::  the point markers are styled on the second trace, where
  ::  Plotly.NET's PointMarker* parameters put them
  ::
  ^-  chart:plot
  =/  c=chart:plot
    %^  point-density:lib  (nums density-x)  (nums density-y)
    :~  [%color-scale %named %viridis]
        [%color-bar ~[[%title ~[[%text 'Density']]]]]
        [%contours ~[[%show-labels &]]]
    ==
  =/  ts  traces.c
  ?>  ?=([* [%scatter *] ~] ts)
  =/  marker=marker:plot
    :~  [%color %one [%name %purple]]
        [%symbol %one %x]
        [%size %one .~4]
    ==
  c(traces ~[i.ts [%scatter (snoc p.i.t.ts [%marker marker])]])
::
++  point-full-reference
  ^-  chart:plot
  %.  point-plain
  (with-display-options:lib ~[[%plot-js-reference %inline]])
::
++  point-link-reference
  ^-  chart:plot
  %.  point-plain
  (with-display-options:lib ~[[%plot-js-reference %link]])
::
++  point-no-reference
  ^-  chart:plot
  %.  point-plain
  (with-display-options:lib ~[[%plot-js-reference %none]])
::
+|  %chart-3d
::
::  Chart3DTestCharts
::
++  xyz-19  (nums '[19,26,55]')
::
++  scene-titles
  ::  Chart.withXAxisStyle/withYAxisStyle on scene 1, then withZAxisStyle
  ::
  |=  [x=@t y=@t z=@t]
  ^-  (list transform:plot)
  :~  %+  with-scene:lib  1
      :~  [%x-axis ~[[%title ~[[%text x]]]]]
          [%y-axis ~[[%title ~[[%text y]]]]]
      ==
      (with-z-axis:lib 1 ~[[%title ~[[%text z]]]])
  ==
::
++  scatter-3d-titles
  ^-  chart:plot
  %+  pipe:lib  (scatter-3d:lib xyz-19 xyz-19 xyz-19 ~[%markers] ~)
  %+  snoc  (scene-titles 'my x-axis' 'my y-axis' 'my z-axis')
            (with-size:lib .~800 .~800)
::
++  point-3d-titles
  ^-  chart:plot
  %+  pipe:lib  (point-3d:lib xyz-19 xyz-19 xyz-19 ~)
  %+  snoc  (scene-titles 'my x-axis' 'my y-axis' 'my z-axis')
            (with-size:lib .~800 .~800)
::
++  spiral-x
  '''
  [10.0,8.765,5.376,0.699,-4.079,-7.762,-9.458,-8.797,-6.02,-1.898,2.489,
  6.042,7.925,7.774,5.766,2.536,-1.014,-3.973,-5.664,-5.8,-4.534,-2.366,
  0.02,1.974,3.058,3.146,2.427,1.303,0.232,-0.428,-0.537]
  '''
++  spiral-y
  '''
  [0.0,4.788,8.373,9.863,8.912,5.799,1.348,-3.295,-6.971,-8.802,-8.415,
  -6.015,-2.306,1.713,5.025,6.863,6.893,5.27,2.562,-0.437,-2.939,-4.377,
  -4.536,-3.576,-1.944,-0.209,1.124,1.76,1.684,1.127,0.46]
  '''
++  spiral-z
  '''
  [0.0,0.5,1.0,1.5,2.0,2.5,3.0,3.5,4.0,4.5,5.0,5.5,6.0,6.5,7.0,7.5,8.0,
  8.5,9.0,9.5,10.0,10.5,11.0,11.5,12.0,12.5,13.0,13.5,14.0,14.5,15.0]
  '''
::
++  line-3d-spiral
  ::  the spiral's rounded points, as Plotly.NET writes them
  ::
  ^-  chart:plot
  %+  pipe:lib
    %:  line-3d:lib
      (nums spiral-x)  (nums spiral-y)  (nums spiral-z)
      ~[[%mode ~[%lines %markers]]]
    ==
  (snoc (scene-titles 'x-axis' 'y-axis' 'z-axis') (with-size:lib .~800 .~800))
::
++  bubble-3d-titles
  ^-  chart:plot
  %+  pipe:lib
    %:  bubble-3d:lib
      (nums '[1,6,7]')  (nums '[3,5,9]')  (nums '[2,4,8]')
      (vals (nums '[20,40,30]'))
      ~[[%text %all ~['A' 'B' 'C']] [%text-position %one %top-left]]
    ==
  (scene-titles 'x-axis' 'y-axis' 'z-axis')
::
++  surface-peak-sink
  ^-  chart:plot
  =/  c  contour-peak-sink
  =/  t  (snag 0 traces.c)
  ?>  ?=(%contour -.t)
  =/  z  (snag 0 (skim p.t |=(a=* ?=([%z *] a))))
  ?>  ?=([%z *] z)
  (surface:lib p.z ~)
::
++  surface-contours
  ^-  chart:plot
  %+  surface:lib  (rows '[[1.0,1.0],[1.0,2.0]]')
  :~  [%x (nums '[0.0,2.5]')]
      [%y (nums '[0.0,2.5]')]
      [%opacity .~0.5]
      [%contours ~[[%x ~[[%show &]]] [%y ~[[%show &]]] [%z ~[[%show &]]]]]
  ==
::
++  mesh-x
  '''
  [0.33836984091362443,0.2844184475412678,0.2629626417825756,0.6253758443637638,
  0.46346185284827923,0.9283738280312968,0.1463105539541275,0.9505998873853124,
  0.5961332552116985,0.11745994590104555,0.975558924477342,0.37088692624628866,
  0.0699143670824889,0.07078822472635109,0.48201058175508427,
  0.15297147219673332,
  0.9641655045394625,0.09534371648698287,0.8125330809562156,0.2506162050415837,
  0.48126059979259067,0.07473527084790882,0.8369272271343168,0.7793545950107996,
  0.18997055114711195,0.7421991949631829,0.2328434778530353,0.7856600809775572,
  0.9278804142623583,0.10790790343094053,0.03301328235911824,0.770361295794305,
  0.30779169793603556,0.11389689665003536,0.388590590743623,0.9796536713743832,
  0.17214082375734152,0.7884985966554371,0.1994013894346549,0.7964705586416976,
  0.3436089406458703,0.10509170037931376,0.9796912223006092,0.8392714871276503,
  0.5432778380547081,0.1979652751227679,0.038267011306372944,0.5355382620056803,
  0.6352935864754456,0.8821615948724382]
  '''
++  mesh-y
  '''
  [0.9909701128448221,0.9722291035448336,0.2536179266188377,0.5066026125599642,
  0.19606175189654423,0.2636345700657156,0.447491220406951,0.48360804677177593,
  0.4354052932166519,0.7212626578850964,0.6955303501782615,0.3606504729765702,
  0.022719473122954123,0.48822535178075793,0.08444666354192731,
  0.20519762868303695,
  0.06309522831025312,0.9560174704324536,0.682197633982728,0.5023569103807011,
  0.9808306484393918,0.17566690788402545,0.8959423270523279,0.016062522314518,
  0.9070072643957134,0.37616889941327686,0.0950440485472996,0.9976557400066665,
  0.2360767569560915,0.9920052760243441,0.70393218365681,0.6973052158473549,
  0.15036649450211156,0.04571881938992013,0.11693779058611849,
  0.060784178814284585,
  0.5167433691754674,0.8011890853760714,0.9178351447534912,0.1249560206779074,
  0.5321624509674322,0.6885327769855656,0.35309330343878514,0.47813873154955855,
  0.10094020846343608,0.9829584676693001,0.08237222725635963,0.4914658705198513,
  0.754824823585723,0.33808020937167116]
  '''
++  mesh-z
  '''
  [0.1348700468125148,0.0822495408739194,0.8533406280229523,0.13293667609474466,
  0.9013309464330463,0.8153032049607966,0.07628677649250569,0.2375554043043197,
  0.5995953481642508,0.8198928524832674,0.16859052151841603,0.44983548040028454,
  0.24753128981568445,0.44340001719230787,0.017330474228286406,
  0.9982251343309065,
  0.21028397847445868,0.977000653733034,0.37128756119463946,
  0.023662484727642725,
  0.6884542595075696,0.2619061429341818,0.03818232567896243,0.5572416133048207,
  0.9701944594132688,0.29229787145382624,0.8225736044452403,0.4178035955027694,
  0.9151223138510819,0.9240487967264135,0.29379667215691724,0.6035781780274483,
  0.24283091642094354,0.8979965475844204,0.8571352292118293,0.6216826427828905,
  0.8439645878244026,0.0174298184073669,0.1443878729568738,0.30163458562532186,
  0.9844974023217788,0.2791879648711476,0.20159373721182056,0.09794229227022375,
  0.9563654991594914,0.0823269705671477,0.44100148716988113,0.9096932862464773,
  0.4608082573212722,0.10271507413252959]
  '''
::
++  mesh-3d-random
  ^-  chart:plot
  %:  mesh-3d:lib
    (nums mesh-x)  (nums mesh-y)  (nums mesh-z)
    ~[[%flat-shading &] [%contour ~[[%show &]]]]
  ==
::
++  cone-simple
  ^-  chart:plot
  %:  cone:lib
    (nums '[1,1,1]')  (nums '[1,2,3]')  (nums '[1,1,1]')
    (nums '[1,2,3]')  (nums '[1,1,2]')  (nums '[4,4,1]')
    ~[[%color-scale %named %viridis]]
  ==
::
++  stream-tube-simple
  ^-  chart:plot
  %:  stream-tube:lib
    (nums '[0,0,0]')  (nums '[0,1,2]')  (nums '[0,0,0]')
    (nums '[0,0,0]')  (nums '[1,1,1]')  (nums '[0,0,0]')
    ~[[%color-scale %named %viridis]]
  ==
::
++  grid-x
  '''
  [1.0,1.0,1.0,1.0,1.0,1.0,1.0,1.0,1.0,1.0,1.0,1.0,1.0,1.0,1.0,1.0,1.333,
  1.333,1.333,1.333,1.333,1.333,1.333,1.333,1.333,1.333,1.333,1.333,1.333,
  1.333,1.333,1.333,1.667,1.667,1.667,1.667,1.667,1.667,1.667,1.667,1.667,
  1.667,1.667,1.667,1.667,1.667,1.667,1.667,2.0,2.0,2.0,2.0,2.0,2.0,2.0,
  2.0,2.0,2.0,2.0,2.0,2.0,2.0,2.0,2.0]
  '''
++  grid-y
  '''
  [1.0,1.0,1.0,1.0,1.333,1.333,1.333,1.333,1.667,1.667,1.667,1.667,2.0,
  2.0,2.0,2.0,1.0,1.0,1.0,1.0,1.333,1.333,1.333,1.333,1.667,1.667,1.667,
  1.667,2.0,2.0,2.0,2.0,1.0,1.0,1.0,1.0,1.333,1.333,1.333,1.333,1.667,
  1.667,1.667,1.667,2.0,2.0,2.0,2.0,1.0,1.0,1.0,1.0,1.333,1.333,1.333,
  1.333,1.667,1.667,1.667,1.667,2.0,2.0,2.0,2.0]
  '''
++  grid-z
  '''
  [1.0,1.333,1.667,2.0,1.0,1.333,1.667,2.0,1.0,1.333,1.667,2.0,1.0,1.333,
  1.667,2.0,1.0,1.333,1.667,2.0,1.0,1.333,1.667,2.0,1.0,1.333,1.667,2.0,
  1.0,1.333,1.667,2.0,1.0,1.333,1.667,2.0,1.0,1.333,1.667,2.0,1.0,1.333,
  1.667,2.0,1.0,1.333,1.667,2.0,1.0,1.333,1.667,2.0,1.0,1.333,1.667,2.0,
  1.0,1.333,1.667,2.0,1.0,1.333,1.667,2.0]
  '''
++  grid-value
  '''
  [1.0,1.333,1.667,2.0,1.0,1.333,1.667,2.0,1.0,1.333,1.667,2.0,1.0,1.333,
  1.667,2.0,1.0,1.333,1.667,2.0,1.0,1.333,1.667,2.0,1.0,1.333,1.667,2.0,
  1.0,1.333,1.667,2.0,1.0,1.333,1.667,2.0,1.0,1.333,1.667,2.0,1.0,1.333,
  1.667,2.0,1.0,1.333,1.667,2.0,1.0,1.333,1.667,2.0,1.0,1.333,1.667,2.0,
  1.0,1.333,1.667,2.0,1.0,1.333,1.667,2.0]
  '''
::
++  volume-mgrid
  ^-  chart:plot
  %:  volume:lib
    (nums grid-x)  (nums grid-y)  (nums grid-z)  (nums grid-value)
    ~[[%color-scale %named %viridis]]
  ==
::
++  iso-surface-mgrid
  ^-  chart:plot
  %:  iso-surface:lib
    (nums grid-x)  (nums grid-y)  (nums grid-z)  (nums grid-value)
    ~[[%color-scale %named %viridis]]
  ==
::
+|  %chart-carpet
::
::  ChartCarpetTestCharts
::
++  carpet-a  (nums '[4.0,4.0,4.0,4.5,4.5,4.5,5.0,5.0,5.0,6.0,6.0,6.0]')
++  carpet-b  (nums '[1.0,2.0,3.0,1.0,2.0,3.0,1.0,2.0,3.0,1.0,2.0,3.0]')
++  carpet-y  (nums '[2.0,3.5,4.0,3.0,4.5,5.0,5.5,6.5,7.5,8.0,8.5,10.0]')
::
++  carpet-n
  ::  carpet n of five: a and b reversed on the even ones, y raised by
  ::  ten each time
  ::
  |=  n=@ud
  ^-  chart:plot
  =/  id=@t  (cat 3 'carpet' (crip (a-co:co n)))
  =/  rev  =(0 (mod n 2))
  =/  a  ?:(rev [%rd (flop (vals carpet-a))] carpet-a)
  =/  b  ?:(rev [%rd (flop (vals carpet-b))] carpet-b)
  =/  lift  (sun:rd (mul 10 (dec n)))
  =/  y=data:plot  [%rd (turn (vals carpet-y) |=(v=@rd (add:rn v lift)))]
  (carpet:lib id ~[[%a a] [%b b] [%y y]])
::
++  carpet-a-data  (nums '[4.0,5.0,5.0,6.0]')
++  carpet-b-data  (nums '[1.0,1.0,2.0,3.0]')
::
++  carpet-base  (carpet-n 1)
::
++  carpet-scatter
  ^-  chart:plot
  %-  combine:lib
  :~  (carpet-n 1)
      %:  scatter-carpet:lib
        carpet-a-data  carpet-b-data  ~[%lines %markers]  'carpet1'
        :~  [%name 'Scatter']
            :-  %marker
                :~  :+  %symbol
                        %all
                        ~[%arrow-down %triangle-nw %diamond-x %hexagon2]
                    :+  %color
                        %all
                        :~  [%name %red]
                            [%name %blue]
                            [%name %green]
                            [%name %yellow]
                        ==
                ==
        ==
      ==
  ==
::
++  carpet-point
  ^-  chart:plot
  %-  combine:lib
  :~  (carpet-n 2)
      %:  point-carpet:lib  carpet-a-data
                            carpet-b-data
                            'carpet2'
                            ~[[%name 'Point']]
      ==
  ==
::
++  carpet-line
  ^-  chart:plot
  %-  combine:lib
  :~  (carpet-n 3)
      (line-carpet:lib carpet-a-data carpet-b-data 'carpet3' ~[[%name 'Line']])
  ==
::
++  carpet-spline
  ^-  chart:plot
  %-  combine:lib
  :~  (carpet-n 4)
      %:  spline-carpet:lib  carpet-a-data
                             carpet-b-data
                             'carpet4'
                             ~[[%name 'Spline']]
      ==
  ==
::
++  carpet-bubble
  ^-  chart:plot
  %-  combine:lib
  :~  (carpet-n 5)
      %:  bubble-carpet:lib
        carpet-a-data  carpet-b-data  (vals (nums '[5,10,15,20]'))  'carpet5'
        ~[[%name 'Bubble']]
      ==
  ==
::
++  carpet-contour
  ^-  chart:plot
  =/  axis
    |=  prefix=@t
    ^-  linear-axis:plot
    :~  [%tick-prefix prefix]
        [%smoothing .~0]
        [%minor-grid-count 9]
        [%axis-type %linear]
    ==
  %-  combine:lib
  :~  %+  carpet:lib  'contour'
      :~  [%a (nums '[0.0,1.0,2.0,3.0,0.0,1.0,2.0,3.0,0.0,1.0,2.0,3.0]')]
          [%b (nums '[4.0,4.0,4.0,4.0,5.0,5.0,5.0,5.0,6.0,6.0,6.0,6.0]')]
          [%x (nums '[2.0,3.0,4.0,5.0,2.2,3.1,4.1,5.1,1.5,2.5,3.5,4.5]')]
          [%y (nums '[1.0,1.4,1.6,1.75,2.0,2.5,2.7,2.75,3.0,3.5,3.7,3.75]')]
          [%a-axis (axis 'a = ')]
          [%b-axis (axis 'b = ')]
          [%opacity .~0.75]
      ==
      %^  contour-carpet:lib
        %-  nums
            '''
            [1.0,1.96,2.56,3.0625,4.0,5.0625,1.0,7.5625,9.0,12.25,15.21,14.0625]
            '''
        'contour'
      :~  [%a (nums '[0,1,2,3,0,1,2,3,0,1,2,3]')]
          [%b (nums '[4,4,4,4,5,5,5,5,6,6,6,6]')]
          [%line ~[[%color %one [%name %white]]]]
          [%contours ~[[%show-labels &]]]
      ==
  ==
::
+|  %chart-polar
::
::  ChartPolarTestCharts
::
++  radial  (nums '[1,2,3,4,5,6,7]')
++  theta  (nums '[0,45,90,135,200,320,184]')
::
++  polar-point
  ^-  chart:plot
  (point-polar:lib radial theta ~)
::
++  polar-line-styled
  ^-  chart:plot
  %.  (line-polar:lib radial theta ~)
  (with-line:lib ~[[%color %one [%css 'purple']] [%dash %one %dashdot]])
::
++  polar-spline-styled
  ^-  chart:plot
  %^  spline-polar:lib  radial  theta
  :~  [%text %all ~['one' 'two' 'three' 'four' 'five' 'six' 'seven']]
      [%text-position %one %top-center]
      [%mode ~[%lines %markers %text]]
  ==
::
++  windrose
  ^-  chart:plot
  =/  t  (texts ~['North' 'N-E' 'East' 'S-E' 'South' 'S-W' 'West' 'N-W'])
  =/  bar
    |=  [r=@t name=@t shape=pattern-shape:sp:plot]
    ^-  chart:plot
    %^  bar-polar:lib  (nums r)  t
    ~[[%name name] [%marker ~[[%pattern ~[[%shape %one shape]]]]]]
  %.  %-  combine:lib
      :~  (bar '[77.5,72.5,70.0,45.0,22.5,42.5,40.0,62.5]' '11-14 m/s' %checked)
          (bar '[57.5,50.0,45.0,35.0,20.0,22.5,37.5,55.0]' '8-11 m/s' %x)
          %^  bar  '[40.0,30.0,30.0,35.0,7.5,7.5,32.5,40.0]'
                   '5-8 m/s'
                   %vertical-lines
          %^  bar  '[20.0,7.5,15.0,22.5,2.5,2.5,12.5,22.5]'
                   '< 5 m/s'
                   %horizontal-lines
      ==
  %+  with-angular-axis:lib  1
  :~  [%category-order %array]
      :-  %category-array
      (texts ~['East' 'N-E' 'North' 'N-W' 'West' 'S-W' 'South' 'S-E'])
  ==
::
+|  %chart-smith
::
::  ChartSmithTestCharts
::
++  smith-parts  (nums '[0.5,1.0,2.0,3.0]')
::
++  smith-scatter
  ^-  chart:plot
  %:  scatter-smith:lib  smith-parts  smith-parts  ~[%lines %markers %text]
    :~  [%text %all ~['Pretty' 'Cool' 'Plot' 'Huh?']]
        [%text-position %one %top-center]
    ==
  ==
::
++  smith-point
  ^-  chart:plot
  (point-smith:lib smith-parts smith-parts ~)
::
++  smith-line
  ^-  chart:plot
  %^  line-smith:lib  smith-parts  smith-parts
  ~[[%line ~[[%dash %one %dashdot] [%color %one [%name %purple]]]]]
::
++  smith-bubble
  ^-  chart:plot
  %:  bubble-smith:lib  smith-parts  smith-parts  (vals (nums '[10,20,30,40]'))
    :~  [%text %all ~['one' 'two' 'three' 'four' 'five' 'six' 'seven']]
        [%text-position %one %top-center]
    ==
  ==
::
+|  %chart-ternary
::
::  ChartTernaryTestCharts
::
++  ternary-point-styled
  ^-  chart:plot
  %+  pipe:lib
    (point-ternary:lib (nums '[1]') (nums '[2]') (nums '[3]') ~)
  :~  %+  with-a-axis:lib  1
                           :~  [%title ~[[%text 'A']]]
                               [%color [%name %darkorchid]]
                           ==
      (with-b-axis:lib 1 ~[[%title ~[[%text 'B']]] [%color [%name %darkred]]])
      (with-c-axis:lib 1 ~[[%title ~[[%text 'C']]] [%color [%name %darkcyan]]])
  ==
::
++  ternary-line-styled
  ::  Plotly.NET's LineTernary with A, B and Sum leaves c out
  ::
  ^-  chart:plot
  =/  t=chart:plot
    %:  line-ternary:lib
      (nums '[10,20,30,40,50,60,70,80]')
      (nums '[80,70,60,50,40,30,20,10]')
      [%rd ~]
      :~  [%sum .~100]
          [%mode ~[%lines %markers]]
          [%line ~[[%dash %one %dashdot]]]
      ==
    ==
  =/  tr  (snag 0 traces.t)
  ?>  ?=(%scatter-ternary -.tr)
  =.  traces.t  ~[[%scatter-ternary (skip p.tr |=(a=* ?=([%c *] a)))]]
  %.  t
  %+  with-ternary:lib  1
  :~  [%a-axis ~[[%color [%name %darkorchid]]]]
      [%b-axis ~[[%color [%name %darkred]]]]
      [%c-axis ~[[%color [%name %darkcyan]]]]
  ==
::
+|  %chart-composite
::
::  ChartCompositeTestCharts
::
++  venn-two
  ^-  chart:plot
  (venn:lib ~[~['1' '2' '3' '4'] ~['3' '4' '5' '6']] ~['A' 'B'] ~)
::
++  venn-three
  ^-  chart:plot
  %^  venn:lib
    :~  ~['1' '2' '3' '4' '5' '6' '11']
        ~['1' '2' '3' '7' '8' '9' '10' '12' '13']
        ~['1' '4' '5' '6' '7' '8' '9' '10' '14' '15' '16']
    ==
    ~['A' 'B' 'C']
  ~
::
++  venn-two-styled
  ::  %plot's circles are fixed blue and red, so Colors is not ported
  ::
  ^-  chart:plot
  %^  venn:lib  ~[~['1' '2' '3' '4'] ~['3' '4' '5' '6']]  ~['A' 'B']
  :~  :-  %text-font
      :~  [%family %one 'Courier New']
          [%size %one .~20]
          [%color %one [%name %purple]]
      ==
  ==
::
++  upset-three
  ^-  chart:plot
  %:  upset:lib
    :~  ~['1' '2' '3' '4' '5' '6' '11']
        ~['1' '2' '3' '7' '8' '9' '10' '12' '13']
        ~['1' '4' '5' '6' '7' '8' '9' '10' '14' '15' '16']
    ==
    ~['A' 'B' 'C']
    ~
    ~
    ~[[%min 1]]
  ==
::
++  traces-where
  ::  the traces of a chart's figure whose field `key` is `val`
  ::
  |=  [key=@t val=json c=chart:plot]
  ^-  (list json)
  =/  d  (data-of c)
  ?>  ?=([%a *] d)
  (skim p.d |=(t=json =((norm val) (field key t))))
::
+|  %chart-domain
::
::  ChartDomainTestCharts
::
++  pie-values  (nums '[19,26,55]')
++  pie-labels  (texts ~['Residential' 'Non-Residential' 'Utility'])
++  black  `color:plot`[%name %black]
++  section-colors  (texts ~['aqua' 'salmon' 'tan'])
::
++  pie-simple
  ^-  chart:plot
  (pie:lib pie-values ~[[%labels pie-labels]])
::
++  pie-styled
  ^-  chart:plot
  %+  pie:lib  pie-values
  :~  [%labels pie-labels]
      :-  %marker
      :~  [%colors section-colors]
          [%outline ~[[%color %one black] [%width %one .~2]]]
      ==
      [%text (texts ~['Some' 'More' 'Stuff'])]
      [%text-position %all ~[%inside %outside %inside]]
      [%rotation .~45]
      [%pull %all ~[.~0 .~0.3 .~0]]
  ==
::
++  doughnut-simple
  ^-  chart:plot
  %+  doughnut:lib  pie-values
                    ~[[%labels pie-labels] [%hole .~0.3] [%text pie-labels]]
::
++  funnel-area-simple
  ^-  chart:plot
  %+  funnel-area:lib  (nums '[5,4,3,2,1]')
  :~  [%text (texts ~['The 1st' 'The 2nd' 'The 3rd' 'The 4th' 'The 5th'])]
      [%marker ~[[%outline ~[[%color %one [%css 'purple']] [%width %one .~3]]]]]
  ==
::
++  funnel-area-styled
  ^-  chart:plot
  =/  labels  (texts ~['The 1st' 'The 2nd' 'The 3rd'])
  %+  funnel-area:lib  (nums '[5,4,3]')
  :~  [%labels labels]
      [%text labels]
      :-  %marker
      :~  [%colors section-colors]
          [%outline ~[[%color %one black] [%width %one .~2]]]
      ==
      [%aspect-ratio .~0.75]
      [%base-ratio .~0.1]
  ==
::
++  sunburst-simple
  ^-  chart:plot
  %^  sunburst:lib
    (texts ~['A' 'B' 'C' 'D' 'E'])
    (texts ~['' '' 'B' 'B' ''])
  :~  [%values (nums '[5.0,0.0,3.0,2.0,3.0]')]
      [%text (texts ~['At' 'Bt' 'Ct' 'Dt' 'Et'])]
  ==
::
++  tree-labels  (texts ~['A' 'B' 'C' 'D' 'E' 'AA' 'AB' 'BA' 'AAA' 'AAB'])
++  tree-parents  (texts ~['' '' '' '' '' 'A' 'A' 'B' 'AA' 'AA'])
++  tree-values  (nums '[20,1,2,3,4,15,5,1,10,5]')
++  tree-marker
  ^-  marker:plot
  :~  [%colorscale %named %viridis]
      [%show-scale &]
      [%outline ~[[%color %one black]]]
  ==
::
++  sunburst-styled
  ^-  chart:plot
  %^  sunburst:lib  tree-labels  tree-parents
  :~  [%values tree-values]
      [%branch-values %total]
      [%marker tree-marker]
      [%rotation .~45]
  ==
::
++  treemap-styled
  ^-  chart:plot
  %^  treemap:lib  tree-labels  tree-parents
  :~  [%values tree-values]
      [%branch-values %total]
      [%marker tree-marker]
      [%tiling ~[[%packing %slice-dice]]]
  ==
::
++  parcoord-dims
  ^-  (list dimension:plot)
  :~  ~[[%label 'A'] [%values (nums '[1.0,4.0,3.4,0.7]')]]
      ~[[%label 'B'] [%values (nums '[3.0,1.5,1.7,2.3]')]]
      ~[[%label 'C'] [%values (nums '[2.0,4.0,3.1,5.0]')]]
      ~[[%label 'D'] [%values (nums '[4.0,2.0,2.0,4.0]')]]
  ==
::
++  parcoord-simple
  ^-  chart:plot
  (parallel-coord:lib parcoord-dims ~[[%line ~[[%color %one [%css 'blue']]]]])
::
++  parcoord-styled
  ^-  chart:plot
  =/  dim
    |=  [label=@t values=@t]
    ^-  dimension:plot
    ~[[%label label] [%values (nums values)] [%range [.~0 .~8]]]
  %+  parallel-coord:lib
    :~  (dim '1' '[1,2,3,4]')
        (dim '2' '[4,3,2,1]')
        (dim '3' '[1,2,3,4]')
        (dim '4' '[4,3,2,1]')
    ==
  :~  :-  %line
      :~  [%colorscale %named %viridis]
          [%color (from-color-scale-values:lib (vals (nums '[1,2,3,4]')))]
      ==
  ==
::
++  purple-font
  ^-  font:plot
  :~  [%family %one 'Arial']
      [%size %one .~14]
      [%color %one [%css 'purple']]
  ==
::
++  parcoord-tick-font
  ^-  chart:plot
  %+  parallel-coord:lib
    :~  ~[[%label 'A'] [%values (nums '[1,2]')]]
        ~[[%label 'B'] [%values (nums '[3,4]')]]
    ==
  ~[[%tick-font purple-font]]
::
++  parcats-simple
  ^-  chart:plot
  %+  parallel-categories:lib
    :~  :~  :-  %values
                (texts ~['Cat1' 'Cat1' 'Cat1' 'Cat1' 'Cat2' 'Cat2' 'Cat3'])
            [%label 'A']
        ==
        :~  [%values (nums '[0,1,0,1,0,0,0]')]
            [%label 'B']
            [%tick-text (texts ~['YES' 'NO'])]
        ==
    ==
  :~  :-  %line
      :~  :-  %color
              %-  from-color-scale-values:lib
                  (vals (nums '[0.0,1.0,0.0,1.0,0.0,0.0,0.0]'))
          [%colorscale %named %blackbody]
      ==
  ==
::
++  parcats-styled
  ^-  chart:plot
  %+  parallel-categories:lib
    :~  ~[[%values (texts ~['A' 'A' 'A' 'B' 'B' 'B' 'C' 'D'])] [%label 'Lvl1']]
        :~  [%values (texts ~['AA' 'AA' 'AB' 'AB' 'AB' 'AB' 'AB' 'AB'])]
            [%label 'Lvl2']
        ==
        :~  [%values (texts ~['AAA' 'AAB' 'AAC' 'AAC' 'AAB' 'AAB' 'AAA' 'AAA'])]
            [%label 'Lvl3']
        ==
    ==
  :~  :-  %line
      :~  :-  %color
              (from-color-scale-values:lib (vals (nums '[0,1,2,2,1,1,0,0]')))
          [%colorscale %named %viridis]
      ==
      [%bundle-colors |]
  ==
::
++  parcats-hspline
  ^-  chart:plot
  %+  parallel-categories:lib
    :~  ~[[%label 'A'] [%values (texts ~['a' 'b'])]]
        ~[[%label 'B'] [%values (texts ~['c' 'd'])]]
    ==
  :~  [%line ~[[%shape %hspline]]]
      [%tick-font purple-font]
  ==
::
++  sankey-styled
  ^-  chart:plot
  =/  outline=line:plot  ~[[%color %one black] [%width %one .~1]]
  %^  sankey:lib
    :~  [%label (texts ~['A1' 'A2' 'B1' 'B2' 'C1' 'C2' 'D1'])]
        [%line outline]
    ==
    :~  [%source (nums '[0,0,1,2,3,3,4,5]')]
        [%target (nums '[2,3,3,4,4,5,6,6]')]
        [%value (nums '[8,4,2,7,3,2,5,2]')]
        [%line outline]
        :-  %color
        %-  from-colors:lib
        %+  turn
          :~  '#828BFB'
              '#828BFB'
              '#F27762'
              '#33D6AB'
              '#BC82FB'
              '#BC82FB'
              '#FFB47B'
              '#47DCF5'
          ==
        from-hex:lib
    ==
  ~
::
++  table-header-values
  (texts ~['<b>RowIndex</b>' 'A' 'simple' 'table'])
++  table-cell-values
  [%json (raw '[["0","1"],["I","little"],["am","example"],["a","!"]]')]
::
++  table-simple
  ^-  chart:plot
  (table:lib ~[[%values table-header-values]] ~[[%values table-cell-values]] ~)
::
++  table-styled
  ^-  chart:plot
  %^  table:lib
    :~  [%values table-header-values]
        [%align %one %center]
        [%fill ~[[%color %one [%css '#45546a']]]]
        [%height .~30]
        [%line ~[[%color %one [%css 'black']] [%width %one .~2]]]
    ==
    :~  [%values table-cell-values]
        [%align %all ~[%left %center %right]]
        :-  %fill
        :~  :+  %color  %all
            :~  [%css '#deebf7']
                [%css 'lightgrey']
                [%css '#deebf7']
                [%css 'lightgrey']
            ==
        ==
    ==
  :~  [%column-width %all ~[.~70 .~50 .~100 .~70]]
      [%column-order (nums '[1,2,3,4]')]
  ==
::
++  table-color-fill
  '''
  [["white","white","white","white","white","white","white"],["rgb(255,255,0)",
  "rgb(255,245,10)","rgb(255,204,51)","rgb(255,204,51)","rgb(255,153,102)",
  "rgb(255,148,107)","rgb(255,26,229)"],["rgb(255,250,5)","rgb(255,153,102)",
  "rgb(255,174,81)","rgb(255,215,40)","rgb(255,153,102)","rgb(255,153,102)",
  "rgb(255,102,153)"],["rgb(255,240,15)","rgb(255,51,204)","rgb(255,164,91)",
  "rgb(255,179,76)","rgb(255,148,107)","rgb(255,164,91)","rgb(255,153,102)"],
  ["rgb(255,245,10)","rgb(255,0,255)","rgb(255,143,112)","rgb(255,220,35)",
  "rgb(255,159,96)","rgb(255,148,107)","rgb(255,128,127)"]]
  '''
++  table-color-values
  '''
  [[10004.0,10001.0,10005.0,10006.0,10007.0,10002.0,10003.0],[0.0,0.2,
  1.0,1.0,2.0,2.1,4.5],[0.1,2.0,1.6,0.8,2.0,2.0,3.0],[0.3,4.0,1.8,1.5,
  2.1,1.8,2.0],[0.2,5.0,2.2,0.7,1.9,2.1,2.5]]
  '''
::
++  table-cell-colors
  ::  the cell colors are a column of colors per column, which raw JSON
  ::  carries: %plot's colors are one list deep
  ::
  ^-  chart:plot
  %^  table:lib
    ~[[%values (texts ~['Identifier' 'T0' 'T1' 'T2' 'T3'])]]
    :~  [%values [%json (raw table-color-values)]]
        [%fill ~[[%raw 'color' (raw table-color-fill)]]]
    ==
  ~
::
++  sequence-head
  '''
  ["","","","","","","","","","","|","","","","","","","","","","|","",
  "","","","","","","","","|","","","","","","","","","","|","","","",
  "","","","","","","|","","","","","","","","","","|"]
  '''
++  sequence-values
  '''
  [["0","60","120","180"],["A","A","G","A"],["T","C","T","C"],["G","G",
  "C","G"],["A","T","G","T"],["G","C","A","C"],["A","G","T","G"],["C",
  "A","A","A"],["G","T","G","T"],["T","A","A","A"],["C","G","C","G"],[
  "G","A","G","A"],["A","C","T","C"],["G","G","C","C"],["A","T","G","G"],
  ["C","C","A","T"],["T","G","T","A"],["G","A","A","G"],["A","T","G","A"],
  ["T","A","A","C"],["A","G","G","G"],["G","A","A","T"],["A","G","T","C"],
  ["C","T","A","G"],["G","A","G","A"],["T","T","A","T"],["C","A","C","A"],
  ["G","G","G","G"],["A","A","T","A"],["T","C","C","C"],["A","C","G","G"],
  ["G","G","A","T"],["A","T","T","C"],["C","G","A","G"],["G","A","G","A"],
  ["T","T","A","T"],["C","A","C","A"],["G","G","C","G"],["A","A","G","A"],
  ["T","C","T","C"],["A","G","A","C"],["G","T","T","G"],["A","C","A","T"],
  ["C","G","G"],["C","A","A"],["G","G","A"],["A","A","G"],["T","A","A"],
  ["A","G","C"],["G","A","G"],["A","C","T"],["C","G","C"],["T","T","G"],
  ["C","C","A"],["G","G","T"],["T","A","A"],["G","T","G"],["A","A","A"],
  ["T","G","T"],["A","A","A"],["G","C","G"]]
  '''
++  sequence-fill
  '''
  [["white","white","white","white","white"],["#5050FF","#5050FF","#00C000",
  "#5050FF","white"],["#E6E600","#E00000","#E6E600","#E00000","white"],
  ["#00C000","#00C000","#E00000","#00C000","white"],["#5050FF","#E6E600",
  "#00C000","#E6E600","white"],["#00C000","#E00000","#5050FF","#E00000",
  "white"],["#5050FF","#00C000","#E6E600","#00C000","white"],["#E00000",
  "#5050FF","#5050FF","#5050FF","white"],["#00C000","#E6E600","#00C000",
  "#E6E600","white"],["#E6E600","#5050FF","#5050FF","#5050FF","white"],
  ["#E00000","#00C000","#E00000","#00C000","white"],["#00C000","#5050FF",
  "#00C000","#5050FF","white"],["#5050FF","#E00000","#E6E600","#E00000",
  "white"],["#00C000","#00C000","#E00000","#E00000","white"],["#5050FF",
  "#E6E600","#00C000","#00C000","white"],["#E00000","#E00000","#5050FF",
  "#E6E600","white"],["#E6E600","#00C000","#E6E600","#5050FF","white"],
  ["#00C000","#5050FF","#5050FF","#00C000","white"],["#5050FF","#E6E600",
  "#00C000","#5050FF","white"],["#E6E600","#5050FF","#5050FF","#E00000",
  "white"],["#5050FF","#00C000","#00C000","#00C000","white"],["#00C000",
  "#5050FF","#5050FF","#E6E600","white"],["#5050FF","#00C000","#E6E600",
  "#E00000","white"],["#E00000","#E6E600","#5050FF","#00C000","white"],
  ["#00C000","#5050FF","#00C000","#5050FF","white"],["#E6E600","#E6E600",
  "#5050FF","#E6E600","white"],["#E00000","#5050FF","#E00000","#5050FF",
  "white"],["#00C000","#00C000","#00C000","#00C000","white"],["#5050FF",
  "#5050FF","#E6E600","#5050FF","white"],["#E6E600","#E00000","#E00000",
  "#E00000","white"],["#5050FF","#E00000","#00C000","#00C000","white"],
  ["#00C000","#00C000","#5050FF","#E6E600","white"],["#5050FF","#E6E600",
  "#E6E600","#E00000","white"],["#E00000","#00C000","#5050FF","#00C000",
  "white"],["#00C000","#5050FF","#00C000","#5050FF","white"],["#E6E600",
  "#E6E600","#5050FF","#E6E600","white"],["#E00000","#5050FF","#E00000",
  "#5050FF","white"],["#00C000","#00C000","#E00000","#00C000","white"],
  ["#5050FF","#5050FF","#00C000","#5050FF","white"],["#E6E600","#E00000",
  "#E6E600","#E00000","white"],["#5050FF","#00C000","#5050FF","#E00000",
  "white"],["#00C000","#E6E600","#E6E600","#00C000","white"],["#5050FF",
  "#E00000","#5050FF","#E6E600","white"],["#E00000","#00C000","#00C000",
  "white"],["#E00000","#5050FF","#5050FF","white"],["#00C000","#00C000",
  "#5050FF","white"],["#5050FF","#5050FF","#00C000","white"],["#E6E600",
  "#5050FF","#5050FF","white"],["#5050FF","#00C000","#E00000","white"],
  ["#00C000","#5050FF","#00C000","white"],["#5050FF","#E00000","#E6E600",
  "white"],["#E00000","#00C000","#E00000","white"],["#E6E600","#E6E600",
  "#00C000","white"],["#E00000","#E00000","#5050FF","white"],["#00C000",
  "#00C000","#E6E600","white"],["#E6E600","#5050FF","#5050FF","white"],
  ["#00C000","#E6E600","#00C000","white"],["#5050FF","#5050FF","#5050FF",
  "white"],["#E6E600","#00C000","#E6E600","white"],["#5050FF","#5050FF",
  "#5050FF","white"],["#00C000","#E00000","#00C000","white"]]
  '''
::
++  table-sequence
  ^-  chart:plot
  =/  line=line:plot  ~[[%width %one .~0] [%color %one [%css 'white']]]
  %+  pipe:lib
    %^  table:lib
      ~[[%values [%json (raw sequence-head)]] [%line line]]
      :~  [%values [%json (raw sequence-values)]]
          [%line line]
          [%height .~20]
          [%align %all ~[%right %center]]
          [%fill ~[[%raw 'color' (raw sequence-fill)]]]
      ==
    ~[[%column-width %all ~[.~50 .~10]]]
  :~  (with-layout:lib ~[[%width .~650]])
      (with-title:lib 'Sequence A')
  ==
::
++  indicator-angular
  ^-  chart:plot
  %^  indicator:lib  .~200  ~[%number %delta %gauge]
  :~  [%delta ~[[%reference .~160]]]
      [%gauge ~[[%axis ~[[%range [[%n .~0] [%n .~250]]]]]]]
      [%domain ~[[%row 0] [%column 0]]]
  ==
::
++  indicator-bullet
  ^-  chart:plot
  %^  indicator:lib  .~120  ~[%number %delta %gauge]
  :~  [%delta ~[[%reference .~90]]]
      :-  %gauge
      :~  [%axis ~[[%range [[%n .~-200] [%n .~200]]] [%visible |]]]
          [%shape %bullet]
      ==
      [%domain ~[[%row 0] [%column 1]]]
  ==
::
++  indicator-delta-reference
  ^-  chart:plot
  %^  indicator:lib  .~300  ~[%number %delta]
  :~  [%delta ~[[%reference .~90]]]
      [%domain ~[[%row 1] [%column 0]]]
  ==
::
++  indicator-delta
  ^-  chart:plot
  %^  indicator:lib  .~40  ~[%delta]
  :~  [%delta ~[[%reference .~90]]]
      [%domain ~[[%row 1] [%column 1]]]
  ==
::
++  icicle-simple
  ^-  chart:plot
  %^  icicle:lib
    (texts ~['Eve' 'Cain' 'Seth' 'Enos' 'Noam' 'Abel' 'Awan' 'Enoch' 'Azura'])
    (texts ~['' 'Eve' 'Eve' 'Seth' 'Seth' 'Eve' 'Eve' 'Awan' 'Eve'])
  :~  [%marker ~[[%show-scale &] [%colorscale %named %viridis]]]
      [%tiling ~[[%orientation %v] [%flip ~[%y]]]]
      [%path-bar ~[[%edge-shape %back-slash]]]
  ==
::
++  icicle-styled
  ^-  chart:plot
  %^  icicle:lib  tree-labels  tree-parents
  :~  [%values tree-values]
      [%branch-values %total]
      [%marker tree-marker]
      [%tiling ~[[%flip ~[%x %y]]]]
  ==
::
+|  %feature-additions
::
::  FeatureAdditions test charts
::
++  contour-z  (rows '[[5,2,3],[10,2,1],[0,5,1]]')
++  contours-more  ~[[%show-labels &] [%start .~0] [%end .~15]]
++  short-xy  (nums '[1,1,2,2,2,2,2,3,4,5]')
++  long-xy  (nums '[1,1,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,3,4,5]')
::
++  contour-more
  ^-  chart:plot
  %.  (contour:lib contour-z ~[[%contours contours-more]])
  (with-color-axis-anchor:lib 1)
::
++  histogram-2d-contour-more
  ^-  chart:plot
  %.  (histogram-2d-contour:lib short-xy short-xy ~[[%contours contours-more]])
  (with-color-axis-anchor:lib 1)
::
++  point-density-more
  ^-  chart:plot
  %.  (point-density:lib long-xy long-xy ~[[%contours contours-more]])
  (with-color-axis-anchor:lib 1)
::
++  contours-grid
  ^-  chart:plot
  %-  (grid:lib 2 2 no-grid-options)
  ~[contour-more histogram-2d-contour-more point-density-more]
::
++  point-3d-one
  ^-  chart:plot
  (point-3d:lib (nums '[1]') (nums '[3]') (nums '[2]') ~)
::
++  titled  |=(t=(list @t) `grid-options:plot`[t ~ .~0 ~])
::
++  scenes-grid
  ^-  chart:plot
  %-  (grid:lib 2 2 (titled ~['1' '2' '3' '4']))
  (reap 4 point-3d-one)
::
++  scenes-grid-other-scenes
  ^-  chart:plot
  %-  (grid:lib 2 2 (titled ~['1' '2' '3' '4']))
  %+  turn  ~[2 420 69 1.337]
  |=(n=@ud ((with-scene:lib n ~) point-3d-one))
::
++  hover-infos
  ::  each trace's hoverinfo, as Plotly.NET names it
  ::
  ^-  (list [@t (list hover-info:sp:plot)])
  :~
      ['x' ~[%x]]
      ['x+y' ~[%x %y]]
      ['x+y+z' ~[%x %y %z]]
      ['x+y+z+text' ~[%x %y %z %text]]
      ['x+y+z+text+name' ~[%x %y %z %text %name]]
      ['y' ~[%y]]
      ['y+z' ~[%y %z]]
      ['y+z+text' ~[%y %z %text]]
      ['y+z+text+name' ~[%y %z %text %name]]
      ['z' ~[%z]]
      ['z+text' ~[%z %text]]
      ['z+text+name' ~[%z %text %name]]
      ['text' ~[%text]]
      ['text+name' ~[%text %name]]
      ['name' ~[%name]]
      ['all' ~[%all]]
      ['none' ~[%none]]
      ['skip' ~[%skip]]
  ==
::
++  hover-info-charts
  ^-  chart:plot
  =/  charts=(list chart:plot)
    %+  turn  hover-infos
    |=  [name=@t flags=(list hover-info:sp:plot)]
    =/  n  (sun:rd +((find-index name)))
    %:  point-3d:lib
      [%rd ~[n]]
      [%rd ~[(add:rn n .~1)]]
      [%rd ~[(add:rn n .~2)]]
      :~  [%name (cat 3 'NAME: trace with ' name)]
          [%text %one (cat 3 'TEXT: trace with ' name)]
          [%hover-info flags]
      ==
    ==
  %.  (combine:lib charts)
  (with-size:lib .~1000 .~1000)
::
++  find-index
  ::  where a hoverinfo name is in hover-infos
  ::
  |=  name=@t
  ^-  @ud
  (need (find ~[name] (turn hover-infos head)))
::
++  point-one-two
  ^-  chart:plot
  (point:lib (nums '[1]') (nums '[2]') ~)
::
++  cartesian-titles-grid
  ^-  chart:plot
  %-  (grid:lib 2 2 (titled ~['1,1' '1,2' '2,1' '2,2']))
  (reap 4 point-one-two)
::
++  cartesian-titles-stack
  ^-  chart:plot
  %-  (single-stack:lib (titled ~['1' '2' '3' '4']))
  (reap 4 point-one-two)
::
++  subplot-types-stack
  ^-  chart:plot
  %-  (single-stack:lib (titled ~['2D Cartesian' '3D Cartesian' 'Polar' 'Geo']))
  (scag 4 all-subplot-cells)
::
++  subplot-types-grid
  ^-  chart:plot
  =/  opts=grid-options:plot
    :^    :~  'Point'  'Point3D'  'PointPolar'  'PointGeo'  'PointMapbox'
              'PointTernary'  'ContourCarpet'  'Pie'  'BubbleSmith'
              'Combined BoxPlot'
          ==
        ~[[%size %one .~20]]
      .~0.045
    ~[[%y-gap .~0.5]]
  %.  ((grid:lib 4 3 opts) all-subplot-cells)
  (with-size:lib .~1000 .~1000)
::
++  relayout-menu
  ::  ten buttons, button i setting the range [0 i] of each axis
  ::
  |=  axes=(list @t)
  ^-  chart:plot
  =/  buttons=(list update-menu-button:plot)
    %+  turn  (gulf 0 9)
    |=  i=@ud
    =/  d=@t  (crip (a-co:co i))
    =/  range=json  a+~[(numb:enjs:format 0) (numb:enjs:format i)]
    :~  [%label (cat 3 '0 - ' d)]
        [%name d]
        [%visible &]
        [%method %relayout]
        :-  %args
        a+~[(pairs:enjs:format (turn axes |=(a=@t [(cat 3 a '.range') range])))]
    ==
  %.  (point:lib (count 0 10) (count 0 10) ~)
  (with-update-menu:lib ~[[%buttons buttons]])
::
+|  %chart-layout
::
::  HTMLCodegen/ChartLayout's charts
::
++  axis-styling
  ^-  chart:plot
  %+  pipe:lib  (point:lib x10 y10 ~)
  :~  %+  with-x-axis:lib  1
      :~  [%title ~[[%text 'X axis title quack quack']]]
          [%range [[%n .~-1] [%n .~10]]]
      ==
      %+  with-y-axis:lib  1
      :~  [%title ~[[%text 'Y axis title boo foo']]]
          [%range [[%n .~-1] [%n .~10]]]
      ==
  ==
::
++  multiple-axes
  ^-  chart:plot
  =/  y2=data:plot
    [%rd (flop (turn (vals y10) |=(v=@rd (mul:rn v .~2))))]
  %+  pipe:lib
    %-  combine:lib
    :~  %.  (line:lib x10 y10 ~[[%name 'anchor 1']])
        (with-axis-anchor:lib ~ `1)
        %.  (line:lib x10 y2 ~[[%name 'anchor 2']])
        (with-axis-anchor:lib ~ `2)
    ==
  :~  (with-y-axis:lib 1 ~[[%title ~[[%text 'axis 1']]] [%side %left]])
      %+  with-y-axis:lib  2
      :~  [%title ~[[%text 'axis2']]]
          [%side %right]
          [%overlaying [%y 1 |]]
      ==
  ==
::
++  error-bars
  ^-  chart:plot
  =/  x-error  (nums '[0.2,0.3,0.2,0.1,0.2,0.4,0.2,0.08,0.2,0.1]')
  =/  y-error  (nums '[0.3,0.2,0.1,0.4,0.2,0.4,0.1,0.18,0.02,0.2]')
  %+  pipe:lib  (point:lib x10 y10 ~[[%name 'points with errors']])
  :~  (with-x-error:lib ~[[%array x-error] [%symmetric &]])
      (with-y-error:lib ~[[%array y-error] [%arrayminus x-error]])
  ==
::
++  combined-lines
  ^-  chart:plot
  %-  combine:lib
  :~  (line:lib x10 y10 ~[[%name 'first']])
      (line:lib y10 x10 ~[[%name 'second']])
  ==
::
++  axis-titles
  |=  [x=@t y=@t]
  ^-  (list transform:plot)
  :~  (with-x-axis:lib 1 ~[[%title ~[[%text x]]]])
      (with-y-axis:lib 1 ~[[%title ~[[%text y]]]])
  ==
::
++  no-grid-options  `grid-options:plot`[~ ~ .~0 ~]
::
++  subplot-grid
  ^-  chart:plot
  %-  (grid:lib 2 2 no-grid-options)
  :~  (pipe:lib (point:lib x10 y10 ~[[%name '1,1']]) (axis-titles 'x1' 'y1'))
      (pipe:lib (line:lib x10 y10 ~[[%name '1,2']]) (axis-titles 'x2' 'y2'))
      (pipe:lib (spline:lib x10 y10 ~[[%name '2,1']]) (axis-titles 'x3' 'y3'))
      (pipe:lib (point:lib x10 y10 ~[[%name '2,2']]) (axis-titles 'x4' 'y4'))
  ==
::
++  single-stack-coupled
  ^-  chart:plot
  =/  stacked=chart:plot
    %-  (single-stack:lib [~ ~ .~0 ~[[%pattern %coupled]]])
    :~  %.  (point:lib x10 y10 ~)
        (with-y-axis:lib 1 ~[[%title ~[[%text 'This title must']]]])
        %.  (line:lib x10 y10 ~)
        %+  with-y-axis:lib  1
                             :~  [%title ~[[%text 'be set on the']]]
                                 [%zero-line |]
                             ==
        %.  (spline:lib x10 y10 ~)
        %+  with-y-axis:lib  1
                             :~  [%title ~[[%text 'respective subplots']]]
                                 [%zero-line |]
                             ==
    ==
  %+  pipe:lib  stacked
  :~  (with-layout-grid:lib ~[[%x-side %bottom] [%y-gap .~0.1]])
      (with-title:lib 'Hi i am the new SingleStackChart')
      (with-x-axis:lib 1 ~[[%title ~[[%text 'im the shared xAxis']]]])
  ==
::
++  box-pair
  ::  two box plots of one sample each, at the single x values "y" and
  ::  "y'"
  ::
  |=  [a=@t b=@t]
  ^-  chart:plot
  =/  box
    |=  [x=@t name=@t]
    ^-  chart:plot
    %^  box-plot:lib  y-box-long  %v
    ~[[%x [%json s+x]] [%name name] [%jitter .~0.1] [%box-points %all]]
  (combine:lib ~[(box 'y' a) (box 'y\'' b)])
::
++  open-street-map
  ^-  transform:plot
  (with-map:lib 1 ~[[%style %open-street-map]])
::
++  all-subplot-cells
  ::  one chart of each subplot kind. Plotly.NET's PointMapbox is %plot's
  ::  point-map: plotly.js 4.3.1 has no mapbox
  ::
  ^-  (list chart:plot)
  :~  (point:lib (nums '[1,2]') (nums '[2,3]') ~[[%name '2D Cartesian']])
      %:  point-3d:lib  (nums '[1]')
                        (nums '[3]')
                        (nums '[2]')
                        ~[[%name '3D Cartesian']]
      ==
      (point-polar:lib (nums '[10]') (nums '[20]') ~[[%name 'Polar']])
      (point-geo:lib (nums '[1]') (nums '[2]') ~[[%name 'Geo']])
      %.  (point-map:lib (nums '[1]') (nums '[2]') ~[[%name 'MapBox']])
      open-street-map
      %:  point-ternary:lib
        (nums '[1,2]')  (nums '[2,3]')  (nums '[3,4]')
        ~[[%name 'Ternary']]
      ==
      =/  c  carpet-contour
      =/  ts  traces.c
      ?>  ?=([* [%contour-carpet *] ~] ts)
      c(traces ~[i.ts [%contour-carpet (snoc p.i.t.ts [%show-scale |])]])
      (pie:lib (nums '[10,40,50]') ~[[%name 'Domain']])
      %:  bubble-smith:lib  smith-parts  smith-parts
        (vals (nums '[10,20,30,40]'))
        :~  [%text %all ~['one' 'two' 'three' 'four' 'five' 'six' 'seven']]
            [%text-position %one %top-center]
            [%name 'Smith']
        ==
      ==
      (box-pair 'Combined 1' 'Combined 2')
  ==
::
++  multi-trace-grid
  ^-  chart:plot
  %.  ((grid:lib 4 3 no-grid-options) all-subplot-cells)
  (with-size:lib .~1000 .~1000)
::
++  multi-trace-single-stack
  ^-  chart:plot
  %.  %-  (single-stack:lib no-grid-options)
      :~  (point:lib (nums '[1,2]') (nums '[2,3]') ~)
          (point-ternary:lib (nums '[1,2]') (nums '[2,3]') (nums '[3,4]') ~)
          (heatmap:lib (rows '[[1,2],[3,4]]') ~[[%show-scale |]])
          (point-3d:lib (nums '[1]') (nums '[3]') (nums '[2]') ~)
          %.  (point-map:lib (nums '[1]') (nums '[2]') ~)
          open-street-map
          (box-pair 'bin1' 'bin2')
      ==
  (with-size:lib .~1000 .~1000)
::
++  shape-of
  |=  [type=shape-type:sp:plot x0=@rd x1=@rd y0=@rd y1=@rd label=(unit @t)]
  ^-  shape:plot
  %+  weld
    ^-  shape:plot
    :~  [%shape-type type]
        [%x0 [%n x0]]
        [%x1 [%n x1]]
        [%y0 [%n y0]]
        [%y1 [%n y1]]
        [%opacity .~0.3]
        [%fill-color (from-hex:lib '#d3d3d3')]
    ==
  ^-  shape:plot
  ?~(label ~ ~[[%label ~[[%text u.label]]]])
::
++  svg-path  ' M 3,7 L2,8 L2,9 L3,10, L4,10 L5,9 L5,8 L4,7 Z'
::
++  shapes-chart
  ^-  chart:plot
  %.  (line:lib x10 y10 ~[[%name 'line']])
  %+  with-shapes:lib  |
  :~  (shape-of %rect .~2 .~4 .~3 .~4 ~)
      (shape-of %circle .~5 .~7 .~3 .~4 ~)
      (shape-of %line .~1 .~2 .~1 .~2 ~)
      ~[[%shape-type %path] [%path svg-path]]
  ==
::
++  shapes-labels-chart
  ^-  chart:plot
  %.  (line:lib x10 y10 ~[[%name 'line']])
  %+  with-shapes:lib  |
  :~  (shape-of %rect .~2 .~4 .~3 .~4 `'Rectangle')
      (shape-of %circle .~5 .~7 .~3 .~4 `'Circle')
      (shape-of %line .~1 .~2 .~1 .~2 `'Line')
      :~  [%shape-type %path]
          [%path svg-path]
          [%label ~[[%text 'SVGPath'] [%text-angle .~33]]]
      ==
  ==
::
++  description-chart
  ^-  chart:plot
  %.  (point:lib x10 y10 ~[[%name 'desc1']])
  %-  with-description:lib
  :~  ;h3: Hello
      ;p: F#
  ==
::
++  head-tags-chart
  ^-  chart:plot
  =/  hero=manx
    ;section(class "hero is-primary is-bold")
      ;div(class "hero-body")
        ;p(class "title"): Hero title
        ;p(class "subtitle"): Hero subtitle
      ==
    ==
  %+  pipe:lib  (point:lib x10 y10 ~[[%name 'desc3']])
  :~  %-  with-description:lib
      :~  ;h1(class "title"): I am heading
          hero
      ==
      %-  with-additional-head-tags:lib
      :~  ;link(rel "stylesheet", href "{bulma-css}");
      ==
  ==
::
++  bulma-css
  "https://cdn.jsdelivr.net/npm/bulma@0.9.2/css/bulma.min.css"
::
++  mathtex-name  '$\\beta_{1c} = 25 \\pm 11 \\text{ km s}^{-1}$'
::
++  mathtex-chart
  ::  withMathTex is not ported: the names and title are kept as text
  ::
  ^-  chart:plot
  %.  %-  combine:lib
      :~  (point:lib (nums '[1.0]') (nums '[2.0]') ~[[%name mathtex-name]])
          (point:lib (nums '[2.0]') (nums '[4.0]') ~[[%name mathtex-name]])
      ==
  (with-title:lib mathtex-name)
::
+|  %chart-map
::
::  ChartMapTestCharts. Plotly.NET's *Mapbox charts are %plot's *map
::  charts (plotly.js 4.3.1 has no mapbox), and %plot leaves a tile map's
::  style unset where F# sets OpenStreetMap.
::
++  no-margin  ~[[%left .~0] [%right .~0] [%top .~0] [%bottom .~0]]
::
++  geo-empty
  ^-  chart:plot
  (point-geo:lib [%rd ~] [%rd ~] ~[[%locations [%t ~]]])
::
++  geo-base
  ^-  chart:plot
  %.  geo-empty
  (with-margin:lib no-margin)
::
++  geo-styled-base
  ^-  chart:plot
  %+  pipe:lib  geo-empty
  :~  %+  with-geo:lib  1
      :~  [%resolution %r50]
          [%show-coast-lines &]
          [%coast-line-color [%css 'RebeccaPurple']]
          [%show-land &]
          [%land-color [%css 'LightGreen']]
          [%show-ocean &]
          [%ocean-color [%css 'LightBlue']]
          [%show-lakes &]
          [%lake-color [%css 'Blue']]
          [%show-rivers &]
          [%river-color [%css 'Blue']]
      ==
      (with-margin:lib no-margin)
  ==
::
++  geo-countries
  ^-  chart:plot
  %+  pipe:lib  geo-empty
  :~  %+  with-geo:lib  1
      :~  [%visible |]
          [%resolution %r50]
          [%show-countries &]
          [%country-color [%css 'RebeccaPurple']]
      ==
      (with-margin:lib no-margin)
  ==
::
++  beverage-z
  '''
  [17.5,16.8,15.4,15.1,14.4,13.9,13.8,13.3,13.0,13.0,12.9,12.6,12.5,12.5,
  12.3,12.3,12.3,12.2,12.2,12.2,11.9,11.9,11.8,11.6,11.6,11.4,11.4,11.2,
  11.0,11.0,10.9,10.9,10.8,10.7,10.4,10.3,10.3,10.3,10.3,10.2,10.1,9.9,
  9.8,9.8,9.6,9.3,9.3,9.2,9.2,9.2,8.9,8.8,8.7,8.7,8.7,8.5,8.4,8.4,8.2,
  8.1,8.1,8.0,8.0,7.9,7.7,7.7,7.7,7.6,7.5,7.3,7.2,7.2,7.2,7.1,7.1,7.1,
  7.1,7.1,7.0,7.0,6.9,6.9,6.9,6.9,6.8,6.8,6.7,6.7,6.7,6.7,6.6,6.6,6.6,
  6.6,6.5,6.4,6.4,6.2,6.0,5.9,5.7,5.7,5.6,5.5,5.4,5.4,5.4,5.4,5.3,5.2,
  5.0,4.9,4.8,4.7,4.6,4.4,4.3,4.3,4.3,4.3,4.3,4.2,4.0,4.0,4.0,3.9,3.8,
  3.8,3.7,3.7,3.6,3.6,3.6,3.5,3.4,3.3,3.2,3.0,3.0,3.0,2.8,2.8,2.7,2.5,
  2.4,2.3,2.3,2.3,2.2,2.1,2.1,2.0,2.0,1.8,1.7,1.6,1.5,1.5,1.5,1.4,1.3,
  1.3,1.2,1.2,1.1,1.1,1.0,1.0,0.9,0.9,0.9,0.7,0.7,0.7,0.7,0.7,0.6,0.6,
  0.6,0.5,0.5,0.4,0.3,0.3,0.2,0.2,0.2,0.1,0.1,0.1,0.1]
  '''
++  beverage-locations
  '''
  ["Belarus","Moldova","Lithuania","Russia","Romania","Ukraine","Andorra",
  "Hungary","Czech Republic","Slovakia","Portugal","Serbia","Grenada",
  "Poland","Latvia","Finland","South Korea","France","Australia","Croatia",
  "Ireland","Luxembourg","Germany","Slovenia","United Kingdom","Denmark",
  "Bulgaria","Spain","Belgium","South Africa","New Zealand","Gabon","Namibia",
  "Switzerland","Saint Lucia","Austria","Estonia","Greece","Kazakhstan",
  "Canada","Nigeria","Netherlands","Uganda","Rwanda","Chile","Argentina",
  "Burundi","United States","Cyprus","Sweden","Venezuela","Paraguay","Brazil",
  "Sierra Leone","Montenegro","Belize","Cameroon","Botswana",
  "Saint Kitts and Nevis",
  "Guyana","Peru","Panama","Niue","Palau","Norway","Tanzania","Georgia",
  "Uruguay","Angola","Laos","Japan","Mexico","Ecuador","Dominica","Iceland",
  "Thailand","Bosnia and Herzegovina","Sao Tome and Principe","Malta",
  "Albania","Bahamas","Dominican Republic","Mongolia","Cape Verde","Barbados",
  "Burkina Faso","Italy","Trinidad and Tobago","China","Macedonia",
  "Saint Vincent and the Grenadines",
  "Equatorial Guinea","Suriname","Vietnam","Lesotho","Haiti","Cook Islands",
  "Colombia","Ivory Coast","Bolivia","Swaziland","Zimbabwe","Seychelles",
  "Cambodia","Puerto Rico","Netherlands Antilles","Philippines","Costa Rica",
  "Armenia","Cuba","Nicaragua","Jamaica","Ghana","Liberia","Uzbekistan",
  "Chad","United Arab Emirates","Kyrgyzstan","India","Turkmenistan","Kenya",
  "Ethiopia","Honduras","Guinea-Bissau","Zambia","Republic of the Congo",
  "Guatemala","Central African Republic","North Korea","Sri Lanka","Mauritius",
  "Samoa","Democratic Republic of the Congo","Nauru","Gambia",
  "Federated States of Micronesia",
  "El Salvador","Fiji","Papua New Guinea","Kiribati","Tajikistan","Israel",
  "Sudan","Malawi","Lebanon","Azerbaijan","Mozambique","Togo","Nepal",
  "Brunei","Benin","Singapore","Turkey","Madagascar","Solomon Islands",
  "Tonga","Tunisia","Tuvalu","Qatar","Vanuatu","Djibouti","Malaysia","Syria",
  "Maldives","Mali","Eritrea","Algeria","Iran","Oman","Brunei","Morocco",
  "Jordan","Bhutan","Guinea","Burma","Afghanistan","Senegal","Indonesia",
  "Timor-Leste","Iraq","Somalia","Egypt","Niger","Yemen","Comoros",
  "Saudi Arabia",
  "Bangladesh","Kuwait","Libya","Mauritania","Pakistan"]
  '''
::
++  choropleth-beverage
  ^-  chart:plot
  %^  choropleth:lib  [%json (raw beverage-locations)]  (nums beverage-z)
  ~[[%location-mode %country-names]]
::
++  choropleth-beverage-styled
  ^-  chart:plot
  %+  pipe:lib  choropleth-beverage
  :~  %+  with-geo:lib  1
      :~  [%projection ~[[%type %mollweide]]]
          [%show-lakes &]
          [%show-ocean &]
          [%ocean-color [%css 'lightblue']]
          [%show-rivers &]
      ==
      %-  with-color-bar:lib
      ~[[%title ~[[%text 'Alcohol consumption[l/y]']]] [%len .~0.5]]
  ==
::
++  city-names
  ^-  (list @t)
  :~  'Montreal'  'Toronto'  'Vancouver'  'Calgary'  'Edmonton'
      'Ottawa'  'Halifax'  'Victoria'  'Winnepeg'  'Regina'
  ==
++  city-lon
  %-  nums
      '''
      [-73.57,-79.24,-123.06,-114.1,-113.28,-75.43,-63.57,-123.21,-97.13,-104.6]
      '''
++  city-lat
  (nums '[45.5,43.4,49.13,51.1,53.34,45.24,44.64,48.25,49.89,50.45]')
::
++  geo-cities
  ^-  chart:plot
  %+  pipe:lib
    %^  point-geo:lib  city-lon  city-lat
    ~[[%text %all city-names] [%text-position %one %top-center]]
  :~  %+  with-geo:lib  1
      :~  [%scope %north-america]
          [%projection ~[[%type %azimuthal-equal-area]]]
          [%country-color [%css 'lightgrey']]
      ==
      (with-margin:lib no-margin)
  ==
::
++  flights
  ::  FlightData: start and end longitudes, then latitudes, and counts
  ::
  ^-  (list [lon=@t lat=@t cnt=@ud])
  :~
      ['[-97.0372,-106.6091944]' '[32.89595056,35.04022222]' 444]
      ['[-87.90446417,-97.66987194]' '[41.979595,30.19453278]' 166]
      ['[-97.0372,-72.68322833]' '[32.89595056,41.93887417]' 162]
      ['[-66.00183333,-72.68322833]' '[18.43941667,41.93887417]' 56]
      ['[-97.0372,-86.75354972]' '[32.89595056,33.56294306]' 168]
      ['[-80.29055556,-86.67818222]' '[25.79325,36.12447667]' 56]
      ['[-97.0372,-71.00517917]' '[32.89595056,42.3643475]' 422]
      ['[-80.29055556,-71.00517917]' '[25.79325,42.3643475]' 392]
      ['[-87.90446417,-71.00517917]' '[41.979595,42.3643475]' 430]
      ['[-66.00183333,-71.00517917]' '[18.43941667,42.3643475]' 56]
      ['[-64.97336111,-71.00517917]' '[18.33730556,42.3643475]' 44]
      ['[-80.29055556,-76.66819833]' '[25.79325,39.17540167]' 112]
  ==
::
++  flight-opacity
  ::  cnt / max cnt
  ::
  |=  cnt=@ud
  ^-  @rd
  =/  most  (roll (turn flights |=([* * c=@ud] c)) max)
  (div:rn (sun:rd cnt) (sun:rd most))
::
++  geo-flights
  ^-  chart:plot
  %+  pipe:lib
    %-  combine:lib
    %+  turn  flights
    |=  [lon=@t lat=@t cnt=@ud]
    %^  line-geo:lib  (nums lon)  (nums lat)
    :~  [%opacity (flight-opacity cnt)]
        [%marker ~[[%color %one [%css 'red']]]]
    ==
  :~  (with-layout:lib ~[[%show-legend |]])
      %+  with-geo:lib  1
      :~  [%scope %north-america]
          [%projection ~[[%type %azimuthal-equal-area]]]
          [%show-land &]
          [%land-color [%css 'lightgrey']]
      ==
      (with-margin:lib ~[[%left .~0] [%right .~0] [%top .~50] [%bottom .~0]])
      (with-title:lib 'Feb. 2011 American Airline flights')
  ==
::
++  map-empty
  ^-  chart:plot
  (point-map:lib [%rd ~] [%rd ~] ~)
::
++  map-cities
  ^-  chart:plot
  %.  %^  point-map:lib  city-lon  city-lat
      ~[[%text %all city-names] [%text-position %top-center]]
  (with-map:lib 1 ~[[%center ~[[%lon .~-104.6] [%lat .~50.45]]]])
::
++  map-flights
  ^-  chart:plot
  %+  pipe:lib
    %-  combine:lib
    %+  turn  flights
    |=  [lon=@t lat=@t cnt=@ud]
    %^  line-map:lib  (nums lon)  (nums lat)
    :~  [%opacity (flight-opacity cnt)]
        [%line ~[[%color %one [%css 'red']]]]
    ==
  :~  (with-layout:lib ~[[%show-legend |]])
      (with-map:lib 1 ~[[%center ~[[%lon .~-97.0372] [%lat .~32.8959]]]])
      (with-margin:lib ~[[%left .~0] [%right .~0] [%top .~50] [%bottom .~0]])
      (with-title:lib 'Feb. 2011 American Airline flights')
  ==
::
++  quake-z
  '''
  [6.0,5.8,6.2,5.8,5.8,6.7,5.9,6.0,6.0,5.8,5.9,8.2,5.5,5.6,6.0,6.1,8.7,
  6.0,5.7,5.8,5.9,5.9,5.7,5.7,5.7,5.6,7.3,6.5,5.6,6.4,5.8,5.8,5.8,5.7,
  5.7,6.3,5.7,6.0,5.6,6.4,6.2,5.6,5.7,5.7,6.3,5.8,5.7,5.7,5.8,5.9,5.6,
  6.0,5.8,5.8,5.9,5.7,5.7,5.6,5.6]
  '''
++  quake-lat
  '''
  [19.246,1.863,-20.579,-59.076,11.938,-13.405,27.357,-13.309,-56.452,
  -24.563,-6.807,-2.608,54.636,-18.697,37.523,-51.84,51.251000000000005,
  51.639,52.528,51.626000000000005,51.037,51.73,51.775,52.611,51.831,51.948,
  51.443000000000005,52.773,51.772,52.975,52.99,51.536,13.245,51.812,51.762,
  52.438,51.946000000000005,51.738,51.486999999999995,53.008,52.184,52.076,
  51.744,52.056999999999995,53.191,51.447,51.258,52.031000000000006,51.294,
  55.223,-18.718,52.815,52.188,51.00899999999999,3.026,38.908,51.694,
  21.526999999999997,
  25.011]
  '''
++  quake-lon
  '''
  [145.616,127.352,-173.972,-23.557,126.427,166.62900000000002,87.867,
  166.21200000000002,-27.043000000000003,178.487,108.988,125.952,161.703,
  -177.864,73.251,139.741,178.715,175.055,172.007,175.74599999999998,
  177.84799999999998,
  173.975,173.058,172.588,174.368,173.96900000000002,179.605,171.97400000000002,
  174.696,171.09099999999998,170.87400000000002,175.045,-44.922,174.206,
  174.84099999999998,174.321,173.84,174.56599999999997,176.558,
  -162.00799999999998,
  175.505,172.918,175.213,174.116,-161.859,176.46900000000002,173.393,
  175.41099999999997,179.092,165.426,169.386,171.90400000000002,172.752,
  179.325,125.951,142.095,176.446,143.08100000000002,94.186]
  '''
::
++  density-map-quakes
  ::  StamenTerrain is not a plotly.js 4.3.1 map style; the center stays
  ::
  ^-  chart:plot
  %.  %^  density-map:lib  (nums quake-lon)  (nums quake-lat)
      :~  [%z (nums quake-z)]
          [%radius %one .~8]
          [%color-scale %named %viridis]
      ==
  (with-map:lib 1 ~[[%center ~[[%lon .~60] [%lat .~30]]]])
::
+|  %multicategory
::
::  HTMLCodegen/MulticategoryData's charts
::
++  multi
  ::  multicategory coordinates from JSON text: one list per level
  ::
  |=  t=@t
  ^-  data:plot
  =/  j  (need (de:json:html t))
  ?>  ?=([%a *] j)
  :-  %val2
  %+  turn  p.j
  |=  r=json
  ?>  ?=([%a *] r)
  %+  turn  p.r
  |=  v=json
  ^-  val:plot
  ?:  ?=([%s *] v)  [%t p.v]
  [%n (ne:dejs:format v)]
::
++  multi-ab  (multi '[["A","A","B","B"],["AA","AB","BA","BB"]]')
++  multi-five  (multi '[["A","A","A","B","B"],["AA","AA","AB","BA","BB"]]')
++  multi-three  (multi '[["A","A","B"],["AA","AB","BA"]]')
++  multi-z  (rows '[[1,2,3],[2,3,1],[3,1,2]]')
++  multi-y7  (nums '[1,1,2,3,4,3,2]')
++  multi-a7
  |=  inner=@t
  ^-  data:plot
  =/  a=(list val:plot)  (reap 7 [%t 'A'])
  [%val2 ~[a (reap 7 [%t inner])]]
::
++  multi-scatter
  ::  Chart.Scatter with no mode: the trace itself, as %plot's +scatter
  ::  always sets one
  ::
  ^-  chart:plot
  %-  one-trace
  [%scatter ~[[%x multi-ab] [%y (multi '[["A","A","B","B"],[1,2,-1,-2]]')]]]
::
++  multi-bar
  ^-  chart:plot
  (bar:lib (nums '[1,2,-1,-2]') ~[[%y multi-ab]])
::
++  multi-column
  ^-  chart:plot
  (column:lib (nums '[1,2,-1,-2]') ~[[%x multi-ab]])
::
++  multi-histogram
  ^-  chart:plot
  (histogram:lib multi-five %v ~)
::
++  multi-histogram-2d
  ^-  chart:plot
  (histogram-2d:lib multi-five multi-five ~)
::
++  multi-box
  ^-  chart:plot
  %-  combine:lib
  :~  (box-plot:lib multi-y7 %v ~[[%x (multi-a7 'AA')]])
      (box-plot:lib multi-y7 %v ~[[%x (multi-a7 'AB')]])
  ==
::
++  multi-violin
  ^-  chart:plot
  %-  combine:lib
  :~  (violin:lib multi-y7 %v ~[[%x (multi-a7 'AA')]])
      (violin:lib multi-y7 %v ~[[%x (multi-a7 'AB')]])
  ==
::
++  multi-histogram-2d-contour
  ^-  chart:plot
  (histogram-2d-contour:lib multi-five multi-five ~)
::
++  multi-heatmap
  ^-  chart:plot
  (heatmap:lib multi-z ~[[%x multi-three] [%y multi-three]])
::
++  multi-annotated-heatmap
  ^-  chart:plot
  %^  annotated-heatmap:lib  multi-z
    :~  ~['A;AA x A;AA' 'A;AA x A;AB' 'A;AA x B;BA']
        ~['A;AB x A;AA' 'A;AB x A;AB' 'A;AB x B;BA']
        ~['B;BA x A;AA' 'B;BA x A;AB' 'B;BA x B;BA']
    ==
  ~[[%x multi-three] [%y multi-three]]
::
++  multi-contour
  ^-  chart:plot
  (contour:lib multi-z ~[[%x multi-three] [%y multi-three]])
::
++  multi-ohlc
  ^-  chart:plot
  %:  ohlc:lib
    (nums '[1,2]')  (nums '[3,4]')  (nums '[0,1]')  (nums '[0.5,1.0]')
    ~[[%x (multi '[["A","A"],["AA","AB"]]')]]
  ==
::
++  multi-candlestick
  ^-  chart:plot
  %:  candlestick:lib
    (nums '[1,2]')  (nums '[3,4]')  (nums '[0,1]')  (nums '[0.5,1.0]')
    (multi '[["A","A"],["AA","AB"]]')
    ~
  ==
::
+|  %upstream
::
::  UpstreamFeatures test charts, plotly.js 2.19 to 2.27
::
++  shape-chart
  |=  s=shape:plot
  ^-  chart:plot
  ((with-shape:lib s) (line:lib x10 y10 ~))
::
++  shape-rect-label
  (shape-chart (shape-of %rect .~2 .~4 .~3 .~4 `'Rectangle'))
++  shape-circle-label-padding
  %-  shape-chart
  %+  snoc  (shape-of %circle .~5 .~7 .~3 .~4 ~)
            [%label ~[[%text 'Circle'] [%padding .~20]]]
++  shape-line-label  (shape-chart (shape-of %line .~1 .~2 .~1 .~2 `'Line'))
++  shape-path-label
  %-  shape-chart
  :~  [%shape-type %path]
      [%path svg-path]
      [%label ~[[%text 'SVGPath'] [%text-angle .~33]]]
  ==
::
++  label-alias
  ::  labelalias is an object, so it goes in raw: %plot types it as one
  ::  value
  ::
  [%raw 'labelalias' (raw '{"1":"<b>ONE</b>","0°":"<b>ZERO</b>"}')]
::
++  alias-axis  `linear-axis:plot`~[label-alias]
::
++  point-label-alias
  ^-  chart:plot
  %+  pipe:lib  (point:lib (nums '[1]') (nums '[1]') ~)
  ~[(with-x-axis:lib 1 alias-axis) (with-y-axis:lib 1 alias-axis)]
::
++  point-3d-label-alias
  ^-  chart:plot
  %+  pipe:lib  (point-3d:lib (nums '[1]') (nums '[1]') (nums '[1]') ~)
  :~  (with-scene:lib 1 ~[[%x-axis alias-axis] [%y-axis alias-axis]])
      (with-z-axis:lib 1 alias-axis)
  ==
::
++  polar-label-alias
  ^-  chart:plot
  %+  pipe:lib  (point-polar:lib (nums '[1]') (nums '[1]') ~)
  :~  (with-angular-axis:lib 1 ~[label-alias])
      (with-radial-axis:lib 1 ~[label-alias])
  ==
::
++  ternary-label-alias
  ^-  chart:plot
  %+  pipe:lib  (point-ternary:lib (nums '[1]') (nums '[1]') (nums '[1]') ~)
  :~  (with-a-axis:lib 1 alias-axis)
      (with-b-axis:lib 1 alias-axis)
      (with-c-axis:lib 1 alias-axis)
  ==
::
++  carpet-label-alias
  ^-  chart:plot
  %+  carpet:lib  'carpet1'
  :~  [%a carpet-a]
      [%b carpet-b]
      [%y carpet-y]
      [%a-axis alias-axis]
      [%b-axis alias-axis]
  ==
::
++  heatmap-label-alias
  ^-  chart:plot
  %+  pipe:lib  (heatmap:lib (rows '[[1,2],[3,4]]') ~)
  :~  (with-x-axis:lib 1 alias-axis)
      (with-y-axis:lib 1 alias-axis)
      (with-color-bar:lib ~[label-alias])
  ==
::
++  smith-label-alias
  ^-  chart:plot
  %+  pipe:lib  (point-smith:lib (nums '[1]') (nums '[2]') ~)
  :~  (with-imaginary-axis:lib 1 ~[label-alias])
      (with-real-axis:lib 1 ~[label-alias])
  ==
::
++  indicator-label-alias
  ^-  chart:plot
  %^  indicator:lib  .~1  ~[%number %delta %gauge]
  :~  [%delta ~[[%reference .~0]]]
      :-  %gauge
      :~  [%axis ~[label-alias [%visible &] [%range [[%n .~-1] [%n .~1]]]]]
          [%shape %bullet]
      ==
  ==
::
++  lorem
  %+  rap  3
  :~  'Lorem ipsum dolor sit amet, <br>consetetur sadipscing elitr, sed diam '
      'nonumy eirmod <br>tempor invidunt ut labore et dolore magna aliquyam '
      'erat, <br>sed diam voluptua. At vero eos et accusam et justo <br>duo '
      'dolores et ea rebum. Stet clita kasd gubergren,<br>no sea takimata '
      'sanctus est Lorem ipsum dolor sit amet. <br>Lorem ipsum dolor sit amet, '
      'consetetur sadipscing elitr, <br>sed diam nonumy eirmod tempor invidunt '
      'ut labore et <br>dolore magna aliquyam erat, sed diam voluptua. <br>At '
      'vero eos et accusam et justo duo dolores et ea rebum. <br>Stet clita '
      'kasd gubergren, no sea takimata sanctus est <br>Lorem ipsum dolor sit '
      'amet.'
  ==
::
++  title-auto-margin
  ^-  chart:plot
  %.  point-one-two
  (with-title-object:lib ~[[%text lorem] [%auto-margin &]])
::
++  shape-template
  %+  rap  3
  :~  'Here are the values i can access:<br><b>Raw variables (from shape '
      'definition):</b><br><br>x0: %{x0}<br>x1: %{x1}<br>y0: %{y0}<br>y1: '
      '%{y1}<br><br><b>Calculated variables:</b><br><br>xcenter (calculated as '
      '(x0+x1)/2): %{xcenter}<br>ycenter (calculated as (y0+y1)/2): '
      '%{ycenter}<br>dx (calculated as x1-x0): %{dx}<br>dy (calculated as '
      'y1-y0): %{dy}<br>width (calculated as abs(x1-x0)): %{width}<br>height '
      '(calculated as abs(y1-y0)): %{height}<br>length (calculated as '
      'sqrt(dx^2+dy^2)) -- for lines only: %{length}<br>slope (calculated as '
      '(y1-y0)/(x1-x0)): %{slope}<br>'
  ==
::
++  shape-text-template
  ^-  chart:plot
  %+  pipe:lib  (point:lib (nums '[0,10]') (nums '[10,10]') ~)
  :~  %-  with-shape:lib
      :~  [%x0 [%n .~0]]
          [%x1 [%n .~10]]
          [%y0 [%n .~10]]
          [%y1 [%n .~10]]
          [%shape-type %line]
          [%label ~[[%text-template shape-template]]]
      ==
      (with-size:lib .~1000 .~1000)
  ==
::
++  two-legends
  ^-  chart:plot
  %+  pipe:lib
    %-  combine:lib
    :~  ((with-legend-anchor:lib 1) point-one-two)
        ((with-legend-anchor:lib 2) (point:lib (nums '[100]') (nums '[200]') ~))
    ==
  :~  %+  with-legend:lib  1
      :~  [%x .~0.25]
          [%y .~0.25]
          [%border-color [%name %blue]]
          [%border-width .~2]
          [%title ~[[%text 'Legend 1']]]
      ==
      %+  with-legend:lib  2
      :~  [%x .~0.75]
          [%y .~0.75]
          [%border-color [%name %red]]
          [%border-width .~2]
          [%title ~[[%text 'Legend 2']]]
      ==
  ==
::
++  heatmap-container-colorbar
  ^-  chart:plot
  %.  (heatmap:lib (rows '[[1,2,3],[3,2,1]]') ~)
  %-  with-color-bar:lib
  :~  [%x .~0.5]
      [%y .~0.1]
      [%orientation %h]
      [%x-ref %container]
      [%y-ref %container]
      [%title ~[[%text 'Colorbar 1']]]
  ==
::
++  legend-container
  ^-  chart:plot
  %.  (point:lib (nums '[1]') (nums '[2]') ~[[%show-legend &]])
  %+  with-legend:lib  1
  :~  [%x .~0.5]
      [%y .~0.1]
      [%orientation %h]
      [%x-ref %container]
      [%y-ref %container]
      [%border-color [%name %blue]]
      [%border-width .~2]
      [%title ~[[%text 'Legend 1']]]
  ==
::
++  two-patterns  `marker:plot`~[[%pattern ~[[%shape %all ~[%checked %dots]]]]]
++  five-patterns
  ^-  marker:plot
  ~[[%pattern ~[[%shape %all ~[%checked %dots %x %horizontal-lines %none]]]]]
++  yes-nope  (texts ~['yes' 'nope'])
++  five-labels  (texts ~['A' 'B' 'C' 'D' 'E'])
++  five-parents  (texts ~['' '' 'B' 'B' ''])
++  five-opts
  |=  m=marker:plot
  :~  [%values (nums '[5.0,0.0,3.0,2.0,3.0]')]
      [%text (texts ~['At' 'Bt' 'Ct' 'Dt' 'Et'])]
      [%marker m]
  ==
::
++  pie-patterns
  (pie:lib (nums '[20,30]') ~[[%labels yes-nope] [%marker two-patterns]])
++  doughnut-patterns
  (doughnut:lib (nums '[20,30]') ~[[%labels yes-nope] [%marker two-patterns]])
++  funnel-area-patterns
  %+  funnel-area:lib  (nums '[20,30]')
                       ~[[%labels yes-nope] [%marker two-patterns]]
++  sunburst-patterns
  (sunburst:lib five-labels five-parents (five-opts five-patterns))
++  treemap-patterns
  (treemap:lib five-labels five-parents (five-opts five-patterns))
++  icicle-patterns
  (icicle:lib five-labels five-parents (five-opts five-patterns))
::
++  geo-equal-earth
  ^-  chart:plot
  %.  (point-geo:lib (nums '[1]') (nums '[2]') ~)
  (with-geo-projection:lib 1 ~[[%type %equal-earth]])
::
++  two-legends-xy
  ^-  (list transform:plot)
  :~  (with-legend:lib 1 ~[[%x .~0.25] [%y .~0.25]])
      (with-legend:lib 2 ~[[%x .~0.75] [%y .~0.75]])
  ==
::
++  shapes-two-legends
  ^-  chart:plot
  =/  shape
    |=  [a=@rd b=@rd legend=@ud]
    ^-  shape:plot
    :~  [%x0 [%n a]]
        [%y0 [%n a]]
        [%x1 [%n b]]
        [%y1 [%n b]]
        [%yref %one [%y 1 |]]
        [%xref %one [%x 1 |]]
        [%show-legend &]
        [%legend legend]
    ==
  %+  pipe:lib  point-one-two
  %+  weld
    ~[(with-shapes:lib | ~[(shape .~0.5 .~1 1) (shape .~1 .~2 2)])]
  two-legends-xy
::
++  new-shapes-legend
  ^-  chart:plot
  %+  pipe:lib  (point:lib (nums '[1]') (nums '[2]') ~[[%show-legend &]])
  %+  weld
    :~  %-  with-layout:lib
        :~  [%drag-mode %drawrect]
            :-  %new-shape
            :~  [%draw-direction %diagonal]
                [%visible %true]
                [%show-legend &]
                [%legend 2]
            ==
        ==
    ==
  two-legends-xy
::
++  zero-ten  (count 0 10)
++  range-options
  ^-  linear-axis:plot
  ~[[%auto-range-options ~[[%min-allowed [%n .~4]] [%clip-max [%n .~8]]]]]
++  allowed
  ^-  linear-axis:plot
  ~[[%min-allowed [%n .~4]] [%max-allowed [%n .~8]]]
::
++  point-range-options
  ^-  chart:plot
  %+  pipe:lib  (point:lib zero-ten zero-ten ~[[%show-legend &]])
  ~[(with-x-axis:lib 1 range-options) (with-y-axis:lib 1 range-options)]
::
++  point-allowed
  ^-  chart:plot
  %+  pipe:lib  (point:lib zero-ten zero-ten ~[[%show-legend &]])
  ~[(with-x-axis:lib 1 allowed) (with-y-axis:lib 1 allowed)]
::
++  orthographic
  %+  with-scene:lib  1
                      :~  :-  %camera
                              :~  :-  %projection
                                      ~[[%projection-type %orthographic]]
                              ==
                      ==
::
++  point-3d-axes
  |=  a=linear-axis:plot
  ^-  chart:plot
  %+  pipe:lib  (point-3d:lib zero-ten zero-ten zero-ten ~[[%show-legend &]])
  :~  orthographic
      (with-scene:lib 1 ~[[%x-axis a] [%y-axis a]])
      (with-z-axis:lib 1 a)
  ==
::
++  point-3d-range-options  (point-3d-axes range-options)
++  point-3d-allowed  (point-3d-axes allowed)
::
++  polar-tens  (nums '[0,10,20,30,40,50,60,70,80,90,100]')
++  polar-range-options
  ^-  chart:plot
  %.  (point-polar:lib zero-ten polar-tens ~[[%show-legend &]])
  %+  with-radial-axis:lib  1
  ~[[%auto-range-options ~[[%min-allowed [%n .~4]] [%max-allowed [%n .~8]]]]]
::
++  polar-allowed
  ^-  chart:plot
  %.  (point-polar:lib zero-ten polar-tens ~[[%show-legend &]])
  (with-radial-axis:lib 1 ~[[%min-allowed [%n .~4]] [%max-allowed [%n .~8]]])
::
++  box-two-sigma
  ::  a box without the constructor's orientation: Plotly.NET maps the
  ::  trace with SDMultiple after building it
  ::
  ^-  chart:plot
  %-  one-trace
  :-  %box-plot
  :~  [%y (nums '[-20,1,2,3,1,2,3,3,3,3,3,1,5,20]')]
      [%size-mode %sd]
      [%sd-multiple .~2]
  ==
::
++  legend-title-side
  |=  [text=@t side=side:sp:plot]
  ^-  chart:plot
  %.  %-  combine:lib
      ~[point-one-two (point:lib (nums '[3]') (nums '[4]') ~)]
  %+  with-legend:lib  1
  ~[[%title ~[[%text text] [%side side]]] [%orientation %h]]
::
++  scale-anchor-false
  ^-  chart:plot
  ((with-x-axis:lib 1 ~[[%scale-anchor %false]]) point-one-two)
::
++  inside-range
  |=  axis=?(%x %y)
  ^-  chart:plot
  =/  inside=linear-axis:plot  ~[[%inside-range [[%n .~1] [%n .~3]]]]
  =/  ticks=linear-axis:plot  ~[[%ticks %inside] [%tick-label-position %inside]]
  =/  x=linear-axis:plot  (snoc ?:(=(%x axis) inside ticks) [%anchor [%y 1 |]])
  =/  y=linear-axis:plot  (snoc ?:(=(%y axis) inside ticks) [%anchor [%x 1 |]])
  %+  pipe:lib  (line:lib (nums '[1,2,3,4]') (nums '[1,1,2,3]') ~)
  ~[(with-x-axis:lib 1 x) (with-y-axis:lib 1 y)]
::
--
