::  feature-additions: Plotly.NET tests/CoreTests/FeatureAdditions, ported
::  to %plot
::
::    Accessible contours (#426), 3D grid positions (#413), hover info
::    (#446), grid subplot titles (#388) and update menu button args
::    (#414). Plotly.NET's PointMapbox is %plot's point-map (plotly.js
::    4.3.1 has no mapbox; the grid's map subplot is styled
::    open-street-map), and scatter traces carry no coloraxis of their
::    own in plotly.js, so %plot does not write one there.
::
/-  plot
/+  test, lib=plot
/=  tc  /tests/lib/plot-test-charts
|%
++  test-accessible-contours-more-contours-settings-on-contour-data
  %+  data-is:tc
    '''
    [{"type":"contour","z":[[5,2,3],[10,2,1],[0,5,1]],"line":{"width":0.0},
    "contours":{"end":15.0,"showlabels":true,"start":0.0},
    "coloraxis":"coloraxis"}]
    '''
  contour-more:tc
::
++  test-accessible-contours-more-contours-settings-on-contour-layout
  (empty-layout:tc contour-more:tc)
::
++  test-accessible-contours-grid-shared-color-axis-data
  %+  data-is:tc
    '''
    [{"type":"contour","z":[[5,2,3],[10,2,1],[0,5,1]],"line":{"width":0.0},
    "contours":{"end":15.0,"showlabels":true,"start":0.0},
    "coloraxis":"coloraxis",
    "xaxis":"x","yaxis":"y"},{"type":"histogram2dcontour","x":[1,1,2,2,2,
    2,2,3,4,5],"y":[1,1,2,2,2,2,2,3,4,5],"line":{"width":0.0},"contours":{
    "end":15.0,"showlabels":true,"start":0.0},"coloraxis":"coloraxis",
    "xaxis":"x2",
    "yaxis":"y2"},{"type":"histogram2dcontour","x":[1,1,2,2,2,2,2,2,2,2,
    2,2,2,2,2,2,2,3,4,5],"y":[1,1,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,3,4,5],"line":{
    "width":0.0},"contours":{"coloring":"fill","end":15.0,"showlabels":true,
    "start":0.0},"coloraxis":"coloraxis","xaxis":"x3","yaxis":"y3"},
    {"type":"scatter",
    "opacity":0.3,"mode":"markers","x":[1,1,2,2,2,2,2,2,2,2,2,2,2,2,2,2,
    2,3,4,5],"y":[1,1,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,3,4,5],"marker":{},
    "xaxis":"x3",
    "yaxis":"y3"}]
    '''
  contours-grid:tc
::
++  test-accessible-contours-grid-shared-color-axis-layout
  %+  layout-is:tc
    '''
    {"xaxis":{},"yaxis":{},"xaxis2":{},"yaxis2":{},"xaxis3":{},"yaxis3":{
    },"annotations":[],"grid":{"rows":2,"columns":2,"roworder":"top to bottom",
    "pattern":"independent"}}
    '''
  contours-grid:tc
::
++  test-fix-3d-gridposition-2x2-3d-charts-data
  %+  data-is:tc
    '''
    [{"type":"scatter3d","mode":"markers","x":[1],"y":[3],"z":[2],"marker":{
    },"line":{},"scene":"scene"},{"type":"scatter3d","mode":"markers","x":[
    1],"y":[3],"z":[2],"marker":{},"line":{},"scene":"scene2"},
    {"type":"scatter3d",
    "mode":"markers","x":[1],"y":[3],"z":[2],"marker":{},"line":{},
    "scene":"scene3"},
    {"type":"scatter3d","mode":"markers","x":[1],"y":[3],"z":[2],"marker":{
    },"line":{},"scene":"scene4"}]
    '''
  scenes-grid:tc
::
++  test-fix-3d-gridposition-2x2-3d-charts-layout
  %+  layout-is:tc
    '''
    {"scene":{"camera":{"projection":{"type":"perspective"}},"domain":{"row":0,
    "column":0}},"scene2":{"camera":{"projection":{"type":"perspective"}},
    "domain":{"row":0,"column":1}},
    "scene3":{"camera":{"projection":{"type":"perspective"}},
    "domain":{"row":1,"column":0}},
    "scene4":{"camera":{"projection":{"type":"perspective"}},
    "domain":{"row":1,"column":1}},"annotations":[{"x":0.22222222222222224,
    "y":1.0,"showarrow":false,"text":"1","xanchor":"center","xref":"paper",
    "yanchor":"bottom","yref":"paper"},{"x":0.7777777777777778,"y":1.0,
    "showarrow":false,
    "text":"2","xanchor":"center","xref":"paper","yanchor":"bottom",
    "yref":"paper"},
    {"x":0.22222222222222224,"y":0.4117647058823529,"showarrow":false,
    "text":"3",
    "xanchor":"center","xref":"paper","yanchor":"bottom","yref":"paper"},
    {"x":0.7777777777777778,"y":0.4117647058823529,"showarrow":false,"text":"4",
    "xanchor":"center","xref":"paper","yanchor":"bottom","yref":"paper"}],
    "grid":{"rows":2,"columns":2,"roworder":"top to bottom",
    "pattern":"independent"}}
    '''
  scenes-grid:tc
::
++  test-fix-3d-gridposition-2x2-3d-charts-ignores-additional-scenes-data
  %+  data-is:tc
    '''
    [{"type":"scatter3d","mode":"markers","x":[1],"y":[3],"z":[2],"marker":{
    },"line":{},"scene":"scene"},{"type":"scatter3d","mode":"markers","x":[
    1],"y":[3],"z":[2],"marker":{},"line":{},"scene":"scene2"},
    {"type":"scatter3d",
    "mode":"markers","x":[1],"y":[3],"z":[2],"marker":{},"line":{},
    "scene":"scene3"},
    {"type":"scatter3d","mode":"markers","x":[1],"y":[3],"z":[2],"marker":{
    },"line":{},"scene":"scene4"}]
    '''
  scenes-grid-other-scenes:tc
::
++  test-fix-3d-gridposition-2x2-3d-charts-ignores-additional-scenes-layout
  %+  layout-is:tc
    '''
    {"scene2":{"camera":{"projection":{"type":"perspective"}},"domain":{
    "row":0,"column":1}},
    "scene":{"camera":{"projection":{"type":"perspective"}},
    "domain":{"row":0,"column":0}},
    "scene3":{"camera":{"projection":{"type":"perspective"}},
    "domain":{"row":1,"column":0}},
    "scene4":{"camera":{"projection":{"type":"perspective"}},
    "domain":{"row":1,"column":1}},"annotations":[{"x":0.22222222222222224,
    "y":1.0,"showarrow":false,"text":"1","xanchor":"center","xref":"paper",
    "yanchor":"bottom","yref":"paper"},{"x":0.7777777777777778,"y":1.0,
    "showarrow":false,
    "text":"2","xanchor":"center","xref":"paper","yanchor":"bottom",
    "yref":"paper"},
    {"x":0.22222222222222224,"y":0.4117647058823529,"showarrow":false,
    "text":"3",
    "xanchor":"center","xref":"paper","yanchor":"bottom","yref":"paper"},
    {"x":0.7777777777777778,"y":0.4117647058823529,"showarrow":false,"text":"4",
    "xanchor":"center","xref":"paper","yanchor":"bottom","yref":"paper"}],
    "grid":{"rows":2,"columns":2,"roworder":"top to bottom",
    "pattern":"independent"}}
    '''
  scenes-grid-other-scenes:tc
::
++  test-fix-hoverinfo-all-hoverinfo-options-combined-data
  %+  data-is:tc
    '''
    [{"type":"scatter3d","name":"NAME: trace with x","mode":"markers","x":[
    1],"y":[2],"z":[3],"text":"TEXT: trace with x","marker":{},"line":{},
    "hoverinfo":"x"},{"type":"scatter3d","name":"NAME: trace with x+y",
    "mode":"markers",
    "x":[2],"y":[3],"z":[4],"text":"TEXT: trace with x+y","marker":{},"line":{
    },"hoverinfo":"x+y"},{"type":"scatter3d","name":"NAME: trace with x+y+z",
    "mode":"markers","x":[3],"y":[4],"z":[5],"text":"TEXT: trace with x+y+z",
    "marker":{},"line":{},"hoverinfo":"x+y+z"},{"type":"scatter3d",
    "name":"NAME: trace with x+y+z+text",
    "mode":"markers","x":[4],"y":[5],"z":[6],
    "text":"TEXT: trace with x+y+z+text",
    "marker":{},"line":{},"hoverinfo":"x+y+z+text"},{"type":"scatter3d",
    "name":"NAME: trace with x+y+z+text+name","mode":"markers","x":[5],"y":[
    6],"z":[7],"text":"TEXT: trace with x+y+z+text+name","marker":{},"line":{
    },"hoverinfo":"x+y+z+text+name"},{"type":"scatter3d",
    "name":"NAME: trace with y",
    "mode":"markers","x":[6],"y":[7],"z":[8],"text":"TEXT: trace with y",
    "marker":{},"line":{},"hoverinfo":"y"},{"type":"scatter3d",
    "name":"NAME: trace with y+z",
    "mode":"markers","x":[7],"y":[8],"z":[9],"text":"TEXT: trace with y+z",
    "marker":{},"line":{},"hoverinfo":"y+z"},{"type":"scatter3d",
    "name":"NAME: trace with y+z+text",
    "mode":"markers","x":[8],"y":[9],"z":[10],
    "text":"TEXT: trace with y+z+text",
    "marker":{},"line":{},"hoverinfo":"y+z+text"},{"type":"scatter3d",
    "name":"NAME: trace with y+z+text+name",
    "mode":"markers","x":[9],"y":[10],"z":[11],
    "text":"TEXT: trace with y+z+text+name",
    "marker":{},"line":{},"hoverinfo":"y+z+text+name"},{"type":"scatter3d",
    "name":"NAME: trace with z","mode":"markers","x":[10],"y":[11],"z":[
    12],"text":"TEXT: trace with z","marker":{},"line":{},"hoverinfo":"z"},
    {"type":"scatter3d","name":"NAME: trace with z+text","mode":"markers",
    "x":[11],"y":[12],"z":[13],"text":"TEXT: trace with z+text","marker":{
    },"line":{},"hoverinfo":"z+text"},{"type":"scatter3d",
    "name":"NAME: trace with z+text+name",
    "mode":"markers","x":[12],"y":[13],"z":[14],
    "text":"TEXT: trace with z+text+name",
    "marker":{},"line":{},"hoverinfo":"z+text+name"},{"type":"scatter3d",
    "name":"NAME: trace with text","mode":"markers","x":[13],"y":[14],"z":[
    15],"text":"TEXT: trace with text","marker":{},"line":{},
    "hoverinfo":"text"},
    {"type":"scatter3d","name":"NAME: trace with text+name","mode":"markers",
    "x":[14],"y":[15],"z":[16],"text":"TEXT: trace with text+name","marker":{
    },"line":{},"hoverinfo":"text+name"},{"type":"scatter3d",
    "name":"NAME: trace with name",
    "mode":"markers","x":[15],"y":[16],"z":[17],"text":"TEXT: trace with name",
    "marker":{},"line":{},"hoverinfo":"name"},{"type":"scatter3d",
    "name":"NAME: trace with all",
    "mode":"markers","x":[16],"y":[17],"z":[18],"text":"TEXT: trace with all",
    "marker":{},"line":{},"hoverinfo":"all"},{"type":"scatter3d",
    "name":"NAME: trace with none",
    "mode":"markers","x":[17],"y":[18],"z":[19],"text":"TEXT: trace with none",
    "marker":{},"line":{},"hoverinfo":"none"},{"type":"scatter3d",
    "name":"NAME: trace with skip",
    "mode":"markers","x":[18],"y":[19],"z":[20],"text":"TEXT: trace with skip",
    "marker":{},"line":{},"hoverinfo":"skip"}]
    '''
  hover-info-charts:tc
::
++  test-fix-hoverinfo-all-hoverinfo-options-combined-layout
  %+  layout-is:tc
    '''
    {"scene":{"camera":{"projection":{"type":"perspective"}}},"width":1000,
    "height":1000}
    '''
  hover-info-charts:tc
::
++  test-grid-subplottitles-cartesian-2x2-grid-data
  %+  data-is:tc
    '''
    [{"type":"scatter","mode":"markers","x":[1],"y":[2],"marker":{},"line":{
    },"xaxis":"x","yaxis":"y"},{"type":"scatter","mode":"markers","x":[1],
    "y":[2],"marker":{},"line":{},"xaxis":"x2","yaxis":"y2"},{"type":"scatter",
    "mode":"markers","x":[1],"y":[2],"marker":{},"line":{},"xaxis":"x3",
    "yaxis":"y3"},{"type":"scatter","mode":"markers","x":[1],"y":[2],"marker":{
    },"line":{},"xaxis":"x4","yaxis":"y4"}]
    '''
  cartesian-titles-grid:tc
::
++  test-grid-subplottitles-cartesian-2x2-grid-layout
  %+  layout-is:tc
    '''
    {"xaxis":{},"yaxis":{},"xaxis2":{},"yaxis2":{},"xaxis3":{},"yaxis3":{
    },"xaxis4":{},"yaxis4":{},"annotations":[{"x":0.22222222222222224,"y":1.0,
    "showarrow":false,"text":"1,1","xanchor":"center","xref":"paper",
    "yanchor":"bottom",
    "yref":"paper"},{"x":0.7777777777777778,"y":1.0,"showarrow":false,
    "text":"1,2",
    "xanchor":"center","xref":"paper","yanchor":"bottom","yref":"paper"},
    {"x":0.22222222222222224,"y":0.4117647058823529,"showarrow":false,
    "text":"2,1",
    "xanchor":"center","xref":"paper","yanchor":"bottom","yref":"paper"},
    {"x":0.7777777777777778,"y":0.4117647058823529,"showarrow":false,
    "text":"2,2",
    "xanchor":"center","xref":"paper","yanchor":"bottom","yref":"paper"}],
    "grid":{"rows":2,"columns":2,"roworder":"top to bottom",
    "pattern":"independent"}}
    '''
  cartesian-titles-grid:tc
::
++  test-grid-subplottitles-cartesian-singlestack-data
  %+  data-is:tc
    '''
    [{"type":"scatter","mode":"markers","x":[1],"y":[2],"marker":{},"line":{
    },"xaxis":"x","yaxis":"y"},{"type":"scatter","mode":"markers","x":[1],
    "y":[2],"marker":{},"line":{},"xaxis":"x2","yaxis":"y2"},{"type":"scatter",
    "mode":"markers","x":[1],"y":[2],"marker":{},"line":{},"xaxis":"x3",
    "yaxis":"y3"},{"type":"scatter","mode":"markers","x":[1],"y":[2],"marker":{
    },"line":{},"xaxis":"x4","yaxis":"y4"}]
    '''
  cartesian-titles-stack:tc
::
++  test-grid-subplottitles-cartesian-singlestack-layout
  %+  layout-is:tc
    '''
    {"xaxis":{},"yaxis":{},"xaxis2":{},"yaxis2":{},"xaxis3":{},"yaxis3":{
    },"xaxis4":{},"yaxis4":{},"annotations":[{"x":0.5,"y":0.9999999999999999,
    "showarrow":false,"text":"1","xanchor":"center","xref":"paper",
    "yanchor":"bottom",
    "yref":"paper"},{"x":0.5,"y":0.7297297297297296,"showarrow":false,
    "text":"2",
    "xanchor":"center","xref":"paper","yanchor":"bottom","yref":"paper"},
    {"x":0.5,"y":0.4594594594594594,"showarrow":false,"text":"3",
    "xanchor":"center",
    "xref":"paper","yanchor":"bottom","yref":"paper"},{"x":0.5,
    "y":0.18918918918918914,
    "showarrow":false,"text":"4","xanchor":"center","xref":"paper",
    "yanchor":"bottom",
    "yref":"paper"}],"grid":{"rows":4,"columns":1,"roworder":"top to bottom",
    "pattern":"independent"}}
    '''
  cartesian-titles-stack:tc
::
++  test-grid-subplottitles-singlestack-with-different-subplot-types-data
  %+  data-is:tc
    '''
    [{"type":"scatter","name":"2D Cartesian","mode":"markers","x":[1,2],
    "y":[2,3],"marker":{},"line":{},"xaxis":"x","yaxis":"y"},
    {"type":"scatter3d",
    "name":"3D Cartesian","mode":"markers","x":[1],"y":[3],"z":[2],"marker":{
    },"line":{},"scene":"scene2"},{"type":"scatterpolar","name":"Polar",
    "mode":"markers","r":[10],"theta":[20],"marker":{},"subplot":"polar3"},
    {"type":"scattergeo","name":"Geo","mode":"markers","lat":[2],"lon":[
    1],"marker":{},"line":{},"geo":"geo4"}]
    '''
  subplot-types-stack:tc
::
++  test-grid-subplottitles-singlestack-with-different-subplot-types-layout
  %+  layout-is:tc
    '''
    {"xaxis":{},"yaxis":{},
    "scene2":{"camera":{"projection":{"type":"perspective"}},
    "domain":{"row":1,"column":0}},"polar3":{"domain":{"row":2,"column":0}},
    "geo4":{"domain":{"row":3,"column":0}},"annotations":[{"x":0.5,
    "y":0.9999999999999999,
    "showarrow":false,"text":"2D Cartesian","xanchor":"center","xref":"paper",
    "yanchor":"bottom","yref":"paper"},{"x":0.5,"y":0.7297297297297296,
    "showarrow":false,
    "text":"3D Cartesian","xanchor":"center","xref":"paper","yanchor":"bottom",
    "yref":"paper"},{"x":0.5,"y":0.4594594594594594,"showarrow":false,
    "text":"Polar",
    "xanchor":"center","xref":"paper","yanchor":"bottom","yref":"paper"},
    {"x":0.5,"y":0.18918918918918914,"showarrow":false,"text":"Geo",
    "xanchor":"center",
    "xref":"paper","yanchor":"bottom","yref":"paper"}],"grid":{"rows":4,
    "columns":1,"roworder":"top to bottom","pattern":"independent"}}
    '''
  subplot-types-stack:tc
::
++  test-grid-subplottitles-chart-grid-with-all-subplot-types-data
  %+  data-is:tc
    '''
    [{"type":"scatter","name":"2D Cartesian","mode":"markers","x":[1,2],
    "y":[2,3],"marker":{},"line":{},"xaxis":"x","yaxis":"y"},
    {"type":"scatter3d",
    "name":"3D Cartesian","mode":"markers","x":[1],"y":[3],"z":[2],"marker":{
    },"line":{},"scene":"scene2"},{"type":"scatterpolar","name":"Polar",
    "mode":"markers","r":[10],"theta":[20],"marker":{},"subplot":"polar3"},
    {"type":"scattergeo","name":"Geo","mode":"markers","lat":[2],"lon":[
    1],"marker":{},"line":{},"geo":"geo4"},{"type":"scattermap","name":"MapBox",
    "mode":"markers","lat":[2],"lon":[1],"cluster":{},"marker":{},"line":{
    },"subplot":"map5"},{"type":"scatterternary","name":"Ternary",
    "mode":"markers",
    "a":[1,2],"b":[2,3],"c":[3,4],"marker":{},"line":{},"subplot":"ternary6"},
    {"type":"carpet","opacity":0.75,"x":[2.0,3.0,4.0,5.0,2.2,3.1,4.1,5.1,
    1.5,2.5,3.5,4.5],"y":[1.0,1.4,1.6,1.75,2.0,2.5,2.7,2.75,3.0,3.5,3.7,
    3.75],"a":[0.0,1.0,2.0,3.0,0.0,1.0,2.0,3.0,0.0,1.0,2.0,3.0],"b":[4.0,
    4.0,4.0,4.0,5.0,5.0,5.0,5.0,6.0,6.0,6.0,6.0],"aaxis":{"type":"linear",
    "tickprefix":"a = ","minorgridcount":9,"smoothing":0.0},
    "baxis":{"type":"linear",
    "tickprefix":"b = ","minorgridcount":9,"smoothing":0.0},"carpet":"contour",
    "xaxis":"x7","yaxis":"y7"},{"type":"contourcarpet","z":[1.0,1.96,2.56,
    3.0625,4.0,5.0625,1.0,7.5625,9.0,12.25,15.21,14.0625],"a":[0,1,2,3,0,
    1,2,3,0,1,2,3],"b":[4,4,4,4,5,5,5,5,6,6,6,6],"line":{"color":"white"},
    "showscale":false,"carpet":"contour","xaxis":"x7","yaxis":"y7","contours":{
    "showlabels":true}},{"type":"pie","name":"Domain","values":[10,40,50],
    "marker":{"line":{},"pattern":{}},"domain":{"row":2,"column":1}},
    {"type":"scattersmith",
    "name":"Smith","mode":"markers+text","imag":[0.5,1.0,2.0,3.0],"real":[
    0.5,1.0,2.0,3.0],"text":["one","two","three","four","five","six","seven"],
    "textposition":"top center","marker":{"size":[10,20,30,40]},"line":{
    },"subplot":"smith9"},{"type":"box","name":"Combined 1","x":"y","y":[
    2.0,1.5,5.0,1.5,2.0,2.5,2.1,2.5,1.5,1.0,2.0,1.5,5.0,1.5,3.0,2.5,2.5,
    1.5,3.5,1.0],"marker":{},"line":{},"orientation":"v","boxpoints":"all",
    "jitter":0.1,"xaxis":"x10","yaxis":"y10"},{"type":"box","name":"Combined 2",
    "x":"y'","y":[2.0,1.5,5.0,1.5,2.0,2.5,2.1,2.5,1.5,1.0,2.0,1.5,5.0,1.5,
    3.0,2.5,2.5,1.5,3.5,1.0],"marker":{},"line":{},"orientation":"v",
    "boxpoints":"all",
    "jitter":0.1,"xaxis":"x10","yaxis":"y10"}]
    '''
  subplot-types-grid:tc
::
++  test-grid-subplottitles-chart-grid-with-all-subplot-types-layout
  %+  layout-is:tc
    '''
    {"xaxis":{},"yaxis":{},
    "scene2":{"camera":{"projection":{"type":"perspective"}},
    "domain":{"row":0,"column":1}},"polar3":{"domain":{"row":0,"column":2}},
    "geo4":{"domain":{"row":1,"column":0}},"map5":{"style":"open-street-map",
    "domain":{"row":1,"column":1}},
    "ternary6":{"domain":{"row":1,"column":2}},"xaxis7":{},"yaxis7":{},
    "smith9":{
    "domain":{"row":2,"column":2}},"xaxis10":{},"yaxis10":{},"annotations":[
    {"x":0.14285714285714288,"y":1.045,"font":{"size":20.0},"showarrow":false,
    "text":"Point","xanchor":"center","xref":"paper","yanchor":"bottom",
    "yref":"paper"},{"x":0.5,"y":1.045,"font":{"size":20.0},"showarrow":false,
    "text":"Point3D","xanchor":"center","xref":"paper","yanchor":"bottom",
    "yref":"paper"},{"x":0.8571428571428572,"y":1.045,"font":{"size":20.0},
    "showarrow":false,"text":"PointPolar","xanchor":"center","xref":"paper",
    "yanchor":"bottom","yref":"paper"},{"x":0.14285714285714288,
    "y":0.7592857142857142,
    "font":{"size":20.0},"showarrow":false,"text":"PointGeo","xanchor":"center",
    "xref":"paper","yanchor":"bottom","yref":"paper"},{"x":0.5,
    "y":0.7592857142857142,
    "font":{"size":20.0},"showarrow":false,"text":"PointMapbox",
    "xanchor":"center",
    "xref":"paper","yanchor":"bottom","yref":"paper"},{"x":0.8571428571428572,
    "y":0.7592857142857142,"font":{"size":20.0},"showarrow":false,
    "text":"PointTernary",
    "xanchor":"center","xref":"paper","yanchor":"bottom","yref":"paper"},
    {"x":0.14285714285714288,"y":0.47357142857142853,"font":{"size":20.0},
    "showarrow":false,"text":"ContourCarpet","xanchor":"center","xref":"paper",
    "yanchor":"bottom","yref":"paper"},{"x":0.5,"y":0.47357142857142853,
    "font":{"size":20.0},"showarrow":false,"text":"Pie","xanchor":"center",
    "xref":"paper","yanchor":"bottom","yref":"paper"},{"x":0.8571428571428572,
    "y":0.47357142857142853,"font":{"size":20.0},"showarrow":false,
    "text":"BubbleSmith",
    "xanchor":"center","xref":"paper","yanchor":"bottom","yref":"paper"},
    {"x":0.14285714285714288,"y":0.18785714285714283,"font":{"size":20.0},
    "showarrow":false,"text":"Combined BoxPlot","xanchor":"center",
    "xref":"paper",
    "yanchor":"bottom","yref":"paper"}],"grid":{"rows":4,"columns":3,
    "roworder":"top to bottom",
    "pattern":"independent","ygap":0.5},"width":1000,"height":1000}
    '''
  subplot-types-grid:tc
::
++  test-updatemenubutton-args-relayout-x-axis-range-data
  %+  data-is:tc
    '''
    [{"type":"scatter","mode":"markers","x":[0,1,2,3,4,5,6,7,8,9,10],"y":[
    0,1,2,3,4,5,6,7,8,9,10],"marker":{},"line":{}}]
    '''
  (relayout-menu:tc ~['xaxis'])
::
++  test-updatemenubutton-args-relayout-x-axis-range-layout
  %+  layout-is:tc
    '''
    {"updatemenus":[{"buttons":[{"args":[{"xaxis.range":[0,0]}],"label":"0 - 0",
    "method":"relayout","name":"0","visible":true},{"args":[{"xaxis.range":[
    0,1]}],"label":"0 - 1","method":"relayout","name":"1","visible":true},
    {"args":[{"xaxis.range":[0,2]}],"label":"0 - 2","method":"relayout",
    "name":"2","visible":true},{"args":[{"xaxis.range":[0,3]}],"label":"0 - 3",
    "method":"relayout","name":"3","visible":true},{"args":[{"xaxis.range":[
    0,4]}],"label":"0 - 4","method":"relayout","name":"4","visible":true},
    {"args":[{"xaxis.range":[0,5]}],"label":"0 - 5","method":"relayout",
    "name":"5","visible":true},{"args":[{"xaxis.range":[0,6]}],"label":"0 - 6",
    "method":"relayout","name":"6","visible":true},{"args":[{"xaxis.range":[
    0,7]}],"label":"0 - 7","method":"relayout","name":"7","visible":true},
    {"args":[{"xaxis.range":[0,8]}],"label":"0 - 8","method":"relayout",
    "name":"8","visible":true},{"args":[{"xaxis.range":[0,9]}],"label":"0 - 9",
    "method":"relayout","name":"9","visible":true}]}]}
    '''
  (relayout-menu:tc ~['xaxis'])
::
++  test-updatemenubutton-args-relayout-x-and-y-axis-range-data
  %+  data-is:tc
    '''
    [{"type":"scatter","mode":"markers","x":[0,1,2,3,4,5,6,7,8,9,10],"y":[
    0,1,2,3,4,5,6,7,8,9,10],"marker":{},"line":{}}]
    '''
  (relayout-menu:tc ~['xaxis' 'yaxis'])
::
++  test-updatemenubutton-args-relayout-x-and-y-axis-range-layout
  %+  layout-is:tc
    '''
    {"updatemenus":[{"buttons":[{"args":[{"xaxis.range":[0,0],"yaxis.range":[
    0,0]}],"label":"0 - 0","method":"relayout","name":"0","visible":true},
    {"args":[{"xaxis.range":[0,1],"yaxis.range":[0,1]}],"label":"0 - 1",
    "method":"relayout","name":"1","visible":true},{"args":[{"xaxis.range":[
    0,2],"yaxis.range":[0,2]}],"label":"0 - 2","method":"relayout","name":"2",
    "visible":true},{"args":[{"xaxis.range":[0,3],"yaxis.range":[0,3]}],
    "label":"0 - 3","method":"relayout","name":"3","visible":true},{"args":[
    {"xaxis.range":[0,4],"yaxis.range":[0,4]}],"label":"0 - 4",
    "method":"relayout",
    "name":"4","visible":true},{"args":[{"xaxis.range":[0,5],"yaxis.range":[
    0,5]}],"label":"0 - 5","method":"relayout","name":"5","visible":true},
    {"args":[{"xaxis.range":[0,6],"yaxis.range":[0,6]}],"label":"0 - 6",
    "method":"relayout","name":"6","visible":true},{"args":[{"xaxis.range":[
    0,7],"yaxis.range":[0,7]}],"label":"0 - 7","method":"relayout","name":"7",
    "visible":true},{"args":[{"xaxis.range":[0,8],"yaxis.range":[0,8]}],
    "label":"0 - 8","method":"relayout","name":"8","visible":true},{"args":[
    {"xaxis.range":[0,9],"yaxis.range":[0,9]}],"label":"0 - 9",
    "method":"relayout",
    "name":"9","visible":true}]}]}
    '''
  (relayout-menu:tc ~['xaxis' 'yaxis'])
::
--
