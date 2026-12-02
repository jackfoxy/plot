# Plot

Urbit plotting workbench skeleton using the source-vendored urui shell.
The chart API is planned around ideas from Plotly.NET. No chart renderer,
chart persistence, or Plotly runtime is implemented yet.

The authenticated `/apps/plot` page provides three empty panes and a Help
modal containing About Plot and Plotly.NET credits. The Gall agent saves a
version-tagged empty state and serves the shell and bundled Ace assets.

## Layout

```text
desk/
  app/plot.hoon          Gall agent and authenticated HTTP routes
  sur/plot.hoon          Versioned application state
  lib/plot-web.hoon      App shell configuration and browser bootstrap
  lib/urui-*.hoon        Synced framework (edit upstream)
  mar/                  Clay marks
  gen/plot/             Future generators
  ted/                  Future threads
  tests/                Hoon tests, including synced urui suites
  web/ace/              Vendored editor assets
  doc/users-guide.md    Intentionally empty
  doc/about.md          Credits
  doc.toc               Documentation navigation
  desk.bill             Agent installation list
  desk.docket-0         Grid metadata
  sys.kelvin            Supported kernel versions
bin/assets.txt          Offline asset compilation manifest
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

Original Plot code: [MIT](LICENSE). [Plotly.NET](https://plotly.net/) is
credited as inspiration for the planned chart API. See
[THIRD_PARTY.md](THIRD_PARTY.md) for bundled dependencies and their licenses.
