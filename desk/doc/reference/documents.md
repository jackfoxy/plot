# Chart Documents

The document runner compiles Hoon source on the ship, checks its chart product, and returns figure JSON with display options through the Gall API. The workbench opens, edits, saves, runs, and previews these documents, with Run/Cancel controls and editor diagnostics.

## Contents

- [Chart source](#chart-source)
- [CSV-backed documents](#csv-backed-documents)
- [Obelisk-backed documents](#obelisk-backed-documents)
- [Running a document](#running-a-document)
- [Limits and jobs](#limits-and-jobs)
- [Workbench](#workbench)
- [Checking chart input](#checking-chart-input)

## Chart source

This example uses the line constructor with trace options, then applies layout and template transforms:

```hoon
/-  plot
/+  lib=plot
^-  chart:plot
=/  chart
  %^  line:lib
    [%rd ~[.~0 .~5 .~10 .~15]]
    [%rd ~[.~18 .~21 .~23 .~22]]
  ~[[%mode ~[%lines %markers]] [%name 'Room A']]
%+  pipe:lib  chart
:~  (with-title:lib 'Temperature')
    (with-x-axis:lib 1 ~[[%title ~[[%text 'Minutes']]]])
    (with-y-axis:lib 1 ~[[%title ~[[%text 'Degrees C']]]])
    (with-template:lib plotly:templates:lib)
==
```

The source produces a chart noun. The runner checks that product, completes supported statistics on the ship, and encodes the result as figure JSON. It then prepares map styles and checks map resources against the remote tile/symbol settings. A refused resource produces a located error, using a matching source value when possible and row 1, column 1 otherwise. It returns `output:plot`, containing that figure and the chart's display options, so an HTML download can retain document metadata and markup. Use `/+  lib=plot` for constructors and transforms and `/+  pj=plot-json` for encoding and decoding. Molds remain in `/-  plot`; there is no `sur/plotly.hoon`. See [Core library](core-library.md) and [Output](output.md).

## CSV-backed documents

A Hoon document may return a core instead of a chart noun. Its `sources` arm supplies `(list csv-source:plot)`, with each source `[name=@tas path=path]`. Its `chart` arm is a gate from `(map @tas csv-table:plot)` to `chart:plot`. The agent reads the declared files, parses their columns, and supplies that map before checking and encoding the resulting chart.

For example, `~[[%sales /charts/sales/csv]]` declares the bundled CSV under the alias `%sales`. A `csv-table:plot` is `(map @t data:plot)`; use `column:csv` with one table and an exact header cord to retrieve a column. Ordinary chart-valued documents are unchanged. See [CSV data sources](csv-data.md#chart-a-saved-csv) for a complete core document.

## Obelisk-backed documents

A core document can also declare a `relations` arm supplying `(list obelisk-source:plot)`: each entry is `[name=@tas database=@tas namespace=@tas relation=@tas]`. For example, `~[[%orders %shop %dbo %orders]]` requests the local Obelisk relation `shop.dbo.orders` under the alias `%orders`.

The agent reads relations by subscription, converts columns by aura, and combines them with CSV tables before calling the same `chart` gate. Either declaration arm may be omitted. Relation aliases must be distinct from other relation aliases and CSV aliases. `%obelisk` is only required when relations are declared. See [Obelisk data sources](obelisk-data.md) for an example, supported types, and diagnostics.

## Running a document

In the workbench, select **Run** or press **Ctrl-Enter** to evaluate the current editor text. For a direct Gall call, subscribe to `/result/[uid]` before submitting `%run` to `%plot`. Supply both the source text and a path identifying the document; the runner does not read or save the document at that path. See [Gall API](gall-api.md) for payloads and the fact-then-kick result protocol.

The prelude supports `/-` imports followed by `/+` imports. Import entries may use `name`, `face=name`, or `*name`; keep the large Plot molds faced as `/-  plot`. Other prelude forms are unsupported. No imports are inserted automatically. Imports come from the `%plot` desk at one pinned Clay revision for the run, so they cannot mix revisions during evaluation.

Documents cannot scry ship data. There is no supplied ship clock, entropy, or arbitrary data-source access. Use inline data, declared CSV files, or local Obelisk relations. Arbitrary urQL queries are not supported. A Hoon document must produce `chart:plot` or a core whose `chart` gate returns it, not an HTML page, figure JSON, or a standalone gate waiting for arguments. The 86 Plotly.NET constructors plus `quiver:lib` return charts. Most accept trace attribute lists for optional settings; UpSet instead takes a minimum region size. See [Data and chart types](data-and-chart-types.md). Raw trace construction remains available for all 47 families.

## Limits and jobs

| Limit | Value |
|---|---|
| Hoon source text | At most 256 KiB |
| Figure JSON from Hoon evaluation, before map preparation | At most 8 MiB |
| Uploaded CSV | At most 256 KiB |
| CPU limit | Default 5 seconds; configurable from 1 second to 1 minute |
| Queue | At most 16 waiting jobs, with one active job |

The CPU limit separately bounds Hoon preparation, declaration evaluation, and chart evaluation/encoding, including statistics. A direct CSV preview also runs under this limit. It is not a total wall-clock deadline; declared CSV reads and parsing are outside those guards. Declared CSV files have no explicit size cap, and direct CSV previews bypass the Hoon source/figure byte caps. Waiting for Obelisk replies and converting their columns are also outside those CPU guards. After all tables arrive, chart evaluation resumes on a separate tick under the limit. Relation reads have no runner timeout or explicit input-size cap; Cancel can stop a waiting run.

CSV declarations use saved Clay contents, not unsaved editor text. Their files share a revision selected after imports load; this may differ from the revision pinned earlier for imports. Save the CSV, then rerun its consumer to use the new values. See [CSV data sources](csv-data.md). Obelisk reads are independent of Clay revisions and do not establish a shared snapshot across relations. Rerun after database changes; the relation subscriptions do not update previews continuously. See [Statistics](statistics.md) for which computations run on the ship. A newer run replaces queued runs with the same source path; an active run continues unless cancelled or stopped. Cancellation takes effect when the agent can process the poke. An aborted job is reported and removed, never retried automatically. Jobs are transient and do not resume after an agent reload.

## Workbench

Open `/apps/plot`. The **Charts** tab of the **Plot explorer** lists `.hoon` and `.csv` files under `/charts` in the `%plot` desk. The Chart pane uses urui's `chart` document store, with Hoon mode for chart source and plain text mode for CSV. New documents contain a starter temperature chart. Open, Save, Save As, and Copy operate on source documents. Saving writes to Clay; running uses current editor text without saving it. File conflicts are reported through urui's dialogs.

The explorer's **Upload a CSV table** form writes a named CSV into `/charts`. It returns a plain-text page; return to the workbench and reload to refresh the listing. Uploads do not use the editor's overwrite dialog. Run on a CSV tab parses its current text and previews a table in header order. It does not save the CSV or rerun Hoon documents that use it.

Run sends the source for evaluation and displays the returned figure in Preview. Cancel stops the outstanding request when the agent can process it. Errors show diagnostic text and the first located error in the editor, while keeping the last good figure. The ship rejects superseded or inactive-tab results as `stale`, so they do not overwrite the current view.

Settings offers auto-run after edits, a CPU limit of 1–60 whole seconds, and active controls for remote tile styles and map symbols. The page is built per GET with current settings. Figure templates are selected on the ship: `plotly` for light mode or `plot-dark` for dark mode, unless the document already supplies a template.

The web agent retains one last good figure for each of up to 16 tabs. Tab switches, theme changes, and page reloads can redraw those figures without rerunning. This is transient preview state, cleared on agent reload; keep source files for persistence.

Preview's **JSON** and **HTML** buttons download the last successful output with the workbench theme. HTML also uses that run's display options. **PNG** and **SVG** export the drawn chart in the browser. Run again before downloading edits; saving source alone does not update the output. See [Output](output.md).

The separate **Named charts** view of the **Plot explorer** lists figures published by local agents. Selecting one previews it live and read-only; it does not replace the current document's source or create a Clay file. Run, or select a different document tab, to return Preview to the documents; selecting the tab that is already open does not. Document runs do not publish named charts automatically. See [Gall API](gall-api.md) for named-chart publishing and the workbench HTTP routes.

## Checking chart input

Failures return a list of `located:plot` values: path, 1-based row and column, and diagnostic text. Syntax and compilation failures locate the source problem when possible. Runtime failures, blocked scries, and size or CPU limits may use row 1, column 1 as a fallback rather than an exact source location.

The runner suppresses the compiler's enormous `-need` and `-have` type renderings. It retains compact messages and uses the schema table to name unknown trace kinds, attributes, or enum values. For example, a misspelled mode such as `%linez` can be identified without printing the chart mold. Errors are text diagnostics, not a stable set of error tags.

Declared-source failures include unreadable file paths, repeated CSV headers, and ragged rows. They are attached to the Hoon document at 1:1; the message identifies the CSV path and, where applicable, parsed row. Missing column lookups fail with `csv: no such column`. Obelisk declaration, availability, reply-shape, unsupported-aura, and duplicate-alias errors also point to the document at 1:1. A missing CSV file is checked before reading and reports `cannot read <path>`.

A successful product check does not validate paired coordinate lengths, numeric ranges, or every style's suitability for a trace. Check those relationships yourself. When using normal Hoon tooling outside the runner, large chart type errors can still be expensive to print; inspect smaller trace or style objects first.

[Reference](../reference.md) · [Users Guide](../users-guide.md)
