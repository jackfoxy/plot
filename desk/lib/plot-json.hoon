::  plot-json: plot charts to and from plotly.js figure JSON
::
::    One walker over lib/plot-table.hoon: each attribute's kind says how
::    its value encodes. There are no per-object encoders.
::
::    Encoding: numeric data arrays become base64 typed arrays (`bdata`):
::    `f8` for @rd, `i4` for @sd that fit, with a `shape` for matrices.
::    Decimal mode writes plain arrays instead; there NaN and infinities
::    become null. Dates are plotly date strings. The last duplicate
::    attribute wins. Display options are not part of the figure.
::
::    Decoding: unknown keys, and values an attribute's kind cannot read,
::    are kept as `[%raw key json]`. Attributes come out sorted by tag.
::    Data arrays take the narrowest form: all numbers %rd, all plot
::    dates %da, all text %t, all flags %f, else %val; matrices %rd2 or
::    %val2. So a decoded chart equals the original up to attribute
::    order, and encoding it again gives the same JSON.
::
::  Example:
::    =/  fig=json  (en-chart:plot-json chart)
::    =/  back  (de-chart:plot-json fig)
::    (script-safe:plot-json fig)
::
/-  plot
/+  table=plot-table
|%
+|  %api
::
++  en-chart
  ::  a chart as plotly.js figure JSON, with bdata arrays
  ::
  |=  c=chart:plot
  ^-  json
  (chart:~(. en & tables) c)
::
++  en-chart-decimal
  ::  a chart as figure JSON with plain decimal arrays
  ::
  |=  c=chart:plot
  ^-  json
  (chart:~(. en | tables) c)
::
++  de-chart
  ::  figure JSON as a chart; %| if it is not a figure
  ::
  |=  j=json
  ^-  (each chart:plot tang)
  =/  got  (mule |.((chart:~(. de tables) j)))
  ?:  ?=(%| -.got)  got
  [%& ;;(chart:plot p.got)]
::
++  script-safe
  ::  JSON text safe inside <script>: every `<` becomes `\u003c`, which
  ::  only occurs inside strings, so the JSON is unchanged
  ::
  |=  j=json
  ^-  @t
  =/  text=tape  (trip (en:json:html j))
  %-  crip
  |-  ^-  tape
  ?~  text  ~
  ?.  =('<' i.text)  [i.text $(text t.text)]
  (weld "\\u003c" $(text t.text))
::
+|  %tables
::
++  tables
  ::  lib/plot-table.hoon as maps, both ways
  ::
  ^-  $:  molds=(map @tas (map @tas [key=@t =kind:plot]))
          keys=(map @tas (map @t [tag=@tas =kind:plot]))
          enums=(map @tas (map @tas json))
          values=(map @tas (map json @tas))
          types=(map @tas @t)
          tags=(map @t @tas)
      ==
  :*  %-  malt
      %+  turn  molds:table
      |=  [m=@tas a=(list [tag=@tas key=@t =kind:plot])]
      [m (malt (turn a |=([t=@tas k=@t =kind:plot] [t k kind])))]
    ::
      %-  malt
      %+  turn  molds:table
      |=  [m=@tas a=(list [tag=@tas key=@t =kind:plot])]
      [m (malt (turn a |=([t=@tas k=@t =kind:plot] [k t kind])))]
    ::
      %-  malt
      (turn enums:table |=([n=@tas v=(list [@tas json])] [n (malt v)]))
    ::
      %-  malt
      %+  turn  enums:table
      |=  [n=@tas v=(list [t=@tas j=json])]
      [n (malt (turn v |=([t=@tas j=json] [j t])))]
    ::
      (malt traces:table)
      (malt (turn traces:table |=([t=@tas y=@t] [y t])))
  ==
::
+|  %shared
::
++  items
  ::  an untyped list as a list of nouns
  ::
  |=  a=*
  ^-  (list *)
  ?@  a  ~
  [-.a $(a +.a)]
::
++  axis-id
  ::  "x" for n=0 or 1, else "x2", "x3" …
  ::
  |=  [base=@t n=@ud]
  ^-  @t
  ?:  (lte n 1)  base
  (cat 3 base (crip (a-co:co n)))
