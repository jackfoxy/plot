::  upstream-features: Plotly.NET tests/CoreTests/UpstreamFeatures (the
::  plotly.js 2.19 to 2.28 features), ported to %plot
::
::    2.28 (encoded typed arrays): %plot writes every numeric data
::    array as a typed array (f8 for @rd, i4 for @sd) and passes a
::    [%bdata …] value through. Each Plotly.NET substring check is a
::    pattern that some object of the encoded figure must match
::    (+has-pattern). Attributes %plot types as text or single values
::    (text, selectedpoints, meta, widths, sankey colors) take the
::    encoded array as %raw. Not ported: the two Sankey precedence cases
::    (plain and encoded inputs for one attribute; %plot has one).
::    Plotly.NET's *mapbox types are %plot's *map ones.
::
::    labelalias is a JSON object, which %plot's axis molds type as one
::    value, so the fixtures set it as a %raw attribute. Keyword colors
::    are names and hex colors #rrggbb, as %plot writes them.
::
/-  plot
/+  test, lib=plot
/=  tc  /tests/lib/plot-test-charts
|%
++  test-v2-19-rectangular-shape-label-data
  %+  data-is:tc
    '''
    [{"type":"scatter","mode":"lines","x":[1.0,2.0,3.0,4.0,5.0,6.0,7.0,8.0,
    9.0,10.0],"y":[2.0,1.5,5.0,1.5,3.0,2.5,2.5,1.5,3.5,1.0],"marker":{},
    "line":{}}]
    '''
  shape-rect-label:tc
::
++  test-v2-19-rectangular-shape-label-layout
  %+  layout-is:tc
    '''
    {"shapes":[{"fillcolor":"#d3d3d3","label":{"text":"Rectangle"},
    "opacity":0.3,
    "type":"rect","x0":2.0,"x1":4.0,"y0":3.0,"y1":4.0}]}
    '''
  shape-rect-label:tc
::
++  test-v2-19-circular-shape-label-with-padding-data
  %+  data-is:tc
    '''
    [{"type":"scatter","mode":"lines","x":[1.0,2.0,3.0,4.0,5.0,6.0,7.0,8.0,
    9.0,10.0],"y":[2.0,1.5,5.0,1.5,3.0,2.5,2.5,1.5,3.5,1.0],"marker":{},
    "line":{}}]
    '''
  shape-circle-label-padding:tc
::
++  test-v2-19-circular-shape-label-with-padding-layout
  %+  layout-is:tc
    '''
    {"shapes":[{"fillcolor":"#d3d3d3","label":{"padding":20,"text":"Circle"},
    "opacity":0.3,"type":"circle","x0":5.0,"x1":7.0,"y0":3.0,"y1":4.0}]}
    '''
  shape-circle-label-padding:tc
::
++  test-v2-19-line-shape-label-data
  %+  data-is:tc
    '''
    [{"type":"scatter","mode":"lines","x":[1.0,2.0,3.0,4.0,5.0,6.0,7.0,8.0,
    9.0,10.0],"y":[2.0,1.5,5.0,1.5,3.0,2.5,2.5,1.5,3.5,1.0],"marker":{},
    "line":{}}]
    '''
  shape-line-label:tc
::
++  test-v2-19-line-shape-label-layout
  %+  layout-is:tc
    '''
    {"shapes":[{"fillcolor":"#d3d3d3","label":{"text":"Line"},"opacity":0.3,
    "type":"line","x0":1.0,"x1":2.0,"y0":1.0,"y1":2.0}]}
    '''
  shape-line-label:tc
::
++  test-v2-19-svgpath-angled-shape-label-data
  %+  data-is:tc
    '''
    [{"type":"scatter","mode":"lines","x":[1.0,2.0,3.0,4.0,5.0,6.0,7.0,8.0,
    9.0,10.0],"y":[2.0,1.5,5.0,1.5,3.0,2.5,2.5,1.5,3.5,1.0],"marker":{},
    "line":{}}]
    '''
  shape-path-label:tc
::
++  test-v2-19-svgpath-angled-shape-label-layout
  %+  layout-is:tc
    '''
    {"shapes":[{"label":{"text":"SVGPath","textangle":33.0},
    "path":" M 3,7 L2,8 L2,9 L3,10, L4,10 L5,9 L5,8 L4,7 Z",
    "type":"path"}]}
    '''
  shape-path-label:tc
::
++  test-v2-19-point-chart-with-label-alias-data
  %+  data-is:tc
    '''
    [{"type":"scatter","mode":"markers","x":[1],"y":[1],"marker":{},"line":{
    }}]
    '''
  point-label-alias:tc
::
++  test-v2-19-point-chart-with-label-alias-layout
  %+  layout-is:tc
    '''
    {"xaxis":{"labelalias":{"1":"<b>ONE</b>","0°":"<b>ZERO</b>"}},"yaxis":{
    "labelalias":{"1":"<b>ONE</b>","0°":"<b>ZERO</b>"}}}
    '''
  point-label-alias:tc
::
++  test-v2-19-3d-point-chart-with-label-alias-data
  %+  data-is:tc
    '''
    [{"type":"scatter3d","mode":"markers","x":[1],"y":[1],"z":[1],"marker":{
    },"line":{}}]
    '''
  point-3d-label-alias:tc
::
++  test-v2-19-3d-point-chart-with-label-alias-layout
  %+  layout-is:tc
    '''
    {"scene":{"camera":{"projection":{"type":"perspective"}},
    "xaxis":{"labelalias":{
    "1":"<b>ONE</b>","0°":"<b>ZERO</b>"}},
    "yaxis":{"labelalias":{"1":"<b>ONE</b>",
    "0°":"<b>ZERO</b>"}},"zaxis":{"labelalias":{"1":"<b>ONE</b>",
    "0°":"<b>ZERO</b>"}}}}
    '''
  point-3d-label-alias:tc
::
++  test-v2-19-polar-point-chart-with-label-alias-data
  %+  data-is:tc
    '''
    [{"type":"scatterpolar","mode":"markers","r":[1],"theta":[1],"marker":{
    }}]
    '''
  polar-label-alias:tc
::
++  test-v2-19-polar-point-chart-with-label-alias-layout
  %+  layout-is:tc
    '''
    {"polar":{"angularaxis":{"labelalias":{"1":"<b>ONE</b>",
    "0°":"<b>ZERO</b>"}},
    "radialaxis":{"labelalias":{"1":"<b>ONE</b>","0°":"<b>ZERO</b>"}}}}
    '''
  polar-label-alias:tc
::
++  test-v2-19-ternary-point-chart-with-label-alias-data
  %+  data-is:tc
    '''
    [{"type":"scatterternary","mode":"markers","a":[1],"b":[1],"c":[1],
    "marker":{
    },"line":{}}]
    '''
  ternary-label-alias:tc
::
++  test-v2-19-ternary-point-chart-with-label-alias-layout
  %+  layout-is:tc
    '''
    {"ternary":{"aaxis":{"labelalias":{"1":"<b>ONE</b>","0°":"<b>ZERO</b>"}},
    "baxis":{"labelalias":{"1":"<b>ONE</b>","0°":"<b>ZERO</b>"}},"caxis":{
    "labelalias":{"1":"<b>ONE</b>","0°":"<b>ZERO</b>"}}}}
    '''
  ternary-label-alias:tc
::
++  test-v2-19-carpet-chart-with-label-alias-data
  %+  data-is:tc
    '''
    [{"type":"carpet","y":[2.0,3.5,4.0,3.0,4.5,5.0,5.5,6.5,7.5,8.0,8.5,10.0],
    "a":[4.0,4.0,4.0,4.5,4.5,4.5,5.0,5.0,5.0,6.0,6.0,6.0],"b":[1.0,2.0,3.0,
    1.0,2.0,3.0,1.0,2.0,3.0,1.0,2.0,3.0],
    "aaxis":{"labelalias":{"1":"<b>ONE</b>",
    "0°":"<b>ZERO</b>"}},"baxis":{"labelalias":{"1":"<b>ONE</b>",
    "0°":"<b>ZERO</b>"}},
    "carpet":"carpet1"}]
    '''
  carpet-label-alias:tc
::
++  test-v2-19-carpet-chart-with-label-alias-layout
  (empty-layout:tc carpet-label-alias:tc)
::
++  test-v2-19-heatmap-chart-with-label-alias-data
  %+  data-is:tc
    '''
    [{"type":"heatmap","z":[[1,2],[3,4]],
    "colorbar":{"labelalias":{"1":"<b>ONE</b>",
    "0°":"<b>ZERO</b>"}}}]
    '''
  heatmap-label-alias:tc
::
++  test-v2-19-heatmap-chart-with-label-alias-layout
  %+  layout-is:tc
    '''
    {"xaxis":{"labelalias":{"1":"<b>ONE</b>","0°":"<b>ZERO</b>"}},"yaxis":{
    "labelalias":{"1":"<b>ONE</b>","0°":"<b>ZERO</b>"}}}
    '''
  heatmap-label-alias:tc
::
++  test-v2-19-point-smith-chart-with-label-alias-data
  %+  data-is:tc
    '''
    [{"type":"scattersmith","mode":"markers","imag":[2],"real":[1],"marker":{
    },"line":{}}]
    '''
  smith-label-alias:tc
::
++  test-v2-19-point-smith-chart-with-label-alias-layout
  %+  layout-is:tc
    '''
    {"smith":{"imaginaryaxis":{"labelalias":{"1":"<b>ONE</b>",
    "0°":"<b>ZERO</b>"}},
    "realaxis":{"labelalias":{"1":"<b>ONE</b>","0°":"<b>ZERO</b>"}}}}
    '''
  smith-label-alias:tc
::
++  test-v2-19-bullet-gauge-indicator-chart-with-label-alias-data
  %+  data-is:tc
    '''
    [{"type":"indicator","mode":"number+delta+gauge","value":1,"delta":{
    "reference":0},"gauge":{"axis":{"labelalias":{"1":"<b>ONE</b>",
    "0°":"<b>ZERO</b>"},
    "visible":true,"range":[-1.0,1.0]},"shape":"bullet"}}]
    '''
  indicator-label-alias:tc
::
++  test-v2-19-bullet-gauge-indicator-chart-label-alias-layout
  (empty-layout:tc indicator-label-alias:tc)
::
++  test-v2-20-title-automargin-data
  %+  data-is:tc
    '''
    [{"type":"scatter","mode":"markers","x":[1],"y":[2],"marker":{},"line":{
    }}]
    '''
  title-auto-margin:tc
::
++  test-v2-20-title-automargin-layout
  %+  layout-is:tc
    (rap 3 ~['{"title":{"text":"' lorem:tc '","automargin":true}}'])
  title-auto-margin:tc
::
++  test-v2-21-line-shape-with-all-template-item-variables-accessed-data
  %+  data-is:tc
    '''
    [{"type":"scatter","mode":"markers","x":[0,10],"y":[10,10],"marker":{
    },"line":{}}]
    '''
  shape-text-template:tc
::
++  test-v2-21-line-shape-with-all-template-item-variables-accessed-layout
  %+  layout-is:tc
    %+  rap  3
    :~  '{"shapes":[{"label":{"texttemplate":"'
        shape-template:tc
        '"},"type":"line","x0":0,"x1":10,"y0":10,"y1":10}],'
        '"width":1000,"height":1000}'
    ==
  shape-text-template:tc
::
++  test-v2-22-two-line-traces-with-one-styled-legend-each-data
  %+  data-is:tc
    '''
    [{"type":"scatter","mode":"markers","x":[1],"y":[2],"marker":{},"line":{
    },"legend":"legend"},{"type":"scatter","mode":"markers","x":[100],"y":[
    200],"marker":{},"line":{},"legend":"legend2"}]
    '''
  two-legends:tc
::
++  test-v2-22-two-line-traces-with-one-styled-legend-each-layout
  %+  layout-is:tc
    '''
    {"legend":{"bordercolor":"blue","borderwidth":2.0,
    "title":{"text":"Legend 1"},
    "x":0.25,"y":0.25},"legend2":{"bordercolor":"red","borderwidth":2.0,
    "title":{"text":"Legend 2"},"x":0.75,"y":0.75}}
    '''
  two-legends:tc
::
++  test-v2-23-heatmap-with-horizontal-colorbar-with-x-yref-container-data
  %+  data-is:tc
    '''
    [{"type":"heatmap","z":[[1,2,3],[3,2,1]],"colorbar":{"orientation":"h",
    "title":{"text":"Colorbar 1"},"x":0.5,"xref":"container","y":0.1,
    "yref":"container"}}]
    '''
  heatmap-container-colorbar:tc
::
++  test-v2-23-heatmap-with-horizontal-colorbar-with-x-yref-container-layout
  (empty-layout:tc heatmap-container-colorbar:tc)
::
++  test-v2-23-point-chart-with-horizontal-legend-with-x-yref-container-data
  %+  data-is:tc
    '''
    [{"type":"scatter","showlegend":true,"mode":"markers","x":[1],"y":[2],
    "marker":{},"line":{}}]
    '''
  legend-container:tc
::
++  test-v2-23-point-chart-with-horizontal-legend-with-x-yref-container-layout
  %+  layout-is:tc
    '''
    {"legend":{"bordercolor":"blue","borderwidth":2.0,"orientation":"h",
    "title":{"text":"Legend 1"},"x":0.5,"xref":"container","y":0.1,
    "yref":"container"}}
    '''
  legend-container:tc
::
++  test-v2-24-pie-marker-pattern-data
  %+  data-is:tc
    '''
    [{"type":"pie","values":[20,30],"labels":["yes","nope"],"marker":{"line":{
    },"pattern":{"shape":["+","."]}}}]
    '''
  pie-patterns:tc
::
++  test-v2-24-pie-marker-pattern-layout
  (empty-layout:tc pie-patterns:tc)
::
++  test-v2-24-donut-marker-pattern-data
  %+  data-is:tc
    '''
    [{"type":"pie","values":[20,30],"labels":["yes","nope"],"marker":{"line":{
    },"pattern":{"shape":["+","."]}},"hole":0.4}]
    '''
  doughnut-patterns:tc
::
++  test-v2-24-donut-marker-pattern-layout
  (empty-layout:tc doughnut-patterns:tc)
::
++  test-v2-24-funnelarea-marker-pattern-data
  %+  data-is:tc
    '''
    [{"type":"funnelarea","values":[20,30],"labels":["yes","nope"],"marker":{
    "line":{},"pattern":{"shape":["+","."]}}}]
    '''
  funnel-area-patterns:tc
::
++  test-v2-24-funnelarea-marker-pattern-layout
  (empty-layout:tc funnel-area-patterns:tc)
::
++  test-v2-24-sunburst-marker-pattern-data
  %+  data-is:tc
    '''
    [{"type":"sunburst","parents":["","","B","B",""],"values":[5.0,0.0,3.0,
    2.0,3.0],"labels":["A","B","C","D","E"],"text":["At","Bt","Ct","Dt",
    "Et"],"marker":{"line":{},"pattern":{"shape":["+",".","x","-",""]}}}]
    '''
  sunburst-patterns:tc
::
++  test-v2-24-sunburst-marker-pattern-layout
  (empty-layout:tc sunburst-patterns:tc)
::
++  test-v2-24-treemap-marker-pattern-data
  %+  data-is:tc
    '''
    [{"type":"treemap","parents":["","","B","B",""],"values":[5.0,0.0,3.0,
    2.0,3.0],"labels":["A","B","C","D","E"],"text":["At","Bt","Ct","Dt",
    "Et"],"marker":{"line":{},"pattern":{"shape":["+",".","x","-",""]}}}]
    '''
  treemap-patterns:tc
::
++  test-v2-24-treemap-marker-pattern-layout
  (empty-layout:tc treemap-patterns:tc)
::
++  test-v2-24-icicle-marker-pattern-data
  %+  data-is:tc
    '''
    [{"type":"icicle","parents":["","","B","B",""],"values":[5.0,0.0,3.0,
    2.0,3.0],"labels":["A","B","C","D","E"],"text":["At","Bt","Ct","Dt",
    "Et"],"marker":{"line":{},"pattern":{"shape":["+",".","x","-",""]}},
    "tiling":{},"pathbar":{}}]
    '''
  icicle-patterns:tc
::
++  test-v2-24-icicle-marker-pattern-layout
  (empty-layout:tc icicle-patterns:tc)
