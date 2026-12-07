::  display-options: Plotly.NET tests/CoreTests/DisplayOptions, ported to
::  %plot
::
::    %plot's display options are a chart's list of display-option:plot.
::    tryGet/get are option:plot-sail (the last option of a kind); set is
::    with-display-options:lib; DisplayOptions.combine is combine:lib.
::    Plotly.NET's NoReference is %none.
::
::    Plotly.NET's combine appends the head tags and the chart
::    description. %plot's combine:lib replaces a display option by tag;
::    those two cases expect that.
::
::    The page cases check that %plot's own standalone page carries each
::    option.
::
/-  plot
/+  test, lib=plot, sail=plot-sail
/=  tc  /tests/lib/plot-test-charts
|%
++  favicon
  ^-  manx
  ;link#favicon(rel "shortcut icon", type "image/png", href "testfavicon");
::
++  head-tags
  ^-  marl
  :~  ;script(src "lol.meme");
  ==
::
++  description
  ^-  marl
  :~  ;h1: Yes
  ==
::
++  display
  ^-  (list display-option:plot)
  :~  [%document-title 'testtitle']
      [%document-description 'testdesc']
      [%document-charset 'UTF-8']
      [%document-favicon favicon]
      [%additional-head-tags head-tags]
      [%chart-description description]
      [%plot-js-reference %none]
  ==
::
++  got
  ::  the option of a kind, as option:plot-sail gives it
  ::
  |=  [opts=(list display-option:plot) tag=@tas]
  ^-  (unit *)
  (option:sail opts tag)
::
++  is
  |=  [opts=(list display-option:plot) tag=@tas expected=display-option:plot]
  ^-  tang
  (expect-eq:test !>(`(unit *)``expected) !>((got opts tag)))
::
++  test-document-title-get
  (is display %document-title [%document-title 'testtitle'])
++  test-document-description-get
  (is display %document-description [%document-description 'testdesc'])
++  test-document-charset-get
  (is display %document-charset [%document-charset 'UTF-8'])
++  test-document-favicon-get
  (is display %document-favicon [%document-favicon favicon])
++  test-additional-head-tags-get
  (is display %additional-head-tags [%additional-head-tags head-tags])
++  test-chart-description-get
  (is display %chart-description [%chart-description description])
++  test-plotly-js-reference-get
  (is display %plot-js-reference [%plot-js-reference %none])
::
++  set
  ::  a chart with one display option set
  ::
  |=  o=display-option:plot
  ^-  (list display-option:plot)
  display:((with-display-options:lib ~[o]) point-plain:tc)
::
++  test-document-title-set
  %^  is  (set [%document-title 'testtitle'])
          %document-title
          [%document-title 'testtitle']
++  test-document-description-set
  %^  is  (set [%document-description 'testdesc'])  %document-description
  [%document-description 'testdesc']
++  test-document-charset-set
  %^  is  (set [%document-charset 'UTF-8'])
          %document-charset
          [%document-charset 'UTF-8']
++  test-document-favicon-set
  %^  is  (set [%document-favicon favicon])
          %document-favicon
          [%document-favicon favicon]
++  test-additional-head-tags-set
  %^  is  (set [%additional-head-tags head-tags])  %additional-head-tags
  [%additional-head-tags head-tags]
++  test-chart-description-set
  %^  is  (set [%chart-description description])  %chart-description
  [%chart-description description]
++  test-plotly-js-reference-set
  %^  is  (set [%plot-js-reference %none])
          %plot-js-reference
          [%plot-js-reference %none]
::
::  DisplayOptions.combine
::
++  icon
  |=  n=tape
  ^-  manx
  ;link(id n, rel n, type n, href n);
::
++  options
  |=  [n=@t ref=?(%link %inline %none)]
  ^-  (list display-option:plot)
  :~  [%document-title n]
      [%document-description n]
      [%document-charset n]
      [%document-favicon (icon (trip n))]
      :-  %additional-head-tags
      :~  ;script(src "{(trip n)}");
      ==
      :-  %chart-description
      :~  ;h1: {(trip n)}
      ==
      [%plot-js-reference ref]
  ==
::
++  combined
  ^-  (list display-option:plot)
  =/  one  ((set-display-options:lib (options '1' %none)) point-plain:tc)
  =/  two  ((set-display-options:lib (options '2' %inline)) point-plain:tc)
  display:(combine:lib ~[one two])
::
++  test-document-title-combine
  (is combined %document-title [%document-title '2'])
++  test-document-description-combine
  (is combined %document-description [%document-description '2'])
++  test-document-charset-combine
  (is combined %document-charset [%document-charset '2'])
++  test-document-favicon-combine
  (is combined %document-favicon [%document-favicon (icon "2")])
++  test-additional-head-tags-combine
  %^  is  combined  %additional-head-tags
  :-  %additional-head-tags
  :~  ;script(src "2");
  ==
++  test-chart-description-combine
  %^  is  combined  %chart-description
  :-  %chart-description
  :~  ;h1: 2
  ==
++  test-plotly-js-reference-combine
  (is combined %plot-js-reference [%plot-js-reference %inline])
::
::  %plot's own page
::
++  page-chart  ((set-display-options:lib display) point-plain:tc)
::
++  test-page-carries-options
  %+  html-has:tc
    :~  '<title>testtitle</title>'
        '<meta charset="UTF-8" />'
        '<meta name="description" content="testdesc" />'
        'id="favicon"'
        'rel="shortcut icon"'
        'href="testfavicon"'
        '<script src="lol.meme"></script>'
        '<h1>Yes</h1>'
    ==
  page-chart
::
++  test-page-no-reference
  (html-lacks:tc ~['PLOTLY-JS-BUNDLE' '/apps/plot/plotly/'] page-chart)
--
