::  plot-theme: Plotly.NET's chart templates (Templates/ChartTemplates.fs)
::
::    light, light-mirrored, dark, dark-mirrored, fslab, transparent,
::    transparent-mirrored and plotly, with their colorways, and Plot's
::    own plot-dark, the workbench's dark theme. Attach one with
::    +with-template. Plotly.NET's heatmapgl defaults are dropped with
::    that trace, and its mapbox style becomes the tile map's.
::
/-  plot
|%
+|  %colorways
::
++  colorways
  |%
  ++  plotly
    ^-  (list color:plot)
    %+  turn
      :~  0x63.6efa  0xef.553b  0xcc96  0xab.63fa  0xff.a15a
          0x19.d3f3  0xff.6692  0xb6.e880  0xff.97ff  0xfe.cb52
      ==
    hex
  ::
  ++  fslab
    ^-  (list color:plot)
    %+  turn
      :~  0xa0.0975  0xd1.2f67  0x44.d57f  0x43.8afe  0xd5.9a1b
          0xf9.9bde  0xff.9b9b  0xc6.ffdd  0xd4ff  0xd2.c572
      ==
    hex
  --
::
+|  %templates
::
++  light
  ^-  template:plot
  (plain (axis-pair ~[[%show-line &] [%zero-line &]]) [%name %white])
::
++  light-mirrored
  ^-  template:plot
  %+  plain
    %-  axis-pair
    :~  [%show-line &]
        [%zero-line &]
        [%mirror %all]
        [%ticks %inside]
    ==
  [%name %white]
::
++  dark
  ^-  template:plot
  [~ (dark-layout ~)]
::
++  dark-mirrored
  ^-  template:plot
  [~ (dark-layout ~[[%mirror %allticks]])]
::
++  fslab
  ^-  template:plot
  :-  ~
  ^-  layout:plot
  =/  blue  (rgba 67 138 254 .~0.5)
  =/  axis=linear-axis:plot
    :~  [%line-color %name %white]
        [%zero-line-color blue]
        [%grid-color blue]
        [%tick-color blue]
        [%ticks %inside]
        [%show-line &]
        [%zero-line &]
    ==
  :~  [%paper-bg-color %hex 0x20.0117]
      [%plot-bg-color %hex 0x20.0117]
      [%font ~[[%color %one %name %white]]]
      [%x-axis 1 axis]
      [%y-axis 1 axis]
      [%colorway fslab:colorways]
  ==
::
++  transparent
  ^-  template:plot
  (plain (axis-pair ~[[%show-line &] [%zero-line &]]) (rgba 255 255 255 .~0))
::
++  transparent-mirrored
  ^-  template:plot
  %+  plain
    %-  axis-pair
    :~  [%show-line &]
        [%zero-line &]
        [%mirror %all]
        [%ticks %inside]
    ==
  (rgba 255 255 255 .~0)
::
++  plotly
  ::  plotly's default look; Plotly.NET's own default template
  ::
  ^-  template:plot
  [plotly-traces plotly-layout]
::
++  plot-dark
  ::  the workbench's dark theme: Plotly.NET's dark template, which
  ::  styles only the Cartesian axes, carried in its colors to every
  ::  subplot (scene, polar, ternary, smith, geo), the colorbars, and
  ::  the trace parts plotly otherwise draws in #444 or white. Tile
  ::  maps get their dark background from +shade in lib/plot-map.hoon.
  ::
  ^-  template:plot
  [dark-traces dark-full-layout]
::
+|  %parts
::
++  hex  |=(a=@ux ^-(color:plot [%hex a]))
++  ink  (hex 0x2a.3f5f)
++  pale  (hex 0xe5.ecf6)
++  white  `color:plot`[%name %white]
::
++  rgba
  |=  [r=@ud g=@ud b=@ud a=@rd]
  ^-  color:plot
  [%rgba r g b a]
::
++  axis-pair
  |=  a=linear-axis:plot
  ^-  [linear-axis:plot linear-axis:plot]
  [a a]