::
++  test-v2-25-equalearth-geo-projection-data
  %+  data-is:tc
    '''
    [{"type":"scattergeo","mode":"markers","lat":[2],"lon":[1],"marker":{
    },"line":{}}]
    '''
  geo-equal-earth:tc
::
++  test-v2-25-equalearth-geo-projection-layout
  %+  layout-is:tc  '{"geo":{"projection":{"type":"equal earth"}}}'
                    geo-equal-earth:tc
::
++  test-v2-25-data
  %+  data-is:tc
    '''
    [{"type":"scatter","mode":"markers","x":[1],"y":[2],"marker":{},"line":{
    }}]
    '''
  shapes-two-legends:tc
::
++  test-v2-25-layout
  %+  layout-is:tc
    '''
    {"shapes":[{"showlegend":true,"x0":0.5,"x1":1.0,"xref":"x","y0":0.5,
    "y1":1.0,"yref":"y","legend":"legend"},{"showlegend":true,"x0":1.0,"x1":2.0,
    "xref":"x","y0":1.0,"y1":2.0,"yref":"y","legend":"legend2"}],"legend":{
    "x":0.25,"y":0.25},"legend2":{"x":0.75,"y":0.75}}
    '''
  shapes-two-legends:tc
::
++  test-v2-25-data-2
  %+  data-is:tc
    '''
    [{"type":"scatter","showlegend":true,"mode":"markers","x":[1],"y":[2],
    "marker":{},"line":{}}]
    '''
  new-shapes-legend:tc
::
++  test-v2-25-layout-2
  %+  layout-is:tc
    '''
    {"dragmode":"drawrect","newshape":{"drawdirection":"diagonal",
    "showlegend":true,
    "visible":true,"legend":"legend2"},"legend":{"x":0.25,"y":0.25},"legend2":{
    "x":0.75,"y":0.75}}
    '''
  new-shapes-legend:tc
::
++  test-v2-26-autorange-options-on-x-and-y-axes-data
  %+  data-is:tc
    '''
    [{"type":"scatter","showlegend":true,"mode":"markers","x":[0,1,2,3,4,
    5,6,7,8,9,10],"y":[0,1,2,3,4,5,6,7,8,9,10],"marker":{},"line":{}}]
    '''
  point-range-options:tc
::
++  test-v2-26-autorange-options-on-x-and-y-axes-layout
  %+  layout-is:tc
    '''
    {"xaxis":{"autorangeoptions":{"clipmax":8,"minallowed":4}},"yaxis":{
    "autorangeoptions":{"clipmax":8,"minallowed":4}}}
    '''
  point-range-options:tc
::
++  test-v2-26-autorange-options-on-3d-x-y-and-z-axes-data
  %+  data-is:tc
    '''
    [{"type":"scatter3d","showlegend":true,"mode":"markers","x":[0,1,2,3,
    4,5,6,7,8,9,10],"y":[0,1,2,3,4,5,6,7,8,9,10],"z":[0,1,2,3,4,5,6,7,8,
    9,10],"marker":{},"line":{}}]
    '''
  point-3d-range-options:tc
::
++  test-v2-26-autorange-options-on-3d-x-y-and-z-axes-layout
  %+  layout-is:tc
    '''
    {"scene":{"camera":{"projection":{"type":"orthographic"}},
    "xaxis":{"autorangeoptions":{
    "clipmax":8,"minallowed":4}},"yaxis":{"autorangeoptions":{"clipmax":8,
    "minallowed":4}},"zaxis":{"autorangeoptions":{"clipmax":8,"minallowed":4}}}}
    '''
  point-3d-range-options:tc
::
++  test-v2-26-autorange-options-polar-radial-axis-data
  %+  data-is:tc
    '''
    [{"type":"scatterpolar","showlegend":true,"mode":"markers","r":[0,1,
    2,3,4,5,6,7,8,9,10],"theta":[0,10,20,30,40,50,60,70,80,90,100],"marker":{
    }}]
    '''
  polar-range-options:tc
::
++  test-v2-26-autorange-options-polar-radial-axis-layout
  %+  layout-is:tc
    '''
    {"polar":{"radialaxis":{"autorangeoptions":{"maxallowed":8,
    "minallowed":4}}}}
    '''
  polar-range-options:tc
::
++  test-v2-26-minallowed-maxallowed-on-x-and-y-axes-data
  %+  data-is:tc
    '''
    [{"type":"scatter","showlegend":true,"mode":"markers","x":[0,1,2,3,4,
    5,6,7,8,9,10],"y":[0,1,2,3,4,5,6,7,8,9,10],"marker":{},"line":{}}]
    '''
  point-allowed:tc
::
++  test-v2-26-minallowed-maxallowed-on-x-and-y-axes-layout
  %+  layout-is:tc
    '''
    {"xaxis":{"maxallowed":8,"minallowed":4},"yaxis":{"maxallowed":8,
    "minallowed":4}}
    '''
  point-allowed:tc
::
++  test-v2-26-minallowed-maxallowed-on-3d-x-y-and-z-axes-data
  %+  data-is:tc
    '''
    [{"type":"scatter3d","showlegend":true,"mode":"markers","x":[0,1,2,3,
    4,5,6,7,8,9,10],"y":[0,1,2,3,4,5,6,7,8,9,10],"z":[0,1,2,3,4,5,6,7,8,
    9,10],"marker":{},"line":{}}]
    '''
  point-3d-allowed:tc
::
++  test-v2-26-minallowed-maxallowed-on-3d-x-y-and-z-axes-layout
  %+  layout-is:tc
    '''
    {"scene":{"camera":{"projection":{"type":"orthographic"}},
    "xaxis":{"maxallowed":8,
    "minallowed":4},"yaxis":{"maxallowed":8,"minallowed":4},
    "zaxis":{"maxallowed":8,
    "minallowed":4}}}
    '''
  point-3d-allowed:tc
::
++  test-v2-26-minallowed-maxallowed-polar-radial-axis-data
  %+  data-is:tc
    '''
    [{"type":"scatterpolar","showlegend":true,"mode":"markers","r":[0,1,
    2,3,4,5,6,7,8,9,10],"theta":[0,10,20,30,40,50,60,70,80,90,100],"marker":{
    }}]
    '''
  polar-allowed:tc
::
++  test-v2-26-2-sigma-box-plot-data
  %+  data-is:tc
    '''
    [{"type":"box","marker":{},"line":{},"sizemode":"sd","y":[-20,1,2,3,
    1,2,3,3,3,3,3,1,5,20],"sdmultiple":2.0}]
    '''
  box-two-sigma:tc
::
++  test-v2-26-2-sigma-box-plot-layout
  (empty-layout:tc box-two-sigma:tc)
::
++  test-v2-26-top-left-data
  %+  data-is:tc
    '''
    [{"type":"scatter","mode":"markers","x":[1],"y":[2],"marker":{},"line":{
    }},{"type":"scatter","mode":"markers","x":[3],"y":[4],"marker":{},"line":{
    }}]
    '''
  (legend-title-side:tc 'Legend title (top left)' %top-left)
::
++  test-v2-26-top-left-layout
  %+  layout-is:tc
    '''
    {"legend":{"orientation":"h","title":{"text":"Legend title (top left)",
    "side":"top left"}}}
    '''
  (legend-title-side:tc 'Legend title (top left)' %top-left)
::
++  test-v2-26-top-center-data
  %+  data-is:tc
    '''
    [{"type":"scatter","mode":"markers","x":[1],"y":[2],"marker":{},"line":{
    }},{"type":"scatter","mode":"markers","x":[3],"y":[4],"marker":{},"line":{
    }}]
    '''
  (legend-title-side:tc 'Legend title (top center)' %top-center)
::
++  test-v2-26-top-center-layout
  %+  layout-is:tc
    '''
    {"legend":{"orientation":"h","title":{"text":"Legend title (top center)",
    "side":"top center"}}}
    '''
  (legend-title-side:tc 'Legend title (top center)' %top-center)
::
++  test-v2-26-top-right-data
  %+  data-is:tc
    '''
    [{"type":"scatter","mode":"markers","x":[1],"y":[2],"marker":{},"line":{
    }},{"type":"scatter","mode":"markers","x":[3],"y":[4],"marker":{},"line":{
    }}]
    '''
  (legend-title-side:tc 'Legend title (top right)' %top-right)
::
++  test-v2-26-top-right-layout
  %+  layout-is:tc
    '''
    {"legend":{"orientation":"h","title":{"text":"Legend title (top right)",
    "side":"top right"}}}
    '''
  (legend-title-side:tc 'Legend title (top right)' %top-right)
::
++  test-v2-26-scaleanchor-false-data
  %+  data-is:tc
    '''
    [{"type":"scatter","mode":"markers","x":[1],"y":[2],"marker":{},"line":{
    }}]
    '''
  scale-anchor-false:tc
::
++  test-v2-26-scaleanchor-false-layout
  (layout-is:tc '{"xaxis":{"scaleanchor":false}}' scale-anchor-false:tc)
::
++  test-v2-27-inside-range-for-x-axis-data
  %+  data-is:tc
    '''
    [{"type":"scatter","mode":"lines","x":[1,2,3,4],"y":[1,1,2,3],"marker":{
    },"line":{}}]
    '''
  (inside-range:tc %x)
::
++  test-v2-27-inside-range-for-x-axis-layout
  %+  layout-is:tc
    '''
    {"xaxis":{"insiderange":[1,3],"anchor":"y"},"yaxis":{"ticks":"inside",
    "ticklabelposition":"inside","anchor":"x"}}
    '''
  (inside-range:tc %x)
::
++  test-v2-27-inside-range-for-y-axis-data
  %+  data-is:tc
    '''
    [{"type":"scatter","mode":"lines","x":[1,2,3,4],"y":[1,1,2,3],"marker":{
    },"line":{}}]
    '''
  (inside-range:tc %y)
::
++  test-v2-27-inside-range-for-y-axis-layout
  %+  layout-is:tc
    '''
    {"xaxis":{"ticks":"inside","ticklabelposition":"inside","anchor":"y"},
    "yaxis":{"insiderange":[1,3],"anchor":"x"}}
    '''
  (inside-range:tc %y)
::
++  test-v2-28-x-is-serialized-as-an-encoded-object
  %+  has-pattern:tc  '{"x":{"bdata":"AAAAAAAA8D8AAAAAAAAAQA==","dtype":"f8"}}'
                      u228-scatter-x-y-encoded
::
++  test-v2-28-y-is-serialized-as-an-encoded-object
  %+  has-pattern:tc  '{"y":{"bdata":"AAAAAAAACEAAAAAAAAAQQA==","dtype":"f8"}}'
                      u228-scatter-x-y-encoded
::
++  test-v2-28-scatter-additional-data-array-fields-are-encoded
  ;:  weld
    %+  has-pattern:tc  '{"ids":"__bdata__"}'
                        u228-scatter-fully-encoded-with-error-bars
    %+  has-pattern:tc  '{"customdata":"__bdata__"}'
                        u228-scatter-fully-encoded-with-error-bars
    %+  has-pattern:tc  '{"selectedpoints":"__bdata__"}'
                        u228-scatter-fully-encoded-with-error-bars
    %+  has-pattern:tc  '{"text":"__bdata__"}'
                        u228-scatter-fully-encoded-with-error-bars
  ==
::
++  test-v2-28-encoded-error-x-array-is-serialized-under-error-x-array
  %+  has-pattern:tc  '{"error_x":{"type":"data","array":"__bdata__"}}'
                      u228-scatter-fully-encoded-with-error-bars
::
++  test-v2-28-encoded-error-y-array-and-arrayminus-are-serialized-under-error-y
  ;:  weld
    %+  has-pattern:tc  '{"error_y":{"type":"data","array":"__bdata__"}}'
                        u228-scatter-fully-encoded-with-error-bars
    %+  has-pattern:tc  '{"arrayminus":"__bdata__"}'
                        u228-scatter-fully-encoded-with-error-bars
  ==
::
++  test-v2-28-point-constructor-serializes-encoded-x-y-and-marker-mode
  ;:  weld
    (has-pattern:tc '{"x":"__bdata__"}' u228-point-encoded-constructor)
    (has-pattern:tc '{"y":"__bdata__"}' u228-point-encoded-constructor)
    (has-pattern:tc '{"mode":"markers"}' u228-point-encoded-constructor)
  ==
::
++  test-v2-28-line-constructor-serializes-encoded-x-y-and-line-mode
  ;:  weld
    (has-pattern:tc '{"x":"__bdata__"}' u228-line-encoded-constructor)
    (has-pattern:tc '{"y":"__bdata__"}' u228-line-encoded-constructor)
    (has-pattern:tc '{"mode":"lines"}' u228-line-encoded-constructor)
  ==
::
++  test-v2-28-spline-constructor-serializes-encoded-x-y-and-spline-smoothing
  ;:  weld
    (has-pattern:tc '{"x":"__bdata__"}' u228-spline-encoded-constructor)
    (has-pattern:tc '{"y":"__bdata__"}' u228-spline-encoded-constructor)
    (has-pattern:tc '{"shape":"spline"}' u228-spline-encoded-constructor)
    (has-pattern:tc '{"smoothing":0.7}' u228-spline-encoded-constructor)
  ==
::
++  test-v2-28-bubble-constructor-serializes-encoded-x-y-and-marker-sizes
  ;:  weld
    (has-pattern:tc '{"x":"__bdata__"}' u228-bubble-encoded-constructor)
    (has-pattern:tc '{"y":"__bdata__"}' u228-bubble-encoded-constructor)
    %+  has-pattern:tc  '{"marker":{"size":"__bdata__"}}'
                        u228-bubble-encoded-constructor
  ==
::
++  test-v2-28-area-constructor-serializes-encoded-x-y-with-tozeroy-fill
  ;:  weld
    (has-pattern:tc '{"x":"__bdata__"}' u228-area-encoded-constructor)
    (has-pattern:tc '{"y":"__bdata__"}' u228-area-encoded-constructor)
    (has-pattern:tc '{"fill":"tozeroy"}' u228-area-encoded-constructor)
  ==
::
++  test-v2-28-spline-area-constructor-encodes-x-y-with-spline-and-tozeroy
  ;:  weld
    (has-pattern:tc '{"x":"__bdata__"}' u228-splinearea-encoded-constructor)
    (has-pattern:tc '{"y":"__bdata__"}' u228-splinearea-encoded-constructor)
    (has-pattern:tc '{"shape":"spline"}' u228-splinearea-encoded-constructor)
    (has-pattern:tc '{"fill":"tozeroy"}' u228-splinearea-encoded-constructor)
  ==
::
++  test-v2-28-stacked-area-constructor-encodes-x-y-with-stackgroup-and-tonexty
  ;:  weld
    (has-pattern:tc '{"x":"__bdata__"}' u228-stackedarea-encoded-constructor)
    (has-pattern:tc '{"y":"__bdata__"}' u228-stackedarea-encoded-constructor)
    %+  has-pattern:tc  '{"stackgroup":"stackedarea"}'
                        u228-stackedarea-encoded-constructor
    (has-pattern:tc '{"fill":"tonexty"}' u228-stackedarea-encoded-constructor)
  ==
::
++  test-v2-28-range-constructor-encodes-x-y-across-traces-with-tonexty
  ;:  weld
    (has-pattern:tc '{"x":"__bdata__"}' u228-range-encoded-constructor)
    (has-pattern:tc '{"y":"__bdata__"}' u228-range-encoded-constructor)
    (has-pattern:tc '{"fill":"tonexty"}' u228-range-encoded-constructor)
    (has-pattern:tc '{"legendgroup":"Range"}' u228-range-encoded-constructor)
  ==
::
++  test-v2-28-scatter-constructor-serializes-encoded-x-y-and-scatter-mode
  ;:  weld
    (has-pattern:tc '{"x":"__bdata__"}' u228-scatter-encoded-constructor)
    (has-pattern:tc '{"y":"__bdata__"}' u228-scatter-encoded-constructor)
    (has-pattern:tc '{"mode":"lines+markers"}' u228-scatter-encoded-constructor)
  ==
::
++  test-v2-28-bar-constructor-encodes-values-keys-widths-and-orientation
  ;:  weld
    (has-pattern:tc '{"x":"__bdata__"}' u228-bar-encoded-constructor)
    (has-pattern:tc '{"y":"__bdata__"}' u228-bar-encoded-constructor)
    (has-pattern:tc '{"width":"__bdata__"}' u228-bar-encoded-constructor)
    (has-pattern:tc '{"orientation":"h"}' u228-bar-encoded-constructor)
  ==
