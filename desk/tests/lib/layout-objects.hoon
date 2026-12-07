::  layout-objects: Plotly.NET tests/CoreTests/LayoutObjects (Layout,
::  LinearAxis, Slider), ported to %plot
::
::    Each field is read from a chart's encoded layout as %plot writes it,
::    before +norm, so empty objects and arrays are still there; colors
::    from RGB are rgb() as %plot writes them.
::
::    Not ported: hidesources (not in plotly.js 4.3.1); the Layout subplot
::    getters (getXAxes and friends), which %plot has no counterpart for.
::    selectrevision is plotly.js 4.3.1's selectionrevision.
::
::    Layout.combine appends the layouts' arrays. %plot's combine:lib
::    gives arrays the later chart's value; those cases expect that.
::
/-  plot
/+  test, pj=plot-json, lib=plot
/=  tc  /tests/lib/plot-test-charts
|%
+|  %helpers
::
++  raw-layout
  ::  a chart's layout as encoded, empty values kept
  ::
  |=  c=chart:plot
  ^-  json
  =/  f  (en-chart-decimal:pj c)
  ?>  ?=([%o *] f)
  (~(got by p.f) 'layout')
::
+|  %layout
::
++  full-layout
  ^-  layout:plot
  :~  [%title ~]
      [%show-legend &]
      [%margin ~]
      [%auto-size &]
      [%width .~1]
      [%height .~1]
      [%font ~]
      [%uniform-text ~]
      [%separators ',']
      [%paper-bg-color [%css 'grey']]
      [%plot-bg-color [%css 'grey']]
      [%auto-type-numbers %strict]
      [%colorscale ~]
      [%colorway ~]
      [%mode-bar ~]
      [%hover-mode %x]
      [%click-mode ~[%event]]
      [%drag-mode %drawrect]
      [%select-direction %any]
      [%new-selection ~]
      [%active-selection ~]
      [%hover-distance --1]
      [%spike-distance --1]
      [%hoverlabel ~]
      [%transition ~]
      [%data-revision [%t 'lol']]
      [%ui-revision [%t 'lol']]
      [%edit-revision [%t 'lol']]
      [%selection-revision [%t 'lol']]
      [%template [~ ~]]
      [%meta %one [%t 'lol']]
      [%computed s+'lol']
      [%grid ~]
      [%calendar %discworld]
      [%new-shape ~]
      [%min-reduced-height .~1]
      [%min-reduced-width .~1]
      [%active-shape ~]
      [%scatter-gap .~1]
      [%scatter-mode %group]
      [%bar-gap .~1]
      [%bar-group-gap .~1]
      [%bar-mode %group]
      [%bar-norm %fraction]
      [%extend-pie-colors &]
      [%hidden-labels [%t ~['lol']]]
      [%pie-color-way ~]
      [%box-gap .~1]
      [%box-group-gap .~1]
      [%box-mode %group]
      [%violin-gap .~1]
      [%violin-group-gap .~1]
      [%violin-mode %group]
      [%waterfall-gap .~1]
      [%waterfall-group-gap .~1]
      [%waterfall-mode %group]
      [%funnel-gap .~1]
      [%funnel-group-gap .~1]
      [%funnel-mode %group]
      [%extend-funnel-area-colors &]
      [%funnel-area-color-way ~]
      [%extend-sun-burst-colors &]
      [%sun-burst-color-way ~]
      [%extend-tree-map-colors &]
      [%tree-map-color-way ~]
      [%extend-icicle-colors &]
      [%icicle-color-way ~]
      [%annotations ~]
      [%shapes ~]
      [%selections ~]
      [%images ~]
      [%sliders ~]
      [%update-menus ~]
  ==
::
++  layout-is
  |=  [key=@t expected=@t]
  ^-  tang
  =/  c  ((set-layout:lib full-layout) point-plain:tc)
  (json-is:tc expected (field:tc key (raw-layout c)))
