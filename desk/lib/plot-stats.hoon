::  plot-stats: plotly.js's own calculations, done on the ship
::
::    +complete rewrites a chart into the precomputed forms plotly.js
::    draws the same (plan section 3.6): a histogram as bars, a 2D
::    histogram as a heatmap or contour of its bins, a contour or carpet
::    contour with its automatic levels as start, end and size, a box
::    plot as its statistics with only the points it shows, a violin
::    with its bandwidth and span set, and an axis ordered by value as
::    an explicit category array. Each is a port of the plotly.js 4.3.1
::    calc step, run in IEEE round-to-nearest (+rn) as JavaScript is.
::
::    A case the port does not cover exactly is left to plotly.js, as
::    is any trace whose port crashes: data that is not numbers, date,
::    log and category bin axes, bin groups, several histograms that
::    share bins with explicit bounds, contours colored as a heatmap or
::    whose z is not a matrix of numbers, boxes without points, violins
::    with several positions, and order by value over traces other than
::    scatter and bar.
::
::    Math.log and Math.pow(10, k) are V8's, from tables; other powers
::    (n^0.4 and the like) are computed here and may differ from V8's
::    by an ulp.
::
/-  plot
/+  pj=plot-json
|%
+|  %api
::
++  complete
  ::  the chart with every precomputation that applies
  ::
  |=  c=chart:plot
  ^-  chart:plot
  =/  tab  tables:pj
  =/  lay  layout.c
  =.  c  (histograms tab c)
  =.  c  (each-trace c |=([@ud t=trace:plot] (histogram-2d [tab lay] t)))
  =.  c  (each-trace c |=([@ud t=trace:plot] (contour-levels t)))
  =.  c  (each-trace c |=([i=@ud t=trace:plot] (box lay i t)))
  =.  c  (each-trace c |=([@ud t=trace:plot] (violin lay t)))
  (category-orders c)
::
++  each-trace
  ::  each trace's precomputation, or the trace as it was
  ::
  |=  [c=chart:plot f=$-([@ud trace:plot] (unit trace:plot))]
  ^-  chart:plot
  =/  indexed=(list [@ud trace:plot])
    (zip (gulf 0 (lent traces.c)) traces.c)
  =/  out=(list trace:plot)
    %+  turn  indexed
    |=  [i=@ud t=trace:plot]
    ^-  trace:plot
    =/  got  (mule |.((f i t)))
    ?:  ?=(%| -.got)  t
    (fall p.got t)
  c(traces out)
::
+|  %numbers
::
++  rn  ~(. rd %n)
::
++  trunc
  ::  toward zero, by clearing the fraction bits; +toi is slow
  ::
  |=  x=@rd
  ^-  @rd
  =/  e=@ud  (cut 0 [52 11] x)
  ?:  (gte e 1.075)  x
  ?:  (lth e 1.023)  (dis x 0x8000.0000.0000.0000)
  =/  drop  (sub 1.075 e)
  (lsh [0 drop] (rsh [0 drop] x))
::
++  floor
  |=  x=@rd
  ^-  @rd
  =/  t  (trunc x)
  ?:  |((equ:rn t x) =(0 (cut 0 [63 1] x)))  t
  (sub:rn t .~1)
::
++  ceil
  |=  x=@rd
  ^-  @rd
  =/  t  (trunc x)
  ?:  |((equ:rn t x) =(1 (cut 0 [63 1] x)))  t
  (add:rn t .~1)
::
++  to-ud
  ::  a non-negative integral double as an atom
  ::
  |=  x=@rd
  ^-  @ud
  =/  e=@ud  (cut 0 [52 11] x)
  ?:  (lth e 1.023)  0
  =/  m  (con (cut 0 [0 52] x) (bex 52))
  ?:((gte e 1.075) (lsh [0 (sub e 1.075)] m) (rsh [0 (sub 1.075 e)] m))
::
++  to-sd
  |=  x=@rd
  ^-  @sd
  (new:si =(0 (cut 0 [63 1] x)) (to-ud (abs-rd x)))
::
++  abs-rd
  |=  x=@rd
  ^-  @rd
  (dis x 0x7fff.ffff.ffff.ffff)
::
++  neg
  |=  x=@rd
  ^-  @rd
  (mix x 0x8000.0000.0000.0000)
::
++  finite
  |=  x=@rd
  ^-  ?
  !=(0x7ff (cut 0 [52 11] x))
::
++  max-rd
  |=  [a=@rd b=@rd]
  ^-  @rd
  ?:((gth:rn b a) b a)
::
++  min-rd
  |=  [a=@rd b=@rd]
  ^-  @rd
  ?:((lth:rn b a) b a)
::
++  fold-rd
  ::  combine left to right from `init`, as aggNums does
  ::
  |=  [xs=(list @rd) init=@rd f=$-([@rd @rd] @rd)]
  ^-  @rd
  ?~  xs  init
  $(xs t.xs, init (f init i.xs))
::
++  least
  |=  xs=(list @rd)
  ^-  @rd
  ?>  ?=(^ xs)
  (fold-rd t.xs i.xs min-rd)
::
++  most
  |=  xs=(list @rd)
  ^-  @rd
  ?>  ?=(^ xs)
  (fold-rd t.xs i.xs max-rd)
::
++  sum
  ::  left to right from 0, as aggNums adds
  ::
  |=  xs=(list @rd)
  ^-  @rd
  (roll xs |=([x=@rd acc=@rd] (add:rn acc x)))
::
++  mean
  |=  xs=(list @rd)
  ^-  @rd
  (div:rn (sum xs) (sun:rn (lent xs)))
::
++  stdev
  ::  Lib.stdev: population deviation over `len` (n - 1 for violins)
  ::
  |=  [xs=(list @rd) len=@rd mu=@rd]
  ^-  @rd
  =/  sq
    %+  roll  xs
    |=  [x=@rd acc=@rd]
    =/  d  (sub:rn x mu)
    (add:rn acc (mul:rn d d))
  (sqt:rn (div:rn sq len))
::
++  js-mod
  ::  JavaScript's %: the remainder takes the dividend's sign; m > 0
  ::
  |=  [x=@rd m=@rd]
  ^-  @rd
  =/  r  (sub:rn x (mul:rn (trunc (div:rn x m)) m))
  ?:  (gte:rn x .~0)
    ?:  (lth:rn r .~0)  (add:rn r m)
    ?:((gte:rn r m) (sub:rn r m) r)
  ?:  (gth:rn r .~0)  (sub:rn r m)
  ?:((lte:rn r (neg m)) (add:rn r m) r)
::
++  integral
  |=  x=@rd
  ^-  ?
  (equ:rn x (floor x))
::
++  floor-log10
  ::  Math.floor(Math.log(x) / Math.LN10) as V8 computes it
  ::
  |=  x=@rd
  ^-  @sd
  ?>  &((gte:rn x (snag 0 thresholds)) (lth:rn x (rear thresholds)))
  =/  k  0
  |-  ^-  @sd
  ?:  (lth:rn x (snag +(k) thresholds))
    (dif:si (sun:si k) --30)
  $(k +(k))
::
++  pow10
  ::  Math.pow(10, k) as V8 computes it
  ::
  |=  k=@sd
  ^-  @rd
  =/  i  (sum:si k --30)
  ?>  &((syn:si i) (lth (abs:si i) (lent powers)))
  (snag (abs:si i) powers)
::
++  ln-rd
  ::  natural logarithm of x > 0, to about an ulp
  ::
  |=  x=@rd
  ^-  @rd
  ?>  &((gth:rn x .~0) (finite x))
  =/  e=@sd  (dif:si (sun:si (cut 0 [52 11] x)) --1.023)
  =/  m=@rd  (con (cut 0 [0 52] x) 0x3ff0.0000.0000.0000)
  =?  e  (gth:rn m .~1.4142135623730951)  (sum:si e --1)
  =?  m  (gth:rn m .~1.4142135623730951)  (div:rn m .~2)
  =/  s  (div:rn (sub:rn m .~1) (add:rn m .~1))
  =/  s2  (mul:rn s s)
  =/  term  s
  =/  acc  .~0
  =/  k  1
  |-  ^-  @rd
  =/  next  (add:rn acc (div:rn term (sun:rn k)))
  ?:  |(=(next acc) (gth k 99))
    (add:rn (mul:rn (san:rn e) .~0.6931471805599453) (mul:rn .~2 acc))
  $(acc next, term (mul:rn term s2), k (add k 2))
::
++  exp-rd
  ::  e^y, to about an ulp, for results in the normal range
  ::
  |=  y=@rd
  ^-  @rd
  =/  ln2  .~0.6931471805599453
  =/  k=@rd  (floor (add:rn (div:rn y ln2) .~0.5))
  =/  r  (sub:rn y (mul:rn k ln2))
  =/  term  .~1
  =/  acc  .~1
  =/  n  1
  =/  series
    |-  ^-  @rd
    =.  term  (div:rn (mul:rn term r) (sun:rn n))
    =/  next  (add:rn acc term)
    ?:  |(=(next acc) (gth n 40))  next
    $(acc next, n +(n))
  =/  shift=@sd  (to-sd k)
  =/  bits=@sd  (sum:si (sun:si (cut 0 [52 11] series)) shift)
  ?>  &((syn:si bits) (gth (abs:si bits) 0) (lth (abs:si bits) 0x7ff))
  (con (cut 0 [0 52] series) (lsh [0 52] (abs:si bits)))