::
++  test-v2-28-funnel-constructor-serializes-encoded-x-y
  ;:  weld
    (has-pattern:tc '{"x":"__bdata__"}' u228-funnel-encoded-constructor)
    (has-pattern:tc '{"y":"__bdata__"}' u228-funnel-encoded-constructor)
    (has-pattern:tc '{"type":"funnel"}' u228-funnel-encoded-constructor)
  ==
::
++  test-v2-28-waterfall-constructor-serializes-encoded-x-y-width
  ;:  weld
    (has-pattern:tc '{"x":"__bdata__"}' u228-waterfall-encoded-constructor)
    (has-pattern:tc '{"y":"__bdata__"}' u228-waterfall-encoded-constructor)
    (has-pattern:tc '{"width":"__bdata__"}' u228-waterfall-encoded-constructor)
    (has-pattern:tc '{"type":"waterfall"}' u228-waterfall-encoded-constructor)
  ==
::
++  test-v2-28-histogram-constructor-serializes-encoded-sample-data
  ;:  weld
    (has-pattern:tc '{"x":"__bdata__"}' u228-histogram-encoded-constructor)
    (has-pattern:tc '{"orientation":"v"}' u228-histogram-encoded-constructor)
    (has-pattern:tc '{"type":"histogram"}' u228-histogram-encoded-constructor)
  ==
::
++  test-v2-28-boxplot-constructor-serializes-encoded-sample-data
  ;:  weld
    (has-pattern:tc '{"y":"__bdata__"}' u228-boxplot-encoded-constructor)
    (has-pattern:tc '{"type":"box"}' u228-boxplot-encoded-constructor)
  ==
::
++  test-v2-28-violin-constructor-serializes-encoded-sample-data
  ;:  weld
    (has-pattern:tc '{"y":"__bdata__"}' u228-violin-encoded-constructor)
    (has-pattern:tc '{"type":"violin"}' u228-violin-encoded-constructor)
  ==
::
++  test-v2-28-ohlc-constructor-serializes-encoded-finance-arrays
  ;:  weld
    (has-pattern:tc '{"x":"__bdata__"}' u228-ohlc-encoded-constructor)
    (has-pattern:tc '{"open":"__bdata__"}' u228-ohlc-encoded-constructor)
    (has-pattern:tc '{"high":"__bdata__"}' u228-ohlc-encoded-constructor)
    (has-pattern:tc '{"low":"__bdata__"}' u228-ohlc-encoded-constructor)
    (has-pattern:tc '{"close":"__bdata__"}' u228-ohlc-encoded-constructor)
    (has-pattern:tc '{"type":"ohlc"}' u228-ohlc-encoded-constructor)
  ==
::
++  test-v2-28-candlestick-constructor-serializes-encoded-finance-arrays
  ;:  weld
    (has-pattern:tc '{"x":"__bdata__"}' u228-candlestick-encoded-constructor)
    (has-pattern:tc '{"open":"__bdata__"}' u228-candlestick-encoded-constructor)
    (has-pattern:tc '{"high":"__bdata__"}' u228-candlestick-encoded-constructor)
    (has-pattern:tc '{"low":"__bdata__"}' u228-candlestick-encoded-constructor)
    %+  has-pattern:tc  '{"close":"__bdata__"}'
                        u228-candlestick-encoded-constructor
    %+  has-pattern:tc  '{"type":"candlestick"}'
                        u228-candlestick-encoded-constructor
  ==
::
++  test-v2-28-splom-constructor-serializes-encoded-dimension-values
  ;:  weld
    %+  has-pattern:tc  '{"dimensions":[{"label":"A","values":"__bdata__"}]}'
                        u228-splom-encoded-constructor
    %+  has-pattern:tc  '{"label":"B","values":"__bdata__"}'
                        u228-splom-encoded-constructor
    %+  has-pattern:tc  '{"label":"C","values":"__bdata__"}'
                        u228-splom-encoded-constructor
    (has-pattern:tc '{"type":"splom"}' u228-splom-encoded-constructor)
  ==
::
++  test-v2-28-splom-constructor-preserves-chart-specific-options
  ;:  weld
    %+  has-pattern:tc  '{"name":"encoded chart splom"}'
                        u228-splom-encoded-constructor
    (has-pattern:tc '{"showlowerhalf":false}' u228-splom-encoded-constructor)
  ==
::
++  test-v2-28-histogram2d-constructor-serializes-encoded-x-y-and-z
  ;:  weld
    (has-pattern:tc '{"x":"__bdata__"}' u228-histogram2d-encoded-constructor)
    (has-pattern:tc '{"y":"__bdata__"}' u228-histogram2d-encoded-constructor)
    (has-pattern:tc '{"z":"__bdata__"}' u228-histogram2d-encoded-constructor)
    (has-pattern:tc '{"shape":"2,2"}' u228-histogram2d-encoded-constructor)
    %+  has-pattern:tc  '{"type":"histogram2d"}'
                        u228-histogram2d-encoded-constructor
  ==
::
++  test-v2-28-histogram2dcontour-constructor-serializes-encoded-x-y-and-z
  ;:  weld
    %+  has-pattern:tc  '{"x":"__bdata__"}'
                        u228-histogram2dcontour-encoded-constructor
    %+  has-pattern:tc  '{"y":"__bdata__"}'
                        u228-histogram2dcontour-encoded-constructor
    %+  has-pattern:tc  '{"z":"__bdata__"}'
                        u228-histogram2dcontour-encoded-constructor
    %+  has-pattern:tc  '{"shape":"2,2"}'
                        u228-histogram2dcontour-encoded-constructor
    %+  has-pattern:tc  '{"type":"histogram2dcontour"}'
                        u228-histogram2dcontour-encoded-constructor
  ==
::
++  test-v2-28-heatmap-constructor-serializes-encoded-axes-z-and-layout-reversal
  ;:  weld
    (has-pattern:tc '{"x":"__bdata__"}' u228-heatmap-encoded-constructor)
    (has-pattern:tc '{"y":"__bdata__"}' u228-heatmap-encoded-constructor)
    (has-pattern:tc '{"z":"__bdata__"}' u228-heatmap-encoded-constructor)
    (has-pattern:tc '{"shape":"2,3"}' u228-heatmap-encoded-constructor)
    (has-pattern:tc '{"autorange":"reversed"}' u228-heatmap-encoded-constructor)
  ==
::
++  test-v2-28-contour-constructor-serializes-encoded-axes-and-z
  ;:  weld
    (has-pattern:tc '{"x":"__bdata__"}' u228-contour-encoded-constructor)
    (has-pattern:tc '{"y":"__bdata__"}' u228-contour-encoded-constructor)
    (has-pattern:tc '{"z":"__bdata__"}' u228-contour-encoded-constructor)
    (has-pattern:tc '{"shape":"2,2"}' u228-contour-encoded-constructor)
    (has-pattern:tc '{"type":"contour"}' u228-contour-encoded-constructor)
  ==
::
++  test-v2-28-scatter3d-constructor-serializes-encoded-xyz-arrays
  ;:  weld
    (has-pattern:tc '{"x":"__bdata__"}' u228-scatter3d-encoded-constructor)
    (has-pattern:tc '{"y":"__bdata__"}' u228-scatter3d-encoded-constructor)
    (has-pattern:tc '{"z":"__bdata__"}' u228-scatter3d-encoded-constructor)
    (has-pattern:tc '{"type":"scatter3d"}' u228-scatter3d-encoded-constructor)
  ==
::
++  test-v2-28-surface-constructor-serializes-encoded-z-matrix-and-axes
  ;:  weld
    (has-pattern:tc '{"x":"__bdata__"}' u228-surface-encoded-constructor)
    (has-pattern:tc '{"y":"__bdata__"}' u228-surface-encoded-constructor)
    (has-pattern:tc '{"z":"__bdata__"}' u228-surface-encoded-constructor)
    (has-pattern:tc '{"shape":"2,2"}' u228-surface-encoded-constructor)
    (has-pattern:tc '{"type":"surface"}' u228-surface-encoded-constructor)
  ==
::
++  test-v2-28-mesh3d-constructor-encodes-xyz-topology-and-intensity
  ;:  weld
    (has-pattern:tc '{"x":"__bdata__"}' u228-mesh3d-encoded-constructor)
    (has-pattern:tc '{"y":"__bdata__"}' u228-mesh3d-encoded-constructor)
    (has-pattern:tc '{"z":"__bdata__"}' u228-mesh3d-encoded-constructor)
    (has-pattern:tc '{"i":"__bdata__"}' u228-mesh3d-encoded-constructor)
    (has-pattern:tc '{"j":"__bdata__"}' u228-mesh3d-encoded-constructor)
    (has-pattern:tc '{"k":"__bdata__"}' u228-mesh3d-encoded-constructor)
    (has-pattern:tc '{"intensity":"__bdata__"}' u228-mesh3d-encoded-constructor)
  ==
::
++  test-v2-28-cone-constructor-serializes-encoded-vector-field-arrays
  ;:  weld
    (has-pattern:tc '{"x":"__bdata__"}' u228-cone-encoded-constructor)
    (has-pattern:tc '{"y":"__bdata__"}' u228-cone-encoded-constructor)
    (has-pattern:tc '{"z":"__bdata__"}' u228-cone-encoded-constructor)
    (has-pattern:tc '{"u":"__bdata__"}' u228-cone-encoded-constructor)
    (has-pattern:tc '{"v":"__bdata__"}' u228-cone-encoded-constructor)
    (has-pattern:tc '{"w":"__bdata__"}' u228-cone-encoded-constructor)
  ==
::
++  test-v2-28-streamtube-constructor-serializes-encoded-vector-field-arrays
  ;:  weld
    (has-pattern:tc '{"x":"__bdata__"}' u228-streamtube-encoded-constructor)
    (has-pattern:tc '{"y":"__bdata__"}' u228-streamtube-encoded-constructor)
    (has-pattern:tc '{"z":"__bdata__"}' u228-streamtube-encoded-constructor)
    (has-pattern:tc '{"u":"__bdata__"}' u228-streamtube-encoded-constructor)
    (has-pattern:tc '{"v":"__bdata__"}' u228-streamtube-encoded-constructor)
    (has-pattern:tc '{"w":"__bdata__"}' u228-streamtube-encoded-constructor)
  ==
::
++  test-v2-28-volume-constructor-encodes-value-and-opacityscale
  ;:  weld
    (has-pattern:tc '{"x":"__bdata__"}' u228-volume-encoded-constructor)
    (has-pattern:tc '{"y":"__bdata__"}' u228-volume-encoded-constructor)
    (has-pattern:tc '{"z":"__bdata__"}' u228-volume-encoded-constructor)
    (has-pattern:tc '{"value":"__bdata__"}' u228-volume-encoded-constructor)
    %+  has-pattern:tc  '{"opacityscale":"__bdata__"}'
                        u228-volume-encoded-constructor
    (has-pattern:tc '{"shape":"2,2"}' u228-volume-encoded-constructor)
  ==
::
++  test-v2-28-isosurface-constructor-serializes-encoded-value-arrays
  ;:  weld
    (has-pattern:tc '{"x":"__bdata__"}' u228-isosurface-encoded-constructor)
    (has-pattern:tc '{"y":"__bdata__"}' u228-isosurface-encoded-constructor)
    (has-pattern:tc '{"z":"__bdata__"}' u228-isosurface-encoded-constructor)
    (has-pattern:tc '{"value":"__bdata__"}' u228-isosurface-encoded-constructor)
    (has-pattern:tc '{"type":"isosurface"}' u228-isosurface-encoded-constructor)
  ==
::
++  test-v2-28-barpolar-constructor-serializes-encoded-r-theta-width-arrays
  ;:  weld
    (has-pattern:tc '{"r":"__bdata__"}' u228-barpolar-encoded-constructor)
    (has-pattern:tc '{"theta":"__bdata__"}' u228-barpolar-encoded-constructor)
    (has-pattern:tc '{"width":"__bdata__"}' u228-barpolar-encoded-constructor)
    (has-pattern:tc '{"type":"barpolar"}' u228-barpolar-encoded-constructor)
  ==
::
++  test-v2-28-choropleth-constructor-encodes-z-keeps-locations-plain
  ;:  weld
    %+  has-pattern:tc  '{"locations":["DEU","FRA","ITA"]}'
                        u228-choroplethmap-encoded-constructor
    (has-pattern:tc '{"z":"__bdata__"}' u228-choroplethmap-encoded-constructor)
    %+  has-pattern:tc  '{"type":"choropleth"}'
                        u228-choroplethmap-encoded-constructor
  ==
::
++  test-v2-28-scatterpolar-constructor-serializes-encoded-r-theta-arrays
  ;:  weld
    (has-pattern:tc '{"r":"__bdata__"}' u228-scatterpolar-encoded-constructor)
    %+  has-pattern:tc  '{"theta":"__bdata__"}'
                        u228-scatterpolar-encoded-constructor
    %+  has-pattern:tc  '{"type":"scatterpolar"}'
                        u228-scatterpolar-encoded-constructor
  ==
::
++  test-v2-28-scattergeo-constructor-serializes-encoded-lon-lat-arrays
  ;:  weld
    (has-pattern:tc '{"lon":"__bdata__"}' u228-scattergeo-encoded-constructor)
    (has-pattern:tc '{"lat":"__bdata__"}' u228-scattergeo-encoded-constructor)
    (has-pattern:tc '{"type":"scattergeo"}' u228-scattergeo-encoded-constructor)
  ==
::
++  test-v2-28-scattermapbox-constructor-serializes-encoded-lon-lat-arrays
  ;:  weld
    %+  has-pattern:tc  '{"lon":"__bdata__"}'
                        u228-scattermapbox-encoded-constructor
    %+  has-pattern:tc  '{"lat":"__bdata__"}'
                        u228-scattermapbox-encoded-constructor
    %+  has-pattern:tc  '{"type":"scattermap"}'
                        u228-scattermapbox-encoded-constructor
  ==
::
++  test-v2-28-choroplethmapbox-constructor-encodes-z-keeps-locations-plain
  ;:  weld
    %+  has-pattern:tc  '{"locations":["A","B","C"]}'
                        u228-choroplethmapbox-encoded-constructor
    %+  has-pattern:tc  '{"z":"__bdata__"}'
                        u228-choroplethmapbox-encoded-constructor
    %+  has-pattern:tc  '{"type":"choroplethmap"}'
                        u228-choroplethmapbox-encoded-constructor
  ==
::
++  test-v2-28-densitymapbox-constructor-serializes-encoded-lon-lat-z-arrays
  ;:  weld
    %+  has-pattern:tc  '{"lon":"__bdata__"}'
                        u228-densitymapbox-encoded-constructor
    %+  has-pattern:tc  '{"lat":"__bdata__"}'
                        u228-densitymapbox-encoded-constructor
    (has-pattern:tc '{"z":"__bdata__"}' u228-densitymapbox-encoded-constructor)
    %+  has-pattern:tc  '{"type":"densitymap"}'
                        u228-densitymapbox-encoded-constructor
  ==
::
++  test-v2-28-scatterternary-constructor-serializes-encoded-a-b-c-arrays
  ;:  weld
    (has-pattern:tc '{"a":"__bdata__"}' u228-scatterternary-encoded-constructor)
    (has-pattern:tc '{"b":"__bdata__"}' u228-scatterternary-encoded-constructor)
    (has-pattern:tc '{"c":"__bdata__"}' u228-scatterternary-encoded-constructor)
  ==
::
++  test-v2-28-scattersmith-constructor-serializes-encoded-real-imag-arrays
  ;:  weld
    %+  has-pattern:tc  '{"real":"__bdata__"}'
                        u228-scattersmith-encoded-constructor
    %+  has-pattern:tc  '{"imag":"__bdata__"}'
                        u228-scattersmith-encoded-constructor
    %+  has-pattern:tc  '{"type":"scattersmith"}'
                        u228-scattersmith-encoded-constructor
  ==
::
++  test-v2-28-carpet-constructor-serializes-encoded-a-b-x-y-arrays
  ;:  weld
    (has-pattern:tc '{"a":"__bdata__"}' u228-carpet-encoded-constructor)
    (has-pattern:tc '{"b":"__bdata__"}' u228-carpet-encoded-constructor)
    (has-pattern:tc '{"x":"__bdata__"}' u228-carpet-encoded-constructor)
    (has-pattern:tc '{"y":"__bdata__"}' u228-carpet-encoded-constructor)
    (has-pattern:tc '{"type":"carpet"}' u228-carpet-encoded-constructor)
  ==