::
++  test-layout-title  (layout-is 'title' '{}')
++  test-layout-showlegend  (layout-is 'showlegend' 'true')
++  test-layout-margin  (layout-is 'margin' '{}')
++  test-layout-autosize  (layout-is 'autosize' 'true')
++  test-layout-width  (layout-is 'width' '1')
++  test-layout-height  (layout-is 'height' '1')
++  test-layout-font  (layout-is 'font' '{}')
++  test-layout-uniformtext  (layout-is 'uniformtext' '{}')
++  test-layout-separators  (layout-is 'separators' '","')
++  test-layout-paperbgcolor  (layout-is 'paper_bgcolor' '"grey"')
++  test-layout-plotbgcolor  (layout-is 'plot_bgcolor' '"grey"')
++  test-layout-autotypenumbers  (layout-is 'autotypenumbers' '"strict"')
++  test-layout-colorscale  (layout-is 'colorscale' '{}')
++  test-layout-colorway  (layout-is 'colorway' '[]')
++  test-layout-modebar  (layout-is 'modebar' '{}')
++  test-layout-hovermode  (layout-is 'hovermode' '"x"')
++  test-layout-clickmode  (layout-is 'clickmode' '"event"')
++  test-layout-dragmode  (layout-is 'dragmode' '"drawrect"')
++  test-layout-selectdirection  (layout-is 'selectdirection' '"any"')
++  test-layout-newselection  (layout-is 'newselection' '{"line":{}}')
++  test-layout-activeselection  (layout-is 'activeselection' '{}')
++  test-layout-spikedistance  (layout-is 'spikedistance' '1')
++  test-layout-hoverdistance  (layout-is 'hoverdistance' '1')
++  test-layout-hoverlabel  (layout-is 'hoverlabel' '{}')
++  test-layout-transition  (layout-is 'transition' '{}')
++  test-layout-datarevision  (layout-is 'datarevision' '"lol"')
++  test-layout-uirevision  (layout-is 'uirevision' '"lol"')
++  test-layout-editrevision  (layout-is 'editrevision' '"lol"')
++  test-layout-selectionrevision  (layout-is 'selectionrevision' '"lol"')
++  test-layout-template  (layout-is 'template' '{}')
++  test-layout-meta  (layout-is 'meta' '"lol"')
++  test-layout-computed  (layout-is 'computed' '"lol"')
++  test-layout-grid  (layout-is 'grid' '{}')
++  test-layout-calendar  (layout-is 'calendar' '"discworld"')
++  test-layout-newshape  (layout-is 'newshape' '{}')
++  test-layout-minreducedheight  (layout-is 'minreducedheight' '1')
++  test-layout-minreducedwidth  (layout-is 'minreducedwidth' '1')
++  test-layout-activeshape  (layout-is 'activeshape' '{}')
++  test-layout-scattergap  (layout-is 'scattergap' '1.0')
++  test-layout-scattermode  (layout-is 'scattermode' '"group"')
++  test-layout-bargap  (layout-is 'bargap' '1.0')
++  test-layout-bargroupgap  (layout-is 'bargroupgap' '1.0')
++  test-layout-barmode  (layout-is 'barmode' '"group"')
++  test-layout-barnorm  (layout-is 'barnorm' '"fraction"')
++  test-layout-extendpiecolors  (layout-is 'extendpiecolors' 'true')
++  test-layout-hiddenlabels  (layout-is 'hiddenlabels' '["lol"]')
++  test-layout-piecolorway  (layout-is 'piecolorway' '[]')
++  test-layout-boxgap  (layout-is 'boxgap' '1.0')
++  test-layout-boxgroupgap  (layout-is 'boxgroupgap' '1.0')
++  test-layout-boxmode  (layout-is 'boxmode' '"group"')
++  test-layout-violingap  (layout-is 'violingap' '1.0')
++  test-layout-violingroupgap  (layout-is 'violingroupgap' '1.0')
++  test-layout-violinmode  (layout-is 'violinmode' '"group"')
++  test-layout-waterfallgap  (layout-is 'waterfallgap' '1.0')
++  test-layout-waterfallgroupgap  (layout-is 'waterfallgroupgap' '1.0')
++  test-layout-waterfallmode  (layout-is 'waterfallmode' '"group"')
++  test-layout-funnelgap  (layout-is 'funnelgap' '1.0')
++  test-layout-funnelgroupgap  (layout-is 'funnelgroupgap' '1.0')
++  test-layout-funnelmode  (layout-is 'funnelmode' '"group"')
++  test-layout-extendfunnelareacolors
  (layout-is 'extendfunnelareacolors' 'true')
