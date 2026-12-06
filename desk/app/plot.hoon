::  %plot: chart state, evaluation and the noun API; binds no Eyre routes.
::
::    %run queues a chart document. A Behn tick does one step of the
::    active job: parse it, then read its imports from Clay at one
::    pinned revision, then compile and evaluate it, both steps under
::    the %jinx CPU limit. A document's %obelisk relations are watched
::    first (lib/plot-obelisk.hoon); their replies arrive on %on-agent. A tick the runtime aborts (the limit, memory
::    exhaustion, Ctrl-C) comes back as an error wake; the next wake
::    reports the job as stopped and never retries it. Each result goes
::    to /result/[uid] as one %plot-update fact, then a kick: watch
::    before poking. Jobs are never saved.
::
::    Named charts are figures local agents publish with %put, %patch,
::    %add-traces and %delete (lib/plot-named.hoon); a refused change
::    is a nack with its reason. Each change is a %plot-update fact on
::    /charts and /chart/[name]; a new watcher of /charts gets the
::    listing first, of /chart/[name] the chart. Scry /x/charts and
::    /x/chart/[name] with the noun or json mark; a missing chart is
::    %deleted. Pokes, watches and scries are our ship's only.
::
/-  plot
/+  default-agent, dbug, build=plot-build, job=plot-job, named=plot-named,
  obelisk=plot-obelisk
|%
+$  card  card:agent:gall
::
++  result
  |=  [uid=@ta out=(each output:plot (list located:plot))]
  ^-  (list card)
  =/  =path  /result/[uid]
  :~  [%give %fact ~[path] %plot-update !>(`update:plot`[%result uid out])]
      [%give %kick ~[path] ~]
  ==
::
++  give-update
  |=  [paths=(list path) =update:plot]
  ^-  card
  [%give %fact paths %plot-update !>(update)]
::
++  refused
  |=  [uid=@ta text=@t]
  ^-  (list card)
  (result uid [%| ~[[/ 1 1 text]]])
