::  plot-csv: CSV files as columns, for chart documents
::
::    A document declares the CSV files it reads in a `sources` arm, and
::    its `chart` arm gets them as a map of tables (lib/plot-build.hoon).
::    Parsing is RFC 4180: comma fields, double-quoted fields with
::    commas, newlines and doubled quotes, CRLF or LF rows, and a header
::    row. Blank lines are skipped. A column whose every cell is a number
::    is typed %rd; any other column is %t. Empty cells are missing
::    values: a column with any is typed %val, with [%null ~] for them.
::    A row of the wrong width, or a repeated header, is an error.
::
::  Example:
::    =/  t  (column:csv tables %sales)
::
/-  plot
|%
+|  %parse
::
++  parse
  ::  a CSV text as a table, or why it is not one
  ::
  |=  text=@t
  ^-  (each csv-table:plot @t)
  =/  all=(list (list tape))  (rows (trip text))
  ?~  all  [%| 'no header row']
  =/  head=(list tape)  i.all
  =/  body=(list (list tape))  t.all
  =/  names=(list @t)  (turn head |=(f=tape (crip f)))
  ?:  (has-dup names)  [%| 'repeated column name in the header']
  =/  width  (lent head)
  =/  row-no=@ud  1
  =/  bad=(unit @t)
    |-  ^-  (unit @t)
    ?~  body  ~
    ?.  =(width (lent i.body))
      =/  n=@t  (scot %ud (lent i.body))
      =/  w=@t  (scot %ud width)
      `(rap 3 ~['row ' (scot %ud +(row-no)) ' has ' n ' fields, not ' w])
    $(body t.body, row-no +(row-no))
  ?^  bad  [%| u.bad]
  :-  %&
  %-  malt
  %+  turn  (gulf 0 (dec width))
  |=  j=@ud
  ^-  [@t data:plot]
  =/  cells=(list tape)  (turn body |=(r=(list tape) (snag j r)))
  [(snag j names) (column-data cells)]
::
++  names
  ::  the header row's column names, in order
  ::
  |=  text=@t
  ^-  (list @t)
  =/  all=(list (list tape))  (rows (trip text))
  ?~  all  ~
  (turn i.all |=(f=tape (crip f)))
::
++  as-vals
  ::  a column as a val list, for a table's cells
  ::
  |=  d=data:plot
  ^-  (list val:plot)
  ?-  -.d
    %rd   (turn p.d |=(x=@rd [%n x]))
    %t    (turn p.d |=(x=@t [%t x]))
    %val  p.d
    *     ~
  ==
::
++  rows
  ::  the fields of each row, in order; blank rows are dropped
  ::
  |=  t=tape
  ^-  (list (list tape))
  =/  go
    |=  [t=tape out=(list (list tape)) row=(list tape) cur=tape plain=?]
    ^-  (list (list tape))
    ?~  t
      (flop (add-row out row cur))
    ?:  !plain
      ?:  =('"' i.t)
        ?:  &(?=(^ t.t) =('"' i.t.t))
          $(t t.t.t, cur ['"' cur])
        $(t t.t, plain &)
      $(t t.t, cur [i.t cur])
    ?:  =('"' i.t)  $(t t.t, plain |)
    ?:  =(',' i.t)  $(t t.t, row [(flop cur) row], cur ~)
    ?:  =(13 `@`i.t)  $(t t.t)
    ?:  =(10 `@`i.t)  $(t t.t, out (add-row out row cur), row ~, cur ~)
    $(t t.t, cur [i.t cur])
  (go t ~ ~ ~ &)
::
++  add-row
  ::  a finished row onto the rows, unless it is blank
  ::
  |=  [out=(list (list tape)) row=(list tape) cur=tape]
  ^-  (list (list tape))
  =/  fields=(list tape)  (flop [(flop cur) row])
  ?:  &(=(~ row) =(~ cur))  out
  [fields out]
::
++  has-dup
  |=  names=(list @t)
  ^-  ?
  ?~  names  |
  ?:  (lien t.names |=(n=@t =(n i.names)))  &
  $(names t.names)
::
++  column-data
  ::  a column's values: numbers as %rd, else text; missing as [%null ~]
  ::
  |=  cells=(list tape)
  ^-  data:plot
  =/  full=(list tape)  (skip cells |=(c=tape ?=(~ c)))
  =/  missing=?  (lien cells |=(c=tape ?=(~ c)))
  ?:  (levy full |=(c=tape ?=(^ (num c))))
    ?.  missing  [%rd (turn full |=(c=tape (need (num c))))]
    [%val (turn cells |=(c=tape ?~(c [%null ~] [%n (need (num c))])))]
  ?.  missing  [%t (turn cells |=(c=tape (crip c)))]
  [%val (turn cells |=(c=tape ?~(c [%null ~] [%t (crip c)])))]
::
++  num
  ::  a cell as a decimal number, or ~ when it is not one
  ::
  |=  c=tape
  ^-  (unit @rd)
  ?:  ?=(~ c)  ~
  (slaw %rd (crip (weld ".~" c)))
::
+|  %access
::
++  column
  ::  one column of a table, by name; a missing name is an error
  ::
  |=  [tab=csv-table:plot name=@t]
  ^-  data:plot
  =/  got  (~(get by tab) name)
  ?~  got  ~|('csv: no such column' !!)
  u.got
--
