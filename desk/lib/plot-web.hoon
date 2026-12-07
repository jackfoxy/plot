::  plot-web: the Plot workbench, its shell and its JSON requests
::
::    urui owns the document store, editor, file tree, dialogs and
::    session; Plot supplies the Chart store, the Run and Cancel
::    controls, the preview host and its Settings fields. Requests and
::    replies of %plot-web's POST routes are built here, ready for the
::    browser: figures completed with the workbench theme and drawn
::    offline (+served), errors as the editor's diagnostic.
::
/-  urui, plot
/+  shell=urui-shell, ucss=urui-css, ujs=urui-js, ufiles=urui-files
/+  ucfg=urui-config, uace=urui-ace, pj=plot-json, pt=plot-theme
/+  job=plot-job, pjs=plot-web-js, stats=plot-stats, maps=plot-map
|%
+|  %config
::
++  file-root
  ::  chart documents live under this path in the %plot desk
  ::
  /charts
::
++  shown-max
  ::  tabs whose last good figure is kept
  ::
  16
::
++  config
  ^-  app-config:urui
  :*  [%plot 'Plot' '/apps/plot' 'plot.session.v1' 1]
      [350 150 180 10 25 70 262.144]
      slots
      shortcuts
      ~[[%ready 'Ready'] [%running 'Running'] [%empty 'No chart']]
      `'/docs/d/plot/'
      :*  '/apps/plot/ace'  'plotAceAssets'  '1.44.0'
          'ace/mode/hoon'  'ace/theme/github'  'ace/theme/monokai'
          :~  'ace/ext/beautify'  'ace/ext/prompt'
              'ace/ext/searchbox'  'ace/ext/settings_menu'
          ==
          |
      ==
      %columns  |  `chart-files  ~
  ==
::
++  chart-files
  ::  one store, Chart: Hoon documents and CSV tables anywhere under
  ::  +file-root; a CSV file shows as a table, its text in the editor
  ::
  ^-  files:urui
  :*  '/apps/plot/files'
      :~  :*  name=%chart
              noun='Chart'
              untitled='untitled'
              starter=starter
              roots=~[[~ ~[%hoon %csv] ~ &]]
              preview=~
              actions=~[%open %save %save-as %copy]
              refs=|
              share=~
              kinds=~
              modes=~[[%csv 'ace/mode/text']]
              live=|
          ==
      ==
      ~[[%chart-files %chart ~]]
  ==
::
++  starter
  ::  a new chart document: the users guide's first chart
  ::
  ^-  @t
  %-  of-wain:format
  :~  '/-  plot'
      '/+  lib=plot'
      '=/  readings=chart:plot'
      '  :*  :~  :-  %scatter'
      '          :~  [%x %rd ~[.~0 .~5 .~10 .~15]]'
      '              [%y %rd ~[.~18 .~21 .~23 .~22]]'
      '              [%mode ~[%lines %markers]]'
      '              [%name \'Room A\']'
      '          =='
      '      =='
      '      ~  ~  ~  ~'
      '  =='
      '%+  pipe:lib  readings'
      ':~  (with-title:lib \'Temperature\')'
      '    (with-x-axis:lib 1 ~[[%title ~[[%text \'Minutes\']]]])'
      '=='
  ==
::
++  file-policy
  ::  urui's policy with Hoon stored as a cord
  ::
  ^-  policy:ufiles
  =/  policy  (make-policy:ufiles chart-files file-root &)
  ::  CSV files are stored as their text (mar/csv: a cord noun)
  ::
  policy(codecs [[%csv %cord] [%hoon %cord] codecs.policy])
