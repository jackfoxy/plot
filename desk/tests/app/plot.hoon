::  tests/app/plot: the %plot agent, called arm by arm
::
::    Pokes and watches come from our own ship unless a test says
::    otherwise. A %run is only queued here: its work is done on Behn
::    ticks that read Clay, which a unit test cannot answer.
::
/-  plot
/+  test
/=  agent  /app/plot
|%
+|  %helpers
::
++  bowl
  |=  [run=@ud now=@da]
  ^-  bowl:gall
  :*  [~zod ~zod %plot `path`(limo `path`/test-agent)]
      [~ ~ ~]
      [run `@uvJ`(shax run) now [~zod %plot ud+run]]
  ==
::
++  now  ~2000.1.1
::
++  fact
  ::  the paths and update of a %plot-update fact
  ::
  |=  =card:agent:gall
  ^-  [(list path) update:plot]
  ?>  ?=([%give %fact *] card)
  ?>  =(%plot-update p.cage.p.card)
  [paths.p.card !<(update:plot q.cage.p.card)]
::
++  peek
  ::  the vase an /x scry gives
  ::
  |=  [ag=agent:gall =path]
  ^-  vase
  q:(need (need (~(on-peek ag (bowl [0 now])) path)))
::
++  saved
  |=  ag=agent:gall
  ^-  state:plot
  !<(state:plot ~(on-save ag (bowl [0 now])))
::
++  figure
  |=  text=@t
  ^-  json
  (need (de:json:html text))
::
++  empty-figure  (figure '{"data":[]}')
++  title-patch  (figure '{"layout":{"title":{"text":"Sales"}}}')
::
++  put-sales
  ::  the agent with one named chart, sales, at rev 1
  ::
  ^-  agent:gall
  =^  mov  agent
    %+  ~(on-poke agent (bowl [1 now]))  %plot-command
    !>(`command:plot`[%put %sales empty-figure])
  agent
::
++  tick-card
  |=  [token=@ud at=@da]
  ^-  card:agent:gall
  [%pass /tick/(scot %ud token) %arvo %b %wait (add at (div ~s1 100))]
::
++  source
  ^-  source:plot
  [/charts/sales/plot 'line [1 2 3]']
::
+|  %lifecycle
::
++  test-on-init
  =^  mov  agent  ~(on-init agent (bowl [0 now]))
  ;:  weld
    (expect-eq:test !>(`(list card:agent:gall)`~) !>(mov))
    (expect-eq:test !>(*state:plot) !>((saved agent)))
  ==
::
++  test-on-save-default-settings
  %+  expect-eq:test  !>(`settings:plot`[| ~s5 | |])
  !>(settings:(saved agent))
::
++  test-on-load-keeps-state
  =/  ag  put-sales
  =/  old  ~(on-save ag (bowl [2 now]))
  =^  mov  agent  (~(on-load agent (bowl [3 now])) old)
  ;:  weld
    (expect-eq:test !>(`(list card:agent:gall)`~) !>(mov))
    (expect-eq:test !>(~[%sales]) !>(~(tap in ~(key by charts:(saved agent)))))
  ==
::
++  test-on-load-bad-state-starts-empty
  =^  mov  agent  (~(on-load agent (bowl [1 now])) !>([%junk 42]))
  ;:  weld
    (expect-eq:test !>(`(list card:agent:gall)`~) !>(mov))
    (expect-eq:test !>(*state:plot) !>((saved agent)))
  ==
::
+|  %access
::
++  test-foreign-poke-crashes
  =/  bol  (bowl [1 now])
  %-  expect-fail:test
  |.  %+  ~(on-poke agent bol(src ~nec))  %plot-command
      !>(`command:plot`[%settings [& ~s5 | |]])
::
++  test-foreign-watch-crashes
  =/  bol  (bowl [1 now])
  %-  expect-fail:test
  |.  (~(on-watch agent bol(src ~nec)) /charts)
::
++  test-bad-mark-crashes
  %-  expect-fail:test
  |.  %+  ~(on-poke agent (bowl [1 now]))  %json
      !>(`json`[%s 'run'])
::
++  test-noun-mark
  =^  mov  agent
    %+  ~(on-poke agent (bowl [1 now]))  %noun
    !>([%settings [& ~s10 | |]])
  ;:  weld
    (expect-eq:test !>(`(list card:agent:gall)`~) !>(mov))
    (expect-eq:test !>(`settings:plot`[& ~s10 | |]) !>(settings:(saved agent)))
  ==
