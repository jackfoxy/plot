::  plot-3d: Plotly.NET's 3D chart constructors (ChartAPI/Chart3D)
::
::    As in lib/plot-2d.hoon: the F# overload's required arguments, then
::    the trace's attribute list for F#'s optional parameters, merged
::    into the constructor's own. Like F#, every constructor puts scene
::    1 in the layout with a perspective camera; F#'s Camera and
::    CameraProjectionType are +with-scene. F#'s empty marker and line
::    objects are not emitted.
::
::  Example:
::    %:  line-3d:lib
::      [%rd ~[.~1 .~2 .~3]]
::      [%rd ~[.~4 .~1 .~5]]
::      [%rd ~[.~0 .~1 .~0]]
::      ~[[%name 'path']]
::    ==
::
/-  plot
/+  *plot-domain
|%
+|  %scatter
::
++  scatter-3d
  ::  Chart.Scatter3D: x, y, z and the drawing mode
  ::
  |=  $:  x=data:plot
          y=data:plot
          z=data:plot
          mode=(list mode:sp:plot)
          opts=scatter-3d:plot
      ==
  ^-  chart:plot
  (one-3d (trace-of %scatter-3d ~[[%x x] [%y y] [%z z] [%mode mode]] opts))
::
++  point-3d
  ::  Chart.Point3D: markers, and text once a text position is set
  ::
  |=  [x=data:plot y=data:plot z=data:plot opts=scatter-3d:plot]
  ^-  chart:plot
  =/  mode  (show-text ~[%markers] opts)
  (one-3d (trace-of %scatter-3d ~[[%x x] [%y y] [%z z] [%mode mode]] opts))
::
++  line-3d
  ::  Chart.Line3D: lines; markers by a mode in opts (F# ShowMarkers)
  ::
  |=  [x=data:plot y=data:plot z=data:plot opts=scatter-3d:plot]
  ^-  chart:plot
  =/  mode  (show-text ~[%lines] opts)
  (one-3d (trace-of %scatter-3d ~[[%x x] [%y y] [%z z] [%mode mode]] opts))
::
++  bubble-3d
  ::  Chart.Bubble3D: markers sized by `sizes`
  ::
  |=  $:  x=data:plot
          y=data:plot
          z=data:plot
          sizes=(list @rd)
          opts=scatter-3d:plot
      ==
  ^-  chart:plot
  =/  own=scatter-3d:plot
    :~  [%x x]
        [%y y]
        [%z z]
        [%mode (show-text ~[%markers] opts)]
        [%marker ~[[%size %all sizes]]]
    ==
  (one-3d (trace-of %scatter-3d own opts))
::
+|  %surface
::
++  surface
  ::  Chart.Surface: heights z as rows ([%rd2 …]); x and y in opts
  ::
  |=  [z=data:plot opts=surface:plot]
  ^-  chart:plot
  (one-3d (trace-of %surface ~[[%z z]] opts))
::
++  mesh-3d
  ::  Chart.Mesh3D: vertices; triangles by [%i …] [%j …] [%k …] in
  ::  opts, else plotly triangulates (F# TriangulationAlgorithm is
  ::  [%alpha-hull …])
  ::
  |=  [x=data:plot y=data:plot z=data:plot opts=mesh-3d:plot]
  ^-  chart:plot
  (one-3d (trace-of %mesh-3d ~[[%x x] [%y y] [%z z]] opts))
::
+|  %vector-field
::
++  cone
  ::  Chart.Cone: vectors u, v, w at x, y, z
  ::
  |=  $:  x=data:plot
          y=data:plot
          z=data:plot
          u=data:plot
          v=data:plot
          w=data:plot
          opts=cone:plot
      ==
  ^-  chart:plot
  =/  own=cone:plot
    ~[[%x x] [%y y] [%z z] [%u u] [%v v] [%w w]]
  (one-3d (trace-of %cone own opts))
::
++  stream-tube
  ::  Chart.StreamTube: tubes along the vector field u, v, w on the
  ::  grid x, y, z; F#'s TubeStarts is [%starts …]
  ::
  |=  $:  x=data:plot
          y=data:plot
          z=data:plot
          u=data:plot
          v=data:plot
          w=data:plot
          opts=stream-tube:plot
      ==
  ^-  chart:plot
  =/  own=stream-tube:plot
    ~[[%x x] [%y y] [%z z] [%u u] [%v v] [%w w]]
  (one-3d (trace-of %stream-tube own opts))
::
+|  %volume
::
++  volume
  ::  Chart.Volume: `value` at each grid point x, y, z
  ::
  |=  $:  x=data:plot
          y=data:plot
          z=data:plot
          value=data:plot
          opts=volume:plot
      ==
  ^-  chart:plot
  =/  own=volume:plot  ~[[%x x] [%y y] [%z z] [%value value]]
  (one-3d (trace-of %volume own opts))
::
++  iso-surface
  ::  Chart.IsoSurface: surfaces of equal `value` on the grid x, y, z
  ::
  |=  $:  x=data:plot
          y=data:plot
          z=data:plot
          value=data:plot
          opts=iso-surface:plot
      ==
  ^-  chart:plot
  =/  own=iso-surface:plot  ~[[%x x] [%y y] [%z z] [%value value]]
  (one-3d (trace-of %iso-surface own opts))
::
+|  %helpers
::
++  one-3d
  ::  one trace, with F#'s scene 1 and its perspective camera
  ::
  |=  t=trace:plot
  ^-  chart:plot
  =/  =camera:plot  ~[[%projection ~[[%projection-type %perspective]]]]
  [~[t] ~[[%scene 1 ~[[%camera camera]]]] ~ ~ ~]
--
