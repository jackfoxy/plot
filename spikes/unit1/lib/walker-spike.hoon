::  walker-spike: Unit 1 prototype, not part of the %plot desk.
::
::    Encodes a scatter two ways and compares them:
::    +walk   one generic walker over lib/plot-table, on untyped nouns;
::    +hand   a typed ?- encoder for the same attribute subset, the
::            shape a generated per-object encoder would take.
::    Numbers use decimal text in both, so the outputs are comparable.
::
/-  plot
/+  table=plot-table
|%
+|  %tables
::
++  tables
  ::  the table as maps, built once (memoized)
  ::
  ~+
  ^-  $:  molds=(map @tas (map @tas [key=@t =kind:plot]))
          enums=(map @tas (map @tas json))
      ==
  :-  %-  malt
      %+  turn  molds:table
      |=  [mold=@tas attrs=(list [tag=@tas key=@t =kind:plot])]
      :-  mold
      (malt (turn attrs |=([t=@tas k=@t =kind:plot] [t k kind])))
  %-  malt
  %+  turn  enums:table
  |=([name=@tas values=(list [term=@tas val=json])] [name (malt values)])
::
+|  %shared
::
++  num
  |=  a=@rd
  ^-  json
  n+(crip (r-co:co (rlyd a)))
::
++  hex
  |=  a=@ux
  ^-  json
  s+(crip ['#' ((x-co:co 6) a)])
::
+|  %walker
::
++  walk
  ::  encode one object; attrs are untyped [tag value] pairs
  ::
  |=  [mold=@tas attrs=*]
  ^-  json
  =/  rows  (~(got by molds:tables) mold)
  =/  out=(list [@t json])
    |-  ^-  (list [@t json])
    ?@  attrs  ~
    =/  pair  -.attrs
    ?>  ?=([@ *] pair)
    =/  row  (~(get by rows) -.pair)
    =/  rest=(list [@t json])  $(attrs +.attrs)
    ?~  row  rest
    [[key.u.row (value kind.u.row +.pair)] rest]
  o+(malt out)
::
++  items
  ::  an untyped list, as a list of nouns
  ::
  |=  a=*
  ^-  (list *)
  ?@  a  ~
  [-.a $(a +.a)]
::
++  enum
  |=  [name=@tas term=*]
  ^-  json
  ?>  ?=(@ term)
  (~(got by (~(got by enums:tables) name)) term)
::
++  value
  |=  [=kind:plot val=*]
  ^-  json
  ?+    -.kind  ~
    %t     ?>(?=(@ val) s+val)
    %rd    ?>(?=(@ val) (num val))
    %ud    ?>(?=(@ val) n+(crip (a-co:co val)))
    %f     ?>(?=(? val) b+val)
    %enum  (enum p.kind val)
    %obj   (walk p.kind val)
    %arr   a+(turn (items val) (cury walk p.kind))
  ::
      %flags
    =/  texts=(list @t)
      %+  turn  (items val)
      |=  t=*
      =/  j=json  (enum p.kind t)
      ?>(?=([%s *] j) p.j)
    s+(rap 3 (join '+' texts))
  ::
      %open
    ?@  val  (enum p.kind val)
    ?>  ?=([%text @] val)
    s++.val
  ::
      %many
    ?>  ?=([@ *] val)
    ?:  =(%one -.val)  (value p.kind +.val)
    a+(turn (items +.val) (cury value p.kind))
  ::
      %data
    ?>  ?=([@ *] val)
    ?+  -.val  ~
      %rd  a+(turn (items +.val) |=(x=* ?>(?=(@ x) (num x))))
      %t   a+(turn (items +.val) |=(x=* ?>(?=(@ x) s+x)))
    ==
  ::
      %color   (color val)
      %colors
    ?>  ?=([@ *] val)
    ?+  -.val  ~
      %one   (color +.val)
      %all   a+(turn (items +.val) color)
      %data  (value [%data ~] +.val)
    ==
  ==
::
++  color
  |=  val=*
  ^-  json
  ?>  ?=([@ *] val)
  ?+  -.val  ~
    %hex   ?>(?=(@ +.val) (hex +.val))
    %name  ?>(?=(@ +.val) s++.val)
    %css   ?>(?=(@ +.val) s++.val)
  ==
::
+|  %hand
::
++  hand
  |=  a=scatter:plot
  ^-  json
  o+(malt (murn a hand-scatter))
