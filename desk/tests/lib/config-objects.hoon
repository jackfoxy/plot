::  config-objects: Plotly.NET tests/CoreTests/ConfigObjects/Config, ported
::  to %plot
::
::    Each config field is read from a chart's figure config.
::
::    Not ported: showLink, linkText, sendData, showSources,
::    showEditInChartStudio, mapboxAccessToken and globalTransforms, which
::    plotly.js 4.3.1 no longer has.
::
::    Config.combine appends the mode bar button lists. %plot's
::    combine:lib gives arrays the later chart's value; these cases expect
::    that.
::
/-  plot
/+  test, lib=plot
/=  tc  /tests/lib/plot-test-charts
|%
++  config
  ^-  config:plot
  :~  [%static-plot |]
      [%typeset-math &]
      [%plotly-server-url 'myserver.me.meme']
      [%editable &]
      [%edits ~[[%annotation-position &] [%shape-position &]]]
      [%edit-selection &]
      [%autosizable &]
      [%responsive &]
      [%fill-frame &]
      [%frame-margins .~1.337]
      [%scroll-zoom ~[%true]]
      [%double-click %reset]
      [%double-click-delay .~1337]
      [%show-axis-drag-handles &]
      [%show-axis-range-entry-boxes &]
      [%show-tips &]
      [%display-mode-bar %true]
      [%show-send-to-cloud &]
      [%mode-bar-buttons-to-remove ~[%auto-scale-2d]]
      [%mode-bar-buttons-to-add ~[%drawcircle]]
      [%mode-bar-buttons ~[%drawclosedpath %drawopenpath %orbit-rotation]]
      [%to-image-button-options ~[[%format %svg] [%filename 'soos.svg']]]
      [%displaylogo &]
      [%watermark &]
      [%plot-gl-pixel-ratio .~1]
      [%set-background [%t 'function(x) => {return x}']]
      [%topojson-url 'myserver.me.meme']
      [%logging 2]
      [%notify-on-logging 2]
      [%queue-length 1.337]
      [%locale 'de-DE']
      [%locales (raw:tc '{"yes":"no"}')]
  ==
::
++  config-field
  |=  key=@t
  ^-  json
  (field:tc key (config-of:tc ((with-config:lib config) point-plain:tc)))
::
++  is
  |=  [key=@t expected=@t]
  ^-  tang
  (json-is:tc expected (config-field key))
::
++  test-static-plot  (is 'staticPlot' 'false')
++  test-typeset-math  (is 'typesetMath' 'true')
++  test-plotly-server-url  (is 'plotlyServerURL' '"myserver.me.meme"')
++  test-editable  (is 'editable' 'true')
++  test-edits  (is 'edits' '{"annotationPosition":true,"shapePosition":true}')
++  test-edit-selection  (is 'editSelection' 'true')
++  test-autosizable  (is 'autosizable' 'true')
++  test-responsive  (is 'responsive' 'true')
++  test-fill-frame  (is 'fillFrame' 'true')
++  test-frame-margins  (is 'frameMargins' '1.337')
++  test-scroll-zoom  (is 'scrollZoom' 'true')
++  test-double-click  (is 'doubleClick' '"reset"')
++  test-double-click-delay  (is 'doubleClickDelay' '1337')
++  test-show-axis-drag-handles  (is 'showAxisDragHandles' 'true')
++  test-show-axis-range-entry-boxes  (is 'showAxisRangeEntryBoxes' 'true')
++  test-show-tips  (is 'showTips' 'true')
++  test-display-mode-bar  (is 'displayModeBar' 'true')
++  test-show-send-to-cloud  (is 'showSendToCloud' 'true')
++  test-mode-bar-buttons-to-remove
  (is 'modeBarButtonsToRemove' '["autoScale2d"]')
++  test-mode-bar-buttons-to-add  (is 'modeBarButtonsToAdd' '["drawcircle"]')
::
++  test-mode-bar-buttons
  ::  %plot's mode bar buttons are one list; Plotly.NET groups them
  ::
  (is 'modeBarButtons' '["drawclosedpath","drawopenpath","orbitRotation"]')
::
++  test-to-image-button-options
  (is 'toImageButtonOptions' '{"format":"svg","filename":"soos.svg"}')
::
++  test-displaylogo  (is 'displaylogo' 'true')
++  test-watermark  (is 'watermark' 'true')
++  test-plot-gl-pixel-ratio  (is 'plotGlPixelRatio' '1.0')
++  test-set-background  (is 'setBackground' '"function(x) => {return x}"')
++  test-topojson-url  (is 'topojsonURL' '"myserver.me.meme"')
++  test-logging  (is 'logging' '2')
++  test-notify-on-logging  (is 'notifyOnLogging' '2')
++  test-queue-length  (is 'queueLength' '1337')
++  test-locale  (is 'locale' '"de-DE"')
++  test-locales  (is 'locales' '{"yes":"no"}')
::
::  Config.combine
::
++  combined
  ^-  chart:plot
  %-  combine:lib
  :~  %.  point-plain:tc
      %-  with-config:lib
      :~  [%mode-bar-buttons-to-remove ~[%auto-scale-2d]]
          [%mode-bar-buttons-to-add ~[%drawcircle]]
          [%mode-bar-buttons ~[%drawclosedpath %drawopenpath]]
      ==
      %.  point-plain:tc
      %-  with-config:lib
      :~  [%mode-bar-buttons-to-remove ~[%drawcircle]]
          [%mode-bar-buttons-to-add ~[%auto-scale-2d]]
          [%mode-bar-buttons ~[%orbit-rotation]]
      ==
  ==
::
++  combined-field
  |=  key=@t
  ^-  json
  (field:tc key (config-of:tc combined))
::
++  test-combine-mode-bar-buttons-to-remove
  %+  json-is:tc  '["drawcircle"]'
  (combined-field 'modeBarButtonsToRemove')
::
++  test-combine-mode-bar-buttons-to-add
  %+  json-is:tc  '["autoScale2d"]'
  (combined-field 'modeBarButtonsToAdd')
::
++  test-combine-mode-bar-buttons
  %+  json-is:tc  '["orbitRotation"]'
  (combined-field 'modeBarButtons')
--