::
++  wake
  ::  a tick soon, if there is work and none is due
  ::
  |=  [now=@da run=jobs:plot]
  ^-  [(list card) jobs:plot]
  ?:  |(?=(^ timer.run) !(busy:job run))  [~ run]
  =/  token  next-token.run
  =/  when  (add now (div ~s1 100))
  :-  ~[[%pass /tick/(scot %ud token) %arvo %b %wait when]]
  run(next-token +(token), timer `[token when])
::
++  step
  ::  one tick's work on the active job
  ::
  |=  [=bowl:gall =settings:plot run=jobs:plot]
  ^-  [(list card) jobs:plot]
  =/  limit  limit.settings
  =.  run  (activate:job run)
  =/  active  active.run
  ?~  active  [~ run]
  =/  =job:plot  job.u.active
  =/  work  work.u.active
  ?-    -.work
      %reading  [~ run]
  ::
      %start
    ?:  (csv-path:build path.source.job)
      =/  out  ~>(%jinx.limit (csv-run:build source.job))
      [(result uid.job out) run(active ~)]
    =/  got  ~>(%jinx.limit (prepare:build source.job))
    ?:  ?=(%| -.got)  [(result uid.job got) run(active ~)]
    =/  doc  p.got
    ?~  deps.doc  [~ run(active `[job %ready doc ~])]
    =/  root  /(scot %p our.bowl)/plot/(scot %da now.bowl)
    =/  rev  ud:.^(cass:clay %cw root)
    =/  token  next-token.run
    =/  reads  (requests:build our.bowl rev doc)
    =/  cards=(list card)
      =/  i  0
      |-  ^-  (list card)
      ?~  reads  ~
      :_  $(reads t.reads, i +(i))
      [%pass /read/(scot %ud token)/(scot %ud i) %arvo %c %warp i.reads]
    [cards run(next-token +(token), active `[job %reading doc token ~])]
  ::
      %ready
    =/  net  [remote-tiles remote-symbols]:settings
    =/  decl  ~>(%jinx.limit (declared:build doc.work imports.work))
    ?:  ?=(%| -.decl)  [(result uid.job [%| p.decl]) run(active ~)]
    =/  files=(list csv-source:plot)  -.p.decl
    =/  rels=(list obelisk-source:plot)  +.p.decl
    ::  each declared file, read at the pinned revision, as a table
    =/  rev  ud:.^(cass:clay %cw /(scot %p our.bowl)/plot/(scot %da now.bowl))
    =/  texts=(list [src=csv-source:plot text=(unit @t)])
      %+  turn  files
      |=  src=csv-source:plot
      ^-  [src=csv-source:plot text=(unit @t)]
      =/  file=path  (welp /(scot %p our.bowl)/plot/(scot %ud rev) path.src)
      ::  a missing file is no text: reading it would abort the event
      ::
      :-  src
      ?.  .^(? %cu file)  ~
      `.^(@t %cx file)
    =/  tabs  (csv-tables:build doc.work texts)
    ?:  ?=(%| -.tabs)  [(result uid.job [%| p.tabs]) run(active ~)]
    ?:  =(~ rels)
      =/  out  ~>(%jinx.limit (run:build doc.work imports.work net p.tabs))
      [(result uid.job out) run(active ~)]
    ::  each relation, subscribed to; its fact is its table, then a kick
    ?.  (live:obelisk our.bowl now.bowl)
      [(result uid.job [%| ~[[path.source.job 1 1 absent:obelisk]]]) run(active ~)]
    =/  token  next-token.run
    =/  cards=(list card)
      %+  turn  (gulf 0 (dec (lent rels)))
      |=  i=@ud
      ^-  card
      :*  %pass  /relation/(scot %ud token)/(scot %ud i)  %agent
          [our.bowl %obelisk]  [%watch (path-of:obelisk (snag i rels))]
      ==
    :-  cards
    run(next-token +(token), active `[job %relations doc.work imports.work p.tabs rels token ~])
  ::
      %tabled
    =/  net  [remote-tiles remote-symbols]:settings
    =/  out  ~>(%jinx.limit (run:build doc.work imports.work net tables.work))
    [(result uid.job out) run(active ~)]
  ::
      %relations
    ::  awaiting %obelisk; its replies come in on %on-agent
    [~ run]
  ==
::
++  take-read
  ::  one import from Clay; the last one makes the job ready
  ::
  |=  [token=@ud i=@ud reply=riot:clay run=jobs:plot]
  ^-  [(list card) jobs:plot]
  =/  active  active.run
  ?~  active  [~ run]
  =/  work  work.u.active
  ?.  ?=(%reading -.work)  [~ run]
  ?.  =(token token.work)  [~ run]
  =/  uid  uid.job.u.active
  ?.  (lth i (lent deps.doc.work))  [~ run]
  =/  got  (import:build doc.work (snag i deps.doc.work) reply)
  ?:  ?=(%| -.got)  [(result uid got) run(active ~)]
  =.  got.work  (~(put by got.work) i p.got)
  =/  count  (lent deps.doc.work)
  ?.  =(count ~(wyt by got.work))
    [~ run(active `[job.u.active work])]
  =/  imports  (turn (gulf 0 (dec count)) ~(got by got.work))
  [~ run(active `[job.u.active %ready doc.work imports])]
::
++  take-relation
  ::  one %obelisk reply: a fact is the relation's table, a kick after
  ::  it ends the subscription; a nack or an unexpected kick is an error.
  ::  The document itself runs in a tick, under the CPU limit.
  ::
  |=  [token=@ud i=@ud =sign:agent:gall run=jobs:plot]
  ^-  [(list card) jobs:plot]
  =/  active  active.run
  ?~  active  [~ run]
  =/  work  work.u.active
  ?.  ?=(%relations -.work)  [~ run]
  ?.  =(token token.work)  [~ run]
  =/  uid  uid.job.u.active
  =/  where  path.source.job.u.active
  =/  src=obelisk-source:plot  (snag i rels.work)
  ?-    -.sign
      %watch-ack
    ?~  p.sign  [~ run]
    [(result uid [%| ~[[where 1 1 (refused:obelisk src)]]]) run(active ~)]
  ::
      %fact
    =/  got=(each csv-table:plot @t)  (table:obelisk src q.q.cage.sign)
    ?:  ?=(%| -.got)  [(result uid [%| ~[[where 1 1 p.got]]]) run(active ~)]
    =/  gots=(map @ud csv-table:plot)  (~(put by got.work) i p.got)
    ?:  =((lent rels.work) ~(wyt by gots))
      =/  rels-tables=(list [src=obelisk-source:plot table=csv-table:plot])
        %+  turn  (gulf 0 (dec (lent rels.work)))
        |=  n=@ud
        [(snag n rels.work) (~(got by gots) n)]
      =/  merged  (merge:build doc.work files.work rels-tables)
      ?:  ?=(%| -.merged)  [(result uid [%| p.merged]) run(active ~)]
      [~ run(active `[job.u.active %tabled doc.work imports.work p.merged])]
    [~ run(active `[job.u.active work(got gots)])]
  ::
      %kick
    ?:  (~(has by got.work) i)  [~ run]
    [(result uid [%| ~[[where 1 1 (refused:obelisk src)]]]) run(active ~)]
  ::
      %poke-ack  [~ run]
  ==
::
++  judge
  ::  report the job an aborted tick ran: past the CPU limit when the
  ::  tick ran at least that long, else out of memory or interrupted
  ::
  |=  [now=@da limit=@dr run=jobs:plot]
  ^-  [(list card) jobs:plot]
  =/  began  (fall aborted.run now)
  =.  aborted.run  ~
  =/  [who=(unit job:plot) next=jobs:plot]  (blame:job run)
  ?~  who  [~ next]
  =/  spent  (sub now (min now began))
  =/  text=@t
    ?:  (gte spent limit)
      'stopped: the document ran past its CPU limit'
    'stopped: the document ran out of memory or was interrupted'
  [(result uid.u.who [%| ~[[path.source.u.who 1 1 text]]]) next]
--
%-  agent:dbug
=|  [saved=state:plot run=jobs:plot]
=*  all  -
^-  agent:gall
|_  =bowl:gall
+*  this     .
    default  ~(. (default-agent this %n) bowl)
::
++  on-init  `this
++  on-save  !>(saved)
::
++  on-load
  ::  Unversioned: keep the old state when it still fits, else start empty.
  ::  Jobs are never saved.
  ::
  |=  old-vase=vase
  ^-  (quip card _this)
  =/  old=(unit state:plot)  (mole |.(!<(state:plot old-vase)))
  `this(saved (fall old *state:plot), run *jobs:plot)
::
++  on-poke
  |=  [=mark =vase]
  ^-  (quip card _this)
  ?>  =(src.bowl our.bowl)
  =/  cmd=command:plot
    ?+  mark  ~|(plot-bad-mark+mark !!)
      %plot-command  !<(command:plot vase)
      %noun          ;;(command:plot q.vase)
    ==
  ?-    -.cmd
      %run
    =/  new=job:plot  [uid.cmd source.cmd now.bowl]
    =/  got  (submit:job run new)
    ?:  ?=(%| -.got)  [(refused uid.cmd p.got) this]
    =/  [replaced=(list @ta) next=jobs:plot]  p.got
    =/  gone=(list card)
      (zing (turn replaced |=(u=@ta (refused u 'replaced by a newer run'))))
    =/  [cards=(list card) last=jobs:plot]  (wake now.bowl next)
    [(weld gone cards) this(run last)]
  ::
      %cancel
    =/  [found=? next=jobs:plot]  (cancel:job run uid.cmd)
    =/  [cards=(list card) last=jobs:plot]  (wake now.bowl next)
    :_  this(run last)
    ?.(found cards (weld (refused uid.cmd 'cancelled') cards))
  ::
      %settings
    ?>  (valid-settings:job settings.cmd)
    `this(settings.saved settings.cmd)
  ::
      ?(%put %patch %add-traces %delete)
    =/  got  (apply:named now.bowl charts.saved cmd)
    ?:  ?=(%| -.got)  ~|(p.got !!)
    =/  [charts=(map @ta chart-entry:plot) =update:plot]  p.got
    =/  name=@ta
      ?+  -.update  !!
        %chart    name.update
        %deleted  name.update
      ==
    :_  this(charts.saved charts)
    ~[(give-update ~[/charts /chart/[name]] update)]
  ==
::
++  on-watch
  |=  =path
  ^-  (quip card _this)
  ?>  =(src.bowl our.bowl)
  ?+    path  (on-watch:default path)
      [%result @ ~]  `this
  ::
      [%charts ~]
    :_  this
    ~[(give-update ~ [%charts (summaries:named charts.saved)])]
  ::
      [%chart @ ~]
    =/  entry  (~(get by charts.saved) i.t.path)
    :_  this
    ?~  entry  ~
    ~[(give-update ~ [%chart i.t.path u.entry])]
  ==
::
++  on-arvo
  ::  A tick wake does one step, or judges an abort; an error wake is the
  ::  runtime reporting that the previous tick's event was aborted.
  ::
  |=  [=wire =sign-arvo]
  ^-  (quip card _this)
  ?+    wire  (on-arvo:default wire sign-arvo)
      [%tick @ ~]
    =/  timer  timer.run
    ?~  timer  `this
    ?.  =((scot %ud token.u.timer) i.t.wire)  `this
    ?.  ?=([%behn %wake *] sign-arvo)  `this
    =/  next=jobs:plot  run(timer ~)
    ?^  error.sign-arvo
      =.  aborted.next  `(fall aborted.next when.u.timer)
      =/  [cards=(list card) last=jobs:plot]  (wake now.bowl next)
      [cards this(run last)]
    =/  limit  limit.settings.saved
    =/  [done=(list card) stepped=jobs:plot]
      ?^  aborted.next  (judge now.bowl limit next)
      (step bowl settings.saved next)
    =/  [more=(list card) last=jobs:plot]  (wake now.bowl stepped)
    [(weld done more) this(run last)]
  ::
      [%read @ @ ~]
    ?.  ?=([%clay %writ *] sign-arvo)  `this
    =/  token  (slav %ud i.t.wire)
    =/  i  (slav %ud i.t.t.wire)
    =/  [done=(list card) next=jobs:plot]  (take-read token i p.sign-arvo run)
    =/  [more=(list card) last=jobs:plot]  (wake now.bowl next)
    [(weld done more) this(run last)]
  ==
::
++  on-peek
  |=  =path
  ^-  (unit (unit cage))
  ?+    path  (on-peek:default path)
      [%x %settings ~]  ``noun+!>(settings.saved)
  ::
      [%x %charts ~]
    =/  =update:plot  [%charts (summaries:named charts.saved)]
    ``plot-update+!>(update)
  ::
      [%x %chart @ ~]
    ::  a missing chart is %deleted, so a scry of it never fails
    =/  name  i.t.t.path
    =/  entry  (~(get by charts.saved) name)
    =/  =update:plot  ?~(entry [%deleted name] [%chart name u.entry])
    ``plot-update+!>(update)
  ==
::
++  on-leave  on-leave:default
++  on-agent
  ::  %obelisk's replies to the relation subscriptions of a job
  ::
  |=  [=wire =sign:agent:gall]
  ^-  (quip card _this)
  ?+    wire  (on-agent:default wire sign)
      [%relation @ @ ~]
    =/  token  (slav %ud i.t.wire)
    =/  i  (slav %ud i.t.t.wire)
    =/  [done=(list card) next=jobs:plot]  (take-relation token i sign run)
    =/  [more=(list card) last=jobs:plot]  (wake now.bowl next)
    [(weld done more) this(run last)]
  ==
++  on-fail   on-fail:default
--
