# Gall API

The chart molds, core transforms, and JSON serializer are available as
libraries, but the `%plot` agent has no chart commands, chart scries, or
chart result subscriptions yet. Library calls do not submit or store charts.

## Contents

- [Current interface](#current-interface)
- [Planned commands](#planned-commands)
- [Planned reads and subscriptions](#planned-reads-and-subscriptions)
- [Errors](#errors)

## Current interface

Two agents run from the `%plot` desk. `%plot-web` owns `/apps/plot`: Eyre
serves its static assets from its response cache, authentication required,
and its only poke is `%handle-http-request`. The `/http-response/...` watch
belongs to that HTTP integration, not to chart result delivery.

`%plot` binds no routes and handles no pokes, watches or scries yet. Its
state is `state:plot`, an empty `charts` map and default `settings`,
unversioned: loading keeps a saved value when it fits the current mold,
otherwise starts empty.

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

Chart access is intended to be local to the ship. The payload molds are
defined in `sur/plot.hoon`: `command:plot`, `update:plot`, `source:plot`,
`located:plot`, `settings:plot` and `chart-entry:plot`. The marks, handling
and validation are not implemented.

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