::
++  pow-rd
  ::  x^y for x > 0
  ::
  |=  [x=@rd y=@rd]
  ^-  @rd
  (exp-rd (mul:rn y (ln-rd x)))
::
++  digits
  |=  a=@ud
  ^-  @ud
  ?:  (lth a 10)  1
  +($(a (div a 10)))
::
++  js-length
  ::  String(x).length in JavaScript
  ::
  |=  x=@rd
  ^-  @ud
  =/  d  (drg:rn x)
  ?>  ?=(%d -.d)
  ?:  =(0 a.d)  1
  =/  sign  ?:(s.d 0 1)
  =/  k  (digits a.d)
  =/  n=@sd  (sum:si (sun:si k) e.d)
  =/  len=@ud
    ?:  &((syn:si n) (lte (abs:si n) 21) (gte (abs:si n) k))
      (abs:si n)
    ?:  &((syn:si n) !=(--0 n) (lte (abs:si n) 21))  +(k)
    ?:  &(!=(-1 (cmp:si (sum:si n --5) --0)) !=(--1 (cmp:si n --0)))
      (add (add 2 k) (abs:si n))
    =/  ex  (abs:si (dif:si n --1))
    :(add k ?:((gth k 1) 1 0) 2 (digits ex))
  (add sign len)
::
++  to-precision
  ::  +x.toPrecision(12), or ~ where JavaScript writes it with e+
  ::
  |=  x=@rd
  ^-  (unit @rd)
  =/  d  (drg:rn x)
  ?>  ?=(%d -.d)
  =/  k  (digits a.d)
  =/  n=@sd  (sum:si (sun:si k) e.d)
  ?:  &((syn:si n) (gth (abs:si n) 12))  ~
  ?:  (lte k 12)  `x
  =/  drop  (pow 10 (sub k 12))
  =/  a  (div a.d drop)
  =?  a  (gte (mul 2 (mod a.d drop)) drop)  +(a)
  `(grd:rn [%d s.d (sum:si e.d (sun:si (sub k 12))) a])
::
++  increment
  ::  Lib.increment: x + delta, in integer steps for small deltas, and
  ::  rounded to 12 digits where that looks like a rounding error
  ::
  |=  [x=@rd delta=@rd]
  ^-  @rd
  ?:  (equ:rn delta .~0)  x
  =/  scale  (div:rn .~1 (abs-rd delta))
  =/  new=@rd
    ?.  (gth:rn scale .~1)  (add:rn x delta)
    (div:rn (add:rn (mul:rn scale x) (mul:rn scale delta)) scale)
  =/  len  (js-length new)
  ?.  (gth len 16)  new
  ?.  (gte len (add (js-length x) (js-length delta)))  new
  (fall (to-precision new) new)
::
++  round-up
  ::  Lib.roundUp: the first of `arr` at or above `val` (below it when
  ::  `rev`), by plotly's binary search
  ::
  |=  [val=@rd arr=(list @rd) rev=?]
  ^-  @rd
  =/  low  0
  =/  high  (dec (lent arr))
  =/  c  0
  |-  ^-  @rd
  ?.  &((lth low high) (lth c 100))  (snag low arr)
  =/  mid  ?:(rev (div +((add low high)) 2) (div (add low high) 2))
  ?:  (lte:rn (snag mid arr) val)
    $(low ?:(rev mid +(mid)), c +(c))
  $(high ?:(rev (dec mid) mid), c +(c))
::
++  sort-rd
  ::  ascending; doubles sorted as integer keys, which order the same
  ::  (negatives inverted), as comparing through +rn is slow
  ::
  |=  xs=(list @rd)
  ^-  (list @rd)
  =/  sign  0x8000.0000.0000.0000
  =/  ones  0xffff.ffff.ffff.ffff
  =/  key  |=(x=@rd ^-(@ ?:(=(0 (dis x sign)) (con x sign) (mix x ones))))
  =/  back  |=(k=@ ^-(@rd ?.(=(0 (dis k sign)) (mix k sign) (mix k ones))))
  (turn (sort (turn xs key) lth) back)
::
++  distinct
  ::  Lib.distinctVals: sorted values a rounding error apart, and the
  ::  least difference between them
  ::
  |=  xs=(list @rd)
  ^-  [vals=(list @rd) min-diff=@rd]
  =/  vals  (sort-rd xs)
  ?~  vals  [~ .~1]
  =/  last  (dec (lent vals))
  =/  spread  (sub:rn (rear vals) i.vals)
  =/  min-diff  ?:((equ:rn spread .~0) .~1 spread)
  =/  err  (div:rn (div:rn min-diff (sun:rn (max 1 last))) .~10000)
  =/  out=(list @rd)  ~[i.vals]
  =/  pre  i.vals
  =/  rest  t.vals
  |-  ^-  [vals=(list @rd) min-diff=@rd]
  ?~  rest  [(flop out) min-diff]
  =/  diff  (sub:rn i.rest pre)
  ?.  (gth:rn diff err)  $(rest t.rest)
  $(rest t.rest, out [i.rest out], pre i.rest, min-diff (min-rd min-diff diff))
::
++  interp
  ::  Lib.interp: the n-th quantile of sorted values
  ::
  |=  [arr=(list @rd) q=@rd]
  ^-  @rd
  =/  len  (lent arr)
  =/  n  (sub:rn (mul:rn q (sun:rn len)) .~0.5)
  ?:  (lth:rn n .~0)  (snag 0 arr)
  ?:  (gth:rn n (sun:rn (dec len)))  (rear arr)
  =/  frac  (js-mod n .~1)
  =/  hi  (snag (to-ud (ceil n)) arr)
  =/  lo  (snag (to-ud (floor n)) arr)
  (add:rn (mul:rn frac hi) (mul:rn (sub:rn .~1 frac) lo))
::
++  find-bin
  ::  Lib.findBin for uniform bins, ~ outside them
  ::
  |=  [v=@rd start=@rd size=@rd count=@ud]
  ^-  (unit @ud)
  =/  n  (floor (add:rn (div:rn (sub:rn v start) size) .~1e-9))
  ?:  (lth:rn n .~0)  ~
  =/  i  (to-ud n)
  ?.((lth i count) ~ `i)
::
++  find-edge
  ::  Lib.findBin for ascending edges: the last edge at or below v
  ::
  |=  [v=@rd edges=(list @rd)]
  ^-  @sd
  =/  len  (lent edges)
  =/  size
    ?.  (gth len 1)  .~1
    (div:rn (sub:rn (rear edges) (snag 0 edges)) (sun:rn (dec len)))
  =/  w  (add:rn v (mul:rn size .~1e-9))
  =/  lo  0
  =/  hi  len
  =/  c  0
  |-  ^-  @sd
  ?.  &((lth lo hi) (lth c 100))  (dif:si (sun:si lo) --1)
  =/  mid  (div (add lo hi) 2)
  ?:  (lte:rn (snag mid edges) w)
    $(lo +(mid), c +(c))
  $(hi mid, c +(c))
::
+|  %bins
::
++  auto-ticks
  ::  Axes.autoTicks on a linear axis: a round tick near `rough`
  ::
  |=  rough=@rd
  ^-  @rd
  =/  base  (pow10 (floor-log10 rough))
  =/  d  (mul:rn base (round-up (div:rn rough base) ~[.~2 .~5 .~10] |))
  ?:((equ:rn d .~0) .~1 d)
::
++  auto-bin
  ::  Axes.autoBin on a linear axis: nice bins over the data
  ::
  |=  [data=(list @rd) nbins=@ud is2d=? size=(unit @rd)]
  ^-  bin-spec:plot
  =/  lo  (least data)
  =/  hi  (most data)
  =/  dtick=@rd
    ?^  size  ?:((gth:rn u.size .~0) u.size .~1)
    ?.  =(0 nbins)
      (auto-ticks (div:rn (sub:rn hi lo) (sun:rn nbins)))
    =/  dv  (distinct data)
    =/  msexp  (pow10 (floor-log10 min-diff.dv))
    =/  steps  ~[.~0.9 .~1.9 .~4.9 .~9.9]
    =/  least
      (mul:rn msexp (round-up (div:rn min-diff.dv msexp) steps &))
    =/  n  (sun:rn (lent data))
    =/  sd  (stdev data n (mean data))
    =/  spread  (div:rn (mul:rn .~2 sd) (pow-rd n ?:(is2d .~0.25 .~0.4)))
    (auto-ticks (max-rd least spread))
  ::  Axes.tickFirst, tick0 0, the range padded by 1e-4 of itself
  =/  r0  (sub:rn lo (mul:rn (sub:rn hi lo) .~0.0001))
  =/  first  (mul:rn (ceil (div:rn r0 dtick)) dtick)
  =/  start  (shift-bins (increment first (neg dtick)) data dtick lo)
  =/  count  (floor (div:rn (sub:rn hi start) dtick))
  =/  end  (add:rn start (mul:rn (add:rn .~1 count) dtick))
  [start end dtick (sub:rn hi lo)]
::
++  shift-bins
  ::  autoShiftNumericBins: off the integers, or half a bin when many
  ::  values sit on bin edges
  ::
  |=  [start=@rd data=(list @rd) dtick=@rd lo=@rd]
  ^-  @rd
  =/  near
    |=  v=@rd
    ^-  ?
    =/  at  (div:rn (mul:rn (sub:rn v start) .~100) dtick)
    (lth:rn (js-mod (add:rn .~1 at) .~100) .~2)
  =/  half  (div:rn dtick .~2)
  =/  count  (lent data)
  ::  counted only as far as plotly's branches use them
  ?:  (levy data integral)
    ?:  (lth:rn dtick .~1)  (sub:rn lo (mul:rn .~0.5 dtick))
    =/  s  (sub:rn start .~0.5)
    ?.((lth:rn (add:rn s dtick) lo) s (add:rn s dtick))
  =/  mids  (lent (skim data |=(v=@rd (near (add:rn v half)))))
  =/  tenth  (mul:rn (sun:rn count) .~0.1)
  ?.  (lth:rn (sun:rn mids) tenth)  start
  ?.  ?|  (near lo)
          (near (most data))
          =/  edges  (lent (skim data near))
          (gth:rn (sun:rn edges) (mul:rn (sun:rn count) .~0.3))
      ==
    start
  ?:((lth:rn (add:rn start half) lo) (add:rn start half) (sub:rn start half))
::
++  edges
  ::  the bin edges plotly walks from start to end
  ::
  |=  s=bin-spec:plot
  ^-  (list @rd)
  =/  stop
    (add:rn end.s (div:rn (sub:rn start.s (increment start.s size.s)) .~1e6))
  =/  i  start.s
  =/  out=(list @rd)  ~
  |-  ^-  (list @rd)
  ?.  &((lth:rn i stop) (lth (lent out) 1.000.000))  (flop [i out])
  =/  i2  (increment i size.s)
  ?.  (gth:rn i2 i)  (flop [i i out])
  $(i i2, out [i out])
::
+|  %attributes
::
++  attr
  ::  the last attribute `tag` of an untyped list
  ::
  |=  [tag=@tas attrs=(list *)]
  ^-  (unit *)
  =/  hits  (skim attrs |=(a=* &(?=([@ *] a) =(tag -.a))))
  ?~(hits ~ `+:(rear hits))
