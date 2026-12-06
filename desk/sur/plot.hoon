::  plot: molds for the %plot desk
::
::    Above the translated marker, hand-written: value molds, chart,
::    template, frame, display options, the walker's kind, app state.
::
::    Below it, written by bin/schema/translate.mjs: one mold per plot
::    object, translated from the Plotly.NET 6.0.0 F# sources and
::    completed from the pinned plotly.js 4.3.1 schema. Every object is a
::    sparse list of tagged attributes, one case per F# optional
::    parameter; the last duplicate wins. Tags are the F# parameter names
::    in kebab case; attributes F# never names are named from the schema.
::    Enumerations live in +sp, after F#'s StyleParam module.
::
|%
+|  %values
::
++  many
  ::  arrayOk: one value for every point, or one per point
  ::
  |$  [item]
  $%  [%one p=item]
      [%all p=(list item)]
  ==
::
++  open
  ::  an enumerated value, or free text where plotly also takes a string
  ::
  |$  [item]
  $@(item [%text p=@t])
::
++  open-num
  ::  an enumerated value, or a number where plotly also takes one
  ::
  |$  [item]
  $@(item [%num p=@rd])
::
+$  val
  ::  schema `any`: a single number, text, date, flag or null
  ::
  $%  [%n p=@rd]
      [%t p=@t]
      [%d p=@da]
      [%f p=?]
      [%null ~]
  ==
::
+$  data
  ::  schema `data_array`: numeric forms encode as base64 `bdata`
  ::
  $%  [%rd p=(list @rd)]
      [%sd p=(list @sd)]
      [%da p=(list @da)]
      [%t p=(list @t)]
      [%f p=(list ?)]
      [%val p=(list val)]
      [%rd2 p=(list (list @rd))]
      [%val2 p=(list (list val))]
      [%bdata dtype=@t shape=(list @ud) p=@t]
      [%json p=json]
  ==
::
+$  color
  ::  F# Color: hex, rgb, rgba, CSS keyword, any CSS string, or a number
  ::  mapped through the colorscale
  ::
  $%  [%hex p=@ux]
      [%rgb r=@ud g=@ud b=@ud]
      [%rgba r=@ud g=@ud b=@ud a=@rd]
      [%name p=color-keyword:sp]
      [%css p=@t]
      [%num p=@rd]
  ==
::
+$  colors
  ::  arrayOk color: one, one per point, or data mapped to the colorscale
  ::
  $%  [%one p=color]
      [%all p=(list color)]
      [%data p=data]
  ==
::
+$  scale
  ::  F# Colorscale: a plotly palette, or stops from 0 to 1
  ::
  $%  [%named p=colorscale:sp]
      [%stops p=(list [p=@rd q=color])]
  ==
::
+$  x-ref
  ::  x axis reference: n=1 is "x", n=2 "x2"; dom adds " domain"
  ::
  [%x n=@ud dom=?]
::
+$  y-ref  [%y n=@ud dom=?]
+$  axis-ref  $%(x-ref y-ref)
+$  xy-ref  [%xy x=@ud y=@ud]
::
+|  %chart
::
+$  chart
  $:  traces=(list trace)
      =layout
      =config
      frames=(list frame)
      display=(list display-option)
  ==
::
+$  template
  ::  layout.template: default traces by type, and a default layout
  ::
  $:  data=(list trace)
      =layout
  ==
::
+$  frame  (list frame-attr)
+$  frame-attr
  $%  [%group p=@t]
      [%name p=@t]
      [%traces p=(list @ud)]
      [%baseframe p=@t]
      [%data p=(list trace)]
      [%layout p=layout]
      [%raw key=@t val=json]
  ==
::
+$  display-option
  ::  F# DisplayOptions, for the standalone page
  ::
  $%  [%document-title p=@t]
      [%document-charset p=@t]
      [%document-description p=@t]
      [%document-favicon p=manx]
      [%additional-head-tags p=marl]
      [%chart-description p=marl]
      [%plot-js-reference p=?(%link %inline %none)]
  ==
::
+$  kind
  ::  how the walker encodes one attribute (lib/plot-table.hoon)
  ::
  $~  [%t ~]
  $%  [%t ~]
      [%rd ~]
      [%ud ~]
      [%sd ~]
      [%f ~]
      [%val ~]
      [%json ~]
      [%data ~]
      [%color ~]
      [%colors ~]
      [%colorlist ~]
      [%scale ~]
      [%template ~]
      [%enum p=@tas]
      [%flags p=@tas]
      [%open p=@tas q=kind]
      [%ref p=@tas q=?(%x %y %xy %axis)]
      [%many p=kind]
      [%tuple p=(list kind)]
      [%list p=kind]
      [%sub p=@t]
      [%obj p=@tas]
      [%arr p=@tas]
      [%subplot p=@t q=@tas]
  ==
::
+|  %state
::
+$  state
  ::  %plot agent state, unversioned; grows in place
  ::
  $:  charts=(map @ta chart-entry)
      =settings
  ==
::
+$  chart-entry
  ::  a named chart, held as plot JSON, never as the typed chart, so
  ::  regenerated molds leave it valid; rev counts edits, for %patch
  ::  conflict checks, and is not a schema version
  ::
  [figure=json rev=@ud created=@da updated=@da]
::
+$  chart-summary
  ::  a named chart in a listing
  ::
  [name=@ta rev=@ud created=@da updated=@da]
::
+$  settings
  ::  limit: CPU limit on one evaluation; remote-*: map network opt-ins
  ::
  $~  [| ~s5 | |]
  $:  auto-run=?
      limit=@dr
      remote-tiles=?
      remote-symbols=?
  ==
::
+|  %api
::
+$  command
  ::  %plot-command pokes, local ship only. %put stores or replaces a
  ::  named chart; %patch merges a figure fragment (JSON merge patch:
  ::  objects merge, null removes, anything else replaces) and
  ::  %add-traces appends traces, both only at the chart's current rev;
  ::  each change adds one to rev
  ::
  $%  [%run uid=@ta =source]
      [%cancel uid=@ta]
      [%put name=@ta figure=json]
      [%patch name=@ta rev=@ud patch=json]
      [%add-traces name=@ta rev=@ud traces=(list json)]
      [%delete name=@ta]
      [%settings =settings]
  ==
::
+$  source
  ::  a chart document: its desk path, for imports and errors, and text
  ::
  [=path text=@t]
::
+$  update
  ::  %plot-update facts: one %result on /result/[uid], the rest on
  ::  /charts and /chart/[name]
  ::
  $%  [%result uid=@ta result=(each output (list located))]
      [%charts charts=(list chart-summary)]
      [%chart name=@ta entry=chart-entry]
      [%deleted name=@ta]
  ==
::
+$  output
  ::  a run's product: the completed figure, and the chart's display
  ::  options, which the figure leaves out and a standalone page uses
  ::
  [figure=json display=(list display-option)]
::
+$  located
  ::  one error, ready for the editor: 1-based row and column
  ::
  [=path row=@ud col=@ud text=@t]
::
+$  job
  ::  one queued evaluation; never saved
  ::
  [uid=@ta =source queued=@da]
::
+|  %evaluation
::
+$  dependency
  ::  one prelude import, /- (sur) or /+ (lib), from the %plot desk
  ::
  [face=(unit term) =path at=hair]
::
+$  csv-source
  ::  a CSV file a document declares in its `sources` arm: the table is
  ::  passed to its `chart` arm under `name`; `path` is the file's path
  ::  in the %plot desk, as /data/sales.csv is /data/sales/csv
  ::
  [name=@tas path=path]
::
+$  csv-table
  ::  a CSV file read as columns, by header name; a missing value is
  ::  [%null ~] in a %val column, and a column with none is typed
  ::
  (map @t data)
::
+$  obelisk-source
  ::  a relation of %obelisk on this ship, read as a table passed to the
  ::  `chart` arm under `name`: FROM database.namespace.relation
  ::  in the `relations` arm of a document
  ::
  [name=@tas database=@tas namespace=@tas relation=@tas]
::
+$  obelisk-relation
  ::  the parts of an %obelisk relation a table reads, from its scry
  ::  (obelisk sur/obelisk-ast.hoon); the other fields are any noun
  ::
  $:  %relation
      *
      columns=(list (list obelisk-column))
      *
      *
      *
      data-rows=(list [columns-index=@ud data-row=obelisk-row])
  ==
::
+$  obelisk-column  [%column name=@tas type=@ta addr=@]
+$  obelisk-row  [%indexed-row key=* data=(map @tas @)]
::
+$  prepared
  ::  a parsed document: its imports and its body, ready to compile
  ::
  [=source deps=(list dependency) code=hoon]
::
+$  work
  ::  where the active job is; never saved
  ::
  $%  [%start ~]
      [%reading doc=prepared token=@ud got=(map @ud vase)]
      [%ready doc=prepared imports=(list vase)]
      ::  the CSV tables, and the %obelisk relations still awaited
      ::
      $:  %relations
          doc=prepared
          imports=(list vase)
          files=(map @tas csv-table)
          rels=(list obelisk-source)
          token=@ud
          got=(map @ud csv-table)
      ==
      [%tabled doc=prepared imports=(list vase) tables=(map @tas csv-table)]
  ==
::
+$  jobs
  ::  the evaluation queue: one job runs at a time, a Behn tick at a
  ::  time; aborted is when a tick the runtime aborted was due
  ::
  $:  queue=(list job)
      active=(unit [=job =work])
      timer=(unit [token=@ud when=@da])
      aborted=(unit @da)
      next-token=@ud
  ==
::
+|  %library
::
+$  transform
  ::  a Chart member applied to a chart: Plotly.NET's GenericChart ->
  ::  GenericChart functions
  ::
  $-(chart chart)
::
+$  grid-options
  ::  Chart.Grid's optional parameters: subplot titles, their font and
  ::  vertical offset, and layout.grid attributes (pattern, row order,
  ::  gaps, sides, domain, axis lists)
  ::
  $:  titles=(list @t)
      title-font=font
      title-offset=@rd
      grid=layout-grid
  ==
::
+$  trace-info
  ::  Chart.withTraceInfo; ~ leaves an attribute as it is. A name gets
  ::  _1, _2 … after the first trace, as in Plotly.NET.
  ::
  $:  name=(unit @t)
      visible=(unit visible:sp)
      show-legend=(unit ?)
      legend-rank=(unit @rd)
      legend-group=(unit @t)
      legend-group-title=(unit title)
  ==
::
+$  argb
  ::  F# ARGB: one pixel's alpha, red, green and blue, 0 to 255
  ::
  [a=@ud r=@ud g=@ud b=@ud]
::
+|  %statistics
::
+$  bin-spec
  ::  histogram bins on a linear axis, as plotly's autoBin gives them:
  ::  edges from start by size, past end; span is the data's
  ::
  [start=@rd end=@rd size=@rd span=@rd]
::
+$  box-stat
  ::  one box's statistics, as plotly's box calc gives them: quartiles,
  ::  median, fences, mean, standard deviation and the notch half-span
  ::
  [q1=@rd med=@rd q3=@rd lf=@rd uf=@rd mean=@rd sd=@rd ns=@rd]