::
++  test-v2-28-scattercarpet-constructor-serializes-encoded-a-b-arrays
  ;:  weld
    (has-pattern:tc '{"a":"__bdata__"}' u228-scattercarpet-encoded-constructor)
    (has-pattern:tc '{"b":"__bdata__"}' u228-scattercarpet-encoded-constructor)
    %+  has-pattern:tc  '{"type":"scattercarpet"}'
                        u228-scattercarpet-encoded-constructor
  ==
::
++  test-v2-28-contourcarpet-constructor-serializes-encoded-z-a-b-arrays
  ;:  weld
    (has-pattern:tc '{"z":"__bdata__"}' u228-contourcarpet-encoded-constructor)
    (has-pattern:tc '{"a":"__bdata__"}' u228-contourcarpet-encoded-constructor)
    (has-pattern:tc '{"b":"__bdata__"}' u228-contourcarpet-encoded-constructor)
    %+  has-pattern:tc  '{"type":"contourcarpet"}'
                        u228-contourcarpet-encoded-constructor
  ==
::
++  test-v2-28-pie-constructor-serializes-encoded-values-and-labels
  ;:  weld
    (has-pattern:tc '{"values":"__bdata__"}' u228-pie-encoded-constructor)
    (has-pattern:tc '{"labels":"__bdata__"}' u228-pie-encoded-constructor)
    (has-pattern:tc '{"type":"pie"}' u228-pie-encoded-constructor)
  ==
::
++  test-v2-28-funnelarea-constructor-serializes-encoded-values-and-labels
  ;:  weld
    %+  has-pattern:tc  '{"values":"__bdata__"}'
                        u228-funnelarea-encoded-constructor
    %+  has-pattern:tc  '{"labels":"__bdata__"}'
                        u228-funnelarea-encoded-constructor
    (has-pattern:tc '{"type":"funnelarea"}' u228-funnelarea-encoded-constructor)
  ==
::
++  test-v2-28-sunburst-constructor-serializes-encoded-labels-parents-and-values
  ;:  weld
    (has-pattern:tc '{"labels":"__bdata__"}' u228-sunburst-encoded-constructor)
    (has-pattern:tc '{"parents":"__bdata__"}' u228-sunburst-encoded-constructor)
    (has-pattern:tc '{"values":"__bdata__"}' u228-sunburst-encoded-constructor)
    (has-pattern:tc '{"type":"sunburst"}' u228-sunburst-encoded-constructor)
  ==
::
++  test-v2-28-treemap-constructor-serializes-encoded-labels-parents-and-values
  ;:  weld
    (has-pattern:tc '{"labels":"__bdata__"}' u228-treemap-encoded-constructor)
    (has-pattern:tc '{"parents":"__bdata__"}' u228-treemap-encoded-constructor)
    (has-pattern:tc '{"values":"__bdata__"}' u228-treemap-encoded-constructor)
    (has-pattern:tc '{"type":"treemap"}' u228-treemap-encoded-constructor)
  ==
::
++  test-v2-28-icicle-constructor-serializes-encoded-labels-parents-and-values
  ;:  weld
    (has-pattern:tc '{"labels":"__bdata__"}' u228-icicle-encoded-constructor)
    (has-pattern:tc '{"parents":"__bdata__"}' u228-icicle-encoded-constructor)
    (has-pattern:tc '{"values":"__bdata__"}' u228-icicle-encoded-constructor)
    (has-pattern:tc '{"type":"icicle"}' u228-icicle-encoded-constructor)
  ==
::
++  test-v2-28-stacked-bar-helper-serializes-encoded-values-and-keys
  ;:  weld
    (has-pattern:tc '{"x":"__bdata__"}' u228-stackedbar-encoded-helper)
    (has-pattern:tc '{"y":"__bdata__"}' u228-stackedbar-encoded-helper)
    (has-pattern:tc '{"barmode":"stack"}' u228-stackedbar-encoded-helper)
  ==
::
++  test-v2-28-point-density-helper-serializes-encoded-x-and-y-on-both-traces
  ;:  weld
    (has-pattern:tc '{"x":"__bdata__"}' u228-pointdensity-encoded-helper)
    (has-pattern:tc '{"y":"__bdata__"}' u228-pointdensity-encoded-helper)
    %+  has-pattern:tc  '{"type":"histogram2dcontour"}'
                        u228-pointdensity-encoded-helper
    (has-pattern:tc '{"type":"scatter"}' u228-pointdensity-encoded-helper)
  ==
::
++  test-v2-28-point-polar-helper-serializes-encoded-r-and-theta
  ;:  weld
    (has-pattern:tc '{"r":"__bdata__"}' u228-pointpolar-encoded-helper)
    (has-pattern:tc '{"theta":"__bdata__"}' u228-pointpolar-encoded-helper)
    (has-pattern:tc '{"type":"scatterpolar"}' u228-pointpolar-encoded-helper)
  ==
::
++  test-v2-28-point-geo-helper-serializes-encoded-lon-and-lat
  ;:  weld
    (has-pattern:tc '{"lon":"__bdata__"}' u228-pointgeo-encoded-helper)
    (has-pattern:tc '{"lat":"__bdata__"}' u228-pointgeo-encoded-helper)
    (has-pattern:tc '{"type":"scattergeo"}' u228-pointgeo-encoded-helper)
  ==
::
++  test-v2-28-point-mapbox-helper-serializes-encoded-lon-and-lat
  ;:  weld
    (has-pattern:tc '{"lon":"__bdata__"}' u228-pointmapbox-encoded-helper)
    (has-pattern:tc '{"lat":"__bdata__"}' u228-pointmapbox-encoded-helper)
    (has-pattern:tc '{"type":"scattermap"}' u228-pointmapbox-encoded-helper)
  ==
::
++  test-v2-28-point-ternary-helper-serializes-encoded-a-b-and-c
  ;:  weld
    (has-pattern:tc '{"a":"__bdata__"}' u228-pointternary-encoded-helper)
    (has-pattern:tc '{"b":"__bdata__"}' u228-pointternary-encoded-helper)
    (has-pattern:tc '{"c":"__bdata__"}' u228-pointternary-encoded-helper)
  ==
::
++  test-v2-28-point-smith-helper-serializes-encoded-real-and-imag
  ;:  weld
    (has-pattern:tc '{"real":"__bdata__"}' u228-pointsmith-encoded-helper)
    (has-pattern:tc '{"imag":"__bdata__"}' u228-pointsmith-encoded-helper)
    (has-pattern:tc '{"type":"scattersmith"}' u228-pointsmith-encoded-helper)
  ==
::
++  test-v2-28-point-carpet-helper-serializes-encoded-a-and-b
  ;:  weld
    (has-pattern:tc '{"a":"__bdata__"}' u228-pointcarpet-encoded-helper)
    (has-pattern:tc '{"b":"__bdata__"}' u228-pointcarpet-encoded-helper)
    (has-pattern:tc '{"type":"scattercarpet"}' u228-pointcarpet-encoded-helper)
  ==
::
++  test-v2-28-doughnut-helper-serializes-encoded-values-and-labels
  ;:  weld
    (has-pattern:tc '{"values":"__bdata__"}' u228-doughnut-encoded-helper)
    (has-pattern:tc '{"labels":"__bdata__"}' u228-doughnut-encoded-helper)
    (has-pattern:tc '{"hole":0.4}' u228-doughnut-encoded-helper)
    (has-pattern:tc '{"type":"pie"}' u228-doughnut-encoded-helper)
  ==
::
++  test-v2-28-bar-trace-serializes-encoded-x-y-width-offset
  ;:  weld
    (has-pattern:tc '{"x":"__bdata__"}' u228-bar-with-encoded-arrays)
    (has-pattern:tc '{"y":"__bdata__"}' u228-bar-with-encoded-arrays)
    (has-pattern:tc '{"width":"__bdata__"}' u228-bar-with-encoded-arrays)
    (has-pattern:tc '{"offset":"__bdata__"}' u228-bar-with-encoded-arrays)
  ==
::
++  test-v2-28-bar-trace-serializes-encoded-ids-customdata-selectedpoints-text
  ;:  weld
    (has-pattern:tc '{"ids":"__bdata__"}' u228-bar-with-encoded-arrays)
    (has-pattern:tc '{"customdata":"__bdata__"}' u228-bar-with-encoded-arrays)
    %+  has-pattern:tc  '{"selectedpoints":"__bdata__"}'
                        u228-bar-with-encoded-arrays
    (has-pattern:tc '{"text":"__bdata__"}' u228-bar-with-encoded-arrays)
  ==
::
++  test-v2-28-funnel-trace-serializes-encoded-standard-data-array-fields
  ;:  weld
    (has-pattern:tc '{"x":"__bdata__"}' u228-funnel-with-encoded-arrays)
    (has-pattern:tc '{"y":"__bdata__"}' u228-funnel-with-encoded-arrays)
    (has-pattern:tc '{"ids":"__bdata__"}' u228-funnel-with-encoded-arrays)
    %+  has-pattern:tc  '{"customdata":"__bdata__"}'
                        u228-funnel-with-encoded-arrays
    %+  has-pattern:tc  '{"selectedpoints":"__bdata__"}'
                        u228-funnel-with-encoded-arrays
    (has-pattern:tc '{"text":"__bdata__"}' u228-funnel-with-encoded-arrays)
  ==
::
++  test-v2-28-waterfall-trace-serializes-encoded-x-y-width-offset
  ;:  weld
    (has-pattern:tc '{"x":"__bdata__"}' u228-waterfall-with-encoded-arrays)
    (has-pattern:tc '{"y":"__bdata__"}' u228-waterfall-with-encoded-arrays)
    (has-pattern:tc '{"width":"__bdata__"}' u228-waterfall-with-encoded-arrays)
    (has-pattern:tc '{"offset":"__bdata__"}' u228-waterfall-with-encoded-arrays)
  ==
::
++  test-v2-28-waterfall-trace-encodes-ids-customdata-selectedpoints-text
  ;:  weld
    (has-pattern:tc '{"ids":"__bdata__"}' u228-waterfall-with-encoded-arrays)
    %+  has-pattern:tc  '{"customdata":"__bdata__"}'
                        u228-waterfall-with-encoded-arrays
    %+  has-pattern:tc  '{"selectedpoints":"__bdata__"}'
                        u228-waterfall-with-encoded-arrays
    (has-pattern:tc '{"text":"__bdata__"}' u228-waterfall-with-encoded-arrays)
  ==
::
++  test-v2-28-histogram-trace-serializes-encoded-standard-data-array-fields
  ;:  weld
    (has-pattern:tc '{"x":"__bdata__"}' u228-histogram-with-encoded-arrays)
    (has-pattern:tc '{"y":"__bdata__"}' u228-histogram-with-encoded-arrays)
    (has-pattern:tc '{"ids":"__bdata__"}' u228-histogram-with-encoded-arrays)
    %+  has-pattern:tc  '{"customdata":"__bdata__"}'
                        u228-histogram-with-encoded-arrays
    %+  has-pattern:tc  '{"selectedpoints":"__bdata__"}'
                        u228-histogram-with-encoded-arrays
    (has-pattern:tc '{"text":"__bdata__"}' u228-histogram-with-encoded-arrays)
  ==
::
++  test-v2-28-boxplot-trace-serializes-encoded-sample-and-computed-stat-fields
  ;:  weld
    (has-pattern:tc '{"x":"__bdata__"}' u228-boxplot-with-encoded-arrays)
    (has-pattern:tc '{"ids":"__bdata__"}' u228-boxplot-with-encoded-arrays)
    %+  has-pattern:tc  '{"customdata":"__bdata__"}'
                        u228-boxplot-with-encoded-arrays
    %+  has-pattern:tc  '{"selectedpoints":"__bdata__"}'
                        u228-boxplot-with-encoded-arrays
    (has-pattern:tc '{"text":"__bdata__"}' u228-boxplot-with-encoded-arrays)
    (has-pattern:tc '{"q1":"__bdata__"}' u228-boxplot-with-encoded-arrays)
    (has-pattern:tc '{"median":"__bdata__"}' u228-boxplot-with-encoded-arrays)
    (has-pattern:tc '{"q3":"__bdata__"}' u228-boxplot-with-encoded-arrays)
    %+  has-pattern:tc  '{"lowerfence":"__bdata__"}'
                        u228-boxplot-with-encoded-arrays
    %+  has-pattern:tc  '{"upperfence":"__bdata__"}'
                        u228-boxplot-with-encoded-arrays
    %+  has-pattern:tc  '{"notchspan":"__bdata__"}'
                        u228-boxplot-with-encoded-arrays
    (has-pattern:tc '{"mean":"__bdata__"}' u228-boxplot-with-encoded-arrays)
    (has-pattern:tc '{"sd":"__bdata__"}' u228-boxplot-with-encoded-arrays)
  ==
::
++  test-v2-28-violin-trace-serializes-encoded-standard-data-array-fields
  ;:  weld
    (has-pattern:tc '{"x":"__bdata__"}' u228-violin-with-encoded-arrays)
    (has-pattern:tc '{"y":"__bdata__"}' u228-violin-with-encoded-arrays)
    (has-pattern:tc '{"ids":"__bdata__"}' u228-violin-with-encoded-arrays)
    %+  has-pattern:tc  '{"customdata":"__bdata__"}'
                        u228-violin-with-encoded-arrays
    %+  has-pattern:tc  '{"selectedpoints":"__bdata__"}'
                        u228-violin-with-encoded-arrays
    (has-pattern:tc '{"text":"__bdata__"}' u228-violin-with-encoded-arrays)
  ==
::
++  test-v2-28-ohlc-trace-serializes-encoded-finance-arrays
  ;:  weld
    (has-pattern:tc '{"x":"__bdata__"}' u228-ohlc-with-encoded-arrays)
    (has-pattern:tc '{"ids":"__bdata__"}' u228-ohlc-with-encoded-arrays)
    (has-pattern:tc '{"customdata":"__bdata__"}' u228-ohlc-with-encoded-arrays)
    %+  has-pattern:tc  '{"selectedpoints":"__bdata__"}'
                        u228-ohlc-with-encoded-arrays
    (has-pattern:tc '{"text":"__bdata__"}' u228-ohlc-with-encoded-arrays)
    (has-pattern:tc '{"open":"__bdata__"}' u228-ohlc-with-encoded-arrays)
    (has-pattern:tc '{"high":"__bdata__"}' u228-ohlc-with-encoded-arrays)
    (has-pattern:tc '{"low":"__bdata__"}' u228-ohlc-with-encoded-arrays)
    (has-pattern:tc '{"close":"__bdata__"}' u228-ohlc-with-encoded-arrays)
  ==
::
++  test-v2-28-candlestick-trace-serializes-encoded-finance-arrays
  ;:  weld
    (has-pattern:tc '{"x":"__bdata__"}' u228-candlestick-with-encoded-arrays)
    (has-pattern:tc '{"ids":"__bdata__"}' u228-candlestick-with-encoded-arrays)
    %+  has-pattern:tc  '{"customdata":"__bdata__"}'
                        u228-candlestick-with-encoded-arrays
    %+  has-pattern:tc  '{"selectedpoints":"__bdata__"}'
                        u228-candlestick-with-encoded-arrays
    (has-pattern:tc '{"text":"__bdata__"}' u228-candlestick-with-encoded-arrays)
    (has-pattern:tc '{"open":"__bdata__"}' u228-candlestick-with-encoded-arrays)
    (has-pattern:tc '{"high":"__bdata__"}' u228-candlestick-with-encoded-arrays)
    (has-pattern:tc '{"low":"__bdata__"}' u228-candlestick-with-encoded-arrays)
    %+  has-pattern:tc  '{"close":"__bdata__"}'
                        u228-candlestick-with-encoded-arrays
  ==
::
++  test-v2-28-splom-trace-serializes-encoded-metadata-arrays
  ;:  weld
    %+  has-pattern:tc  '{"dimensions":[{"label":"A","values":"__bdata__"}]}'
                        u228-splom-with-encoded-arrays
    (has-pattern:tc '{"ids":"__bdata__"}' u228-splom-with-encoded-arrays)
    (has-pattern:tc '{"customdata":"__bdata__"}' u228-splom-with-encoded-arrays)
    %+  has-pattern:tc  '{"selectedpoints":"__bdata__"}'
                        u228-splom-with-encoded-arrays
    (has-pattern:tc '{"text":"__bdata__"}' u228-splom-with-encoded-arrays)
  ==
