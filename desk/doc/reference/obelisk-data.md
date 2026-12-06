# Obelisk Data Sources

A Hoon chart document can declare relations from `%obelisk` on the same
ship. Plot reads them before calling the document's `chart` gate and
supplies typed columns in the same table map used for CSV files.
`%obelisk` is optional: documents without relation declarations do not
need it installed or running.

## Contents

- [Chart a relation](#chart-a-relation)
- [Combine sources](#combine-sources)
- [Column types](#column-types)
- [Reads and reruns](#reads-and-reruns)
- [Diagnostics](#diagnostics)

## Chart a relation

Start `%obelisk` on your ship and create or choose a relation there. This
example assumes `shop.dbo.orders` exists with a text `region` column and
a numeric `sales` column; Plot does not create that relation. All its
columns must have supported auras, including columns the chart does not use.

Open or create a Hoon document in the workbench, enter this source, and
select **Run**:

```hoon
/-  plot
/+  lib=plot, csv=plot-csv
|%
::
++  relations
  ^-  (list obelisk-source:plot)
  ~[[%orders %shop %dbo %orders]]
::
++  chart
  |=  tables=(map @tas csv-table:plot)
  ^-  chart:plot
  =/  orders  (~(got by tables) %orders)
  %+  column:lib  (column:csv orders 'sales')
  ~[[%x (column:csv orders 'region')]]
--
```

`obelisk-source:plot` is
`[name=@tas database=@tas namespace=@tas relation=@tas]`. The first term
is the alias in the chart's table map; the other three identify the relation.
Supply all three, including `%dbo` when using that namespace. There is
no ship, query text, or historical timestamp field.

The table remains `csv-table:plot`, `(map @t data:plot)`, despite its name.
Import `/+  csv=plot-csv` to retrieve columns with `column:csv`; an Obelisk
library import is not needed in the document. `%orders` selects the table,
while `'sales'` is an exact column-name cord. `column:lib` constructs the
chart; `column:csv` returns column data.

Ordinary chart-valued documents still work. In a core document, `sources`
and `relations` are optional declaration arms; `chart` receives the
combined map. An absent arm declares nothing. An arm that is not a list of
the declaration type fails the document with its diagnostic.

## Combine sources

Declare multiple relations in the same arm, using a distinct alias for
each. For example, if both relations exist:

```hoon
++  relations
  ^-  (list obelisk-source:plot)
  :~  [%orders %shop %dbo %orders]
      [%other %shop %dbo %t1]
  ==
```

To add the bundled CSV to that core, include this arm alongside `relations`
and `chart`:

```hoon
++  sources
  ^-  (list csv-source:plot)
  ~[[%sales /charts/sales/csv]]
```

The chart gate can then retrieve `%sales`, `%orders`, and `%other` from
`tables`. Plot reads CSV files first and waits for all relation replies
before calling the gate. A failed source prevents chart evaluation.

A relation alias that duplicates another relation alias or a CSV alias
fails with `source <name> is declared twice`. Repeated aliases within the
CSV `sources` list retain their existing behavior: the later CSV replaces
the earlier one. Use distinct aliases across both lists.

## Column types

Conversion uses each column's declared aura, without guessing from text:

| Obelisk aura | `data:plot` when every cell is present | Scalar in a column with missing cells |
|---|---|---|
| `%ud`, `%sd`, `%rd` | `%rd`, a list of `@rd` numbers | `%n` |
| `%t`, `%ta`, `%tas` | `%t`, a list of cords | `%t` |
| `%da` | `%da`, a list of dates | `%d` |
| `%f` | `%f`, a list of booleans | `%f` |

Obelisk columns are not nullable. Rows written before `ALTER TABLE ... ADD
COLUMN` read back the new column's default (`0`, empty text) rather than a
missing value, so the column keeps its typed form and those rows show the
default. A column becomes `%val`, with `[%null ~]` at missing positions,
only if a reply omits a cell; that did not occur in testing. Empty relations
produce empty typed columns.
Integer columns convert to `@rd`, so sufficiently large integers can lose
precision. A numeric-looking text column stays text.

Every other aura is rejected by column name and aura. The adapter accepts
one column set with indexed rows; joined rows or multiple column sets are
unsupported. It preserves the row order returned by Obelisk, with no
additional sorting. Column names become cords in the table map.

Pass `column:csv` results directly to constructors that accept `data:plot`.
The CSV helper `as-vals:csv` only handles `%rd`, `%t`, and `%val`; it returns
an empty list for `%da` and `%f` columns. See
[Values and data](values-and-data.md) for scalar and array molds.

## Reads and reruns

Plot checks that the local `%obelisk` agent is running, then subscribes
once per declaration to `/obelisk/<database>/<namespace>/<relation>`.
Each watch returns one relation fact and closes with a kick. This is a
read for that run, not a live subscription that refreshes the chart.
After changing database data, run the Hoon document again. Reopening a
cached preview or downloading it does not reread the relation.

Reads go through Obelisk's relation path, not its shared `/server` command
stream. Plot does not submit arbitrary urQL `SELECT` text, joins, filters,
or mutations. Documents still cannot scry ship data themselves. The
declaration protocol requests whole relations from the local agent.

Relations are read independently, with no shared snapshot timestamp in
the declarations. They are not pinned to the Clay revision used for CSV
files or imports. Do not assume a single transaction spans mixed sources.

Once all tables arrive, chart evaluation, statistics, and encoding run on
a separate tick under the configured CPU limit. Waiting for replies and
converting relation columns are outside that limit. The runner has no
relation-read timeout or explicit relation-size cap; the workbench's
five-minute HTTP timeout is separate. **Cancel** can stop a waiting run.
The usual Hoon source and encoded-figure limits still apply. See
[Documents](documents.md#limits-and-jobs) and [Gall API](gall-api.md).

## Diagnostics

Source failures point to the Hoon document at row 1, column 1. The existing
workbench diagnostics display them and keep the last successful preview.

| Message | Check |
|---|---|
| `relations must be a list of [name database namespace relation]` | Return a list of four-term declarations. |
| `obelisk: %obelisk is not installed or not running on this ship` | Install/start Obelisk locally, or remove the relation declarations. |
| `obelisk: cannot read <database.namespace.relation> ...` | Check the relation names, access, and that the agent is running; the watch was refused or closed before a fact. |
| `obelisk: unexpected reply for <database.namespace.relation>` | The reply does not fit the supported relation shape, which requires indexed rows. |
| `obelisk: the relation has no columns` | The reply contains no column sets. |
| `obelisk: a relation of several column sets cannot be charted` | Use a relation with one column set. |
| `obelisk column <name> has type %<aura>, which cannot be charted` | All columns must use one of the supported auras above. |
| `source <name> is declared twice` | Give each relation a unique alias, separate from CSV aliases. |
| `csv: no such column` | Pass one table and an exact column-name cord to `column:csv`. |

[Reference](../reference.md) · [Users Guide](../users-guide.md)
