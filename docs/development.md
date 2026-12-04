# Development boundaries

`sur/plot.hoon` owns every mold: application state and the hand-written
value molds above its `::  ---- translated:` line, the translated chart
molds below it. Never edit below the line; change `bin/schema/` inputs and
rerun `bin/schema/translate.mjs`, then `bin/schema/coverage.mjs`. Import it
faced (`/-  plot`), never `*plot`: it defines thousands of names.

`app/plot.hoon` owns chart state and the noun API; it binds no routes.
`app/plot-web.hoon` owns HTTP: it binds `/apps/plot` and puts static assets in
Eyre's response cache on every load. `lib/plot-web.hoon` owns the Plot shell
configuration and browser bootstrap. Keep future chart constructors and
serializers in separate pure libraries; `lib/` files define no molds.

The desk has no chart actions, file API, or renderer yet. It rejects
unknown HTTP routes and requires an authenticated ship session for assets.
Agent state is unversioned: `on-load` keeps the old state when it still
fits the mold, otherwise starts empty.

Urui source is copied, not symlinked. Update it using the upstream sync tool;
do not edit framework copies in this repository. Preserve dependency licenses.
