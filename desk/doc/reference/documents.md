# Chart Documents

Chart source can now produce a `chart:plot` using the implemented molds.
The workbench document editor, compiler, and Run action are still pending.

## Contents

- [Chart source](#chart-source)
- [Planned workbench behavior](#planned-workbench-behavior)
- [Checking chart input](#checking-chart-input)

## Chart source

This example builds trace attributes directly and uses the core library
for layout and template transforms:

```hoon
/-  plot
/+  lib=plot
^-  chart:plot
=/  readings  ^-  scatter:plot
  :~  [%x %rd ~[.~0 .~5 .~10 .~15]]
      [%y %rd ~[.~18 .~21 .~23 .~22]]
      [%mode ~[%lines %markers]]
      [%name 'Room A']
  ==
=/  chart  ^-  chart:plot
  [~[[%scatter readings]] ~ ~ ~ ~]
%+  pipe:lib  chart
:~  (with-title:lib 'Temperature')
    (with-x-axis:lib 1 ~[[%title ~[[%text 'Minutes']]]])
    (with-y-axis:lib 1 ~[[%title ~[[%text 'Degrees C']]]])
    (with-template:lib plotly:templates:lib)
==
```

Its product is a chart noun, not HTML, JSON, or an image. Use normal desk build
tooling to evaluate chart source until Plot's document runner is implemented.
Use `/+  lib=plot` for transforms and `/+  pj=plot-json` for encoding and
decoding. Molds remain in `/-  plot`; there is no `sur/plotly.hoon`. See
[Core library](core-library.md) and [Output](output.md).

## Planned workbench behavior

Documents will be Clay files in the `%plot` desk. The planned runner will
read imports at a pinned desk revision, evaluate the document on the ship,
check its chart product, and serialize it for the browser.

Run and Cancel, queued jobs, automatic runs, source-size checks, and CPU limits
are not implemented yet. Neither the editor nor an agent command currently
executes chart source. No document error mark or stable error taxonomy exists.

## Checking chart input

Check individual traces and style objects before assembling a large chart.
A misspelled scatter mode such as `%linez` fails the mold check. A mismatched
coordinate count or an out-of-range style value can still fit the mold.

Full `layout` or `chart` type errors can be expensive to print because the
recursive types are large. The unit-0 development checks reported this
behavior; the planned runner's compact diagnostics are not available yet.
Avoid repeatedly printing the entire expected chart type while investigating
a small attribute error.

[Reference](../reference.md) · [Users Guide](../users-guide.md)
