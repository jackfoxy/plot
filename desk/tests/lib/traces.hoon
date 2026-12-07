::  traces: Plotly.NET tests/CoreTests/Traces (TraceStaticMembers,
::  TraceStyle), ported to %plot
::
::    Trace.getX reads a style object from a trace; here it is the field
::    of the trace's figure JSON. Trace.setX is the matching chart
::    transform (set-marker:lib and friends), compared with the trace
::    built with the object. TraceStyle.Marker and .Line are with-marker
::    and with-line.
::
::    Not ported: TraceID (%plot has no trace-id classification), setDomain
::    and setStackGroup (no %plot transforms; the getters are ported).
::
/-  plot
/+  test, lib=plot
/=  tc  /tests/lib/plot-test-charts
|%
++  same
  |=  [expected=chart:plot actual=chart:plot]
  ^-  tang
  (expect-eq:test !>((figure:tc expected)) !>((figure:tc actual)))
::
++  red  `color:plot`[%name %red]
++  marker  `marker:plot`~[[%color %one red] [%opacity %one .~0]]
++  line  `line:plot`~[[%color %one red] [%width %one .~0]]
++  error  `error:plot`~[[%value .~2] [%symmetric &]]
::
++  empty-scatter  (one-trace:tc [%scatter ~])
++  empty-scatter-3d  (one-trace:tc [%scatter-3d ~])
::
++  trace-field
  |=  [key=@t c=chart:plot]
  ^-  json
  (field:tc key (trace-of:tc 0 c))
::
++  marker-trace  (one-trace:tc [%scatter ~[[%marker marker]]])
++  line-trace  (one-trace:tc [%scatter ~[[%line line]]])
++  x-error-trace  (one-trace:tc [%scatter-3d ~[[%x-error error]]])
++  y-error-trace  (one-trace:tc [%scatter-3d ~[[%y-error error]]])
++  z-error-trace  (one-trace:tc [%scatter-3d ~[[%z-error error]]])
++  color-axis-trace  (one-trace:tc [%heatmap ~[[%color-axis 69]]])
++  domain-trace  (one-trace:tc [%pie ~[[%domain ~[[%row 1] [%column 2]]]]])
++  stack-group-trace  (one-trace:tc [%scatter ~[[%stack-group 'soos']]])
::
++  test-get-marker
  %+  json-is:tc  '{"color":"red","opacity":0.0}'
                  (trace-field 'marker' marker-trace)
::
++  test-set-marker
  (same marker-trace ((set-marker:lib marker) empty-scatter))
::
++  test-get-line
  (json-is:tc '{"color":"red","width":0.0}' (trace-field 'line' line-trace))
::
++  test-set-line
  (same line-trace ((set-line:lib line) empty-scatter))
::
++  test-get-x-error
  %+  json-is:tc  '{"value":2.0,"symmetric":true}'
                  (trace-field 'error_x' x-error-trace)
::
++  test-set-x-error
  (same x-error-trace ((set-x-error:lib error) empty-scatter-3d))
::
++  test-get-y-error
  %+  json-is:tc  '{"value":2.0,"symmetric":true}'
                  (trace-field 'error_y' y-error-trace)
::
++  test-set-y-error
  (same y-error-trace ((set-y-error:lib error) empty-scatter-3d))
::
++  test-get-z-error
  %+  json-is:tc  '{"value":2.0,"symmetric":true}'
                  (trace-field 'error_z' z-error-trace)
::
++  test-set-z-error
  (same z-error-trace ((set-z-error:lib error) empty-scatter-3d))
::
++  test-get-color-axis-anchor
  (json-is:tc '"coloraxis69"' (trace-field 'coloraxis' color-axis-trace))
::
++  test-set-color-axis-anchor
  %+  same  color-axis-trace
  ((with-color-axis-anchor:lib 69) (one-trace:tc [%heatmap ~]))
::
++  test-get-domain
  (json-is:tc '{"row":1,"column":2}' (trace-field 'domain' domain-trace))
::
++  test-get-stack-group
  (json-is:tc '"soos"' (trace-field 'stackgroup' stack-group-trace))
::
::  TraceStyle
::
++  test-trace-style-marker
  (same marker-trace ((with-marker:lib marker) empty-scatter))
::
++  test-trace-style-line
  (same line-trace ((with-line:lib line) empty-scatter))
--