::
++  plain
  ::  white-ish paper and plot, the given axes
  ::
  |=  [axes=[x=linear-axis:plot y=linear-axis:plot] bg=color:plot]
  ^-  template:plot
  :-  ~
  :~  [%paper-bg-color bg]
      [%plot-bg-color bg]
      [%x-axis 1 x.axes]
      [%y-axis 1 y.axes]
  ==
::
++  dark-layout
  |=  extra=linear-axis:plot
  ^-  layout:plot
  =/  axis  (dark-cartesian extra)
  :~  [%paper-bg-color %rgb 55 55 61]
      [%plot-bg-color %rgb 55 55 61]
      [%font ~[[%color %one %rgb 204 204 204]]]
      [%x-axis 1 axis]
      [%y-axis 1 axis]
  ==
::
++  dark-cartesian
  ::  Plotly.NET's dark x and y axis, with `extra`
  ::
  |=  extra=linear-axis:plot
  ^-  linear-axis:plot
  %+  weld
    ^-  linear-axis:plot
    :~  [%line-color [%rgb 204 204 204]]
        [%zero-line-color [%rgb 204 204 204]]
        [%grid-color (rgba 204 204 204 .~0.3)]
        [%tick-color (rgba 204 204 204 .~0.5)]
        [%ticks %inside]
        [%show-line &]
        [%zero-line &]
    ==
  extra
::
++  sequential
  ::  plotly's sequential scale (plasma)
  ::
  ^-  scale:plot
  :-  %stops
  :~  [.~0 (hex 0xd.0887)]
      [.~0.1111111111111111 (hex 0x46.039f)]
      [.~0.2222222222222222 (hex 0x72.01a8)]
      [.~0.3333333333333333 (hex 0x9c.179e)]
      [.~0.4444444444444444 (hex 0xbd.3786)]
      [.~0.5555555555555556 (hex 0xd8.576b)]
      [.~0.6666666666666666 (hex 0xed.7953)]
      [.~0.7777777777777778 (hex 0xfb.9f3a)]
      [.~0.8888888888888888 (hex 0xfd.ca26)]
      [.~1 (hex 0xf0.f921)]
  ==
::
++  diverging
  ^-  scale:plot
  :-  %stops
  :~  [.~0 (hex 0x8e.0152)]
      [.~0.1 (hex 0xc5.1b7d)]
      [.~0.2 (hex 0xde.77ae)]
      [.~0.3 (hex 0xf1.b6da)]
      [.~0.4 (hex 0xfd.e0ef)]
      [.~0.5 (hex 0xf7.f7f7)]
      [.~0.6 (hex 0xe6.f5d0)]
      [.~0.7 (hex 0xb8.e186)]
      [.~0.8 (hex 0x7f.bc41)]
      [.~0.9 (hex 0x4d.9221)]
      [.~1 (hex 0x27.6419)]
  ==
::
++  bar0
  ::  plotly's colorbar: no outline, no ticks
  ::
  ^-  color-bar:plot
  ~[[%outline-width .~0] [%ticks %empty]]
::
++  white-axis
  ::  polar and ternary axes in the plotly template
  ::
  ^-  linear-axis:plot
  ~[[%grid-color white] [%line-color white] [%ticks %empty]]
::
++  scene-axis
  ^-  linear-axis:plot
  :~  [%background-color pale]
      [%grid-color white]
      [%grid-width .~2]
      [%line-color white]
      [%show-background &]
      [%ticks %empty]
      [%zero-line-color white]
  ==
::
++  cartesian-axis
  ^-  linear-axis:plot
  :~  [%auto-margin ~[%true]]
      [%grid-color white]
      [%line-color white]
      [%ticks %empty]
      [%title ~[[%standoff .~15]]]
      [%zero-line-color white]
      [%zero-line-width .~2]
  ==
::
++  pattern
  ^-  pattern:plot
  ~[[%fill-mode %overlay] [%size %one .~10] [%solidity %one .~0.2]]
