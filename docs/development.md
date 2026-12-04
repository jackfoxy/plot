# Development boundaries

`sur/plot.hoon` owns every mold: application state and the hand-written
value molds above its `::  ---- translated:` line, the translated chart
molds below it. Never edit below the line; change `bin/schema/` inputs and
rerun `bin/schema/translate.mjs`, then `bin/schema/coverage.mjs`. Import it
faced (`/-  plot`), never `*plot`: it defines thousands of names.

`app/plot.hoon` owns chart state and the noun API; it binds no routes.
`app/plot-web.hoon` owns HTTP at `/apps/plot`. The page is built for each GET
with current settings; it is not cached. Other static assets use Eyre's
authenticated response cache, refreshed on load. `doc.toc` is served with
its documentation hash. `lib/plot-web.hoon` owns the shell configuration,
request parsers, and themed replies; `lib/plot-web-js.hoon` supplies browser
rendering, resize, and control wiring. Chart transforms, serialization,
document compilation, and queue operations live in separate libraries;
`sur/plot.hoon` owns their domain molds.

`%plot` handles local `%run`, `%cancel`, and `%settings` commands and sends
noun `%plot-update` results on `/result/[uid]`. Watch before poking. The
runner pins imports to one `%plot` revision, blocks document scries, and
bounds its parse and compile/evaluate/encode steps with the CPU limit.
`/x/settings` scries the saved settings. `%plot-web` handles authenticated
POST `/files`, `/run`, `/cancel`, `/figure`, and `/settings` routes under
`/apps/plot`. The urui `chart` store reads and writes `.hoon` documents under
`/charts` in the `%plot` desk. The workbench edits, runs, saves, and previews
charts with `Plotly.react`; themes and diagnostics are prepared on the ship.
Superseded or inactive-tab results are answered `stale` by `%plot-web`.
Named-chart actions and chart scries remain pending. Unknown HTTP routes
are rejected; the page, API, and assets require an authenticated ship session.

Agent state is unversioned: `on-load` keeps saved charts and settings when
they fit the mold, otherwise starts with defaults. Active and queued jobs
are transient and cleared on agent reload. `%plot-web` keeps one last good
figure for each of up to 16 tabs in memory. Browser page reloads can redraw
these figures; reloading the agent clears them. See the desk's document
and Gall API references for limits and result delivery.

Urui source is copied, not symlinked. Update it using the upstream sync tool;
do not edit framework copies in this repository. Preserve dependency licenses.
