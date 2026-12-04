# Chart Documents

The document runner compiles Hoon source on the ship, checks its chart
product, and returns figure JSON through the Gall API. The browser document
editor, Run/Cancel controls, and preview remain pending.

## Contents

- [Chart source](#chart-source)
- [Running a document](#running-a-document)
- [Limits and jobs](#limits-and-jobs)
- [Pending workbench](#pending-workbench)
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

The source produces a chart noun. The runner checks that product and
encodes it as figure JSON before returning the result.
Use `/+  lib=plot` for transforms and `/+  pj=plot-json` for encoding and
decoding. Molds remain in `/-  plot`; there is no `sur/plotly.hoon`. See
[Core library](core-library.md) and [Output](output.md).

## Running a document

Subscribe to `/result/[uid]` before submitting `%run` to `%plot`. Supply
both the source text and a path identifying the document; the runner does
not read or save the document at that path. See [Gall API](gall-api.md) for
payloads and the fact-then-kick result protocol.

The prelude supports `/-` imports followed by `/+` imports. Import entries
may use `name`, `face=name`, or `*name`; keep the large Plot molds faced as
`/-  plot`. Other prelude forms are unsupported. No imports are inserted
automatically. Imports come from the `%plot` desk at one pinned Clay
revision for the run, so they cannot mix revisions during evaluation.

Documents cannot scry ship data. There is no supplied ship clock, entropy,
or arbitrary data-source access; put data in the source for now. A document
must produce a value that fits `chart:plot`, not an HTML page, figure JSON,
or a gate waiting for arguments. Constructors such as `point:lib` remain
pending; the attribute-list example above works with the current library.

## Limits and jobs

| Limit | Value |
|---|---|
| Source text | At most 256 KiB |
| Encoded figure JSON text | At most 8 MiB |
| CPU limit | Default 5 seconds; configurable from 1 second to 1 minute |
| Queue | At most 16 waiting jobs, with one active job |

The CPU limit bounds the parse step and the compile/evaluate/encode step,
not total queue and import-read time. A newer run replaces queued runs with
the same source path; an active run continues unless cancelled or stopped.
Cancellation takes effect when the agent can process the poke. An aborted
job is reported and removed, never retried automatically. Jobs are transient
and do not resume after an agent reload.

## Pending workbench

The browser's Documents, Chart, and Preview panes are still empty. Clay-backed
document editing and saving, Run/Cancel controls, automatic runs, settings
controls, and rendering the returned figure are workbench work still to come.
The agent API can evaluate a document now without that browser integration.

## Checking chart input

Failures return a list of `located:plot` values: path, 1-based row and
column, and diagnostic text. Syntax and compilation failures locate the
source problem when possible. Runtime failures, blocked scries, and size
or CPU limits may use row 1, column 1 as a fallback rather than an exact
source location.

The runner suppresses the compiler's enormous `-need` and `-have` type
renderings. It retains compact messages and uses the schema table to name
unknown trace kinds, attributes, or enum values. For example, a misspelled
mode such as `%linez` can be identified without printing the chart mold.
Errors are text diagnostics, not a stable set of error tags.

A successful product check does not validate paired coordinate lengths,
numeric ranges, or every style's suitability for a trace. Check those
relationships yourself. When using normal Hoon tooling outside the runner,
large chart type errors can still be expensive to print; inspect smaller
trace or style objects first.

[Reference](../reference.md) · [Users Guide](../users-guide.md)