::
++  slots
  ^-  (list slot:urui)
  :~  ['paneBands' %urui %record ~]
      ['paneWidth' %urui %scalar ~]
      ['paneHeight' %urui %scalar ~]
      ['explorerWidth' %urui %scalar ~]
      ['explorerOpen' %urui %scalar ~]
      ['explorerView' %urui %scalar ~]
      ['explorerOrder' %urui %scalar ~]
      ['docsTabs' %urui %tabs ~]
      ['nextDocs' %urui %next ~]
      ['chartTabs' %urui %tabs `%chart]
      ['activeChartTabId' %urui %active `%chart]
      ['nextChartTab' %urui %next `%chart]
      ['preferences.theme' %urui %scalar ~]
      ['preferences.layout' %urui %scalar ~]
      ['preferences.keybindings' %urui %scalar ~]
      ['resultOpen' %urui %scalar ~]
      ['fileTrees' %urui %record ~]
  ==
::
++  shortcuts
  ::  F1 and F2 displace Ace's command palette and fold widget, which
  ::  stay at Ctrl-, and Alt-F2. Ctrl-Enter is Ace's fullscreen in the
  ::  upstream table, absent from the pinned bundle, as in graph-viz.
  ::  Alt-O and Alt-C, not Ctrl-O and Ctrl-Shift-C, as in quiz.
  ::
  ^-  (list shortcut:urui)
  :~  ['F1' 'help' %always %override `'Help']
      ['F2' 'settings' %always %override `'Settings']
      ['Ctrl-Enter' 'run' %always %override `'Run the chart']
      ['Ctrl-S' 'save:chart' %always %free `'Save the chart document']
      ['Ctrl-Shift-S' 'save-as:chart' %always %free `'Save as a new file']
      ['Alt-O' 'open:chart' %no-editor %free `'Open a saved chart']
      ['Alt-C' 'copy:chart' %no-editor %free `'Copy the chart document']
  ==
::
+|  %page
::
++  pinned
  ::  a band the user cannot hide
  ::
  |=  [name=@tas item=band-item:urui]
  ^-  band:urui
  [name [~ & ''] item]
::
++  reference-pane
  ^-  pane:urui
  :*  %reference  'explorer-pane'  'Plot explorer'  %read-only  ~
      :~  %+  pinned  %tabs
          :-  %tabs
          :~  :*  %view  'Plot explorer'  %views  ~
                  ~[[%chart-files 'Charts'] [%named 'Named charts']]
                  ~  |  &
              ==
          ==
          (pinned %body [%panel 'explorer-body' ~ upload-form])
      ==
  ==
::
++  upload-form
  ::  the explorer's CSV upload: a file into file-root, as a table
  ::
  ^-  marl
  =/  enc=tape  "multipart/form-data"
  :~  ;form#plot-upload(method "post", action "/apps/plot/upload", enctype enc)
        ;label(for "plot-upload-file"): Upload a CSV table
        ;input#plot-upload-file(type "file", name "file", accept ".csv");
        ;button(type "submit"): Upload
      ==
  ==
::
++  editor-pane
  ^-  pane:urui
  :*  %editor  'editor-pane'  'Chart editor'  %read-write  `%chart
      :~  (pinned %head [%heading `'Chart' `'run-status' run-controls])
          %+  pinned  %tabs
          :-  %tabs
          ~[[%document 'Open charts' %documents `%chart ~ `'New chart' & &]]
          %+  pinned  %body
          [%panel 'editor-body' `['chart-editor' 'Hoon source' ''] ~]
      ==
  ==
::
++  run-controls
  ^-  marl
  :~  ;button#plot-run(type "button", data-chord "run"): Run
      ;button#plot-cancel(type "button", disabled ""): Cancel
  ==
::
++  result-pane
  ^-  pane:urui
  :*  %result  'result-pane'  'Preview'  %read-only  ~
      :~  (pinned %head [%heading `'Preview' `'preview-status' export-controls])
          %+  pinned  %tabs
          [%tabs ~[[%main 'Preview' %fixed ~ ~[[%figure 'Figure']] ~ | |]]]
          %+  pinned  %body
          :^  %panel  'preview-body'  ~
          :~  ;p#plot-error(role "alert", hidden "");
              ;div#plot-preview;
          ==
      ==
  ==
::
++  export-controls
  ::  downloads of the chart shown: files built on the ship, images
  ::  drawn by plotly in the browser
  ::
  ^-  marl
  :~  ;button#plot-export-json(type "button", title "Figure JSON"): JSON
      ;button#plot-export-html(type "button", title "Standalone page"): HTML
      ;button#plot-export-png(type "button", title "PNG image"): PNG
      ;button#plot-export-svg(type "button", title "SVG image"): SVG
  ==