::
++  test-v2-28-histogram2d-trace-encodes-standard-matrix-data-arrays
  ;:  weld
    (has-pattern:tc '{"x":"__bdata__"}' u228-histogram2d-with-encoded-arrays)
    (has-pattern:tc '{"y":"__bdata__"}' u228-histogram2d-with-encoded-arrays)
    (has-pattern:tc '{"z":"__bdata__"}' u228-histogram2d-with-encoded-arrays)
    (has-pattern:tc '{"shape":"2,3"}' u228-histogram2d-with-encoded-arrays)
    (has-pattern:tc '{"ids":"__bdata__"}' u228-histogram2d-with-encoded-arrays)
    %+  has-pattern:tc  '{"customdata":"__bdata__"}'
                        u228-histogram2d-with-encoded-arrays
  ==
::
++  test-v2-28-histogram2dcontour-trace-encodes-standard-matrix-data-arrays
  ;:  weld
    %+  has-pattern:tc  '{"x":"__bdata__"}'
                        u228-histogram2dcontour-with-encoded-arrays
    %+  has-pattern:tc  '{"y":"__bdata__"}'
                        u228-histogram2dcontour-with-encoded-arrays
    %+  has-pattern:tc  '{"z":"__bdata__"}'
                        u228-histogram2dcontour-with-encoded-arrays
    %+  has-pattern:tc  '{"shape":"2,2"}'
                        u228-histogram2dcontour-with-encoded-arrays
    %+  has-pattern:tc  '{"ids":"__bdata__"}'
                        u228-histogram2dcontour-with-encoded-arrays
    %+  has-pattern:tc  '{"customdata":"__bdata__"}'
                        u228-histogram2dcontour-with-encoded-arrays
  ==
::
++  test-v2-28-heatmap-trace-serializes-encoded-x-y-z-text-and-customdata
  ;:  weld
    (has-pattern:tc '{"x":"__bdata__"}' u228-heatmap-with-encoded-arrays)
    (has-pattern:tc '{"y":"__bdata__"}' u228-heatmap-with-encoded-arrays)
    (has-pattern:tc '{"z":"__bdata__"}' u228-heatmap-with-encoded-arrays)
    (has-pattern:tc '{"shape":"2,3"}' u228-heatmap-with-encoded-arrays)
    (has-pattern:tc '{"ids":"__bdata__"}' u228-heatmap-with-encoded-arrays)
    (has-pattern:tc '{"text":"__bdata__"}' u228-heatmap-with-encoded-arrays)
    %+  has-pattern:tc  '{"customdata":"__bdata__"}'
                        u228-heatmap-with-encoded-arrays
  ==
::
++  test-v2-28-contour-trace-serializes-encoded-x-y-z-text-and-customdata
  ;:  weld
    (has-pattern:tc '{"x":"__bdata__"}' u228-contour-with-encoded-arrays)
    (has-pattern:tc '{"y":"__bdata__"}' u228-contour-with-encoded-arrays)
    (has-pattern:tc '{"z":"__bdata__"}' u228-contour-with-encoded-arrays)
    (has-pattern:tc '{"shape":"2,3"}' u228-contour-with-encoded-arrays)
    (has-pattern:tc '{"ids":"__bdata__"}' u228-contour-with-encoded-arrays)
    (has-pattern:tc '{"text":"__bdata__"}' u228-contour-with-encoded-arrays)
    %+  has-pattern:tc  '{"customdata":"__bdata__"}'
                        u228-contour-with-encoded-arrays
  ==
::
++  test-v2-28-image-trace-serializes-encoded-metadata-arrays
  ;:  weld
    %+  has-pattern:tc  '{"ids":"__bdata__"}'
                        u228-image-with-encoded-metadata-arrays
    %+  has-pattern:tc  '{"text":"__bdata__"}'
                        u228-image-with-encoded-metadata-arrays
    %+  has-pattern:tc  '{"customdata":"__bdata__"}'
                        u228-image-with-encoded-metadata-arrays
  ==
::
++  test-v2-28-scatter3d-trace-serializes-encoded-xyz-text-and-customdata-arrays
  ;:  weld
    (has-pattern:tc '{"ids":"__bdata__"}' u228-scatter3d-with-encoded-arrays)
    (has-pattern:tc '{"x":"__bdata__"}' u228-scatter3d-with-encoded-arrays)
    (has-pattern:tc '{"y":"__bdata__"}' u228-scatter3d-with-encoded-arrays)
    (has-pattern:tc '{"z":"__bdata__"}' u228-scatter3d-with-encoded-arrays)
    (has-pattern:tc '{"text":"__bdata__"}' u228-scatter3d-with-encoded-arrays)
    %+  has-pattern:tc  '{"customdata":"__bdata__"}'
                        u228-scatter3d-with-encoded-arrays
  ==
::
++  test-v2-28-surface-trace-serializes-encoded-matrix-z-and-opacityscale-arrays
  ;:  weld
    (has-pattern:tc '{"ids":"__bdata__"}' u228-surface-with-encoded-arrays)
    (has-pattern:tc '{"x":"__bdata__"}' u228-surface-with-encoded-arrays)
    (has-pattern:tc '{"y":"__bdata__"}' u228-surface-with-encoded-arrays)
    (has-pattern:tc '{"z":"__bdata__"}' u228-surface-with-encoded-arrays)
    (has-pattern:tc '{"shape":"2,2"}' u228-surface-with-encoded-arrays)
    (has-pattern:tc '{"text":"__bdata__"}' u228-surface-with-encoded-arrays)
    %+  has-pattern:tc  '{"customdata":"__bdata__"}'
                        u228-surface-with-encoded-arrays
    %+  has-pattern:tc  '{"opacityscale":"__bdata__"}'
                        u228-surface-with-encoded-arrays
  ==
::
++  test-v2-28-mesh3d-trace-serializes-encoded-topology-and-intensity-arrays
  ;:  weld
    (has-pattern:tc '{"ids":"__bdata__"}' u228-mesh3d-with-encoded-arrays)
    (has-pattern:tc '{"x":"__bdata__"}' u228-mesh3d-with-encoded-arrays)
    (has-pattern:tc '{"y":"__bdata__"}' u228-mesh3d-with-encoded-arrays)
    (has-pattern:tc '{"z":"__bdata__"}' u228-mesh3d-with-encoded-arrays)
    (has-pattern:tc '{"i":"__bdata__"}' u228-mesh3d-with-encoded-arrays)
    (has-pattern:tc '{"j":"__bdata__"}' u228-mesh3d-with-encoded-arrays)
    (has-pattern:tc '{"k":"__bdata__"}' u228-mesh3d-with-encoded-arrays)
    (has-pattern:tc '{"intensity":"__bdata__"}' u228-mesh3d-with-encoded-arrays)
    (has-pattern:tc '{"text":"__bdata__"}' u228-mesh3d-with-encoded-arrays)
    %+  has-pattern:tc  '{"customdata":"__bdata__"}'
                        u228-mesh3d-with-encoded-arrays
  ==
::
++  test-v2-28-cone-trace-serializes-encoded-vector-field-arrays
  ;:  weld
    (has-pattern:tc '{"ids":"__bdata__"}' u228-cone-with-encoded-arrays)
    (has-pattern:tc '{"x":"__bdata__"}' u228-cone-with-encoded-arrays)
    (has-pattern:tc '{"y":"__bdata__"}' u228-cone-with-encoded-arrays)
    (has-pattern:tc '{"z":"__bdata__"}' u228-cone-with-encoded-arrays)
    (has-pattern:tc '{"u":"__bdata__"}' u228-cone-with-encoded-arrays)
    (has-pattern:tc '{"v":"__bdata__"}' u228-cone-with-encoded-arrays)
    (has-pattern:tc '{"w":"__bdata__"}' u228-cone-with-encoded-arrays)
    (has-pattern:tc '{"text":"__bdata__"}' u228-cone-with-encoded-arrays)
    (has-pattern:tc '{"customdata":"__bdata__"}' u228-cone-with-encoded-arrays)
  ==
::
++  test-v2-28-streamtube-trace-serializes-encoded-vector-field-arrays
  ;:  weld
    (has-pattern:tc '{"ids":"__bdata__"}' u228-streamtube-with-encoded-arrays)
    (has-pattern:tc '{"x":"__bdata__"}' u228-streamtube-with-encoded-arrays)
    (has-pattern:tc '{"y":"__bdata__"}' u228-streamtube-with-encoded-arrays)
    (has-pattern:tc '{"z":"__bdata__"}' u228-streamtube-with-encoded-arrays)
    (has-pattern:tc '{"u":"__bdata__"}' u228-streamtube-with-encoded-arrays)
    (has-pattern:tc '{"v":"__bdata__"}' u228-streamtube-with-encoded-arrays)
    (has-pattern:tc '{"w":"__bdata__"}' u228-streamtube-with-encoded-arrays)
    (has-pattern:tc '{"text":"__bdata__"}' u228-streamtube-with-encoded-arrays)
    %+  has-pattern:tc  '{"customdata":"__bdata__"}'
                        u228-streamtube-with-encoded-arrays
  ==
::
++  test-v2-28-volume-trace-serializes-encoded-value-and-opacityscale-arrays
  ;:  weld
    (has-pattern:tc '{"ids":"__bdata__"}' u228-volume-with-encoded-arrays)
    (has-pattern:tc '{"x":"__bdata__"}' u228-volume-with-encoded-arrays)
    (has-pattern:tc '{"y":"__bdata__"}' u228-volume-with-encoded-arrays)
    (has-pattern:tc '{"z":"__bdata__"}' u228-volume-with-encoded-arrays)
    (has-pattern:tc '{"value":"__bdata__"}' u228-volume-with-encoded-arrays)
    (has-pattern:tc '{"text":"__bdata__"}' u228-volume-with-encoded-arrays)
    %+  has-pattern:tc  '{"customdata":"__bdata__"}'
                        u228-volume-with-encoded-arrays
    %+  has-pattern:tc  '{"opacityscale":"__bdata__"}'
                        u228-volume-with-encoded-arrays
    (has-pattern:tc '{"shape":"3,2"}' u228-volume-with-encoded-arrays)
  ==
::
++  test-v2-28-isosurface-trace-serializes-encoded-value-and-opacityscale-arrays
  ;:  weld
    (has-pattern:tc '{"ids":"__bdata__"}' u228-isosurface-with-encoded-arrays)
    (has-pattern:tc '{"x":"__bdata__"}' u228-isosurface-with-encoded-arrays)
    (has-pattern:tc '{"y":"__bdata__"}' u228-isosurface-with-encoded-arrays)
    (has-pattern:tc '{"z":"__bdata__"}' u228-isosurface-with-encoded-arrays)
    (has-pattern:tc '{"value":"__bdata__"}' u228-isosurface-with-encoded-arrays)
    (has-pattern:tc '{"text":"__bdata__"}' u228-isosurface-with-encoded-arrays)
    %+  has-pattern:tc  '{"customdata":"__bdata__"}'
                        u228-isosurface-with-encoded-arrays
    %+  has-pattern:tc  '{"opacityscale":"__bdata__"}'
                        u228-isosurface-with-encoded-arrays
    (has-pattern:tc '{"shape":"3,2"}' u228-isosurface-with-encoded-arrays)
  ==
::
++  test-v2-28-scatterpolar-trace-serializes-encoded-polar-and-metadata-arrays
  ;:  weld
    (has-pattern:tc '{"ids":"__bdata__"}' u228-scatterpolar-with-encoded-arrays)
    (has-pattern:tc '{"r":"__bdata__"}' u228-scatterpolar-with-encoded-arrays)
    %+  has-pattern:tc  '{"theta":"__bdata__"}'
                        u228-scatterpolar-with-encoded-arrays
    %+  has-pattern:tc  '{"text":"__bdata__"}'
                        u228-scatterpolar-with-encoded-arrays
    %+  has-pattern:tc  '{"customdata":"__bdata__"}'
                        u228-scatterpolar-with-encoded-arrays
    %+  has-pattern:tc  '{"selectedpoints":"__bdata__"}'
                        u228-scatterpolar-with-encoded-arrays
  ==
::
++  test-v2-28-scattergeo-trace-serializes-encoded-lat-lon-and-metadata-arrays
  ;:  weld
    (has-pattern:tc '{"ids":"__bdata__"}' u228-scattergeo-with-encoded-arrays)
    (has-pattern:tc '{"lat":"__bdata__"}' u228-scattergeo-with-encoded-arrays)
    (has-pattern:tc '{"lon":"__bdata__"}' u228-scattergeo-with-encoded-arrays)
    (has-pattern:tc '{"text":"__bdata__"}' u228-scattergeo-with-encoded-arrays)
    %+  has-pattern:tc  '{"customdata":"__bdata__"}'
                        u228-scattergeo-with-encoded-arrays
    %+  has-pattern:tc  '{"selectedpoints":"__bdata__"}'
                        u228-scattergeo-with-encoded-arrays
  ==
::
++  test-v2-28-carpet-trace-serializes-encoded-coordinate-and-metadata-arrays
  ;:  weld
    (has-pattern:tc '{"ids":"__bdata__"}' u228-carpet-with-encoded-arrays)
    (has-pattern:tc '{"x":"__bdata__"}' u228-carpet-with-encoded-arrays)
    (has-pattern:tc '{"y":"__bdata__"}' u228-carpet-with-encoded-arrays)
    (has-pattern:tc '{"a":"__bdata__"}' u228-carpet-with-encoded-arrays)
    (has-pattern:tc '{"b":"__bdata__"}' u228-carpet-with-encoded-arrays)
    %+  has-pattern:tc  '{"customdata":"__bdata__"}'
                        u228-carpet-with-encoded-arrays
  ==
::
++  test-v2-28-pie-trace-encodes-values-labels-text-meta-and-customdata
  ;:  weld
    (has-pattern:tc '{"ids":"__bdata__"}' u228-pie-with-encoded-arrays)
    (has-pattern:tc '{"values":"__bdata__"}' u228-pie-with-encoded-arrays)
    (has-pattern:tc '{"labels":"__bdata__"}' u228-pie-with-encoded-arrays)
    (has-pattern:tc '{"text":"__bdata__"}' u228-pie-with-encoded-arrays)
    (has-pattern:tc '{"meta":"__bdata__"}' u228-pie-with-encoded-arrays)
    (has-pattern:tc '{"customdata":"__bdata__"}' u228-pie-with-encoded-arrays)
  ==
::
++  test-v2-28-sunburst-trace-serializes-encoded-hierarchy-arrays
  ;:  weld
    (has-pattern:tc '{"ids":"__bdata__"}' u228-sunburst-with-encoded-arrays)
    (has-pattern:tc '{"parents":"__bdata__"}' u228-sunburst-with-encoded-arrays)
    (has-pattern:tc '{"values":"__bdata__"}' u228-sunburst-with-encoded-arrays)
    (has-pattern:tc '{"labels":"__bdata__"}' u228-sunburst-with-encoded-arrays)
    (has-pattern:tc '{"text":"__bdata__"}' u228-sunburst-with-encoded-arrays)
    (has-pattern:tc '{"meta":"__bdata__"}' u228-sunburst-with-encoded-arrays)
    %+  has-pattern:tc  '{"customdata":"__bdata__"}'
                        u228-sunburst-with-encoded-arrays
  ==
::
++  test-v2-28-parallelcoord-trace-serializes-encoded-metadata-arrays
  ;:  weld
    %+  has-pattern:tc  '{"dimensions":[{"label":"A","values":"__bdata__"}]}'
                        u228-parallelcoord-with-encoded-arrays
    %+  has-pattern:tc  '{"ids":"__bdata__"}'
                        u228-parallelcoord-with-encoded-arrays
    %+  has-pattern:tc  '{"meta":"__bdata__"}'
                        u228-parallelcoord-with-encoded-arrays
    %+  has-pattern:tc  '{"customdata":"__bdata__"}'
                        u228-parallelcoord-with-encoded-arrays
  ==
::
++  test-v2-28-sankey-trace-serializes-encoded-metadata-arrays
  ;:  weld
    (has-pattern:tc '{"ids":"__bdata__"}' u228-sankey-with-encoded-arrays)
    (has-pattern:tc '{"meta":"__bdata__"}' u228-sankey-with-encoded-arrays)
    %+  has-pattern:tc  '{"customdata":"__bdata__"}'
                        u228-sankey-with-encoded-arrays
    %+  has-pattern:tc  '{"selectedpoints":"__bdata__"}'
                        u228-sankey-with-encoded-arrays
  ==
