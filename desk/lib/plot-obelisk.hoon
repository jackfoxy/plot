::  plot-obelisk: %obelisk relations, for chart documents
::
::    A document declares the relations it reads in a `relations` arm;
::    its `chart` arm gets each one as a table, under its name, beside
::    the CSV tables (lib/plot-build.hoon). A relation is read by a
::    subscription to %obelisk's own read path, /obelisk/database/
::    namespace/relation: it answers with the relation's rows as one
::    fact, then kicks. A scry cannot do it: a %gx scry of another agent
::    is not answered inside an agent's event.
::
::    Columns are typed by their aura: %ud, %sd and %rd are numbers,
::    %t, %ta and %tas text, %da a date and %f a flag. Other auras are
::    refused by name. A missing value is [%null ~] in a %val column;
::    a column with none is typed as above. A relation with several
::    column sets, or a joined row, is refused.
::
::    Plot does not depend on %obelisk: a relation that cannot be
::    subscribed to is a located error naming the relation, and nothing
::    else changes.
::
/-  plot
|%
++  path-of
  ::  the subscription path of a relation
  ::
  |=  src=obelisk-source:plot
  ^-  path
  /obelisk/[database.src]/[namespace.src]/[relation.src]
::
++  live
  ::  whether %obelisk runs here: a watch on an agent that is not running
  ::  waits for it, so the document would wait too
  ::
  |=  [our=ship now=@da]
  ^-  ?
  .^(? %gu (welp /(scot %p our)/obelisk/(scot %da now) /$))
::
++  name-of
  ::  database.namespace.relation, for messages
  ::
  |=  src=obelisk-source:plot
  ^-  @t
  (rap 3 ~[database.src '.' namespace.src '.' relation.src])
::
++  refused
  ::  the reply to a subscription %obelisk refused or never answered
  ::
  |=  src=obelisk-source:plot
  ^-  @t
  (rap 3 ~['obelisk: cannot read ' (name-of src) ' (%obelisk must be installed and running, and the relation must exist)'])
::
++  absent
  ::  the reply when %obelisk does not run on this ship
  ::
  ^-  @t
  'obelisk: %obelisk is not installed or not running on this ship'
::
++  table
  ::  a fact's noun as a relation's rows as columns; refused unless it
  ::  is one column set
  ::
  |=  [src=obelisk-source:plot reply=*]
  ^-  (each csv-table:plot @t)
  =/  got=(unit obelisk-relation:plot)  (mole |.(;;(obelisk-relation:plot reply)))
  ?~  got  [%| (rap 3 ~['obelisk: unexpected reply for ' (name-of src)])]
  =/  rel=obelisk-relation:plot  u.got
  ?~  columns.rel  [%| 'obelisk: the relation has no columns']
  ?^  t.columns.rel  [%| 'obelisk: a relation of several column sets cannot be charted']
  =/  rows=(list (map @tas @))
    (turn data-rows.rel |=([@ud data-row=obelisk-row:plot] data.data-row))
  =/  cols=(list obelisk-column:plot)  i.columns.rel
  =|  out=csv-table:plot
  |-  ^-  (each csv-table:plot @t)
  ?~  cols  [%& out]
  =/  name=@tas  name.i.cols
  =/  aura=@ta  type.i.cols
  ?.  (supported aura)
    [%| (rap 3 ~['obelisk column ' name ' has type %' aura ', which cannot be charted'])]
  =/  cells=(list (unit @))  (turn rows |=(r=(map @tas @) (~(get by r) name)))
  $(cols t.cols, out (~(put by out) `@t`name (column-data aura cells)))
::
++  supported
  |=  aura=@ta
  ^-  ?
  ?=(?(%ud %sd %rd %t %ta %tas %da %f) aura)
::
++  column-data
  ::  one column: typed when every cell is present, else %val with nulls
  ::
  |=  [aura=@ta cells=(list (unit @))]
  ^-  data:plot
  =/  vals=(list val:plot)
    %+  turn  cells
    |=  c=(unit @)
    ?~  c  [%null ~]
    (value aura u.c)
  ?:  (lien vals |=(v=val:plot ?=([%null ~] v)))  [%val vals]
  ?:  ?=(?(%ud %sd %rd) aura)
    [%rd (turn vals |=(v=val:plot ?>(?=([%n @] v) p.v)))]
  ?:  ?=(?(%t %ta %tas) aura)
    [%t (turn vals |=(v=val:plot ?>(?=([%t @t] v) p.v)))]
  ?:  =(%da aura)
    [%da (turn vals |=(v=val:plot ?>(?=([%d @da] v) p.v)))]
  [%f (turn vals |=(v=val:plot ?>(?=([%f ?] v) p.v)))]
::
++  value
  ::  one present cell of a supported aura
  ::
  |=  [aura=@ta v=@]
  ^-  val:plot
  ?+  aura  !!
    %ud       [%n (sun:rd `@u`v)]
    %sd       [%n (san:rd `@s`v)]
    %rd       [%n `@rd`v]
    ?(%t %ta %tas)  [%t `@t`v]
    %da       [%d `@da`v]
    %f        [%f =(0 v)]
  ==
::
--
