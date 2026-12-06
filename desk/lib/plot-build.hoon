::  plot-build: chart documents, from source text to a figure
::
::    A document is Hoon with a /- and /+ prelude; its imports come from
::    the %plot desk at one pinned revision, read by the caller with
::    Clay %warp (+requests, +import). Its product must be a chart:plot,
::    which +run encodes as plotly.js figure JSON.
::
::    Compilation and evaluation are virtualized with +mink and refuse
::    scries: documents get no ship data, entropy or clock. The caller
::    applies the %jinx CPU limit around +prepare and +run.
::
::    The figure is completed on the ship (lib/plot-stats.hoon):
::    histograms binned, box and violin statistics, category orders;
::    and its maps drawn offline unless the settings allow the network
::    (+offline in lib/plot-map.hoon), else refused at the term the
::    document wrote.
::
::    Errors come back located at a row and column. The body is compiled
::    without source-location hints, so loops run in constant memory and
::    an abort's trace stays short; when compilation fails it is redone
::    with hints, only to locate the error. Compiler messages are kept,
::    but a type's rendering (-need, -have) never is: rendering a chart
::    type takes minutes. Unknown tags and values in the failing span are
::    named from lib/plot-table.hoon instead.
::
/-  plot
/+  pj=plot-json, stats=plot-stats, maps=plot-map, csv=plot-csv, lib=plot
|%
+|  %limits
::
++  source-max  262.144
++  figure-max  8.388.608
++  message-max  200
::
+|  %prepare
::
++  prepare
  ::  check the size, parse the prelude and the body; reads nothing
  ::
  |=  =source:plot
  ^-  (each prepared:plot (list located:plot))
  =/  =path  path.source
  ?:  (gth (met 3 text.source) source-max)
    [%| (fail path [1 1] 'the document is larger than 256 KiB')]
  =/  header  (header-rule [1 1] (trip text.source))
  ?~  q.header
    [%| (fail path p.header 'bad prelude: use /- and /+ lines')]
  =/  rest  q.u.q.header
  ?:  ?=([%'/' *] q.rest)
    [%| (fail path p.rest 'only /- and /+ imports are supported')]
  =/  parsed  ((full (ifix [gay gay] tall:(vang | path))) rest)
  ?~  q.parsed  [%| (fail path p.parsed 'syntax error')]
  [%& source p.u.q.header p.u.q.parsed]
