# Plot

Urbit plotting workbench using the source-vendored urui shell. The chart
molds in `desk/sur/plot.hoon` are translated from Plotly.NET 6.0.0 and
cover the plotly.js 4.3.1 schema: 47 trace families, layout, config,
frames and display options. No chart encoder, renderer, document runner,
chart persistence, or plotly.js runtime is implemented yet.

The authenticated `/apps/plot` page provides three empty panes and a Help
modal containing About Plot and Plotly.NET credits. `%plot-web` serves the
shell, Ace and the plotly.js 4.3.1 bundle through Eyre's cache; `%plot`
keeps the unversioned chart state.

## Layout

```text
desk/
  app/plot.hoon          Chart state and noun API; binds no routes
  app/plot-web.hoon      Authenticated HTTP routes and cached assets
  sur/plot.hoon          Every mold: hand-written above the marker line,
                         translated chart molds and +sp enums below it
  lib/plot-table.hoon    Translated encoding table (tag, JSON key, kind)
  lib/plot-web.hoon      App shell configuration and browser bootstrap
  lib/plot-ace-hoon.hoon Ace Hoon mode, as a cord
  lib/urui-*.hoon        Synced framework (edit upstream)
  mar/                  Clay marks
  gen/plot/             Future generators
  ted/                  Future threads
  tests/                Hoon tests, including synced urui suites
  web/ace/              Vendored editor assets
  web/plotly/           Vendored plotly.js 4.3.1 bundle and license
  doc/users-guide.md    Users guide
  doc/reference/        Reference chapters
  doc/about.md          Credits
  doc.toc               Documentation navigation
  desk.bill             Agent installation list
  desk.docket-0         Grid metadata
  sys.kelvin            Supported kernel versions
bin/assets.txt          Offline asset compilation manifest
bin/schema/             Mold translator, coverage check and their inputs
spikes/                 Throwaway measurement code, not part of the desk
LICENSES/               Preserved third-party license notices
```

## Local development

Use a disposable fake ship. Verify its Kelvin matches `desk/sys.kelvin`
before installation. The initial Kelvin file is inherited from the local
working graph-viz desk; this is not a claim of testing on every runtime.

In the dojo:

```hoon
|merge %plot our %base
|mount %plot
```

Copy `desk/` into the mounted `<pier>/plot/` directory without deleting the
base files, then run:

```hoon
|commit %plot
|install our %plot
```

Open `/apps/plot` on the authenticated ship origin. Help opens the About
content. `doc.toc` and `doc/` are ready for a separate docs viewer; this
skeleton does not install a docs application.

## Chart molds

The part of `desk/sur/plot.hoon` below its `::  ---- translated:` line,
and all of `desk/lib/plot-table.hoon`, are written by the translator from
the vendored Plotly.NET sources (`bin/schema/plotly-net/`), the pinned
schema (`bin/schema/plot-schema.json`) and `bin/schema/names.json`. Edit
those inputs, or the hand-written part above the marker, then run:

```sh
node bin/schema/translate.mjs
node bin/schema/coverage.mjs
```

Both are deterministic and need no network. Coverage must report no gaps.

## Framework updates and checks

With the urui checkout beside this repository:

```sh
../urui/bin/sync.sh --dest .
../urui/bin/verify-sync.sh --dest . --strict
VERE=/path/to/vere ../urui/bin/asset-digest.sh --consumer . --spec bin/assets.txt
```

On the development ship, run the synced library suites:

```hoon
-test /=plot=/tests ~
```

Keep app changes in `plot`-named files. Set the actual publishing URL and
confirm metadata before release; no remote or published desk is created.

## License and credits

Original Plot code: [MIT](LICENSE). The chart molds are translated from
[Plotly.NET](https://plotly.net/) and the plotly.js schema, both MIT. The
bundled plotly.js runtime and geo assets are MIT; the bundled Open Sans map
glyphs are Apache-2.0. See [THIRD_PARTY.md](THIRD_PARTY.md) for bundled
dependencies and their licenses.
