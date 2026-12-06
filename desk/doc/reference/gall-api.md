# Gall API

`%plot` evaluates chart documents through `%run`, cancels jobs through
`%cancel`, and accepts `%settings`. Results arrive on `/result/[uid]`;
`/x/settings` returns saved settings. `%plot-web` provides the workbench
HTTP API. Local agents can also publish persistent named figures with
`%put`, `%patch`, `%add-traces`, and `%delete`, read them through scries,
and watch changes. The workbench previews these charts live and read-only.

## Contents

- [Current interface](#current-interface)
- [Commands](#commands)
- [Results](#results)
- [Settings](#settings)
- [Workbench HTTP API](#workbench-http-api)
- [Queue and cancellation](#queue-and-cancellation)
- [Errors](#errors)
- [Named-chart storage](#named-chart-storage)
- [Named-chart reads and subscriptions](#named-chart-reads-and-subscriptions)
- [Update JSON](#update-json)

## Current interface

Two agents run from the `%plot` desk. `%plot-web` owns `/apps/plot` and
requires an authenticated ship session. It builds the page for each GET
with current settings; the page is not cached. Other static assets use
Eyre's response cache. `doc.toc` is served separately with its documentation
hash. Its Gall poke is `%handle-http-request`, dispatching the HTTP routes
below. The `/http-response/...` watch belongs to HTTP integration, not to
chart result delivery.

`%plot` binds no HTTP routes. Its commands and subscriptions accept
only callers on the local ship. Pokes use `%plot-command`; `%noun` is also
accepted when its payload fits `command:plot`. `%plot-command` remains a
noun-only mark. `%plot-update` supports noun output and JSON output for
facts and chart scries; it does not accept JSON input. The web routes use
their own JSON request/reply shapes, separate from the update mark.

Saved state contains the named-chart map and settings. It is unversioned:
loading retains a saved value when it fits the current mold, otherwise
starts with defaults. Active and queued jobs are not saved or resumed.

## Commands

Payloads use `command:plot` from `sur/plot.hoon`:

| Payload | Effect |
|---|---|
| `[%run uid source]` | Queue document evaluation |
| `[%cancel uid]` | Cancel an active or queued request if found |
| `[%settings settings]` | Replace settings after validating the CPU limit |
| `[%put name figure]` | Create or replace a named figure |
| `[%patch name rev patch]` | Apply a JSON merge patch at the current revision |
| `[%add-traces name rev traces]` | Append JSON traces at the current revision |
| `[%delete name]` | Delete an existing named figure |

`uid` is `@ta`. Use a fresh identifier for each request so results and
cancellation remain unambiguous. `source:plot` is `[path=path text=@t]`:
the text is the complete Hoon document, and the path identifies it for
errors and queued-run replacement. `%run` evaluates the supplied text;
it does not read that document from the path or save it to Clay.

A source path ending in `%csv` selects CSV-table preview instead of Hoon
compilation. It parses the submitted text and returns a table figure in
header order with empty display options. Hoon sources may return a chart
or a core with optional `sources` and `relations` arms and a `chart` gate.
Declared CSV files are read from the local `%plot` desk; declared Obelisk
relations are read from the local `%obelisk` agent. Both supply typed
tables to that gate. The poke and result shapes are unchanged. See
[CSV data sources](csv-data.md) and [Obelisk data sources](obelisk-data.md).

`relations` returns `(list obelisk-source:plot)`, with entries
`[name=@tas database=@tas namespace=@tas relation=@tas]`. Plot checks
`%obelisk` liveness with `%gu`, then watches
`/obelisk/<database>/<namespace>/<relation>` once per declaration. Each
watch expects one relation fact followed by a kick. Replies are matched
by job token and declaration index; all tables must arrive before chart
evaluation. There is no `/server` subscription or arbitrary urQL request.
The client still watches only Plot's `/result/[uid]`.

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
| `[%result uid [%& output]]` | Success; `output:plot` is `[figure=json display=(list display-option:plot)]` |
| `[%result uid [%| errors]]` | Failure; `errors` is `(list located:plot)` |

A successful noun result contains both the completed figure and the source
chart's display options. Consumers reading the noun must extract `figure`
from `output`; the success payload is no longer a bare `json` noun.
The `%plot-update` JSON conversion still emits only `figure` for success,
without `display`. `%plot-web` keeps display options for HTML downloads.

A poke acknowledgement is not the evaluation result. Queue refusal,
replacement, and cancellation are also delivered as failure results.
Results are not retained for replay: subscribe before submitting, and do
not automatically resubscribe after the terminal kick. A successful run
returns a figure after ship-side statistical completion and map preparation,
without storing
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
| `remote-tiles` | `?` | `|` | Allows named/URL map styles, remote style sources/sprites, map-layer sources, and GeoJSON URLs |
| `remote-symbols` | `?` | `|` | Allows scatter-map marker symbols other than `circle` |

For example, `[%settings [| ~s10 | |]]` sets a ten-second limit and leaves
all flags off. The command replaces the whole settings value. Invalid
limits fail the poke. Settings changes use the poke acknowledgement and
have no result subscription. The limit separately applies to Hoon
preparation, declaration evaluation, and chart evaluation/encoding,
including statistical completion, or to direct CSV preview. Declared CSV
reads and parsing, Obelisk reply waits, and relation conversion are outside
these guards. Chart evaluation resumes under the limit after all tables
arrive. It is not a total wall-clock deadline for queueing or source reads;
there is no runner timeout for a relation watch.

The map settings apply during document evaluation and again when serving
cached figures, named previews, and exports. Missing map styles and
`white-bg` become blank styles with desk-hosted glyphs. Named-chart storage
does not apply these settings; a stored figure may be refused for display.
See [Geo and map charts](geo-and-map-charts.md#network-settings) for scope.

## Workbench HTTP API

The seven JSON POST routes below, multipart POST `/upload`, export GET
routes, and glyph/asset GETs are under
`/apps/plot`, served by `%plot-web` with an authenticated local ship session.
For the seven JSON POSTs, send `Content-Type: application/json`. These routes
support the browser workflow; the noun Gall protocol above remains
available to other local agents.

| Route | Request fields | Effect |
|---|---|---|
| `/files` | urui file request: `op` and its operation fields | Browse, load, save, or delete `.hoon` and `.csv` files under `/charts` in `%plot` |
| `/run` | `tab`, `path`, `text`, `theme` | Evaluate Hoon or preview CSV editor text; hold the response until completion or closure |
| `/cancel` | `tab` | Close outstanding runs for that tab and send `%cancel` to `%plot` |
| `/figure` | `tab`, `theme` | Mark the tab shown and return its last good figure, themed, or null |
| `/settings` | `autoRun`, `limit`, `remoteTiles`, `remoteSymbols` | Save settings; respond after `%plot` acknowledges the poke |
| `/named` | `since` | Return the named-chart listing as Sail-generated HTML, waiting if unchanged |
| `/watch` | `name`, `rev`, `theme` | Show a named chart and return its completed, themed figure, waiting for a newer revision |

`tab` is the document tab identifier, and `theme` is `"light"` or `"dark"`.
For `/run`, `text` is the full source string and `path` is either null for
a draft or an array of path segments relative to `/charts`, ending in
`"hoon"` or `"csv"`. For example, `["temperature", "hoon"]` identifies
`/charts/temperature/hoon`, and `["sales", "csv"]` identifies
`/charts/sales/csv`. Drafts use `/draft/[tab]/hoon` for diagnostics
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
| `status: "ok"`, `message`, `figure`, `geo` | Successful run; figure is ready to render, with a boolean geo-asset requirement |
| `status: "error"`, `message`, optional `diagnostic` | Failure; diagnostic is null or `{line, column, message}` when supplied |
| `status: "cancelled"`, `message` | Cancelled run |
| `status: "stale"` | Superseded run or a result for a tab no longer shown; do not apply it |

Diagnostic coordinates are 1-based. The message contains the errors as
text; the diagnostic contains the first located error. The browser keeps
the last good figure when a run fails.

Map refusals from the runner carry located diagnostics. A refusal while
preparing an otherwise successful result in `%plot-web` returns only
`status: "error"` and `message`, without a diagnostic.

`/run` stays open until a result, a newer run for the same tab, cancellation,
client disconnect, or a five-minute timeout. `%plot-web` handles the Gall
subscription and request identifier. Starting a newer run cancels the old
open run for that tab and answers it `stale`; a result for an inactive tab
is also answered `stale`. This filtering happens on the ship. The HTTP
timeout is separate from the evaluation CPU limit.

`/figure` replies with `figure` and `message` fields: a themed figure with
`"Ready"`, or null with `"No chart"`. A figure refused by current map
settings also returns null, with the refusal reason as `message`. Successful
figure replies include `geo`, a boolean indicating whether to load the geo
assets. It does not evaluate the document.
The web agent retains one last successful output and download name for each
of up to 16 tabs, including successful results received while a tab is
inactive. Tab switches, theme changes, and page reloads can reuse those
figures. The cache is
transient and is cleared when `%plot-web` reloads.

When a figure has no `layout.template`, the ship supplies the `plotly`
template in light mode or `plot-dark` in dark mode. An explicit document template
is left intact. Preview rendering and resizing happen in the browser.

### Export downloads

| GET route | Successful response |
|---|---|
| `/export.json` | Figure JSON, `Content-Type: application/json` |
| `/export.html` | Sail-built page, `Content-Type: text/html; charset=utf-8` |

Both accept `?theme=light` or `?theme=dark`; only `dark` selects dark mode,
otherwise light is used. They export the web agent's active selection:
the document's last successful output, or the current named chart. They
take no tab, name, or source parameter and do not rerun source. Named-chart
exports complete statistics, apply map settings, and theme the result
without altering storage.
An explicit figure template takes precedence over the requested theme.

Success is HTTP 200 with `Content-Disposition: attachment`. The filename
is the document basename recorded at its last successful run, `chart` for
drafts, or the named chart's name, followed by `.json` or `.html`. No active
selection, no cached output for that document, or a missing named chart
returns HTTP 204 with no body. Authentication failures return 403.
A map refused by current network settings returns HTTP 409 with a
plain-text reason instead of an attachment.

HTML uses the cached document display options, or an empty display list
for a named chart. It defaults to an inline renderer, selecting the smallest
covering vendored bundle. `%plot-js-reference` can instead request a linked
renderer or none. JSON contains only the figure, without display options.
Geo HTML includes the geo assets before the renderer, inline or linked to
match that choice. Map glyphs are not embedded in HTML.
See [Output](output.md) for the HTML library and bundle selection.

PNG/SVG buttons export the browser's drawn chart; there are no corresponding
HTTP image-export routes.

### Geographic assets and glyphs

GET `/plotly/geo-assets.js` serves the cached, vendored geographic assets.
The browser loads it once when a figure reply's `geo` flag is true; the
flag is based on geo trace types in the top-level `data` array. It is a
workbench reply field, not part of figure JSON or `%plot-update` JSON.

GET `/glyphs/{fontstack}/{range}.pbf` returns `application/x-protobuf`
glyph data from the desk. URL-encode the comma-separated font stack. The
route selects the first bundled font in that stack, otherwise an Open Sans
fallback based on the first font's weight/slant. Bundled faces are Regular,
Bold, Italic, and Bold Italic; ranges are `0-255`, `256-511`, and
`8192-8447`. Unsupported ranges or missing files return HTTP 200 with an
empty body. The route requires the same authenticated ship session as the
other workbench routes; glyphs are read from Clay rather than the static
Eyre asset cache.

### Document files

`/files` uses the urui file protocol and the `chart` store. `browse` takes
`scope`; `load` takes `path`; `save` takes `path` and `text`, with optional
`base` and `overwrite`; `delete` takes `path` and optional `base`. `base`
is the prior content hash string, or null/absent when none is supplied;
`overwrite` is a boolean, default false. Paths are arrays relative to
`/charts`, with the mark as the last segment; the root browse scope is `[]`.
Both Hoon and CSV files are stored as cords in Clay. Saving a CSV does not
parse it; validation happens on Run or when a document reads it.

The file service validates paths and checks saved content after Clay writes.
Existing-file and changed-file conflicts use HTTP 409 and are handled by
urui's save/overwrite dialogs. File persistence is separate from the web
agent's transient figure cache and the persistent named-chart map.

### CSV uploads

POST `/upload` uses `multipart/form-data` with its boundary and a file part
named `file`; it does not accept the JSON file protocol. The uploaded
filename must end in `.csv` and have a stem accepted as `@tas` (lower-case
letters, digits, and hyphens). The file may contain at most 262,144 bytes.
There is no destination field: `sales.csv` targets `/charts/sales/csv`.

The route sends a Clay write and responds HTTP 200 with plain text such as
`uploaded sales.csv to /charts/sales/csv`. This reply does not wait for a
Clay acknowledgement or read back the file. Invalid multipart input,
missing filename/file, invalid name/extension, or an oversized file returns
HTTP 400 with a plain-text reason; unauthenticated requests return 403.
CSV content is not parsed during upload.

An existing same-name file can be replaced. This route has no `base` hash,
overwrite confirmation, or HTTP 409 conflict flow. The workbench form
navigates to the text response; reload the workbench to refresh the tree.

### Named-chart long-polls

POST `/named` with `{"since":null}` for the initial listing. The response
is `{"status":"ok","since":N,"html":"..."}`: ship-rendered listing
markup and a change counter. Poll again with the returned `since`; the
request waits while the counter is unchanged. This counter belongs to the
web agent's transient state, not to a chart revision. Start with null after
reconnecting or reloading the page.

POST `/watch` with a chart name, the revision already displayed, and a theme:

```json
{"name":"sales","rev":0,"theme":"light"}
```

Revision 0 requests the current figure. A successful response contains
`status: "ok"`, `rev`, `message`, `figure`, and `geo`. Repeat with the returned
revision to wait for updates. A missing or deleted chart returns
`status: "deleted"` and a message. A newer `/watch`, a document shown through
`/figure`, or a document run makes an older chart watch `stale`.
A map refused by current settings returns `status: "error"` and a message,
without a figure or revision. After changing settings, select the chart
again to restart its watch.

Both routes return `status: "idle"` after 25 seconds without an answer;
repeat the poll with the same counter/revision. Stop applying responses
when `stale` is received. A client disconnect removes its held request.
These HTTP long-polls differ from the persistent Gall subscriptions below.

For `/watch`, `%plot-web` decodes the stored figure, runs supported
statistical completion, re-encodes it, applies map settings, and then the
workbench theme.
This does not alter the stored figure or its revision. If decoding or the
guarded completion fails, the original stored figure still goes through
map preparation before theming.
The document runner's configurable CPU limit is not applied by this preview
path. Stored JSON, Gall updates, and scries therefore need not match the
completed figure shown in Preview.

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
a product that is not a chart or supported core, invalid source declarations,
unreadable CSV sources, CSV parsing/column errors, unavailable Obelisk or
relations, unsupported relation shapes or column auras, duplicate relation
aliases, blocked scries, source/figure size limits,
and evaluation failures. Runtime aborts distinguish an exceeded CPU limit
from an out-of-memory or interrupted evaluation. Error text is descriptive;
there is no separate stable error-code enum. See [Documents](documents.md).

## Named-chart storage

`name` is a nonempty URL-safe `@ta` of at most 64 bytes. `figure` and
`patch` are `json` nouns, not JSON text; `traces` is `(list json)`.
The store accepts at most 100 named charts, each with at most 8 MiB of
encoded JSON text. New or changed figures must decode through
`de-chart:plot-json`. This checks readable chart structure, not every
renderer constraint or relationship between data arrays.

Figures are stored as supplied: publishing does not run source, complete
statistics, attach a theme, or normalize the stored JSON. The named-chart
map is saved with `%plot` state. It is separate from Clay source documents
and from the web agent's transient document-preview cache.

A `chart-entry:plot` is `[figure=json rev=@ud created=@da updated=@da]`.

| Command | Revision and timestamp behavior |
|---|---|
| `%put` for a new name | Revision 1; created and updated set to now |
| `%put` for an existing name | Replace without a revision precondition; increment rev, preserve created, update updated |
| `%patch` or `%add-traces` | Require the supplied current rev; increment rev and update updated on success |
| `%delete` | Remove an existing entry; no revision precondition |

Deleting and recreating a name starts again at revision 1 with a new creation
time. Even an accepted patch that leaves the figure unchanged increments
its revision. A refused change leaves the stored entry unchanged.

`%patch` uses JSON merge patch semantics: object fields merge recursively,
null removes an object key, and arrays/scalars replace whole values. It is
not an indexed JSON Patch operation list. To change the title and remove
an explicit width, supply this JSON value as the patch:

```json
{"layout":{"title":{"text":"Updated sales"},"width":null}}
```

`[%patch ~.sales 1 patch]` applies it only if `sales` is still at revision 1.
`data` arrays replace as a whole; use `%add-traces` to append instead.
`%add-traces` treats absent `data` as an empty array and validates the
resulting figure. No figure key is required: a patch such as
`{"data":null}` is accepted and leaves a figure without traces. A change is
refused only when the result no longer decodes as a figure, for example a
value of the wrong type or an unknown trace type.

Use `[%put ~.sales figure]` to publish a parsed figure, then inspect its
revision through a watch or scry before patching. Refusals arrive as failed
poke acknowledgements with text, for example
`revision conflict: sales is at rev 2`, `no chart named sales`, a name/size
limit, or a figure decode failure. Read the current entry and recompute the
patch after a conflict. A missing `%delete` also fails; it is not a no-op.

Named-chart commands have no `/result/[uid]` result. A successful poke
acknowledges the change, and `%plot-update` facts notify subscribers.

## Named-chart reads and subscriptions

| Path | Initial or read value |
|---|---|
| Watch `/charts` | `[%charts summaries]`, sorted by name |
| Watch `/chart/[name]` | `[%chart name entry]` if present; no initial fact if absent |
| Scry `/x/charts` | `[%charts summaries]` |
| Scry `/x/chart/[name]` | `[%chart name entry]`, or `[%deleted name]` when absent |

A summary is `chart-summary:plot`:
`[name=@ta rev=@ud created=@da updated=@da]`. Listings contain summaries,
not just names and not full figures.

After each successful put, patch, or append, **both** `/charts` and
`/chart/[name]` receive `[%chart name entry]`. Deletion sends
`[%deleted name]` to both paths. The list watch's later facts are individual
changes, not repeated full snapshots. These watches stay open after facts;
they are not kicked after each change like document result subscriptions.
An absent-chart watch can receive a later creation. Pokes and watches from
foreign ships are refused.

Chart scries return `%plot-update` cages. Gall can convert them to noun or
JSON output using the corresponding mark suffix (`/noun` or `/json`) in
the scry path. A missing chart returns a deletion value rather than a failed
scry. `/x/settings` continues to return a `%noun` settings cage.

## Update JSON

`%plot-update` grows the following JSON objects. These shapes apply to
converted Gall updates and chart scries, not workbench HTTP replies.

| `type` | Additional fields |
|---|---|
| `result` with `ok: true` | `uid`, `figure` |
| `result` with `ok: false` | `uid`, `errors` |
| `charts` | `charts`: array of `{name, rev, created, updated}` summaries |
| `chart` | `name`, `rev`, `created`, `updated`, `figure` |
| `deleted` | `name` |

Successful result JSON omits the noun output's display options. Chart
updates still contain the stored figure, without statistical completion
or workbench theming.

`created` and `updated` are Unix timestamps in milliseconds. Result errors
are objects with `path` (a string), `row`, `column`, and `text`. For a chart
update, entry fields are flattened into the JSON object rather than nested
under `entry`. For example, a missing-chart scry converts to:

```json
{"type":"deleted","name":"sales"}
```

[Reference](../reference.md) · [Users Guide](../users-guide.md)