::
++  header-rule
  ::  /- lines, then /+ lines: `*name`, `face=name` or `name`
  ::
  =/  taut
    ;~  pose
      (stag ~ ;~(pfix tar sym))
      ;~(plug (stag ~ sym) ;~(pfix tis sym))
      (cook |=(name=term [`name name]) sym)
    ==
  =/  imports
    |=  dir=@ta
    %+  here
      |=  [loc=pint names=(list [face=(unit term) name=term])]
      ^-  (list dependency:plot)
      %+  turn  names
      |=([face=(unit term) name=term] [face /[dir]/[name]/hoon p.loc])
    (most ;~(plug com gaw) taut)
  =/  lines
    |*  [rune=rule body=rule]
    ;~  pose
      ;~(sfix (more gap ;~(pfix fas rune gap body)) gap)
      (easy ~)
    ==
  %+  ifix  [gay gay]
  %+  cook
    |=  [a=(list (list dependency:plot)) b=(list (list dependency:plot))]
    ^-  (list dependency:plot)
    (zing (weld a b))
  ;~  plug
    (lines hep (imports %sur))
    (lines lus (imports %lib))
  ==
::
+|  %imports
::
++  requests
  ::  one Clay build per import, at the pinned revision
  ::
  |=  [our=ship rev=@ud doc=prepared:plot]
  ^-  (list [ship desk (unit rave:clay)])
  %+  turn  deps.doc
  |=(d=dependency:plot [our %plot `[%sing %a [%ud rev] path.d]])
::
++  import
  ::  a Clay reply as the import's vase
  ::
  |=  [doc=prepared:plot dep=dependency:plot reply=riot:clay]
  ^-  (each vase (list located:plot))
  =/  =path  path.source.doc
  =/  name  (crip (spud path.dep))
  ?~  reply
    [%| (fail path at.dep (rap 3 ~['cannot build ' name]))]
  ?.  =(%vase p.r.u.reply)
    [%| (fail path at.dep (rap 3 ~['not a build: ' name]))]
  =/  got  (mole |.(!<(vase q.r.u.reply)))
  ?~  got  [%| (fail path at.dep (rap 3 ~['bad build: ' name]))]
  [%& u.got]
::
+|  %run
::
++  run
  ::  compile and evaluate; the figure JSON with the chart's display
  ::  options, or located errors
  ::
  |=  $:  doc=prepared:plot
          imports=(list vase)
          net=[tiles=? symbols=?]
          tables=(map @tas csv-table:plot)
      ==
  ^-  (each output:plot (list located:plot))
  =/  =path  path.source.doc
  =/  sub  (subject doc imports)
  =/  ton=tone  (mink [|.((slap sub code.doc)) %9 2 %0 1] refuse)
  ?:  ?=(%1 -.ton)
    [%| (fail path [1 1] 'documents cannot read ship data (scry)')]
  ?:  ?=(%2 -.ton)
    [%| (failed doc sub trace.ton)]
  ::  a vase, by construction; no runtime check of its (large) type
  ::
  =/  product=vase  !<(vase [-:!>(*vase) product.ton])
  ::  a core document: its chart arm is given the declared tables
  ::
  =/  built=(each vase (list located:plot))
    ?:  (~(nest ut -:!>(*chart:plot)) | p.product)  [%& product]
    ?~  (mole |.((slap product [%wing ~[%chart]])))  [%& product]
    (fed doc sub product tables)
  ?:  ?=(%| -.built)  [%| p.built]
  =/  product=vase  p.built
  =/  chart=(unit chart:plot)
    ?:  (~(nest ut -:!>(*chart:plot)) | p.product)
      `!<(chart:plot product)
    (mole |.(;;(chart:plot q.product)))
  ?~  chart
    =/  why  (diagnose q.product)
    =/  at  ?~(term.why [1 1] (find-term text.source.doc u.term.why))
    [%| (fail path at text.why)]
  ::  what plotly would compute from the figure, computed here
  =/  fig  (en-chart:pj (complete:stats u.chart))
  ?:  (gth (met 3 (en:json:html fig)) figure-max)
    [%| (fail path [1 1] 'the figure is larger than 8 MiB')]
  =/  drawn  (offline:maps fig net)
  ?:  ?=(%| -.drawn)
    =/  at  ?~(term.p.drawn [1 1] (find-value text.source.doc u.term.p.drawn))
    [%| (fail path at why.p.drawn)]
  [%& p.drawn display.u.chart]
::
++  subject
  ::  zuse, then each import, as Ford stacks them
  ::
  |=  [doc=prepared:plot imports=(list vase)]
  ^-  vase
  =/  sub=vase  !>(..zuse)
  =/  deps  deps.doc
  |-  ^-  vase
  ?~  deps  sub
  ?~  imports  sub
  =/  dep  i.imports
  =?  p.dep  ?=(^ face.i.deps)  [%face u.face.i.deps p.dep]
  $(deps t.deps, imports t.imports, sub (slop dep sub))
::
++  fed
  ::  a core document's chart arm, given the tables
  ::
  |=  $:  doc=prepared:plot
          sub=vase
          product=vase
          tables=(map @tas csv-table:plot)
      ==
  ^-  (each vase (list located:plot))
  =/  =path  path.source.doc
  =/  tab=vase  !>(tables)
  =/  ton=tone
    (mink [|.((slam (slap product [%wing ~[%chart]]) tab)) %9 2 %0 1] refuse)
  ?:  ?=(%1 -.ton)
    [%| (fail path [1 1] 'documents cannot read ship data (scry)')]
  ?:  ?=(%2 -.ton)  [%| (failed doc sub trace.ton)]
  [%& !<(vase [-:!>(*vase) product.ton])]
::
++  declared
  ::  the tables a document declares: CSV files from its `sources` arm,
  ::  %obelisk relations from its `relations` arm; none for a chart
  ::  document or a core without them
  ::
  |=  [doc=prepared:plot imports=(list vase)]
  ^-  (each [(list csv-source:plot) (list obelisk-source:plot)] (list located:plot))
  =/  =path  path.source.doc
  =/  sub  (subject doc imports)
  =/  ton=tone  (mink [|.((slap sub code.doc)) %9 2 %0 1] refuse)
  ?:  ?=(%1 -.ton)
    [%| (fail path [1 1] 'documents cannot read ship data (scry)')]
  ?:  ?=(%2 -.ton)  [%| (failed doc sub trace.ton)]
  =/  product=vase  !<(vase [-:!>(*vase) product.ton])
  ?:  (~(nest ut -:!>(*chart:plot)) | p.product)  [%& ~ ~]
  =/  srcs=(unit vase)  (mole |.((slap product [%wing ~[%sources]])))
  =/  rels=(unit vase)  (mole |.((slap product [%wing ~[%relations]])))
  =/  files=(each (list csv-source:plot) (list located:plot))
    ?~  srcs  [%& ~]
    =/  got  (mole |.(;;((list csv-source:plot) q.u.srcs)))
    ?~  got  [%| (fail path [1 1] 'sources must be a list of [name path]')]
    [%& u.got]
  ?:  ?=(%| -.files)  files
  =/  relations=(each (list obelisk-source:plot) (list located:plot))
    ?~  rels  [%& ~]
    =/  got  (mole |.(;;((list obelisk-source:plot) q.u.rels)))
    ?~  got  [%| (fail path [1 1] 'relations must be a list of [name database namespace relation]')]
    [%& u.got]
  ?:  ?=(%| -.relations)  relations
  [%& p.files p.relations]
::
+|  %csv
::
++  csv-tables
  ::  the declared files, read as tables by name; a file that is missing
  ::  or not a CSV table fails the document, located at its prelude
  ::
  |=  [doc=prepared:plot texts=(list [src=csv-source:plot text=(unit @t)])]
  ^-  (each (map @tas csv-table:plot) (list located:plot))
  =/  =path  path.source.doc
  =|  out=(map @tas csv-table:plot)
  |-  ^-  (each (map @tas csv-table:plot) (list located:plot))
  ?~  texts  [%& out]
  =/  what=@t  (crip (spud path.src.i.texts))
  ?~  text.i.texts
    [%| (fail path [1 1] (rap 3 ~['cannot read ' what]))]
  =/  got  (parse:csv u.text.i.texts)
  ?:  ?=(%| -.got)
    [%| (fail path [1 1] (rap 3 ~['csv ' what ': ' p.got]))]
  $(texts t.texts, out (~(put by out) name.src.i.texts p.got))
::
++  merge
  ::  every declared table by name: the CSV files, then the relations
  ::  (each read by the caller); a name declared twice fails the document
  ::
  |=  $:  doc=prepared:plot
          files=(map @tas csv-table:plot)
          rels=(list [src=obelisk-source:plot table=csv-table:plot])
      ==
  ^-  (each (map @tas csv-table:plot) (list located:plot))
  =/  =path  path.source.doc
  =/  out=(map @tas csv-table:plot)  files
  |-  ^-  (each (map @tas csv-table:plot) (list located:plot))
  ?~  rels  [%& out]
  ?:  (~(has by out) name.src.i.rels)
    [%| (fail path [1 1] (rap 3 ~['source ' name.src.i.rels ' is declared twice']))]
  $(rels t.rels, out (~(put by out) name.src.i.rels table.i.rels))
+|  %csv-files
::
++  csv-path
  ::  whether a source is a CSV file rather than a chart document
  ::
  |=  =path
  ^-  ?
  ?~  path  |
  =(%csv (rear path))
::
++  csv-run
  ::  a CSV file, shown as a table: its columns in header order
  ::
  |=  =source:plot
  ^-  (each output:plot (list located:plot))
  =/  parsed  (parse:csv text.source)
  ?:  ?=(%| -.parsed)  [%| (fail path.source [1 1] p.parsed)]
  =/  names=(list @t)  (names:csv text.source)
  =/  cols=(list (list val:plot))
    (turn names |=(n=@t (as-vals:csv (~(got by p.parsed) n))))
  =/  chart=chart:plot
    (table:lib ~[[%values [%t names]]] ~[[%values [%val2 cols]]] ~)
  [%& (en-chart:pj chart) ~]
+|  %errors
::
++  refuse
  ::  the scry gate for documents: every read is blocked
  ::
  |=(^ `(unit (unit))`~)
::
++  fail
  |=  [=path at=hair text=@t]
  ^-  (list located:plot)
  ~[[path p.at q.at text]]
::
++  failed
  ::  a failed run: a compile error located by compiling again with
  ::  source hints, else a runtime error with the run's own messages
  ::
  |=  [doc=prepared:plot sub=vase trace=(list [@ta *])]
  ^-  (list located:plot)
  =/  =path  path.source.doc
  =/  hinted  (hinted-code source.doc)
  =/  compile=tone
    ?~  hinted  [%0 ~]
    (mink [|.((~(mint ut p.sub) %noun u.hinted)) %9 2 %0 1] refuse)
  ?.  ?=(%2 -.compile)
    =/  told  (read-trace path trace)
    (fail path [1 1] (summary 'evaluation failed' texts.told))
  =/  told  (read-trace path trace.compile)
  =/  unknown=(list @tas)
    ?~  span.told  ~
    (unknown-terms (span-text text.source.doc u.span.told))
  ::  an unknown term places the error better than the failing span
  ::
  =/  at=hair
    ?^  unknown  (find-term text.source.doc i.unknown)
    ?~(span.told [1 1] p.u.span.told)
  =/  texts
    ?~  unknown  texts.told
    %+  weld  texts.told
    %+  turn  unknown
    |=(t=@tas (rap 3 ~['%' t ' is not a plot tag or value']))
  (fail path at (summary 'compile failed' texts))
::
++  hinted-code
  ::  the body parsed again with source-location hints
  ::
  |=  =source:plot
  ^-  (unit hoon)
  =/  header  (header-rule [1 1] (trip text.source))
  ?~  q.header  ~
  =/  parsed
    ((full (ifix [gay gay] tall:(vang & path.source))) q.u.q.header)
  ?~(q.parsed ~ `p.u.q.parsed)
