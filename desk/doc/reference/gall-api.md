# Gall API

The `%plot` agent is the entry point for chart commands and read-only queries.
The `%plot-web` agent serves the workbench at `/apps/plot`. Chart pokes, scry
paths, and result contracts below are planned and not yet implemented.

## Contents

- [Contract](#contract)
- [Pokes](#pokes)
- [Scries](#scries)
- [Results and errors](#results-and-errors)

## Contract

| API element | Meaning | Current Plot contract |
|---|---|---|
| Poke mark | Identifies the submitted payload's type | None; planned as `plot-command` |
| Poke payload | Describes a requested action and its inputs | None |
| Poke acknowledgement | Indicates whether the poke succeeded or failed | Success or failure only; no chart |
| Scry path | Selects information for a read-only query | None |
| Scry response | Returns the value exposed at that path | None |
| Result delivery | Makes computed output available to callers | None; planned as `/result/[uid]` |

## Pokes

Gall delivers pokes to `on-poke`. A caller needs an agent, a supported mark,
and a payload matching that mark. Plot currently handles
`%handle-http-request` for its Eyre integration; this is not a chart command.
Other marks are delegated to the default handler.

Planned chart commands, in the `plot-command` mark:

| Action | Effect |
|---|---|
| `%run` | Evaluate a chart document and produce a chart |
| `%cancel` | Stop a queued or running evaluation |
| `%put` | Store a named chart |
| `%patch` | Merge fields into a named chart |
| `%add-traces` | Append traces to a named chart |
| `%delete` | Remove a named chart |

## Scries

Gall routes read-only queries through `on-peek`. Plot delegates that arm to
the default handler and defines no public chart paths yet.

Planned paths:

| Path | Returns |
|---|---|
| `/x/charts` | List of named charts |
| `/x/chart/[name]` | One named chart, as a noun or JSON |

A scry cannot create a chart, update its styling, or initiate rendering.

## Results and errors

A successful poke acknowledgement is not a rendered chart. Planned results
arrive as one `plot-update` fact on `/result/[uid]`, followed by a kick. The
caller chooses the `uid`.

Planned error classes: `syntax`, `type`, `scry`, `limit` (CPU or size),
`cancelled`, and `interrupted`. Each carries the document path and the line
and column of the failure. See [Documents](documents.md).

[Reference](../reference.md) · [Users Guide](../users-guide.md)