::
++  test-v2-28-sankey-node-align-right-serializes-on-node-object
  %+  has-pattern:tc  '{"node":{"align":"right","label":["A","B","C"]}}'
                      u228-sankey-with-node-align-right
::
++  test-v2-28-sankey-chart-overload-serializes-align-on-node-object
  %+  has-pattern:tc
      '{"node":{"align":"left","label":["A","B","C"],"line":{}}}'
      u228-sankey-with-node-align-via-chart-overload
::
++  test-v2-28-sankey-node-color-is-serialized-as-encoded-object
  (has-pattern:tc '{"color":"__bdata__"}' u228-sankey-with-encoded-node-arrays)
::
++  test-v2-28-sankey-node-customdata-is-serialized-as-encoded-object
  %+  has-pattern:tc  '{"customdata":"__bdata__"}'
                      u228-sankey-with-encoded-node-arrays
::
++  test-v2-28-sankey-node-x-is-serialized-as-encoded-object
  (has-pattern:tc '{"x":"__bdata__"}' u228-sankey-with-encoded-node-arrays)
::
++  test-v2-28-sankey-node-y-is-serialized-as-encoded-object
  (has-pattern:tc '{"y":"__bdata__"}' u228-sankey-with-encoded-node-arrays)
::
++  test-v2-28-sankey-link-source-is-serialized-as-encoded-object
  (has-pattern:tc '{"source":"__bdata__"}' u228-sankey-with-encoded-link-arrays)
::
++  test-v2-28-sankey-link-target-is-serialized-as-encoded-object
  (has-pattern:tc '{"target":"__bdata__"}' u228-sankey-with-encoded-link-arrays)
::
++  test-v2-28-sankey-link-value-is-serialized-as-encoded-object
  (has-pattern:tc '{"value":"__bdata__"}' u228-sankey-with-encoded-link-arrays)
::
++  test-v2-28-sankey-link-color-is-serialized-as-encoded-object
  (has-pattern:tc '{"color":"__bdata__"}' u228-sankey-with-encoded-link-arrays)
::
++  test-v2-28-sankey-link-customdata-is-serialized-as-encoded-object
  %+  has-pattern:tc  '{"customdata":"__bdata__"}'
                      u228-sankey-with-encoded-link-arrays
::
++  test-v2-28-parallelcoord-dimension-a-values-are-serialized-as-encoded-object
  %+  has-pattern:tc  '{"values":"__bdata__"}'
                      u228-parallelcoord-with-encoded-dimensions
::
++  test-v2-28-parallelcategories-dimension-values-are-encoded
  %+  has-pattern:tc  '{"values":"__bdata__"}'
                      u228-parallelcategories-with-encoded-dimensions
::
::  plotly.js 2.28 charts
::
++  u228-scatter-x-y-encoded
  ^-  chart:plot
  %-  one-trace:tc
  :-  %scatter
  :~
      [%name 'encoded scatter']
      [%mode ~[%lines %markers]]
      [%x (nums:tc '[1.0,2.0]')]
      [%y (nums:tc '[3.0,4.0]')]
  ==
::
++  u228-scatter-fully-encoded-with-error-bars
  ^-  chart:plot
  %-  one-trace:tc
  :-  %scatter
  :~
      [%name 'encoded scatter + error bars']
      [%mode ~[%lines %markers]]
      [%x (nums:tc '[1.0,2.0,3.0]')]
      [%y (nums:tc '[4.0,5.0,6.0]')]
      [%ids [%sd ~[--101 --102 --103]]]
      [%custom-data (nums:tc '[10.0,20.0,30.0]')]
      [%raw 'selectedpoints' (raw:tc '{"bdata":"AAAAAAIAAAA=","dtype":"i4"}')]
      :+  %raw
          'text'
          (raw:tc '{"bdata":"AAAAAAAAHEAAAAAAAAAgQAAAAAAAACJA","dtype":"f8"}')
      [%x-error ~[[%type %data] [%array (nums:tc '[0.1,0.2,0.3]')]]]
      :-  %y-error
          :~  [%type %data]
              [%array (nums:tc '[0.4,0.5,0.6]')]
              [%arrayminus (nums:tc '[0.3,0.2,0.1]')]
          ==
  ==
::
++  u228-point-encoded-constructor
  ^-  chart:plot
  %^  point:lib  (nums:tc '[1.0,2.0,3.0]')
                 (nums:tc '[4.0,5.0,6.0]')
                 ~[[%name 'encoded point']]
::
++  u228-line-encoded-constructor
  ^-  chart:plot
  %^  line:lib  (nums:tc '[1.0,2.0]')
                (nums:tc '[3.0,4.0]')
                ~[[%name 'encoded line']]
::
++  u228-spline-encoded-constructor
  ^-  chart:plot
  %^  spline:lib  (nums:tc '[1.0,2.0,3.0]')
                  (nums:tc '[3.0,1.0,4.0]')
                  ~[[%name 'encoded spline'] [%line ~[[%smoothing .~0.7]]]]
::
++  u228-bubble-encoded-constructor
  ^-  chart:plot
  %:  bubble:lib  (nums:tc '[1.0,2.0,3.0]')
                  (nums:tc '[6.0,5.0,4.0]')
                  ~[.~10 .~20 .~30]
                  ~[[%name 'encoded bubble']]
  ==
::
++  u228-area-encoded-constructor
  ^-  chart:plot
  %^  area:lib  (nums:tc '[1.0,2.0,3.0]')
                (nums:tc '[2.0,4.0,3.0]')
                ~[[%name 'encoded area']]
::
++  u228-splinearea-encoded-constructor
  ^-  chart:plot
  %^  spline-area:lib  (nums:tc '[1.0,2.0,3.0]')
                       (nums:tc '[3.0,2.0,5.0]')
                       :~  [%name 'encoded spline area']
                           [%line ~[[%smoothing .~0.6]]]
                       ==
::
++  u228-stackedarea-encoded-constructor
  ^-  chart:plot
  %^  stacked-area:lib  (nums:tc '[1.0,2.0,3.0]')
                        (nums:tc '[1.0,3.0,2.0]')
                        ~[[%name 'encoded stacked area']]
::
++  u228-range-encoded-constructor
  ^-  chart:plot
  %:  range:lib  (nums:tc '[1.0,2.0]')
                 (nums:tc '[3.0,4.0]')
                 (nums:tc '[4.0,5.0]')
                 (nums:tc '[2.0,3.0]')
                 ~[%lines]
                 ~[[%name 'encoded range']]
  ==
::
++  u228-scatter-encoded-constructor
  ^-  chart:plot
  %:  scatter:lib  (nums:tc '[1.0,2.0,3.0]')
                   (nums:tc '[3.0,1.0,4.0]')
                   ~[%lines %markers]
                   ~[[%name 'encoded scatter root']]
  ==
::
++  u228-bar-encoded-constructor
  ^-  chart:plot
  %+  bar:lib  (nums:tc '[10.0,20.0,30.0]')
               :~  [%name 'encoded bar']
                   [%y (nums:tc '[1.0,2.0,3.0]')]
                   :+  %raw
                       'width'
                       %-  raw:tc
                           '''
                           {"bdata":"MzMzMzMz0z+amZmZmZnZPwAAAAAAAOA/",
                           "dtype":"f8"}
                           '''
               ==
::
++  u228-funnel-encoded-constructor
  ^-  chart:plot
  %^  funnel:lib  (nums:tc '[30.0,20.0,10.0]')
                  (nums:tc '[1.0,2.0,3.0]')
                  ~[[%name 'encoded funnel']]
::
++  u228-waterfall-encoded-constructor
  ^-  chart:plot
  %^  waterfall:lib  (nums:tc '[1.0,2.0,3.0]')
                     (nums:tc '[5.0,-2.0,4.0]')
                     :~  [%name 'encoded waterfall']
                         :+  %raw
                             'width'
                             %-  raw:tc
                                 '''
                                 {"bdata":"MzMzMzMz0z+amZmZmZnZPwAAAAAAAOA/",
                                 "dtype":"f8"}
                                 '''
                     ==
::
++  u228-histogram-encoded-constructor
  ^-  chart:plot
  %^  histogram:lib  (nums:tc '[1.0,2.0,2.0,3.0]')
                     %v
                     ~[[%name 'encoded histogram']]
::
++  u228-boxplot-encoded-constructor
  ^-  chart:plot
  (box-plot:lib (nums:tc '[1.0,2.0,3.0]') %v ~[[%name 'encoded boxplot']])
::
++  u228-violin-encoded-constructor
  ^-  chart:plot
  (violin:lib (nums:tc '[1.0,2.0,3.0]') %v ~[[%name 'encoded violin']])
::
++  u228-ohlc-encoded-constructor
  ^-  chart:plot
  %.  %:  ohlc:lib  (nums:tc '[10.0,11.0,12.0]')
                    (nums:tc '[15.0,16.0,17.0]')
                    (nums:tc '[8.0,9.0,10.0]')
                    (nums:tc '[12.0,13.0,14.0]')
                    ~[[%name 'encoded ohlc'] [%x (nums:tc '[1.0,2.0,3.0]')]]
      ==
  (with-x-axis-range-slider:lib 1 ~[[%visible |]])
::
++  u228-candlestick-encoded-constructor
  ^-  chart:plot
  %.  %:  candlestick:lib  (nums:tc '[10.0,11.0,12.0]')
                           (nums:tc '[15.0,16.0,17.0]')
                           (nums:tc '[8.0,9.0,10.0]')
                           (nums:tc '[12.0,13.0,14.0]')
                           (nums:tc '[1.0,2.0,3.0]')
                           ~[[%name 'encoded candlestick']]
      ==
  (with-x-axis-range-slider:lib 1 ~[[%visible |]])
::
++  u228-splom-encoded-constructor
  ^-  chart:plot
  %+  splom:lib
    :~  ~[[%label 'A'] [%values (nums:tc '[1.0,2.0,3.0]')]]
        ~[[%label 'B'] [%values (nums:tc '[4.0,5.0,6.0]')]]
        ~[[%label 'C'] [%values (nums:tc '[7.0,8.0,9.0]')]]
    ==
  ~[[%name 'encoded chart splom'] [%show-lower-half |]]
::
++  u228-histogram2d-encoded-constructor
  ^-  chart:plot
  %^  histogram-2d:lib  (nums:tc '[1.0,2.0,3.0]')
                        (nums:tc '[4.0,5.0,6.0]')
                        :~  [%name 'encoded histogram2d']
                            [%z (rows:tc '[[1.0,2.0],[3.0,4.0]]')]
                        ==
::
++  u228-histogram2dcontour-encoded-constructor
  ^-  chart:plot
  %^  histogram-2d-contour:lib  (nums:tc '[1.0,2.0,3.0]')
                                (nums:tc '[4.0,5.0,6.0]')
                                :~  [%name 'encoded histogram2dcontour']
                                    [%z (rows:tc '[[1.0,2.0],[3.0,4.0]]')]
                                ==
::
++  u228-heatmap-encoded-constructor
  ^-  chart:plot
  %.  %+  heatmap:lib  (rows:tc '[[1.0,2.0,3.0],[4.0,5.0,6.0]]')
                       :~  [%name 'encoded heatmap']
                           [%x (nums:tc '[10.0,20.0,30.0]')]
                           [%y (nums:tc '[100.0,200.0]')]
                       ==
  (with-y-axis:lib 1 ~[[%auto-range %reversed]])
::
++  u228-contour-encoded-constructor
  ^-  chart:plot
  %+  contour:lib  (rows:tc '[[1.0,2.0],[3.0,4.0]]')
                   :~  [%name 'encoded contour']
                       [%x (nums:tc '[10.0,20.0]')]
                       [%y (nums:tc '[100.0,200.0]')]
                   ==
::
++  u228-scatter3d-encoded-constructor
  ^-  chart:plot
  %:  scatter-3d:lib  (nums:tc '[1.0,2.0,3.0]')
                      (nums:tc '[4.0,5.0,6.0]')
                      (nums:tc '[7.0,8.0,9.0]')
                      ~[%markers]
                      ~[[%name 'encoded scatter3d']]
  ==
::
++  u228-surface-encoded-constructor
  ^-  chart:plot
  %+  surface:lib  (rows:tc '[[1.0,2.0],[3.0,4.0]]')
                   :~  [%name 'encoded surface']
                       [%x (nums:tc '[10.0,20.0]')]
                       [%y (nums:tc '[100.0,200.0]')]
                   ==
::
++  u228-mesh3d-encoded-constructor
  ^-  chart:plot
  %:  mesh-3d:lib  (nums:tc '[0.0,1.0,0.0]')
                   (nums:tc '[0.0,0.0,1.0]')
                   (nums:tc '[0.0,0.0,0.0]')
                   :~  [%name 'encoded mesh3d']
                       [%i [%sd ~[--0]]]
                       [%j [%sd ~[--1]]]
                       [%k [%sd ~[--2]]]
                       [%intensity (nums:tc '[0.1,0.2,0.3]')]
                   ==
  ==
::
++  u228-cone-encoded-constructor
  ^-  chart:plot
  %:  cone:lib  (nums:tc '[1.0,2.0]')
                (nums:tc '[3.0,4.0]')
                (nums:tc '[5.0,6.0]')
                (nums:tc '[0.1,0.2]')
                (nums:tc '[0.3,0.4]')
                (nums:tc '[0.5,0.6]')
                ~[[%name 'encoded cone']]
  ==
::
++  u228-streamtube-encoded-constructor
  ^-  chart:plot
  %:  stream-tube:lib  (nums:tc '[1.0,2.0]')
                       (nums:tc '[3.0,4.0]')
                       (nums:tc '[5.0,6.0]')
                       (nums:tc '[0.1,0.2]')
                       (nums:tc '[0.3,0.4]')
                       (nums:tc '[0.5,0.6]')
                       ~[[%name 'encoded streamtube']]
  ==
::
++  u228-volume-encoded-constructor
  ^-  chart:plot
  %:  volume:lib  (nums:tc '[1.0,2.0,3.0]')
                  (nums:tc '[4.0,5.0,6.0]')
                  (nums:tc '[7.0,8.0,9.0]')
                  (nums:tc '[0.1,0.2,0.3]')
                  :~  [%name 'encoded volume']
                      :+  %raw  'opacityscale'
                      %-  raw:tc
                      %+  rap  3
                      :~  '{"bdata":"AAAAAAAAAAAAAAAAAADwPw'
                          'AAAAAAAPA/mpmZmZmZyT8=","dtype":"f8","shape":"2,2"}'
                      ==
                  ==
  ==
::
++  u228-isosurface-encoded-constructor
  ^-  chart:plot
  %:  iso-surface:lib  (nums:tc '[1.0,2.0,3.0]')
                       (nums:tc '[4.0,5.0,6.0]')
                       (nums:tc '[7.0,8.0,9.0]')
                       (nums:tc '[0.1,0.2,0.3]')
                       ~[[%name 'encoded isosurface']]
  ==
::
++  u228-barpolar-encoded-constructor
  ^-  chart:plot
  %^  bar-polar:lib  (nums:tc '[1.0,2.0,3.0]')
                     (nums:tc '[0.0,90.0,180.0]')
                     :~  [%name 'encoded barpolar']
                         :+  %raw
                             'width'
                             %-  raw:tc
                                 '''
                                 {"bdata":"mpmZmZmZyT8zMzMzMzPTP5qZmZmZmdk/",
                                 "dtype":"f8"}
                                 '''
                     ==
::
++  u228-choroplethmap-encoded-constructor
  ^-  chart:plot
  %^  choropleth:lib  (texts:tc ~['DEU' 'FRA' 'ITA'])
                      (nums:tc '[1.0,2.0,3.0]')
                      ~[[%name 'encoded choropleth']]
::
++  u228-scatterpolar-encoded-constructor
  ^-  chart:plot
  %:  scatter-polar:lib  (nums:tc '[1.0,2.0,3.0]')
                         (nums:tc '[0.0,90.0,180.0]')
                         ~[%markers]
                         ~[[%name 'encoded scatterpolar']]
  ==
::
++  u228-scattergeo-encoded-constructor
  ^-  chart:plot
  %:  scatter-geo:lib  (nums:tc '[8.0,13.0]')
                       (nums:tc '[50.0,52.0]')
                       ~[%markers]
                       ~[[%name 'encoded scattergeo']]
  ==
