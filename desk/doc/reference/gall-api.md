# Gall API

The `%plot` agent is the entry point for actions and read-only queries.
Chart pokes, scry paths, and result contracts are not implemented.

## Contents

- [Contract](#contract)
- [Pokes](#pokes)
- [Scries](#scries)
- [Results and errors](#results-and-errors)

## Contract

The application agent is `%plot`. Its current implementation defines no
public chart pokes or scries.

| API element | Meaning | Current Plot contract |
|---|---|---|
| Poke mark | Identifies the submitted payload's type | No chart mark |
| Poke payload | Describes a requested action and its inputs | No chart action mold |
| Poke acknowledgement | Indicates whether the poke succeeded or failed | No chart result carried by the acknowledgement |
| Scry path | Selects information for a read-only query | No public chart path |
| Scry response | Returns the value exposed at that path | No chart response mold |
| Result delivery | Makes computed output available to callers | No chart result protocol |

## Pokes

Gall delivers pokes to `on-poke`. A caller needs an agent, a supported mark,
and a payload matching that mark. Plot currently handles
`%handle-http-request` for its Eyre integration; this is not a chart command.
Other marks are delegated to the default handler.

No chart creation, styling, composition, rendering, or saving action has
been defined. The mold and arm names in this reference do not establish
poke marks or action tags.

## Scries

Gall routes read-only queries through `on-peek`. Plot delegates that arm to
the default handler and defines no public chart paths. A scry cannot create
a chart, update its styling, or initiate rendering.

The agent's saved state is version-tagged and empty. It contains no chart
definitions, datasets, or rendered results to expose. Persistence alone
would not create a scry API: paths and response types must also be defined.

## Results and errors

A successful poke acknowledgement is not a rendered chart. A chart API
must separately define how callers obtain output, whether through retained
results exposed by scries or a result-delivery protocol. Plot defines
neither. It also has no chart-specific validation errors or result types.

[Reference](../reference.md) · [Users Guide](../users-guide.md)
