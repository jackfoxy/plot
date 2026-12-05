::  plot: the chart library documents import, as /+  lib=plot
::
::    Plotly.NET's Chart members (lib/plot-core.hoon), its templates
::    (templates:lib) and its chart constructors: lib/plot-polar.hoon,
::    built on lib/plot-3d.hoon, on lib/plot-domain.hoon, on
::    lib/plot-2d.hoon, on the core. Further constructor libraries join
::    the chain as their units land. The molds stay in /-  plot.
::
/+  polar=plot-polar
polar
