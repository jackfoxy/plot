::  jinx-spike: does a %jinx CPU-limit abort kill the serf with the plot
::  molds in the subject? Unit 1 only; not part of the %plot desk.
::
::    :jinx-spike [%spin ~s2]   tight loop, no allocation
::    :jinx-spike [%grow ~s2]   loop that allocates as it runs
::    :jinx-spike [%slap ~s2]   loop compiled and run against the molds
::
/-  plot
/+  default-agent
^-  agent:gall
|_  =bowl:gall
+*  this     .
    default  ~(. (default-agent this %n) bowl)
::
++  on-init  `this
++  on-save  !>(~)
++  on-load  |=(old=vase `this)
::
++  on-poke
  |=  [=mark =vase]
  ^-  (quip card:agent:gall _this)
  ?.  ?=(%noun mark)  (on-poke:default mark vase)
  =+  !<([test=?(%spin %grow %slap) lim=@dr] vase)
  =/  n=@ud
    ?-    test
        %spin
      ~>  %jinx.lim
      =|  i=@ud
      |-  ^-  @ud
      $(i +(i))
    ::
        %grow
      ~>  %jinx.lim
      =|  l=(list @ud)
      |-  ^-  @ud
      $(l [(lent l) l])
    ::
        %slap
      ~>  %jinx.lim
      =/  v=^vase
        (slap !>(plot) (ream '=|  i=@ud  |-  ^-  @ud  $(i +(i))'))
      !<(@ud v)
    ==
  ~&  [%jinx-spike %finished n]
  `this
::
++  on-watch  on-watch:default
++  on-peek   on-peek:default
++  on-leave  on-leave:default
++  on-agent  on-agent:default
++  on-arvo   on-arvo:default
++  on-fail   on-fail:default
--
