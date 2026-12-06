::  plot-job: the evaluation queue; one job at a time, nothing saved
::
::    A newer run of the same document replaces its queued run. The
::    agent does a job's work on Behn ticks, one step per tick, so an
::    aborted tick has one culprit: the active job, or the queue head
::    whose start the abort rolled back. It is never retried.
::
/-  plot
|%
++  queue-max  16
::
++  submit
  ::  queue a job: the uids of the runs it replaces, or why it is refused
  ::
  |=  [j=jobs:plot =job:plot]
  ^-  (each [replaced=(list @ta) jobs:plot] @t)
  =/  same  |=(q=job:plot =(path.source.q path.source.job))
  =/  replaced  (turn (skim queue.j same) |=(q=job:plot uid.q))
  =/  kept  (skip queue.j same)
  ?:  (gte (lent kept) queue-max)  [%| 'the evaluation queue is full']
  [%& replaced j(queue (snoc kept job))]
::
++  cancel
  ::  stop a queued or active job; found is | when no job has that uid
  ::
  |=  [j=jobs:plot uid=@ta]
  ^-  [found=? jobs:plot]
  =/  active  active.j
  ?:  &(?=(^ active) =(uid uid.job.u.active))
    [& j(active ~)]
  =/  kept  (skip queue.j |=(q=job:plot =(uid uid.q)))
  [!=((lent kept) (lent queue.j)) j(queue kept)]
::
++  activate
  ::  start the queue head, unless a job is active
  ::
  |=  j=jobs:plot
  ^-  jobs:plot
  ?^  active.j  j
  ?~  queue.j  j
  j(active `[i.queue.j %start ~], queue t.queue.j)
::
++  blame
  ::  the job an aborted tick ran, taken off the queue
  ::
  |=  j=jobs:plot
  ^-  [(unit job:plot) jobs:plot]
  ?^  active.j  [`job.u.active.j j(active ~)]
  ?~  queue.j  [~ j]
  [`i.queue.j j(queue t.queue.j)]
::
++  busy
  ::  whether a tick has work: a judgement, a queued job, or an active
  ::  job not waiting on Clay or %obelisk
  ::
  |=  j=jobs:plot
  ^-  ?
  ?|  ?=(^ aborted.j)
      ?=(^ queue.j)
      ?&(?=(^ active.j) !?=(?(%reading %relations) -.work.u.active.j))
  ==
::
++  valid-settings
  ::  a CPU limit from one second to one minute
  ::
  |=  s=settings:plot
  ^-  ?
  &((gte limit.s ~s1) (lte limit.s ~m1))
--