::
++  plotly-layout
  ^-  layout:plot
  =/  polar-axis=angular-axis:plot
    ~[[%grid-color white] [%line-color white] [%ticks %empty]]
  =/  radial=radial-axis:plot
    ~[[%grid-color white] [%line-color white] [%ticks %empty]]
  =/  defaults=json
    %-  pairs:enjs:format
    :~  arrowcolor+s+'#2a3f5f'
        arrowhead+n+'0'
        arrowwidth+n+'1'
    ==
  =/  shapes=json
    (pairs:enjs:format ~[line+(pairs:enjs:format ~[color+s+'#2a3f5f'])])
  :~  [%auto-type-numbers %strict]
    ::
      :-  %colorscale
      :~  [%diverging diverging]
          [%sequential sequential]
          [%sequential-minus sequential]
      ==
    ::
      [%font ~[[%color %one ink]]]
      [%hoverlabel ~[[%align %one %left]]]
      [%hover-mode %closest]
      [%paper-bg-color white]
      [%plot-bg-color pale]
      [%title ~[[%x .~0.05]]]
      [%color-axis 1 ~[[%color-bar bar0]]]
    ::
      :+  %geo  1
        ^-  geo:plot
        :~  [%bg-color white]
            [%lake-color white]
            [%land-color pale]
            [%show-lakes &]
            [%show-land &]
            [%subunit-color white]
        ==
    ::
      [%map 1 ~[[%style %light]]]
    ::
      :+  %polar  1
        ^-  polar:plot
        :~  [%angular-axis polar-axis]
            [%radial-axis radial]
            [%bg-color pale]
        ==
    ::
      :+  %scene  1
        ^-  scene:plot
        :~  [%x-axis scene-axis]
            [%y-axis scene-axis]
            [%z-axis scene-axis]
        ==
    ::
      :+  %ternary  1
        ^-  ternary:plot
        :~  [%a-axis white-axis]
            [%b-axis white-axis]
            [%c-axis white-axis]
            [%bg-color pale]
        ==
    ::
      [%x-axis 1 cartesian-axis]
      [%y-axis 1 cartesian-axis]
      [%raw 'annotationdefaults' defaults]
      [%raw 'shapedefaults' shapes]
      [%colorway plotly:colorways]
  ==
::
++  plotly-traces
  ^-  (list trace:plot)
  =/  bar-marker=marker:plot
    :~  [%outline ~[[%color %one pale] [%width %one .~0.5]]]
        [%pattern pattern]
    ==
  =/  carpet-axis=linear-axis:plot
    :~  [%end-line-color ink]
        [%grid-color white]
        [%line-color white]
        [%minor-grid-color white]
        [%start-line-color ink]
    ==
  =/  marker-bar=marker:plot  ~[[%color-bar bar0]]
  :~  :-  %bar
      ^-  bar:plot
      :~  [%x-error ~[[%color ink]]]
          [%y-error ~[[%color ink]]]
          [%marker bar-marker]
      ==
    ::
      [%bar-polar ~[[%marker bar-marker]]]
      [%carpet ~[[%a-axis carpet-axis] [%b-axis carpet-axis]]]
      [%choropleth ~[[%color-bar bar0] [%color-scale sequential]]]
      [%contour ~[[%color-bar bar0] [%color-scale sequential]]]
      [%contour-carpet ~[[%color-bar bar0]]]
      [%heatmap ~[[%color-bar bar0] [%color-scale sequential]]]
      [%histogram ~[[%marker ~[[%pattern pattern]]]]]
      [%histogram-2d ~[[%color-bar bar0] [%color-scale sequential]]]
    ::
      :-  %histogram-2d-contour
      ~[[%color-bar bar0] [%color-scale sequential]]
    ::
      [%mesh-3d ~[[%color-bar bar0]]]
      [%parallel-coord ~[[%line ~[[%color-bar bar0]]]]]
      [%pie ~[[%auto-margin &]]]
      [%scatter ~[[%marker marker-bar]]]
      [%scatter-3d ~[[%line ~[[%color-bar bar0]]] [%marker marker-bar]]]
      [%scatter-carpet ~[[%marker marker-bar]]]
      [%scatter-geo ~[[%marker marker-bar]]]
      [%scatter-gl ~[[%marker marker-bar]]]
      [%scatter-map ~[[%marker marker-bar]]]
      [%scatter-polar ~[[%marker marker-bar]]]
      [%scatter-polar-gl ~[[%marker marker-bar]]]
      [%scatter-ternary ~[[%marker marker-bar]]]
      [%surface ~[[%color-bar bar0] [%color-scale sequential]]]
    ::
      :-  %table
      ^-  table:plot
      =/  line=line:plot  ~[[%color %one white]]
      :~  [%cells ~[[%fill ~[[%color %one (hex 0xeb.f0f8)]]] [%line line]]]
          [%header ~[[%fill ~[[%color %one (hex 0xc8.d4e3)]]] [%line line]]]
      ==
  ==
