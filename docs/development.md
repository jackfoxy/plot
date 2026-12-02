# Development boundaries

`sur/plot.hoon` owns application state; `app/plot.hoon` owns Gall and HTTP.
`lib/plot-web.hoon` owns the Plot shell configuration and browser bootstrap.
Keep future chart constructors and serializers in separate pure libraries.

The initial desk has no chart actions, file API, or renderer. It rejects
unknown HTTP routes and requires an authenticated ship session for assets.
The users guide is deliberately zero bytes. Fill it as features ship.

Urui source is copied, not symlinked. Update it using the upstream sync tool;
do not edit framework copies in this repository. Preserve dependency licenses.