::
+|  %sets
::
+$  upset-attr
  ::  options of Chart.UpSet (F# optional parameters)
  ::
  $%  [%min p=@ud]
      [%marker-size p=@ud]
      [%main-color p=color]
      [%secondary-color p=color]
      [%domain-set p=[p=@rd q=@rd]]
      [%domain-intersection p=[p=@rd q=@rd]]
  ==
+$  upset-opts  (list upset-attr)
::
+|  %web
::
+$  theme
  ::  the workbench theme a figure is completed for
  ::
  ?(%light %dark)
::
+$  run-request
  ::  an open POST /apps/plot/run: the Eyre request its result answers,
  ::  the document tab it runs, the theme to merge, and the name that
  ::  downloads of its figure take
  ::
  [eyre-id=@ta tab=@t =theme name=@t]
::
+$  hold
  ::  an open long-poll request, answered at the next change or a
  ::  timeout: the named-chart listing after change `since` (~ for now),
  ::  or a named chart after revision `rev`
  ::
  $%  [%list since=(unit @ud)]
      [%chart name=@ta rev=@ud =theme]
  ==
::
+$  workbench
  ::  %plot-web's transient state, never saved. runs: open run requests
  ::  by uid; active: the tab the browser last showed, or named:<name>
  ::  for a named chart; shown: each tab's last good output, unthemed,
  ::  with its download name, newest first; holds: open long-polls by
  ::  Eyre request; changes: named-chart changes seen since load
  ::
  $:  runs=(map @ta run-request)
      active=(unit @t)
      shown=(list [tab=@t =output name=@t])
      holds=(map @ta hold)
      changes=@ud
  ==
::
::  ---- translated: everything below is written by bin/schema/translate.mjs
::  from the vendored F# sources, the pinned schema and names.json. Edit
::  those and re-run it; do not edit below this line.
::
+|  %traces
::
+$  trace
  $%  [%bar p=bar]
      [%bar-polar p=bar-polar]
      [%box-plot p=box-plot]
      [%candlestick p=candlestick]
      [%carpet p=carpet]
      [%choropleth p=choropleth]
      [%choropleth-map p=choropleth-map]
      [%cone p=cone]
      [%contour p=contour]
      [%contour-carpet p=contour-carpet]
      [%density-map p=density-map]
      [%funnel p=funnel]
      [%funnel-area p=funnel-area]
      [%heatmap p=heatmap]
      [%histogram p=histogram]
      [%histogram-2d p=histogram-2d]
      [%histogram-2d-contour p=histogram-2d-contour]
      [%icicle p=icicle]
      [%image p=image]
      [%indicator p=indicator]
      [%iso-surface p=iso-surface]
      [%mesh-3d p=mesh-3d]
      [%ohlc p=ohlc]
      [%parallel-categories p=parallel-categories]
      [%parallel-coord p=parallel-coord]
      [%pie p=pie]
      [%quiver p=quiver]
      [%sankey p=sankey]
      [%scatter p=scatter]
      [%scatter-3d p=scatter-3d]
      [%scatter-carpet p=scatter-carpet]
      [%scatter-geo p=scatter-geo]
      [%scatter-gl p=scatter-gl]
      [%scatter-map p=scatter-map]
      [%scatter-polar p=scatter-polar]
      [%scatter-polar-gl p=scatter-polar-gl]
      [%scatter-smith p=scatter-smith]
      [%scatter-ternary p=scatter-ternary]
      [%splom p=splom]
      [%stream-tube p=stream-tube]
      [%sunburst p=sunburst]
      [%surface p=surface]
      [%table p=table]
      [%treemap p=treemap]
      [%violin p=violin]
      [%volume p=volume]
      [%waterfall p=waterfall]
  ==
::
::  F# Trace2DStyle.Bar: bar
::
+$  bar  (list bar-attr)
+$  bar-attr
  $%  [%alignment-group p=@t]
      [%base p=(many val)]
      [%clip-on-axis p=?]
      [%constraintext p=constrain-text:sp]
      [%custom-data p=data]
      [%dx p=@rd]
      [%dy p=@rd]
      [%hover-info p=(list hover-info:sp)]
      [%hover-label p=hoverlabel]
      [%hover-template p=(many @t)]
      [%hover-template-fallback p=val]
      [%hover-text p=(many @t)]
      [%ids p=data]
      [%inside-text-anchor p=inside-text-anchor:sp]
      [%inside-text-font p=font]
      [%legend p=@ud]
      [%legend-group p=@t]
      [%legend-group-title p=title]
      [%legend-rank p=@rd]
      [%legend-width p=@rd]
      [%marker p=marker]
      [%meta p=(many val)]
      [%name p=@t]
      [%offset p=(many @rd)]
      [%offset-group p=@t]
      [%opacity p=@rd]
      [%orientation p=orientation:sp]
      [%outside-text-font p=font]
      [%selected p=trace-selection]
      [%selected-points p=val]
      [%show-legend p=?]
      [%text p=(many @t)]
      [%text-angle p=@rd]
      [%text-font p=font]
      [%text-position p=(many text-position:sp)]
      [%text-template p=(many @t)]
      [%text-template-fallback p=val]
      [%ui-revision p=val]
      [%uid p=@t]
      [%unselected p=trace-selection]
      [%visible p=visible:sp]
      [%width p=(many @rd)]
      [%x p=data]
      [%x-axis p=@ud]
      [%x-calendar p=calendar:sp]
      [%x-error p=error]
      [%x-hover-format p=@t]
      [%x-period p=val]
      [%x-period-alignment p=period-alignment:sp]
      [%x-period0 p=val]
      [%x0 p=val]
      [%y p=data]
      [%y-axis p=@ud]
      [%y-calendar p=calendar:sp]
      [%y-error p=error]
      [%y-hover-format p=@t]
      [%y-period p=val]
      [%y-period-alignment p=period-alignment:sp]
      [%y-period0 p=val]
      [%y0 p=val]
      [%z-order p=@sd]
      [%raw key=@t val=json]
  ==
::
::  F# TracePolarStyle.BarPolar: barpolar
::
+$  bar-polar  (list bar-polar-attr)
+$  bar-polar-attr
  $%  [%base p=(many val)]
      [%custom-data p=data]
      [%d-theta p=@rd]
      [%dr p=@rd]
      [%hover-info p=(list hover-info:sp)]
      [%hover-label p=hoverlabel]
      [%hover-template p=(many @t)]
      [%hover-template-fallback p=val]
      [%hover-text p=(many @t)]
      [%ids p=data]
      [%legend p=@ud]
      [%legend-group p=@t]
      [%legend-group-title p=title]
      [%legend-rank p=@rd]
      [%legend-width p=@rd]
      [%marker p=marker]
      [%meta p=(many val)]
      [%name p=@t]
      [%offset p=(many @rd)]
      [%opacity p=@rd]
      [%r p=data]
      [%r0 p=val]
      [%selected p=trace-selection]
      [%selected-points p=val]
      [%show-legend p=?]
      [%subplot p=@ud]
      [%text p=(many @t)]
      [%theta p=data]
      [%theta-unit p=angular-unit:sp]
      [%theta0 p=val]
      [%ui-revision p=val]
      [%uid p=@t]
      [%unselected p=trace-selection]
      [%visible p=visible:sp]
      [%width p=(many @rd)]
      [%raw key=@t val=json]
  ==
::
::  F# Trace2DStyle.BoxPlot: box
::
+$  box-plot  (list box-plot-attr)
+$  box-plot-attr
  $%  [%alignment-group p=@t]
      [%box-mean p=box-mean:sp]
      [%box-points p=box-points:sp]
      [%custom-data p=data]
      [%dx p=@rd]
      [%dy p=@rd]
      [%fill-color p=color]
      [%hover-info p=(list hover-info:sp)]
      [%hover-label p=hoverlabel]
      [%hover-on p=(list hover-on:sp)]
      [%hover-template p=(many @t)]
      [%hover-template-fallback p=val]
      [%hover-text p=(many @t)]
      [%ids p=data]
      [%jitter p=@rd]
      [%legend p=@ud]
      [%legend-group p=@t]
      [%legend-group-title p=title]
      [%legend-rank p=@rd]
      [%legend-width p=@rd]
      [%line p=line]
      [%lower-fence p=data]
      [%marker p=marker]
      [%mean p=data]
      [%median p=data]
      [%meta p=(many val)]
      [%name p=@t]
      [%notch-span p=data]
      [%notch-width p=@rd]
      [%notched p=?]
      [%offset-group p=@t]
      [%opacity p=@rd]
      [%orientation p=orientation:sp]
      [%point-pos p=@rd]
      [%q1 p=data]
      [%q3 p=data]
      [%quartile-method p=quartile-method:sp]
      [%sd p=data]
      [%sd-multiple p=@rd]
      [%selected p=trace-selection]
      [%selected-points p=val]
      [%show-legend p=?]
      [%show-whiskers p=?]
      [%size-mode p=box-size-mode:sp]
      [%text p=(many @t)]
      [%ui-revision p=val]
      [%uid p=@t]
      [%unselected p=trace-selection]
      [%upper-fence p=data]
      [%visible p=visible:sp]
      [%whisker-width p=@rd]
      [%width p=@rd]
      [%x p=data]
      [%x-axis p=@ud]
      [%x-calendar p=calendar:sp]
      [%x-hover-format p=@t]
      [%x-period p=val]
      [%x-period-alignment p=period-alignment:sp]
      [%x-period0 p=val]
      [%x0 p=val]
      [%y p=data]
      [%y-axis p=@ud]
      [%y-calendar p=calendar:sp]
      [%y-hover-format p=@t]
      [%y-period p=val]
      [%y-period-alignment p=period-alignment:sp]
      [%y-period0 p=val]
      [%y0 p=val]
      [%z-order p=@sd]
      [%raw key=@t val=json]
  ==
::
::  F# Trace2DStyle.Candlestick: candlestick
::
+$  candlestick  (list candlestick-attr)
+$  candlestick-attr
  $%  [%close p=data]
      [%custom-data p=data]
      [%decreasing p=finance-marker]
      [%high p=data]
      [%hover-info p=(list hover-info:sp)]
      [%hover-label p=hoverlabel]
      [%hover-template p=(many @t)]
      [%hover-template-fallback p=val]
      [%hover-text p=(many @t)]
      [%ids p=data]
      [%increasing p=finance-marker]
      [%legend p=@ud]
      [%legend-group p=@t]
      [%legend-group-title p=title]
      [%legend-rank p=@rd]
      [%legend-width p=@rd]
      [%line p=line]
      [%low p=data]
      [%meta p=(many val)]
      [%name p=@t]
      [%opacity p=@rd]
      [%open p=data]
      [%selected-points p=val]
      [%show-legend p=?]
      [%text p=(many @t)]
      [%ui-revision p=val]
      [%uid p=@t]
      [%visible p=visible:sp]
      [%whisker-width p=@rd]
      [%x p=data]
      [%x-axis p=@ud]
      [%x-calendar p=calendar:sp]
      [%x-hover-format p=@t]
      [%x-period p=val]
      [%x-period-alignment p=period-alignment:sp]
      [%x-period0 p=val]
      [%y-axis p=@ud]
      [%y-hover-format p=@t]
      [%z-order p=@sd]
      [%raw key=@t val=json]
  ==
::
::  F# TraceCarpetStyle.Carpet: carpet
::
+$  carpet  (list carpet-attr)
+$  carpet-attr
  $%  [%a p=data]
      [%a-axis p=linear-axis]
      [%a0 p=@rd]
      [%b p=data]
      [%b-axis p=linear-axis]
      [%b0 p=@rd]
      [%carpet p=@t]
      [%cheater-slope p=@rd]
      [%color p=color]
      [%custom-data p=data]
      [%da p=@rd]
      [%db p=@rd]
      [%font p=font]
      [%ids p=data]
      [%legend p=@ud]
      [%legend-group-title p=title]
      [%legend-rank p=@rd]
      [%legend-width p=@rd]
      [%meta p=(many val)]
      [%name p=@t]
      [%opacity p=@rd]
      [%ui-revision p=val]
      [%uid p=@t]
      [%visible p=visible:sp]
      [%x p=data]
      [%x-axis p=@ud]
      [%y p=data]
      [%y-axis p=@ud]
      [%z-order p=@sd]
      [%raw key=@t val=json]
  ==
::
::  F# TraceGeoStyle.ChoroplethMap: choropleth
::
+$  choropleth  (list choropleth-attr)
+$  choropleth-attr
  $%  [%auto-color-scale p=?]
      [%color-axis p=@ud]
      [%color-bar p=color-bar]
      [%color-scale p=scale]
      [%custom-data p=data]
      [%feature-id-key p=@t]
      [%geo p=@ud]
      [%geo-json p=json]
      [%hover-info p=(list hover-info:sp)]
      [%hover-label p=hoverlabel]
      [%hover-template p=(many @t)]
      [%hover-template-fallback p=val]
      [%hover-text p=(many @t)]
      [%ids p=data]
      [%legend p=@ud]
      [%legend-group p=@t]
      [%legend-group-title p=title]
      [%legend-rank p=@rd]
      [%legend-width p=@rd]
      [%location-mode p=location-format:sp]
      [%locations p=data]
      [%marker p=marker]
      [%meta p=(many val)]
      [%name p=@t]
      [%reverse-scale p=?]
      [%selected p=trace-selection]
      [%selected-points p=val]
      [%show-legend p=?]
      [%show-scale p=?]
      [%text p=(many @t)]
      [%ui-revision p=val]
      [%uid p=@t]
      [%unselected p=trace-selection]
      [%visible p=visible:sp]
      [%z p=data]
      [%z-auto p=?]
      [%zmax p=@rd]
      [%zmid p=@rd]
      [%zmin p=@rd]
      [%raw key=@t val=json]
  ==
::
::  F# TraceMapboxStyle.ChoroplethMapbox: choroplethmap
::
+$  choropleth-map  (list choropleth-map-attr)
+$  choropleth-map-attr
  $%  [%auto-color-scale p=?]
      [%below p=@t]
      [%color-axis p=@ud]
      [%color-bar p=color-bar]
      [%color-scale p=scale]
      [%custom-data p=data]
      [%feature-id-key p=@t]
      [%geo-json p=json]
      [%hover-info p=(list hover-info:sp)]
      [%hover-label p=hoverlabel]
      [%hover-template p=(many @t)]
      [%hover-template-fallback p=val]
      [%hover-text p=(many @t)]
      [%ids p=data]
      [%legend p=@ud]
      [%legend-group p=@t]
      [%legend-group-title p=title]
      [%legend-rank p=@rd]
      [%legend-width p=@rd]
      [%locations p=data]
      [%marker p=marker]
      [%meta p=(many val)]
      [%name p=@t]
      [%reverse-scale p=?]
      [%selected p=trace-selection]
      [%selected-points p=val]
      [%show-legend p=?]
      [%show-scale p=?]
      [%sub-plot p=@ud]
      [%text p=(many @t)]
      [%ui-revision p=val]
      [%uid p=@t]
      [%unselected p=trace-selection]
      [%visible p=visible:sp]
      [%z p=data]
      [%z-auto p=?]
      [%zmax p=@rd]
      [%zmid p=@rd]
      [%zmin p=@rd]
      [%raw key=@t val=json]
  ==
::
::  F# Trace3DStyle.Cone: cone
::
+$  cone  (list cone-attr)
+$  cone-attr
  $%  [%anchor p=cone-anchor:sp]
      [%auto-color-scale p=?]
      [%c-auto p=?]
      [%c-max p=@rd]
      [%c-mid p=@rd]
      [%c-min p=@rd]
      [%color-axis p=@ud]
      [%color-bar p=color-bar]
      [%color-scale p=scale]
      [%custom-data p=data]
      [%hover-info p=(list hover-info:sp)]
      [%hover-label p=hoverlabel]
      [%hover-template p=(many @t)]
      [%hover-template-fallback p=val]
      [%hover-text p=(many @t)]
      [%ids p=data]
      [%legend p=@ud]
      [%legend-group p=@t]
      [%legend-group-title p=title]
      [%legend-rank p=@rd]
      [%legend-width p=@rd]
      [%light-position p=light-position]
      [%lighting p=lighting]
      [%meta p=(many val)]
      [%name p=@t]
      [%opacity p=@rd]
      [%reverse-scale p=?]
      [%scene p=@ud]
      [%show-legend p=?]
      [%show-scale p=?]
      [%size-mode p=cone-size-mode:sp]
      [%size-ref p=@rd]
      [%text p=(many @t)]
      [%u p=data]
      [%u-hover-format p=@t]
      [%ui-revision p=val]
      [%uid p=@t]
      [%v p=data]
      [%v-hover-format p=@t]
      [%visible p=visible:sp]
      [%w p=data]
      [%w-hover-format p=@t]
      [%x p=data]
      [%x-hover-format p=@t]
      [%y p=data]
      [%y-hover-format p=@t]
      [%z p=data]
      [%z-hover-format p=@t]
      [%raw key=@t val=json]
  ==
::
::  F# Trace2DStyle.Contour: contour
::
+$  contour  (list contour-attr)
+$  contour-attr
  $%  [%auto-color-scale p=?]
      [%auto-contour p=?]
      [%color-axis p=@ud]
      [%color-bar p=color-bar]
      [%color-scale p=scale]
      [%connect-gaps p=?]
      [%contours p=contours]
      [%custom-data p=data]
      [%dx p=@rd]
      [%dy p=@rd]
      [%fill-color p=color]
      [%hover-info p=(list hover-info:sp)]
      [%hover-label p=hoverlabel]
      [%hover-on-gaps p=?]
      [%hover-template p=(many @t)]
      [%hover-template-fallback p=val]
      [%hover-text p=data]
      [%ids p=data]
      [%legend p=@ud]
      [%legend-group p=@t]
      [%legend-group-title p=title]
      [%legend-rank p=@rd]
      [%legend-width p=@rd]
      [%line p=line]
      [%meta p=(many val)]
      [%n-contours p=@ud]
      [%name p=@t]
      [%opacity p=@rd]
      [%reverse-scale p=?]
      [%show-legend p=?]
      [%show-scale p=?]
      [%text p=data]
      [%text-font p=font]
      [%text-template p=@t]
      [%text-template-fallback p=val]
      [%transpose p=?]
      [%ui-revision p=val]
      [%uid p=@t]
      [%visible p=visible:sp]
      [%x p=data]
      [%x-axis p=@ud]
      [%x-calendar p=calendar:sp]
      [%x-hover-format p=@t]
      [%x-period p=val]
      [%x-period-alignment p=period-alignment:sp]
      [%x-period0 p=val]
      [%x-type p=coordinate-type:sp]
      [%x0 p=val]
      [%y p=data]
      [%y-axis p=@ud]
      [%y-calendar p=calendar:sp]
      [%y-hover-format p=@t]
      [%y-period p=val]
      [%y-period-alignment p=period-alignment:sp]
      [%y-period0 p=val]
      [%y-type p=coordinate-type:sp]
      [%y0 p=val]
      [%z p=data]
      [%z-auto p=?]
      [%z-hover-format p=@t]
      [%z-max p=@rd]
      [%z-mid p=@rd]
      [%z-min p=@rd]
      [%z-order p=@sd]
      [%raw key=@t val=json]
  ==
::
::  F# TraceCarpetStyle.ContourCarpet: contourcarpet
::
+$  contour-carpet  (list contour-carpet-attr)
+$  contour-carpet-attr
  $%  [%a p=data]
      [%a-type p=coordinate-type:sp]
      [%a0 p=val]
      [%auto-color-scale p=?]
      [%auto-contour p=?]
      [%b p=data]
      [%b-type p=coordinate-type:sp]
      [%b0 p=val]
      [%carpet p=@t]
      [%color-axis p=@ud]
      [%color-bar p=color-bar]
      [%color-scale p=scale]
      [%contours p=contours]
      [%custom-data p=data]
      [%da p=@rd]
      [%db p=@rd]
      [%fill-color p=color]
      [%hover-text p=data]
      [%ids p=data]
      [%legend p=@ud]
      [%legend-group p=@t]
      [%legend-group-title p=title]
      [%legend-rank p=@rd]
      [%legend-width p=@rd]
      [%line p=line]
      [%meta p=(many val)]
      [%n-contours p=@ud]
      [%name p=@t]
      [%opacity p=@rd]
      [%reverse-scale p=?]
      [%show-legend p=?]
      [%show-scale p=?]
      [%text p=data]
      [%transpose p=?]
      [%ui-revision p=val]
      [%uid p=@t]
      [%visible p=visible:sp]
      [%x-axis p=@ud]
      [%y-axis p=@ud]
      [%z p=data]
      [%z-auto p=?]
      [%z-max p=@rd]
      [%z-mid p=@rd]
      [%z-min p=@rd]
      [%z-order p=@sd]
      [%raw key=@t val=json]
  ==
::
::  F# TraceMapboxStyle.DensityMapbox: densitymap
::
+$  density-map  (list density-map-attr)
+$  density-map-attr
  $%  [%auto-color-scale p=?]
      [%below p=@t]
      [%color-axis p=@ud]
      [%color-bar p=color-bar]
      [%color-scale p=scale]
      [%custom-data p=data]
      [%hover-info p=(list hover-info:sp)]
      [%hover-label p=hoverlabel]
      [%hover-template p=(many @t)]
      [%hover-template-fallback p=val]
      [%hover-text p=(many @t)]
      [%ids p=data]
      [%lat p=data]
      [%legend p=@ud]
      [%legend-group p=@t]
      [%legend-group-title p=title]
      [%legend-rank p=@rd]
      [%legend-width p=@rd]
      [%lon p=data]
      [%meta p=(many val)]
      [%name p=@t]
      [%opacity p=@rd]
      [%radius p=(many @rd)]
      [%reverse-scale p=?]
      [%show-legend p=?]
      [%show-scale p=?]
      [%sub-plot p=@ud]
      [%text p=(many @t)]
      [%ui-revision p=val]
      [%uid p=@t]
      [%visible p=visible:sp]
      [%z p=data]
      [%z-auto p=?]
      [%zmax p=@rd]
      [%zmid p=@rd]
      [%zmin p=@rd]
      [%raw key=@t val=json]
  ==
::
::  F# Trace2DStyle.Funnel: funnel
::
+$  funnel  (list funnel-attr)
+$  funnel-attr
  $%  [%alignment-group p=@t]
      [%clip-on-axis p=?]
      [%connector p=funnel-connector]
      [%constraintext p=constrain-text:sp]
      [%custom-data p=data]
      [%dx p=@rd]
      [%dy p=@rd]
      [%hover-info p=(list hover-info:sp)]
      [%hover-label p=hoverlabel]
      [%hover-template p=(many @t)]
      [%hover-template-fallback p=val]
      [%hover-text p=(many @t)]
      [%ids p=data]
      [%inside-text-anchor p=inside-text-anchor:sp]
      [%inside-text-font p=font]
      [%legend p=@ud]
      [%legend-group p=@t]
      [%legend-group-title p=title]
      [%legend-rank p=@rd]
      [%legend-width p=@rd]
      [%marker p=marker]
      [%meta p=(many val)]
      [%name p=@t]
      [%offset p=@rd]
      [%offset-group p=@t]
      [%opacity p=@rd]
      [%orientation p=orientation:sp]
      [%outside-text-font p=font]
      [%selected-points p=val]
      [%show-legend p=?]
      [%text p=(many @t)]
      [%text-angle p=@rd]
      [%text-font p=font]
      [%text-info p=(list text-info:sp)]
      [%text-position p=(many text-position:sp)]
      [%text-template p=(many @t)]
      [%text-template-fallback p=val]
      [%ui-revision p=val]
      [%uid p=@t]
      [%visible p=visible:sp]
      [%width p=@rd]
      [%x p=data]
      [%x-axis p=@ud]
      [%x-hover-format p=@t]
      [%x-period p=val]
      [%x-period-alignment p=period-alignment:sp]
      [%x-period0 p=val]
      [%x0 p=val]
      [%y p=data]
      [%y-axis p=@ud]
      [%y-hover-format p=@t]
      [%y-period p=val]
      [%y-period-alignment p=period-alignment:sp]
      [%y-period0 p=val]
      [%y0 p=val]
      [%z-order p=@sd]
      [%raw key=@t val=json]
  ==
::
::  F# TraceDomainStyle.FunnelArea: funnelarea
::
+$  funnel-area  (list funnel-area-attr)
+$  funnel-area-attr
  $%  [%aspect-ratio p=@rd]
      [%base-ratio p=@rd]
      [%custom-data p=data]
      [%d-label p=@rd]
      [%domain p=domain]
      [%hover-info p=(list hover-info:sp)]
      [%hover-label p=hoverlabel]
      [%hover-template p=(many @t)]
      [%hover-template-fallback p=val]
      [%hover-text p=(many @t)]
      [%ids p=data]
      [%inside-text-font p=font]
      [%label0 p=@rd]
      [%labels p=data]
      [%legend p=@ud]
      [%legend-group p=@t]
      [%legend-group-title p=title]
      [%legend-rank p=@rd]
      [%legend-width p=@rd]
      [%marker p=marker]
      [%meta p=(many val)]
      [%name p=@t]
      [%opacity p=@rd]
      [%scale-group p=@t]
      [%show-legend p=?]
      [%text p=data]
      [%text-font p=font]
      [%text-info p=(list text-info:sp)]
      [%text-position p=(many text-position:sp)]
      [%text-template p=(many @t)]
      [%text-template-fallback p=val]
      [%title p=title]
      [%ui-revision p=val]
      [%uid p=@t]
      [%values p=data]
      [%visible p=visible:sp]
      [%raw key=@t val=json]
  ==
::
::  F# Trace2DStyle.Heatmap: heatmap
::
+$  heatmap  (list heatmap-attr)
+$  heatmap-attr
  $%  [%auto-color-scale p=?]
      [%color-axis p=@ud]
      [%color-bar p=color-bar]
      [%color-scale p=scale]
      [%connect-gaps p=?]
      [%custom-data p=data]
      [%dx p=@rd]
      [%dy p=@rd]
      [%hover-info p=(list hover-info:sp)]
      [%hover-label p=hoverlabel]
      [%hover-on-gaps p=?]
      [%hover-template p=(many @t)]
      [%hover-template-fallback p=val]
      [%hover-text p=data]
      [%ids p=data]
      [%legend p=@ud]
      [%legend-group p=@t]
      [%legend-group-title p=title]
      [%legend-rank p=@rd]
      [%legend-width p=@rd]
      [%meta p=(many val)]
      [%name p=@t]
      [%opacity p=@rd]
      [%reverse-scale p=?]
      [%show-legend p=?]
      [%show-scale p=?]
      [%text p=data]
      [%text-font p=font]
      [%text-template p=@t]
      [%text-template-fallback p=val]
      [%transpose p=?]
      [%ui-revision p=val]
      [%uid p=@t]
      [%visible p=visible:sp]
      [%x p=data]
      [%x-axis p=@ud]
      [%x-calendar p=calendar:sp]
      [%x-gap p=@rd]
      [%x-hover-format p=@t]
      [%x-period p=val]
      [%x-period-alignment p=period-alignment:sp]
      [%x-period0 p=val]
      [%x-type p=coordinate-type:sp]
      [%x0 p=val]
      [%y p=data]
      [%y-axis p=@ud]
      [%y-calendar p=calendar:sp]
      [%y-gap p=@rd]
      [%y-hover-format p=@t]
      [%y-period p=val]
      [%y-period-alignment p=period-alignment:sp]
      [%y-period0 p=val]
      [%y-type p=coordinate-type:sp]
      [%y0 p=val]
      [%z p=data]
      [%z-auto p=?]
      [%z-hover-format p=@t]
      [%z-max p=@rd]
      [%z-mid p=@rd]
      [%z-min p=@rd]
      [%z-order p=@sd]
      [%z-smooth p=smooth-alg:sp]
      [%raw key=@t val=json]
  ==
::
::  F# Trace2DStyle.Histogram: histogram
::
+$  histogram  (list histogram-attr)
+$  histogram-attr
  $%  [%alignment-group p=@t]
      [%auto-bin-x p=?]
      [%auto-bin-y p=?]
      [%bin-group p=@t]
      [%clip-on-axis p=?]
      [%constraintext p=constrain-text:sp]
      [%cumulative p=cumulative]
      [%custom-data p=data]
      [%hist-func p=hist-func:sp]
      [%hist-norm p=hist-norm:sp]
      [%hover-info p=(list hover-info:sp)]
      [%hover-label p=hoverlabel]
      [%hover-template p=(many @t)]
      [%hover-template-fallback p=val]
      [%hover-text p=(many @t)]
      [%ids p=data]
      [%inside-text-anchor p=inside-text-anchor:sp]
      [%inside-text-font p=font]
      [%legend p=@ud]
      [%legend-group p=@t]
      [%legend-group-title p=title]
      [%legend-rank p=@rd]
      [%legend-width p=@rd]
      [%marker p=marker]
      [%meta p=(many val)]
      [%n-bins-x p=@ud]
      [%n-bins-y p=@ud]
      [%name p=@t]
      [%offset-group p=@t]
      [%opacity p=@rd]
      [%orientation p=orientation:sp]
      [%outside-text-font p=font]
      [%selected p=trace-selection]
      [%selected-points p=val]
      [%show-legend p=?]
      [%text p=(many @t)]
      [%text-angle p=@rd]
      [%text-font p=font]
      [%text-position p=text-position:sp]
      [%text-template p=@t]
      [%text-template-fallback p=val]
      [%ui-revision p=val]
      [%uid p=@t]
      [%unselected p=trace-selection]
      [%visible p=visible:sp]
      [%x p=data]
      [%x-axis p=@ud]
      [%x-bins p=bins]
      [%x-calendar p=calendar:sp]
      [%x-error p=error]
      [%x-hover-format p=@t]
      [%y p=data]
      [%y-axis p=@ud]
      [%y-bins p=bins]
      [%y-calendar p=calendar:sp]
      [%y-error p=error]
      [%y-hover-format p=@t]
      [%z-order p=@sd]
      [%raw key=@t val=json]
  ==
::
::  F# Trace2DStyle.Histogram2D: histogram2d
::
+$  histogram-2d  (list histogram-2d-attr)
+$  histogram-2d-attr
  $%  [%auto-bin-x p=?]
      [%auto-bin-y p=?]
      [%auto-color-scale p=?]
      [%bin-group p=@t]
      [%color-axis p=@ud]
      [%color-bar p=color-bar]
      [%color-scale p=scale]
      [%custom-data p=data]
      [%hist-func p=hist-func:sp]
      [%hist-norm p=hist-norm:sp]
      [%hover-info p=(list hover-info:sp)]
      [%hover-label p=hoverlabel]
      [%hover-template p=(many @t)]
      [%hover-template-fallback p=val]
      [%ids p=data]
      [%legend p=@ud]
      [%legend-group p=@t]
      [%legend-group-title p=title]
      [%legend-rank p=@rd]
      [%legend-width p=@rd]
      [%marker p=marker]
      [%meta p=(many val)]
      [%n-bins-x p=@ud]
      [%n-bins-y p=@ud]
      [%name p=@t]
      [%opacity p=@rd]
      [%reverse-scale p=?]
      [%show-legend p=?]
      [%show-scale p=?]
      [%text-font p=font]
      [%text-template p=@t]
      [%text-template-fallback p=val]
      [%ui-revision p=val]
      [%uid p=@t]
      [%visible p=visible:sp]
      [%x p=data]
      [%x-axis p=@ud]
      [%x-bin-group p=@t]
      [%x-bins p=bins]
      [%x-calendar p=calendar:sp]
      [%x-gap p=@rd]
      [%x-hover-format p=@t]
      [%y p=data]
      [%y-axis p=@ud]
      [%y-bin-group p=@t]
      [%y-bins p=bins]
      [%y-calendar p=calendar:sp]
      [%y-gap p=@rd]
      [%y-hover-format p=@t]
      [%z p=data]
      [%z-auto p=?]
      [%z-hover-format p=@t]
      [%z-max p=@rd]
      [%z-mid p=@rd]
      [%z-min p=@rd]
      [%z-smooth p=smooth-alg:sp]
      [%raw key=@t val=json]
  ==
::
::  F# Trace2DStyle.Histogram2DContour: histogram2dcontour
::
+$  histogram-2d-contour  (list histogram-2d-contour-attr)
+$  histogram-2d-contour-attr
  $%  [%auto-bin-x p=?]
      [%auto-bin-y p=?]
      [%auto-color-scale p=?]
      [%auto-contour p=?]
      [%bin-group p=@t]
      [%color-axis p=@ud]
      [%color-bar p=color-bar]
      [%color-scale p=scale]
      [%contours p=contours]
      [%custom-data p=data]
      [%hist-func p=hist-func:sp]
      [%hist-norm p=hist-norm:sp]
      [%hover-info p=(list hover-info:sp)]
      [%hover-label p=hoverlabel]
      [%hover-template p=(many @t)]
      [%hover-template-fallback p=val]
      [%ids p=data]
      [%legend p=@ud]
      [%legend-group p=@t]
      [%legend-group-title p=title]
      [%legend-rank p=@rd]
      [%legend-width p=@rd]
      [%line p=line]
      [%marker p=marker]
      [%meta p=(many val)]
      [%n-bins-x p=@ud]
      [%n-bins-y p=@ud]
      [%n-contours p=@ud]
      [%name p=@t]
      [%opacity p=@rd]
      [%reverse-scale p=?]
      [%show-legend p=?]
      [%show-scale p=?]
      [%text-font p=font]
      [%text-template p=@t]
      [%text-template-fallback p=val]
      [%ui-revision p=val]
      [%uid p=@t]
      [%visible p=visible:sp]
      [%x p=data]
      [%x-axis p=@ud]
      [%x-bin-group p=@t]
      [%x-bins p=bins]
      [%x-calendar p=calendar:sp]
      [%x-hover-format p=@t]
      [%y p=data]
      [%y-axis p=@ud]
      [%y-bin-group p=@t]
      [%y-bins p=bins]
      [%y-calendar p=calendar:sp]
      [%y-hover-format p=@t]
      [%z p=data]
      [%z-auto p=?]
      [%z-hover-format p=@t]
      [%zmax p=@rd]
      [%zmid p=@rd]
      [%zmin p=@rd]
      [%raw key=@t val=json]
  ==
::
::  F# TraceDomainStyle.Icicle: icicle
::
+$  icicle  (list icicle-attr)
+$  icicle-attr
  $%  [%branch-values p=branch-values:sp]
      [%count p=(list icicle-count:sp)]
      [%custom-data p=data]
      [%domain p=domain]
      [%hover-info p=(list hover-info:sp)]
      [%hover-label p=hoverlabel]
      [%hover-template p=(many @t)]
      [%hover-template-fallback p=val]
      [%hover-text p=(many @t)]
      [%ids p=data]
      [%inside-text-font p=font]
      [%labels p=data]
      [%leaf p=icicle-leaf]
      [%legend p=@ud]
      [%legend-group-title p=title]
      [%legend-rank p=@rd]
      [%legend-width p=@rd]
      [%level p=val]
      [%marker p=marker]
      [%max-depth p=@sd]
      [%meta p=(many val)]
      [%name p=@t]
      [%opacity p=@rd]
      [%outside-text-font p=font]
      [%parents p=data]
      [%path-bar p=pathbar]
      [%root p=icicle-root]
      [%sort p=?]
      [%text p=data]
      [%text-font p=font]
      [%text-info p=(list text-info:sp)]
      [%text-position p=text-position:sp]
      [%text-template p=(many @t)]
      [%text-template-fallback p=val]
      [%tiling p=icicle-tiling]
      [%ui-revision p=val]
      [%uid p=@t]
      [%values p=data]
      [%visible p=visible:sp]
      [%raw key=@t val=json]
  ==
::
::  F# Trace2DStyle.Image: image
::
+$  image  (list image-attr)
+$  image-attr
  $%  [%color-model p=color-model:sp]
      [%custom-data p=data]
      [%dx p=@rd]
      [%dy p=@rd]
      [%hover-info p=(list hover-info:sp)]
      [%hover-label p=hoverlabel]
      [%hover-template p=(many @t)]
      [%hover-template-fallback p=val]
      [%hover-text p=data]
      [%ids p=data]
      [%legend p=@ud]
      [%legend-group-title p=title]
      [%legend-rank p=@rd]
      [%legend-width p=@rd]
      [%meta p=(many val)]
      [%name p=@t]
      [%opacity p=@rd]
      [%source p=@t]
      [%text p=data]
      [%ui-revision p=val]
      [%uid p=@t]
      [%visible p=visible:sp]
      [%x-axis p=@ud]
      [%x0 p=val]
      [%y-axis p=@ud]
      [%y0 p=val]
      [%z p=data]
      [%z-max p=[p=@rd q=@rd r=@rd s=@rd]]
      [%z-min p=[p=@rd q=@rd r=@rd s=@rd]]
      [%z-order p=@sd]
      [%z-smooth p=smooth-alg:sp]
      [%raw key=@t val=json]
  ==
::
::  F# TraceDomainStyle.Indicator: indicator
::
+$  indicator  (list indicator-attr)
+$  indicator-attr
  $%  [%align p=indicator-alignment:sp]
      [%custom-data p=data]
      [%delta p=indicator-delta]
      [%domain p=domain]
      [%gauge p=indicator-gauge]
      [%ids p=data]
      [%legend p=@ud]
      [%legend-group-title p=title]
      [%legend-rank p=@rd]
      [%legend-width p=@rd]
      [%meta p=(many val)]
      [%mode p=(list indicator-mode:sp)]
      [%name p=@t]
      [%number p=indicator-number]
      [%title p=title]
      [%ui-revision p=val]
      [%uid p=@t]
      [%value p=@rd]
      [%visible p=visible:sp]
      [%raw key=@t val=json]
  ==
::
::  F# Trace3DStyle.IsoSurface: isosurface
::
+$  iso-surface  (list iso-surface-attr)
+$  iso-surface-attr
  $%  [%auto-color-scale p=?]
      [%c-auto p=?]
      [%c-max p=@rd]
      [%c-mid p=@rd]
      [%c-min p=@rd]
      [%caps p=caps]
      [%color-axis p=@ud]
      [%color-bar p=color-bar]
      [%color-scale p=scale]
      [%contour p=contour-style]
      [%custom-data p=data]
      [%flat-shading p=?]
      [%hover-info p=(list hover-info:sp)]
      [%hover-label p=hoverlabel]
      [%hover-template p=(many @t)]
      [%hover-template-fallback p=val]
      [%hover-text p=(many @t)]
      [%ids p=data]
      [%iso-max p=@rd]
      [%iso-min p=@rd]
      [%legend p=@ud]
      [%legend-group p=@t]
      [%legend-group-title p=title]
      [%legend-rank p=@rd]
      [%legend-width p=@rd]
      [%light-position p=light-position]
      [%lighting p=lighting]
      [%meta p=(many val)]
      [%name p=@t]
      [%opacity p=@rd]
      [%reverse-scale p=?]
      [%scene p=@ud]
      [%show-legend p=?]
      [%show-scale p=?]
      [%slices p=slices]
      [%space-frame p=spaceframe]
      [%surface p=surface-style]
      [%text p=(many @t)]
      [%ui-revision p=val]
      [%uid p=@t]
      [%value p=data]
      [%value-hover-format p=@t]
      [%visible p=visible:sp]
      [%x p=data]
      [%x-hover-format p=@t]
      [%y p=data]
      [%y-hover-format p=@t]
      [%z p=data]
      [%z-hover-format p=@t]
      [%raw key=@t val=json]
  ==
::
::  F# Trace3DStyle.Mesh3D: mesh3d
::
+$  mesh-3d  (list mesh-3d-attr)
+$  mesh-3d-attr
  $%  [%alpha-hull p=@rd]
      [%auto-color-scale p=?]
      [%c-auto p=?]
      [%c-max p=@rd]
      [%c-mid p=@rd]
      [%c-min p=@rd]
      [%color p=color]
      [%color-axis p=@ud]
      [%color-bar p=color-bar]
      [%color-scale p=scale]
      [%contour p=contour-style]
      [%custom-data p=data]
      [%delaunayaxis p=delaunayaxis:sp]
      [%face-color p=data]
      [%flat-shading p=?]
      [%hover-info p=(list hover-info:sp)]
      [%hover-template p=(many @t)]
      [%hover-template-fallback p=val]
      [%hover-text p=(many @t)]
      [%hoverlabel p=hoverlabel]
      [%i p=data]
      [%ids p=data]
      [%intensity p=data]
      [%intensity-mode p=intensity-mode:sp]
      [%j p=data]
      [%k p=data]
      [%legend p=@ud]
      [%legend-group p=@t]
      [%legend-group-title p=title]
      [%legend-rank p=@rd]
      [%legend-width p=@rd]
      [%light-position p=light-position]
      [%lighting p=lighting]
      [%meta p=(many val)]
      [%name p=@t]
      [%opacity p=@rd]
      [%reverse-scale p=?]
      [%scene p=@ud]
      [%show-legend p=?]
      [%show-scale p=?]
      [%text p=(many @t)]
      [%ui-revision p=val]
      [%uid p=@t]
      [%vertex-color p=data]
      [%visible p=visible:sp]
      [%x p=data]
      [%x-calendar p=calendar:sp]
      [%x-hover-format p=@t]
      [%y p=data]
      [%y-calendar p=calendar:sp]
      [%y-hover-format p=@t]
      [%z p=data]
      [%z-calendar p=calendar:sp]
      [%z-hover-format p=@t]
      [%raw key=@t val=json]
  ==
::
::  F# Trace2DStyle.OHLC: ohlc
::
+$  ohlc  (list ohlc-attr)
+$  ohlc-attr
  $%  [%close p=data]
      [%custom-data p=data]
      [%decreasing p=finance-marker]
      [%high p=data]
      [%hover-info p=(list hover-info:sp)]
      [%hover-label p=hoverlabel]
      [%hover-template p=(many @t)]
      [%hover-template-fallback p=val]
      [%hover-text p=(many @t)]
      [%ids p=data]
      [%increasing p=finance-marker]
      [%legend p=@ud]
      [%legend-group p=@t]
      [%legend-group-title p=title]
      [%legend-rank p=@rd]
      [%legend-width p=@rd]
      [%line p=line]
      [%low p=data]
      [%meta p=(many val)]
      [%name p=@t]
      [%opacity p=@rd]
      [%open p=data]
      [%selected-points p=val]
      [%show-legend p=?]
      [%text p=(many @t)]
      [%tick-width p=@rd]
      [%ui-revision p=val]
      [%uid p=@t]
      [%visible p=visible:sp]
      [%x p=data]
      [%x-axis p=@ud]
      [%x-calendar p=calendar:sp]
      [%x-hover-format p=@t]
      [%x-period p=val]
      [%x-period-alignment p=period-alignment:sp]
      [%x-period0 p=val]
      [%y-axis p=@ud]
      [%y-hover-format p=@t]
      [%z-order p=@sd]
      [%raw key=@t val=json]
  ==
::
::  F# TraceDomainStyle.ParallelCategories: parcats
::
+$  parallel-categories  (list parallel-categories-attr)
+$  parallel-categories-attr
  $%  [%arrangement p=category-arrangement:sp]
      [%bundle-colors p=?]
      [%counts p=(many @rd)]
      [%dimensions p=(list dimension)]
      [%domain p=domain]
      [%hover-info p=(list hover-info:sp)]
      [%hover-template p=@t]
      [%hover-template-fallback p=val]
      [%hoveron p=parallel-categories-hoveron:sp]
      [%label-font p=font]
      [%legend-group-title p=title]
      [%legend-width p=@rd]
      [%line p=line]
      [%meta p=(many val)]
      [%name p=@t]
      [%sort-paths p=sort-algorithm:sp]
      [%tick-font p=font]
      [%ui-revision p=val]
      [%uid p=@t]
      [%visible p=visible:sp]
      [%raw key=@t val=json]
  ==
::
::  F# TraceDomainStyle.ParallelCoord: parcoords
::
+$  parallel-coord  (list parallel-coord-attr)
+$  parallel-coord-attr
  $%  [%custom-data p=data]
      [%dimensions p=(list dimension)]
      [%domain p=domain]
      [%ids p=data]
      [%label-angle p=@rd]
      [%label-font p=font]
      [%label-side p=side:sp]
      [%legend p=@ud]
      [%legend-group-title p=title]
      [%legend-rank p=@rd]
      [%legend-width p=@rd]
      [%line p=line]
      [%meta p=(many val)]
      [%name p=@t]
      [%range-font p=font]
      [%tick-font p=font]
      [%ui-revision p=val]
      [%uid p=@t]
      [%unselected p=trace-selection]
      [%visible p=visible:sp]
      [%raw key=@t val=json]
  ==
::
::  F# TraceDomainStyle.Pie: pie
::
+$  pie  (list pie-attr)
+$  pie-attr
  $%  [%auto-margin p=?]
      [%custom-data p=data]
      [%d-label p=@rd]
      [%direction p=direction:sp]
      [%domain p=domain]
      [%hole p=@rd]
      [%hover-info p=(list hover-info:sp)]
      [%hover-label p=hoverlabel]
      [%hover-template p=(many @t)]
      [%hover-template-fallback p=val]
      [%hover-text p=(many @t)]
      [%ids p=data]
      [%inside-text-font p=font]
      [%inside-text-orientation p=inside-text-orientation:sp]
      [%label0 p=@rd]
      [%labels p=data]
      [%legend p=@ud]
      [%legend-group p=@t]
      [%legend-group-title p=title]
      [%legend-rank p=(many @rd)]
      [%legend-width p=@rd]
      [%marker p=marker]
      [%meta p=(many val)]
      [%name p=@t]
      [%opacity p=@rd]
      [%outside-text-font p=font]
      [%pull p=(many @rd)]
      [%rotation p=@rd]
      [%scale-group p=@t]
      [%show-legend p=(many ?)]
      [%sort p=?]
      [%text p=data]
      [%text-font p=font]
      [%text-info p=(list text-info:sp)]
      [%text-position p=(many text-position:sp)]
      [%text-template p=(many @t)]
      [%text-template-fallback p=val]
      [%title p=title]
      [%ui-revision p=val]
      [%uid p=@t]
      [%values p=data]
      [%visible p=visible:sp]
      [%raw key=@t val=json]
  ==
::
::  schema only: quiver
::
+$  quiver  (list quiver-attr)
+$  quiver-attr
  $%  [%anchor p=quiver-anchor:sp]
      [%arrow-ref p=quiver-arrow-ref:sp]
      [%custom-data p=data]
      [%dx p=@rd]
      [%dy p=@rd]
      [%hover-info p=(list hover-info:sp)]
      [%hover-label p=hoverlabel]
      [%hover-template p=(many @t)]
      [%ids p=data]
      [%legend p=@ud]
      [%legend-group p=@t]
      [%legend-group-title p=title]
      [%legend-rank p=@rd]
      [%legend-width p=@rd]
      [%length-factor p=@rd]
      [%length-mode p=quiver-length-mode:sp]
      [%marker p=marker]
      [%meta p=(many val)]
      [%name p=@t]
      [%opacity p=@rd]
      [%selected p=trace-selection]
      [%selected-points p=val]
      [%show-legend p=?]
      [%text p=(many @t)]
      [%text-font p=font]
      [%text-position p=(many text-position:sp)]
      [%u p=data]
      [%u-hover-format p=@t]
      [%ui-revision p=val]
      [%uid p=@t]
      [%unselected p=trace-selection]
      [%v p=data]
      [%v-hover-format p=@t]
      [%visible p=visible:sp]
      [%x p=data]
      [%x-axis p=@ud]
      [%x-hover-format p=@t]
      [%x0 p=val]
      [%y p=data]
      [%y-axis p=@ud]
      [%y-hover-format p=@t]
      [%y0 p=val]
      [%raw key=@t val=json]
  ==
::
::  F# TraceDomainStyle.Sankey: sankey
::
+$  sankey  (list sankey-attr)
+$  sankey-attr
  $%  [%arrangement p=category-arrangement:sp]
      [%custom-data p=data]
      [%direction p=sankey-direction:sp]
      [%domain p=domain]
      [%hover-info p=(list hover-info:sp)]
      [%hover-label p=hoverlabel]
      [%ids p=data]
      [%legend p=@ud]
      [%legend-group-title p=title]
      [%legend-rank p=@rd]
      [%legend-width p=@rd]
      [%link p=sankey-links]
      [%meta p=(many val)]
      [%name p=@t]
      [%node p=sankey-nodes]
      [%orientation p=orientation:sp]
      [%selected-points p=val]
      [%text-font p=font]
      [%ui-revision p=val]
      [%uid p=@t]
      [%value-format p=@t]
      [%value-suffix p=@t]
      [%visible p=visible:sp]
      [%raw key=@t val=json]
  ==
::
::  F# Trace2DStyle.Scatter: scatter
::
+$  scatter  (list scatter-attr)
+$  scatter-attr
  $%  [%alignment-group p=@t]
      [%clip-on-axis p=?]
      [%connect-gaps p=?]
      [%custom-data p=data]
      [%dx p=@rd]
      [%dy p=@rd]
      [%fill p=fill:sp]
      [%fill-color p=color]
      [%fill-gradient p=fill-gradient]
      [%fill-pattern p=pattern]
      [%group-norm p=group-norm:sp]
      [%hover-info p=(list hover-info:sp)]
      [%hover-label p=hoverlabel]
      [%hover-on p=(list hover-on:sp)]
      [%hover-template p=(many @t)]
      [%hover-template-fallback p=val]
      [%hover-text p=(many @t)]
      [%ids p=data]
      [%legend p=@ud]
      [%legend-group p=@t]
      [%legend-group-title p=title]
      [%legend-rank p=@rd]
      [%legend-width p=@rd]
      [%line p=line]
      [%marker p=marker]
      [%meta p=(many val)]
      [%mode p=(list mode:sp)]
      [%name p=@t]
      [%offset-group p=@t]
      [%opacity p=@rd]
      [%orientation p=orientation:sp]
      [%selected p=trace-selection]
      [%selected-points p=val]
      [%show-legend p=?]
      [%stack-gaps p=stack-gaps:sp]
      [%stack-group p=@t]
      [%text p=(many @t)]
      [%text-font p=font]
      [%text-position p=(many text-position:sp)]
      [%text-template p=(many @t)]
      [%text-template-fallback p=val]
      [%ui-revision p=val]
      [%uid p=@t]
      [%unselected p=trace-selection]
      [%visible p=visible:sp]
      [%x p=data]
      [%x-axis p=@ud]
      [%x-calendar p=calendar:sp]
      [%x-error p=error]
      [%x-hover-format p=@t]
      [%x-period p=val]
      [%x-period-alignment p=period-alignment:sp]
      [%x-period0 p=val]
      [%x0 p=val]
      [%y p=data]
      [%y-axis p=@ud]
      [%y-calendar p=calendar:sp]
      [%y-error p=error]
      [%y-hover-format p=@t]
      [%y-period p=val]
      [%y-period-alignment p=period-alignment:sp]
      [%y-period0 p=val]
      [%y0 p=val]
      [%z-order p=@sd]
      [%raw key=@t val=json]
  ==
::
::  F# Trace3DStyle.Scatter3D: scatter3d
::
+$  scatter-3d  (list scatter-3d-attr)
+$  scatter-3d-attr
  $%  [%connect-gaps p=?]
      [%custom-data p=data]
      [%hover-info p=(list hover-info:sp)]
      [%hover-template p=(many @t)]
      [%hover-template-fallback p=val]
      [%hover-text p=(many @t)]
      [%hoverlabel p=hoverlabel]
      [%ids p=data]
      [%legend p=@ud]
      [%legend-group p=@t]
      [%legend-group-title p=title]
      [%legend-rank p=@rd]
      [%legend-width p=@rd]
      [%line p=line]
      [%marker p=marker]
      [%meta p=(many val)]
      [%mode p=(list mode:sp)]
      [%name p=@t]
      [%opacity p=@rd]
      [%projection p=projection]
      [%scene p=@ud]
      [%show-legend p=?]
      [%surface-color p=color]
      [%surfaceaxis p=surface-axis:sp]
      [%text p=(many @t)]
      [%text-font p=font]
      [%text-position p=(many text-position:sp)]
      [%text-template p=(many @t)]
      [%text-template-fallback p=val]
      [%ui-revision p=val]
      [%uid p=@t]
      [%visible p=visible:sp]
      [%x p=data]
      [%x-calendar p=calendar:sp]
      [%x-error p=error]
      [%x-hover-format p=@t]
      [%y p=data]
      [%y-calendar p=calendar:sp]
      [%y-error p=error]
      [%y-hover-format p=@t]
      [%z p=data]
      [%z-calendar p=calendar:sp]
      [%z-error p=error]
      [%z-hover-format p=@t]
      [%raw key=@t val=json]
  ==
::
::  F# TraceCarpetStyle.ScatterCarpet: scattercarpet
::
+$  scatter-carpet  (list scatter-carpet-attr)
+$  scatter-carpet-attr
  $%  [%a p=data]
      [%b p=data]
      [%carpet p=@t]
      [%connect-gaps p=?]
      [%custom-data p=data]
      [%fill p=fill:sp]
      [%fill-color p=color]
      [%hover-info p=(list hover-info:sp)]
      [%hover-label p=hoverlabel]
      [%hover-on p=(list hover-on:sp)]
      [%hover-template p=(many @t)]
      [%hover-template-fallback p=val]
      [%hover-text p=(many @t)]
      [%ids p=data]
      [%legend p=@ud]
      [%legend-group p=@t]
      [%legend-group-title p=title]
      [%legend-rank p=@rd]
      [%legend-width p=@rd]
      [%line p=line]
      [%marker p=marker]
      [%meta p=(many val)]
      [%mode p=(list mode:sp)]
      [%name p=@t]
      [%opacity p=@rd]
      [%selected p=trace-selection]
      [%selected-points p=val]
      [%show-legend p=?]
      [%text p=(many @t)]
      [%text-font p=font]
      [%text-position p=(many text-position:sp)]
      [%text-template p=(many @t)]
      [%text-template-fallback p=val]
      [%ui-revision p=val]
      [%uid p=@t]
      [%unselected p=trace-selection]
      [%visible p=visible:sp]
      [%x-axis p=@ud]
      [%y-axis p=@ud]
      [%z-order p=@sd]
      [%raw key=@t val=json]
  ==
::
::  F# TraceGeoStyle.ScatterGeo: scattergeo
::
+$  scatter-geo  (list scatter-geo-attr)
+$  scatter-geo-attr
  $%  [%connect-gaps p=?]
      [%custom-data p=data]
      [%feature-id-key p=@t]
      [%fill p=fill:sp]
      [%fill-color p=color]
      [%geo p=@ud]
      [%geo-json p=json]
      [%hover-info p=(list hover-info:sp)]
      [%hover-label p=hoverlabel]
      [%hover-template p=(many @t)]
      [%hover-template-fallback p=val]
      [%hover-text p=(many @t)]
      [%ids p=data]
      [%lat p=data]
      [%legend p=@ud]
      [%legend-group p=@t]
      [%legend-group-title p=title]
      [%legend-rank p=@rd]
      [%legend-width p=@rd]
      [%line p=line]
      [%location-mode p=location-format:sp]
      [%locations p=data]
      [%lon p=data]
      [%marker p=marker]
      [%meta p=(many val)]
      [%mode p=(list mode:sp)]
      [%name p=@t]
      [%opacity p=@rd]
      [%selected p=trace-selection]
      [%selected-points p=val]
      [%show-legend p=?]
      [%text p=(many @t)]
      [%text-font p=font]
      [%text-position p=(many text-position:sp)]
      [%text-template p=(many @t)]
      [%text-template-fallback p=val]
      [%ui-revision p=val]
      [%uid p=@t]
      [%unselected p=trace-selection]
      [%visible p=visible:sp]
      [%raw key=@t val=json]
  ==
::
::  F# Trace2DStyle.Scatter: scattergl
::
+$  scatter-gl  (list scatter-gl-attr)
+$  scatter-gl-attr
  $%  [%connect-gaps p=?]
      [%custom-data p=data]
      [%dx p=@rd]
      [%dy p=@rd]
      [%fill p=fill:sp]
      [%fill-color p=color]
      [%hover-info p=(list hover-info:sp)]
      [%hover-label p=hoverlabel]
      [%hover-template p=(many @t)]
      [%hover-template-fallback p=val]
      [%hover-text p=(many @t)]
      [%ids p=data]
      [%legend p=@ud]
      [%legend-group p=@t]
      [%legend-group-title p=title]
      [%legend-rank p=@rd]
      [%legend-width p=@rd]
      [%line p=line]
      [%marker p=marker]
      [%meta p=(many val)]
      [%mode p=(list mode:sp)]
      [%name p=@t]
      [%opacity p=@rd]
      [%selected p=trace-selection]
      [%selected-points p=val]
      [%show-legend p=?]
      [%text p=(many @t)]
      [%text-font p=font]
      [%text-position p=(many text-position:sp)]
      [%text-template p=(many @t)]
      [%text-template-fallback p=val]
      [%ui-revision p=val]
      [%uid p=@t]
      [%unselected p=trace-selection]
      [%visible p=visible:sp]
      [%x p=data]
      [%x-axis p=@ud]
      [%x-calendar p=calendar:sp]
      [%x-error p=error]
      [%x-hover-format p=@t]
      [%x-period p=val]
      [%x-period-alignment p=period-alignment:sp]
      [%x-period0 p=val]
      [%x0 p=val]
      [%y p=data]
      [%y-axis p=@ud]
      [%y-calendar p=calendar:sp]
      [%y-error p=error]
      [%y-hover-format p=@t]
      [%y-period p=val]
      [%y-period-alignment p=period-alignment:sp]
      [%y-period0 p=val]
      [%y0 p=val]
      [%raw key=@t val=json]
  ==
::
::  F# TraceMapboxStyle.ScatterMapbox: scattermap
::
+$  scatter-map  (list scatter-map-attr)
+$  scatter-map-attr
  $%  [%below p=@t]
      [%cluster p=tile-map-cluster]
      [%connect-gaps p=?]
      [%custom-data p=data]
      [%fill p=fill:sp]
      [%fill-color p=color]
      [%hover-info p=(list hover-info:sp)]
      [%hover-label p=hoverlabel]
      [%hover-template p=(many @t)]
      [%hover-template-fallback p=val]
      [%hover-text p=(many @t)]
      [%ids p=data]
      [%lat p=data]
      [%legend p=@ud]
      [%legend-group p=@t]
      [%legend-group-title p=title]
      [%legend-rank p=@rd]
      [%legend-width p=@rd]
      [%line p=line]
      [%lon p=data]
      [%marker p=marker]
      [%meta p=(many val)]
      [%mode p=(list mode:sp)]
      [%name p=@t]
      [%opacity p=@rd]
      [%selected p=trace-selection]
      [%selected-points p=val]
      [%show-legend p=?]
      [%sub-plot p=@ud]
      [%text p=(many @t)]
      [%text-font p=font]
      [%text-position p=text-position:sp]
      [%text-template p=(many @t)]
      [%text-template-fallback p=val]
      [%ui-revision p=val]
      [%uid p=@t]
      [%unselected p=trace-selection]
      [%visible p=visible:sp]
      [%raw key=@t val=json]
  ==
::
::  F# TracePolarStyle.ScatterPolar: scatterpolar
::
+$  scatter-polar  (list scatter-polar-attr)
+$  scatter-polar-attr
  $%  [%clip-on-axis p=?]
      [%connect-gaps p=?]
      [%custom-data p=data]
      [%d-theta p=@rd]
      [%dr p=@rd]
      [%fill p=fill:sp]
      [%fill-color p=color]
      [%hover-info p=(list hover-info:sp)]
      [%hover-label p=hoverlabel]
      [%hover-on p=(list scatter-polar-hover-on:sp)]
      [%hover-template p=(many @t)]
      [%hover-template-fallback p=val]
      [%hover-text p=(many @t)]
      [%ids p=data]
      [%legend p=@ud]
      [%legend-group p=@t]
      [%legend-group-title p=title]
      [%legend-rank p=@rd]
      [%legend-width p=@rd]
      [%line p=line]
      [%marker p=marker]
      [%meta p=(many val)]
      [%mode p=(list mode:sp)]
      [%name p=@t]
      [%opacity p=@rd]
      [%r p=data]
      [%r0 p=val]
      [%selected p=trace-selection]
      [%selected-points p=val]
      [%show-legend p=?]
      [%subplot p=@ud]
      [%text p=(many @t)]
      [%text-font p=font]
      [%text-position p=(many text-position:sp)]
      [%text-template p=(many @t)]
      [%text-template-fallback p=val]
      [%theta p=data]
      [%theta-unit p=angular-unit:sp]
      [%theta0 p=val]
      [%ui-revision p=val]
      [%uid p=@t]
      [%unselected p=trace-selection]
      [%visible p=visible:sp]
      [%raw key=@t val=json]
  ==
::
::  F# TracePolarStyle.ScatterPolar: scatterpolargl
::
+$  scatter-polar-gl  (list scatter-polar-gl-attr)
+$  scatter-polar-gl-attr
  $%  [%connect-gaps p=?]
      [%custom-data p=data]
      [%d-theta p=@rd]
      [%dr p=@rd]
      [%fill p=fill:sp]
      [%fill-color p=color]
      [%hover-info p=(list hover-info:sp)]
      [%hover-label p=hoverlabel]
      [%hover-template p=(many @t)]
      [%hover-template-fallback p=val]
      [%hover-text p=(many @t)]
      [%ids p=data]
      [%legend p=@ud]
      [%legend-group p=@t]
      [%legend-group-title p=title]
      [%legend-rank p=@rd]
      [%legend-width p=@rd]
      [%line p=line]
      [%marker p=marker]
      [%meta p=(many val)]
      [%mode p=(list mode:sp)]
      [%name p=@t]
      [%opacity p=@rd]
      [%r p=data]
      [%r0 p=val]
      [%selected p=trace-selection]
      [%selected-points p=val]
      [%show-legend p=?]
      [%subplot p=@ud]
      [%text p=(many @t)]
      [%text-font p=font]
      [%text-position p=(many text-position:sp)]
      [%text-template p=(many @t)]
      [%text-template-fallback p=val]
      [%theta p=data]
      [%theta-unit p=angular-unit:sp]
      [%theta0 p=val]
      [%ui-revision p=val]
      [%uid p=@t]
      [%unselected p=trace-selection]
      [%visible p=visible:sp]
      [%raw key=@t val=json]
  ==
::
::  F# TraceSmithStyle.ScatterSmith: scattersmith
::
+$  scatter-smith  (list scatter-smith-attr)
+$  scatter-smith-attr
  $%  [%clip-on-axis p=?]
      [%connect-gaps p=?]
      [%custom-data p=data]
      [%fill p=fill:sp]
      [%fill-color p=color]
      [%hover-info p=(list hover-info:sp)]
      [%hover-label p=hoverlabel]
      [%hover-on p=(list hover-on:sp)]
      [%hover-template p=(many @t)]
      [%hover-template-fallback p=val]
      [%hover-text p=(many @t)]
      [%ids p=data]
      [%imag p=data]
      [%legend p=@ud]
      [%legend-group p=@t]
      [%legend-group-title p=title]
      [%legend-rank p=@rd]
      [%legend-width p=@rd]
      [%line p=line]
      [%marker p=marker]
      [%meta p=(many val)]
      [%mode p=(list mode:sp)]
      [%name p=@t]
      [%opacity p=@rd]
      [%real p=data]
      [%selected p=trace-selection]
      [%selected-points p=val]
      [%show-legend p=?]
      [%subplot p=@ud]
      [%text p=(many @t)]
      [%text-font p=font]
      [%text-position p=(many text-position:sp)]
      [%text-template p=(many @t)]
      [%text-template-fallback p=val]
      [%ui-revision p=val]
      [%uid p=@t]
      [%unselected p=trace-selection]
      [%visible p=visible:sp]
      [%raw key=@t val=json]
  ==
::
::  F# TraceTernaryStyle.ScatterTernary: scatterternary
::
+$  scatter-ternary  (list scatter-ternary-attr)
+$  scatter-ternary-attr
  $%  [%a p=data]
      [%b p=data]
      [%c p=data]
      [%clip-on-axis p=?]
      [%connect-gaps p=?]
      [%custom-data p=data]
      [%fill p=fill:sp]
      [%fill-color p=color]
      [%hover-info p=(list hover-info:sp)]
      [%hover-label p=hoverlabel]
      [%hover-on p=(list hover-on:sp)]
      [%hover-template p=(many @t)]
      [%hover-template-fallback p=val]
      [%hover-text p=(many @t)]
      [%ids p=data]
      [%legend p=@ud]
      [%legend-group p=@t]
      [%legend-group-title p=title]
      [%legend-rank p=@rd]
      [%legend-width p=@rd]
      [%line p=line]
      [%marker p=marker]
      [%meta p=(many val)]
      [%mode p=(list mode:sp)]
      [%name p=@t]
      [%opacity p=@rd]
      [%selected p=trace-selection]
      [%selected-points p=val]
      [%show-legend p=?]
      [%sub-plot p=@ud]
      [%sum p=@rd]
      [%text p=(many @t)]
      [%text-font p=font]
      [%text-position p=(many text-position:sp)]
      [%text-template p=(many @t)]
      [%text-template-fallback p=val]
      [%ui-revision p=val]
      [%uid p=@t]
      [%unselected p=trace-selection]
      [%visible p=visible:sp]
      [%raw key=@t val=json]
  ==
::
::  F# Trace2DStyle.Splom: splom
::
+$  splom  (list splom-attr)
+$  splom-attr
  $%  [%custom-data p=data]
      [%diagonal p=splom-diagonal]
      [%dimensions p=(list dimension)]
      [%hover-info p=(list hover-info:sp)]
      [%hover-label p=hoverlabel]
      [%hover-template p=(many @t)]
      [%hover-template-fallback p=val]
      [%hover-text p=(many @t)]
      [%ids p=data]
      [%legend p=@ud]
      [%legend-group p=@t]
      [%legend-group-title p=title]
      [%legend-rank p=@rd]
      [%legend-width p=@rd]
      [%marker p=marker]
      [%meta p=(many val)]
      [%name p=@t]
      [%opacity p=@rd]
      [%selected p=trace-selection]
      [%selected-points p=val]
      [%show-legend p=?]
      [%show-lower-half p=?]
      [%show-upper-half p=?]
      [%text p=(many @t)]
      [%ui-revision p=val]
      [%uid p=@t]
      [%unselected p=trace-selection]
      [%visible p=visible:sp]
      [%x-axes p=(list @ud)]
      [%x-hover-format p=@t]
      [%y-axes p=(list @ud)]
      [%y-hover-format p=@t]
      [%raw key=@t val=json]
  ==
::
::  F# Trace3DStyle.StreamTube: streamtube
::
+$  stream-tube  (list stream-tube-attr)
+$  stream-tube-attr
  $%  [%auto-color-scale p=?]
      [%c-auto p=?]
      [%c-max p=@rd]
      [%c-mid p=@rd]
      [%c-min p=@rd]
      [%color-axis p=@ud]
      [%color-bar p=color-bar]
      [%color-scale p=scale]
      [%custom-data p=data]
      [%hover-info p=(list hover-info:sp)]
      [%hover-label p=hoverlabel]
      [%hover-template p=(many @t)]
      [%hover-template-fallback p=val]
      [%hover-text p=@t]
      [%ids p=data]
      [%legend p=@ud]
      [%legend-group p=@t]
      [%legend-group-title p=title]
      [%legend-rank p=@rd]
      [%legend-width p=@rd]
      [%light-position p=light-position]
      [%lighting p=lighting]
      [%max-displayed p=@ud]
      [%meta p=(many val)]
      [%name p=@t]
      [%opacity p=@rd]
      [%reverse-scale p=?]
      [%scene p=@ud]
      [%show-legend p=?]
      [%show-scale p=?]
      [%size-ref p=@rd]
      [%starts p=stream-tube-starts]
      [%text p=@t]
      [%u p=data]
      [%u-hover-format p=@t]
      [%ui-revision p=val]
      [%uid p=@t]
      [%v p=data]
      [%v-hover-format p=@t]
      [%visible p=visible:sp]
      [%w p=data]
      [%w-hover-format p=@t]
      [%x p=data]
      [%x-hover-format p=@t]
      [%y p=data]
      [%y-hover-format p=@t]
      [%z p=data]
      [%z-hover-format p=@t]
      [%raw key=@t val=json]
  ==
::
::  F# TraceDomainStyle.Sunburst: sunburst
::
+$  sunburst  (list sunburst-attr)
+$  sunburst-attr
  $%  [%branch-values p=branch-values:sp]
      [%count p=(list sunburst-count:sp)]
      [%custom-data p=data]
      [%domain p=domain]
      [%hover-info p=(list hover-info:sp)]
      [%hover-label p=hoverlabel]
      [%hover-template p=(many @t)]
      [%hover-template-fallback p=val]
      [%hover-text p=(many @t)]
      [%ids p=data]
      [%inside-text-font p=font]
      [%inside-text-orientation p=inside-text-orientation:sp]
      [%labels p=data]
      [%leaf p=sunburst-leaf]
      [%legend p=@ud]
      [%legend-group-title p=title]
      [%legend-rank p=@rd]
      [%legend-width p=@rd]
      [%level p=val]
      [%marker p=marker]
      [%max-depth p=@sd]
      [%meta p=(many val)]
      [%name p=@t]
      [%opacity p=@rd]
      [%outside-text-font p=font]
      [%parents p=data]
      [%root p=sunburst-root]
      [%rotation p=@rd]
      [%sort p=?]
      [%text p=data]
      [%text-font p=font]
      [%text-info p=(list text-info:sp)]
      [%text-template p=(many @t)]
      [%text-template-fallback p=val]
      [%ui-revision p=val]
      [%uid p=@t]
      [%values p=data]
      [%visible p=visible:sp]
      [%raw key=@t val=json]
  ==
::
::  F# Trace3DStyle.Surface: surface
::
+$  surface  (list surface-attr)
+$  surface-attr
  $%  [%auto-color-scale p=?]
      [%c-auto p=?]
      [%c-max p=@rd]
      [%c-mid p=@rd]
      [%c-min p=@rd]
      [%color-axis p=@ud]
      [%color-bar p=color-bar]
      [%color-scale p=scale]
      [%connect-gaps p=?]
      [%contours p=contours]
      [%custom-data p=data]
      [%hide-surface p=?]
      [%hover-info p=(list hover-info:sp)]
      [%hover-template p=(many @t)]
      [%hover-template-fallback p=val]
      [%hover-text p=(many @t)]
      [%hoverlabel p=hoverlabel]
      [%ids p=data]
      [%legend p=@ud]
      [%legend-group p=@t]
      [%legend-group-title p=title]
      [%legend-rank p=@rd]
      [%legend-width p=@rd]
      [%light-position p=light-position]
      [%lighting p=lighting]
      [%meta p=(many val)]
      [%name p=@t]
      [%opacity p=@rd]
      [%opacity-scale p=val]
      [%reverse-scale p=?]
      [%scene p=@ud]
      [%show-legend p=?]
      [%show-scale p=?]
      [%surface-color p=data]
      [%text p=(many @t)]
      [%ui-revision p=val]
      [%uid p=@t]
      [%visible p=visible:sp]
      [%x p=data]
      [%x-calendar p=calendar:sp]
      [%x-hover-format p=@t]
      [%y p=data]
      [%y-calendar p=calendar:sp]
      [%y-hover-format p=@t]
      [%z p=data]
      [%z-calendar p=calendar:sp]
      [%z-hover-format p=@t]
      [%raw key=@t val=json]
  ==
::
::  F# TraceDomainStyle.Table: table
::
+$  table  (list table-attr)
+$  table-attr
  $%  [%cells p=table-cells]
      [%column-order p=data]
      [%column-width p=(many @rd)]
      [%custom-data p=data]
      [%domain p=domain]
      [%header p=header]
      [%hover-info p=(list hover-info:sp)]
      [%hover-label p=hoverlabel]
      [%ids p=data]
      [%legend p=@ud]
      [%legend-group-title p=title]
      [%legend-rank p=@rd]
      [%legend-width p=@rd]
      [%meta p=(many val)]
      [%name p=@t]
      [%ui-revision p=val]
      [%uid p=@t]
      [%visible p=visible:sp]
      [%raw key=@t val=json]
  ==
::
::  F# TraceDomainStyle.Treemap: treemap
::
+$  treemap  (list treemap-attr)
+$  treemap-attr
  $%  [%branch-values p=branch-values:sp]
      [%count p=(list treemap-count:sp)]
      [%custom-data p=data]
      [%domain p=domain]
      [%hover-info p=(list hover-info:sp)]
      [%hover-label p=hoverlabel]
      [%hover-template p=(many @t)]
      [%hover-template-fallback p=val]
      [%hover-text p=(many @t)]
      [%ids p=data]
      [%inside-text-font p=font]
      [%labels p=data]
      [%legend p=@ud]
      [%legend-group-title p=title]
      [%legend-rank p=@rd]
      [%legend-width p=@rd]
      [%level p=val]
      [%marker p=marker]
      [%max-depth p=@sd]
      [%meta p=(many val)]
      [%name p=@t]
      [%opacity p=@rd]
      [%outside-text-font p=font]
      [%parents p=data]
      [%path-bar p=pathbar]
      [%root p=root]
      [%sort p=?]
      [%text p=data]
      [%text-font p=font]
      [%text-info p=(list text-info:sp)]
      [%text-position p=text-position:sp]
      [%text-template p=(many @t)]
      [%text-template-fallback p=val]
      [%tiling p=treemap-tiling]
      [%ui-revision p=val]
      [%uid p=@t]
      [%values p=data]
      [%visible p=visible:sp]
      [%raw key=@t val=json]
  ==
::
::  F# Trace2DStyle.Violin: violin
::
+$  violin  (list violin-attr)
+$  violin-attr
  $%  [%alignment-group p=@t]
      [%band-width p=@rd]
      [%box p=box]
      [%custom-data p=data]
      [%fill-color p=color]
      [%hover-info p=(list hover-info:sp)]
      [%hover-label p=hoverlabel]
      [%hover-on p=(list hover-on:sp)]
      [%hover-template p=(many @t)]
      [%hover-template-fallback p=val]
      [%hover-text p=(many @t)]
      [%ids p=data]
      [%jitter p=@rd]
      [%legend p=@ud]
      [%legend-group p=@t]
      [%legend-group-title p=title]
      [%legend-rank p=@rd]
      [%legend-width p=@rd]
      [%line p=line]
      [%marker p=marker]
      [%mean-line p=mean-line]
      [%meta p=(many val)]
      [%name p=@t]
      [%offset-group p=@t]
      [%opacity p=@rd]
      [%orientation p=orientation:sp]
      [%point-pos p=@rd]
      [%points p=jitter-points:sp]
      [%quartile-method p=violin-quartile-method:sp]
      [%scale-group p=@t]
      [%scale-mode p=scale-mode:sp]
      [%selected p=trace-selection]
      [%selected-points p=val]
      [%show-legend p=?]
      [%side p=violin-side:sp]
      [%span p=[p=val q=val]]
      [%span-mode p=span-mode:sp]
      [%text p=(many @t)]
      [%ui-revision p=val]
      [%uid p=@t]
      [%unselected p=trace-selection]
      [%visible p=visible:sp]
      [%width p=@rd]
      [%x p=data]
      [%x-axis p=@ud]
      [%x-hover-format p=@t]
      [%x0 p=val]
      [%y p=data]
      [%y-axis p=@ud]
      [%y-hover-format p=@t]
      [%y0 p=val]
      [%z-order p=@sd]
      [%raw key=@t val=json]
  ==
::
::  F# Trace3DStyle.Volume: volume
::
+$  volume  (list volume-attr)
+$  volume-attr
  $%  [%auto-color-scale p=?]
      [%c-auto p=?]
      [%c-max p=@rd]
      [%c-mid p=@rd]
      [%c-min p=@rd]
      [%caps p=caps]
      [%color-axis p=@ud]
      [%color-bar p=color-bar]
      [%color-scale p=scale]
      [%contour p=contour-style]
      [%custom-data p=data]
      [%flat-shading p=?]
      [%hover-info p=(list hover-info:sp)]
      [%hover-label p=hoverlabel]
      [%hover-template p=(many @t)]
      [%hover-template-fallback p=val]
      [%hover-text p=(many @t)]
      [%ids p=data]
      [%iso-max p=@rd]
      [%iso-min p=@rd]
      [%legend p=@ud]
      [%legend-group p=@t]
      [%legend-group-title p=title]
      [%legend-rank p=@rd]
      [%legend-width p=@rd]
      [%light-position p=light-position]
      [%lighting p=lighting]
      [%meta p=(many val)]
      [%name p=@t]
      [%opacity p=@rd]
      [%opacity-scale p=val]
      [%reverse-scale p=?]
      [%scene p=@ud]
      [%show-legend p=?]
      [%show-scale p=?]
      [%slices p=slices]
      [%space-frame p=spaceframe]
      [%surface p=surface-style]
      [%text p=(many @t)]
      [%ui-revision p=val]
      [%uid p=@t]
      [%value p=data]
      [%value-hover-format p=@t]
      [%visible p=visible:sp]
      [%x p=data]
      [%x-hover-format p=@t]
      [%y p=data]
      [%y-hover-format p=@t]
      [%z p=data]
      [%z-hover-format p=@t]
      [%raw key=@t val=json]
  ==
::
::  F# Trace2DStyle.Waterfall: waterfall
::
+$  waterfall  (list waterfall-attr)
+$  waterfall-attr
  $%  [%alignment-group p=@t]
      [%base p=@rd]
      [%clip-on-axis p=?]
      [%connector p=waterfall-connector]
      [%constraintext p=constrain-text:sp]
      [%custom-data p=data]
      [%decreasing p=finance-marker]
      [%dx p=@rd]
      [%dy p=@rd]
      [%hover-info p=(list hover-info:sp)]
      [%hover-label p=hoverlabel]
      [%hover-template p=(many @t)]
      [%hover-template-fallback p=val]
      [%hover-text p=(many @t)]
      [%ids p=data]
      [%increasing p=finance-marker]
      [%inside-text-anchor p=inside-text-anchor:sp]
      [%inside-text-font p=font]
      [%legend p=@ud]
      [%legend-group p=@t]
      [%legend-group-title p=title]
      [%legend-rank p=@rd]
      [%legend-width p=@rd]
      [%measure p=data]
      [%meta p=(many val)]
      [%name p=@t]
      [%offset p=(many @rd)]
      [%offset-group p=@t]
      [%opacity p=@rd]
      [%orientation p=orientation:sp]
      [%outside-text-font p=font]
      [%selected-points p=val]
      [%show-legend p=?]
      [%text p=(many @t)]
      [%text-angle p=@rd]
      [%text-font p=font]
      [%text-info p=(list text-info:sp)]
      [%text-position p=(many text-position:sp)]
      [%text-template p=(many @t)]
      [%text-template-fallback p=val]
      [%totals p=finance-marker]
      [%ui-revision p=val]
      [%uid p=@t]
      [%visible p=visible:sp]
      [%width p=(many @rd)]
      [%x p=data]
      [%x-axis p=@ud]
      [%x-hover-format p=@t]
      [%x-period p=val]
      [%x-period-alignment p=period-alignment:sp]
      [%x-period0 p=val]
      [%x0 p=val]
      [%y p=data]
      [%y-axis p=@ud]
      [%y-hover-format p=@t]
      [%y-period p=val]
      [%y-period-alignment p=period-alignment:sp]
      [%y-period0 p=val]
      [%y0 p=val]
      [%z-order p=@sd]
      [%raw key=@t val=json]
  ==
::
+|  %objects
::
::  F# ActiveSelection: layout.activeselection
::
+$  active-selection  (list active-selection-attr)
+$  active-selection-attr
  $%  [%fill-color p=color]
      [%opacity p=@rd]
      [%raw key=@t val=json]
  ==
::
::  F# ActiveShape: layout.activeshape
::
+$  active-shape  (list active-shape-attr)
+$  active-shape-attr
  $%  [%fill-color p=color]
      [%opacity p=@rd]
      [%raw key=@t val=json]
  ==
::
::  F# AngularAxis: layout.polar.angularaxis
::
+$  angular-axis  (list angular-axis-attr)
+$  angular-axis-attr
  $%  [%auto-type-numbers p=auto-type-numbers:sp]
      [%axis-type p=axis-type:sp]
      [%category-array p=data]
      [%category-order p=category-order:sp]
      [%color p=color]
      [%d-tick p=val]
      [%direction p=direction:sp]
      [%exponent-format p=exponent-format:sp]
      [%grid-color p=color]
      [%grid-dash p=@t]
      [%grid-width p=@rd]
      [%hover-format p=@t]
      [%label-alias p=val]
      [%layer p=layer:sp]
      [%line-color p=color]
      [%line-width p=@rd]
      [%min-exponent p=@rd]
      [%minor-log-labels p=angular-axis-minor-log-labels:sp]
      [%n-ticks p=@ud]
      [%period p=@rd]
      [%rotation p=@rd]
      [%separate-thousands p=?]
      [%show-exponent p=show-exponent:sp]
      [%show-grid p=?]
      [%show-line p=?]
      [%show-tick-labels p=?]
      [%show-tick-prefix p=show-tick-option:sp]
      [%show-tick-suffix p=show-tick-option:sp]
      [%theta-unit p=angular-unit:sp]
      [%tick-angle p=@rd]
      [%tick-color p=color]
      [%tick-font p=font]
      [%tick-format p=@t]
      [%tick-format-stops p=(list tick-format-stop)]
      [%tick-label-step p=@ud]
      [%tick-len p=@rd]
      [%tick-mode p=tick-mode:sp]
      [%tick-prefix p=@t]
      [%tick-suffix p=@t]
      [%tick-text p=data]
      [%tick-vals p=data]
      [%tick-width p=@rd]
      [%tick0 p=val]
      [%ticks p=tick-options:sp]
      [%ui-revision p=val]
      [%visible p=?]
      [%raw key=@t val=json]
  ==
::
::  F# Annotation: layout.annotations[] and 1 more
::
+$  annotation  (list annotation-attr)
+$  annotation-attr
  $%  [%align p=annotation-alignment:sp]
      [%arrow-color p=color]
      [%arrow-head p=@ud]
      [%arrow-side p=(list arrow-side:sp)]
      [%arrow-size p=@rd]
      [%arrow-width p=@rd]
      [%ax p=val]
      [%ax-ref p=$@(annotation-ax-ref:sp x-ref)]
      [%ay p=val]
      [%ay-ref p=$@(annotation-ay-ref:sp y-ref)]
      [%bg-color p=color]
      [%border-color p=color]
      [%border-pad p=@rd]
      [%border-width p=@rd]
      [%capture-events p=?]
      [%click-to-show p=click-to-show:sp]
      [%font p=font]
      [%height p=@rd]
      [%hover-label p=hoverlabel]
      [%hover-text p=@t]
      [%name p=@t]
      [%opacity p=@rd]
      [%show-arrow p=?]
      [%stand-off p=@rd]
      [%start-arrow-head p=@ud]
      [%start-arrow-size p=@rd]
      [%start-stand-off p=@rd]
      [%template-item-name p=@t]
      [%text p=@t]
      [%text-angle p=@rd]
      [%v-align p=vertical-align:sp]
      [%visible p=?]
      [%width p=@rd]
      [%x p=val]
      [%x-anchor p=x-anchor-position:sp]
      [%x-click p=val]
      [%x-ref p=$@(annotation-x-ref:sp x-ref)]
      [%x-shift p=@rd]
      [%y p=val]
      [%y-anchor p=y-anchor-position:sp]
      [%y-click p=val]
      [%y-ref p=$@(annotation-y-ref:sp y-ref)]
      [%y-shift p=@rd]
      [%z p=val]
      [%raw key=@t val=json]
  ==
::
::  F# AspectRatio: layout.scene.aspectratio
::
+$  aspect-ratio  (list aspect-ratio-attr)
+$  aspect-ratio-attr
  $%  [%x p=@rd]
      [%y p=@rd]
      [%z p=@rd]
      [%raw key=@t val=json]
  ==
::
::  F# AutoRangeOptions: layout.xaxis.autorangeoptions and 5 more
::
+$  auto-range-options  (list auto-range-options-attr)
+$  auto-range-options-attr
  $%  [%clip-max p=val]
      [%clip-min p=val]
      [%include p=(many val)]
      [%max-allowed p=val]
      [%min-allowed p=val]
      [%raw key=@t val=json]
  ==
::
::  F# Bins: histogram.xbins and 5 more
::
+$  bins  (list bins-attr)
+$  bins-attr
  $%  [%end p=val]
      [%size p=val]
      [%start p=val]
      [%raw key=@t val=json]
  ==
::
::  F# Box: violin.box
::
+$  box  (list box-attr)
+$  box-attr
  $%  [%fill-color p=color]
      [%line p=line]
      [%visible p=?]
      [%width p=@rd]
      [%raw key=@t val=json]
  ==
::
::  F# Button: layout.xaxis.rangeselector.buttons[]
::
+$  button  (list button-attr)
+$  button-attr
  $%  [%count p=@rd]
      [%label p=@t]
      [%name p=@t]
      [%step p=time-step:sp]
      [%step-mode p=time-step-mode:sp]
      [%template-item-name p=@t]
      [%visible p=?]
      [%raw key=@t val=json]
  ==
::
::  F# Camera: layout.scene.camera
::
+$  camera  (list camera-attr)
+$  camera-attr
  $%  [%center p=camera-center]
      [%eye p=camera-eye]
      [%projection p=camera-projection]
      [%up p=camera-up]
      [%raw key=@t val=json]
  ==
::
::  F# CameraCenter: layout.scene.camera.center and 2 more
::
+$  camera-center  (list camera-center-attr)
+$  camera-center-attr
  $%  [%lat p=@rd]
      [%lon p=@rd]
      [%x p=@rd]
      [%y p=@rd]
      [%z p=@rd]
      [%raw key=@t val=json]
  ==
::
::  F# CameraEye: layout.scene.camera.eye
::
+$  camera-eye  (list camera-eye-attr)
+$  camera-eye-attr
  $%  [%x p=@rd]
      [%y p=@rd]
      [%z p=@rd]
      [%raw key=@t val=json]
  ==
::
::  F# CameraProjection: layout.scene.camera.projection
::
+$  camera-projection  (list camera-projection-attr)
+$  camera-projection-attr
  $%  [%projection-type p=camera-projection-type:sp]
      [%raw key=@t val=json]
  ==
::
::  F# CameraUp: layout.scene.camera.up
::
+$  camera-up  (list camera-up-attr)
+$  camera-up-attr
  $%  [%x p=@rd]
      [%y p=@rd]
      [%z p=@rd]
      [%raw key=@t val=json]
  ==
::
::  F# CapFill: isosurface.caps.x and 5 more
::
+$  cap-fill  (list cap-fill-attr)
+$  cap-fill-attr
  $%  [%fill p=@rd]
      [%show p=?]
      [%raw key=@t val=json]
  ==
::
::  F# Caps: isosurface.caps and 1 more
::
+$  caps  (list caps-attr)
+$  caps-attr
  $%  [%x p=cap-fill]
      [%y p=cap-fill]
      [%z p=cap-fill]
      [%raw key=@t val=json]
  ==
::
::  F# ColorAxis: layout.coloraxis
::
+$  color-axis  (list color-axis-attr)
+$  color-axis-attr
  $%  [%auto-color-scale p=?]
      [%c-auto p=?]
      [%c-max p=@rd]
      [%c-mid p=@rd]
      [%c-min p=@rd]
      [%color-bar p=color-bar]
      [%color-scale p=scale]
      [%reverse-scale p=?]
      [%show-scale p=?]
      [%raw key=@t val=json]
  ==
::
::  F# ColorBar: bar.marker.colorbar and 36 more
::
+$  color-bar  (list color-bar-attr)
+$  color-bar-attr
  $%  [%bg-color p=color]
      [%border-color p=color]
      [%border-width p=@rd]
      [%d-tick p=val]
      [%exponent-format p=exponent-format:sp]
      [%label-alias p=val]
      [%len p=@rd]
      [%len-mode p=unit-mode:sp]
      [%min-exponent p=@rd]
      [%n-ticks p=@ud]
      [%orientation p=orientation:sp]
      [%outline-color p=color]
      [%outline-width p=@rd]
      [%separate-thousands p=?]
      [%show-exponent p=show-exponent:sp]
      [%show-tick-labels p=?]
      [%show-tick-prefix p=show-tick-option:sp]
      [%show-tick-suffix p=show-tick-option:sp]
      [%thickness p=@rd]
      [%thickness-mode p=unit-mode:sp]
      [%tick-angle p=@rd]
      [%tick-color p=color]
      [%tick-font p=font]
      [%tick-format p=@t]
      [%tick-format-stops p=(list tick-format-stop)]
      [%tick-label-overflow p=tick-label-overflow:sp]
      [%tick-label-position p=tick-label-position:sp]
      [%tick-label-step p=@ud]
      [%tick-len p=@rd]
      [%tick-mode p=tick-mode:sp]
      [%tick-prefix p=@t]
      [%tick-suffix p=@t]
      [%tick-text p=data]
      [%tick-vals p=data]
      [%tick-width p=@rd]
      [%tick0 p=val]
      [%ticks p=tick-options:sp]
      [%title p=title]
      [%x p=@rd]
      [%x-anchor p=horizontal-align:sp]
      [%x-pad p=@rd]
      [%x-ref p=color-bar-x-ref:sp]
      [%y p=@rd]
      [%y-anchor p=vertical-align:sp]
      [%y-pad p=@rd]
      [%y-ref p=color-bar-y-ref:sp]
      [%raw key=@t val=json]
  ==
::
::  F# ContourProject: surface.contours.x.project and 2 more
::
+$  contour-project  (list contour-project-attr)
+$  contour-project-attr
  $%  [%x p=?]
      [%y p=?]
      [%z p=?]
      [%raw key=@t val=json]
  ==
::
::  F# Contour: isosurface.contour and 5 more
::
+$  contour-style  (list contour-style-attr)
+$  contour-style-attr
  $%  [%color p=color]
      [%end p=@rd]
      [%highlight p=?]
      [%highlight-color p=color]
      [%highlight-width p=@rd]
      [%project p=contour-project]
      [%show p=?]
      [%size p=@rd]
      [%start p=@rd]
      [%use-color-map p=?]
      [%width p=@rd]
      [%raw key=@t val=json]
  ==
::
::  F# Contours: contour.contours and 3 more
::
+$  contours  (list contours-attr)
+$  contours-attr
  $%  [%coloring p=contour-coloring:sp]
      [%end p=@rd]
      [%label-font p=font]
      [%label-format p=@t]
      [%operation p=constraint-operation:sp]
      [%show-labels p=?]
      [%show-lines p=?]
      [%size p=@rd]
      [%start p=@rd]
      [%type p=contour-type:sp]
      [%value p=val]
      [%x p=contour-style]
      [%y p=contour-style]
      [%z p=contour-style]
      [%raw key=@t val=json]
  ==
::
::  F# Cumulative: histogram.cumulative
::
+$  cumulative  (list cumulative-attr)
+$  cumulative-attr
  $%  [%currentbin p=currentbin:sp]
      [%direction p=cumulative-direction:sp]
      [%enabled p=?]
      [%raw key=@t val=json]
  ==
::
::  F# DefaultColorScales: layout.colorscale
::
+$  default-color-scales  (list default-color-scales-attr)
+$  default-color-scales-attr
  $%  [%diverging p=scale]
      [%sequential p=scale]
      [%sequential-minus p=scale]
      [%raw key=@t val=json]
  ==
::
::  F# Dimension: parcats.dimensions[] and 2 more
::
+$  dimension  (list dimension-attr)
+$  dimension-attr
  $%  [%axis p=linear-axis]
      [%category-array p=data]
      [%category-order p=dimension-category-order:sp]
      [%constraint-range p=[p=val q=val]]
      [%display-index p=@sd]
      [%label p=@t]
      [%name p=@t]
      [%range p=[p=@rd q=@rd]]
      [%select p=?]
      [%template-item-name p=@t]
      [%tick-format p=@t]
      [%tick-text p=data]
      [%tickvals p=data]
      [%values p=data]
      [%visible p=?]
      [%raw key=@t val=json]
  ==
::
::  F# Domain: funnelarea.domain and 16 more
::
+$  domain  (list domain-attr)
+$  domain-attr
  $%  [%column p=@ud]
      [%row p=@ud]
      [%x p=[p=@rd q=@rd]]
      [%y p=[p=@rd q=@rd]]
      [%raw key=@t val=json]
  ==
::
::  schema only: layout.xaxis.domainpad and 1 more
::
+$  domain-pad  (list domain-pad-attr)
+$  domain-pad-attr
  $%  [%bottom p=@rd]
      [%left p=@rd]
      [%right p=@rd]
      [%top p=@rd]
      [%raw key=@t val=json]
  ==
::
::  F# Edits: config.edits
::
+$  edits  (list edits-attr)
+$  edits-attr
  $%  [%annotation-position p=?]
      [%annotation-tail p=?]
      [%annotation-text p=?]
      [%axis-title-text p=?]
      [%colorbar-position p=?]
      [%colorbar-title-text p=?]
      [%legend-position p=?]
      [%legend-text p=?]
      [%shape-position p=?]
      [%title-text p=?]
      [%raw key=@t val=json]
  ==
::
::  F# Error: bar.error_x and 10 more
::
+$  error  (list error-attr)
+$  error-attr
  $%  [%array p=data]
      [%arrayminus p=data]
      [%color p=color]
      [%copy-ystyle p=?]
      [%copy-z-style p=?]
      [%symmetric p=?]
      [%thickness p=@rd]
      [%traceref p=@ud]
      [%tracerefminus p=@ud]
      [%type p=error-type:sp]
      [%value p=@rd]
      [%valueminus p=@rd]
      [%visible p=?]
      [%width p=@rd]
      [%raw key=@t val=json]
  ==
::
::  schema only: scatter.fillgradient
::
+$  fill-gradient  (list fill-gradient-attr)
+$  fill-gradient-attr
  $%  [%color-scale p=scale]
      [%start p=@rd]
      [%stop p=@rd]
      [%type p=fill-gradient-type:sp]
      [%raw key=@t val=json]
  ==
::
::  F# FinanceMarker: candlestick.decreasing and 6 more
::
+$  finance-marker  (list finance-marker-attr)
+$  finance-marker-attr
  $%  [%fill-color p=color]
      [%line p=line]
      [%marker p=marker]
      [%raw key=@t val=json]
  ==
::
::  F# Font: bar.hoverlabel.font and 295 more
::
+$  font  (list font-attr)
+$  font-attr
  $%  [%color p=colors]
      [%family p=(many @t)]
      [%line-position p=(list font-line-position:sp)]
      [%shadow p=(many @t)]
      [%size p=(many @rd)]
      [%style p=(many font-style:sp)]
      [%text-case p=(many font-text-case:sp)]
      [%variant p=(many font-variant:sp)]
      [%weight p=(many (open-num font-weight:sp))]
      [%raw key=@t val=json]
  ==
::
::  F# FunnelConnector: funnel.connector
::
+$  funnel-connector  (list funnel-connector-attr)
+$  funnel-connector-attr
  $%  [%fill-color p=color]
      [%line p=line]
      [%visible p=?]
      [%raw key=@t val=json]
  ==
::
::  F# Geo: layout.geo
::
+$  geo  (list geo-attr)
+$  geo-attr
  $%  [%bg-color p=color]
      [%center p=camera-center]
      [%coast-line-color p=color]
      [%coast-line-width p=@rd]
      [%country-color p=color]
      [%country-width p=@rd]
      [%domain p=domain]
      [%fit-bounds p=geo-fit-bounds:sp]
      [%frame-color p=color]
      [%frame-width p=@rd]
      [%lake-color p=color]
      [%land-color p=color]
      [%lat-axis p=linear-axis]
      [%lon-axis p=linear-axis]
      [%ocean-color p=color]
      [%projection p=geo-projection]
      [%resolution p=geo-resolution:sp]
      [%river-color p=color]
      [%river-width p=@rd]
      [%scope p=geo-scope:sp]
      [%show-coast-lines p=?]
      [%show-countries p=?]
      [%show-frame p=?]
      [%show-lakes p=?]
      [%show-land p=?]
      [%show-ocean p=?]
      [%show-rivers p=?]
      [%show-subunits p=?]
      [%subunit-color p=color]
      [%subunit-width p=@rd]
      [%ui-revision p=val]
      [%visible p=?]
      [%raw key=@t val=json]
  ==
::
::  F# GeoProjection: layout.geo.projection
::
+$  geo-projection  (list geo-projection-attr)
+$  geo-projection-attr
  $%  [%distance p=@rd]
      [%max-scale p=@rd]
      [%min-scale p=@rd]
      [%parallels p=[p=@rd q=@rd]]
      [%rotation p=geo-projection-rotation]
      [%scale p=@rd]
      [%tilt p=@rd]
      [%type p=geo-projection-type:sp]
      [%raw key=@t val=json]
  ==
::
::  F# GeoProjectionRotation: layout.geo.projection.rotation
::
+$  geo-projection-rotation  (list geo-projection-rotation-attr)
+$  geo-projection-rotation-attr
  $%  [%latitude p=@rd]
      [%longitude p=@rd]
      [%roll p=@rd]
      [%raw key=@t val=json]
  ==
::
::  F# Gradient: scatter.marker.gradient and 5 more
::
+$  gradient  (list gradient-attr)
+$  gradient-attr
  $%  [%color p=colors]
      [%type p=(many gradient-type:sp)]
      [%raw key=@t val=json]
  ==
::
::  schema only: table.header
::
+$  header  (list header-attr)
+$  header-attr
  $%  [%align p=(many header-align:sp)]
      [%fill p=table-fill]
      [%font p=font]
      [%format p=data]
      [%height p=@rd]
      [%line p=line]
      [%prefix p=(many @t)]
      [%suffix p=(many @t)]
      [%values p=data]
      [%raw key=@t val=json]
  ==
::
::  F# Hoverlabel: bar.hoverlabel and 46 more
::
+$  hoverlabel  (list hoverlabel-attr)
+$  hoverlabel-attr
  $%  [%align p=(many align:sp)]
      [%bg-color p=colors]
      [%border-color p=colors]
      [%font p=font]
      [%group-title-font p=font]
      [%namelength p=(many @sd)]
      [%show-arrow p=?]
      [%split p=?]
      [%raw key=@t val=json]
  ==
::
::  F# IcicleLeaf: icicle.leaf
::
+$  icicle-leaf  (list icicle-leaf-attr)
+$  icicle-leaf-attr
  $%  [%opacity p=@rd]
      [%raw key=@t val=json]
  ==
::
::  F# IcicleRoot: icicle.root
::
+$  icicle-root  (list icicle-root-attr)
+$  icicle-root-attr
  $%  [%color p=color]
      [%raw key=@t val=json]
  ==
::
::  F# IcicleTiling: icicle.tiling
::
+$  icicle-tiling  (list icicle-tiling-attr)
+$  icicle-tiling-attr
  $%  [%flip p=(list tiling-flip:sp)]
      [%orientation p=orientation:sp]
      [%pad p=@rd]
      [%raw key=@t val=json]
  ==
::
::  F# ImaginaryAxis: layout.smith.imaginaryaxis
::
+$  imaginary-axis  (list imaginary-axis-attr)
+$  imaginary-axis-attr
  $%  [%color p=color]
      [%grid-color p=color]
      [%grid-dash p=@t]
      [%grid-width p=@rd]
      [%hover-format p=@t]
      [%label-alias p=val]
      [%layer p=layer:sp]
      [%line-color p=color]
      [%line-width p=@rd]
      [%show-grid p=?]
      [%show-line p=?]
      [%show-tick-labels p=?]
      [%show-tick-prefix p=show-tick-option:sp]
      [%show-tick-suffix p=show-tick-option:sp]
      [%tick-color p=color]
      [%tick-font p=font]
      [%tick-format p=@t]
      [%tick-len p=@rd]
      [%tick-prefix p=@t]
      [%tick-suffix p=@t]
      [%tick-vals p=data]
      [%tick-width p=@rd]
      [%ticks p=tick-label-position:sp]
      [%visible p=?]
      [%raw key=@t val=json]
  ==
::
::  F# IndicatorBar: indicator.gauge.bar
::
+$  indicator-bar  (list indicator-bar-attr)
+$  indicator-bar-attr
  $%  [%color p=color]
      [%line p=line]
      [%thickness p=@rd]
      [%raw key=@t val=json]
  ==
::
::  F# IndicatorDelta: indicator.delta
::
+$  indicator-delta  (list indicator-delta-attr)
+$  indicator-delta-attr
  $%  [%decreasing p=indicator-symbol]
      [%font p=font]
      [%increasing p=indicator-symbol]
      [%position p=indicator-delta-position:sp]
      [%prefix p=@t]
      [%reference p=@rd]
      [%relative p=?]
      [%suffix p=@t]
      [%value-format p=@t]
      [%raw key=@t val=json]
  ==
::
::  F# IndicatorGauge: indicator.gauge
::
+$  indicator-gauge  (list indicator-gauge-attr)
+$  indicator-gauge-attr
  $%  [%axis p=linear-axis]
      [%bar p=indicator-bar]
      [%bg-color p=color]
      [%border-color p=color]
      [%border-width p=@rd]
      [%shape p=indicator-gauge-shape:sp]
      [%steps p=(list indicator-step)]
      [%threshold p=indicator-threshold]
      [%raw key=@t val=json]
  ==
::
::  F# IndicatorNumber: indicator.number
::
+$  indicator-number  (list indicator-number-attr)
+$  indicator-number-attr
  $%  [%font p=font]
      [%prefix p=@t]
      [%suffix p=@t]
      [%value-format p=@t]
      [%raw key=@t val=json]
  ==
::
::  F# IndicatorStep: indicator.gauge.steps[]
::
+$  indicator-step  (list indicator-step-attr)
+$  indicator-step-attr
  $%  [%color p=color]
      [%line p=line]
      [%name p=@t]
      [%range p=[p=@rd q=@rd]]
      [%template-item-name p=@t]
      [%thickness p=@rd]
      [%raw key=@t val=json]
  ==
::
::  F# IndicatorSymbol: indicator.delta.decreasing and 1 more
::
+$  indicator-symbol  (list indicator-symbol-attr)
+$  indicator-symbol-attr
  $%  [%color p=color]
      [%symbol p=@t]
      [%raw key=@t val=json]
  ==
::
::  F# IndicatorThreshold: indicator.gauge.threshold
::
+$  indicator-threshold  (list indicator-threshold-attr)
+$  indicator-threshold-attr
  $%  [%line p=line]
      [%thickness p=@rd]
      [%value p=@rd]
      [%raw key=@t val=json]
  ==
::
::  F# LayoutGrid: layout.grid
::
+$  layout-grid  (list layout-grid-attr)
+$  layout-grid-attr
  $%  [%columns p=@ud]
      [%domain p=domain]
      [%pattern p=layout-grid-pattern:sp]
      [%row-order p=layout-grid-row-order:sp]
      [%rows p=@ud]
      [%sub-plots p=(list (list $@(linear-axis-id:sp xy-ref)))]
      [%x-axes p=(list $@(linear-axis-id:sp x-ref))]
      [%x-gap p=@rd]
      [%x-side p=layout-grid-x-side:sp]
      [%y-axes p=(list $@(linear-axis-id:sp y-ref))]
      [%y-gap p=@rd]
      [%y-side p=layout-grid-y-side:sp]
      [%raw key=@t val=json]
  ==
::
::  F# LayoutImage: layout.images[]
::
+$  layout-image  (list layout-image-attr)
+$  layout-image-attr
  $%  [%layer p=layer:sp]
      [%name p=@t]
      [%opacity p=@rd]
      [%size-x p=@rd]
      [%size-y p=@rd]
      [%sizing p=layout-image-sizing:sp]
      [%source p=@t]
      [%template-itemname p=@t]
      [%visible p=?]
      [%x p=val]
      [%x-anchor p=x-anchor-position:sp]
      [%x-ref p=$@(layout-image-x-ref:sp x-ref)]
      [%y p=val]
      [%y-anchor p=y-anchor-position:sp]
      [%y-ref p=$@(layout-image-y-ref:sp y-ref)]
      [%raw key=@t val=json]
  ==
::
::  F# Legend: layout.legend
::
+$  legend  (list legend-attr)
+$  legend-attr
  $%  [%bg-color p=color]
      [%border-color p=color]
      [%border-width p=@rd]
      [%entry-width p=@rd]
      [%entry-width-mode p=entry-width-mode:sp]
      [%font p=font]
      [%group-click p=trace-group-click-options:sp]
      [%group-double-click p=legend-group-double-click:sp]
      [%group-title-font p=font]
      [%indentation p=@rd]
      [%item-click p=trace-item-click-options:sp]
      [%item-double-click p=trace-item-click-options:sp]
      [%item-height p=@rd]
      [%item-sizing p=trace-item-sizing:sp]
      [%item-width p=@rd]
      [%max-height p=@rd]
      [%orientation p=orientation:sp]
      [%title p=title]
      [%title-click p=legend-title-click:sp]
      [%title-double-click p=legend-title-double-click:sp]
      [%trace-group-gap p=@rd]
      [%trace-order p=(list trace-order:sp)]
      [%ui-revision p=val]
      [%vertical-align p=vertical-align:sp]
      [%visible p=?]
      [%x p=@rd]
      [%x-anchor p=x-anchor-position:sp]
      [%x-ref p=legend-x-ref:sp]
      [%y p=@rd]
      [%y-anchor p=y-anchor-position:sp]
      [%y-ref p=legend-y-ref:sp]
      [%raw key=@t val=json]
  ==
::
::  F# LightPosition: cone.lightposition and 5 more
::
+$  light-position  (list light-position-attr)
+$  light-position-attr
  $%  [%x p=@rd]
      [%y p=@rd]
      [%z p=@rd]
      [%raw key=@t val=json]
  ==
::
::  F# Lighting: cone.lighting and 5 more
::
+$  lighting  (list lighting-attr)
+$  lighting-attr
  $%  [%ambient p=@rd]
      [%diffuse p=@rd]
      [%face-normals-epsilon p=@rd]
      [%fresnel p=@rd]
      [%roughness p=@rd]
      [%specular p=@rd]
      [%vertex-normals-epsilon p=@rd]
      [%raw key=@t val=json]
  ==
::
::  F# Line: bar.marker.line and 65 more
::
+$  line  (list line-attr)
+$  line-attr
  $%  [%auto-color-scale p=?]
      [%back-off p=(many @rd)]
      [%c-auto p=?]
      [%c-max p=@rd]
      [%c-mid p=@rd]
      [%c-min p=@rd]
      [%color p=colors]
      [%color-axis p=@ud]
      [%color-bar p=color-bar]
      [%colorscale p=scale]
      [%dash p=(many (open drawing-style:sp))]
      [%hover-template p=@t]
      [%hover-template-fallback p=val]
      [%outlier-color p=color]
      [%outlier-width p=@rd]
      [%reverse-scale p=?]
      [%shape p=shape:sp]
      [%show-scale p=?]
      [%simplify p=?]
      [%smoothing p=@rd]
      [%width p=(many @rd)]
      [%raw key=@t val=json]
  ==
::
::  F# LineSelectionStyle: parcoords.unselected.line
::
+$  line-selection-style  (list line-selection-style-attr)
+$  line-selection-style-attr
  $%  [%color p=color]
      [%opacity p=@rd]
      [%raw key=@t val=json]
  ==
::
::  F# LinearAxis: carpet.aaxis and 14 more
::
+$  linear-axis  (list linear-axis-attr)
+$  linear-axis-attr
  $%  [%anchor p=$@(linear-axis-id:sp axis-ref)]
      [%array-d-tick p=@ud]
      [%array-tick0 p=@ud]
      [%auto-margin p=(list tick-auto-margin:sp)]
      [%auto-range p=auto-range:sp]
      [%auto-range-options p=auto-range-options]
      [%auto-shift p=?]
      [%auto-tick-angles p=(list @rd)]
      [%auto-type-numbers p=auto-type-numbers:sp]
      [%axis-type p=axis-type:sp]
      [%background-color p=color]
      [%calendar p=calendar:sp]
      [%category-array p=data]
      [%category-order p=category-order:sp]
      [%cheater-type p=cheater-type:sp]
      [%color p=color]
      [%constrain p=axis-constraint:sp]
      [%constrain-toward p=axis-constraint-direction:sp]
      [%d-tick p=val]
      [%divider-color p=color]
      [%divider-width p=@rd]
      [%domain p=[p=@rd q=@rd]]
      [%domain-pad p=domain-pad]
      [%end-line p=?]
      [%end-line-color p=color]
      [%end-line-width p=@rd]
      [%exponent-format p=exponent-format:sp]
      [%fixed-range p=?]
      [%grid-color p=color]
      [%grid-dash p=@t]
      [%grid-width p=@rd]
      [%hover-format p=@t]
      [%inside-range p=[p=val q=val]]
      [%label-alias p=val]
      [%label-padding p=@sd]
      [%label-prefix p=@t]
      [%label-suffix p=@t]
      [%layer p=layer:sp]
      [%line-color p=color]
      [%line-width p=@rd]
      [%matches p=$@(linear-axis-id:sp axis-ref)]
      [%max-allowed p=val]
      [%min p=@rd]
      [%min-allowed p=val]
      [%min-exponent p=@rd]
      [%minor p=minor]
      [%minor-grid-color p=color]
      [%minor-grid-count p=@ud]
      [%minor-grid-dash p=@t]
      [%minor-grid-width p=@rd]
      [%minor-log-labels p=linear-axis-minor-log-labels:sp]
      [%mirror p=mirror:sp]
      [%mode-bar-disable p=(list linear-axis-mode-bar-disable:sp)]
      [%n-ticks p=@ud]
      [%overlaying p=$@(linear-axis-id:sp axis-ref)]
      [%position p=@rd]
      [%range p=[p=val q=val]]
      [%range-mode p=range-mode:sp]
      [%range-selector p=range-selector]
      [%range-slider p=range-slider]
      [%rangebreaks p=(list rangebreak)]
      [%scale-anchor p=$@(scale-anchor:sp axis-ref)]
      [%scale-ratio p=@rd]
      [%separate-thousands p=?]
      [%shift p=@rd]
      [%show-axes-labels p=?]
      [%show-background p=?]
      [%show-dividers p=?]
      [%show-exponent p=show-exponent:sp]
      [%show-grid p=?]
      [%show-line p=?]
      [%show-spikes p=?]
      [%show-tick-labels p=linear-axis-show-tick-labels:sp]
      [%show-tick-prefix p=show-tick-option:sp]
      [%show-tick-suffix p=show-tick-option:sp]
      [%side p=side:sp]
      [%smoothing p=@rd]
      [%spike-color p=color]
      [%spike-dash p=@t]
      [%spike-mode p=(list spike-mode:sp)]
      [%spike-sides p=?]
      [%spike-snap p=spike-snap:sp]
      [%spike-thickness p=@rd]
      [%start-line p=?]
      [%start-line-color p=color]
      [%start-line-width p=@rd]
      [%tick-angle p=@rd]
      [%tick-color p=color]
      [%tick-font p=font]
      [%tick-format p=@t]
      [%tick-format-stops p=(list tick-format-stop)]
      [%tick-label-index p=(many @sd)]
      [%tick-label-mode p=tick-label-mode:sp]
      [%tick-label-overflow p=tick-label-overflow:sp]
      [%tick-label-position p=tick-label-position:sp]
      [%tick-label-shift p=@sd]
      [%tick-label-standoff p=@sd]
      [%tick-label-step p=@ud]
      [%tick-len p=@rd]
      [%tick-mode p=tick-mode:sp]
      [%tick-prefix p=@t]
      [%tick-suffix p=@t]
      [%tick-text p=data]
      [%tick-vals p=data]
      [%tick-width p=@rd]
      [%tick0 p=val]
      [%ticks p=tick-options:sp]
      [%ticks-on p=category-tick-anchor:sp]
      [%title p=title]
      [%ui-revision p=val]
      [%unified-hover-title p=unified-hover-title]
      [%visible p=?]
      [%zero-line p=?]
      [%zero-line-color p=color]
      [%zero-line-layer p=linear-axis-zero-line-layer:sp]
      [%zero-line-width p=@rd]
      [%raw key=@t val=json]
  ==
::
::  F# Margin: layout.margin
::
+$  margin  (list margin-attr)
+$  margin-attr
  $%  [%autoexpand p=?]
      [%bottom p=@rd]
      [%left p=@rd]
      [%pad p=@rd]
      [%right p=@rd]
      [%top p=@rd]
      [%raw key=@t val=json]
  ==
::
::  F# Marker: bar.marker and 29 more
::
+$  marker  (list marker-attr)
+$  marker-attr
  $%  [%allow-overlap p=?]
      [%angle p=(many @rd)]
      [%angle-ref p=angle-ref:sp]
      [%arrow-size p=@rd]
      [%auto-color-scale p=?]
      [%c-auto p=?]
      [%c-max p=@rd]
      [%c-mid p=@rd]
      [%c-min p=@rd]
      [%color p=colors]
      [%color-axis p=@ud]
      [%color-bar p=color-bar]
      [%colors p=data]
      [%colorscale p=scale]
      [%corner-radius p=val]
      [%depth-fade p=marker-depth-fade:sp]
      [%gradient p=gradient]
      [%max-displayed p=@rd]
      [%opacity p=(many @rd)]
      [%outlier-color p=color]
      [%outline p=line]
      [%pad p=padding]
      [%pattern p=pattern]
      [%reverse-scale p=?]
      [%show-scale p=?]
      [%size p=(many @rd)]
      [%size-min p=@rd]
      [%size-mode p=marker-size-mode:sp]
      [%size-ref p=@rd]
      [%stand-off p=(many @rd)]
      [%symbol p=(many (open marker-symbol:sp))]
      [%raw key=@t val=json]
  ==
::
::  F# MarkerSelectionStyle: bar.selected.marker and 35 more
::
+$  marker-selection-style  (list marker-selection-style-attr)
+$  marker-selection-style-attr
  $%  [%color p=color]
      [%line p=line]
      [%opacity p=@rd]
      [%size p=@rd]
      [%raw key=@t val=json]
  ==
::
::  F# MeanLine: violin.meanline
::
+$  mean-line  (list mean-line-attr)
+$  mean-line-attr
  $%  [%color p=color]
      [%visible p=?]
      [%width p=@rd]
      [%raw key=@t val=json]
  ==
::
::  F# Minor: layout.xaxis.minor and 1 more
::
+$  minor  (list minor-attr)
+$  minor-attr
  $%  [%d-tick p=val]
      [%grid-color p=color]
      [%grid-dash p=@t]
      [%grid-width p=@rd]
      [%n-ticks p=@ud]
      [%show-grid p=?]
      [%tick-color p=color]
      [%tick-len p=@rd]
      [%tick-mode p=tick-mode:sp]
      [%tick-vals p=data]
      [%tick-width p=@rd]
      [%tick0 p=val]
      [%ticks p=tick-options:sp]
      [%raw key=@t val=json]
  ==
::
::  F# ModeBar: layout.modebar
::
+$  mode-bar  (list mode-bar-attr)
+$  mode-bar-attr
  $%  [%active-color p=color]
      [%add p=(many @t)]
      [%bg-color p=color]
      [%color p=color]
      [%orientation p=orientation:sp]
      [%remove p=(many @t)]
      [%ui-revision p=val]
      [%raw key=@t val=json]
  ==
::
::  F# NewSelection: layout.newselection
::
+$  new-selection  (list new-selection-attr)
+$  new-selection-attr
  $%  [%line p=line]
      [%mode p=new-selection-mode:sp]
      [%raw key=@t val=json]
  ==
::
::  F# NewShape: layout.newshape
::
+$  new-shape  (list new-shape-attr)
+$  new-shape-attr
  $%  [%draw-direction p=draw-direction:sp]
      [%fill-color p=color]
      [%fill-rule p=fill-rule:sp]
      [%label p=shape-label]
      [%layer p=layer:sp]
      [%legend p=@ud]
      [%legend-group p=@t]
      [%legend-group-title p=title]
      [%legend-rank p=@rd]
      [%legend-width p=@rd]
      [%line p=line]
      [%name p=@t]
      [%opacity p=@rd]
      [%show-legend p=?]
      [%visible p=visible:sp]
      [%raw key=@t val=json]
  ==
::
::  F# Padding: treemap.marker.pad and 3 more
::
+$  padding  (list padding-attr)
+$  padding-attr
  $%  [%b p=@rd]
      [%l p=@rd]
      [%r p=@rd]
      [%t p=@rd]
      [%raw key=@t val=json]
  ==
::
::  F# Pathbar: icicle.pathbar and 1 more
::
+$  pathbar  (list pathbar-attr)
+$  pathbar-attr
  $%  [%edge-shape p=pathbar-edge-shape:sp]
      [%side p=side:sp]
      [%textfont p=font]
      [%thickness p=@rd]
      [%visible p=?]
      [%raw key=@t val=json]
  ==
::
::  F# Pattern: bar.marker.pattern and 8 more
::
+$  pattern  (list pattern-attr)
+$  pattern-attr
  $%  [%bg-color p=colors]
      [%fg-color p=colors]
      [%fg-opacity p=@rd]
      [%fill-mode p=pattern-fill-mode:sp]
      [%path p=(many @t)]
      [%shape p=(many pattern-shape:sp)]
      [%size p=(many @rd)]
      [%solidity p=(many @rd)]
      [%raw key=@t val=json]
  ==
::
::  F# Polar: layout.polar
::
+$  polar  (list polar-attr)
+$  polar-attr
  $%  [%angular-axis p=angular-axis]
      [%bg-color p=color]
      [%domain p=domain]
      [%grid-shape p=polar-grid-shape:sp]
      [%hole p=@rd]
      [%radial-axis p=radial-axis]
      [%sector p=[p=@rd q=@rd]]
      [%ui-revision p=val]
      [%raw key=@t val=json]
  ==
::
::  F# Projection: scatter3d.projection
::
+$  projection  (list projection-attr)
+$  projection-attr
  $%  [%x p=projection-dimension]
      [%y p=projection-dimension]
      [%z p=projection-dimension]
      [%raw key=@t val=json]
  ==
::
::  F# ProjectionDimension: scatter3d.projection.x and 2 more
::
+$  projection-dimension  (list projection-dimension-attr)
+$  projection-dimension-attr
  $%  [%opacity p=@rd]
      [%scale p=@rd]
      [%show p=?]
      [%raw key=@t val=json]
  ==
::
::  F# RadialAxis: layout.polar.radialaxis
::
+$  radial-axis  (list radial-axis-attr)
+$  radial-axis-attr
  $%  [%angle p=@rd]
      [%auto-range p=auto-range:sp]
      [%auto-range-options p=auto-range-options]
      [%auto-tick-angles p=(list @rd)]
      [%auto-type-numbers p=auto-type-numbers:sp]
      [%axis-type p=axis-type:sp]
      [%calendar p=calendar:sp]
      [%category-array p=data]
      [%category-order p=category-order:sp]
      [%color p=color]
      [%d-tick p=val]
      [%exponent-format p=exponent-format:sp]
      [%grid-color p=color]
      [%grid-dash p=@t]
      [%grid-width p=@rd]
      [%hover-format p=@t]
      [%label-alias p=val]
      [%layer p=layer:sp]
      [%line-color p=color]
      [%line-width p=@rd]
      [%max-allowed p=val]
      [%min-allowed p=val]
      [%min-exponent p=@rd]
      [%minor-log-labels p=radial-axis-minor-log-labels:sp]
      [%n-ticks p=@ud]
      [%range p=[p=val q=val]]
      [%range-mode p=range-mode:sp]
      [%separate-thousands p=?]
      [%show-exponent p=show-exponent:sp]
      [%show-grid p=?]
      [%show-line p=?]
      [%show-tick-labels p=?]
      [%show-tick-prefix p=show-tick-option:sp]
      [%show-tick-suffix p=show-tick-option:sp]
      [%side p=direction:sp]
      [%tick-angle p=@rd]
      [%tick-color p=color]
      [%tick-font p=font]
      [%tick-format p=@t]
      [%tick-format-stops p=(list tick-format-stop)]
      [%tick-label-step p=@ud]
      [%tick-len p=@rd]
      [%tick-mode p=tick-mode:sp]
      [%tick-prefix p=@t]
      [%tick-suffix p=@t]
      [%tick-text p=data]
      [%tick-vals p=data]
      [%tick-width p=@rd]
      [%tick0 p=val]
      [%ticks p=tick-options:sp]
      [%title p=title]
      [%ui-revision p=val]
      [%visible p=?]
      [%raw key=@t val=json]
  ==
::
::  F# RangeSelector: layout.xaxis.rangeselector
::
+$  range-selector  (list range-selector-attr)
+$  range-selector-attr
  $%  [%active-color p=color]
      [%bg-color p=color]
      [%border-color p=color]
      [%border-width p=@rd]
      [%buttons p=(list button)]
      [%font p=font]
      [%visible p=?]
      [%x p=@rd]
      [%x-anchor p=x-anchor-position:sp]
      [%y p=@rd]
      [%y-anchor p=y-anchor-position:sp]
      [%raw key=@t val=json]
  ==
::
::  F# RangeSlider: layout.xaxis.rangeslider
::
+$  range-slider  (list range-slider-attr)
+$  range-slider-attr
  $%  [%auto-range p=?]
      [%bg-color p=color]
      [%border-color p=color]
      [%border-width p=@ud]
      [%range p=[p=val q=val]]
      [%thickness p=@rd]
      [%visible p=?]
      [%y-axis p=linear-axis]
      [%raw key=@t val=json]
  ==
::
::  F# Rangebreak: layout.xaxis.rangebreaks[] and 1 more
::
+$  rangebreak  (list rangebreak-attr)
+$  rangebreak-attr
  $%  [%bounds p=[p=val q=val]]
      [%d-value p=@rd]
      [%enabled p=?]
      [%name p=@t]
      [%pattern p=rangebreak-pattern:sp]
      [%template-item-name p=@t]
      [%values p=(list val)]
      [%raw key=@t val=json]
  ==
::
::  F# RealAxis: layout.smith.realaxis
::
+$  real-axis  (list real-axis-attr)
+$  real-axis-attr
  $%  [%color p=color]
      [%grid-color p=color]
      [%grid-dash p=@t]
      [%grid-width p=@rd]
      [%hover-format p=@t]
      [%label-alias p=val]
      [%layer p=layer:sp]
      [%line-color p=color]
      [%line-width p=@rd]
      [%show-grid p=?]
      [%show-line p=?]
      [%show-tick-labels p=?]
      [%show-tick-prefix p=show-tick-option:sp]
      [%show-tick-suffix p=show-tick-option:sp]
      [%side p=side:sp]
      [%tick-angle p=@rd]
      [%tick-color p=color]
      [%tick-font p=font]
      [%tick-format p=@t]
      [%tick-len p=@rd]
      [%tick-prefix p=@t]
      [%tick-suffix p=@t]
      [%tick-vals p=data]
      [%tick-width p=@rd]
      [%ticks p=tick-label-position:sp]
      [%visible p=?]
      [%raw key=@t val=json]
  ==
::
::  schema only: treemap.root
::
+$  root  (list root-attr)
+$  root-attr
  $%  [%color p=color]
      [%raw key=@t val=json]
  ==
::
::  F# SankeyLinkColorscale: sankey.link.colorscales[]
::
+$  sankey-link-colorscale  (list sankey-link-colorscale-attr)
+$  sankey-link-colorscale-attr
  $%  [%c-max p=@rd]
      [%c-min p=@rd]
      [%color-scale p=scale]
      [%label p=@t]
      [%name p=@t]
      [%template-item-name p=@t]
      [%raw key=@t val=json]
  ==
::
::  F# SankeyLinks: sankey.link
::
+$  sankey-links  (list sankey-links-attr)
+$  sankey-links-attr
  $%  [%arrow-len p=@rd]
      [%color p=colors]
      [%color-scales p=(list sankey-link-colorscale)]
      [%custom-data p=data]
      [%hover-color p=colors]
      [%hover-info p=sankey-links-hover-info:sp]
      [%hover-label p=hoverlabel]
      [%hover-template p=(many @t)]
      [%hover-template-fallback p=val]
      [%label p=data]
      [%line p=line]
      [%sort p=sankey-links-sort:sp]
      [%source p=data]
      [%target p=data]
      [%value p=data]
      [%raw key=@t val=json]
  ==
::
::  F# SankeyNodes: sankey.node
::
+$  sankey-nodes  (list sankey-nodes-attr)
+$  sankey-nodes-attr
  $%  [%align p=sankey-node-align:sp]
      [%color p=colors]
      [%custom-data p=data]
      [%groups p=(list (list @rd))]
      [%hover-info p=sankey-nodes-hover-info:sp]
      [%hover-label p=hoverlabel]
      [%hover-template p=(many @t)]
      [%hover-template-fallback p=val]
      [%label p=data]
      [%line p=line]
      [%pad p=@rd]
      [%sort p=sankey-nodes-sort:sp]
      [%thickness p=@rd]
      [%x p=data]
      [%y p=data]
      [%raw key=@t val=json]
  ==
::
::  F# Scene: layout.scene
::
+$  scene  (list scene-attr)
+$  scene-attr
  $%  [%annotations p=(list annotation)]
      [%aspect-mode p=aspect-mode:sp]
      [%aspect-ratio p=aspect-ratio]
      [%bg-color p=color]
      [%camera p=camera]
      [%domain p=domain]
      [%drag-mode p=drag-mode:sp]
      [%hover-mode p=hover-mode:sp]
      [%ui-revision p=val]
      [%x-axis p=linear-axis]
      [%y-axis p=linear-axis]
      [%z-axis p=linear-axis]
      [%raw key=@t val=json]
  ==
::
::  F# Selection: layout.selections[]
::
+$  selection  (list selection-attr)
+$  selection-attr
  $%  [%line p=line]
      [%name p=@t]
      [%opacity p=@rd]
      [%path p=@t]
      [%selection-type p=selection-type:sp]
      [%template-item-name p=@t]
      [%x0 p=val]
      [%x1 p=val]
      [%xref p=$@(selection-xref:sp x-ref)]
      [%y0 p=val]
      [%y1 p=val]
      [%yref p=$@(selection-yref:sp y-ref)]
      [%raw key=@t val=json]
  ==
::
::  F# Shape: layout.shapes[]
::
+$  shape  (list shape-attr)
+$  shape-attr
  $%  [%editable p=?]
      [%fill-color p=color]
      [%fill-rule p=fill-rule:sp]
      [%label p=shape-label]
      [%layer p=layer:sp]
      [%legend p=@ud]
      [%legend-group p=@t]
      [%legend-group-title p=title]
      [%legend-rank p=@rd]
      [%legend-width p=@rd]
      [%line p=line]
      [%name p=@t]
      [%opacity p=@rd]
      [%path p=@t]
      [%shape-type p=shape-type:sp]
      [%show-legend p=?]
      [%template-item-name p=@t]
      [%visible p=shape-visible:sp]
      [%x-anchor p=linear-axis-id:sp]
      [%x-size-mode p=shape-size-mode:sp]
      [%x0 p=val]
      [%x0-shift p=@rd]
      [%x1 p=val]
      [%x1-shift p=@rd]
      [%xref p=(many $@(shape-xref:sp x-ref))]
      [%y-anchor p=linear-axis-id:sp]
      [%y-size-mode p=shape-size-mode:sp]
      [%y0 p=val]
      [%y0-shift p=@rd]
      [%y1 p=val]
      [%y1-shift p=@rd]
      [%yref p=(many $@(shape-yref:sp y-ref))]
      [%raw key=@t val=json]
  ==
::
::  F# ShapeLabel: layout.newshape.label and 1 more
::
+$  shape-label  (list shape-label-attr)
+$  shape-label-attr
  $%  [%font p=font]
      [%padding p=@rd]
      [%text p=@t]
      [%text-angle p=@rd]
      [%text-position p=text-position:sp]
      [%text-template p=@t]
      [%text-template-fallback p=val]
      [%x-anchor p=x-anchor-position:sp]
      [%y-anchor p=y-anchor-position:sp]
      [%raw key=@t val=json]
  ==
::
::  F# Slices: isosurface.slices and 1 more
::
+$  slices  (list slices-attr)
+$  slices-attr
  $%  [%x p=slices-fill]
      [%y p=slices-fill]
      [%z p=slices-fill]
      [%raw key=@t val=json]
  ==
::
::  F# SlicesFill: isosurface.slices.x and 5 more
::
+$  slices-fill  (list slices-fill-attr)
+$  slices-fill-attr
  $%  [%fill p=@rd]
      [%locations p=data]
      [%show p=?]
      [%raw key=@t val=json]
  ==
::
::  F# Slider: layout.sliders[]
::
+$  slider  (list slider-attr)
+$  slider-attr
  $%  [%active p=@rd]
      [%active-bg-color p=color]
      [%bg-color p=color]
      [%border-color p=color]
      [%border-width p=@rd]
      [%current-value p=slider-current-value]
      [%font p=font]
      [%len p=@rd]
      [%len-mode p=unit-mode:sp]
      [%minor-tick-len p=@rd]
      [%name p=@t]
      [%padding p=padding]
      [%steps p=(list slider-step)]
      [%template-item-name p=@t]
      [%tick-color p=color]
      [%tick-len p=@rd]
      [%tick-width p=@rd]
      [%transition p=transition]
      [%visible p=?]
      [%x p=@rd]
      [%x-anchor p=x-anchor-position:sp]
      [%y p=@rd]
      [%y-anchor p=y-anchor-position:sp]
      [%raw key=@t val=json]
  ==
::
::  F# SliderCurrentValue: layout.sliders[].currentvalue
::
+$  slider-current-value  (list slider-current-value-attr)
+$  slider-current-value-attr
  $%  [%font p=font]
      [%offset p=@rd]
      [%prefix p=@t]
      [%suffix p=@t]
      [%visible p=?]
      [%x-anchor p=x-anchor-position:sp]
      [%raw key=@t val=json]
  ==
::
::  F# SliderStep: layout.sliders[].steps[]
::
+$  slider-step  (list slider-step-attr)
+$  slider-step-attr
  $%  [%args p=json]
      [%execute p=?]
      [%label p=@t]
      [%method p=method:sp]
      [%name p=@t]
      [%template-item-name p=@t]
      [%value p=@t]
      [%visible p=?]
      [%raw key=@t val=json]
  ==
::
::  F# Smith: layout.smith
::
+$  smith  (list smith-attr)
+$  smith-attr
  $%  [%bg-color p=color]
      [%domain p=domain]
      [%imaginary-axis p=imaginary-axis]
      [%real-axis p=real-axis]
      [%raw key=@t val=json]
  ==
::
::  F# Spaceframe: isosurface.spaceframe and 1 more
::
+$  spaceframe  (list spaceframe-attr)
+$  spaceframe-attr
  $%  [%fill p=@rd]
      [%show p=?]
      [%raw key=@t val=json]
  ==
::
::  F# SplomDiagonal: splom.diagonal
::
+$  splom-diagonal  (list splom-diagonal-attr)
+$  splom-diagonal-attr
  $%  [%visible p=?]
      [%raw key=@t val=json]
  ==
::
::  F# StreamTubeStarts: streamtube.starts
::
+$  stream-tube-starts  (list stream-tube-starts-attr)
+$  stream-tube-starts-attr
  $%  [%x p=data]
      [%y p=data]
      [%z p=data]
      [%raw key=@t val=json]
  ==
::
::  schema only: layout.title.subtitle
::
+$  subtitle  (list subtitle-attr)
+$  subtitle-attr
  $%  [%font p=font]
      [%text p=@t]
      [%raw key=@t val=json]
  ==
::
::  F# SunburstLeaf: sunburst.leaf
::
+$  sunburst-leaf  (list sunburst-leaf-attr)
+$  sunburst-leaf-attr
  $%  [%opacity p=@rd]
      [%raw key=@t val=json]
  ==
::
::  F# SunburstRoot: sunburst.root
::
+$  sunburst-root  (list sunburst-root-attr)
+$  sunburst-root-attr
  $%  [%color p=color]
      [%raw key=@t val=json]
  ==
::
::  F# Surface: isosurface.surface and 1 more
::
+$  surface-style  (list surface-style-attr)
+$  surface-style-attr
  $%  [%count p=@ud]
      [%fill p=@rd]
      [%pattern p=(list surface-pattern:sp)]
      [%show p=?]
      [%raw key=@t val=json]
  ==
::
::  F# TableCells: table.cells
::
+$  table-cells  (list table-cells-attr)
+$  table-cells-attr
  $%  [%align p=(many horizontal-align:sp)]
      [%fill p=table-fill]
      [%font p=font]
      [%format p=data]
      [%height p=@rd]
      [%line p=line]
      [%prefix p=(many @t)]
      [%suffix p=(many @t)]
      [%values p=data]
      [%raw key=@t val=json]
  ==
::
::  F# TableFill: table.cells.fill and 2 more
::
+$  table-fill  (list table-fill-attr)
+$  table-fill-attr
  $%  [%color p=colors]
      [%outline-color p=color]
      [%raw key=@t val=json]
  ==
::
::  F# Ternary: layout.ternary
::
+$  ternary  (list ternary-attr)
+$  ternary-attr
  $%  [%a-axis p=linear-axis]
      [%b-axis p=linear-axis]
      [%bg-color p=color]
      [%c-axis p=linear-axis]
      [%domain p=domain]
      [%sum p=@rd]
      [%ui-revision p=val]
      [%raw key=@t val=json]
  ==
::
::  F# TickFormatStop: bar.marker.colorbar.tickformatstops[] and 49 more
::
+$  tick-format-stop  (list tick-format-stop-attr)
+$  tick-format-stop-attr
  $%  [%d-tick-range p=[p=val q=val]]
      [%enabled p=?]
      [%name p=@t]
      [%template-item-name p=@t]
      [%value p=@t]
      [%raw key=@t val=json]
  ==
::
::  F# Mapbox: layout.map
::
+$  tile-map  (list tile-map-attr)
+$  tile-map-attr
  $%  [%bearing p=@rd]
      [%bounds p=tile-map-bounds]
      [%center p=camera-center]
      [%domain p=domain]
      [%fit-bounds p=tile-map-fit-bounds:sp]
      [%layers p=(list tile-map-layer)]
      [%pitch p=@rd]
      [%style p=tile-map-style:sp]
      [%ui-revision p=val]
      [%zoom p=@rd]
      [%raw key=@t val=json]
  ==
::
::  F# MapboxBounds: layout.map.bounds
::
+$  tile-map-bounds  (list tile-map-bounds-attr)
+$  tile-map-bounds-attr
  $%  [%east p=@rd]
      [%north p=@rd]
      [%south p=@rd]
      [%west p=@rd]
      [%raw key=@t val=json]
  ==
::
::  F# MapboxCluster: scattermap.cluster
::
+$  tile-map-cluster  (list tile-map-cluster-attr)
+$  tile-map-cluster-attr
  $%  [%color p=colors]
      [%enabled p=?]
      [%max-zoom p=@rd]
      [%opacity p=(many @rd)]
      [%size p=(many @rd)]
      [%step p=(many @rd)]
      [%raw key=@t val=json]
  ==
::
::  F# MapboxLayer: layout.map.layers[]
::
+$  tile-map-layer  (list tile-map-layer-attr)
+$  tile-map-layer-attr
  $%  [%below p=@t]
      [%circle p=tile-map-layer-circle]
      [%color p=color]
      [%coordinates p=val]
      [%fill p=table-fill]
      [%line p=tile-map-layer-line]
      [%max-zoom p=@rd]
      [%min-zoom p=@rd]
      [%name p=@t]
      [%opacity p=@rd]
      [%source p=val]
      [%source-attribution p=@t]
      [%source-layer p=@t]
      [%source-type p=tile-map-layer-source-type:sp]
      [%symbol p=tile-map-layer-symbol]
      [%template-item-name p=@t]
      [%type p=tile-map-layer-type:sp]
      [%visible p=?]
      [%raw key=@t val=json]
  ==
::
::  schema only: layout.map.layers[].circle
::
+$  tile-map-layer-circle  (list tile-map-layer-circle-attr)
+$  tile-map-layer-circle-attr
  $%  [%radius p=@rd]
      [%raw key=@t val=json]
  ==
::
::  schema only: layout.map.layers[].line
::
+$  tile-map-layer-line  (list tile-map-layer-line-attr)
+$  tile-map-layer-line-attr
  $%  [%dash p=data]
      [%width p=@rd]
      [%raw key=@t val=json]
  ==
::
::  F# MapboxLayerSymbol: layout.map.layers[].symbol
::
+$  tile-map-layer-symbol  (list tile-map-layer-symbol-attr)
+$  tile-map-layer-symbol-attr
  $%  [%icon p=@t]
      [%icon-size p=@rd]
      [%placement p=tile-map-layer-symbol-placement:sp]
      [%text p=@t]
      [%text-font p=font]
      [%text-position p=text-position:sp]
      [%raw key=@t val=json]
  ==
::
::  F# Title: bar.legendgrouptitle and 101 more
::
+$  title  (list title-attr)
+$  title-attr
  $%  [%align p=title-align:sp]
      [%auto-margin p=?]
      [%font p=font]
      [%offset p=@rd]
      [%pad p=padding]
      [%position p=title-position:sp]
      [%side p=side:sp]
      [%standoff p=@rd]
      [%subtitle p=subtitle]
      [%text p=@t]
      [%x p=@rd]
      [%x-anchor p=x-anchor-position:sp]
      [%x-ref p=title-x-ref:sp]
      [%y p=@rd]
      [%y-anchor p=y-anchor-position:sp]
      [%y-ref p=title-y-ref:sp]
      [%raw key=@t val=json]
  ==
::
::  F# ToImageButtonOptions: config.toImageButtonOptions
::
+$  to-image-button-options  (list to-image-button-options-attr)
+$  to-image-button-options-attr
  $%  [%filename p=@t]
      [%format p=to-image-button-options-format:sp]
      [%height p=@rd]
      [%scale p=@rd]
      [%width p=@rd]
      [%raw key=@t val=json]
  ==
::
::  F# TraceSelection: bar.selected and 36 more
::
+$  trace-selection  (list trace-selection-attr)
+$  trace-selection-attr
  $%  [%line-selection-style p=line-selection-style]
      [%marker-selection-style p=marker-selection-style]
      [%text-font p=font]
      [%raw key=@t val=json]
  ==
::
::  F# Transition: layout.sliders[].transition and 1 more
::
+$  transition  (list transition-attr)
+$  transition-attr
  $%  [%duration p=@rd]
      [%easing p=transition-easing:sp]
      [%ordering p=transition-ordering:sp]
      [%raw key=@t val=json]
  ==
::
::  F# TreemapTiling: treemap.tiling
::
+$  treemap-tiling  (list treemap-tiling-attr)
+$  treemap-tiling-attr
  $%  [%flip p=(list tiling-flip:sp)]
      [%packing p=treemap-tiling-packing:sp]
      [%pad p=@rd]
      [%squarify-ratio p=@rd]
      [%raw key=@t val=json]
  ==
::
::  schema only: layout.xaxis.unifiedhovertitle and 1 more
::
+$  unified-hover-title  (list unified-hover-title-attr)
+$  unified-hover-title-attr
  $%  [%text p=@t]
      [%raw key=@t val=json]
  ==
::
::  F# UniformText: layout.uniformtext
::
+$  uniform-text  (list uniform-text-attr)
+$  uniform-text-attr
  $%  [%min-size p=@rd]
      [%mode p=uniform-text-mode:sp]
      [%raw key=@t val=json]
  ==
::
::  F# UpdateMenu: layout.updatemenus[]
::
+$  update-menu  (list update-menu-attr)
+$  update-menu-attr
  $%  [%active p=@sd]
      [%bg-color p=color]
      [%border-color p=color]
      [%border-width p=@rd]
      [%buttons p=(list update-menu-button)]
      [%direction p=update-menu-direction:sp]
      [%font p=font]
      [%name p=@t]
      [%pad p=padding]
      [%show-active p=?]
      [%template-item-name p=@t]
      [%type p=update-menu-type:sp]
      [%visible p=?]
      [%x p=@rd]
      [%x-anchor p=x-anchor-position:sp]
      [%y p=@rd]
      [%y-anchor p=y-anchor-position:sp]
      [%raw key=@t val=json]
  ==
::
::  F# UpdateMenuButton: layout.updatemenus[].buttons[]
::
+$  update-menu-button  (list update-menu-button-attr)
+$  update-menu-button-attr
  $%  [%args p=json]
      [%args2 p=json]
      [%execute p=?]
      [%label p=@t]
      [%method p=update-method:sp]
      [%name p=@t]
      [%template-item-name p=@t]
      [%visible p=?]
      [%raw key=@t val=json]
  ==
::
::  F# WaterfallConnector: waterfall.connector
::
+$  waterfall-connector  (list waterfall-connector-attr)
+$  waterfall-connector-attr
  $%  [%connector-mode p=connector-mode:sp]
      [%line p=line]
      [%visible p=?]
      [%raw key=@t val=json]
  ==
::
::  F# Layout: layout and 14 more
::
+$  layout  (list layout-attr)
+$  layout-attr
  $%  [%active-selection p=active-selection]
      [%active-shape p=active-shape]
      [%annotations p=(list annotation)]
      [%auto-size p=?]
      [%auto-type-numbers p=auto-type-numbers:sp]
      [%bar-corner-radius p=val]
      [%bar-gap p=@rd]
      [%bar-group-gap p=@rd]
      [%bar-mode p=bar-mode:sp]
      [%bar-norm p=bar-norm:sp]
      [%box-gap p=@rd]
      [%box-group-gap p=@rd]
      [%box-mode p=box-mode:sp]
      [%calendar p=calendar:sp]
      [%click-anywhere p=?]
      [%click-mode p=(list click-mode:sp)]
      [%colorscale p=default-color-scales]
      [%colorway p=(list color)]
      [%computed p=json]
      [%data-revision p=val]
      [%drag-mode p=drag-mode:sp]
      [%edit-revision p=val]
      [%extend-funnel-area-colors p=?]
      [%extend-icicle-colors p=?]
      [%extend-pie-colors p=?]
      [%extend-sun-burst-colors p=?]
      [%extend-tree-map-colors p=?]
      [%font p=font]
      [%funnel-area-color-way p=(list color)]
      [%funnel-gap p=@rd]
      [%funnel-group-gap p=@rd]
      [%funnel-mode p=funnel-mode:sp]
      [%grid p=layout-grid]
      [%height p=@rd]
      [%hidden-labels p=data]
      [%hover-anywhere p=?]
      [%hover-distance p=@sd]
      [%hover-mode p=hover-mode:sp]
      [%hover-sort p=layout-hover-sort:sp]
      [%hover-subplots p=layout-hover-subplots:sp]
      [%hoverlabel p=hoverlabel]
      [%icicle-color-way p=(list color)]
      [%images p=(list layout-image)]
      [%margin p=margin]
      [%meta p=(many val)]
      [%min-reduced-height p=@rd]
      [%min-reduced-width p=@rd]
      [%mode-bar p=mode-bar]
      [%new-selection p=new-selection]
      [%new-shape p=new-shape]
      [%paper-bg-color p=color]
      [%pie-color-way p=(list color)]
      [%plot-bg-color p=color]
      [%scatter-gap p=@rd]
      [%scatter-mode p=scatter-mode:sp]
      [%select-direction p=select-direction:sp]
      [%selection-revision p=val]
      [%selections p=(list selection)]
      [%separators p=@t]
      [%shapes p=(list shape)]
      [%show-legend p=?]
      [%sliders p=(list slider)]
      [%spike-distance p=@sd]
      [%sun-burst-color-way p=(list color)]
      [%title p=title]
      [%transition p=transition]
      [%tree-map-color-way p=(list color)]
      [%ui-revision p=val]
      [%uniform-text p=uniform-text]
      [%update-menus p=(list update-menu)]
      [%violin-gap p=@rd]
      [%violin-group-gap p=@rd]
      [%violin-mode p=violin-mode:sp]
      [%waterfall-gap p=@rd]
      [%waterfall-group-gap p=@rd]
      [%waterfall-mode p=waterfall-mode:sp]
      [%width p=@rd]
      [%x-axis n=@ud p=linear-axis]
      [%y-axis n=@ud p=linear-axis]
      [%scene n=@ud p=scene]
      [%geo n=@ud p=geo]
      [%map n=@ud p=tile-map]
      [%polar n=@ud p=polar]
      [%ternary n=@ud p=ternary]
      [%smith n=@ud p=smith]
      [%color-axis n=@ud p=color-axis]
      [%legend n=@ud p=legend]
      [%template p=template]
      [%raw key=@t val=json]
  ==
::
::  F# Config: config
::
+$  config  (list config-attr)
+$  config-attr
  $%  [%autosizable p=?]
      [%display-mode-bar p=config-display-mode-bar:sp]
      [%display-notifier p=?]
      [%displaylogo p=?]
      [%double-click p=double-click:sp]
      [%double-click-delay p=@rd]
      [%edit-selection p=?]
      [%editable p=?]
      [%edits p=edits]
      [%fill-frame p=?]
      [%frame-margins p=@rd]
      [%locale p=@t]
      [%locales p=json]
      [%logging p=@ud]
      [%mode-bar-buttons p=(list mode-bar-button:sp)]
      [%mode-bar-buttons-to-add p=(list mode-bar-button:sp)]
      [%mode-bar-buttons-to-remove p=(list mode-bar-button:sp)]
      [%notify-on-logging p=@ud]
      [%plot-gl-pixel-ratio p=@rd]
      [%plotly-server-url p=@t]
      [%queue-length p=@ud]
      [%responsive p=?]
      [%scroll-zoom p=(list scroll-zoom:sp)]
      [%set-background p=val]
      [%show-axis-drag-handles p=?]
      [%show-axis-range-entry-boxes p=?]
      [%show-send-to-cloud p=?]
      [%show-tips p=?]
      [%static-plot p=?]
      [%to-image-button-options p=to-image-button-options]
      [%topojson-url p=@t]
      [%typeset-math p=?]
      [%watermark p=?]
      [%raw key=@t val=json]
  ==
::
+|  %enumerations
::
++  sp
  ::  Enumerations, after Plotly.NET's StyleParam module
  ::
  |%
  +$  align  ?(%left %right %auto)
  +$  angle-ref  ?(%previous %up %north)
  +$  angular-axis-minor-log-labels  ?(%small-digits %complete %none)
  +$  angular-unit  ?(%radians %degrees %gradians)
  +$  annotation-alignment  ?(%left %center %right)
  +$  annotation-ax-ref  ?(%pixel)
  +$  annotation-ay-ref  ?(%pixel)
  +$  annotation-x-ref  ?(%paper)
  +$  annotation-y-ref  ?(%paper)
  +$  arrow-side  ?(%end %start %none)
  +$  aspect-mode  ?(%auto %cube %data %manual)
  +$  auto-range
    $?  %true
      %false
      %reversed
      %min-reversed
      %max-reversed
      %min
      %max
    ==
  +$  auto-type-numbers  ?(%convert-types %strict)
  +$  axis-constraint  ?(%range %domain)
  +$  axis-constraint-direction  ?(%left %center %right %top %middle %bottom)
  +$  axis-type  ?(%auto %linear %date %category %log %multicategory)
  +$  bar-mode  ?(%stack %group %overlay %relative)
  +$  bar-norm  ?(%no-norm %fraction %percent)
  +$  box-mean  ?(%true %sd %false)
  +$  box-mode  ?(%group %overlay)
  +$  box-points  ?(%all %outliers %suspectedoutliers %false)
  +$  box-size-mode  ?(%quartiles %sd)
  +$  branch-values  ?(%remainder %total)
  +$  calendar
    $?  %chinese
      %coptic
      %discworld
      %ethiopian
      %gregorian
      %hebrew
      %islamic
      %jalali
      %julian
      %mayan
      %nanakshahi
      %nepali
      %persian
      %taiwan
      %thai
      %ummalqura
    ==
  +$  camera-projection-type  ?(%perspective %orthographic)
  +$  category-arrangement  ?(%perpendicular %freeform %fixed %snap)
  +$  category-order
    $?  %trace
      %category-ascending
      %category-descending
      %array
      %total-ascending
      %total-descending
      %min-ascending
      %min-descending
      %max-ascending
      %max-descending
      %sum-ascending
      %sum-descending
      %mean-ascending
      %mean-descending
      %geometric-mean-ascending
      %geometric-mean-descending
      %median-ascending
      %median-descending
    ==
  +$  category-tick-anchor  ?(%labels %boundaries)
  +$  cheater-type  ?(%index %value)
  +$  click-mode  ?(%event %select %none)
  +$  click-to-show  ?(%false %onoff %onout)
  +$  color-bar-x-ref  ?(%container %paper)
  +$  color-bar-y-ref  ?(%container %paper)
  +$  color-keyword
    $?  %aliceblue
      %antiquewhite
      %aqua
      %aquamarine
      %azure
      %beige
      %bisque
      %black
      %blanchedalmond
      %blue
      %blueviolet
      %brown
      %burlywood
      %cadetblue
      %chartreuse
      %chocolate
      %coral
      %cornflowerblue
      %cornsilk
      %crimson
      %cyan
      %darkblue
      %darkcyan
      %darkgoldenrod
      %darkgray
      %darkgreen
      %darkgrey
      %darkkhaki
      %darkmagenta
      %darkolivegreen
      %darkorange
      %darkorchid
      %darkred
      %darksalmon
      %darkseagreen
      %darkslateblue
      %darkslategray
      %darkslategrey
      %darkturquoise
      %darkviolet
      %deeppink
      %deepskyblue
      %dimgray
      %dimgrey
      %dodgerblue
      %firebrick
      %floralwhite
      %forestgreen
      %fuchsia
      %gainsboro
      %ghostwhite
      %gold
      %goldenrod
      %gray
      %grey
      %green
      %greenyellow
      %honeydew
      %hotpink
      %indianred
      %indigo
      %ivory
      %khaki
      %lavender
      %lavenderblush
      %lawngreen
      %lemonchiffon
      %lightblue
      %lightcoral
      %lightcyan
      %lightgoldenrodyellow
      %lightgray
      %lightgreen
      %lightgrey
      %lightpink
      %lightsalmon
      %lightseagreen
      %lightskyblue
      %lightslategray
      %lightslategrey
      %lightsteelblue
      %lightyellow
      %lime
      %limegreen
      %linen
      %magenta
      %maroon
      %mediumaquamarine
      %mediumblue
      %mediumorchid
      %mediumpurple
      %mediumseagreen
      %mediumslateblue
      %mediumspringgreen
      %mediumturquoise
      %mediumvioletred
      %midnightblue
      %mintcream
      %mistyrose
      %moccasin
      %navajowhite
      %navy
      %oldlace
      %olive
      %olivedrab
      %orange
      %orangered
      %orchid
      %palegoldenrod
      %palegreen
      %paleturquoise
      %palevioletred
      %papayawhip
      %peachpuff
      %peru
      %pink
      %plum
      %powderblue
      %purple
      %red
      %rosybrown
      %royalblue
      %saddlebrown
      %salmon
      %sandybrown
      %seagreen
      %seashell
      %sienna
      %silver
      %skyblue
      %slateblue
      %slategray
      %slategrey
      %snow
      %springgreen
      %steelblue
      %tan
      %teal
      %thistle
      %tomato
      %turquoise
      %violet
      %wheat
      %white
      %whitesmoke
      %yellow
      %yellowgreen
    ==
  +$  color-model  ?(%rgb %rgba %rgba256 %hsl %hsla)
  +$  colorscale
    $?  %blackbody
      %bluered
      %blues
      %cividis
      %earth
      %electric
      %greens
      %greys
      %hot
      %jet
      %picnic
      %portland
      %rainbow
      %rd-bu
      %reds
      %viridis
      %yl-gn-bu
      %yl-or-rd
    ==
  +$  cone-anchor  ?(%tip %tail %cm %center)
  +$  cone-size-mode  ?(%scaled %absolute %raw)
  +$  config-display-mode-bar  ?(%hover %true %false)
  +$  connector-mode  ?(%spanning %between)
  +$  constrain-text  ?(%inside %outside %both %none)
  +$  constraint-operation
    $?  %equal
      %lesser-than
      %greater-than-or-equal
      %greater-than
      %lesser-than-or-equal
      %inside-inclusive-interval
      %inside-exclusive-interval
      %inside-left-inclusive-interval
      %inside-right-inclusive-interval
      %outside-inclusive-interval
      %outside-left-inclusive-interval
      %outside-right-inclusive-interval
      %outside-exclusive-interval
    ==
  +$  contour-coloring  ?(%fill %heatmap %lines %none)
  +$  contour-type  ?(%levels %constraint)
  +$  coordinate-type  ?(%array %scaled)
  +$  cumulative-direction  ?(%increasing %decreasing)
  +$  currentbin  ?(%include %exclude %half)
  +$  delaunayaxis  ?(%x %y %z)
  +$  dimension-category-order
    $?  %trace
      %category-ascending
      %category-descending
      %array
    ==
  +$  direction  ?(%clockwise %counterclockwise)
  +$  double-click  ?(%false %reset %autosize %reset-autosize)
  +$  drag-mode
    $?  %zoom
      %pan
      %select
      %lasso
      %drawclosedpath
      %drawopenpath
      %drawline
      %drawrect
      %drawcircle
      %orbit
      %turntable
      %false
    ==
  +$  draw-direction  ?(%ortho %horizontal %vertical %diagonal)
  +$  drawing-style  ?(%dash %dashdot %dot %longdash %longdashdot %solid)
  +$  entry-width-mode  ?(%fraction %pixels)
  +$  error-type  ?(%percent %constant %sqrt %data)
  +$  exponent-format  ?(%none %e %ecapital %power %si %b %si-extended)
  +$  fill  ?(%none %tozeroy %tozerox %tonexty %tonextx %toself %tonext)
  +$  fill-gradient-type  ?(%radial %horizontal %vertical %none)
  +$  fill-rule  ?(%evenodd %nonzero)
  +$  font-line-position  ?(%under %over %through %none)
  +$  font-style  ?(%normal %italic)
  +$  font-text-case  ?(%normal %word-caps %upper %lower)
  +$  font-variant
    $?  %normal
      %small-caps
      %all-small-caps
      %all-petite-caps
      %petite-caps
      %unicase
    ==
  +$  font-weight  ?(%normal %bold)
  +$  funnel-mode  ?(%stack %group %overlay)
  +$  geo-fit-bounds  ?(%false %locations %geojson)
  +$  geo-projection-type
    $?  %airy
      %aitoff
      %albers
      %albers-usa
      %august
      %azimuthal-equal-area
      %azimuthal-equidistant
      %baker
      %bertin1953
      %boggs
      %bonne
      %bottomley
      %bromley
      %collignon
      %conic-conformal
      %conic-equal-area
      %conic-equidistant
      %craig
      %craster
      %cylindrical-equal-area
      %cylindrical-stereographic
      %eckert1
      %eckert2
      %eckert3
      %eckert4
      %eckert5
      %eckert6
      %eisenlohr
      %equal-earth
      %equirectangular
      %fahey
      %foucaut
      %foucaut-sinusoidal
      %ginzburg4
      %ginzburg5
      %ginzburg6
      %ginzburg8
      %ginzburg9
      %gnomonic
      %gringorten
      %gringorten-quincuncial
      %guyou
      %hammer
      %hill
      %homolosine
      %hufnagel
      %hyperelliptical
      %kavrayskiy7
      %lagrange
      %larrivee
      %laskowski
      %loximuthal
      %mercator
      %miller
      %mollweide
      %mt-flat-polar-parabolic
      %mt-flat-polar-quartic
      %mt-flat-polar-sinusoidal
      %natural-earth
      %natural-earth1
      %natural-earth2
      %nell-hammer
      %nicolosi
      %orthographic
      %patterson
      %peirce-quincuncial
      %polyconic
      %rectangular-polyconic
      %robinson
      %satellite
      %sinu-mollweide
      %sinusoidal
      %stereographic
      %times
      %transverse-mercator
      %van-der-grinten
      %van-der-grinten2
      %van-der-grinten3
      %van-der-grinten4
      %wagner4
      %wagner6
      %wiechel
      %winkel-tripel
      %winkel3
    ==
  +$  geo-resolution  ?(%r110 %r50)
  +$  geo-scope
    $?  %africa
      %antarctica
      %asia
      %europe
      %north-america
      %oceania
      %south-america
      %usa
      %world
    ==
  +$  gradient-type  ?(%radial %horizontal %vertical %none)
  +$  group-norm  ?(%none %fraction %percent)
  +$  header-align  ?(%left %center %right)
  +$  hist-func  ?(%count %sum %avg %min %max)
  +$  hist-norm  ?(%none %percent %probability %density %probability-density)
  +$  horizontal-align  ?(%left %center %right)
  +$  hover-info
    $?  %x
      %y
      %z
      %text
      %name
      %all
      %none
      %skip
      %r
      %theta
      %location
      %u
      %v
      %w
      %norm
      %lon
      %lat
      %percent-initial
      %percent-previous
      %percent-total
      %label
      %value
      %percent
      %current-path
      %percent-root
      %percent-entry
      %percent-parent
      %color
      %count
      %probability
      %a
      %b
      %real
      %imag
      %c
      %divergence
      %initial
      %delta
      %final
    ==
  +$  hover-mode  ?(%x %y %closest %false %x-unified %y-unified)
  +$  hover-on  ?(%boxes %points %fills %violins %kde %all)
  +$  icicle-count  ?(%branches %leaves)
  +$  indicator-alignment  ?(%left %center %right)
  +$  indicator-delta-position  ?(%top %bottom %left %right)
  +$  indicator-gauge-shape  ?(%angular %bullet)
  +$  indicator-mode  ?(%number %delta %gauge)
  +$  inside-text-anchor  ?(%end %middle %start)
  +$  inside-text-orientation  ?(%horizontal %radial %tangential %auto)
  +$  intensity-mode  ?(%vertex %cell)
  +$  jitter-points  ?(%all %outliers %suspectedoutliers %false)
  +$  layer  ?(%above-traces %below-traces %below %above %between)
  +$  layout-grid-pattern  ?(%independent %coupled)
  +$  layout-grid-row-order  ?(%top-to-bottom %bottom-to-top)
  +$  layout-grid-x-side  ?(%bottom %bottom-plot %top-plot %top)
  +$  layout-grid-y-side  ?(%left %left-plot %right-plot %right)
  +$  layout-hover-sort  ?(%trace %value-descending %value-ascending)
  +$  layout-hover-subplots  ?(%single %overlaying %axis)
  +$  layout-image-sizing  ?(%fill %contain %stretch)
  +$  layout-image-x-ref  ?(%paper)
  +$  layout-image-y-ref  ?(%paper)
  +$  legend-group-double-click  ?(%toggleitem %togglegroup)
  +$  legend-title-click  ?(%toggle %toggleothers %false)
  +$  legend-title-double-click  ?(%toggle %toggleothers %false)
  +$  legend-x-ref  ?(%container %paper)
  +$  legend-y-ref  ?(%container %paper)
  +$  linear-axis-id  ?(%true %false %free %empty)
  +$  linear-axis-minor-log-labels  ?(%small-digits %complete %none)
  +$  linear-axis-mode-bar-disable  ?(%autoscale %zoominout %none)
  +$  linear-axis-show-tick-labels  ?(%start %end %both %none %true %false)
  +$  linear-axis-zero-line-layer  ?(%above-traces %below-traces)
  +$  location-format  ?(%iso3 %usa-states %country-names %geojson-id)
  +$  marker-depth-fade  ?(%true %false %reversed)
  +$  marker-size-mode  ?(%diameter %area)
  +$  marker-symbol
    $?  %circle
      %circle-open
      %circle-dot
      %circle-open-dot
      %square
      %square-open
      %square-dot
      %square-open-dot
      %diamond
      %diamond-open
      %diamond-dot
      %diamond-open-dot
      %cross
      %cross-open
      %cross-dot
      %cross-open-dot
      %x
      %x-open
      %x-dot
      %x-open-dot
      %triangle-up
      %triangle-up-open
      %triangle-up-dot
      %triangle-up-open-dot
      %triangle-down
      %triangle-down-open
      %triangle-down-dot
      %triangle-down-open-dot
      %triangle-left
      %triangle-left-open
      %triangle-left-dot
      %triangle-left-open-dot
      %triangle-right
      %triangle-right-open
      %triangle-right-dot
      %triangle-right-open-dot
      %triangle-ne
      %triangle-ne-open
      %triangle-ne-dot
      %triangle-ne-open-dot
      %triangle-se
      %triangle-se-open
      %triangle-se-dot
      %triangle-se-open-dot
      %triangle-sw
      %triangle-sw-open
      %triangle-sw-dot
      %triangle-sw-open-dot
      %triangle-nw
      %triangle-nw-open
      %triangle-nw-dot
      %triangle-nw-open-dot
      %pentagon
      %pentagon-open
      %pentagon-dot
      %pentagon-open-dot
      %hexagon
      %hexagon-open
      %hexagon-dot
      %hexagon-open-dot
      %hexagon2
      %hexagon2-open
      %hexagon2-dot
      %hexagon2-open-dot
      %octagon
      %octagon-open
      %octagon-dot
      %octagon-open-dot
      %star
      %star-open
      %star-dot
      %star-open-dot
      %hexagram
      %hexagram-open
      %hexagram-dot
      %hexagram-open-dot
      %star-triangle-up
      %star-triangle-up-open
      %star-triangle-up-dot
      %star-triangle-up-open-dot
      %star-triangle-down
      %star-triangle-down-open
      %star-triangle-down-dot
      %star-triangle-down-open-dot
      %star-square
      %star-square-open
      %star-square-dot
      %star-square-open-dot
      %star-diamond
      %star-diamond-open
      %star-diamond-dot
      %star-diamond-open-dot
      %diamond-tall
      %diamond-tall-open
      %diamond-tall-dot
      %diamond-tall-open-dot
      %diamond-wide
      %diamond-wide-open
      %diamond-wide-dot
      %diamond-wide-open-dot
      %hourglass
      %hourglass-open
      %bowtie
      %bowtie-open
      %circle-cross
      %circle-cross-open
      %circle-x
      %circle-x-open
      %square-cross
      %square-cross-open
      %square-x
      %square-x-open
      %diamond-cross
      %diamond-cross-open
      %diamond-x
      %diamond-x-open
      %cross-thin
      %cross-thin-open
      %x-thin
      %x-thin-open
      %asterisk
      %asterisk-open
      %hash
      %hash-open
      %hash-dot
      %hash-open-dot
      %y-up
      %y-up-open
      %y-down
      %y-down-open
      %y-left
      %y-left-open
      %y-right
      %y-right-open
      %line-ew
      %line-ew-open
      %line-ns
      %line-ns-open
      %line-ne
      %line-ne-open
      %line-nw
      %line-nw-open
      %arrow-up
      %arrow-up-open
      %arrow-down
      %arrow-down-open
      %arrow-left
      %arrow-left-open
      %arrow-right
      %arrow-right-open
      %arrow-bar-up
      %arrow-bar-up-open
      %arrow-bar-down
      %arrow-bar-down-open
      %arrow-bar-left
      %arrow-bar-left-open
      %arrow-bar-right
      %arrow-bar-right-open
      %arrow
      %arrow-open
      %arrow-wide
      %arrow-wide-open
    ==
  +$  method  ?(%restyle %relayout %animate %update %skip)
  +$  mirror  ?(%true %ticks %false %all %allticks)
  +$  mode  ?(%lines %markers %text %none)
  +$  mode-bar-button
    $?  %to-image
      %download-json
      %send-chart-to-cloud
      %zoom2d
      %pan2d
      %select2d
      %lasso2d
      %drawclosedpath
      %drawopenpath
      %drawline
      %drawrect
      %drawcircle
      %eraseshape
      %zoom-in-2d
      %zoom-out-2d
      %auto-scale-2d
      %reset-scale-2d
      %hover-closest-cartesian
      %hover-compare-cartesian
      %zoom3d
      %pan3d
      %orbit-rotation
      %table-rotation
      %reset-camera-default-3d
      %reset-camera-last-save-3d
      %hover-closest-3d
      %zoom-in-geo
      %zoom-out-geo
      %reset-geo
      %hover-closest-geo
      %hover-closest-pie
      %reset-sankey-group
      %toggle-hover
      %reset-views
      %toggle-spikelines
      %reset-view-map
      %zoom-in-map
      %zoom-out-map
    ==
  +$  new-selection-mode  ?(%immediate %gradual)
  +$  orientation  ?(%v %h)
  +$  parallel-categories-hoveron  ?(%category %color %dimension)
  +$  pathbar-edge-shape
    $?  %arrow-right
      %arrow-left
      %straight
      %slash
      %back-slash
    ==
  +$  pattern-fill-mode  ?(%replace %overlay)
  +$  pattern-shape
    $?  %none
      %diagonal-ascending
      %diagonal-descending
      %x
      %horizontal-lines
      %vertical-lines
      %checked
      %dots
    ==
  +$  period-alignment  ?(%start %middle %end)
  +$  polar-grid-shape  ?(%circular %linear)
  +$  quartile-method  ?(%linear %exclusive %inclusive)
  +$  quiver-anchor  ?(%tip %tail %center)
  +$  quiver-arrow-ref  ?(%paper %data)
  +$  quiver-length-mode  ?(%scaled %raw)
  +$  radial-axis-minor-log-labels  ?(%small-digits %complete %none)
  +$  range-mode  ?(%normal %tozero %nonnegative %auto %fixed %match)
  +$  rangebreak-pattern  ?(%day-of-week %hour %no-pattern)
  +$  sankey-direction  ?(%forward %reversed)
  +$  sankey-links-hover-info  ?(%all %none %skip)
  +$  sankey-links-sort  ?(%auto %input)
  +$  sankey-node-align  ?(%justify %left %right %center)
  +$  sankey-nodes-hover-info  ?(%all %none %skip)
  +$  sankey-nodes-sort  ?(%auto %input)
  +$  scale-anchor  ?(%false)
  +$  scale-mode  ?(%width %count)
  +$  scatter-mode  ?(%group %overlay)
  +$  scatter-polar-hover-on  ?(%points %fills)
  +$  scroll-zoom  ?(%cartesian %gl3d %geo %map %true %false)
  +$  select-direction  ?(%h %v %d %any)
  +$  selection-type  ?(%rect %path)
  +$  selection-xref  ?(%paper)
  +$  selection-yref  ?(%paper)
  +$  shape  ?(%linear %hspline %spline %hv %vh %hvh %vhv)
  +$  shape-size-mode  ?(%scaled %pixel)
  +$  shape-type  ?(%circle %rect %path %line)
  +$  shape-visible  ?(%true %false %legendonly)
  +$  shape-xref  ?(%paper)
  +$  shape-yref  ?(%paper)
  +$  show-exponent  ?(%all %first %last %none)
  +$  show-tick-option  ?(%all %first %last %none)
  +$  side  ?(%right %top %bottom %left %top-left %top-center %top-right)
  +$  smooth-alg  ?(%fast %best %false)
  +$  sort-algorithm  ?(%forward %backward)
  +$  span-mode  ?(%soft %hard %manual)
  +$  spike-mode  ?(%toaxis %across %marker)
  +$  spike-snap  ?(%data %cursor %hovered-data)
  +$  stack-gaps  ?(%infer-zero %interpolate)
  +$  sunburst-count  ?(%branches %leaves)
  +$  surface-axis  ?(%no-surface-axis %x %y %z)
  +$  surface-pattern  ?(%a %b %c %d %e %all %odd %even)
  +$  text-info
    $?  %label
      %text
      %percent-initial
      %percent-previous
      %percent-total
      %value
      %none
      %percent
      %current-path
      %percent-root
      %percent-entry
      %percent-parent
      %initial
      %delta
      %final
    ==
  +$  text-position
    $?  %inside
      %outside
      %auto
      %none
      %top-left
      %top-center
      %top-right
      %middle-left
      %middle-center
      %middle-right
      %bottom-left
      %bottom-center
      %bottom-right
      %start
      %middle
      %end
    ==
  +$  tick-auto-margin  ?(%height %width %left %right %top %bottom %true %false)
  +$  tick-label-mode  ?(%instant %period)
  +$  tick-label-overflow  ?(%allow %hide-past-div %hide-past-domain)
  +$  tick-label-position
    $?  %outside
      %inside
      %outside-top
      %inside-top
      %outside-left
      %inside-left
      %outside-right
      %inside-right
      %outside-bottom
      %inside-bottom
      %empty
      %top
      %bottom
    ==
  +$  tick-mode  ?(%auto %linear %array %sync)
  +$  tick-options  ?(%outside %inside %empty)
  +$  tile-map-fit-bounds  ?(%false %locations)
  +$  tile-map-layer-source-type  ?(%geojson %vector %raster %image)
  +$  tile-map-layer-symbol-placement  ?(%point %line %line-center)
  +$  tile-map-layer-type  ?(%circle %line %fill %symbol %raster)
  +$  tile-map-style
    $?  %open-street-map
      %white-bg
      %carto-positron
      %carto-darkmatter
      %stamen-terrain
      %stamen-toner
      %stamen-watercolor
      %basic
      %streets
      %outdoors
      %light
      %dark
      %satellite
      %satellite-streets
    ==
  +$  tiling-flip  ?(%x %y)
  +$  time-step  ?(%month %year %day %hour %minute %second %all)
  +$  time-step-mode  ?(%backward %todate)
  +$  title-align  ?(%left %center %right)
  +$  title-position
    $?  %top-left
      %top-center
      %top-right
      %middle-center
      %bottom-left
      %bottom-center
      %bottom-right
    ==
  +$  title-x-ref  ?(%container %paper)
  +$  title-y-ref  ?(%container %paper)
  +$  to-image-button-options-format  ?(%png %jpeg %webp %svg %full-json)
  +$  trace-group-click-options  ?(%toggleitem %togglegroup)
  +$  trace-item-click-options  ?(%toggle %toggleothers %false)
  +$  trace-item-sizing  ?(%trace %constant)
  +$  trace-order  ?(%reversed %grouped %normal)
  +$  transition-easing
    $?  %linear
      %quad
      %cubic
      %sin
      %exp
      %circle
      %elastic
      %back
      %bounce
      %linear-in
      %quad-in
      %cubic-in
      %sin-in
      %exp-in
      %circle-in
      %elastic-in
      %back-in
      %bounce-in
      %linear-out
      %quad-out
      %cubic-out
      %sin-out
      %exp-out
      %circle-out
      %elastic-out
      %back-out
      %bounce-out
      %linear-in-out
      %quad-in-out
      %cubic-in-out
      %sin-in-out
      %exp-in-out
      %circle-in-out
      %elastic-in-out
      %back-in-out
      %bounce-in-out
    ==
  +$  transition-ordering  ?(%layout-first %traces-first)
  +$  treemap-count  ?(%branches %leaves)
  +$  treemap-tiling-packing
    $?  %squarify
      %binary
      %dice
      %slice
      %slice-dice
      %dice-slice
    ==
  +$  uniform-text-mode  ?(%false %hide %show)
  +$  unit-mode  ?(%fraction %pixels)
  +$  update-menu-direction  ?(%left %right %up %down)
  +$  update-menu-type  ?(%dropdown %buttons)
  +$  update-method  ?(%restyle %relayout %animate %update %skip)
  +$  vertical-align  ?(%top %middle %bottom)
  +$  violin-mode  ?(%group %overlay)
  +$  violin-quartile-method  ?(%linear %exclusive %inclusive)
  +$  violin-side  ?(%both %positive %negative)
  +$  visible  ?(%true %false %legendonly)
  +$  waterfall-mode  ?(%group %overlay)
  +$  x-anchor-position  ?(%auto %left %center %right)
  +$  y-anchor-position  ?(%auto %top %middle %bottom)
  --
--