::
++  test-noun-mark-not-a-command-crashes
  %-  expect-fail:test
  |.  %+  ~(on-poke agent (bowl [1 now]))  %noun
      !>([%launch %rockets])
::
+|  %settings
::
++  test-settings
  =/  new=settings:plot  [& ~m1 & |]
  =^  mov  agent
    %+  ~(on-poke agent (bowl [1 now]))  %plot-command
    !>(`command:plot`[%settings new])
  ;:  weld
    (expect-eq:test !>(`(list card:agent:gall)`~) !>(mov))
    (expect-eq:test !>(new) (peek agent /x/settings))
  ==
::
++  test-settings-shortest-limit
  =^  mov  agent
    %+  ~(on-poke agent (bowl [1 now]))  %plot-command
    !>(`command:plot`[%settings [| ~s1 | |]])
  (expect-eq:test !>(~s1) !>(limit:settings:(saved agent)))
::
++  test-settings-limit-too-short-crashes
  %-  expect-fail:test
  |.  %+  ~(on-poke agent (bowl [1 now]))  %plot-command
      !>(`command:plot`[%settings [| (div ~s1 2) | |]])
::
++  test-settings-limit-too-long-crashes
  %-  expect-fail:test
  |.  %+  ~(on-poke agent (bowl [1 now]))  %plot-command
      !>(`command:plot`[%settings [| (add ~m1 ~s1) | |]])
::
+|  %named-charts
::
++  test-put
  =^  mov  agent
    %+  ~(on-poke agent (bowl [1 now]))  %plot-command
    !>(`command:plot`[%put %sales empty-figure])
  =/  entry=chart-entry:plot  [empty-figure 1 now now]
  =/  want=[(list path) update:plot]
    [~[/charts /chart/sales] [%chart %sales entry]]
  ;:  weld
    (expect-eq:test !>(1) !>((lent mov)))
    (expect-eq:test !>(want) !>((fact (snag 0 mov))))
    %+  expect-eq:test  !>(`(unit chart-entry:plot)``entry)
    !>((~(get by charts:(saved agent)) %sales))
  ==
::
++  test-put-replaces
  =/  later  (add now ~h1)
  =/  ag  put-sales
  =/  fig  (figure '{"data":[{"type":"bar","x":["a"],"y":[1]}]}')
  =^  mov  ag
    %+  ~(on-poke ag (bowl [2 later]))  %plot-command
    !>(`command:plot`[%put %sales fig])
  %+  expect-eq:test
    !>(`(unit chart-entry:plot)``[fig 2 now later])
  !>((~(get by charts:(saved ag)) %sales))
::
++  test-put-bad-name-crashes
  %-  expect-fail:test
  |.  %+  ~(on-poke agent (bowl [1 now]))  %plot-command
      !>(`command:plot`[%put 'Bad Name' empty-figure])
::
++  test-put-empty-name-crashes
  %-  expect-fail:test
  |.  %+  ~(on-poke agent (bowl [1 now]))  %plot-command
      !>(`command:plot`[%put ~. empty-figure])
::
++  test-put-not-a-figure-crashes
  %-  expect-fail:test
  |.  %+  ~(on-poke agent (bowl [1 now]))  %plot-command
      !>(`command:plot`[%put %sales (figure '{"data":42}')])
::
++  test-patch
  =/  later  (add now ~h1)
  =/  ag  put-sales
  =^  mov  ag
    %+  ~(on-poke ag (bowl [2 later]))  %plot-command
    !>(`command:plot`[%patch %sales 1 title-patch])
  =/  merged  (figure '{"data":[],"layout":{"title":{"text":"Sales"}}}')
  =/  want=[(list path) update:plot]
    [~[/charts /chart/sales] [%chart %sales [merged 2 now later]]]
  ;:  weld
    (expect-eq:test !>(want) !>((fact (snag 0 mov))))
    (expect-eq:test !>(merged) !>(figure:(~(got by charts:(saved ag)) %sales)))
  ==
