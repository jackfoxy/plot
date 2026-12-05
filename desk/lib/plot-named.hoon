::  plot-named: named charts, as local agents publish them to %plot
::
::    +apply is one named-chart command as a pure step: the new chart
::    map and the update to send, or why the command is refused. A
::    figure is plot JSON, stored as given once it decodes as a chart;
::    the web agent completes it on the way to the browser.
::
::    %patch is a JSON merge patch (RFC 7396): objects merge, null
::    removes a key, anything else replaces. %patch and %add-traces
::    apply only at the chart's current rev; every change adds one.
::
::  Example:
::    (apply ~2026.12.4 ~ [%put %sales (need (de:json:html '{"data":[]}'))])
::
/-  plot
/+  pj=plot-json
|%
+|  %limits
::
++  chart-max  100
++  name-max  64
++  figure-max  8.388.608
::
+|  %commands
::
++  apply
  |=  [now=@da charts=(map @ta chart-entry:plot) cmd=command:plot]
  ^-  (each [(map @ta chart-entry:plot) update:plot] @t)
  ?+    -.cmd  [%| 'not a named-chart command']
      %put
    =/  why  (bad-name name.cmd)
    ?^  why  [%| u.why]
    =/  old  (~(get by charts) name.cmd)
    ?:  &(?=(~ old) (gte ~(wyt by charts) chart-max))
      [%| 'too many named charts: 100 at most']
    =/  why  (bad-figure figure.cmd)
    ?^  why  [%| u.why]
    =/  =chart-entry:plot
      ?~  old  [figure.cmd 1 now now]
      [figure.cmd +(rev.u.old) created.u.old now]
    (stored charts name.cmd chart-entry)
  ::
      %patch
    =/  old  (current charts name.cmd rev.cmd)
    ?:  ?=(%| -.old)  old
    =/  next  (merge-patch figure.p.old patch.cmd)
    =/  why  (bad-figure next)
    ?^  why  [%| u.why]
    (stored charts name.cmd [next +(rev.p.old) created.p.old now])
  ::
      %add-traces
    =/  old  (current charts name.cmd rev.cmd)
    ?:  ?=(%| -.old)  old
    =/  fig  figure.p.old
    ?.  ?=([%o *] fig)  [%| 'the stored figure is not an object']
    =/  data=json  (~(gut by p.fig) 'data' [%a ~])
    ?.  ?=([%a *] data)  [%| 'the stored figure has no data array']
    =/  next=json
      o+(~(put by p.fig) 'data' a+(weld p.data traces.cmd))
    =/  why  (bad-figure next)
    ?^  why  [%| u.why]
    (stored charts name.cmd [next +(rev.p.old) created.p.old now])
  ::
      %delete
    ?.  (~(has by charts) name.cmd)
      [%| (cat 3 'no chart named ' name.cmd)]
    [%& (~(del by charts) name.cmd) [%deleted name.cmd]]
  ==
::
++  current
  ::  the chart a %patch or %add-traces changes, at its rev
  ::
  |=  [charts=(map @ta chart-entry:plot) name=@ta rev=@ud]
  ^-  (each chart-entry:plot @t)
  =/  old  (~(get by charts) name)
  ?~  old  [%| (cat 3 'no chart named ' name)]
  ?.  =(rev rev.u.old)
    =/  have  (crip (a-co:co rev.u.old))
    [%| (rap 3 ~['revision conflict: ' name ' is at rev ' have])]
  [%& u.old]
::
++  stored
  |=  [charts=(map @ta chart-entry:plot) name=@ta entry=chart-entry:plot]
  ^-  (each [(map @ta chart-entry:plot) update:plot] @t)
  [%& (~(put by charts) name entry) [%chart name entry]]
::
++  bad-name
  |=  name=@ta
  ^-  (unit @t)
  ?:  =('' name)  `'a chart name cannot be empty'
  ?:  (gth (met 3 name) name-max)  `'a chart name is 64 bytes at most'
  ?.  ((sane %ta) name)  `'a chart name is URL-safe text (@ta)'
  ~
::
++  bad-figure
  ::  why a figure cannot be stored: too large, or not a chart
  ::
  |=  figure=json
  ^-  (unit @t)
  ?:  (gth (met 3 (en:json:html figure)) figure-max)
    `'the figure is larger than 8 MiB'
  =/  decoded  (de-chart:pj figure)
  ?:  ?=(%& -.decoded)  ~
  `'the figure is not a plotly figure Plot can read'
::
++  merge-patch
  ::  RFC 7396: patch into target
  ::
  |=  [target=json patch=json]
  ^-  json
  ?.  ?=([%o *] patch)  patch
  =/  base=(map @t json)  ?:(?=([%o *] target) p.target ~)
  :-  %o
  %+  roll  ~(tap by p.patch)
  |=  [[k=@t v=json] acc=_base]
  ?~  v  (~(del by acc) k)
  (~(put by acc) k (merge-patch (~(gut by acc) k ~) v))
::
+|  %listing
::
++  summaries
  ::  every named chart, by name
  ::
  |=  charts=(map @ta chart-entry:plot)
  ^-  (list chart-summary:plot)
  %+  sort
    %+  turn  ~(tap by charts)
    |=  [name=@ta e=chart-entry:plot]
    ^-  chart-summary:plot
    [name rev.e created.e updated.e]
  |=([a=chart-summary:plot b=chart-summary:plot] (aor name.a name.b))
::
+|  %json
::
++  update-json
  ::  a %plot-update as JSON, for the mark
  ::
  |=  u=update:plot
  ^-  json
  =*  en  enjs:format
  %-  pairs:en
  ?-    -.u
      %result
    =/  out  result.u
    :*  type+s+'result'
        uid+s+uid.u
        ok+b+?=(%& -.out)
        ?:  ?=(%& -.out)  ~[figure+figure.p.out]
        :_  ~
        :-  %errors
        :-  %a
        %+  turn  p.out
        |=  e=located:plot
        %-  pairs:en
        :~  path+s+(spat path.e)
            row+(numb:en row.e)
            column+(numb:en col.e)
            text+s+text.e
        ==
    ==
  ::
      %charts
    ~[type+s+'charts' charts+a+(turn charts.u summary-json)]
  ::
      %chart
    :~  type+s+'chart'
        name+s+name.u
        rev+(numb:en rev.entry.u)
        created+(time:en created.entry.u)
        updated+(time:en updated.entry.u)
        figure+figure.entry.u
    ==
  ::
      %deleted
    ~[type+s+'deleted' name+s+name.u]
  ==
::
++  summary-json
  |=  c=chart-summary:plot
  ^-  json
  =*  en  enjs:format
  %-  pairs:en
  :~  name+s+name.c
      rev+(numb:en rev.c)
      created+(time:en created.c)
      updated+(time:en updated.c)
  ==
--
