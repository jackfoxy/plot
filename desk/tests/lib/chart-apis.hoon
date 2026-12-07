::  chart-apis: Plotly.NET tests/CoreTests/ChartAPIs (Combine, WithAxis),
::  ported to %plot
::
::    Combine: Plotly.NET's Chart.combine appends the layouts' annotations,
::    shapes, images, sliders, hidden labels and selections. %plot's
::    combine:lib gives arrays the later chart's value; these cases expect
::    that.
::
::    WithAxis: GenericChart.mapLayout sets an axis object whole; here
::    that is set-axis:lib (or set-scene:lib for the z axis). setAxis with
::    Combine is with-x-axis:lib and friends.
::
/-  plot
/+  test, lib=plot
/=  tc  /tests/lib/plot-test-charts
|%
+|  %combine
::
++  layout-one
  ^-  layout:plot
  :~  [%annotations ~[~[[%text 'test']]]]
      [%shapes ~[~[[%x0 [%n .~42]]]]]
      [%images ~[~[[%name 'image1']]]]
      [%sliders ~[~[[%x .~1337]]]]
      [%hidden-labels [%t ~['first']]]
      [%selections ~[~[[%x0 [%n .~42]]]]]
  ==
::
++  layout-two
  ^-  layout:plot
  :~  [%annotations ~[~[[%text 'another one']]]]
      [%shapes ~[~[[%x0 [%n .~69]]]]]
      [%images ~[~[[%name 'image2']]]]
      [%sliders ~[~[[%x .~5002]]]]
      [%hidden-labels [%t ~['second']]]
      [%selections ~[~[[%x0 [%n .~69]]]]]
  ==
::
++  combined
  ^-  chart:plot
  %-  combine:lib
  :~  ((with-layout:lib layout-one) invisible:lib)
      ((with-layout:lib layout-two) invisible:lib)
  ==
::
++  combined-field
  |=  key=@t
  ^-  json
  (field:tc key (layout-of:tc combined))
::
++  test-combine-annotations
  %+  json-is:tc  '[{"text":"another one"}]'
  (combined-field 'annotations')
::
++  test-combine-shapes
  (json-is:tc '[{"x0":69}]' (combined-field 'shapes'))
::
++  test-combine-images
  (json-is:tc '[{"name":"image2"}]' (combined-field 'images'))
::
++  test-combine-sliders
  (json-is:tc '[{"x":5002}]' (combined-field 'sliders'))
::
++  test-combine-hidden-labels
  (json-is:tc '["second"]' (combined-field 'hiddenlabels'))
::
++  test-combine-selections
  (json-is:tc '[{"x0":69}]' (combined-field 'selections'))
::
+|  %with-axis
::
++  axis-one  `linear-axis:plot`~[[%title ~[[%text 'soos']]]]
++  axis-two  `linear-axis:plot`~[[%title ~[[%text 'saas'] [%x .~1] [%y .~2]]]]
++  axis-combined
  `linear-axis:plot`~[[%title ~[[%text 'soos'] [%x .~1] [%y .~2]]]]
::
++  with-x  |=(a=linear-axis:plot ((set-axis:lib %x-axis 1 a) invisible:lib))
++  with-y  |=(a=linear-axis:plot ((set-axis:lib %y-axis 1 a) invisible:lib))
++  with-z
  |=(a=linear-axis:plot ((set-scene:lib 1 ~[[%z-axis a]]) invisible:lib))
::
++  same
  ::  two charts give the same figure
  ::
  |=  [expected=chart:plot actual=chart:plot]
  ^-  tang
  (expect-eq:test !>((figure:tc expected)) !>((figure:tc actual)))
::
++  test-set-axis-combines-x
  %+  same  (with-x axis-combined)
  ((with-x-axis:lib 1 axis-one) (with-x axis-two))
::
++  test-set-axis-replaces-x
  %+  same  (with-x axis-one)
  ((set-axis:lib %x-axis 1 axis-one) (with-x axis-two))
::
++  test-set-axis-combines-y
  %+  same  (with-y axis-combined)
  ((with-y-axis:lib 1 axis-one) (with-y axis-two))
::
++  test-set-axis-replaces-y
  %+  same  (with-y axis-one)
  ((set-axis:lib %y-axis 1 axis-one) (with-y axis-two))
::
++  test-set-axis-combines-z
  %+  same  (with-z axis-combined)
  ((with-z-axis:lib 1 axis-one) (with-z axis-two))
::
++  test-set-axis-replaces-z
  %+  same  (with-z axis-one)
  ((set-scene:lib 1 ~[[%z-axis axis-one]]) (with-z axis-two))
::
++  test-with-x-axis-combines
  %+  same  (with-x axis-combined)
  ((with-x-axis:lib 1 axis-one) (with-x axis-two))
::
++  test-with-y-axis-combines
  %+  same  (with-y axis-combined)
  ((with-y-axis:lib 1 axis-one) (with-y axis-two))
::
++  test-with-z-axis-combines
  %+  same  (with-z axis-combined)
  ((with-z-axis:lib 1 axis-one) (with-z axis-two))
::
++  test-with-x-axis-style
  %+  same  (with-x axis-combined)
  ((with-x-axis:lib 1 ~[[%title ~[[%text 'soos']]]]) (with-x axis-two))
::
++  test-with-y-axis-style
  %+  same  (with-y axis-combined)
  ((with-y-axis:lib 1 ~[[%title ~[[%text 'soos']]]]) (with-y axis-two))
::
++  test-with-z-axis-style
  %+  same  (with-z axis-combined)
  ((with-z-axis:lib 1 ~[[%title ~[[%text 'soos']]]]) (with-z axis-two))
--