::
++  axis-n
  ::  the subplot number in an id: "x" 1, "x2" 2; ~ if it is not base
  ::
  |=  [base=@t id=@t]
  ^-  (unit @ud)
  =/  b  (met 3 base)
  ?.  =(base (end [3 b] id))  ~
  =/  rest  (rsh [3 b] id)
  ?:  =('' rest)  `1
  (rush rest dem)
::
++  date
  ::  @da as a plotly date: YYYY-MM-DD HH:MM:SS, then .ffffff if any
  ::
  |=  d=@da
  ^-  @t
  =/  y  (yore d)
  =/  two  |=(n=@ud ((d-co:co 2) n))
  =/  micro  (div (mul (mod d ~s1) 1.000.000) ~s1)
  =/  frac=tape
    ?:  =(0 micro)  ~
    =/  digits  ((d-co:co 6) micro)
    |-  ^-  tape
    ?:  =('0' (rear digits))  $(digits (snip digits))
    ['.' digits]
  %-  crip
  ;:  weld
    ((d-co:co 4) y.y)  "-"  (two m.y)  "-"  (two d.t.y)  " "
    (two h.t.y)  ":"  (two m.t.y)  ":"  (two s.t.y)  frac
  ==
::
++  read-date
  ::  a plotly date (date, or date and time) as @da
  ::
  |=  t=@t
  ^-  (unit @da)
  =/  value  |=(a=(list @) (roll a |=([d=@ s=@] (add d (mul 10 s)))))
  =/  int  |=(n=@ud (cook value (stun [n n] dit)))
  =/  frac
    %+  cook
      |=(a=(list @) (div (mul (value a) ~s1) (pow 10 (lent a))))
    ;~(pfix dot (plus dit))
  =/  clock
    ;~  pfix  ace
      ;~  plug
        (int 2)
        ;~(pfix col (int 2))
        ;~(pose ;~(pfix col (int 2)) (easy 0))
        ;~(pose frac (easy 0))
      ==
    ==
  =/  rule
    ;~  plug
      (int 4)
      ;~(pfix hep (int 2))
      ;~(pfix hep (int 2))
      ;~(pose clock (easy [0 0 0 0]))
    ==
  =/  got  (rush t rule)
  ?~  got  ~
  =/  [y=@ud mo=@ud d=@ud h=@ud mi=@ud s=@ud f=@]  u.got
  ?.  &((gte mo 1) (lte mo 12) (gte d 1) (lte d 31))  ~
  ?.  &((lte h 23) (lte mi 59) (lte s 59))  ~
  `(add (year [[& y] mo [d h mi s ~]]) f)
::
++  real
  ::  @rd as a JSON number; null for NaN and infinities
  ::
  |=  a=@rd
  ^-  json
  =/  d  (rlyd a)
  ?:  ?=(?(%i %n) -.d)  ~
  n+(crip (r-co:co d))
::
++  signed
  |=  a=@sd
  ^-  json
  =/  [pos=? mag=@ud]  (old:si a)
  =/  digits  (a-co:co mag)
  n+(crip ?:(pos digits ['-' digits]))
::
++  typed-array
  ::  a plotly typed array: dtype, base64 of little-endian items, shape
  ::
  |=  [dtype=@t width=@ n=@ud packed=@ shape=(unit @t)]
  ^-  json
  =/  octs  [(mul n (bex (sub width 3))) packed]
  =/  fields=(list [@t json])
    ~[dtype+s+dtype bdata+s+(en:base64:mimes:html octs)]
  =?  fields  ?=(^ shape)  (snoc fields shape+s+u.shape)
  (pairs:enjs:format fields)
::
++  fits-i4
  |=  a=@sd
  ^-  ?
  =/  [pos=? mag=@ud]  (old:si a)
  ?:(pos (lth mag (bex 31)) (lte mag (bex 31)))
::
++  i4
  ::  @sd as a 32-bit two's complement word
  ::
  |=  a=@sd
  ^-  @
  =/  [pos=? mag=@ud]  (old:si a)
  ?:  |(pos =(0 mag))  mag
  (sub (bex 32) mag)
::
++  from-i4
  |=  w=@
  ^-  @sd
  ?:  (lth w (bex 31))  (sun:si w)
  (new:si | (sub (bex 32) w))