::
+|  %dark
::
++  night  `color:plot`[%rgb 55 55 61]
++  fog  `color:plot`[%rgb 204 204 204]
++  mist  (rgba 204 204 204 .~0.3)
++  haze  (rgba 204 204 204 .~0.5)
++  land  `color:plot`[%rgb 78 78 86]
::
++  dark-axis
  ::  a polar, ternary or carpet axis in the dark colors
  ::
  ^-  linear-axis:plot
  ~[[%grid-color mist] [%line-color fog] [%tick-color haze]]
::
++  dark-scene-axis
  ^-  linear-axis:plot
  :~  [%background-color night]
      [%grid-color mist]
      [%line-color fog]
      [%show-background &]
      [%tick-color haze]
      [%zero-line-color fog]
  ==
::
++  dark-full-layout
  ^-  layout:plot
  =/  base  (dark-layout ~)
  =/  angular=angular-axis:plot
    ~[[%grid-color mist] [%line-color fog] [%tick-color haze]]
  =/  radial=radial-axis:plot
    ~[[%grid-color mist] [%line-color fog] [%tick-color haze]]
  =/  real=real-axis:plot
    ~[[%grid-color mist] [%line-color fog] [%tick-color haze]]
  =/  imaginary=imaginary-axis:plot
    ~[[%grid-color mist] [%line-color fog] [%tick-color haze]]
  =/  x=linear-axis:plot
    %-  dark-cartesian
    :~  :-  %range-slider
        ~[[%bg-color night] [%border-color haze] [%border-width 1]]
      ::
        :-  %range-selector
        :~  [%bg-color land]
            [%active-color (rgba 204 204 204 .~0.4)]
            [%border-color haze]
        ==
    ==
  =/  fg=json  s+'rgb(204,204,204)'
  =/  defaults=json
    (pairs:enjs:format ~[arrowcolor+fg arrowhead+n+'0' arrowwidth+n+'1'])
  =/  shapes=json
    (pairs:enjs:format ~[line+(pairs:enjs:format ~[color+fg])])
  =/  sliders=json
    %-  pairs:enjs:format
    :~  bgcolor+s+'rgb(78,78,86)'
        bordercolor+s+'rgba(204,204,204,0.5)'
        activebgcolor+s+'rgb(110,110,120)'
        tickcolor+s+'rgba(204,204,204,0.5)'
    ==
  =/  menus=json
    %-  pairs:enjs:format
    :~  bgcolor+s+'rgb(78,78,86)'
        bordercolor+s+'rgba(204,204,204,0.5)'
    ==
  ;:  weld
    (skip base |=(a=layout-attr:plot ?=([%x-axis %1 *] a)))
    ^-  layout:plot
    :~  [%x-axis 1 x]
        [%color-axis 1 ~[[%color-bar bar0]]]
      ::
        :+  %geo  1
          ^-  geo:plot
          :~  [%bg-color night]
              [%coast-line-color haze]
              [%country-color mist]
              [%frame-color haze]
              [%lake-color night]
              [%land-color land]
              [%ocean-color night]
              [%river-color night]
              [%show-lakes &]
              [%show-land &]
              [%subunit-color mist]
              [%lat-axis ~[[%grid-color mist]]]
              [%lon-axis ~[[%grid-color mist]]]
          ==

      ::
        :+  %polar  1
          ^-  polar:plot
          :~  [%angular-axis angular]
              [%radial-axis radial]
              [%bg-color night]
          ==
      ::
        :+  %scene  1
          ^-  scene:plot
          :~  [%x-axis dark-scene-axis]
              [%y-axis dark-scene-axis]
              [%z-axis dark-scene-axis]
              [%bg-color night]
          ==
      ::
        :+  %smith  1
          ^-  smith:plot
          :~  [%real-axis real]
              [%imaginary-axis imaginary]
              [%bg-color night]
          ==
      ::
        :+  %ternary  1
          ^-  ternary:plot
          :~  [%a-axis dark-axis]
              [%b-axis dark-axis]
              [%c-axis dark-axis]
              [%bg-color night]
          ==
      ::
        [%raw 'annotationdefaults' defaults]
        [%raw 'shapedefaults' shapes]
        [%raw 'sliderdefaults' sliders]
        [%raw 'updatemenudefaults' menus]
    ==
  ==