::
++  summary
  |=  [head=@t texts=(list @t)]
  ^-  @t
  ?~  texts  head
  (rap 3 (join '; ' texts))
::
++  read-trace
  ::  messages and the innermost location in this document, from a raw
  ::  trace. Cords are kept, traps that render a type are skipped
  ::  unrun, other traps are run and rendered on one line.
  ::
  |=  [=path trace=(list [@ta *])]
  ^-  [span=(unit pint) texts=(list @t)]
  =|  span=(unit pint)
  =|  texts=(list @t)
  |-  ^-  [span=(unit pint) texts=(list @t)]
  ?~  trace  [span (flop texts)]
  =/  [tag=@ta dat=*]  i.trace
  ?:  =(%spot tag)
    =/  s  ((soft spot) dat)
    =?  span  &(?=(~ span) ?=(^ s) =(path p.u.s))  `q.u.s
    $(trace t.trace)
  ?.  =(%mean tag)  $(trace t.trace)
  ?@  dat  $(trace t.trace, texts (keep texts dat))
  ?:  (renders-type dat)  $(trace t.trace)
  =/  ran  (mink [dat %9 2 %0 1] refuse)
  ?.  ?=(%0 -.ran)  $(trace t.trace)
  =/  tan  ((soft tank) product.ran)
  ?~  tan  $(trace t.trace)
  =/  text=@t  (crip ~(ram re u.tan))
  =/  here  (location path text)
  ?^  here
    $(trace t.trace, span ?~(span here span))
  $(trace t.trace, texts (keep texts text))
::
++  keep
  ::  a message, once, and no longer than message-max
  ::
  |=  [texts=(list @t) text=@t]
  ^-  (list @t)
  =/  short
    ?:((gth (met 3 text) message-max) (end [3 message-max] text) text)
  ?:  (lien texts |=(t=@t =(t short)))  texts
  [short texts]
::
++  renders-type
  ::  a trap whose formula names %need or %have renders a type: -need
  ::  and -have from the compiler's nest check. Only the formula is
  ::  searched, never the payload (it holds the compiler).
  ::
  |=  trap=*
  ^-  ?
  ?@  trap  |
  =/  todo=(list *)  ~[-.trap]
  =/  seen  0
  |-  ^-  ?
  ?~  todo  |
  ?:  (gth seen 20.000)  &
  =/  n  i.todo
  ?@  n  $(todo t.todo, seen +(seen))
  ?:  &(=(1 -.n) ?|(=(%need +.n) =(%have +.n)))  &
  $(todo [-.n +.n t.todo], seen +(seen))
::
++  location
  ::  "/path::[r c].[r c]>" for this document's path, as a span
  ::
  |=  [=path text=@t]
  ^-  (unit pint)
  =/  prefix  (rap 3 ~[(crip (spud path)) '::'])
  =/  n  (met 3 prefix)
  ?.  =(prefix (end [3 n] text))  ~
  =/  pair  ;~(plug ;~(pfix sel dem) ;~(pfix ace dem))
  =/  rule
    ;~(plug ;~(sfix pair ser) ;~(pfix dot ;~(sfix pair ;~(plug ser gar))))
  (rush (rsh [3 n] text) rule)
::
++  span-text
  ::  the source text a span covers
  ::
  |=  [text=@t span=pint]
  ^-  tape
  =/  lines  (to-wain:format text)
  =/  [[r1=@ud c1=@ud] [r2=@ud c2=@ud]]  span
  ?:  |(=(0 r1) (gth r1 (lent lines)) (lth r2 r1))  ~
  =/  rows  (slag (dec r1) (scag r2 lines))
  ::  from the first row's column; the last row is kept whole
  ::
  (slag (dec (max 1 c1)) (trip (of-wain:format rows)))
::
++  unknown-terms
  ::  %terms in some text that no mold, trace or enumeration knows
  ::
  |=  text=tape
  ^-  (list @tas)
  =/  terms  (scan-terms text)
  ?:  =(~ terms)  ~
  =/  known  known-terms
  =|  out=(list @tas)
  |-  ^-  (list @tas)
  ?~  terms  (flop out)
  ?:  |((~(has in known) i.terms) (lien out |=(t=@tas =(t i.terms))))
    $(terms t.terms)
  $(terms t.terms, out [i.terms out])
::
++  scan-terms
  |=  text=tape
  ^-  (list @tas)
  =/  word  ;~(pfix cen sym)
  =|  out=(list @tas)
  |-  ^-  (list @tas)
  ?~  text  (flop out)
  ?.  =('%' i.text)  $(text t.text)
  =/  got  (word [1 1] text)
  ?~  q.got  $(text t.text)
  $(text q.q.u.q.got, out [p.u.q.got out])
::
++  known-terms
  ::  every tag, trace kind and enumeration term, and the value molds'
  ::  own cases
  ::
  ^-  (set @tas)
  =/  tab  tables:pj
  =/  tags=(list @tas)
    %-  zing
    %+  turn  ~(val by molds.tab)
    |=(m=(map @tas [@t kind:plot]) ~(tap in ~(key by m)))
  =/  terms=(list @tas)
    %-  zing
    %+  turn  ~(val by enums.tab)
    |=(m=(map @tas json) ~(tap in ~(key by m)))
  =/  own=(list @tas)
    :~  %one  %all  %text  %num  %rd  %sd  %da  %t  %f  %val  %rd2  %val2
        %bdata  %json  %hex  %rgb  %rgba  %name  %css  %data  %named
        %stops  %x  %y  %xy  %n  %d  %null  %raw  %template  %scatter
    ==
  (silt :(weld tags terms ~(tap in ~(key by types.tab)) own))
::
++  find-term
  ::  where %term first appears in the source
  ::
  |=  [text=@t term=@tas]
  ^-  hair
  =/  needle  (trip (cat 3 '%' term))
  =/  lines  (to-wain:format text)
  =/  row  1
  |-  ^-  hair
  ?~  lines  [1 1]
  =/  at  (find needle (trip i.lines))
  ?^  at  [row +(u.at)]
  $(lines t.lines, row +(row))
::
++  find-value
  ::  where a value first appears in the source, as %term or 'text'
  ::
  |=  [text=@t value=@t]
  ^-  hair
  =/  lines  (to-wain:format text)
  =/  needles=(list tape)  ~[(trip (cat 3 '%' value)) "'{(trip value)}'"]
  =/  row  1
  |-  ^-  hair
  ?~  lines  [1 1]
  =/  line  (trip i.lines)
  =/  at  (roll needles |=([n=tape a=(unit @ud)] ?^(a a (find n line))))
  ?^  at  [row +(u.at)]
  $(lines t.lines, row +(row))
::
++  diagnose
  ::  why a product is not a chart:plot, from the table; the offending
  ::  term, when there is one, places the error
  ::
  |=  noun=*
  ^-  [term=(unit @tas) text=@t]
  =/  tab  tables:pj
  =/  not  [~ 'the document does not produce a chart:plot']
  ?.  ?=([* * * * *] noun)  not
  =/  traces  -.noun
  |-  ^-  [term=(unit @tas) text=@t]
  ?@  traces
    =/  lay  (bad-attrs tab %layout +<.noun)
    ?^  lay  u.lay
    =/  cfg  (bad-attrs tab %config +>-.noun)
    ?^  cfg  u.cfg
    not
  =/  t  -.traces
  ?.  ?=([@ *] t)  [~ 'a trace is not [%kind attributes]']
  ?.  (~(has by molds.tab) -.t)
    [`;;(@tas -.t) (rap 3 ~['%' ;;(@t -.t) ' is not a trace kind'])]
  =/  bad  (bad-attrs tab -.t +.t)
  ?^  bad  u.bad
  $(traces +.traces)
