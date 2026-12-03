# Chart Documents

A chart document is a Hoon file in the `%plot` desk that produces a chart.
The workbench edits and runs it. This chapter describes the planned document
format; the compiler is not implemented.

## Contents

- [Shape](#shape)
- [Imports](#imports)
- [Evaluation](#evaluation)
- [Limits](#limits)
- [Errors](#errors)

## Shape

A document is a Hoon expression with a normal Ford prelude. Its product must
nest under `chart:plot`:

```hoon
/-  plotly
/+  plot
%+  pipe:plot
  (point:plot [%rd ~[.~0 .~5 .~10]] [%rd ~[.~18 .~21 .~23]] ~)
:~  (with-title:plot 'Temperature')
    (with-x-axis-style:plot 'Minutes')
==
```

The first line imports the generated plotly molds. The second imports the
Plot library. The expression builds a chart, then applies two transform arms.

## Imports

Only the `%plot` desk is available. A document may import molds from
`sur/plotly` and `sur/plot`, and arms from `lib/plot`. The compiler pins the
desk revision, so a document builds against one revision. A document cannot
import from other desks in the first release.

## Evaluation

The compiler checks the source, reads its imports at the pinned revision,
compiles it, and checks that the product nests under `chart:plot`. Evaluation
then serializes the chart to plotly.js JSON.

A document receives no ship data, no entropy, no clock, and no scry. Its
result depends only on its source and its imports.

Evaluation runs when a `%run` command is poked or when the workbench's Run
button is pressed. Auto-run is a setting, off by default. Only one evaluation
runs at a time; a newer run from the same client replaces its queued one.

## Limits

- Source size is bounded. The bound is planned as a configuration value.
- Compilation and evaluation share a CPU limit. Exceeding it aborts the run.
- The ship is blocked while a run is evaluated. Keep documents small.
- An aborted run is not retried. Its error explains the limit.

## Errors

| Error | Cause |
|---|---|
| `syntax` | The source does not parse |
| `type` | The product does not nest under `chart:plot` |
| `scry` | The document reads ship state, which it may not do |
| `limit` | The CPU or size limit was reached |
| `cancelled` | A `%cancel` command or a newer run stopped it |
| `interrupted` | The runtime aborted the run |

Each error carries the document path and a line and column where available.

[Reference](../reference.md) · [Users Guide](../users-guide.md)