::
++  settings-fields
  ::  %plot's settings, as they are now; app.js saves each change
  ::
  |=  s=settings:plot
  ^-  marl
  =/  seconds=tape  (a-co:co (div limit.s ~s1))
  :~  ;fieldset#plot-evaluation.settings-field
        ;legend.settings-label: Chart evaluation
        ;label.preference
          ;+  (checkbox 'plot-auto-run' auto-run.s)
          ;span: Run while editing
        ==
        ;label.preference
          ;span: CPU limit (seconds)
          ;input#plot-cpu(type "number", min "1", max "60", value "{seconds}");
        ==
      ==
      ;fieldset#plot-network.settings-field
        ;legend.settings-label: Maps over the network
        ;label.preference
          ;+  (checkbox 'plot-remote-tiles' remote-tiles.s)
          ;span: Remote tile styles
        ==
        ;label.preference
          ;+  (checkbox 'plot-remote-symbols' remote-symbols.s)
          ;span: Remote map symbols
        ==
        ;p#plot-settings-state(role "status");
      ==
  ==
::
++  checkbox
  |=  [id=@t on=?]
  ^-  manx
  =/  attrs=mart  ~[[%type "checkbox"] [%id (trip id)]]
  [[%input ?.(on attrs (snoc attrs [%checked ""]))] ~]
::
++  help
  ^-  marl
  :~  ;div#fallback-help-content
        ;h3: About Plot
        ;p: Plot — a plotting workbench for Urbit.
        ;p
          ; Charts are Hoon documents in the %plot desk, under /charts.
          ; Run compiles the open document on the ship and previews its
          ; chart; an error is marked in the editor and the last good
          ; chart stays.
        ==
        ;p: Settings holds auto-run, the CPU limit, and map network use.
        ;+  (shortcut-list:shell shortcuts)
        ;p: On macOS use Command for Ctrl.
        ;p
          ;span: Credits: Plotly.NET — the chart molds are translated from it.
          ;a
            =href  "https://plotly.net/"
            =target  "_blank"
            =rel  "noopener noreferrer"
            ; Plotly.NET
          ==
        ==
        ;p: Built with urui. Plot application code is MIT licensed.
        ;p: Third-party components retain their respective licenses.
      ==
      ;div#docs-help-content.docs-help-content(hidden "")
        ;nav#docs-help-nav.docs-help-nav(aria-label "Plot documentation")
          ;p: Loading documentation…
        ==
      ==
  ==
::
++  spec
  ::  the page's settings fields show `s`; app.js's config is the same
  ::  for any settings
  ::
  |=  s=settings:plot
  ^-  shell-spec:urui
  :*  config
      ~[;h1.app-title:"Plot"]
      :~  ;nav.toolbar(aria-label "Plot controls")
            ;+  settings-button:shell
            ;+  help-button:shell
          ==
      ==
      [reference-pane editor-pane result-pane]
      help
      ~
      ~['/apps/plot/app.css']
      :~  '/apps/plot/ace/ace.js'
          '/apps/plot/ace/config.js'
          '/apps/plot/ace/mode-hoon.js'
          '/apps/plot/ace/theme-github.js'
          '/apps/plot/ace/theme-monokai.js'
          '/apps/plot/ace/ext-beautify.js'
          '/apps/plot/ace/ext-prompt.js'
          '/apps/plot/ace/ext-searchbox.js'
          '/apps/plot/ace/ext-settings_menu.js'
          '/apps/plot/plotly.js'
          '/apps/plot/app.js'
      ==
      ~[;link(rel "icon", type "image/x-icon", href "/apps/plot/favicon.ico");]
      (settings-fields s)
  ==
::
++  page
  |=  s=settings:plot
  ^-  @t
  (crip (en-xml:html (build:shell (spec s))))
::
++  css
  ^-  @t
  %+  rap  3
  :~  (compose:ucss ~[%tokens %controls %shell %explorer %tabs %dialogs])
      '''
      #settings-modal .settings-card > .settings-field { margin-top: 1rem; }
      #chart-editor { height: 100%; min-height: 12rem; }
      #result-pane { flex-direction: column; }
      #result-pane > .pane-header { flex: 0 0 auto; }
      #result-pane-tabs { display: none; }
      #result-pane-body { flex: 1 1 auto; min-height: 0; }
      #preview-body { display: flex; flex-direction: column;
        overflow: hidden; padding: .5rem; }
      #plot-preview { flex: 1 1 auto; min-height: 12rem; }
      #plot-error { color: var(--danger); white-space: pre-wrap;
        font-size: .85rem; margin: 0 0 .5rem; }
      .named-list { list-style: none; margin: 0; padding: 0; }
      .named-chart { width: 100%; text-align: left; border: 0;
        background: transparent; color: var(--accent); font: inherit;
        padding: .2rem .5rem; cursor: pointer; }
      .named-chart:hover { background: var(--background); }
      .named-chart span { color: var(--muted); font-size: .8rem; }
      .named-empty { color: var(--muted); padding: .5rem; margin: 0; }
      '''
      (compose:ucss ~[%responsive])
  ==
