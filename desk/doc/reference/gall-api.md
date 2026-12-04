# Gall API

`%plot` evaluates chart documents through `%run`, cancels jobs through
`%cancel`, and accepts `%settings`. Results arrive on `/result/[uid]`;
`/x/settings` returns saved settings. `%plot-web` provides the workbench
HTTP API. Named-chart storage, chart-list subscriptions, and chart scries
remain pending.

## Contents

- [Current interface](#current-interface)
- [Commands](#commands)
- [Results](#results)
- [Settings](#settings)
- [Workbench HTTP API](#workbench-http-api)
- [Queue and cancellation](#queue-and-cancellation)
- [Errors](#errors)
- [Pending named-chart API](#pending-named-chart-api)

## Current interface

Two agents run from the `%plot` desk. `%plot-web` owns `/apps/plot` and
requires an authenticated ship session. It builds the page for each GET
with current settings; the page is not cached. Other static assets use
Eyre's response cache. `doc.toc` is served separately with its documentation
hash. Its Gall poke is `%handle-http-request`, dispatching the HTTP routes
below. The `/http-response/...` watch belongs to HTTP integration, not to
chart result delivery.

`%plot` binds no HTTP routes. Its commands and result subscriptions accept
only callers on the local ship. Pokes use `%plot-command`; `%noun` is also
accepted when its payload fits `command:plot`. Both `%plot-command` and
`%plot-update` marks exist, with noun conversion only; JSON conversion is
not implemented. The web routes use their own JSON request/reply shapes;
they do not add JSON conversion to these Gall marks.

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
returns a figure after ship-side statistical completion, without storing
a named chart. Histogram and other supported statistical traces can have
precomputed forms in that figure; see [Statistics](statistics.md). When called through the
workbench, `%plot-web` prepares that figure for Preview.

## Settings

Scry `%plot` at `/x/settings` to read the current `settings:plot` noun.
The response cage uses the `%noun` mark. The page uses this read to show
current settings when it is built. There is no settings-change subscription.

`settings:plot` has four fields in this order:

| Field | Mold | Default | Current effect |
|---|---|---|---|
| `auto-run` | `?` | `|` | Enables workbench runs after editor changes |
| `limit` | `@dr` | `~s5` | CPU limit; accepted range `~s1` through `~m1`, inclusive |
| `remote-tiles` | `?` | `|` | Stored for future map network controls |
| `remote-symbols` | `?` | `|` | Stored for future map network controls |

For example, `[%settings [| ~s10 | |]]` sets a ten-second limit and leaves
all flags off. The command replaces the whole settings value. Invalid
limits fail the poke. Settings changes use the poke acknowledgement and
have no result subscription. The limit applies to the runner's parse step
and its compile/evaluate/encode step, including statistical completion.
It is not a total wall-clock deadline for queueing and import reads.

## Workbench HTTP API

All five routes are POSTs under `/apps/plot`, served by `%plot-web` with an
authenticated local ship session. Send JSON with
`Content-Type: application/json`. These routes support the browser workflow;
the noun Gall protocol above remains available to other local agents.

| Route | Request fields | Effect |
|---|---|---|
| `/files` | urui file request: `op` and its operation fields | Browse, load, save, or delete `.hoon` documents under `/charts` in `%plot` |
| `/run` | `tab`, `path`, `text`, `theme` | Evaluate editor text and hold the response until completion or closure |
| `/cancel` | `tab` | Close outstanding runs for that tab and send `%cancel` to `%plot` |
| `/figure` | `tab`, `theme` | Mark the tab shown and return its last good figure, themed, or null |
| `/settings` | `autoRun`, `limit`, `remoteTiles`, `remoteSymbols` | Save settings; respond after `%plot` acknowledges the poke |

`tab` is the document tab identifier, and `theme` is `"light"` or `"dark"`.
For `/run`, `text` is the full source string and `path` is either null for
a draft or an array of path segments relative to `/charts`, ending in
`"hoon"`. For example, `["temperature", "hoon"]` identifies
`/charts/temperature/hoon`. Drafts use `/draft/[tab]/hoon` for diagnostics
and queue replacement. Running does not save the source.

`/settings` takes three booleans and a whole-number `limit` in seconds,
from 1 to 60. For example:

```json
{"autoRun": false, "limit": 5, "remoteTiles": false, "remoteSymbols": false}
```

A successful settings response is `{"status":"ok","message":"Saved"}`.
Invalid request fields or refused settings return HTTP 400; unauthenticated
requests return 403. An evaluation failure is a run reply with
`status: "error"`, normally HTTP 200, so callers must check the reply body.

### Run replies and preview state

| Reply fields | Meaning |
|---|---|
| `status: "ok"`, `message`, `figure` | Successful run; figure is ready to render |
| `status: "error"`, `message`, `diagnostic` | Failure; diagnostic is null or `{line, column, message}` |
| `status: "cancelled"`, `message` | Cancelled run |
| `status: "stale"` | Superseded run or a result for a tab no longer shown; do not apply it |

Diagnostic coordinates are 1-based. The message contains the errors as
text; the diagnostic contains the first located error. The browser keeps
the last good figure when a run fails.

`/run` stays open until a result, a newer run for the same tab, cancellation,
client disconnect, or a five-minute timeout. `%plot-web` handles the Gall
subscription and request identifier. Starting a newer run cancels the old
open run for that tab and answers it `stale`; a result for an inactive tab
is also answered `stale`. This filtering happens on the ship. The HTTP
timeout is separate from the evaluation CPU limit.

`/figure` replies with `figure` and `message` fields: a themed figure with
`"Ready"`, or null with `"No chart"`. It does not evaluate the document.
The web agent retains one last successful figure for each of up to 16 tabs,
including successful results received while a tab is inactive. Tab switches,
theme changes, and page reloads can reuse those figures. The cache is
transient and is cleared when `%plot-web` reloads.

When a figure has no `layout.template`, the ship supplies the `plotly`
template in light mode or `dark` in dark mode. An explicit document template
is left intact. Preview rendering and resizing happen in the browser.

### Document files

`/files` uses the urui file protocol and the `chart` store. `browse` takes
`scope`; `load` takes `path`; `save` takes `path` and `text`, with optional
`base` and `overwrite`; `delete` takes `path` and optional `base`. `base`
is the prior content hash string, or null/absent when none is supplied;
`overwrite` is a boolean, default false. Paths are arrays relative to
`/charts`, with the mark as the last segment; the root browse scope is `[]`.
Saved Hoon source is stored as a cord in Clay.

The file service validates paths and checks saved content after Clay writes.
Existing-file and changed-file conflicts use HTTP 409 and are handled by
urui's save/overwrite dialogs. File persistence is separate from the web
agent's transient figure cache and the pending named-chart API.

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