::
++  dark-traces
  ^-  (list trace:plot)
  =/  error=error:plot  ~[[%color fog]]
  =/  carpet-axis=linear-axis:plot
    :~  [%color fog]
        [%end-line-color fog]
        [%grid-color mist]
        [%line-color fog]
        [%minor-grid-color (rgba 204 204 204 .~0.15)]
        [%start-line-color fog]
    ==
  =/  marker-bar=marker:plot  ~[[%color-bar bar0]]
  =/  edge=line:plot  ~[[%color %one haze]]
  =/  table-line=line:plot  ~[[%color %one night]]
  =/  head=table-fill:plot  ~[[%color %one (hex 0x2a.3f5f)]]
  :~  [%bar ~[[%x-error error] [%y-error error]]]
      [%scatter ~[[%marker marker-bar] [%x-error error] [%y-error error]]]
      [%carpet ~[[%a-axis carpet-axis] [%b-axis carpet-axis]]]
      [%choropleth ~[[%color-bar bar0]]]
      [%cone ~[[%color-bar bar0]]]
      [%contour ~[[%color-bar bar0]]]
      [%contour-carpet ~[[%color-bar bar0]]]
      [%density-map ~[[%color-bar bar0]]]
      [%choropleth-map ~[[%color-bar bar0]]]
      [%funnel ~[[%connector ~[[%line edge]]]]]
      [%heatmap ~[[%color-bar bar0]]]
      [%histogram ~[[%x-error error] [%y-error error]]]
      [%histogram-2d ~[[%color-bar bar0]]]
      [%histogram-2d-contour ~[[%color-bar bar0]]]
    ::
      :-  %indicator
      ^-  indicator:plot
      :~  :-  %gauge
          :~  [%border-color haze]
              [%axis ~[[%tick-color haze]]]
          ==
      ==
    ::
      [%iso-surface ~[[%color-bar bar0]]]
      [%mesh-3d ~[[%color-bar bar0]]]
      [%parallel-coord ~[[%line ~[[%color-bar bar0]]]]]
    ::
      :-  %sankey
      ^-  sankey:plot
      :~  [%link ~[[%color %one (rgba 204 204 204 .~0.25)]]]
          [%node ~[[%line ~[[%color %one night]]]]]
      ==
    ::
      [%scatter-3d ~[[%line ~[[%color-bar bar0]]] [%marker marker-bar]]]
      [%scatter-carpet ~[[%marker marker-bar]]]
      [%scatter-geo ~[[%marker marker-bar]]]
      [%scatter-gl ~[[%marker marker-bar]]]
      [%scatter-map ~[[%marker marker-bar]]]
      [%scatter-polar ~[[%marker marker-bar]]]
      [%scatter-polar-gl ~[[%marker marker-bar]]]
      [%scatter-smith ~[[%marker marker-bar]]]
      [%scatter-ternary ~[[%marker marker-bar]]]
      [%stream-tube ~[[%color-bar bar0]]]
      [%surface ~[[%color-bar bar0]]]
    ::
      :-  %table
      ^-  table:plot
      :~  [%cells ~[[%fill ~[[%color %one land]]] [%line table-line]]]
          [%header ~[[%fill head] [%line table-line]]]
      ==
    ::
      [%volume ~[[%color-bar bar0]]]
      [%waterfall ~[[%connector ~[[%line edge]]]]]
  ==
--