::
+|  %encode
::
++  en
  |_  $:  bdata=?
          tab=_tables
      ==
  ::
  ++  chart
    |=  c=chart:plot
    ^-  json
    =/  fields=(list [@t json])
      :~  data+a+(turn traces.c trace)
          layout+(object %layout layout.c)
          config+(object %config config.c)
      ==
    =?  fields  ?=(^ frames.c)
      (snoc fields frames+a+(turn frames.c frame))
    (pairs:enjs:format fields)
  ::
  ++  trace
    |=  t=trace:plot
    ^-  json
    =/  type  (~(got by types.tab) -.t)
    =/  o  (object -.t +.t)
    ?>  ?=([%o *] o)
    o+(~(put by p.o) 'type' s+type)
  ::
  ++  frame
    |=  f=frame:plot
    ^-  json
    :-  %o
    %-  ~(gas by *(map @t json))
    %+  turn  f
    |=  a=frame-attr:plot
    ^-  [@t json]
    ?-  -.a
      %group      group+s+p.a
      %name       name+s+p.a
      %baseframe  baseframe+s+p.a
      %traces     traces+a+(turn p.a numb:enjs:format)
      %data       data+a+(turn p.a trace)
      %layout     layout+(object %layout p.a)
      %raw        [key.a val.a]
    ==
  ::
  ++  object
    ::  encode one object; attrs is its untyped attribute list
    ::
    |=  [mold=@tas attrs=*]
    ^-  json
    =/  rows
      ~|  plot-json+unknown-mold+mold
      (~(got by molds.tab) mold)
    :-  %o
    %-  ~(gas by *(map @t json))
    |-  ^-  (list [@t json])
    ?@  attrs  ~
    =/  pair  -.attrs
    ?>  ?=([@ *] pair)
    :_  $(attrs +.attrs)
    ?:  =(%raw -.pair)
      ?>  ?=([@ *] +.pair)
      [;;(@t -.+.pair) ;;(json +.+.pair)]
    =/  row
      ~|  plot-json+unknown-attribute+[mold -.pair]
      (~(got by rows) -.pair)
    ?.  ?=(%subplot -.kind.row)
      [key.row (value kind.row +.pair)]
    ?>  ?=([@ *] +.pair)
    [(axis-id p.kind.row -.+.pair) (object q.kind.row +.+.pair)]
  ::
  ++  enum
    |=  [name=@tas term=*]
    ^-  json
    ?>  ?=(@ term)
    ~|  plot-json+unknown-term+[name term]
    (~(got by (~(got by enums.tab) name)) term)
  ::
  ++  text-of
    |=  j=json
    ^-  @t
    ?+(j (en:json:html j) [%s *] p.j)
  ::
  ++  value
    |=  [=kind:plot val=*]
    ^-  json
    ?-    -.kind
      %t          ?>(?=(@ val) s+val)
      %rd         ?>(?=(@ val) (real val))
      %ud         ?>(?=(@ val) n+(crip (a-co:co val)))
      %sd         ?>(?=(@ val) (signed val))
      %f          ?>(?=(? val) b+val)
      %val        (scalar val)
      %json       ;;(json val)
      %data       (data val)
      %color      (color val)
      %colorlist  a+(turn (items val) color)
      %scale      (scale val)
      %template   (template val)
      %enum       (enum p.kind val)
      %obj        (object p.kind val)
      %arr        a+(turn (items val) (cury object p.kind))
      %sub        ?>(?=(@ val) s+(axis-id p.kind val))
      %subplot    ~|(%plot-json-subplot-outside-layout !!)
      %list       a+(turn (items val) (cury value p.kind))
    ::
        %flags
      ::  a lone extra such as `true` keeps its own JSON type
      ::
      =/  all  (turn (items val) |=(t=* (enum p.kind t)))
      ?:  ?=([* ~] all)  i.all
      s+(rap 3 (join '+' (turn all text-of)))
    ::
        %open
      ?@  val  (enum p.kind val)
      ?>  ?=([@ @] val)
      ?:(=(%text -.val) s++.val (real +.val))
    ::
        %ref
      ?@  val  (enum p.kind val)
      s+(ref val)
    ::
        %many
      ?>  ?=([@ *] val)
      ?:  =(%one -.val)  (value p.kind +.val)
      ?:  &(bdata ?=(%rd -.p.kind))  (data [%rd +.val])
      a+(turn (items +.val) (cury value p.kind))
    ::
        %tuple
      ::  [p q r] is right-nested: the last kind takes what remains
      ::
      =/  kinds  p.kind
      :-  %a
      |-  ^-  (list json)
      ?~  kinds  ~
      ?~  t.kinds  ~[(value i.kinds val)]
      ?>  ?=(^ val)
      [(value i.kinds -.val) $(kinds t.kinds, val +.val)]
    ::
        %colors
      ?>  ?=([@ *] val)
      ?+  -.val  ~|(%plot-json-bad-colors !!)
        %one   (color +.val)
        %all   a+(turn (items +.val) color)
        %data  (data +.val)
      ==
    ==
  ::
  ++  ref
    ::  an axis reference: [%x 2 &] "x2 domain", [%xy 2 3] "x2y3"
    ::
    |=  val=*
    ^-  @t
    ?>  ?=([@ @ @] val)
    ?:  =(%xy -.val)  (cat 3 (axis-id 'x' +<.val) (axis-id 'y' +>.val))
    =/  id  (axis-id ?:(=(%x -.val) 'x' 'y') +<.val)
    ?:(=(& +>.val) (cat 3 id ' domain') id)
  ::
  ++  scalar
    |=  val=*
    ^-  json
    =/  v  ;;(val:plot val)
    ?-  -.v
      %n     (real p.v)
      %t     s+p.v
      %d     s+(date p.v)
      %f     b+p.v
      %null  ~
    ==
  ::
  ++  data
    |=  val=*
    ^-  json
    =/  d  ;;(data:plot val)
    ?-    -.d
      %t     a+(turn p.d |=(t=@t s+t))
      %f     a+(turn p.d |=(f=? b+f))
      %da    a+(turn p.d |=(t=@da s+(date t)))
      %val   a+(turn p.d scalar)
      %val2  a+(turn p.d |=(r=(list val:plot) a+(turn r scalar)))
      %json  p.d
    ::
        %rd
      ?.  bdata  a+(turn p.d real)
      (typed-array 'f8' 6 (lent p.d) (rep 6 p.d) ~)
    ::
        %sd
      ?.  &(bdata (levy p.d fits-i4))  a+(turn p.d signed)
      (typed-array 'i4' 5 (lent p.d) (rep 5 (turn p.d i4)) ~)
    ::
        %rd2
      =/  rows  (lent p.d)
      =/  cols  ?~(p.d 0 (lent i.p.d))
      ?.  &(bdata (levy p.d |=(r=(list @rd) =(cols (lent r)))))
        a+(turn p.d |=(r=(list @rd) a+(turn r real)))
      =/  shape  (crip :(weld (a-co:co rows) "," (a-co:co cols)))
      (typed-array 'f8' 6 (mul rows cols) (rep 6 (zing p.d)) `shape)
    ::
        %bdata
      =/  dims  (turn shape.d |=(n=@ud (crip (a-co:co n))))
      =/  fields=(list [@t json])  ~[dtype+s+dtype.d bdata+s+p.d]
      =?  fields  ?=(^ dims)
        (snoc fields shape+s+(rap 3 (join ',' dims)))
      (pairs:enjs:format fields)
    ==
  ::
  ++  color
    |=  val=*
    ^-  json
    =/  c  ;;(color:plot val)
    ?-    -.c
      %name  (enum %color-keyword p.c)
      %css   s+p.c
      %num   (real p.c)
      %hex   s+(crip ['#' ((x-co:co ?:((gth p.c 0xff.ffff) 8 6)) p.c)])
    ::
        %rgb
      =/  n  |=(a=@ud (a-co:co a))
      s+(crip :(weld "rgb(" (n r.c) "," (n g.c) "," (n b.c) ")"))
    ::
        %rgba
      =/  n  |=(a=@ud (a-co:co a))
      =/  alpha=tape  (trip (text-of (real a.c)))
      =/  rgb=tape  :(weld (n r.c) "," (n g.c) "," (n b.c))
      s+(crip :(weld "rgba(" rgb "," alpha ")"))
    ==
  ::
  ++  scale
    |=  val=*
    ^-  json
    =/  s  ;;(scale:plot val)
    ?-  -.s
      %named  (enum %colorscale p.s)
      %stops  a+(turn p.s |=([p=@rd q=color:plot] a+~[(real p) (color q)]))
    ==
  ::
  ++  template
    ::  layout.template: traces grouped by type, and a layout
    ::
    |=  val=*
    ^-  json
    =/  t  ;;(template:plot val)
    =/  by-type=(map @t (list json))
      %+  roll  (flop data.t)
      |=  [tr=trace:plot m=(map @t (list json))]
      =/  type  (~(got by types.tab) -.tr)
      (~(put by m) type [(object -.tr +.tr) (~(gut by m) type ~)])
    %-  pairs:enjs:format
    :~  data+o+(~(run by by-type) |=(l=(list json) a+l))
        layout+(object %layout layout.t)
    ==
  --
::
+|  %decode
::
++  de
  |_  tab=_tables
  ::
  ++  chart
    |=  j=json
    ^-  *
    ?>  ?=([%o *] j)
    =/  data  (~(get by p.j) 'data')
    =/  layout  (~(get by p.j) 'layout')
    =/  config  (~(get by p.j) 'config')
    =/  frames  (~(get by p.j) 'frames')
    :*  ?~(data ~ ?>(?=([%a *] u.data) (turn p.u.data trace)))
        ?~(layout ~ (object %layout u.layout))
        ?~(config ~ (object %config u.config))
        ?~(frames ~ ?>(?=([%a *] u.frames) (turn p.u.frames frame)))
        ~
    ==
  ::
  ++  trace
    |=  j=json
    ^-  *
    ?>  ?=([%o *] j)
    =/  type  (~(got by p.j) 'type')
    ?>  ?=([%s *] type)
    =/  tag
      ~|  plot-json+unknown-trace-type+p.type
      (~(got by tags.tab) p.type)
    [tag (object tag o+(~(del by p.j) 'type'))]
  ::
  ++  frame
    |=  j=json
    ^-  *
    ?>  ?=([%o *] j)
    %-  sort-attrs
    %+  turn  ~(tap by p.j)
    |=  [k=@t v=json]
    ^-  *
    =/  got
      %-  mole  |.
      ?+  k  !!
        %group      [%group (so:dejs:format v)]
        %name       [%name (so:dejs:format v)]
        %baseframe  [%baseframe (so:dejs:format v)]
        %traces     [%traces ((ar:dejs:format ni:dejs:format) v)]
        %data       [%data ?>(?=([%a *] v) (turn p.v trace))]
        %layout     [%layout (object %layout v)]
      ==
    ?~(got [%raw k v] u.got)
  ::
  ++  sort-attrs
    ::  attributes ordered by tag, raw ones by key, for a stable result
    ::
    |=  a=(list *)
    ^-  (list *)
    %+  sort  a
    |=  [x=* y=*]
    (aor (attr-key x) (attr-key y))
  ::
  ++  attr-key
    |=  a=*
    ^-  *
    ?>  ?=([@ *] a)
    ?.  =(%raw -.a)  [-.a ~]
    ?>  ?=([@ *] +.a)
    [%raw -.+.a]
  ::
  ++  object
    |=  [mold=@tas j=json]
    ^-  *
    ?>  ?=([%o *] j)
    =/  keys  (~(got by keys.tab) mold)
    %-  sort-attrs
    %+  turn  ~(tap by p.j)
    |=  [k=@t v=json]
    ^-  *
    =/  row  (~(get by keys) k)
    ?:  |(?=(~ row) ?=(%subplot -.kind.u.row))
      =/  sub  (subplot mold k v)
      ?~(sub [%raw k v] u.sub)
    =/  got  (mule |.((value kind.u.row v)))
    ?:  ?=(%| -.got)  [%raw k v]
    [tag.u.row p.got]
  ::
  ++  subplot
    ::  a numbered layout subplot: "xaxis2" is [%x-axis 2 …]
    ::
    |=  [mold=@tas k=@t v=json]
    ^-  (unit *)
    ?.  =(%layout mold)  ~
    =/  rows  ~(tap by (~(got by molds.tab) %layout))
    |-  ^-  (unit *)
    ?~  rows  ~
    =/  [tag=@tas key=@t =kind:plot]  i.rows
    ?.  ?=(%subplot -.kind)  $(rows t.rows)
    =/  n  (axis-n p.kind k)
    ?~  n  $(rows t.rows)
    =/  got  (mule |.((object q.kind v)))
    ?:  ?=(%| -.got)  ~
    `[tag u.n p.got]
  ::
  ++  term
    ::  the enumeration term for a JSON value
    ::
    |=  [name=@tas j=json]
    ^-  @tas
    ~|  plot-json+not-in-enum+name
    (~(got by (~(got by values.tab) name)) j)
  ::
  ++  value
    |=  [=kind:plot j=json]
    ^-  *
    ?-    -.kind
      %t          (so:dejs:format j)
      %rd         (real-of j)
      %ud         (ni:dejs:format j)
      %sd         (ns:dejs:format j)
      %f          (bo:dejs:format j)
      %val        (scalar j)
      %json       j
      %data       (data j)
      %color      (color j)
      %colorlist  ?>(?=([%a *] j) (turn p.j color))
      %scale      (scale j)
      %template   (template j)
      %enum       (term p.kind j)
      %obj        (object p.kind j)
      %arr        ?>(?=([%a *] j) (turn p.j (cury object p.kind)))
      %sub        (need (axis-n p.kind (so:dejs:format j)))
      %subplot    !!
      %list       ?>(?=([%a *] j) (turn p.j (cury value p.kind)))
    ::
        %flags
      ?.  ?=([%s *] j)  ~[(term p.kind j)]
      =/  word  (cook crip (plus ;~(less lus next)))
      =/  flags  (rash p.j (more lus word))
      (turn flags |=(f=@t (term p.kind s+f)))
    ::
        %open
      =/  got  (mole |.((term p.kind j)))
      ?^  got  u.got
      ?+  -.j  !!
        %s  [%text p.j]
        %n  [%num (real-of j)]
      ==
    ::
        %ref
      =/  got  (mole |.((term p.kind j)))
      ?^  got  u.got
      (ref (so:dejs:format j))
    ::
        %many
      ?.  ?=([%a *] j)
        ?:  &(?=([%o *] j) ?=(%rd -.p.kind))
          =/  d  (data j)
          ?>  ?=([%rd *] d)
          [%all +.d]
        [%one (value p.kind j)]
      [%all (turn p.j (cury value p.kind))]
    ::
        %tuple
      ?>  ?=([%a *] j)
      =/  kinds  p.kind
      =/  vals  p.j
      ?>  =((lent kinds) (lent vals))
      |-  ^-  *
      ?>  &(?=(^ kinds) ?=(^ vals))
      ?~  t.kinds  (value i.kinds i.vals)
      [(value i.kinds i.vals) $(kinds t.kinds, vals t.vals)]
    ::
        %colors
      ?:  ?=([%o *] j)  [%data (data j)]
      ?.  ?=([%a *] j)  [%one (color j)]
      ?:  (levy p.j |=(x=json ?=([%n *] x)))  [%data (data j)]
      [%all (turn p.j color)]
    ==
  ::
  ++  real-of
    |=  j=json
    ^-  @rd
    ?~  j  .~nan
    (ne:dejs:format j)
  ::
  ++  ref
    ::  "x2 domain", "y", "x2y3" as axis references
    ::
    |=  t=@t
    ^-  *
    =/  word  (cook crip (plus ;~(less ace next)))
    =/  dom  (rush t ;~(sfix word (jest ' domain')))
    =/  id  (fall dom t)
    =/  x  (axis-n 'x' id)
    ?^  x  [%x u.x ?=(^ dom)]
    =/  y  (axis-n 'y' id)
    ?^  y  [%y u.y ?=(^ dom)]
    =/  num  ;~(pose dem (easy 1))
    =/  xy  (rush id ;~(plug ;~(pfix (just 'x') num) ;~(pfix (just 'y') num)))
    ?~  xy  ~|(plot-json+bad-reference+t !!)
    [%xy u.xy]
  ::
  ++  scalar
    |=  j=json
    ^-  *
    ?~  j  [%null ~]
    ?+  -.j  !!
      %n  [%n (real-of j)]
      %s  [%t p.j]
      %b  [%f p.j]
    ==
  ::
  ++  data
    |=  j=json
    ^-  *
    ?:  ?=([%o *] j)  (typed j)
    ?>  ?=([%a *] j)
    =/  l  p.j
    ?:  (levy l |=(x=json ?=([%n *] x)))  [%rd (turn l real-of)]
    ?:  (levy l |=(x=json ?=([%b *] x)))  [%f (turn l bo:dejs:format)]
    ?:  (levy l |=(x=json ?=([%s *] x)))
      =/  texts  (turn l so:dejs:format)
      =/  dates  (turn texts read-date)
      ?:  (levy dates |=(d=(unit @da) ?=(^ d)))
        [%da (turn dates need)]
      [%t texts]
    ?:  (levy l |=(x=json ?=([%a *] x)))
      =/  rows  (turn l |=(x=json ?>(?=([%a *] x) p.x)))
      ?:  (levy rows |=(r=(list json) (levy r |=(x=json ?=([%n *] x)))))
        [%rd2 (turn rows |=(r=(list json) (turn r real-of)))]
      [%val2 (turn rows |=(r=(list json) (turn r scalar)))]
    ?:  (levy l |=(x=json ?=(?(~ [?(%n %s %b) *]) x)))
      [%val (turn l scalar)]
    [%json j]
  ::
  ++  typed
    ::  a plotly typed array; f8 and i4 become lists, others stay bdata
    ::
    |=  j=json
    ^-  *
    ?>  ?=([%o *] j)
    =/  dtype  (so:dejs:format (~(got by p.j) 'dtype'))
    =/  b64  (so:dejs:format (~(got by p.j) 'bdata'))
    =/  shape=(list @ud)
      =/  s  (~(get by p.j) 'shape')
      ?~  s  ~
      ?:  ?=([%a *] u.s)  (turn p.u.s ni:dejs:format)
      (rash (so:dejs:format u.s) (more com dem))
    =/  octs  (need (de:base64:mimes:html b64))
    =/  words
      |=  width=@
      ^-  (list @)
      =/  n  (div p.octs (bex (sub width 3)))
      =/  w  (rip width q.octs)
      (weld w (reap (sub n (lent w)) 0))
    ?:  &(=('f8' dtype) ?=(~ shape))  [%rd (words 6)]
    ?:  &(=('i4' dtype) ?=(~ shape))  [%sd (turn (words 5) from-i4)]
    ?:  &(=('f8' dtype) ?=([@ @ ~] shape))
      =/  vals=(list @rd)  (words 6)
      =/  cols  i.t.shape
      :-  %rd2
      |-  ^-  (list (list @rd))
      ?:  =(~ vals)  ~
      [(scag cols vals) $(vals (slag cols vals))]
    [%bdata dtype shape b64]
  ::
  ++  color
    |=  j=json
    ^-  *
    ?:  ?=([%n *] j)  [%num (real-of j)]
    =/  t  (so:dejs:format j)
    =/  h  (rush t ;~(pfix hax (bass 16 (plus hit))))
    ?:  &(?=(^ h) |(=(7 (met 3 t)) =(9 (met 3 t))))  [%hex u.h]
    =/  keyword  (mole |.((term %color-keyword j)))
    ?^  keyword  [%name u.keyword]
    =/  three  ;~(plug dem ;~(pfix com dem) ;~(pfix com dem))
    =/  rgb  (rush t ;~(pfix (jest 'rgb(') ;~(sfix three par)))
    ?^  rgb  [%rgb u.rgb]
    =/  alpha
      %+  cook  |=(a=tape (ne:dejs:format n+(crip a)))
      (plus ;~(pose nud dot))
    =/  four  ;~(plug three ;~(pfix com alpha))
    =/  rgba  (rush t ;~(pfix (jest 'rgba(') ;~(sfix four par)))
    ?~  rgba  [%css t]
    =/  [[r=@ud g=@ud b=@ud] a=@rd]  u.rgba
    [%rgba r g b a]
  ::
  ++  scale
    |=  j=json
    ^-  *
    ?:  ?=([%s *] j)  [%named (term %colorscale j)]
    ?>  ?=([%a *] j)
    :-  %stops
    %+  turn  p.j
    |=  s=json
    ?>  ?=([%a [%n *] * ~] s)
    [(real-of i.p.s) (color i.t.p.s)]
  ::
  ++  template
    |=  j=json
    ^-  *
    ?>  ?=([%o *] j)
    =/  data  (~(get by p.j) 'data')
    =/  layout  (~(get by p.j) 'layout')
    :-  ?~  data  ~
        ?>  ?=([%o *] u.data)
        %-  zing
        =/  groups  ~(tap by p.u.data)
        %+  turn  (sort groups |=([a=[@t *] b=[@t *]] (aor -.a -.b)))
        |=  [type=@t l=json]
        ?>  ?=([%a *] l)
        %+  turn  p.l
        |=  x=json
        ?>  ?=([%o *] x)
        (trace o+(~(put by p.x) 'type' s+type))
    ?~(layout ~ (object %layout u.layout))
  --
--