::
++  u228-scattermapbox-encoded-constructor
  ^-  chart:plot
  %:  scatter-map:lib  (nums:tc '[8.0,13.0]')
                       (nums:tc '[50.0,52.0]')
                       ~[%markers]
                       ~[[%name 'encoded scattermapbox']]
  ==
::
++  u228-choroplethmapbox-encoded-constructor
  ^-  chart:plot
  %:  choropleth-map:lib
    (texts:tc ~['A' 'B' 'C'])
    (nums:tc '[10.0,20.0,30.0]')
    (raw:tc geojson-abc)
    ~[[%name 'encoded choroplethmapbox']]
  ==
::
++  u228-densitymapbox-encoded-constructor
  ^-  chart:plot
  %^  density-map:lib  (nums:tc '[8.0,8.5,9.0]')
                       (nums:tc '[50.0,50.5,51.0]')
                       :~  [%name 'encoded densitymapbox']
                           [%z (nums:tc '[1.0,2.0,1.5]')]
                       ==
::
++  u228-scatterternary-encoded-constructor
  ^-  chart:plot
  %:  scatter-ternary:lib  (nums:tc '[0.2,0.4]')
                           (nums:tc '[0.3,0.4]')
                           (nums:tc '[0.5,0.2]')
                           ~[%markers]
                           ~[[%name 'encoded scatterternary']]
  ==
::
++  u228-scattersmith-encoded-constructor
  ^-  chart:plot
  %:  scatter-smith:lib  (nums:tc '[1.0,2.0]')
                         (nums:tc '[-0.5,0.5]')
                         ~[%markers]
                         ~[[%name 'encoded scattersmith']]
  ==
::
++  u228-carpet-encoded-constructor
  ^-  chart:plot
  %+  carpet:lib  'a'
                  :~  [%name 'encoded carpet']
                      [%a (nums:tc '[1.0,2.0,3.0]')]
                      [%b (nums:tc '[10.0,20.0,30.0]')]
                      [%x (nums:tc '[0.0,1.0,2.0]')]
                      [%y (nums:tc '[0.0,0.5,1.0]')]
                  ==
::
++  u228-scattercarpet-encoded-constructor
  ^-  chart:plot
  %:  scatter-carpet:lib  (nums:tc '[1.0,2.0,3.0]')
                          (nums:tc '[10.0,20.0,30.0]')
                          ~[%markers]
                          'a'
                          ~[[%name 'encoded scattercarpet']]
  ==
::
++  u228-contourcarpet-encoded-constructor
  ^-  chart:plot
  %^  contour-carpet:lib  (nums:tc '[1.0,2.0,3.0]')
                          'a'
                          :~  [%name 'encoded contourcarpet']
                              [%a (nums:tc '[1.0,2.0,3.0]')]
                              [%b (nums:tc '[10.0,20.0,30.0]')]
                          ==
::
++  u228-pie-encoded-constructor
  ^-  chart:plot
  %+  pie:lib  (nums:tc '[10.0,20.0,30.0]')
               ~[[%name 'encoded pie'] [%labels [%sd ~[--1 --2 --3]]]]
::
++  u228-funnelarea-encoded-constructor
  ^-  chart:plot
  %+  funnel-area:lib  (nums:tc '[30.0,20.0,10.0]')
                       :~  [%name 'encoded funnelarea']
                           [%labels [%sd ~[--1 --2 --3]]]
                       ==
::
++  u228-sunburst-encoded-constructor
  ^-  chart:plot
  %^  sunburst:lib  [%sd ~[--0 --1 --2]]
                    [%sd ~[-1 --0 --0]]
                    :~  [%name 'encoded sunburst']
                        [%values (nums:tc '[0.0,10.0,20.0]')]
                    ==
::
++  u228-treemap-encoded-constructor
  ^-  chart:plot
  %^  treemap:lib  [%sd ~[--0 --1 --2]]
                   [%sd ~[-1 --0 --0]]
                   :~  [%name 'encoded treemap']
                       [%values (nums:tc '[0.0,10.0,20.0]')]
                   ==
::
++  u228-icicle-encoded-constructor
  ^-  chart:plot
  %^  icicle:lib  [%sd ~[--0 --1 --2]]
                  [%sd ~[-1 --0 --0]]
                  :~  [%name 'encoded icicle']
                      [%values (nums:tc '[0.0,10.0,20.0]')]
                  ==
::
++  u228-stackedbar-encoded-helper
  ^-  chart:plot
  %+  stacked-bar:lib  (nums:tc '[1.0,2.0,3.0]')
                       :~  [%name 'encoded stackedbar']
                           [%y [%sd ~[--10 --20 --30]]]
                       ==
::
++  u228-pointdensity-encoded-helper
  ^-  chart:plot
  (point-density:lib (nums:tc '[0.0,1.0,2.0]') (nums:tc '[2.0,1.0,0.0]') ~)
::
++  u228-pointpolar-encoded-helper
  ^-  chart:plot
  %^  point-polar:lib  (nums:tc '[1.0,2.0]')
                       (nums:tc '[30.0,60.0]')
                       ~[[%name 'encoded pointpolar']]
::
++  u228-pointgeo-encoded-helper
  ^-  chart:plot
  %^  point-geo:lib  (nums:tc '[8.0,13.0]')
                     (nums:tc '[50.0,52.0]')
                     ~[[%name 'encoded pointgeo']]
::
++  u228-pointmapbox-encoded-helper
  ^-  chart:plot
  %^  point-map:lib  (nums:tc '[8.0,13.0]')
                     (nums:tc '[50.0,52.0]')
                     ~[[%name 'encoded pointmapbox']]
::
++  u228-pointternary-encoded-helper
  ^-  chart:plot
  %:  point-ternary:lib  (nums:tc '[0.2,0.4]')
                         (nums:tc '[0.3,0.4]')
                         (nums:tc '[0.5,0.2]')
                         ~[[%name 'encoded pointternary']]
  ==
::
++  u228-pointsmith-encoded-helper
  ^-  chart:plot
  %^  point-smith:lib  (nums:tc '[1.0,2.0]')
                       (nums:tc '[-0.5,0.5]')
                       ~[[%name 'encoded pointsmith']]
::
++  u228-pointcarpet-encoded-helper
  ^-  chart:plot
  %:  point-carpet:lib  (nums:tc '[1.0,2.0]')
                        (nums:tc '[3.0,4.0]')
                        'a'
                        ~[[%name 'encoded pointcarpet']]
  ==
::
++  u228-doughnut-encoded-helper
  ^-  chart:plot
  %+  doughnut:lib  (nums:tc '[10.0,20.0,30.0]')
                    ~[[%name 'encoded doughnut'] [%labels [%sd ~[--1 --2 --3]]]]
::
++  u228-bar-with-encoded-arrays
  ^-  chart:plot
  %-  one-trace:tc
  :-  %bar
  :~
      [%name 'encoded bar']
      [%x (nums:tc '[1.0,2.0,3.0]')]
      [%y (nums:tc '[4.0,5.0,6.0]')]
      [%ids [%sd ~[--101 --102 --103]]]
      [%custom-data (nums:tc '[10.0,20.0,30.0]')]
      [%raw 'selectedpoints' (raw:tc '{"bdata":"AAAAAAIAAAA=","dtype":"i4"}')]
      :+  %raw
          'text'
          (raw:tc '{"bdata":"AAAAAAAAHEAAAAAAAAAgQAAAAAAAACJA","dtype":"f8"}')
      :+  %raw
          'width'
          (raw:tc '{"bdata":"MzMzMzMz0z+amZmZmZnZPwAAAAAAAOA/","dtype":"f8"}')
      :+  %raw
          'offset'
          (raw:tc '{"bdata":"mpmZmZmZub8AAAAAAAAAAJqZmZmZmbk/","dtype":"f8"}')
  ==
::
++  u228-funnel-with-encoded-arrays
  ^-  chart:plot
  %-  one-trace:tc
  :-  %funnel
  :~
      [%name 'encoded funnel']
      [%x (nums:tc '[5.0,4.0,3.0]')]
      [%y (nums:tc '[1.0,2.0,3.0]')]
      [%ids [%sd ~[--11 --12 --13]]]
      [%custom-data (nums:tc '[21.0,22.0,23.0]')]
      [%raw 'selectedpoints' (raw:tc '{"bdata":"AAAAAAIAAAA=","dtype":"i4"}')]
      :+  %raw
          'text'
          (raw:tc '{"bdata":"AAAAAAAAP0AAAAAAAABAQAAAAAAAgEBA","dtype":"f8"}')
  ==
::
++  u228-waterfall-with-encoded-arrays
  ^-  chart:plot
  %-  one-trace:tc
  :-  %waterfall
  :~
      [%name 'encoded waterfall']
      [%x (nums:tc '[1.0,2.0,3.0]')]
      [%y (nums:tc '[4.0,5.0,6.0]')]
      [%ids [%sd ~[--101 --102 --103]]]
      [%custom-data (nums:tc '[10.0,20.0,30.0]')]
      [%raw 'selectedpoints' (raw:tc '{"bdata":"AAAAAAIAAAA=","dtype":"i4"}')]
      :+  %raw
          'text'
          (raw:tc '{"bdata":"AAAAAAAAHEAAAAAAAAAgQAAAAAAAACJA","dtype":"f8"}')
      :+  %raw
          'width'
          (raw:tc '{"bdata":"MzMzMzMz0z+amZmZmZnZPwAAAAAAAOA/","dtype":"f8"}')
      :+  %raw
          'offset'
          (raw:tc '{"bdata":"mpmZmZmZub8AAAAAAAAAAJqZmZmZmbk/","dtype":"f8"}')
  ==
::
++  u228-histogram-with-encoded-arrays
  ^-  chart:plot
  %-  one-trace:tc
  :-  %histogram
  :~
      [%name 'encoded histogram']
      [%x (nums:tc '[1.0,2.0,2.0,3.0]')]
      [%y (nums:tc '[5.0,6.0,7.0,8.0]')]
      [%ids [%sd ~[--1 --2 --3 --4]]]
      [%custom-data (nums:tc '[10.0,20.0,30.0,40.0]')]
      [%raw 'selectedpoints' (raw:tc '{"bdata":"AAAAAAMAAAA=","dtype":"i4"}')]
      :+  %raw
          'text'
          %-  raw:tc
              '''
              {"bdata":"AAAAAAAAIkAAAAAAAAAgQAAAAAAAABxAAAAAAAAAGEA=",
              "dtype":"f8"}
              '''
  ==
::
++  u228-boxplot-with-encoded-arrays
  ^-  chart:plot
  %-  one-trace:tc
  :-  %box-plot
  :~
      [%name 'encoded boxplot']
      [%x (nums:tc '[1.0,2.0]')]
      [%ids [%sd ~[--21 --22]]]
      [%custom-data (nums:tc '[31.0,32.0]')]
      [%raw 'selectedpoints' (raw:tc '{"bdata":"AQAAAA==","dtype":"i4"}')]
      [%raw 'text' (raw:tc '{"bdata":"AAAAAACAREAAAAAAAABFQA==","dtype":"f8"}')]
      [%q1 (nums:tc '[1.0,2.0]')]
      [%median (nums:tc '[1.5,2.5]')]
      [%q3 (nums:tc '[2.0,3.0]')]
      [%lower-fence (nums:tc '[0.5,1.5]')]
      [%upper-fence (nums:tc '[2.5,3.5]')]
      [%notch-span (nums:tc '[0.2,0.3]')]
      [%mean (nums:tc '[1.6,2.6]')]
      [%sd (nums:tc '[0.4,0.5]')]
  ==
::
++  u228-violin-with-encoded-arrays
  ^-  chart:plot
  %-  one-trace:tc
  :-  %violin
  :~
      [%name 'encoded violin']
      [%x (nums:tc '[1.0,1.0,2.0,2.0]')]
      [%y (nums:tc '[3.0,4.0,5.0,6.0]')]
      [%ids [%sd ~[--51 --52 --53 --54]]]
      [%custom-data (nums:tc '[61.0,62.0,63.0,64.0]')]
      [%raw 'selectedpoints' (raw:tc '{"bdata":"AAAAAAIAAAA=","dtype":"i4"}')]
      :+  %raw
          'text'
          %-  raw:tc
              '''
              {"bdata":"AAAAAADAUUAAAAAAAABSQAAAAAAAQFJAAAAAAACAUkA=",
              "dtype":"f8"}
              '''
  ==
::
++  u228-ohlc-with-encoded-arrays
  ^-  chart:plot
  %-  one-trace:tc
  :-  %ohlc
  :~
      [%name 'encoded ohlc']
      [%x (nums:tc '[1.0,2.0,3.0]')]
      [%ids [%sd ~[--81 --82 --83]]]
      [%custom-data (nums:tc '[91.0,92.0,93.0]')]
      [%raw 'selectedpoints' (raw:tc '{"bdata":"AQAAAA==","dtype":"i4"}')]
      :+  %raw
          'text'
          (raw:tc '{"bdata":"AAAAAABAWUAAAAAAAIBZQAAAAAAAwFlA","dtype":"f8"}')
      [%open (nums:tc '[10.0,11.0,12.0]')]
      [%high (nums:tc '[15.0,16.0,17.0]')]
      [%low (nums:tc '[8.0,9.0,10.0]')]
      [%close (nums:tc '[12.0,13.0,14.0]')]
  ==
::
++  u228-candlestick-with-encoded-arrays
  ^-  chart:plot
  %-  one-trace:tc
  :-  %candlestick
  :~
      [%name 'encoded candlestick']
      [%x (nums:tc '[1.0,2.0,3.0]')]
      [%ids [%sd ~[--111 --112 --113]]]
      [%custom-data (nums:tc '[121.0,122.0,123.0]')]
      [%raw 'selectedpoints' (raw:tc '{"bdata":"AAAAAAIAAAA=","dtype":"i4"}')]
      :+  %raw
          'text'
          (raw:tc '{"bdata":"AAAAAABgYEAAAAAAAIBgQAAAAAAAoGBA","dtype":"f8"}')
      [%open (nums:tc '[20.0,21.0,22.0]')]
      [%high (nums:tc '[25.0,26.0,27.0]')]
      [%low (nums:tc '[18.0,19.0,20.0]')]
      [%close (nums:tc '[22.0,23.0,24.0]')]
  ==
::
++  u228-splom-with-encoded-arrays
  ^-  chart:plot
  %-  one-trace:tc
  :-  %splom
  :~
      [%name 'encoded splom']
      :-  %dimensions
          :~  ~[[%label 'A'] [%values (nums:tc '[1.0,2.0,3.0]')]]
              ~[[%label 'B'] [%values (nums:tc '[4.0,5.0,6.0]')]]
          ==
      [%ids [%sd ~[--141 --142 --143]]]
      [%custom-data (nums:tc '[151.0,152.0,153.0]')]
      [%raw 'selectedpoints' (raw:tc '{"bdata":"AgAAAA==","dtype":"i4"}')]
      :+  %raw
          'text'
          (raw:tc '{"bdata":"AAAAAAAgZEAAAAAAAEBkQAAAAAAAYGRA","dtype":"f8"}')
  ==
::
++  u228-histogram2d-with-encoded-arrays
  ^-  chart:plot
  %-  one-trace:tc
  :-  %histogram-2d
  :~
      [%name 'encoded histogram2d']
      [%x (nums:tc '[1.0,2.0,3.0]')]
      [%y (nums:tc '[4.0,5.0,6.0]')]
      [%z (rows:tc '[[1.0,2.0,3.0],[4.0,5.0,6.0]]')]
      [%ids [%sd ~[--11 --12 --13]]]
      [%custom-data (nums:tc '[21.0,22.0,23.0]')]
  ==
::
++  u228-histogram2dcontour-with-encoded-arrays
  ^-  chart:plot
  %-  one-trace:tc
  :-  %histogram-2d-contour
  :~
      [%name 'encoded histogram2dcontour']
      [%x (nums:tc '[1.0,2.0,3.0]')]
      [%y (nums:tc '[4.0,5.0,6.0]')]
      [%z (rows:tc '[[1.0,2.0],[3.0,4.0]]')]
      [%ids [%sd ~[--31 --32 --33]]]
      [%custom-data (nums:tc '[41.0,42.0,43.0]')]
  ==