::
++  hand-scatter
  |=  a=scatter-attr:plot
  ^-  (unit [@t json])
  ?+  -.a  ~
    %x              `['x' (hand-data p.a)]
    %y              `['y' (hand-data p.a)]
    %name           `['name' s+p.a]
    %opacity        `['opacity' (num p.a)]
    %show-legend    `['showlegend' b+p.a]
    %marker         `['marker' o+(malt (murn p.a hand-marker))]
    %line           `['line' o+(malt (murn p.a hand-line))]
    %mode           `['mode' s+(rap 3 (join '+' `(list @t)`p.a))]
  ::
      %visible
    :+  ~  'visible'
    ?-  p.a
      %true        b+&
      %false       b+|
      %legendonly  s+'legendonly'
    ==
  ::
      %text-position
    :+  ~  'textposition'
    ?-  -.p.a
      %one  (hand-text-position p.p.a)
      %all  a+(turn p.p.a hand-text-position)
    ==
  ==
::
++  hand-text-position
  |=  a=text-position:sp:plot
  ^-  json
  :-  %s
  ?-  a
    %inside         'inside'
    %outside        'outside'
    %auto           'auto'
    %none           'none'
    %top-left       'top left'
    %top-center     'top center'
    %top-right      'top right'
    %middle-left    'middle left'
    %middle-center  'middle center'
    %middle-right   'middle right'
    %bottom-left    'bottom left'
    %bottom-center  'bottom center'
    %bottom-right   'bottom right'
    %start          'start'
    %middle         'middle'
    %end            'end'
  ==
::
++  hand-data
  |=  a=data:plot
  ^-  json
  ?+  -.a  ~
    %rd  a+(turn p.a num)
    %t   a+(turn p.a |=(x=@t s+x))
  ==
::
++  hand-color
  |=  a=color:plot
  ^-  json
  ?+  -.a  ~
    %hex   (hex p.a)
    %name  s+p.a
    %css   s+p.a
  ==
::
++  hand-colors
  |=  a=colors:plot
  ^-  json
  ?-  -.a
    %one   (hand-color p.a)
    %all   a+(turn p.a hand-color)
    %data  (hand-data p.a)
  ==
::
++  hand-marker
  |=  a=marker-attr:plot
  ^-  (unit [@t json])
  ?+  -.a  ~
    %color  `['color' (hand-colors p.a)]
  ::
      %size
    :+  ~  'size'
    ?-(-.p.a %one (num p.p.a), %all a+(turn p.p.a num))
  ::
      %symbol
    ::  symbol terms spell their plotly values
    :+  ~  'symbol'
    ?:  ?=(%all -.p.a)  ~
    ?@(p.p.a s+p.p.a s+p.p.p.a)
  ==
::
++  hand-line
  |=  a=line-attr:plot
  ^-  (unit [@t json])
  ?+  -.a  ~
    %color  `['color' (hand-colors p.a)]
  ::
      %width
    :+  ~  'width'
    ?-(-.p.a %one (num p.p.a), %all a+(turn p.p.a num))
  ::
      %dash
    :+  ~  'dash'
    ?:  ?=(%all -.p.a)  ~
    ?@(p.p.a s+p.p.a s+p.p.p.a)
  ==
::
+|  %data
::
++  big
  ::  one scatter with 20,000 points
  ::
  ^-  scatter:plot
  =/  xs=(list @rd)  (turn (gulf 1 20.000) |=(i=@ (sun:rd i)))
  :~  [%x %rd xs]
      [%y %rd xs]
      [%mode ~[%lines %markers]]
      [%name 'Room A']
      [%visible %legendonly]
      [%text-position %one %top-left]
      [%line ~[[%color %one %name %red] [%width %one .~2] [%dash %one %dot]]]
      :-  %marker
      :~  [%size %one .~8]
          [%color %one %hex 0x33.66cc]
          [%symbol %one %circle]
      ==
  ==
::
++  small
  ::  2,000 scatters of ten points and eight attributes
  ::
  ^-  (list scatter:plot)
  =/  xs=(list @rd)  (turn (gulf 1 10) |=(i=@ (sun:rd i)))
  %+  turn  (gulf 1 2.000)
  |=  i=@
  ^-  scatter:plot
  :~  [%x %rd xs]
      [%y %rd xs]
      [%mode ~[%markers]]
      [%name 'trace']
      [%opacity .~0.5]
      [%show-legend |]
      [%text-position %one %top-left]
      [%marker ~[[%size %one .~8] [%color %one %hex 0x33.66cc]]]
  ==
--
