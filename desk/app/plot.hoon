::  %plot: chart state, evaluation and the noun API; binds no Eyre routes.
::
::    Chart commands arrive in later units; %plot-web owns HTTP.
::
/-  plot
/+  default-agent, dbug
%-  agent:dbug
=|  state:plot
=*  state  -
^-  agent:gall
|_  =bowl:gall
+*  this     .
    default  ~(. (default-agent this %n) bowl)
::
++  on-init  `this
++  on-save  !>(state)
::
++  on-load
  ::  Unversioned: keep the old state when it still fits, else start empty.
  ::
  |=  old-vase=vase
  ^-  (quip card:agent:gall _this)
  =/  old=(unit state:plot)  (mole |.(!<(state:plot old-vase)))
  `this(state (fall old *state:plot))
::
++  on-poke   on-poke:default
++  on-watch  on-watch:default
++  on-peek   on-peek:default
++  on-leave  on-leave:default
++  on-agent  on-agent:default
++  on-arvo   on-arvo:default
++  on-fail   on-fail:default
--