::
++  u228-heatmap-with-encoded-arrays
  ^-  chart:plot
  %-  one-trace:tc
  :-  %heatmap
  :~
      [%name 'encoded heatmap']
      [%x (nums:tc '[1.0,2.0,3.0]')]
      [%y (nums:tc '[10.0,20.0]')]
      [%z (rows:tc '[[1.0,2.0,3.0],[4.0,5.0,6.0]]')]
      [%ids [%sd ~[--51 --52]]]
      [%text (nums:tc '[61.0,62.0,63.0,64.0,65.0,66.0]')]
      [%custom-data (nums:tc '[71.0,72.0]')]
  ==
::
++  u228-contour-with-encoded-arrays
  ^-  chart:plot
  %-  one-trace:tc
  :-  %contour
  :~
      [%name 'encoded contour']
      [%x (nums:tc '[1.0,2.0,3.0]')]
      [%y (nums:tc '[10.0,20.0]')]
      [%z (rows:tc '[[1.0,2.0,3.0],[4.0,5.0,6.0]]')]
      [%ids [%sd ~[--81 --82]]]
      [%text (nums:tc '[91.0,92.0,93.0,94.0,95.0,96.0]')]
      [%custom-data (nums:tc '[101.0,102.0]')]
  ==
::
++  u228-image-with-encoded-metadata-arrays
  ^-  chart:plot
  %-  one-trace:tc
  :-  %image
  :~
      [%name 'encoded image metadata']
      [%z %json (raw:tc '[[[255,0,0],[0,255,0]],[[0,0,255],[255,255,0]]]')]
      [%ids [%sd ~[--111 --112]]]
      [%text (nums:tc '[121.0,122.0]')]
      [%custom-data (nums:tc '[131.0,132.0]')]
  ==
::
++  u228-scatter3d-with-encoded-arrays
  ^-  chart:plot
  %-  one-trace:tc
  :-  %scatter-3d
  :~
      [%name 'encoded scatter3d']
      [%ids [%sd ~[--1 --2 --3]]]
      [%x (nums:tc '[1.0,2.0,3.0]')]
      [%y (nums:tc '[4.0,5.0,6.0]')]
      [%z (nums:tc '[7.0,8.0,9.0]')]
      :+  %raw
          'text'
          (raw:tc '{"bdata":"AAAAAAAAJEAAAAAAAAAmQAAAAAAAAChA","dtype":"f8"}')
      [%custom-data (nums:tc '[13.0,14.0,15.0]')]
  ==
::
++  u228-surface-with-encoded-arrays
  ^-  chart:plot
  %-  one-trace:tc
  :-  %surface
  :~
      [%name 'encoded surface']
      [%ids [%sd ~[--21 --22]]]
      [%x (nums:tc '[1.0,2.0]')]
      [%y (nums:tc '[10.0,20.0]')]
      [%z (rows:tc '[[1.0,2.0],[3.0,4.0]]')]
      :+  %raw
          'text'
          %-  raw:tc
              '''
              {"bdata":"AAAAAAAAP0AAAAAAAABAQAAAAAAAgEBAAAAAAAAAQUA=",
              "dtype":"f8"}
              '''
      [%custom-data (nums:tc '[41.0,42.0]')]
      :+  %raw  'opacityscale'
      %-  raw:tc
      %+  rap  3
      :~  '{"bdata":"AAAAAAAAAAAAAAAAAADwPw'
          'AAAAAAAPA/mpmZmZmZyT8=","dtype":"f8","shape":"2,2"}'
      ==
  ==
::
++  u228-mesh3d-with-encoded-arrays
  ^-  chart:plot
  %-  one-trace:tc
  :-  %mesh-3d
  :~
      [%name 'encoded mesh3d']
      [%ids [%sd ~[--51 --52 --53]]]
      [%x (nums:tc '[0.0,1.0,0.0]')]
      [%y (nums:tc '[0.0,0.0,1.0]')]
      [%z (nums:tc '[0.0,0.0,0.0]')]
      [%i [%sd ~[--0]]]
      [%j [%sd ~[--1]]]
      [%k [%sd ~[--2]]]
      [%intensity (nums:tc '[0.1,0.2,0.3]')]
      :+  %raw
          'text'
          (raw:tc '{"bdata":"AAAAAACATkAAAAAAAABPQAAAAAAAgE9A","dtype":"f8"}')
      [%custom-data (nums:tc '[71.0,72.0,73.0]')]
  ==
::
++  u228-cone-with-encoded-arrays
  ^-  chart:plot
  %-  one-trace:tc
  :-  %cone
  :~
      [%name 'encoded cone']
      [%ids [%sd ~[--81 --82]]]
      [%x (nums:tc '[1.0,2.0]')]
      [%y (nums:tc '[3.0,4.0]')]
      [%z (nums:tc '[5.0,6.0]')]
      [%u (nums:tc '[0.1,0.2]')]
      [%v (nums:tc '[0.3,0.4]')]
      [%w (nums:tc '[0.5,0.6]')]
      [%raw 'text' (raw:tc '{"bdata":"AAAAAADAVkAAAAAAAABXQA==","dtype":"f8"}')]
      [%custom-data (nums:tc '[93.0,94.0]')]
  ==
::
++  u228-streamtube-with-encoded-arrays
  ^-  chart:plot
  %-  one-trace:tc
  :-  %stream-tube
  :~
      [%name 'encoded streamtube']
      [%ids [%sd ~[--101 --102]]]
      [%x (nums:tc '[1.0,2.0]')]
      [%y (nums:tc '[3.0,4.0]')]
      [%z (nums:tc '[5.0,6.0]')]
      [%u (nums:tc '[0.1,0.2]')]
      [%v (nums:tc '[0.3,0.4]')]
      [%w (nums:tc '[0.5,0.6]')]
      [%raw 'text' (raw:tc '{"bdata":"AAAAAADAW0AAAAAAAABcQA==","dtype":"f8"}')]
      [%custom-data (nums:tc '[113.0,114.0]')]
  ==
::
++  u228-volume-with-encoded-arrays
  ^-  chart:plot
  %-  one-trace:tc
  :-  %volume
  :~
      [%name 'encoded volume']
      [%ids [%sd ~[--121 --122 --123]]]
      [%x (nums:tc '[1.0,2.0,3.0]')]
      [%y (nums:tc '[4.0,5.0,6.0]')]
      [%z (nums:tc '[7.0,8.0,9.0]')]
      [%value (nums:tc '[0.1,0.2,0.3]')]
      :+  %raw
          'text'
          (raw:tc '{"bdata":"AAAAAABgYEAAAAAAAIBgQAAAAAAAoGBA","dtype":"f8"}')
      [%custom-data (nums:tc '[141.0,142.0,143.0]')]
      :+  %raw  'opacityscale'
      %-  raw:tc
      %+  rap  3
      :~  '{"bdata":"AAAAAAAAAAAAAAAAAADwPwAAAAAAAOA/'
          'mpmZmZmZyT8AAAAAAADwPwAAAAAAAPA/","dtype":"f8","shape":"3,2"}'
      ==
  ==
::
++  u228-isosurface-with-encoded-arrays
  ^-  chart:plot
  %-  one-trace:tc
  :-  %iso-surface
  :~
      [%name 'encoded isosurface']
      [%ids [%sd ~[--151 --152 --153]]]
      [%x (nums:tc '[1.0,2.0,3.0]')]
      [%y (nums:tc '[4.0,5.0,6.0]')]
      [%z (nums:tc '[7.0,8.0,9.0]')]
      [%value (nums:tc '[0.1,0.2,0.3]')]
      :+  %raw
          'text'
          (raw:tc '{"bdata":"AAAAAAAgZEAAAAAAAEBkQAAAAAAAYGRA","dtype":"f8"}')
      [%custom-data (nums:tc '[171.0,172.0,173.0]')]
      :+  %raw  'opacityscale'
      %-  raw:tc
      %+  rap  3
      :~  '{"bdata":"AAAAAAAAAAAAAAAAAADwPwAAAAAAAOA/'
          'mpmZmZmZyT8AAAAAAADwPwAAAAAAAPA/","dtype":"f8","shape":"3,2"}'
      ==
  ==
::
++  u228-scatterpolar-with-encoded-arrays
  ^-  chart:plot
  %-  one-trace:tc
  :-  %scatter-polar
  :~
      [%name 'encoded scatterpolar']
      [%mode ~[%lines %markers]]
      [%ids [%sd ~[--401 --402 --403]]]
      [%r (nums:tc '[1.0,2.0,1.5]')]
      [%theta (nums:tc '[0.0,120.0,240.0]')]
      :+  %raw
          'text'
          (raw:tc '{"bdata":"AAAAAAAAJkAAAAAAAAAoQAAAAAAAACpA","dtype":"f8"}')
      [%custom-data (nums:tc '[21.0,22.0,23.0]')]
      [%raw 'selectedpoints' (raw:tc '{"bdata":"AQAAAA==","dtype":"i4"}')]
  ==
::
++  u228-scattergeo-with-encoded-arrays
  ^-  chart:plot
  %-  one-trace:tc
  :-  %scatter-geo
  :~
      [%name 'encoded scattergeo']
      [%mode ~[%markers %text]]
      [%ids [%sd ~[--501 --502 --503]]]
      [%lat (nums:tc '[52.52,48.85,41.90]')]
      [%lon (nums:tc '[13.40,2.35,12.49]')]
      :+  %raw
          'text'
          (raw:tc '{"bdata":"AAAAAAAAP0AAAAAAAABAQAAAAAAAgEBA","dtype":"f8"}')
      [%custom-data (nums:tc '[41.0,42.0,43.0]')]
      [%raw 'selectedpoints' (raw:tc '{"bdata":"AAAAAAIAAAA=","dtype":"i4"}')]
  ==
::
++  u228-carpet-with-encoded-arrays
  ^-  chart:plot
  %-  one-trace:tc
  :-  %carpet
  :~
      [%name 'encoded carpet']
      [%ids [%sd ~[--1 --2 --3]]]
      [%x (nums:tc '[10.0,20.0,30.0]')]
      [%y (nums:tc '[40.0,50.0,60.0]')]
      [%a (nums:tc '[0.0,1.0,2.0]')]
      [%b (nums:tc '[0.0,1.0,2.0]')]
      [%custom-data (nums:tc '[7.0,8.0,9.0]')]
  ==
::
++  u228-pie-with-encoded-arrays
  ^-  chart:plot
  %-  one-trace:tc
  :-  %pie
  :~
      [%name 'encoded pie']
      [%ids [%sd ~[--31 --32 --33]]]
      [%values (nums:tc '[10.0,20.0,30.0]')]
      [%labels [%sd ~[--1 --2 --3]]]
      [%text (nums:tc '[61.0,62.0,63.0]')]
      :+  %raw
          'meta'
          (raw:tc '{"bdata":"AAAAAADAUUAAAAAAAABSQAAAAAAAQFJA","dtype":"f8"}')
      [%custom-data (nums:tc '[81.0,82.0,83.0]')]
  ==
::
++  u228-sunburst-with-encoded-arrays
  ^-  chart:plot
  %-  one-trace:tc
  :-  %sunburst
  :~
      [%name 'encoded sunburst']
      [%ids [%sd ~[--41 --42 --43]]]
      [%parents [%sd ~[--0 --41 --41]]]
      [%values (nums:tc '[10.0,6.0,4.0]')]
      [%labels [%sd ~[--1 --2 --3]]]
      [%text (nums:tc '[91.0,92.0,93.0]')]
      :+  %raw
          'meta'
          (raw:tc '{"bdata":"AAAAAABAWUAAAAAAAIBZQAAAAAAAwFlA","dtype":"f8"}')
      [%custom-data (nums:tc '[111.0,112.0,113.0]')]
  ==
::
++  u228-parallelcoord-with-encoded-arrays
  ^-  chart:plot
  %-  one-trace:tc
  :-  %parallel-coord
  :~
      [%name 'encoded parallelcoord']
      :-  %dimensions
          :~  ~[[%label 'A'] [%values (nums:tc '[1.0,2.0,3.0]')]]
              ~[[%label 'B'] [%values (nums:tc '[4.0,5.0,6.0]')]]
          ==
      [%ids [%sd ~[--51 --52 --53]]]
      :+  %raw
          'meta'
          (raw:tc '{"bdata":"AAAAAABAXkAAAAAAAIBeQAAAAAAAwF5A","dtype":"f8"}')
      [%custom-data (nums:tc '[131.0,132.0,133.0]')]
  ==
::
++  u228-sankey-with-encoded-arrays
  ^-  chart:plot
  %-  one-trace:tc
  :-  %sankey
  :~
      [%name 'encoded sankey']
      [%ids [%sd ~[--61 --62]]]
      [%raw 'meta' (raw:tc '{"bdata":"AAAAAACgYUAAAAAAAMBhQA==","dtype":"f8"}')]
      [%custom-data (nums:tc '[151.0,152.0]')]
      [%raw 'selectedpoints' (raw:tc '{"bdata":"AQAAAA==","dtype":"i4"}')]
  ==
::
++  u228-sankey-with-node-align-right
  ^-  chart:plot
  %^  sankey:lib
    ~[[%label (texts:tc ~['A' 'B' 'C'])] [%align %right]]
    :~  [%source (nums:tc '[0,1]')]
        [%target (nums:tc '[2,2]')]
        [%value (nums:tc '[8,4]')]
    ==
  ~
::
++  u228-sankey-with-node-align-via-chart-overload
  ^-  chart:plot
  %^  sankey:lib
    ~[[%label (texts:tc ~['A' 'B' 'C'])] [%align %left]]
    :~  [%source (nums:tc '[0,1]')]
        [%target (nums:tc '[2,2]')]
        [%value (nums:tc '[8,4]')]
    ==
  ~
::
++  u228-sankey-with-encoded-node-arrays
  ^-  chart:plot
  %^  sankey:lib
    :~  [%label (texts:tc ~['A' 'B' 'C'])]
        :+  %raw
            'color'
            (raw:tc '{"bdata":"AAAAAAAA8D8AAAAAAAAAQAAAAAAAAAhA","dtype":"f8"}')
        [%custom-data (nums:tc '[10.0,20.0,30.0]')]
        [%x (nums:tc '[0.1,0.5,0.9]')]
        [%y (nums:tc '[0.1,0.5,0.9]')]
    ==
    :~  [%source (nums:tc '[0,1]')]
        [%target (nums:tc '[2,2]')]
        [%value (nums:tc '[8,4]')]
    ==
  ~
::
++  u228-sankey-with-encoded-link-arrays
  ^-  chart:plot
  %^  sankey:lib
    ~[[%label (texts:tc ~['A' 'B' 'C'])]]
    :~  [%source [%sd ~[--0 --1]]]
        [%target [%sd ~[--2 --2]]]
        [%value (nums:tc '[8.0,4.0]')]
        :+  %raw
            'color'
            (raw:tc '{"bdata":"AAAAAAAA8D8AAAAAAAAAQA==","dtype":"f8"}')
        [%custom-data (nums:tc '[10.0,20.0]')]
    ==
  ~
::
++  u228-parallelcoord-with-encoded-dimensions
  ^-  chart:plot
  %+  parallel-coord:lib
    :~  ~[[%label 'A'] [%values (nums:tc '[1.0,2.0,3.0]')]]
        ~[[%label 'B'] [%values (nums:tc '[4.0,5.0,6.0]')]]
    ==
  ~
::
++  u228-parallelcategories-with-encoded-dimensions
  ^-  chart:plot
  %+  parallel-categories:lib
    :~  ~[[%label 'X'] [%values [%sd ~[--0 --1 --0]]]]
        ~[[%label 'Y'] [%values [%sd ~[--1 --0 --1]]]]
    ==
  ~
::
++  geojson-abc
  '''
  {"type":"FeatureCollection","features":[{"type":"Feature","id":"A",
  "properties":{
  "name":"A"},"geometry":{"type":"Polygon","coordinates":[[[0.0,0.0],[
  1.0,0.0],[1.0,1.0],[0.0,1.0],[0.0,0.0]]]}},{"type":"Feature","id":"B",
  "properties":{"name":"B"},"geometry":{"type":"Polygon","coordinates":[
  [[1.0,0.0],[2.0,0.0],[2.0,1.0],[1.0,1.0],[1.0,0.0]]]}},{"type":"Feature",
  "id":"C","properties":{"name":"C"},"geometry":{"type":"Polygon",
  "coordinates":[
  [[2.0,0.0],[3.0,0.0],[3.0,1.0],[2.0,1.0],[2.0,0.0]]]}}]}
  '''
::
--
