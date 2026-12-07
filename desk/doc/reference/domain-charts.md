# Domain Charts

The eleven domain constructors are available through `/+  lib=plot`: `pie`, `doughnut`, `funnel-area`, `sunburst`, `treemap`, `icicle`, `parallel-coord`, `parallel-categories`, `sankey`, `table`, and `indicator`. They return `chart:plot` values and accept a trace attribute list as the last argument. See [Data and chart types](data-and-chart-types.md#constructors) for every signature.

## Contents

- [Options and placement](#options-and-placement)
- [Pie, doughnut, and funnel area](#pie-doughnut-and-funnel-area)
- [Hierarchies](#hierarchies)
- [Parallel dimensions](#parallel-dimensions)
- [Sankey flows](#sankey-flows)
- [Tables](#tables)
- [Indicators](#indicators)

## Options and placement

Options merge into constructor defaults: nested objects merge; scalar and array settings replace. Use nested attributes for Plotly.NET's flattened options, such as `%marker` colors, `%line` color scales, `%gauge` shape, and `%delta` reference. Omitted styles do not create empty marker, line, pattern, tiling, or pathbar objects.

These charts use trace `%domain` settings rather than Cartesian x/y axes for placement. Use `grid:lib` for separate cells or set a trace's domain explicitly. Combining charts alone does not give them separate panels; see [Composition](composition.md).

No new statistical completion pass is needed for these constructors. The renderer lays out the supplied data. Constructors do not check all relationships between arrays, hierarchy references, or node indices.

## Pie, doughnut, and funnel area

`pie:lib`, `doughnut:lib`, and `funnel-area:lib` take `values=data:plot` followed by trace options. Supply `%labels` in the options and keep labels aligned with values. Doughnut returns a `%pie` trace with hole 0.4; an explicit `%hole` option replaces that default. There is no doughnut mold.

```hoon
/-  plot
/+  lib=plot
^-  chart:plot
%+  doughnut:lib  [%rd ~[.~3 .~1 .~2]]
:~  [%labels %t ~['Apples' 'Pears' 'Plums']]
    [%hole .~0.5]
==
```

Section colors belong in the trace's `%marker` attributes. `funnel-area` is a domain chart with values and labels, distinct from `funnel:lib`, which takes x and y series.

## Hierarchies

`sunburst:lib`, `treemap:lib`, and `icicle:lib` take labels, parents, and options. Labels and parents normally use `%t` data. An empty parent string `''` identifies a root. Without `%ids`, parents refer to unique labels; when `%ids` is supplied, parents refer to those string IDs instead.

For example, labels `~['All' 'A' 'B']` with parents `~['' 'All' 'All']` describe two children beneath one root. Pass each list as `%t` data. Supply `%values` in options when values determine the sizes. Keep labels, parents, IDs, and values aligned and ensure every non-root parent exists.

`%branch-values %total` treats a branch value as including its descendants; `%branch-values %remainder` treats it as the branch's own additional value. Choose values consistent with that interpretation. Repeated labels need unique IDs to avoid ambiguous parent references.

## Parallel dimensions

Both `parallel-coord:lib` and `parallel-categories:lib` take `(list dimension:plot)` followed by their trace options. Each dimension supplies `%values` and optionally `%label`. Use numeric values for parallel coordinates and category values for parallel categories.

For example, `~[[%label 'Height'] [%values %rd ~[.~160 .~175 .~182]]]` is one numeric dimension. Keep observations aligned across dimensions. The shared dimension mold has settings for several trace families, so choose attributes appropriate to the target chart. Line colors and color scales belong in the trace's nested `%line` options.

## Sankey flows

`sankey:lib` takes `sankey-nodes:plot`, `sankey-links:plot`, and trace options. Nodes use `%label`; links use `%source`, `%target`, and `%value`. Source and target values are zero-based integer indices into the node list, not labels. Keep link arrays aligned and use indices within the node count.

```hoon
/-  plot
/+  lib=plot
^-  chart:plot
=/  nodes  ^-  sankey-nodes:plot
  ~[[%label %t ~['Input' 'Output']]]
=/  links  ^-  sankey-links:plot
  :~  [%source %rd ~[.~0]]
      [%target %rd ~[.~1]]
      [%value %rd ~[.~5]]
  ==
(sankey:lib nodes links ~)
```

Node and link styling goes into their respective attribute lists. Trace options can also merge `%node` or `%link` settings into those objects.

## Tables

`table:lib` takes `header:plot`, `table-cells:plot`, and trace options. Header `%values` supplies column headings. Cell `%values` is **column-major**: each inner list is a column, not a row. Keep column lengths equal.

```hoon
/-  plot
/+  lib=plot
^-  chart:plot
=/  headings  ^-  header:plot
  ~[[%values %t ~['Fruit' 'Orders']]]
=/  columns  ^-  table-cells:plot
  :~  :-  %values
      :-  %val2
      :~  ~[[%t 'Apples'] [%t 'Pears']]
          ~[[%n .~12] [%n .~8]]
      ==
  ==
(table:lib headings columns ~)
```

This produces two rows: Apples/12 and Pears/8. Header and cell formatting, fill, font, and line styles belong in their corresponding objects. The constructor displays supplied data; it does not query a database or import files.

## Indicators

`indicator:lib` takes an `@rd` value, a list of modes, and `indicator:plot` options. Modes are `%number`, `%delta`, and `%gauge`, combined as needed. For example, with `/+  lib=plot` imported:

```hoon
%^  indicator:lib  .~42  ~[%number %delta]
~[[%delta ~[[%reference .~40]]]]
```

`%number` shows the value; `%delta` compares it with the nested `%reference`. Use `%relative` within `%delta` for relative change. `%gauge` adds a visual axis; configure it through the `%gauge` object's shape, axis, steps, and threshold settings. Number formatting belongs in `%number` options.

[Reference](../reference.md) · [Users Guide](../users-guide.md)
