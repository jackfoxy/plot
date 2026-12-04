# Gall API

`%plot` evaluates chart documents through `%run`, cancels jobs through
`%cancel`, and accepts `%settings`. Results arrive on `/result/[uid]`.
Named-chart storage, chart-list subscriptions, and chart scries remain pending.

## Contents

- [Current interface](#current-interface)
- [Commands](#commands)
- [Results](#results)
- [Settings](#settings)
- [Queue and cancellation](#queue-and-cancellation)
- [Errors](#errors)
- [Pending named-chart API](#pending-named-chart-api)

## Current interface

Two agents run from the `%plot` desk. `%plot-web` owns `/apps/plot`: Eyre
serves its static assets from its response cache, authentication required,
and its only poke is `%handle-http-request`. The `/http-response/...` watch
belongs to that HTTP integration, not to chart result delivery.

`%plot` binds no HTTP routes. Its commands and result subscriptions accept
only callers on the local ship. Pokes use `%plot-command`; `%noun` is also
accepted when its payload fits `command:plot`. Both `%plot-command` and
`%plot-update` marks exist, with noun conversion only; JSON conversion is
not implemented.

Saved state is an empty named-chart map and settings. It is unversioned:
loading retains a saved value when it fits the current mold, otherwise
starts with defaults. Active and queued jobs are not saved or resumed.

## Commands

Payloads use `command:plot` from `sur/plot.hoon`:

| Payload | Effect |
|---|---|
| `[%run uid source]` | Queue document evaluation |
| `[%cancel uid]` | Cancel an active or queued request if found |
| `[%settings settings]` | Replace settings after validating the CPU limit |

`uid` is `@ta`. Use a fresh identifier for each request so results and
cancellation remain unambiguous. `source:plot` is `[path=path text=@t]`:
the text is the complete Hoon document, and the path identifies it for
errors and queued-run replacement. `%run` evaluates the supplied text;
it does not read that document from the path or save it to Clay.

For example, with `source-text` bound to the document's `@t` text, the
payload is `[%run ~.temperature-1 [/charts/temperature/hoon source-text]]`.
See [Documents](documents.md) for imports, product checks, and limits.

## Results

1. Watch `/result/[uid]` on the local `%plot` agent and wait for a successful
   watch acknowledgement.
2. Poke `%plot-command` with the matching `%run` payload.
3. Receive a `%plot-update` fact containing one of the results below.
4. The agent kicks the subscription after sending the result.

| `update:plot` payload | Meaning |
|---|---|
| `[%result uid [%& figure]]` | Success; `figure` is a `json` noun |
| `[%result uid [%| errors]]` | Failure; `errors` is `(list located:plot)` |

A poke acknowledgement is not the evaluation result. Queue refusal,
replacement, and cancellation are also delivered as failure results.
Results are not retained for replay: subscribe before submitting, and do
not automatically resubscribe after the terminal kick. A successful run
returns a figure without storing a named chart or creating a preview.

## Settings

`settings:plot` has four fields in this order:

| Field | Mold | Default | Current effect |
|---|---|---|---|
| `auto-run` | `?` | `|` | Stored; automatic workbench runs are pending |
| `limit` | `@dr` | `~s5` | CPU limit; accepted range `~s1` through `~m1`, inclusive |
| `remote-tiles` | `?` | `|` | Stored for future map network controls |
| `remote-symbols` | `?` | `|` | Stored for future map network controls |

For example, `[%settings [| ~s10 | |]]` sets a ten-second limit and leaves
all flags off. The command replaces the whole settings value. Invalid
limits fail the poke. Settings changes use the poke acknowledgement and
have no result subscription. The limit applies to the runner's parse step
and its compile/evaluate/encode step; it is not a total wall-clock deadline
for queueing and import reads.

## Queue and cancellation

One job is active at a time, with up to 16 queued jobs. A newer run with
the same source path replaces queued runs for that path and sends their
subscribers `replaced by a newer run`; it does not replace the active run.
A full queue refuses the new request with `the evaluation queue is full`.

Cancellation removes a matching queued or active job and sends `cancelled`
on that request's result path. If no job matches, cancellation is a no-op
and emits no result. A cancel poke cannot interrupt a currently executing
Urbit event; the CPU limit bounds the evaluation step.

A runtime-aborted evaluation is reported on a subsequent tick and is never
retried automatically. Reloading the agent clears its jobs without replaying
results; callers must submit a new request if they still need an evaluation.

## Errors

`located:plot` is `[path=path row=@ud col=@ud text=@t]`. Rows and columns
are 1-based. Syntax and compile errors use source locations when available;
errors without a more precise location use row 1, column 1. Queue refusal,
replacement, and cancellation currently use path `/`, row 1, column 1.

Diagnostics include syntax and import failures, unknown tags or enum values,
a product that is not a chart, blocked scries, source/figure size limits,
and evaluation failures. Runtime aborts distinguish an exceeded CPU limit
from an out-of-memory or interrupted evaluation. Error text is descriptive;
there is no separate stable error-code enum. See [Documents](documents.md).

## Pending named-chart API

The following command variants exist in `command:plot` but are not handled:

| Action | Intended effect |
|---|---|
| `%put` | Store a named chart |
| `%patch` | Change a named chart |
| `%add-traces` | Append traces to a named chart |
| `%delete` | Remove a named chart |

`/x/charts` and `/x/chart/[name]` scries and `/charts` and `/chart/[name]`
subscriptions are also pending. Their molds do not make those endpoints
callable. The current agent rejects unsupported commands and paths.

[Reference](../reference.md) · [Users Guide](../users-guide.md)