::
++  flag
  |=  [tag=@tas attrs=(list *)]
  ^-  (unit ?)
  (bind (attr tag attrs) |=(a=* ;;(? a)))
::
++  term-of
  |=  [tag=@tas attrs=(list *)]
  ^-  (unit @tas)
  (bind (attr tag attrs) |=(a=* ;;(@tas a)))
::
++  axis-of
  |=  [tag=@tas attrs=(list *)]
  ^-  @ud
  (fall (bind (attr tag attrs) |=(a=* ;;(@ud a))) 1)
::
++  numbers
  ::  numeric data as doubles; ~ for any other data or a non-finite
  ::
  |=  d=*
  ^-  (unit (list @rd))
  =/  got=(unit (list @rd))
    ?+  d  ~
      [%rd *]  `;;((list @rd) +.d)
      [%sd *]  `(turn ;;((list @sd) +.d) san:rn)
    ==
  ?~  got  ~
  ?.((levy u.got finite) ~ got)
::
++  number
  ::  a bin bound: a number val, or ~
  ::
  |=  v=*
  ^-  (unit @rd)
  ?.  ?=([%n @] v)  ~
  =/  x  ;;(@rd +.v)
  ?.((finite x) ~ `x)
::
++  without
  |=  [tags=(list @tas) attrs=(list *)]
  ^-  (list *)
  %+  skip  attrs
  |=(a=* &(?=([@ *] a) ?=(^ (find ~[-.a] tags))))
::
++  retype
  ::  one mold's attributes as another's, matched by plotly key and
  ::  kind; the rest are dropped
  ::
  |=  [tab=_tables:pj from=@tas to=@tas attrs=(list *)]
  ^-  (list *)
  =/  src  (~(got by molds.tab) from)
  =/  dst  (~(got by keys.tab) to)
  %+  murn  attrs
  |=  a=*
  ^-  (unit *)
  ?.  ?=([@ *] a)  ~
  ?:  =(%raw -.a)  `a
  =/  row  (~(get by src) -.a)
  ?~  row  ~
  =/  hit  (~(get by dst) key.u.row)
  ?~  hit  ~
  ?.  =(kind.u.hit kind.u.row)  ~
  `[tag.u.hit +.a]
::
++  layout-axis
  ::  the attributes of layout axis `letter` n, merged in order
  ::
  |=  [lay=layout:plot letter=?(%x %y) n=@ud]
  ^-  (list *)
  =/  tag  ?:(=(%x letter) %x-axis %y-axis)
  %-  zing
  %+  murn  `(list *)`lay
  |=  a=*
  ^-  (unit (list *))
  ?.  ?=([@ @ *] a)  ~
  ?.  &(=(tag -.a) =(n +<.a))  ~
  `;;((list *) +>.a)
::
++  linear-axis
  ::  whether the layout leaves the axis linear (or to its data)
  ::
  |=  [lay=layout:plot letter=?(%x %y) n=@ud]
  ^-  ?
  =/  type  (term-of %type (layout-axis lay letter n))
  |(?=(~ type) ?=([~ ?(%linear %auto %'-')] type))
::
+|  %histogram
::
++  histograms
  ::  1D histograms as bars. Under bar modes other than overlay, the
  ::  histograms of a subplot and direction share bins, as plotly's
  ::  bin groups do; under overlay each bins alone.
  ::
  |=  [tab=_tables:pj c=chart:plot]
  ^-  chart:plot
  =/  ts=(list trace:plot)  traces.c
  =/  mode  (fall (term-of %bar-mode `(list *)`layout.c) %group)
  =/  hists=(list @ud)
    %+  skim  (gulf 0 (dec (max 1 (lent ts))))
    |=  i=@ud
    ?.  (lth i (lent ts))  |
    =/  t=trace:plot  (snag i ts)
    &(?=(%histogram -.t) !=(`%.n (flag %visible +.t)))
  ?~  hists  c
  =/  key
    |=  i=@ud
    ^-  [@ud @ud @tas]
    =/  a=(list *)  +:(snag i ts)
    :+  (axis-of %x-axis a)
      (axis-of %y-axis a)
    (fall (term-of %orientation a) %v)
  =/  groups=(list (list @ud))
    ?:  =(%overlay mode)  (turn `(list @ud)`hists |=(i=@ud ~[i]))
    =/  keys  (turn `(list @ud)`hists key)
    =/  uniq  ~(tap in (silt keys))
    %+  turn  (sort uniq aor)
    |=  k=[@ud @ud @tas]
    (skim `(list @ud)`hists |=(i=@ud =(k (key i))))
  =/  done=(map @ud trace:plot)
    %+  roll  groups
    |=  [g=(list @ud) acc=(map @ud trace:plot)]
    ^-  (map @ud trace:plot)
    =/  got  (mule |.((bin-group tab c g mode)))
    ?:  ?=(%| -.got)  acc
    (~(gas by acc) p.got)
  ?:  =(~ done)  c
  =/  out=(list trace:plot)
    %+  turn  (gulf 0 (dec (lent ts)))
    |=(i=@ud (fall (~(get by done) i) (snag i ts)))
  =.  traces.c  out
  (gapless c done mode)
::
++  bin-group
  ::  one bin group's traces as bars
  ::
  |=  [tab=_tables:pj c=chart:plot g=(list @ud) mode=@tas]
  ^-  (list [@ud trace:plot])
  =/  attrs=(list (list *))  (turn g |=(i=@ud `(list *)`+:(snag i traces.c)))
  =/  first=(list *)  ?~(attrs !! i.attrs)
  =/  o  (fall (term-of %orientation first) %v)
  =/  main=?(%x %y)  ?:(=(%v o) %x %y)
  =/  bins-tag  ?:(=(%x main) %x-bins %y-bins)
  =/  nbins-tag  ?:(=(%x main) %n-bins-x %n-bins-y)
  ?>  (linear-axis layout.c main (axis-of ?:(=(%x main) %x-axis %y-axis) first))
  ?<  (lien attrs |=(a=(list *) ?=(^ (attr %bin-group a))))
  =/  aligned  |=(a=(list *) ?=(^ (attr %alignment-group a)))
  ?<  &(=(%group mode) (lien attrs aligned))
  =/  datas=(list (list @rd))
    (turn attrs |=(a=(list *) (need (numbers (need (attr main a))))))
  ?>  (levy datas |=(d=(list @rd) ?=(^ d)))
  ::  bin options: the first trace's that sets each
  =/  bins=(list (list *))
    (turn attrs |=(a=(list *) ;;((list *) (fall (attr bins-tag a) ~))))
  =/  found
    |=  tag=@tas
    ^-  (unit @rd)
    =/  bound  |=(v=* (need (number v)))
    =/  hits  (murn bins |=(b=(list *) (bind (attr tag b) bound)))
    ?~(hits ~ `i.hits)
  =/  size  (found %size)
  =/  start  (found %start)
  =/  end  (found %end)
  ?<  &((gth (lent g) 1) |(?=(^ start) ?=(^ end)))
  =/  nbins=@ud
    =/  count  |=(v=* ;;(@ud v))
    =/  hits  (murn attrs |=(a=(list *) (bind (attr nbins-tag a) count)))
    ?~(hits 0 i.hits)
  =/  all=(list @rd)  (zing datas)
  =/  auto  (auto-bin all nbins | size)
  ?<  &(=(%overlay mode) =(.~0 span.auto) ?=(~ size))
  ::  the last trace's cumulative setting moves the edge it excludes
  =/  cum=(list *)  ;;((list *) (fall (attr %cumulative (rear attrs)) ~))
  =?  auto  ?&  =(`& (flag %enabled cum))
                !=(`%include (term-of %currentbin cum))
            ==
    ?:  =(`%decreasing (term-of %direction cum))
      auto(start (increment start.auto (neg size.auto)))
    auto(end (increment end.auto size.auto))
  =/  s=bin-spec:plot
    :^  (fall start start.auto)  (fall end end.auto)  size.auto  span.auto
  =/  tr=(list [@ud (list *) (list @rd)])
    (fuse-3 g attrs datas)
  %+  turn  tr
  |=  [i=@ud a=(list *) d=(list @rd)]
  [i (histogram-bars tab s a d main)]
::
++  fuse-3
  |=  [a=(list @ud) b=(list (list *)) c=(list (list @rd))]
  ^-  (list [@ud (list *) (list @rd)])
  ?~  a  ~
  ?>  &(?=(^ b) ?=(^ c))
  [[i.a i.b i.c] $(a t.a, b t.b, c t.c)]
::
++  histogram-bars
  ::  histogram calc: bin, aggregate, normalize, accumulate, then trim
  ::  the empty end bins; the bars that remain
  ::
  |=  $:  tab=_tables:pj
          s=bin-spec:plot
          a=(list *)
          data=(list @rd)
          main=?(%x %y)
      ==
  ^-  trace:plot
  =/  counter=?(%x %y)  ?:(=(%x main) %y %x)
  =/  func
    ;;(?(%count %sum %avg %min %max) (fall (term-of %hist-func a) %count))
  =/  norm  (fall (term-of %hist-norm a) %none)
  =/  cum=(list *)  ;;((list *) (fall (attr %cumulative a) ~))
  =/  cumulative  =(`& (flag %enabled cum))
  =?  norm  &(cumulative ?=(%density norm))  %none
  =?  norm  &(cumulative ?=(%probability-density norm))  %probability
  =/  values=(unit (list @rd))
    ?:  =(%count func)  ~
    =/  got  (attr counter a)
    ?~  got  ~
    `(need (numbers u.got))
  =?  func  ?=(~ values)  %count
  =/  es=(list @rd)  (edges s)
  =/  nb  (dec (lent es))
  =/  init=(unit @rd)  ?:(?=(?(%min %max) func) ~ `.~0)
  =|  total=@rd
  ::  bins by index while binning, a list after
  =|  bins=(map @ud @rd)
  =|  tally=(map @ud @ud)
  ?>  |(?=(~ values) (gte (lent u.values) (lent data)))
  =/  vrest=(list @rd)  (fall values ~)
  =/  rest  data
  =^  [sizes=(list (unit @rd)) counts=(list @ud)]  total
    |-  ^-  [[(list (unit @rd)) (list @ud)] @rd]
    ?~  rest
      =/  ks  (gulf 0 (dec nb))
      :_  total
      :-  (turn ks |=(k=@ud =/(got (~(get by bins) k) ?^(got got init))))
      (turn ks |=(k=@ud (~(gut by tally) k 0)))
    =/  n  (find-bin i.rest start.s size.s nb)
    =/  v  ?~(vrest .~1 i.vrest)
    =/  vnext=(list @rd)  ?~(vrest ~ t.vrest)
    ?~  n  $(rest t.rest, vrest vnext)
    =/  old=(unit @rd)
      =/  got  (~(get by bins) u.n)
      ?^(got got init)
    =/  [delta=@rd new=(unit @rd)]
      ?-  func
        %count  [.~1 `(add:rn (need old) .~1)]
        %sum    [v `(add:rn (need old) v)]
        %avg    [.~0 `(add:rn (need old) v)]
        %min
          ?~  old  [v `v]
          ?.((gth:rn u.old v) [.~0 old] [(sub:rn v u.old) `v])
        %max
          ?~  old  [v `v]
          ?.((lth:rn u.old v) [.~0 old] [(sub:rn v u.old) `v])
      ==
    =?  bins  ?=(^ new)  (~(put by bins) u.n u.new)
    =?  tally  ?=(%avg func)  (~(put by tally) u.n +((~(gut by tally) u.n 0)))
    $(rest t.rest, vrest vnext, total (add:rn total delta))
  ::  average, normalize, accumulate
  =?  sizes  ?=(%avg func)
    =/  pairs=(list [(unit @rd) @ud])  (zip sizes counts)
    %+  turn  pairs
    |=  [s=(unit @rd) n=@ud]
    ^-  (unit @rd)
    ?:(=(0 n) ~ `(div:rn (need s) (sun:rn n)))
  =?  total  ?=(%avg func)
    =/  vals=(list @rd)  (murn sizes same)
    (sum vals)
  =/  inc=(list @rd)
    %+  turn  (gulf 0 (dec nb))
    |=(k=@ud (div:rn .~1 (sub:rn (snag +(k) es) (snag k es))))
  =/  scale
    |=  [f=$-([@rd @rd] @rd) xs=(list (unit @rd))]
    ^-  (list (unit @rd))
    =/  pairs=(list [(unit @rd) @rd])  (zip xs inc)
    %+  turn  pairs
    |=  [x=(unit @rd) k=@rd]
    ^-  (unit @rd)
    (bind x |=(y=@rd (f y k)))
  =?  sizes  ?=(%percent norm)
    =/  f  (div:rn .~100 total)
    (scale |=([y=@rd @rd] (mul:rn y f)) sizes)
  =?  sizes  ?=(%probability norm)
    (scale |=([y=@rd @rd] (div:rn y total)) sizes)
  =?  sizes  ?=(%density norm)
    (scale |=([y=@rd k=@rd] (mul:rn y (mul:rn k .~1))) sizes)
  =?  sizes  ?=(%probability-density norm)
    (scale |=([y=@rd k=@rd] (mul:rn y (div:rn k total))) sizes)
  =?  sizes  cumulative
    (accumulate sizes cum)
  ::  bars from the first to the last bin with a truthy size
  =/  truthy  |=(x=(unit @rd) &(?=(^ x) !(equ:rn u.x .~0)))
  =/  lo=@ud  (fall (find-index sizes truthy) 0)
  =/  hi=@ud
    =/  back  (find-index (flop sizes) truthy)
    ?~(back (dec nb) (sub (dec nb) u.back))
  =?  hi  (lth hi lo)  (dec nb)
  =/  kept=(list [p=@rd s=@rd lo=@rd hi=@rd])
    %+  murn  (gulf lo hi)
    |=  k=@ud
    =/  y  (snag k sizes)
    ?~  y  ~
    =/  e0  (snag k es)
    =/  e1  (snag +(k) es)
    `[(div:rn (add:rn e0 e1) .~2) u.y e0 e1]
  =/  ps  (turn kept |=([p=@rd *] p))
  =/  ss  (turn kept |=([@rd s=@rd *] s))
  =/  own=(list *)
    =/  pos=data:plot  [%rd ps]
    =/  val=data:plot  [%rd ss]
    =/  span=data:plot
      [%rd2 (turn kept |=([@rd @rd l=@rd h=@rd] ~[l h]))]
    =/  axes=(list *)
      ?:(=(%x main) ~[[%x pos] [%y val]] ~[[%y pos] [%x val]])
    =/  hover=(list *)
      ?:  ?|  ?=(^ (attr %hover-template a))
              ?=(^ (attr %hover-text a))
              ?=(^ (attr %hover-info a))
          ==
        ~
      =/  v  ?:(=(%x main) '%{y}' '%{x}')
      =/  range  '%{customdata[0]} – %{customdata[1]}<br>'
      ~[[%custom-data span] [%hover-template %one (cat 3 range v)]]
    =/  width=(list *)
      ?.  ?=([* ~] kept)  ~
      =/  w  (sub:rn (increment p.i.kept size.s) p.i.kept)
      ~[[%width %all ~[w]]]
    ;:(weld axes hover width)
  =/  tags=(list @tas)
    :~  %x  %y  %x-bins  %y-bins  %n-bins-x  %n-bins-y  %hist-func
        %hist-norm  %cumulative  %auto-bin-x  %auto-bin-y  %bin-group
    ==
  =/  kept-attrs  (retype tab %histogram %bar (without tags a))
  ;;(trace:plot [%bar (weld kept-attrs own)])
::
++  put-at
  |=  [xs=(list (unit @rd)) n=@ud v=(unit @rd)]
  ^-  (list (unit @rd))
  (snap xs n v)
::
++  put-row
  |=  [xs=(list (list (unit @rd))) n=@ud v=(list (unit @rd))]
  ^-  (list (list (unit @rd)))
  (snap xs n v)
::
++  zip
  ::  pairs of two lists' items, as far as the shorter goes
  ::
  |*  [a=(list) b=(list)]
  =>  .(a (homo a), b (homo b))
  ^-  (list [_?>(?=(^ a) i.a) _?>(?=(^ b) i.b)])
  |-
  ?~  a  ~
  ?~  b  ~
  [[i.a i.b] $(a t.a, b t.b)]
::
++  find-index
  |=  [xs=(list (unit @rd)) f=$-((unit @rd) ?)]
  ^-  (unit @ud)
  =/  i  0
  |-  ^-  (unit @ud)
  ?~  xs  ~
  ?:  (f i.xs)  `i
  $(xs t.xs, i +(i))
::
++  accumulate
  ::  the cdf of plotly's histogram calc
  ::
  |=  [xs=(list (unit @rd)) cum=(list *)]
  ^-  (list (unit @rd))
  =/  down=?  =(`%decreasing (term-of %direction cum))
  =/  bin  (fall (term-of %currentbin cum) %include)
  =/  vs=(list @rd)  (turn xs |=(x=(unit @rd) (fall x .~0)))
  =?  vs  down  (flop vs)
  =/  out=(list @rd)
    ?:  =(%half bin)
      ?~  vs  ~
      =/  prev  i.vs
      =/  acc=(list @rd)  ~[(div:rn i.vs .~2)]
      =/  rest  t.vs
      |-  ^-  (list @rd)
      ?~  rest  (flop acc)
      =/  v  i.rest
      =/  next  (add:rn prev (div:rn v .~2))
      $(rest t.rest, acc [next acc], prev (add:rn prev v))
    =/  run=(list @rd)
      =|  acc=(list @rd)
      =/  last  .~0
      =/  rest  vs
      =/  first  &
      |-  ^-  (list @rd)
      ?~  rest  (flop acc)
      =/  next  ?:(first i.rest (add:rn i.rest last))
      $(rest t.rest, acc [next acc], last next, first |)
    ?.  =(%exclude bin)  run
    ?:  =(~ run)  ~
    [.~0 (snip run)]
  =?  out  down  (flop out)
  (turn out some)
::
++  gapless
  ::  bar gap 0, as plotly gives histograms on a numeric axis, unless
  ::  the layout sets one or grouped bars share a subplot
  ::
  |=  [c=chart:plot done=(map @ud trace:plot) mode=@tas]
  ^-  chart:plot
  ?^  (attr %bar-gap `(list *)`layout.c)  c
  =/  bars
    %+  murn  traces.c
    |=  t=trace:plot
    ?.  ?=(?(%bar %histogram %funnel %waterfall) -.t)  ~
    `[(axis-of %x-axis +.t) (axis-of %y-axis +.t)]
  =/  shared  !=((lent bars) ~(wyt in (silt bars)))
  ?:  &(=(%group mode) shared)  c
  c(layout (snoc layout.c [%bar-gap .~0]))
::
+|  %histogram-2d
::
++  histogram-2d
  ::  a 2D histogram as a heatmap, or a 2D contour histogram as a
  ::  contour, of its bins
  ::
  |=  [[tab=_tables:pj lay=layout:plot] t=trace:plot]
  ^-  (unit trace:plot)
  ?.  ?=(?(%histogram-2d %histogram-2d-contour) -.t)  ~
  =/  a=(list *)  +.t
  ?>  (linear-axis lay %x (axis-of %x-axis a))
  ?>  (linear-axis lay %y (axis-of %y-axis a))
  =/  contour  ?=(%histogram-2d-contour -.t)
  ?<  ?|  ?=(^ (attr %bin-group a))
          ?=(^ (attr %x-bin-group a))
          ?=(^ (attr %y-bin-group a))
      ==
  =/  x-all=(list @rd)  (need (numbers (need (attr %x a))))
  =/  y-all=(list @rd)  (need (numbers (need (attr %y a))))
  ?:  |(=(~ x-all) =(~ y-all))  !!
  =/  len  (min (lent x-all) (lent y-all))
  =/  xs=(list @rd)  (scag len x-all)
  =/  ys=(list @rd)  (scag len y-all)
  =/  func
    ;;(?(%count %sum %avg %min %max) (fall (term-of %hist-func a) %count))
  =/  norm  (fall (term-of %hist-norm a) %none)
  =/  zs=(unit (list @rd))
    ?:  =(%count func)  ~
    =/  got  (attr %z a)
    ?~  got  ~
    `(need (numbers u.got))
  ?<  &(?=(~ zs) !=(%count func) ?=(^ (attr %marker a)))
  =?  func  ?=(~ zs)  %count
  =/  xs-spec  (axis-spec a %x xs contour)
  =/  ys-spec  (axis-spec a %y ys contour)
  =/  xe  (edges xs-spec)
  =/  ye  (edges ys-spec)
  =/  nx  (dec (lent xe))
  =/  ny  (dec (lent ye))
  =/  dx  (div:rn (sub:rn (rear xe) start.xs-spec) (sun:rn nx))
  =/  dy  (div:rn (sub:rn (rear ye) start.ys-spec) (sun:rn ny))
  =/  init=(unit @rd)  ?:(?=(?(%min %max) func) ~ `.~0)
  =/  z=(list (list (unit @rd)))  (reap ny (reap nx init))
  =/  counts=(list (list @ud))  (reap ny (reap nx 0))
  =|  total=@rd
  ?>  |(?=(~ zs) (gte (lent u.zs) len))
  =/  pts=(list [@rd @rd])  (zip xs ys)
  =/  zrest=(list @rd)  (fall zs ~)
  |-  ^-  (unit trace:plot)
  ?^  pts
    =/  n  (find-bin -.i.pts start.xs-spec size.xs-spec nx)
    =/  m  (find-bin +.i.pts start.ys-spec size.ys-spec ny)
    =/  v  ?~(zrest .~1 i.zrest)
    =/  znext=(list @rd)  ?~(zrest ~ t.zrest)
    ?:  |(?=(~ n) ?=(~ m))  $(pts t.pts, zrest znext)
    =/  row  (snag u.m z)
    =/  old  (snag u.n row)
    =/  [delta=@rd new=(unit @rd)]
      ?-  func
        %count  [.~1 `(add:rn (need old) .~1)]
        %sum    [v `(add:rn (need old) v)]
        %avg    [.~0 `(add:rn (need old) v)]
        %min
          ?~  old  [v `v]
          ?.((gth:rn u.old v) [.~0 old] [(sub:rn v u.old) `v])
        %max
          ?~  old  [v `v]
          ?.((lth:rn u.old v) [.~0 old] [(sub:rn v u.old) `v])
      ==
    =.  z  (put-row z u.m (put-at row u.n new))
    =?  counts  ?=(%avg func)
      =/  crow  (snag u.m counts)
      (snap counts u.m (snap crow u.n +((snag u.n crow))))
    $(pts t.pts, zrest znext, total (add:rn total delta))
  =?  z  ?=(%avg func)
    =/  rows=(list [(list (unit @rd)) (list @ud)])  (zip z counts)
    %+  turn  rows
    |=  [r=(list (unit @rd)) c=(list @ud)]
    ^-  (list (unit @rd))
    =/  cells=(list [(unit @rd) @ud])  (zip r c)
    %+  turn  cells
    |=  [s=(unit @rd) n=@ud]
    ^-  (unit @rd)
    ?:(=(0 n) ~ `(div:rn (need s) (sun:rn n)))
  =?  total  ?=(%avg func)
    =/  flat=(list (unit @rd))  (zing z)
    =/  vals=(list @rd)  (murn flat same)
    (sum vals)
  =/  xinc  (div:rn .~1 dx)
  =/  yinc  (div:rn .~1 dy)
  =/  cells
    |=  f=$-(@rd @rd)
    ^-  (list (list (unit @rd)))
    %+  turn  z
    |=  r=(list (unit @rd))
    ^-  (list (unit @rd))
    (turn r |=(s=(unit @rd) `(unit @rd)`(bind s f)))
  =?  z  ?=(%percent norm)
    =/  f  (div:rn .~100 total)
    (cells |=(y=@rd (mul:rn y f)))
  =?  z  ?=(%probability norm)  (cells |=(y=@rd (div:rn y total)))
  =?  z  ?=(%density norm)  (cells |=(y=@rd (mul:rn y (mul:rn xinc yinc))))
  =?  z  ?=(%probability-density norm)
    =/  tot  (div:rn total yinc)
    (cells |=(y=@rd (mul:rn y (div:rn xinc tot))))
  =/  zd=data:plot
    =/  flat=(list (unit @rd))  (zing z)
    ?:  (levy flat |=(s=(unit @rd) ?=(^ s)))
      :-  %rd2
      %+  turn  z
      |=  r=(list (unit @rd))
      ^-  (list @rd)
      (turn r |=(s=(unit @rd) `@rd`(need s)))
    :-  %val2
    %+  turn  z
    |=  r=(list (unit @rd))
    ^-  (list val:plot)
    (turn r |=(s=(unit @rd) `val:plot`?~(s [%null ~] [%n u.s])))
  =/  to  ?:(contour %contour %heatmap)
  =/  tags=(list @tas)
    :~  %x  %y  %z  %x-bins  %y-bins  %n-bins-x  %n-bins-y  %hist-func
        %hist-norm  %auto-bin-x  %auto-bin-y  %bin-group  %x-bin-group
        %y-bin-group  %marker
    ==
  =/  kept  (retype tab -.t to (without tags a))
  =/  x0=@rd  (add:rn start.xs-spec (div:rn dx .~2))
  =/  y0=@rd  (add:rn start.ys-spec (div:rn dy .~2))
  =/  own=(list *)
    ~[[%x0 %n x0] [%dx dx] [%y0 %n y0] [%dy dy] [%z zd]]
  `;;(trace:plot [to (weld kept own)])
::
++  axis-spec
  ::  one direction's bins for a 2D histogram, as calcAllAutoBins
  ::  makes them for a trace binned alone
  ::
  |=  [a=(list *) letter=?(%x %y) data=(list @rd) contour=?]
  ^-  bin-spec:plot
  =/  bins=(list *)
    ;;((list *) (fall (attr ?:(=(%x letter) %x-bins %y-bins) a) ~))
  =/  size  (biff (attr %size bins) number)
  =/  start  (biff (attr %start bins) number)
  =/  end  (biff (attr %end bins) number)
  =/  nbins=@ud
    =/  tag  ?:(=(%x letter) %n-bins-x %n-bins-y)
    (fall (bind (attr tag a) |=(v=* ;;(@ud v))) 0)
  =/  auto  (auto-bin data nbins & size)
  =?  auto  &(contour ?=(~ size))
    auto(start (increment start.auto (neg size.auto)))
  =?  auto  &(contour ?=(~ end))
    auto(end (increment end.auto size.auto))
  auto(start (fall start start.auto), end (fall end end.auto))
::
+|  %contour
::
++  contour-levels
  ::  setContours: a contour's or carpet contour's automatic levels,
  ::  sent as start, end and size with autocontour off (contourcarpet
  ::  calc runs the same step on the same z). Left to plotly where its
  ::  colors then differ (heatmap coloring), for constraints, and for z
  ::  that is not a matrix of numbers.
  ::
  |=  t=trace:plot
  ^-  (unit trace:plot)
  ?.  ?=(?(%contour %contour-carpet) -.t)  ~
  =/  a=(list *)  +.t
  =/  cont=(list *)  ;;((list *) (fall (attr %contours a) ~))
  =/  auto  (flag %auto-contour a)
  ?:  =(`%.n auto)  ~
  ?:  ?&  ?=(^ (attr %start cont))
          ?=(^ (attr %end cont))
          !=(`%.y auto)
      ==
    ~
  ?<  =(`%heatmap (term-of %coloring cont))
  ?<  =(`%constraint (term-of %type cont))
  =/  z  (need (attr %z a))
  ?>  ?=([%rd2 *] z)
  =/  vals=(list @rd)  (zing ;;((list (list @rd)) +.z))
  ?>  (levy vals finite)
  =/  num  |=(v=* ;;(@rd v))
  =/  zmin=(unit @rd)  (bind (attr %z-min a) num)
  =/  zmax=(unit @rd)  (bind (attr %z-max a) num)
  =/  zauto  (fall (flag %z-auto a) !&(?=(^ zmin) ?=(^ zmax)))
  =/  lo  ?:(|(zauto ?=(~ zmin)) (least vals) (need zmin))
  =/  hi  ?:(|(zauto ?=(~ zmax)) (most vals) (need zmax))
  =/  count  (fall (bind (attr %n-contours a) |=(v=* ;;(@ud v))) 0)
  =?  count  =(0 count)  15
  =/  size  (auto-ticks (div:rn (sub:rn hi lo) (sun:rn count)))
  ::  Axes.tickFirst over [lo hi], then over the range reversed
  =/  r0  (sub:rn lo (mul:rn (sub:rn hi lo) .~0.0001))
  =/  start  (mul:rn (ceil (div:rn r0 size)) size)
  =/  r1  (sub:rn hi (mul:rn (sub:rn lo hi) .~0.0001))
  =/  end  (mul:rn (floor (div:rn r1 size)) size)
  =?  start  (equ:rn start lo)  (add:rn start size)
  =?  end  (equ:rn end hi)  (sub:rn end size)
  =/  mid  (div:rn (add:rn start end) .~2)
  =?  end  (gth:rn start end)  mid
  =?  start  (gth:rn start end)  mid
  =/  levels=(list *)  ~[[%start start] [%end end] [%size size]]
  =/  own=(list *)
    ~[[%auto-contour |] [%contours (weld cont levels)]]
  =/  kept  (without ~[%auto-contour %contours] a)
  `;;(trace:plot [-.t (weld kept own)])
::
+|  %box
::
++  box
  ::  a box plot as its statistics, one box per distinct position, with
  ::  only the points plotly shows
  ::
  |=  [lay=layout:plot index=@ud t=trace:plot]
  ^-  (unit trace:plot)
  ?.  ?=(%box-plot -.t)  ~
  =/  a=(list *)  +.t
  ?<  ?|  ?=(^ (attr %q1 a))
          ?=(^ (attr %selected-points a))
          ?=([~ %all *] (attr %text a))
          ?=([~ %all *] (attr %hover-text a))
      ==
  ::  defaults as for sample data, which differ from those for stats
  =/  marker=(list *)  ;;((list *) (fall (attr %marker a) ~))
  =/  edge=(list *)  ;;((list *) (fall (attr %line marker) ~))
  =/  suspect
    |(?=(^ (attr %outlier-color marker)) ?=(^ (attr %outlier-color edge)))
  =/  points
    %+  fall  (term-of %box-points a)
    ?:(suspect %suspectedoutliers %outliers)
  ?<  ?=(%false points)
  =/  defaults=(list *)
    ;:  weld
      `(list *)`~[[%box-points points]]
      ?^((attr %box-mean a) ~ `(list *)`~[[%box-mean %false]])
      =/  notch  ?=(^ (attr %notch-width a))
      ?^((attr %notched a) ~ `(list *)`~[[%notched notch]])
    ==
  =/  o  (fall (term-of %orientation a) %v)
  =/  val=?(%x %y)  ?:(=(%v o) %y %x)
  =/  pos=?(%x %y)  ?:(=(%v o) %x %y)
  ?>  (linear-axis lay val (axis-of ?:(=(%x val) %x-axis %y-axis) a))
  ?>  (linear-axis lay pos (axis-of ?:(=(%x pos) %x-axis %y-axis) a))
  =/  vs  (need (numbers (need (attr val a))))
  =/  ps=(unit (list @rd))  (bind (attr pos a) |=(d=* (need (numbers d))))
  =/  groups=(list [p=(unit @rd) vals=(list @rd)])
    ?~  ps  ~[[~ (skim vs finite)]]
    =/  len  (min (lent vs) (lent u.ps))
    =/  dv  (distinct (scag len u.ps))
    =/  half  (div:rn min-diff.dv .~2)
    =/  bounds=(list @rd)
      %+  snoc  (turn vals.dv |=(p=@rd (sub:rn p half)))
      (add:rn (rear vals.dv) half)
    =/  buckets=(list (list @rd))  (reap (lent vals.dv) ~)
    =/  count  (lent vals.dv)
    =/  pairs=(list [@rd @rd])  (zip u.ps vs)
    |-  ^-  (list [p=(unit @rd) vals=(list @rd)])
    ?~  pairs
      =/  found=(list [@rd (list @rd)])  (zip vals.dv buckets)
      %+  murn  found
      |=  [p=@rd b=(list @rd)]
      ^-  (unit [p=(unit @rd) vals=(list @rd)])
      ?~(b ~ `[`p b])
    =/  n  (find-edge -.i.pairs bounds)
    ?.  &((syn:si n) (lth (abs:si n) count))  $(pairs t.pairs)
    =/  k  (abs:si n)
    =/  more=(list @rd)  [+.i.pairs (snag k buckets)]
    $(pairs t.pairs, buckets (snap buckets k more))
  =/  method  (fall (term-of %quartile-method a) %linear)
  =/  multiple=@rd  (fall (bind (attr %sd-multiple a) |=(v=* ;;(@rd v))) .~1)
  ::  plotly reads the points as one list per box only when the first
  ::  box's list is not empty, so a box with points goes first
  =/  rows=(list [p=(unit @rd) s=box-stat:plot pts=(list val:plot)])
    %+  turn  groups
    |=  [p=(unit @rd) v=(list @rd)]
    =/  sorted  (sort-rd v)
    =/  s=box-stat:plot  (box-stats sorted method)
    =/  keep=(list @rd)
      ?:  =(%all points)  sorted
      (skim sorted |=(x=@rd |((lth:rn x lf.s) (gth:rn x uf.s))))
    [p s (turn keep |=(x=@rd `val:plot`[%n x]))]
  =/  first  (find-row rows)
  =?  rows  ?=([~ @ud] first)
    [(snag u.first rows) (oust [u.first 1] rows)]
  =/  col
    |=  f=$-(box-stat:plot @rd)
    ^-  data:plot
    [%rd (turn rows |=([* s=box-stat:plot *] (f s)))]
  =/  where=(list *)
    ?^  ps
      ~[[pos [%rd (turn rows |=([p=(unit @rd) *] (need p)))]]]
    ?^  (attr ?:(=(%x pos) %x0 %y0) a)  ~
    =/  dflt  (cat 3 'trace ' (crip (a-co:co index)))
    =/  name  (fall (bind (attr %name a) |=(n=* ;;(@t n))) dflt)
    ~[[pos [%t ~[name]]]]
  =/  shown=(list *)
    ?~  first  ~
    =/  pts=(list (list val:plot))  (turn rows |=([* * v=(list val:plot)] v))
    ~[[val [%val2 pts]]]
  =/  own=(list *)
    ;:  weld
      where
      shown
      ^-  (list *)
      :~  [%q1 (col |=(s=box-stat:plot q1.s))]
          [%median (col |=(s=box-stat:plot med.s))]
          [%q3 (col |=(s=box-stat:plot q3.s))]
          [%lower-fence (col |=(s=box-stat:plot lf.s))]
          [%upper-fence (col |=(s=box-stat:plot uf.s))]
          [%mean (col |=(s=box-stat:plot mean.s))]
          [%sd (col |=(s=box-stat:plot (mul:rn sd.s multiple)))]
          [%notch-span (col |=(s=box-stat:plot ns.s))]
      ==
    ==
  =/  kept  (without ~[%x %y %box-points] a)
  `;;(trace:plot [%box-plot :(weld kept defaults own)])
::
++  find-row
  ::  the first box with points to show
  ::
  |=  rows=(list [p=(unit @rd) s=box-stat:plot pts=(list val:plot)])
  ^-  (unit @ud)
  =/  i  0
  |-  ^-  (unit @ud)
  ?~  rows  ~
  ?.  =(~ pts.i.rows)  `i
  $(rows t.rows, i +(i))
::
++  box-stats
  ::  box calc for one position's sorted values
  ::
  |=  [v=(list @rd) method=@tas]
  ^-  box-stat:plot
  ?<  =(~ v)
  =/  n  (lent v)
  =/  mu  (mean v)
  =/  sd  (stdev v (sun:rn n) mu)
  =/  med  (interp v .~0.5)
  =/  [q1=@rd q3=@rd]
    ?:  &(=(1 (mod n 2)) ?=(?(%exclusive %inclusive) method))
      =/  h  (div n 2)
      ?:  =(%exclusive method)
        [(interp (scag h v) .~0.5) (interp (slag +(h) v) .~0.5)]
      [(interp (scag +(h) v) .~0.5) (interp (slag h v) .~0.5)]
    [(interp v .~0.25) (interp v .~0.75)]
  =/  lower  (sub:rn (mul:rn .~2.5 q1) (mul:rn .~1.5 q3))
  =/  upper  (sub:rn (mul:rn .~2.5 q3) (mul:rn .~1.5 q1))
  ::  last point below 1.5 IQR, first above: findBin with linelow
  =/  li  (low-index lower v)
  =/  lf  (min-rd q1 (snag (min li (dec n)) v))
  =/  ui  (high-index upper v)
  =/  uf  (max-rd q3 (snag ui v))
  =/  ns  (div:rn (mul:rn .~1.57 (sub:rn q3 q1)) (sqt:rn (sun:rn n)))
  [q1 med q3 lf uf mu sd ns]
::
++  low-index
  ::  Lib.findBin(x, sorted, true): the last value below x, as -1 up
  ::
  |=  [x=@rd v=(list @rd)]
  ^-  @ud
  ::  returned shifted by one: 0 is plotly's -1
  =/  size
    ?.  (gth (lent v) 1)  .~1
    (div:rn (sub:rn (rear v) (snag 0 v)) (sun:rn (dec (lent v))))
  =/  w  (sub:rn x (mul:rn size .~1e-9))
  =/  lo  0
  =/  hi  (lent v)
  |-  ^-  @ud
  ?.  (lth lo hi)  lo
  =/  mid  (div (add lo hi) 2)
  ?:  (lth:rn (snag mid v) w)
    $(lo +(mid))
  $(hi mid)
::
++  high-index
  ::  max(Lib.findBin(x, sorted), 0)
  ::
  |=  [x=@rd v=(list @rd)]
  ^-  @ud
  =/  n  (find-edge x v)
  ?.((syn:si n) 0 (abs:si n))
::
+|  %violin
::
++  violin
  ::  a violin's bandwidth and span, for one position
  ::
  |=  [lay=layout:plot t=trace:plot]
  ^-  (unit trace:plot)
  ?.  ?=(%violin -.t)  ~
  =/  a=(list *)  +.t
  =/  o  (fall (term-of %orientation a) %v)
  =/  val=?(%x %y)  ?:(=(%v o) %y %x)
  =/  pos=?(%x %y)  ?:(=(%v o) %x %y)
  =/  mode  (fall (term-of %span-mode a) %soft)
  ?:  ?=(%manual mode)  ~
  =/  ps=(list @rd)  (fall (bind (attr pos a) |=(d=* (need (numbers d)))) ~)
  =/  p0=(unit @rd)  ?~(ps ~ `i.ps)
  ?>  |(?=(~ p0) (levy ps |=(x=@rd (equ:rn x u.p0))))
  ?>  (linear-axis lay val (axis-of ?:(=(%x val) %x-axis %y-axis) a))
  =/  v  (sort-rd (need (numbers (need (attr val a)))))
  ?<  (lth (lent v) 3)
  =/  method  (fall (term-of %quartile-method a) %linear)
  =/  s  (box-stats v method)
  =/  lo  (snag 0 v)
  =/  hi  (rear v)
  =/  spread  (sub:rn hi lo)
  ?<  (equ:rn spread .~0)
  =/  given  (bind (attr %band-width a) |=(x=* ;;(@rd x)))
  =/  n  (lent v)
  =/  bw=@rd
    ?^  given  (max-rd u.given (div:rn spread .~10000))
    =/  ssd  (stdev v (sun:rn (dec n)) mean.s)
    =/  iqr  (div:rn (sub:rn q3.s q1.s) .~1.349)
    =/  rule
      (mul:rn (mul:rn .~1.059 (min-rd ssd iqr)) (pow-rd (sun:rn n) .~-0.2))
    (max-rd rule (div:rn spread .~100))
  =/  span=[@rd @rd]
    ?:  ?=(%hard mode)  [lo hi]
    [(sub:rn lo (mul:rn .~2 bw)) (add:rn hi (mul:rn .~2 bw))]
  =/  own=(list *)
    :~  [%band-width bw]
        [%span [%n -.span] [%n +.span]]
        [%span-mode %manual]
    ==
  =/  kept  (without ~[%band-width %span %span-mode] a)
  `;;(trace:plot [%violin (weld kept own)])
::
+|  %categories
::
++  category-orders
  ::  each axis ordered by value as an explicit category array
  ::
  |=  c=chart:plot
  ^-  chart:plot
  =/  lay=(list *)  layout.c
  =/  out=(list *)
    %+  turn  lay
    |=  a=*
    ?.  ?=([?(%x-axis %y-axis) @ *] a)  a
    =/  got  (mule |.((order-axis c ?:(=(%x-axis -.a) %x %y) ;;(@ud +<.a))))
    ?:  |(?=(%| -.got) ?=(~ p.got))  a
    [-.a +<.a (weld ;;((list *) +>.a) u.p.got)]
  c(layout ;;(layout:plot out))
::
++  order-axis
  ::  categories of axis `letter` n by their aggregated values, as
  ::  sortAxisCategoriesByValue; ~ to leave the axis alone
  ::
  |=  [c=chart:plot letter=?(%x %y) n=@ud]
  ^-  (unit (list *))
  =/  ax  (layout-axis layout.c letter n)
  =/  order  (term-of %category-order ax)
  ?~  order  ~
  ?>  ?=(?(~ [~ ?(%category %auto %'-')]) (term-of %type ax))
  =/  how=(unit [agg=@tas desc=?])
    ?+  u.order  ~
      %total-ascending              `[%sum |]
      %total-descending             `[%sum &]
      %sum-ascending                `[%sum |]
      %sum-descending               `[%sum &]
      %min-ascending                `[%min |]
      %min-descending               `[%min &]
      %max-ascending                `[%max |]
      %max-descending               `[%max &]
      %mean-ascending               `[%mean |]
      %mean-descending              `[%mean &]
      %geometric-mean-ascending     `[%geo |]
      %geometric-mean-descending    `[%geo &]
      %median-ascending             `[%median |]
      %median-descending            `[%median &]
    ==
  ?~  how  ~
  =/  other=?(%x %y)  ?:(=(%x letter) %y %x)
  =/  tag  ?:(=(%x letter) %x-axis %y-axis)
  =/  on=(list (list *))
    %+  murn  traces.c
    |=  t=trace:plot
    ^-  (unit (list *))
    ?.  =(n (axis-of tag +.t))  ~
    `+.t
  =/  kinds=(list @tas)
    %+  murn  traces.c
    |=  t=trace:plot
    ^-  (unit @tas)
    ?.(=(n (axis-of tag +.t)) ~ `-.t)
  ?>  (levy kinds |=(k=@tas ?=(?(%scatter %bar) k)))
  ?<  (lien on |=(a=(list *) =(`%.n (flag %visible a))))
  ::  categories in order of appearance, each with its values
  =/  pairs=(list [@t @rd])
    %-  zing
    %+  turn  on
    |=  a=(list *)
    ^-  (list [@t @rd])
    =/  cats  ;;([%t (list @t)] (need (attr letter a)))
    =/  vals=(list @rd)  (need (numbers (need (attr other a))))
    =/  keys=(list @t)  +.cats
    (zip keys vals)
  =/  names=(list @t)
    %+  roll  pairs
    |=  [[k=@t *] seen=(list @t)]
    ?^((find ~[k] seen) seen (snoc seen k))
  =/  agg
    |=  k=@t
    ^-  [@t @rd]
    =/  vs=(list @rd)
      (murn pairs |=([j=@t v=@rd] ^-((unit @rd) ?.(=(j k) ~ `v))))
    =/  ws=(list @rd)  vs
    ?<  =(~ vs)
    :-  k
    ?+  agg.u.how  (sum vs)
      %min     (least vs)
      %max     (most vs)
      %mean    (mean vs)
      %geo
        =/  product  (fold-rd vs .~1 mul:rn)
        (pow-rd product (div:rn .~1 (sun:rn (lent vs))))
      %median  (interp (sort ws js-before) .~0.5)
    ==
  =/  ranked=(list [@t @rd])  (turn names agg)
  =/  sorted
    %+  sort  ranked
    |=  [[@t a=@rd] [@t b=@rd]]
    ?:(desc.u.how (gth:rn a b) (lth:rn a b))
  :-  ~
  :~  [%category-order %array]
      [%category-array %t (turn sorted head)]
  ==
::
++  js-before
  ::  JavaScript's default sort order of numbers, as text
  ::
  |=  [a=@rd b=@rd]
  ^-  ?
  =/  x  (js-text a)
  =/  y  (js-text b)
  |-  ^-  ?
  ?~  x  ?=(^ y)
  ?~  y  |
  ?:  =(i.x i.y)  $(x t.x, y t.y)
  (lth i.x i.y)
::
++  js-text
  ::  String(x) for finite x in fixed notation, which median values
  ::  sort by; exponent forms fall back to Hoon's digits
  ::
  |=  x=@rd
  ^-  tape
  =/  d  (drg:rn x)
  ?>  ?=(%d -.d)
  =/  sign  ?:(s.d "" "-")
  ?:  =(0 a.d)  "0"
  =/  ds  (a-co:co a.d)
  =/  k  (lent ds)
  =/  n=@sd  (sum:si (sun:si k) e.d)
  ?:  &((syn:si n) (lte (abs:si n) 21) (gte (abs:si n) k))
    :(weld sign ds (reap (sub (abs:si n) k) '0'))
  ?:  &((syn:si n) !=(--0 n) (lte (abs:si n) 21))
    :(weld sign (scag (abs:si n) ds) "." (slag (abs:si n) ds))
  ?:  &(!=(-1 (cmp:si (sum:si n --5) --0)) !=(--1 (cmp:si n --0)))
    :(weld sign "0." (reap (abs:si n) '0') ds)
  (weld sign ds)
::
+|  %tables
::
++  thresholds
  ::  the least x V8 floors log(x)/LN10 to k or more, k = -30 to 30
  ::
  ^-  (list @)
  :~
    0x39b4.484b.feeb.c285  0x39e9.5a5e.fea6.b2e2  0x3a1f.b0f6.be50.5fc4
    0x3a53.ce9a.36f2.3be1  0x3a88.c240.c4ae.cac8  0x3abe.f2d0.f5da.7da2
    0x3af3.57c2.99a8.8e78  0x3b28.2db3.4012.b205  0x3b5e.3920.1017.5eae
    0x3b92.e3b4.0a0e.9b20  0x3bc7.9ca1.0c92.41d8  0x3bfd.83c9.4fb6.d274
    0x3c32.725d.d1d2.437c  0x3c67.0ef5.4646.d47a  0x3c9c.d2b2.97d8.8984
    0x3cd2.03af.9ee7.560a  0x3d06.849b.86a1.2b7d  0x3d3c.25c2.6849.7657
    0x3d71.9799.812d.e9fc  0x3da5.fd7f.e179.6481  0x3ddb.7cdf.d9d7.bd8f
    0x3e11.2e0b.e826.d67f  0x3e45.798e.e230.8c25  0x3e7a.d7f2.9abc.af37
    0x3eb0.c6f7.a0b5.ed83  0x3ee4.f8b5.88e3.68e0  0x3f1a.36e2.eb1c.4320
    0x3f50.624d.d2f1.a9f7  0x3f84.7ae1.47ae.1476  0x3fb9.9999.9999.9997
    0x3ff0.0000.0000.0000  0x4024.0000.0000.0000  0x4059.0000.0000.0000
    0x408f.4000.0000.0002  0x40c3.8800.0000.0000  0x40f8.69ff.ffff.fffc
    0x412e.8480.0000.0004  0x4163.12cf.ffff.fffa  0x4197.d784.0000.0000
    0x41cd.cd65.0000.000a  0x4202.a05f.1fff.fff9  0x4237.4876.e7ff.fffe
    0x426d.1a94.a200.0007  0x42a2.309c.e540.000a  0x42d6.bcc4.1e8f.fff2
    0x430c.6bf5.2634.0014  0x4341.c379.37e0.8000  0x4376.3457.85d8.9ff1
    0x43ab.c16d.674e.c811  0x43e1.58e4.6091.3cff  0x4415.af1d.78b5.8c30
    0x444b.1ae4.d6e2.ef5f  0x4480.f0cf.064d.d590  0x44b5.2d02.c7e1.4b0f
    0x44ea.7843.79d9.9dc1  0x4520.8b2a.2c28.028d  0x4554.adf4.b732.034c
    0x4589.d971.e4fe.840d  0x45c0.27e7.2f1f.126d  0x45f4.31e0.fae6.d722
    0x4629.3e59.39a0.8d0c
  ==
::
++  powers
  ::  Math.pow(10, k) in V8, k = -30 to 30
  ::
  ^-  (list @)
  :~
    0x39b4.484b.feeb.c2a0  0x39e9.5a5e.fea6.b348  0x3a1f.b0f6.be50.6019
    0x3a53.ce9a.36f2.3c10  0x3a88.c240.c4ae.cb14  0x3abe.f2d0.f5da.7dd9
    0x3af3.57c2.99a8.8ea8  0x3b28.2db3.4012.b252  0x3b5e.3920.1017.5ee6
    0x3b92.e3b4.0a0e.9b50  0x3bc7.9ca1.0c92.4224  0x3bfd.83c9.4fb6.d2ac
    0x3c32.725d.d1d2.43ac  0x3c67.0ef5.4646.d496  0x3c9c.d2b2.97d8.89bc
    0x3cd2.03af.9ee7.5616  0x3d06.849b.86a1.2b9b  0x3d3c.25c2.6849.7682
    0x3d71.9799.812d.ea11  0x3da5.fd7f.e179.6495  0x3ddb.7cdf.d9d7.bdbb
    0x3e11.2e0b.e826.d695  0x3e45.798e.e230.8c3a  0x3e7a.d7f2.9abc.af48
    0x3eb0.c6f7.a0b5.ed8d  0x3ee4.f8b5.88e3.68f0  0x3f1a.36e2.eb1c.432c
    0x3f50.624d.d2f1.a9fc  0x3f84.7ae1.47ae.147b  0x3fb9.9999.9999.999a
    0x3ff0.0000.0000.0000  0x4024.0000.0000.0000  0x4059.0000.0000.0000
    0x408f.4000.0000.0000  0x40c3.8800.0000.0000  0x40f8.6a00.0000.0000
    0x412e.8480.0000.0000  0x4163.12d0.0000.0000  0x4197.d784.0000.0000
    0x41cd.cd65.0000.0000  0x4202.a05f.2000.0000  0x4237.4876.e800.0000
    0x426d.1a94.a200.0000  0x42a2.309c.e540.0000  0x42d6.bcc4.1e90.0000
    0x430c.6bf5.2634.0000  0x4341.c379.37e0.8000  0x4376.3457.85d8.a000
    0x43ab.c16d.674e.c800  0x43e1.58e4.6091.3d00  0x4415.af1d.78b5.8c40
    0x444b.1ae4.d6e2.ef50  0x4480.f0cf.064d.d592  0x44b5.2d02.c7e1.4af6
    0x44ea.7843.79d9.9db4  0x4520.8b2a.2c28.0291  0x4554.adf4.b732.0334
    0x4589.d971.e4fe.8402  0x45c0.27e7.2f1f.1281  0x45f4.31e0.fae6.d722
    0x4629.3e59.39a0.8cea
  ==
--
