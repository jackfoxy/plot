# Gall API

The chart molds are available, but the `%plot` agent has no chart commands,
chart scries, or chart result subscriptions yet.

## Contents

- [Current interface](#current-interface)
- [Planned commands](#planned-commands)
- [Planned reads and subscriptions](#planned-reads-and-subscriptions)
- [Errors](#errors)

## Current interface

`%plot` currently serves the authenticated page and assets at `/apps/plot`.
Its handled poke is `%handle-http-request` for Eyre. The
`/http-response/...` watch belongs to that HTTP integration, not to chart
result delivery. `on-peek` defines no chart paths.

The agent state is currently `~` and unversioned. Loading keeps a saved value
when it fits the current state mold, otherwise starts empty. There is no
named-chart store. A separate `%plot-web` agent remains planned; the existing
`lib/plot-web.hoon` builds the page and is not an agent.

## Planned commands

The intended chart command mark is `%plot-command`. It does not exist yet;
these action names are not executable payloads:

| Action | Intended effect |
|---|---|
| `%run` | Evaluate chart source |
| `%cancel` | Cancel an evaluation request |
| `%put` | Store a named chart |
| `%patch` | Change a named chart |
| `%add-traces` | Append traces to a named chart |
| `%delete` | Remove a named chart |
| `%settings` | Change evaluation or network settings |

Chart access is intended to be local to the ship. Payload molds, validation,
and error response types are not implemented.

## Planned reads and subscriptions

| Path | Intended use |
|---|---|
| `/x/charts` | Scry the named-chart list |
| `/x/chart/[name]` | Scry one named chart |
| `/charts` | Watch chart-list changes |
| `/chart/[name]` | Watch changes to one chart |
| `/result/[uid]` | Receive a request result |

The planned request flow is to watch the result path before submitting its
matching command, then receive a `%plot-update` fact and a kick. No update
mark or request protocol is implemented yet. A poke acknowledgement would
only report acceptance or failure, not carry the chart result.

## Errors

There are no stable chart error tags. Normal Hoon type-checking can reject
invalid chart nouns today; it does not provide document-runner diagnostics.
See [Documents](documents.md) for the current type-error reporting limitation.

[Reference](../reference.md) · [Users Guide](../users-guide.md)