::
++  test-patch-null-removes
  =/  ag  put-sales
  =^  mov  ag
    %+  ~(on-poke ag (bowl [2 now]))  %plot-command
    !>(`command:plot`[%patch %sales 1 title-patch])
  =^  mov  ag
    %+  ~(on-poke ag (bowl [3 now]))  %plot-command
    !>(`command:plot`[%patch %sales 2 (figure '{"layout":null}')])
  =/  entry  (~(got by charts:(saved ag)) %sales)
  ;:  weld
    (expect-eq:test !>(empty-figure) !>(figure.entry))
    (expect-eq:test !>(3) !>(rev.entry))
  ==
::
++  test-patch-stale-rev-crashes
  =/  ag  put-sales
  %-  expect-fail:test
  |.  %+  ~(on-poke ag (bowl [2 now]))  %plot-command
      !>(`command:plot`[%patch %sales 0 (figure '{"layout":{}}')])
::
++  test-patch-missing-chart-crashes
  %-  expect-fail:test
  |.  %+  ~(on-poke agent (bowl [1 now]))  %plot-command
      !>(`command:plot`[%patch %sales 1 (figure '{"layout":{}}')])
::
++  test-add-traces
  =/  ag  put-sales
  =/  trace  (figure '{"type":"scatter","x":[1,2],"y":[3,4]}')
  =^  mov  ag
    %+  ~(on-poke ag (bowl [2 now]))  %plot-command
    !>(`command:plot`[%add-traces %sales 1 ~[trace trace]])
  =/  entry  (~(got by charts:(saved ag)) %sales)
  ;:  weld
    (expect-eq:test !>(1) !>((lent mov)))
    (expect-eq:test !>(2) !>(rev.entry))
    %+  expect-eq:test  !>(`json`[%o (my ~[['data' [%a ~[trace trace]]]])])
    !>(figure.entry)
  ==
::
++  test-add-traces-stale-rev-crashes
  =/  ag  put-sales
  %-  expect-fail:test
  |.  %+  ~(on-poke ag (bowl [2 now]))  %plot-command
      !>(`command:plot`[%add-traces %sales 2 ~])
::
++  test-delete
  =/  ag  put-sales
  =^  mov  ag
    %+  ~(on-poke ag (bowl [2 now]))  %plot-command
    !>(`command:plot`[%delete %sales])
  ;:  weld
    %+  expect-eq:test
      !>(`[(list path) update:plot]`[~[/charts /chart/sales] [%deleted %sales]])
    !>((fact (snag 0 mov)))
    (expect-eq:test !>(`update:plot`[%deleted %sales]) (peek ag /x/chart/sales))
    (expect-eq:test !>(`(map @ta chart-entry:plot)`~) !>(charts:(saved ag)))
  ==
::
++  test-delete-missing-crashes
  %-  expect-fail:test
  |.  %+  ~(on-poke agent (bowl [1 now]))  %plot-command
      !>(`command:plot`[%delete %sales])
::
+|  %scries
::
++  test-peek-charts-empty
  (expect-eq:test !>(`update:plot`[%charts ~]) (peek agent /x/charts))
::
++  test-peek-charts
  %+  expect-eq:test
    !>(`update:plot`[%charts ~[[%sales 1 now now]]])
  (peek put-sales /x/charts)
::
++  test-peek-chart
  %+  expect-eq:test
    !>(`update:plot`[%chart %sales [empty-figure 1 now now]])
  (peek put-sales /x/chart/sales)
::
++  test-peek-missing-chart-is-deleted
  %+  expect-eq:test
    !>(`update:plot`[%deleted %nothing])
  (peek agent /x/chart/nothing)
::
++  test-peek-charts-sorted
  =/  ag  put-sales
  =^  mov  ag
    %+  ~(on-poke ag (bowl [2 now]))  %plot-command
    !>(`command:plot`[%put %costs empty-figure])
  %+  expect-eq:test
    !>(`update:plot`[%charts ~[[%costs 1 now now] [%sales 1 now now]]])
  (peek ag /x/charts)
::
+|  %watches
::
++  test-watch-charts
  =/  ag  put-sales
  =^  mov  ag  (~(on-watch ag (bowl [2 now])) /charts)
  ;:  weld
    (expect-eq:test !>(1) !>((lent mov)))
    %+  expect-eq:test
      !>(`[(list path) update:plot]`[~ [%charts ~[[%sales 1 now now]]]])
    !>((fact (snag 0 mov)))
  ==
