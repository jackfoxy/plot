::  plot-composite: Plotly.NET's set-comparison charts
::  (ChartAPI/ChartComposite): Venn and UpSet
::
::    Set arithmetic runs on the ship: each element's membership flags
::    across the sets are counted per region. Layout is fixed: Venn's
::    circles and label positions are F#'s, and UpSet's grid is in data
::    coordinates on three subplots, with plotly drawing the rest. Sets
::    are lists of cords; an element counts once per set. F#'s SetData
::    charts for UpSet are not ported.
::
::  Example:
::    (venn:lib ~[~['a' 'b' 'c'] ~['b' 'c' 'd']] ~['A' 'B'] ~)
::
/-  plot
/+  *plot-map, pj=plot-json
|%
+|  %sets
::
++  tag-labels
  ::  the labels of the sets an element is a member of
  ::
  |=  [mem=(list ?) labels=(list @t)]
  ^-  (list @t)
  ?~  mem  ~
  ?~  labels  ~
  ?:  i.mem
    [i.labels $(mem t.mem, labels t.labels)]
  $(mem t.mem, labels t.labels)
::
++  membership
  ::  each region of the sets: its membership flags, in sets order, how
  ::  many elements have exactly those memberships, and those elements
  ::
  |=  sets=(list (list @t))
  ^-  (list [mem=(list ?) n=@ud items=(set @t)])
  =/  parts=(list (set @t))
    %+  turn  sets
    |=  l=(list @t)
    ^-  (set @t)
    (~(gas in *(set @t)) l)
  =/  union=(set @t)
    %+  roll  parts
    |=  [s=(set @t) u=(set @t)]
    ^-  (set @t)
    (~(uni in u) s)
  =/  items=(list @t)  ~(tap in union)
  =|  counts=(map (list ?) (set @t))
  |-  ^-  (list [mem=(list ?) n=@ud items=(set @t)])
  ?~  items
    %+  turn  ~(tap by counts)
    |=  [m=(list ?) s=(set @t)]
    ^-  [mem=(list ?) n=@ud items=(set @t)]
    [m ~(wyt in s) s]
  =/  mem=(list ?)
    %+  turn  parts
    |=  s=(set @t)
    ^-  ?
    (~(has in s) i.items)
  %=  $
    items   t.items
    counts
    (~(put by counts) mem (~(put in (~(gut by counts) mem *(set @t))) i.items))
  ==