++  test-layout-funnelareacolorway  (layout-is 'funnelareacolorway' '[]')
++  test-layout-extendsunburstcolors  (layout-is 'extendsunburstcolors' 'true')
++  test-layout-sunburstcolorway  (layout-is 'sunburstcolorway' '[]')
++  test-layout-extendtreemapcolors  (layout-is 'extendtreemapcolors' 'true')
++  test-layout-treemapcolorway  (layout-is 'treemapcolorway' '[]')
++  test-layout-extendiciclecolors  (layout-is 'extendiciclecolors' 'true')
++  test-layout-iciclecolorway  (layout-is 'iciclecolorway' '[]')
++  test-layout-annotations  (layout-is 'annotations' '[]')
++  test-layout-shapes  (layout-is 'shapes' '[]')
++  test-layout-selections  (layout-is 'selections' '[]')
++  test-layout-images  (layout-is 'images' '[]')
++  test-layout-sliders  (layout-is 'sliders' '[]')
++  test-layout-updatemenus  (layout-is 'updatemenus' '[]')
::
::  Layout.combine
::
++  named-layout
  |=  n=@t
  ^-  layout:plot
  :~  [%annotations ~[~[[%name n]]]]
      [%shapes ~[~[[%name n]]]]
      [%selections ~[~[[%name n]]]]
      [%images ~[~[[%name n]]]]
      [%sliders ~[~[[%name n]]]]
      [%hidden-labels [%t ~[n]]]
      [%update-menus ~[~[[%name n]]]]
  ==
::
++  combined
  ^-  json
  %-  layout-of:tc
  %-  combine:lib
  :~  ((with-layout:lib (named-layout 'first')) point-plain:tc)
      ((with-layout:lib (named-layout 'second')) point-plain:tc)
  ==
::
++  later  '[{"name":"second"}]'
::
++  test-combine-annotations
  (json-is:tc later (field:tc 'annotations' combined))
++  test-combine-shapes  (json-is:tc later (field:tc 'shapes' combined))
++  test-combine-selections  (json-is:tc later (field:tc 'selections' combined))
++  test-combine-images  (json-is:tc later (field:tc 'images' combined))
++  test-combine-sliders  (json-is:tc later (field:tc 'sliders' combined))
++  test-combine-hidden-labels
  (json-is:tc '["second"]' (field:tc 'hiddenlabels' combined))
++  test-combine-update-menus
  (json-is:tc later (field:tc 'updatemenus' combined))
::
+|  %linear-axis
::
++  full-axis
  ^-  linear-axis:plot
  :~  [%visible &]
      [%color [%css 'red']]
      [%title ~[[%text 'Hi']]]
      [%axis-type %log]
      [%auto-type-numbers %strict]
      [%auto-range %true]
      [%range-mode %normal]
      [%range [[%n .~-1] [%n .~1]]]
      [%fixed-range &]
      [%scale-anchor [%x 1 |]]
      [%scale-ratio .~6.9]
      [%constrain %range]
      [%constrain-toward %bottom]
      [%matches [%x 1 |]]
      [%rangebreaks ~[~[[%enabled |]]]]
      [%tick-mode %auto]
  ==
::
++  axis-is
  |=  [key=@t expected=@t]
  ^-  tang
  =/  c  ((set-axis:lib %x-axis 1 full-axis) point-plain:tc)
  (json-is:tc expected (field:tc key (field:tc 'xaxis' (raw-layout c))))