::
++  javascript
  ^-  @t
  (rap 3 ~[(emit:ucfg (spec *settings:plot)) core:ujs app-js:pjs])
::
++  ace-config-js
  ^-  @t
  =/  cfg  config
  (config-js:uace ace-spec.cfg)
::
+|  %requests
::
++  parse-run
  ::  POST run: the tab, its document's desk path, the editor text and
  ::  the theme. A draft, path null, runs as /draft/[tab]/hoon.
  ::
  |=  body=json
  ^-  (unit [tab=@t =path text=@t =theme:plot])
  =*  de  dejs:format
  =/  got
    %-  mole  |.
    %.  body
    %-  ot:de
    :~  tab+so:de
        path+(mu:de (ar:de so:de))
        text+so:de
        theme+(su:de (perk %light %dark ~))
    ==
  ?~  got  ~
  =/  [tab=@t rel=(unit (list @t)) text=@t =theme:plot]  u.got
  ?.  ((sane %ta) tab)  ~
  ?~  rel  `[tab /draft/[tab]/hoon text theme]
  =/  segments=(list @t)  u.rel
  ?.  (levy segments (sane %tas))  ~
  ?.  ?&  (gte (lent segments) 2)
          ?|  =('hoon' (rear segments))
              =('csv' (rear segments))
          ==
      ==
    ~
  `[tab (weld file-root `path`segments) text theme]
::
++  parse-tab
  ::  POST cancel: the tab
  ::
  |=  body=json
  ^-  (unit @t)
  (mole |.(((ot:dejs:format ~[tab+so:dejs:format]) body)))
::
++  parse-figure
  ::  POST figure: the tab now shown, and the theme
  ::
  |=  body=json
  ^-  (unit [tab=@t =theme:plot])
  =*  de  dejs:format
  %-  mole  |.
  %.  body
  (ot:de ~[tab+so:de theme+(su:de (perk %light %dark ~))])
::
++  parse-named
  ::  POST named: the change the browser last saw, null for none
  ::
  |=  body=json
  ^-  (unit (unit @ud))
  =*  de  dejs:format
  (mole |.(((ot:de ~[since+(mu:de ni:de)]) body)))
::
++  parse-watch
  ::  POST watch: a named chart, the revision the browser has, theme
  ::
  |=  body=json
  ^-  (unit [name=@ta rev=@ud =theme:plot])
  =*  de  dejs:format
  =/  got
    %-  mole  |.
    %.  body
    %-  ot:de
    :~  name+so:de
        rev+ni:de
        theme+(su:de (perk %light %dark ~))
    ==
  ?~  got  ~
  ?.  ((sane %ta) -.u.got)  ~
  got
