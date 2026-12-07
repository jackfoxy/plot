# CSV Data Sources

CSV files can be uploaded, edited, and previewed as tables in the workbench. A Hoon document can declare saved CSV files and receive their typed columns as input. The agent reads those files; document code still cannot perform arbitrary scries.

## Contents

- [Upload and edit](#upload-and-edit)
- [Chart a saved CSV](#chart-a-saved-csv)
- [Source and table molds](#source-and-table-molds)
- [Parsing and column types](#parsing-and-column-types)
- [Library helpers](#library-helpers)
- [Reads and diagnostics](#reads-and-diagnostics)

## Upload and edit

Use **Upload a CSV table** in the **Plot explorer**, choose a `.csv` file, and select **Upload**. The upload accepts at most 256 KiB. The filename stem must be a valid lower-case Hoon term (`@tas`, using letters, digits, and hyphens), with the exact `.csv` extension. It writes `/charts/<stem>/csv` in the `%plot` desk; for example, `sales.csv` becomes `/charts/sales/csv`.

The form navigates to a plain-text response. Return to the workbench and reload to refresh the tree; there is no inline upload status or automatic tree refresh. Uploading the same filename targets the same file and can replace its contents without the editor's overwrite dialog. Upload checks the filename and size, not whether the contents parse as a table.

CSV files appear alongside Hoon files in the **Charts** tab. They open in the existing Chart editor as plain text. **Save** writes their contents to Clay; **Run** parses the current editor text and displays a table in Preview, with columns in header order. Running a CSV tab does not save it or run a dependent chart. Save edits, then run the Hoon chart again to use them.

The bundled `desk/charts/sales.csv` contains:

```csv
region,month,sales,note
north,1,10.5,ok
south,1,,missing
"east, coastal",1,7,"said ""fine"""
north,2,12,
```

Its `month` column is numeric; `sales` has a missing numeric value; the quoted note reads `said "fine"`. CSV previews use normal chart output, so the existing JSON, HTML, PNG, and SVG downloads can export the table figure.

## Chart a saved CSV

A source-backed document returns a core with a `sources` arm and a `chart` gate. This complete Hoon document charts the bundled CSV:

```hoon
/-  plot
/+  lib=plot, csv=plot-csv
|%
::
++  sources
  ^-  (list csv-source:plot)
  ~[[%sales /charts/sales/csv]]
::
++  chart
  |=  tables=(map @tas csv-table:plot)
  ^-  chart:plot
  =/  sales  (~(got by tables) %sales)
  %+  column:lib  (column:csv sales 'sales')
  ~[[%x (column:csv sales 'region')]]
--
```

The outer document is a core, so it has no top-level `^- chart:plot` cast. The `chart` gate returns the chart. `%sales` is the source alias used to retrieve a table; `'sales'` and `'region'` are exact CSV header strings used to retrieve columns. `column:csv` takes a single table, not the map of all declared tables. Keep this distinction when adapting the example.

Ordinary documents that directly return `chart:plot` still work. A core without a readable `sources` arm declares no CSV files; it can still declare [Obelisk relations](obelisk-data.md) in a `relations` arm. Both source kinds feed the same table map. An invalid sources value fails with `sources must be a list of [name path]`.

## Source and table molds

| Mold | Shape |
|---|---|
| `csv-source:plot` | `[name=@tas path=path]` |
| `csv-table:plot` | `(map @t data:plot)` |
| Input to the `chart` gate | `(map @tas csv-table:plot)` |

A source path is desk-relative with its mark as the last segment, not a browser filename. `/charts/sales/csv` names `charts/sales.csv`; a file stored elsewhere, such as `data/sales.csv`, uses `/data/sales/csv`. Declared reads are from the local `%plot` desk. The file browser and upload route operate under `/charts`; declarations are not limited to that folder.

Use distinct aliases for separate sources. If an alias occurs more than once in the CSV list, the later CSV replaces the earlier one in the input map. A relation alias that matches a CSV alias or another relation alias is an error. Header names are retained as cords; spelling, case, and spaces matter. The table map does not retain header order; the CSV preview reads that order from the source header. `source:plot` remains the document's `[path text]` payload, and `table:plot` remains the table-trace mold.

## Parsing and column types

The parser supports comma-separated fields, double-quoted fields containing commas or line breaks, doubled quotes inside quoted fields, and LF or CRLF line endings. The first retained row is the header. Blank rows are skipped; an empty single-field row, including `""`, is also dropped. A row with commas and empty fields is retained. Field text is not trimmed.

Column typing uses the nonempty cells:

| Contents | `data:plot` form |
|---|---|
| Every nonempty cell parses as a decimal, no missing cells | `%rd` |
| Numeric column with missing cells | `%val`, containing `%n` and `[%null ~]` |
| Any nonempty cell is not numeric, no missing cells | `%t` for every cell |
| Text column with missing cells | `%val`, containing `%t` and `[%null ~]` |

Empty fields are missing values, not zeros. Quoting a number does not force a text column. A mixed column containing `10` and `unknown` is text, not a mixture of numeric and text values. Dates and booleans are not inferred as their own types. An all-missing column is a list of null values; a header-only column is an empty numeric list.

Repeated header names and rows whose field counts differ from the header are errors. The parser supports the quoted forms above but is not a strict CSV syntax validator: not every malformed quote sequence is rejected.

## Library helpers

Import `/+  csv=plot-csv` separately from `/+  lib=plot`:

| Call | Product |
|---|---|
| `(parse:csv text)` | `(each csv-table:plot @t)` from a CSV cord |
| `(column:csv table name)` | `data:plot` for exact header `name=@t`; fails with `csv: no such column` if absent |
| `(names:csv text)` | `(list @t)` of header names in source order |
| `(as-vals:csv column)` | `(list val:plot)` from `%rd`, `%t`, or `%val` data; other data forms return an empty list |

`parse` returns `[%& table]` on success or `[%| reason]` on a reported parse error. `names` reads the header but does not validate row widths. Use `parse` to check a CSV before relying on its columns.

## Reads and diagnostics

The runner evaluates declarations, reads the saved files, parses them, and passes the table map to the document's `chart` gate. Unsaved edits in a separate CSV tab are not inputs to this gate. Each new run rereads the saved data; changing a CSV does not automatically rerun its consumers.

All declared CSV files in a run use one Clay revision selected when those files are read. Imports use their own revision pinned earlier, before loading. The implementation selects these revisions separately, so a desk commit during import loading can make the CSV revision newer than the import revision.

The agent checks file existence before reading; a missing file reports `cannot read <path>`. Missing sources and CSV parse failures are located at row 1, column 1 of the Hoon document, with the source path in the message. A width error such as `row 2 has 3 fields, not 2` identifies a parsed row; skipped blank lines and quoted multiline fields mean this need not be the physical file line. For a CSV tab, parse errors point to its own path at row 1, column 1.

The 256 KiB upload limit is separate from the Hoon document size limit. Declared CSV reads have no explicit file-size cap, and the direct CSV-table preview path does not apply the Hoon source/figure byte caps. Direct CSV preview is CPU-limited; declared-file reads and parsing are outside the separate CPU guards around declaration evaluation and chart evaluation. See [Documents](documents.md#limits-and-jobs).

[Reference](../reference.md) · [Users Guide](../users-guide.md)