::
+|  %venn
::
++  venn
  ::  Chart.Venn: two or three sets as circles; each region shows its
  ::  element count, and a region of one set shows that set's label too.
  ::  Empty regions are not drawn. `opts` styles the text trace.
  ::
  |=  [sets=(list (list @t)) labels=(list @t) opts=scatter:plot]
  ^-  chart:plot
  ?>  |(=(2 (lent sets)) =(3 (lent sets)))
  ?>  =((lent sets) (lent labels))
  =/  regions=(list [mem=(list ?) n=@ud items=(set @t)])  (membership sets)
  =/  spots=(list [mem=(list ?) x=@rd y=@rd])
    ?:  =(2 (lent sets))
      :~  [~[& |] .~1 .~1]
          [~[| &] .~2.5 .~1]
          [~[& &] .~1.75 .~1]
      ==
    :~  [~[& | |] .~1 .~1]
        [~[| & |] .~2.5 .~1]
        [~[| | &] .~1.75 .~2.25]
        [~[& & |] .~1.75 .~1]
        [~[& | &] .~1.325 .~1.6625]
        [~[| & &] .~2.125 .~1.6625]
        [~[& & &] .~1.75 .~1.45]
    ==
  =/  shown=(list [x=@rd y=@rd text=@t])
    %+  murn  spots
    |=  [mem=(list ?) x=@rd y=@rd]
    ^-  (unit [x=@rd y=@rd text=@t])
    =/  hit  (skim regions |=([m=(list ?) n=@ud *] =(m mem)))
    ?~  hit  ~
    =/  count=@t  (crip (a-co:co n.i.hit))
    =/  only=(list @t)  (tag-labels mem labels)
    =/  text=@t
      ?~  only  count
      ?^  t.only  count
      (rap 3 ~[i.only '<br>' count])
    `[x y text]
  =/  text-trace=scatter:plot
    ;;  scatter:plot
    :~  [%x [%rd (turn shown |=(s=[x=@rd y=@rd text=@t] x.s))]]
        [%y [%rd (turn shown |=(s=[x=@rd y=@rd text=@t] y.s))]]
        [%text [%all (turn shown |=(s=[x=@rd y=@rd text=@t] text.s))]]
        [%mode ~[%text]]
        [%text-font ~[[%size %one .~18]]]
        [%show-legend |]
    ==
  =/  circles=(list [x0=@rd y0=@rd x1=@rd y1=@rd col=color:plot])
    ?:  =(2 (lent sets))
      :~  [.~0 .~0 .~2 .~2 [%name %blue]]
          [.~1.5 .~0 .~3.5 .~2 [%name %red]]
      ==
    :~  [.~0 .~0 .~2 .~2 [%name %blue]]
        [.~1.5 .~0 .~3.5 .~2 [%name %red]]
        [.~0.75 .~1.3 .~2.75 .~3.3 [%name %green]]
    ==
  =/  shapes=(list shape:plot)
    %+  turn  circles
    |=  c=[x0=@rd y0=@rd x1=@rd y1=@rd col=color:plot]
    ^-  shape:plot
    ;;  shape:plot
    :~  [%shape-type %circle]
        [%x0 [%n x0.c]]
        [%y0 [%n y0.c]]
        [%x1 [%n x1.c]]
        [%y1 [%n y1.c]]
        [%xref [%one [%x 1 |]]]
        [%yref [%one [%y 1 |]]]
        [%opacity .~0.3]
        [%fill-color col.c]
        [%line ~[[%color %one col.c]]]
    ==
  =/  lay=layout:plot
    ;;  layout:plot
    :~  [%shapes shapes]
        :+  %x-axis  1
        :~  [%range [[%n .~-0.2] [%n .~3.7]]]
            [%show-grid |]
            [%show-tick-labels %false]
            [%zero-line |]
        ==
        :+  %y-axis  1
        :~  [%range [[%n .~-0.2] [%n .~3.5]]]
            [%show-grid |]
            [%show-tick-labels %false]
            [%zero-line |]
            [%scale-anchor [%x 1 |]]
            [%scale-ratio .~1]
        ==
    ==
  :*  ~[(trace-of %scatter text-trace opts)]
      lay
      ~
      ~
      ~
  ==
::
+|  %upset
::
++  opt
  ::  the value of option `tag`, or dflt; the options are typed by the
  ::  caller, so the value is cast there
  ::
  |=  [opts=(list *) tag=@tas dflt=*]
  ^-  *
  ?~  opts  dflt
  ?:  =(tag -.i.opts)  +.i.opts
  $(opts t.opts)
::
++  upset
  ::  Chart.UpSet: the regions holding at least `min` elements, largest
  ::  first, as columns. Each column's member sets are joined by a line
  ::  in a dot matrix; intersection sizes sit above it and set sizes
  ::  beside it. `set-data` gives one value per element for each set,
  ::  and each chart in `charts` is drawn once per intersection from the
  ::  values of its elements, as F#'s SetData charts are; they stack
  ::  above the intersection sizes, one row each.
  ::
  |=  $:  sets=(list (list @t))
          labels=(list @t)
          set-data=(list (map @t @rd))  ::  one per chart: an element's value
          charts=(list [title=@t fn=$-((list @rd) chart:plot)])
          opts=upset-opts:plot
      ==
  ^-  chart:plot
  ?>  =((lent sets) (lent labels))
  ?>  =((lent charts) (lent set-data))
  =/  tab  tables:pj
  =/  m=@ud  (lent sets)
  =/  min=@ud  ;;(@ud (opt opts %min 5))
  =/  size=@ud  ;;(@ud (opt opts %marker-size 25))
  =/  main=color:plot
    ;;(color:plot (opt opts %main-color [%name %darkblue]))
  =/  second=color:plot
    ;;(color:plot (opt opts %secondary-color [%name %lightblue]))
  =/  dset=[p=@rd q=@rd]
    ;;([p=@rd q=@rd] (opt opts %domain-set [.~0 .~0.2]))
  =/  dint=[p=@rd q=@rd]
    ;;([p=@rd q=@rd] (opt opts %domain-intersection [.~0.3 .~1]))
  =/  inter=(list [mem=(list ?) n=@ud items=(set @t)])
    %+  sort
      %+  skim  (membership sets)
      |=  [mem=(list ?) n=@ud items=(set @t)]
      &((gte n min) ?=(^ (find ~[&] mem)))
    |=  $:  a=[mem=(list ?) n=@ud items=(set @t)]
            b=[mem=(list ?) n=@ud items=(set @t)]
        ==
    (gth n.a n.b)
  ?:  =(~ inter)  ~|('upset: no intersection reaches the minimum size' !!)
  =/  d=@ud  (lent charts)
  =/  rows-n=@rd  (sun:rd (add d 2))
  ::  round to nearest, as Plotly.NET's floats do; :rd truncates
  =/  rn  ~(. rd %n)
  ::  rows, top to bottom: one per chart, then intersection sizes, then
  ::  the dot matrix and set sizes
  =/  row-top=$-(@ud @rd)
    |=(r=@ud (sub:rn .~1 (div:rn (sun:rd r) rows-n)))
  =/  row-bot=$-(@ud @rd)
    |=(r=@ud (sub:rn .~1 (div:rn (sun:rd +(r)) rows-n)))
  =/  cols=(list @ud)  (gulf 0 (dec (lent inter)))
  =/  xs=(list @rd)  (turn cols |=(i=@ud (sun:rd i)))
  =/  ys=(list @rd)  (turn (gulf 0 (dec m)) |=(j=@ud (sun:rd j)))
  =/  counts=(list @rd)
    (turn inter |=(p=[mem=(list ?) n=@ud items=(set @t)] (sun:rd n.p)))
  =/  sizes=(list @rd)
    %+  turn  sets
    |=  l=(list @t)
    ^-  @rd
    (sun:rd ~(wyt in (~(gas in *(set @t)) l)))
  =/  int-bar=trace:plot
    %-  trace-of
    :*  %bar
        :~  [%x [%rd xs]]
            [%y [%rd counts]]
            [%x-axis 1]
            [%y-axis 2]
        ==
        :~  [%marker ~[[%color %one main]]]
            [%show-legend |]
        ==
    ==
  =/  dots=(list trace:plot)
    %-  zing
    %+  turn  cols
    |=  i=@ud
    ^-  (list trace:plot)
    =/  col  (snag i inter)
    =/  x=@rd  (sun:rd i)
    =/  idx=(list @ud)  (gulf 0 (dec m))
    =/  present=(list @rd)
      (murn idx |=(j=@ud ?.((snag j mem.col) ~ `(sun:rd j))))
    =/  absent=(list @rd)
      (murn idx |=(j=@ud ?:((snag j mem.col) ~ `(sun:rd j))))
    :~  %-  trace-of
        :*  %scatter
            ~[[%x [%rd (turn absent |=(j=@rd x))]] [%y [%rd absent]]]
            :~  [%mode ~[%markers]]
                :-  %marker
                ~[[%color %one second] [%size %one (sun:rd (div size 2))]]
                [%x-axis 1]
                [%y-axis 1]
                [%show-legend |]
            ==
        ==
        %-  trace-of
        :*  %scatter
            ~[[%x [%rd (turn present |=(j=@rd x))]] [%y [%rd present]]]
            :~  [%mode ~[%lines %markers]]
                :-  %line
                ~[[%color %one main] [%width %one (div:rn (sun:rd size) .~5)]]
                :-  %marker
                ~[[%color %one main] [%size %one (sun:rd (div size 2))]]
                [%x-axis 1]
                [%y-axis 1]
                [%show-legend |]
            ==
        ==
    ==
  ::  SetData charts: chart k is drawn once per intersection from set k's
  ::  values; its traces are placed in intersection order on the shared
  ::  x axis and on row k
  =/  ks=(list @ud)  ?:(=(0 d) ~ (gulf 0 (dec d)))
  =/  data-traces=(list trace:plot)
    %-  zing
    %+  turn  ks
    |=  k=@ud
    ^-  (list trace:plot)
    =/  c  (snag k charts)
    =/  mp=(map @t @rd)  (snag k set-data)
    =/  vals-of=(list chart:plot)
      %+  turn  inter
      |=  p=[mem=(list ?) n=@ud items=(set @t)]
      ^-  chart:plot
      =/  vals=(list @rd)
        (turn ~(tap in items.p) |=(e=@t (~(got by mp) e)))
      (fn.c vals)
    =/  drawn=chart:plot  (combine vals-of)
    =/  on-y  (put-key tab 'yaxis' s+(axis-id:pj 'y' (add 4 k)))
    (turn traces.drawn on-y)
  =/  row-axis=$-(@ud *)
    |=  k=@ud
    ^-  *
    =/  cur  (snag k charts)
    =/  ttl=@t  -.cur
    =/  dom=[@rd @rd]  [(row-bot k) (row-top k)]
    =/  own=(list *)
      :~  [%domain dom]
          [%title ~[[%text ttl]]]
          [%show-grid |]
          [%zero-line |]
      ==
    [%y-axis (add 4 k) own]
  =/  data-rows=(list *)  (turn ks row-axis)
  =/  set-bar=trace:plot
    %-  trace-of
    :*  %bar
        :~  [%x [%rd sizes]]
            [%y [%rd ys]]
            [%orientation %h]
            [%x-axis 2]
            [%y-axis 3]
        ==
        :~  [%marker ~[[%color %one main]]]
            [%show-legend |]
        ==
    ==
  =/  lay-raw=(list *)
    :~  :+  %x-axis  1
        :~  [%domain dint]
            [%range [[%n .~-0.5] [%n (sub:rd (sun:rd (lent inter)) .~0.5)]]]
            [%show-grid |]
            [%show-tick-labels %false]
            [%zero-line |]
        ==
        :+  %y-axis  1
        :~  [%domain [(row-bot +(d)) (row-top +(d))]]
            [%range [[%n .~-0.5] [%n (sub:rd (sun:rd m) .~0.5)]]]
            [%tick-mode %array]
            [%tick-vals [%rd ys]]
            [%tick-text [%t labels]]
            [%show-grid |]
            [%zero-line |]
        ==
        :+  %y-axis  2
        :~  [%domain [(row-bot d) (row-top d)]]
            [%title ~[[%text 'Intersection size']]]
            [%show-grid |]
            [%zero-line |]
        ==
        :+  %x-axis  2
        :~  [%domain dset]
            [%auto-range %reversed]
            [%show-tick-labels %false]
            [%show-grid |]
            [%zero-line |]
        ==
        :+  %y-axis  3
        :~  [%domain [(row-bot +(d)) (row-top +(d))]]
            [%range [[%n .~-0.5] [%n (sub:rd (sun:rd m) .~0.5)]]]
            [%show-tick-labels %false]
            [%show-grid |]
            [%zero-line |]
        ==
    ==
  :*  :(weld data-traces ~[int-bar] dots ~[set-bar])
      ;;(layout:plot (weld lay-raw data-rows))
      ~
      ~
      ~
  ==
::
--