::
++  parse-settings
  ::  POST settings; the CPU limit in whole seconds
  ::
  |=  body=json
  ^-  (unit settings:plot)
  =*  de  dejs:format
  =/  got
    %-  mole  |.
    %.  body
    %-  ot:de
    :~  ['autoRun' bo:de]
        ['limit' ni:de]
        ['remoteTiles' bo:de]
        ['remoteSymbols' bo:de]
    ==
  ?~  got  ~
  =/  [auto=? seconds=@ud tiles=? symbols=?]  u.got
  =/  s=settings:plot  [auto (mul ~s1 seconds) tiles symbols]
  ?.((valid-settings:job s) ~ `s)
::
+|  %replies
::
++  message
  |=  [status=@t text=@t]
  ^-  json
  (pairs:enjs:format ~[status+s+status message+s+text])
::
++  stale
  ::  a run whose answer the browser must not apply
  ::
  ^-  json
  (pairs:enjs:format ~[status+s+'stale'])
::
++  run-reply
  ::  a run's answer: the themed figure, or every error as text and the
  ::  first located one as the editor's diagnostic
  ::
  |=  $:  out=(each output:plot (list located:plot))
          =theme:plot
          net=[tiles=? symbols=?]
      ==
  ^-  json
  ?:  ?=(%& -.out)
    =/  got  (served figure.p.out theme net)
    ?:  ?=(%| -.got)  (message 'error' p.got)
    %-  pairs:enjs:format
    :~  status+s+'ok'
        message+s+'Done'
        figure+p.got
        geo+b+(needs-geo:maps p.got)
    ==
  =/  errors=(list located:plot)  p.out
  =/  first=(list located:plot)  (skip errors |=(e=located:plot =(/ path.e)))
  %-  pairs:enjs:format
  :~  status+s+'error'
      message+s+(of-wain:format (turn errors error-line))
      diagnostic+?~(first ~ (diagnostic i.first))
  ==
::
++  diagnostic
  ::  the shape of the urui editor adapter's setDiagnostic
  ::
  |=  e=located:plot
  ^-  json
  %-  pairs:enjs:format
  :~  line+(numb:enjs:format row.e)
      column+(numb:enjs:format col.e)
      message+s+text.e
  ==
::
++  error-line
  ::  an error as one line of text; an unlocated one is its text alone
  ::
  |=  e=located:plot
  ^-  @t
  ?:  =(/ path.e)  text.e
  =/  row=@t  (crip (a-co:co row.e))
  =/  col=@t  (crip (a-co:co col.e))
  (rap 3 ~['line ' row ', column ' col ': ' text.e])
::
++  figure-reply
  ::  a tab's last good figure, themed, or null
  ::
  |=  $:  shown=(list [tab=@t =output:plot name=@t])
          tab=@t
          =theme:plot
          net=[tiles=? symbols=?]
      ==
  ^-  json
  =/  hit  (skim shown |=([t=@t *] =(t tab)))
  %-  pairs:enjs:format
  ?~  hit  ~[figure+~ message+s+'No chart']
  =/  got  (served figure.output.i.hit theme net)
  ?:  ?=(%| -.got)  ~[figure+~ message+s+p.got]
  ~[figure+p.got message+s+'Ready' geo+b+(needs-geo:maps p.got)]
::
++  list-reply
  ::  the named-chart listing, as Sail, and the change it reflects
  ::
  |=  [changes=@ud charts=(list chart-summary:plot)]
  ^-  json
  %-  pairs:enjs:format
  :~  status+s+'ok'
      since+(numb:enjs:format changes)
      html+s+(crip (en-xml:html (named-list charts)))
  ==
::
++  named-list
  |=  charts=(list chart-summary:plot)
  ^-  manx
  ?~  charts
    ;p.named-empty: No named charts. Local agents publish them to %plot.
  ;ul.named-list
    ;*  %+  turn  `(list chart-summary:plot)`charts
        |=  c=chart-summary:plot
        =/  name=tape  (trip name.c)
        =/  rev=tape  (a-co:co rev.c)
        ;li
          ;button.named-chart(type "button", data-name "{name}")
            ; {name}
            ;span:  rev {rev}
          ==
        ==
  ==
::
++  chart-reply
  ::  a named chart, completed and themed for the preview
  ::
  |=  $:  name=@ta
          entry=chart-entry:plot
          =theme:plot
          net=[tiles=? symbols=?]
      ==
  ^-  json
  =/  rev=@t  (crip (a-co:co rev.entry))
  =/  got  (served (completed figure.entry) theme net)
  ?:  ?=(%| -.got)  (message 'error' (rap 3 ~[name ': ' p.got]))
  %-  pairs:enjs:format
  :~  status+s+'ok'
      rev+(numb:enjs:format rev.entry)
      message+s+(rap 3 ~[name ', revision ' rev ', live'])
      figure+p.got
      geo+b+(needs-geo:maps p.got)
  ==
::
++  deleted-reply
  |=  name=@ta
  ^-  json
  (message 'deleted' (cat 3 name ' was deleted'))
::
++  completed
  ::  a stored figure with plot-stats' precomputations, as plotly
  ::  would draw it; the stored one if it does not decode
  ::
  |=  figure=json
  ^-  json
  =/  got  (de-chart:pj figure)
  ?:  ?=(%| -.got)  figure
  =/  done  (mule |.((en-chart:pj (complete:stats p.got))))
  ?:(?=(%& -.done) p.done figure)
::
++  remember
  ::  keep a tab's last good figure, newest first, at most +shown-max
  ::
  |=  $:  shown=(list [tab=@t =output:plot name=@t])
          tab=@t
          =output:plot
          name=@t
      ==
  ^-  (list [tab=@t =output:plot name=@t])
  =/  kept=(list [tab=@t =output:plot name=@t])
    [[tab output name] (skip shown |=([t=@t *] =(t tab)))]
  (scag shown-max kept)
::
++  themed
  ::  a figure completed for the workbench theme: Plotly.NET's default
  ::  template in light, +plot-dark in dark, unless the document chose
  ::  a template
  ::
  |=  [figure=json =theme:plot]
  ^-  json
  ?.  ?=([%o *] figure)  figure
  =/  layout=json  (~(gut by p.figure) 'layout' o+~)
  ?.  ?=([%o *] layout)  figure
  ?:  (~(has by p.layout) 'template')  figure
  =/  tpl=template:plot  ?-(theme %light plotly:pt, %dark plot-dark:pt)
  =/  encoded=json  (~(template en:pj & tables:pj) tpl)
  =.  p.layout  (~(put by p.layout) 'template' encoded)
  =/  done=json  o+(~(put by p.figure) 'layout' layout)
  ?:(?=(%light theme) done (shade:maps done '#37373d'))
::
++  served
  ::  a figure as the browser gets it: drawn offline unless the
  ::  settings allow the network, then themed; or why it cannot be
  ::
  |=  [figure=json =theme:plot net=[tiles=? symbols=?]]
  ^-  (each json @t)
  =/  got  (offline:maps figure net)
  ?:  ?=(%| -.got)  [%| why.p.got]
  [%& (themed p.got theme)]
::
+|  %glyphs
::
++  glyph-fonts
  ::  the Open Sans glyph sets on the desk, under /web/glyphs
  ::
  ^-  (list @ta)
  ~[%open-sans-regular %open-sans-bold %open-sans-italic %open-sans-bold-italic]
::
++  glyph-ranges
  ::  the glyph ranges on the desk: Latin, Latin Extended, punctuation
  ::
  ^-  (list @ta)
  ~['0-255' '256-511' '8192-8447']
::
++  glyph
  ::  a glyph request, `fontstack/range.pbf` after /glyphs/, as the desk
  ::  file that answers it: the first font of the stack the desk has,
  ::  else the first font's weight and slant in Open Sans; ~ for a
  ::  range the desk lacks, which the route answers empty
  ::
  |=  rest=@t
  ^-  (unit [font=@ta range=@ta])
  =/  text=tape  (trip rest)
  =/  slash  (find "/" (flop text))
  ?~  slash  ~
  =/  cut  (sub (lent text) +(u.slash))
  =/  stack=tape  (fall (de-urlt:html (scag cut text)) (scag cut text))
  =/  file=tape  (slag +(cut) text)
  ?.  =(".pbf" (slag (sub (lent file) (min 4 (lent file))) file))  ~
  =/  range=@ta  (crip (scag (sub (lent file) 4) file))
  ?~  (find ~[range] glyph-ranges)  ~
  =/  names=(list tape)
    %+  turn  (split stack ',')
    trim-space
  =/  kebab
    |=  n=tape
    ^-  @ta
    (rap 3 (turn (cass n) |=(c=@tD ^-(@t ?:(=(' ' c) '-' c)))))
  =/  have=(list @ta)
    (skim (turn names kebab) |=(f=@ta ?=(^ (find ~[f] glyph-fonts))))
  ?^  have  `[i.have range]
  =/  first=tape  ?~(names "" i.names)
  =/  has  |=(w=tape ?=(^ (find w first)))
  =/  bold  |((has "Bold") (has "Black") (has "Semibold"))
  =/  italic  (has "Italic")
  =/  font=@ta
    ?:  &(bold italic)  %open-sans-bold-italic
    ?:  bold  %open-sans-bold
    ?:  italic  %open-sans-italic
    %open-sans-regular
  `[font range]
::
++  split
  |=  [t=tape sep=@t]
  ^-  (list tape)
  =|  out=(list tape)
  =|  cur=tape
  |-  ^-  (list tape)
  ?~  t  (flop [(flop cur) out])
  ?:  =(sep i.t)  $(t t.t, out [(flop cur) out], cur ~)
  $(t t.t, cur [i.t cur])
::
++  trim-space
  |=  t=tape
  ^-  tape
  =/  drop
    |=  t=tape
    ^-  tape
    ?~  t  ~
    ?.  =(' ' i.t)  t
    $(t t.t)
  (flop (drop (flop (drop t))))
--