::
++  test-watch-chart
  =/  ag  put-sales
  =^  mov  ag  (~(on-watch ag (bowl [2 now])) /chart/sales)
  %+  expect-eq:test
    !>(`[(list path) update:plot]`[~ [%chart %sales [empty-figure 1 now now]]])
  !>((fact (snag 0 mov)))
::
++  test-watch-missing-chart
  =^  mov  agent  (~(on-watch agent (bowl [1 now])) /chart/sales)
  (expect-eq:test !>(`(list card:agent:gall)`~) !>(mov))
::
++  test-watch-result
  =^  mov  agent  (~(on-watch agent (bowl [1 now])) /result/job-1)
  (expect-eq:test !>(`(list card:agent:gall)`~) !>(mov))
::
++  test-watch-unknown-path-crashes
  %-  expect-fail:test
  |.  (~(on-watch agent (bowl [1 now])) /nowhere)
::
+|  %jobs
::
++  test-run-sets-tick
  =^  mov  agent
    %+  ~(on-poke agent (bowl [1 now]))  %plot-command
    !>(`command:plot`[%run %job-1 source])
  %+  expect-eq:test
    !>(`(list card:agent:gall)`~[(tick-card 0 now)])
  !>(mov)
::
++  test-run-twice-one-tick
  =^  mov  agent
    %+  ~(on-poke agent (bowl [1 now]))  %plot-command
    !>(`command:plot`[%run %job-1 source])
  =^  mov  agent
    %+  ~(on-poke agent (bowl [2 now]))  %plot-command
    !>(`command:plot`[%run %job-2 [/charts/costs/plot 'bar [1]']])
  (expect-eq:test !>(`(list card:agent:gall)`~) !>(mov))
::
++  test-run-replaces-queued-run
  =^  mov  agent
    %+  ~(on-poke agent (bowl [1 now]))  %plot-command
    !>(`command:plot`[%run %job-1 source])
  =^  mov  agent
    %+  ~(on-poke agent (bowl [2 now]))  %plot-command
    !>(`command:plot`[%run %job-2 source])
  =/  why=update:plot
    [%result %job-1 [%| ~[[/ 1 1 'replaced by a newer run']]]]
  ;:  weld
    (expect-eq:test !>(2) !>((lent mov)))
    %+  expect-eq:test  !>(`[(list path) update:plot]`[~[/result/job-1] why])
    !>((fact (snag 0 mov)))
    %+  expect-eq:test
      !>(`card:agent:gall`[%give %kick ~[/result/job-1] ~])
    !>((snag 1 mov))
  ==
::
++  test-cancel-queued
  =^  mov  agent
    %+  ~(on-poke agent (bowl [1 now]))  %plot-command
    !>(`command:plot`[%run %job-1 source])
  =^  mov  agent
    %+  ~(on-poke agent (bowl [2 now]))  %plot-command
    !>(`command:plot`[%cancel %job-1])
  =/  why=update:plot  [%result %job-1 [%| ~[[/ 1 1 'cancelled']]]]
  ;:  weld
    (expect-eq:test !>(2) !>((lent mov)))
    %+  expect-eq:test  !>(`[(list path) update:plot]`[~[/result/job-1] why])
    !>((fact (snag 0 mov)))
    %+  expect-eq:test
      !>(`card:agent:gall`[%give %kick ~[/result/job-1] ~])
    !>((snag 1 mov))
  ==
::
++  test-cancel-unknown
  =^  mov  agent
    %+  ~(on-poke agent (bowl [1 now]))  %plot-command
    !>(`command:plot`[%cancel %job-1])
  (expect-eq:test !>(`(list card:agent:gall)`~) !>(mov))
::
++  test-jobs-not-saved
  =^  mov  agent
    %+  ~(on-poke agent (bowl [1 now]))  %plot-command
    !>(`command:plot`[%run %job-1 source])
  =/  old  ~(on-save agent (bowl [2 now]))
  =^  mov  agent  (~(on-load agent (bowl [3 now])) old)
  ::  a fresh queue: a new run sets token 0 again
  =^  mov  agent
    %+  ~(on-poke agent (bowl [4 now]))  %plot-command
    !>(`command:plot`[%run %job-2 source])
  %+  expect-eq:test
    !>(`(list card:agent:gall)`~[(tick-card 0 now)])
  !>(mov)
--
