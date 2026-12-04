# Development boundaries

`sur/plot.hoon` owns every mold: application state and the hand-written
value molds above its `::  ---- translated:` line, the translated chart
molds below it. Never edit below the line; change `bin/schema/` inputs and
rerun `bin/schema/translate.mjs`, then `bin/schema/coverage.mjs`. Import it
faced (`/-  plot`), never `*plot`: it defines thousands of names.

`app/plot.hoon` owns chart state and the noun API; it binds no routes.
`app/plot-web.hoon` owns HTTP: it binds `/apps/plot` and puts static assets in
Eyre's response cache on every load. `lib/plot-web.hoon` owns the Plot shell
configuration and browser bootstrap. Chart transforms, serialization, document compilation,
and queue operations live in separate libraries; `sur/plot.hoon` owns their
domain molds.

`%plot` handles local `%run`, `%cancel`, and `%settings` commands and sends
noun `%plot-update` results on `/result/[uid]`. Watch before poking. The
runner pins imports to one `%plot` revision, blocks document scries, and
bounds its parse and compile/evaluate/encode steps with the CPU limit.
Named-chart actions, scries, the document file API, and the workbench preview
remain pending. Unknown HTTP routes are rejected; assets require an
authenticated ship session.

Agent state is unversioned: `on-load` keeps saved charts and settings when
they fit the mold, otherwise starts with defaults. Active and queued jobs
are transient and cleared on reload. See the desk's document and Gall API
references for limits and result delivery.

Urui source is copied, not symlinked. Update it using the upstream sync tool;
do not edit framework copies in this repository. Preserve dependency licenses.