::
++  test-axis-visible  (axis-is 'visible' 'true')
++  test-axis-color  (axis-is 'color' '"red"')
++  test-axis-title  (axis-is 'title' '{"text":"Hi"}')
++  test-axis-type  (axis-is 'type' '"log"')
++  test-axis-autotypenumbers  (axis-is 'autotypenumbers' '"strict"')
++  test-axis-autorange  (axis-is 'autorange' 'true')
++  test-axis-rangemode  (axis-is 'rangemode' '"normal"')
++  test-axis-range  (axis-is 'range' '[-1.0,1.0]')
++  test-axis-fixedrange  (axis-is 'fixedrange' 'true')
++  test-axis-scaleanchor  (axis-is 'scaleanchor' '"x"')
++  test-axis-scaleratio  (axis-is 'scaleratio' '6.9')
++  test-axis-constrain  (axis-is 'constrain' '"range"')
++  test-axis-constraintoward  (axis-is 'constraintoward' '"bottom"')
++  test-axis-matches  (axis-is 'matches' '"x"')
++  test-axis-rangebreaks  (axis-is 'rangebreaks' '[{"enabled":false}]')
++  test-axis-tickmode  (axis-is 'tickmode' '"auto"')
::
+|  %slider
::
++  full-slider
  ^-  slider:plot
  :~  [%active .~1]
      [%active-bg-color (from-rgb:lib 1 2 3)]
      [%bg-color (from-rgb:lib 2 3 4)]
      [%border-color (from-rgb:lib 3 4 5)]
      [%border-width .~2]
      :-  %current-value
      :~  :-  %font
          :~  [%family %one 'Arial']
              [%size %one .~1]
              [%color %one (from-rgb:lib 4 5 6)]
          ==
          [%offset .~1]
          [%prefix 'prefix']
          [%suffix 'suffix']
          [%visible |]
          [%x-anchor %center]
      ==
      :-  %font
      :~  [%family %one 'Balto']
          [%size %one .~2]
          [%color %one (from-rgb:lib 5 6 7)]
      ==
      [%len .~0.4]
      [%len-mode %fraction]
      [%minor-tick-len .~6]
      [%name 'SliderName']
      [%padding ~[[%b .~1] [%l .~2] [%r .~3] [%t .~4]]]
      :-  %steps
      :~  :~  [%args (raw:tc '[{"visible":false},{"title":"stepTitle"}]')]
              [%execute &]
              [%label 'stepLabel']
              [%method %update]
              [%name 'stepName']
              [%template-item-name 'stepTemplateItemName']
              [%value 'stepValue']
              [%visible &]
      ==  ==
      [%template-item-name 'TemplateItemName']
      [%tick-color (from-rgb:lib 6 7 8)]
      [%tick-len .~7]
      [%tick-width .~8]
      [%transition ~[[%duration .~1] [%easing %back] [%ordering %layout-first]]]
      [%visible &]
      [%x .~9]
      [%x-anchor %left]
      [%y .~10]
      [%y-anchor %middle]
  ==
::
++  slider-is
  |=  [key=@t expected=@t]
  ^-  tang
  =/  c  ((with-slider:lib full-slider) point-plain:tc)
  =/  sliders  (field:tc 'sliders' (raw-layout c))
  ?>  ?=([%a * ~] sliders)
  (json-is:tc expected (field:tc key i.p.sliders))
::
++  test-slider-active  (slider-is 'active' '1')
++  test-slider-activebgcolor  (slider-is 'activebgcolor' '"rgb(1,2,3)"')
++  test-slider-bgcolor  (slider-is 'bgcolor' '"rgb(2,3,4)"')
++  test-slider-bordercolor  (slider-is 'bordercolor' '"rgb(3,4,5)"')
++  test-slider-borderwidth  (slider-is 'borderwidth' '2')
++  test-slider-currentvalue
  %+  slider-is  'currentvalue'
  '''
  {"font":{"family":"Arial","size":1.0,"color":"rgb(4,5,6)"},"offset":1,
  "prefix":"prefix","suffix":"suffix","visible":false,"xanchor":"center"}
  '''
++  test-slider-font
  (slider-is 'font' '{"family":"Balto","size":2.0,"color":"rgb(5,6,7)"}')
++  test-slider-len  (slider-is 'len' '0.4')
++  test-slider-lenmode  (slider-is 'lenmode' '"fraction"')
++  test-slider-minorticklen  (slider-is 'minorticklen' '6')
++  test-slider-name  (slider-is 'name' '"SliderName"')
++  test-slider-pad  (slider-is 'pad' '{"b":1,"l":2,"r":3,"t":4}')
++  test-slider-templateitemname
  (slider-is 'templateitemname' '"TemplateItemName"')
++  test-slider-tickcolor  (slider-is 'tickcolor' '"rgb(6,7,8)"')
++  test-slider-ticklen  (slider-is 'ticklen' '7')
++  test-slider-tickwidth  (slider-is 'tickwidth' '8')
++  test-slider-transition
  %+  slider-is  'transition'
                 '{"duration":1,"easing":"back","ordering":"layout first"}'
++  test-slider-visible  (slider-is 'visible' 'true')
++  test-slider-x  (slider-is 'x' '9')
++  test-slider-xanchor  (slider-is 'xanchor' '"left"')
++  test-slider-y  (slider-is 'y' '10')
++  test-slider-yanchor  (slider-is 'yanchor' '"middle"')
++  test-slider-steps
  %+  slider-is  'steps'
  '''
  [{"args":[{"visible":false},{"title":"stepTitle"}],"execute":true,
  "label":"stepLabel","method":"update","name":"stepName",
  "templateitemname":"stepTemplateItemName","value":"stepValue","visible":true}]
  '''
--