::
++  bad-attrs
  |=  [tab=_tables:pj mold=@tas attrs=*]
  ^-  (unit [term=(unit @tas) text=@t])
  =/  rows  (~(got by molds.tab) mold)
  |-  ^-  (unit [term=(unit @tas) text=@t])
  ?@  attrs  ~
  =/  a  -.attrs
  ?.  ?=([@ *] a)
    `[~ (rap 3 ~['an attribute of ' mold ' is not [%tag value]'])]
  ?:  =(%raw -.a)  $(attrs +.attrs)
  =/  tag  ;;(@tas -.a)
  =/  row  (~(get by rows) tag)
  ?~  row  `[`tag (rap 3 ~['%' tag ' is not a ' mold ' attribute'])]
  =/  inner=(unit [term=(unit @tas) text=@t])
    ?+  -.kind.u.row  ~
      %obj      (bad-attrs tab p.kind.u.row +.a)
      %subplot  ?.(?=([@ *] +.a) ~ (bad-attrs tab q.kind.u.row +>.a))
    ::
        %enum
      =/  terms  (~(got by enums.tab) p.kind.u.row)
      ?.  ?=(@ +.a)  ~
      ?:  (~(has by terms) +.a)  ~
      =/  v  ;;(@tas +.a)
      `[`v (rap 3 ~['%' v ' is not a value of %' tag])]
    ==
  ?^  inner  inner
  $(attrs +.attrs)
--
