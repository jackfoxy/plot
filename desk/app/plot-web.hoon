::  %plot-web: Sail and HTTP boundary for Plot; owns /apps/plot.
::
::    The page is built on each GET, its Settings fields showing %plot's
::    settings. The other static assets go out through Eyre's response
::    cache with auth required, set again on every load. doc.toc is
::    answered here so it carries the docs hash. %plot binds no routes.
::
::    GET /glyphs/{fontstack}/{range}.pbf serves the desk's map glyphs
::    (lib/plot-map.hoon points map styles here), the first font of the
::    stack the desk has; a range the desk lacks is answered empty.
::    Figures go out drawn offline unless %plot's settings allow the
::    network; a geo figure's reply says so, and the browser then loads
::    /plotly/geo-assets.js once.
::
::    POST routes, JSON in and out:
::      /files     the urui file wire: chart documents under /charts
::      /run       run the editor's text; held open until the run's
::                 /result/[uid] fact, a newer run of the tab, a cancel,
::                 or +run-timeout
::      /cancel    stop a tab's open run
::      /figure    the tab now shown: its last good figure, themed
::      /settings  %plot's settings, answered when %plot acks them
::
::    GET /export.json and /export.html download the chart shown (a
::    document's last good figure or a named chart), themed by
::    ?theme=; the page carries the smallest plotly.js bundle that draws
::    it (lib/plot-sail.hoon). With nothing shown they answer 204.
::      /named     the named-chart listing as HTML, held until it
::                 changes or +hold-time
::      /watch     a named chart, completed and themed, held until its
::                 next revision or +hold-time; it becomes the chart shown
::
::    Named charts come from %plot's /charts subscription; each change
::    answers the holds it concerns. A hold for a chart no longer shown
::    is answered stale, as a superseded run is.
::
::    A run's result is dropped, and its request answered stale, when a
::    newer run of its tab replaced it or another tab is now shown.
::    Nothing here is saved: open requests do not survive a reload.
::
/-  plot
/+  default-agent, dbug, server, sail=plot-sail, maps=plot-map
/+  multipart
/+  web=plot-web, ace-hoon=plot-ace-hoon, uhttp=urui-http, ufiles=urui-files
/*  ace-core    %js   /web/ace/ace/js
/*  ace-light   %js   /web/ace/theme-github/js
/*  ace-dark    %js   /web/ace/theme-monokai/js
/*  ace-beaut   %js   /web/ace/ext-beautify/js
/*  ace-prompt  %js   /web/ace/ext-prompt/js
/*  ace-search  %js   /web/ace/ext-searchbox/js
/*  ace-sets    %js   /web/ace/ext-settings-menu/js
/*  ace-vim     %js   /web/ace/keybinding-vim/js
/*  ace-lic     %txt  /web/ace/license/txt
/*  plotly-js   %js   /web/plotly/plotly/js
/*  finance-js  %js   /web/plotly/finance/js
/*  cartesian-js  %js   /web/plotly/cartesian/js
/*  geo-js      %js   /web/plotly/geo/js
/*  gl2d-js     %js   /web/plotly/gl2d/js
/*  gl3d-js     %js   /web/plotly/gl3d/js
/*  geo-assets  %js   /web/plotly/geo-assets/js
/*  plotly-lic  %txt  /web/plotly/license/txt
/*  docs-toc    %toc  /doc/toc
/*  tile        %png  /plot/png
/*  favicon     %ico  /favicon/ico
|%
+$  card  card:agent:gall
::
++  base  '/apps/plot'
::
++  text  'text/plain; charset=utf-8'
::
++  run-timeout  ~m5
::
++  hold-time  ~s25
::
++  respond
  |=  [eyre-id=@ta status=@ud body=@t]
  ^-  (list card)
  %+  give-simple-payload:app:server  eyre-id
  (respond:uhttp status text (as-octs:mimes:html body))
::
++  answer
  |=  [eyre-id=@ta status=@ud body=json]
  ^-  (list card)
  =/  type=@t  'application/json; charset=utf-8'
  %+  give-simple-payload:app:server  eyre-id
  (respond:uhttp status type (as-octs:mimes:html (en:json:html body)))
::
++  refuse
  ::  a 400 the browser shows as it shows a run's error
  ::
  |=  [eyre-id=@ta why=@t]
  ^-  (list card)
  (answer eyre-id 400 (message:web 'error' why))
::
++  pages
  ::  the page's two addresses, never cached
  ::
  ^-  (list @t)
  ~['' '/']
::
++  assets
  ::  Static browser assets, by suffix under +base; all are cached.
  ::
  ^-  (list [suffix=@t =asset:uhttp])
  =/  js=@t  'text/javascript; charset=utf-8'
  :+  ['/plot.png' 'image/png' (as-octs:mimes:html tile)]
    ['/favicon.ico' 'image/x-icon' favicon]
  %+  turn
    :~  ['/app.js' js javascript:web]
        ['/app.css' 'text/css; charset=utf-8' css:web]
        ['/plotly.js' js plotly-js]
        ['/plotly/full.js' js plotly-js]
        ['/plotly/finance.js' js finance-js]
        ['/plotly/cartesian.js' js cartesian-js]
        ['/plotly/geo.js' js geo-js]
        ['/plotly/gl2d.js' js gl2d-js]
        ['/plotly/gl3d.js' js gl3d-js]
        ['/plotly/geo-assets.js' js geo-assets]
        ['/plotly-license.txt' text (of-wain:format plotly-lic)]
        ['/ace/ace.js' js ace-core]
        ['/ace/config.js' js ace-config-js:web]
        ['/ace/mode-hoon.js' js mode-js:ace-hoon]
        ['/ace/theme-github.js' js ace-light]
        ['/ace/theme-monokai.js' js ace-dark]
        ['/ace/ext-beautify.js' js ace-beaut]
        ['/ace/ext-prompt.js' js ace-prompt]
        ['/ace/ext-searchbox.js' js ace-search]
        ['/ace/ext-settings_menu.js' js ace-sets]
        ['/ace/keybinding-vim.js' js ace-vim]
        ['/ace/license.txt' text (of-wain:format ace-lic)]
    ==
  |=  [suffix=@t content-type=@t body=@t]
  [suffix content-type (as-octs:mimes:html body)]
::
++  cache
  ::  One Eyre cache entry per asset, served without poking the agent;
  ::  the page's entries are cleared, since it shows live settings.
  ::
  ^-  (list card)
  =/  set=(list card)
    %+  turn  assets
    |=  [suffix=@t =asset:uhttp]
    ^-  card
    =/  entry=cache-entry:eyre  [& %payload (respond:uhttp 200 asset)]
    [%pass /eyre/cache %arvo %e %set-response (cat 3 base suffix) `entry]
  =/  clear=(list card)
    %+  turn  pages
    |=  suffix=@t
    ^-  card
    [%pass /eyre/cache %arvo %e %set-response (cat 3 base suffix) ~]
  (weld clear set)
::
++  plot-command
  |=  [=wire our=ship =command:plot]
  ^-  card
  [%pass wire %agent [our %plot] %poke %plot-command !>(command)]
::
++  close
  ::  answer the open runs `pick` selects with `body`, and cancel them
  ::
  |=  $:  our=ship
          runs=(map @ta run-request:plot)
          pick=$-(run-request:plot ?)
          body=json
      ==
  ^-  [(list card) (map @ta run-request:plot)]
  =/  open=(list [uid=@ta req=run-request:plot])
    (skim ~(tap by runs) |=([@ta req=run-request:plot] (pick req)))
  =/  cards=(list card)
    %-  zing
    %+  turn  open
    |=  [uid=@ta req=run-request:plot]
    ^-  (list card)
    :-  (plot-command /stop/[uid] our [%cancel uid])
    (answer eyre-id.req 200 body)
  =/  kept=(map @ta run-request:plot)
    (malt (skip ~(tap by runs) |=([@ta req=run-request:plot] (pick req))))
  [cards kept]
::
++  listing
  ::  %plot's named charts, or none when it does not answer
  ::
  |=  =bowl:gall
  ^-  (list chart-summary:plot)
  =/  =path  /(scot %p our.bowl)/plot/(scot %da now.bowl)/charts/noun
  =/  got  (mole |.(.^(update:plot %gx path)))
  ?.  ?=([~ %charts *] got)  ~
  charts.u.got
::
++  named-chart
  |=  [=bowl:gall name=@ta]
  ^-  (unit chart-entry:plot)
  =/  =path
    /(scot %p our.bowl)/plot/(scot %da now.bowl)/chart/[name]/noun
  =/  got  (mole |.(.^(update:plot %gx path)))
  ?.  ?=([~ %chart *] got)  ~
  `entry.u.got
::
++  hold-reply
  ::  what a hold answers now, or ~ to keep it open
  ::
  |=  [=bowl:gall bench=workbench:plot =hold:plot]
  ^-  (unit json)
  ?-    -.hold
      %list
    ?:  =(since.hold `changes.bench)  ~
    `(list-reply:web changes.bench (listing bowl))
  ::
      %chart
    ?.  =(`(cat 3 'named:' name.hold) active.bench)  `stale:web
    =/  entry  (named-chart bowl name.hold)
    ?~  entry  `(deleted-reply:web name.hold)
    ?:  (gte rev.hold rev.u.entry)  ~
    `(chart-reply:web name.hold u.entry theme.hold (network bowl))
  ==
::
++  settle
  ::  answer every hold that has an answer now
  ::
  |=  [=bowl:gall bench=workbench:plot]
  ^-  [(list card) workbench:plot]
  =/  ready=(list [id=@ta body=json])
    %+  murn  ~(tap by holds.bench)
    |=  [id=@ta =hold:plot]
    ^-  (unit [id=@ta body=json])
    (bind (hold-reply bowl bench hold) |=(j=json [id j]))
  :-  (zing (turn ready |=([id=@ta j=json] (answer id 200 j))))
  %=  bench
    holds  (roll ready |=([[id=@ta *] h=_holds.bench] (~(del by h) id)))
  ==
::
++  stale-charts
  ::  answer every open chart hold stale
  ::
  |=  bench=workbench:plot
  ^-  [(list card) workbench:plot]
  =/  open=(list @ta)
    %+  murn  ~(tap by holds.bench)
    |=([id=@ta =hold:plot] ?.(?=(%chart -.hold) ~ `id))
  :-  (zing (turn open |=(id=@ta (answer id 200 stale:web))))
  bench(holds (roll open |=([id=@ta h=_holds.bench] (~(del by h) id))))
::
++  bundle-js
  |=  name=@ta
  ^-  @t
  ?+  name  plotly-js
    %finance    finance-js
    %cartesian  cartesian-js
    %geo        geo-js
    %gl2d       gl2d-js
    %gl3d       gl3d-js
  ==
::
++  exported
  ::  the chart shown, drawn offline and themed: figure, display
  ::  options, download name; or why it cannot be drawn
  ::
  |=  [=bowl:gall bench=workbench:plot =theme:plot]
  ^-  (unit (each [figure=json display=(list display-option:plot) name=@t] @t))
  =/  act  active.bench
  ?~  act  ~
  =/  net  (network bowl)
  ?:  =('named:' (end [3 6] u.act))
    =/  name  (rsh [3 6] u.act)
    =/  entry  (named-chart bowl name)
    ?~  entry  ~
    =/  got  (served:web (completed:web figure.u.entry) theme net)
    ?:  ?=(%| -.got)  `[%| p.got]
    `[%& p.got ~ name]
  =/  hit  (skim shown.bench |=([t=@t *] =(t u.act)))
  ?~  hit  ~
  =/  =output:plot  output.i.hit
  =/  got  (served:web figure.output theme net)
  ?:  ?=(%| -.got)  `[%| p.got]
  `[%& p.got display.output name.i.hit]
::
++  network
  ::  %plot's map network settings: remote tiles, remote symbols
  ::
  |=  =bowl:gall
  ^-  [tiles=? symbols=?]
  =/  path  /(scot %p our.bowl)/plot/(scot %da now.bowl)/settings/noun
  =/  now=settings:plot
    (fall (mole |.(.^(settings:plot %gx path))) *settings:plot)
  [remote-tiles remote-symbols]:now
::
++  glyph-file
  ::  a glyph range from the desk, or empty
  ::
  |=  [=bowl:gall rest=@t]
  ^-  octs
  =/  want  (glyph:web rest)
  ?~  want  [0 0]
  =/  =path
    :~  (scot %p our.bowl)  %plot  (scot %da now.bowl)
        %web  %glyphs  font.u.want  range.u.want  %pbf
    ==
  (fall (mole |.(.^(octs %cx path))) [0 0])
::
++  download
  ::  a file the browser saves, by Content-Disposition
  ::
  |=  [eyre-id=@ta type=@t name=@t body=@t]
  ^-  (list card)
  =/  disposition  (rap 3 ~['attachment; filename="' name '"'])
  =/  headers  ~[['content-type' type] ['content-disposition' disposition]]
  %+  give-simple-payload:app:server  eyre-id
  [[200 headers] `(as-octs:mimes:html body)]
::
++  finish
  ::  answer run uid with its result, if it is still open: stale unless
  ::  its tab is the one shown. A good figure is kept for the tab.
  ::
  |=  $:  bench=workbench:plot
          net=[tiles=? symbols=?]
          uid=@ta
          out=(each output:plot (list located:plot))
      ==
  ^-  [(list card) workbench:plot]
  =/  req  (~(get by runs.bench) uid)
  ?~  req  [~ bench]
  =/  [eyre-id=@ta tab=@t =theme:plot name=@t]  u.req
  =.  runs.bench  (~(del by runs.bench) uid)
  =?  shown.bench  ?=(%& -.out)  (remember:web shown.bench tab p.out name)
  ?.  =(`tab active.bench)  [(answer eyre-id 200 stale:web) bench]
  [(answer eyre-id 200 (run-reply:web out theme net)) bench]
--
%-  agent:dbug
=|  [files=(unit pending:ufiles) bench=workbench:plot]
=*  state  -
^-  agent:gall
|_  =bowl:gall
+*  this     .
    default  ~(. (default-agent this %n) bowl)
::
++  on-init
  ::  bind, cache the assets, and follow %plot's named charts
  ::
  ^-  (quip card _this)
  =/  follow=(list card)
    ?:  (~(has by wex.bowl) [/named our.bowl %plot])  ~
    ~[[%pass /named %agent [our.bowl %plot] %watch /charts]]
  :_  this
  :-  [%pass /eyre/connect %arvo %e %connect `/apps/plot dap.bowl]
  (weld cache follow)
::
++  on-save  !>(~)
::
++  on-load
  ::  Nothing saved: rebind and refresh the cached assets.
  ::
  |=  old=vase
  ^-  (quip card _this)
  on-init
::
++  on-poke
  |=  [=mark =vase]
  ^-  (quip card _this)
  |^
  ?.  =(%handle-http-request mark)
    (on-poke:default mark vase)
  =+  !<([eyre-id=@ta req=inbound-request:eyre] vase)
  ::  unauthenticated requests arrive from a guest identity, not our
  ?.  &(authenticated.req =(src.bowl our.bowl))
    [(respond eyre-id 403 'forbidden') this]
  =/  raw=tape  (trip url.request.req)
  =/  query=(unit @ud)  (find "?" raw)
  =/  url=@t  (crip ?~(query raw (scag u.query raw)))
  ?:  =(%'GET' method.request.req)
    [(get eyre-id url args:(parse-request-line:server url.request.req)) this]
  ?.  =(%'POST' method.request.req)
    [(respond eyre-id 404 'not found') this]
  =/  size  (met 3 base)
  =/  route=@t  ?.(=(base (end [3 size] url)) '' (rsh [3 size] url))
  ?:  =('/files' route)
    =^  cards  files
      (handle:ufiles file-policy:web bowl eyre-id req files)
    [cards this]
  ?:  =('/upload' route)
    [(upload eyre-id req) this]
  =/  body=(unit json)
    (biff body.request.req |=(=octs (de:json:html q.octs)))
  ?~  body  [(refuse eyre-id 'expected a JSON body') this]
  ?+  route  [(respond eyre-id 404 'not found') this]
    %'/run'       (start-run eyre-id u.body)
    %'/cancel'    (cancel-run eyre-id u.body)
    %'/figure'    (show-figure eyre-id u.body)
    %'/settings'  (save-settings eyre-id u.body)
    %'/named'     (hold-named eyre-id u.body)
    %'/watch'     (hold-chart eyre-id u.body)
  ==
  ::
  ++  upload
    ::  a CSV file posted from the explorer, written to file-root as its
    ::  name without .csv, then /csv: the desk commits it atomically
    ::
    |=  [eyre-id=@ta req=inbound-request:eyre]
    ^-  (list card)
    =/  parts  (de-request:multipart header-list.request.req body.request.req)
    ?~  parts  (respond eyre-id 400 'expected a multipart/form-data upload')
    =/  arm=(map @t part:multipart)
      (~(gas by *(map @t part:multipart)) u.parts)
    ?~  fil=(~(get by arm) 'file')
      (respond eyre-id 400 'no file was submitted')
    ?~  file.u.fil  (respond eyre-id 400 'the upload had no filename')
    =/  nom=tape  (trip u.file.u.fil)
    ?.  &((gte (lent nom) 5) =(".csv" (slag (sub (lent nom) 4) nom)))
      (respond eyre-id 400 'the file must end in .csv')
    ?:  (gth size.u.fil 262.144)
      (respond eyre-id 400 'the file is larger than 256 KiB')
    =/  stem=@tas  (crip (scag (sub (lent nom) 4) nom))
    ?.  ((sane %tas) stem)
      (respond eyre-id 400 'name: lower-case letters, digits, hyphens')
    =/  rel=path  (weld file-root:web `path`~[stem %csv])
    =/  full=path  (weld /(scot %p our.bowl)/plot/(scot %da now.bowl) rel)
    =/  miso  (feel:space:userlib full [%csv !>(body.u.fil)])
    =/  msg=@t  (rap 3 ~['uploaded ' stem '.csv to ' (crip (spud rel))])
    =/  pass=card
      [%pass /upload %arvo %c %info %plot [%& ~[[rel miso]]]]
    [pass (respond eyre-id 200 msg)]
  ::
  ++  get
    |=  [eyre-id=@ta url=@t args=(list [key=@t value=@t])]
    ^-  (list card)
    ?:  |(=((cat 3 base '/export.json') url) =((cat 3 base '/export.html') url))
      =/  =theme:plot
        ?:((lien args |=([k=@t v=@t] &(=('theme' k) =('dark' v)))) %dark %light)
      =/  got  (exported bowl bench theme)
      ?~  got
        (give-simple-payload:app:server eyre-id [[204 ~] ~])
      ?:  ?=(%| -.u.got)  (respond eyre-id 409 p.u.got)
      =/  [figure=json display=(list display-option:plot) name=@t]  p.u.got
      ?:  =((cat 3 base '/export.json') url)
        =/  body  (en:json:html figure)
        =/  type  'application/json'
        (download eyre-id type (cat 3 name '.json') body)
      =/  bundle  (bundle-for:sail figure)
      =/  geo=(unit @t)  ?.((needs-geo:maps figure) ~ `geo-assets)
      =/  html  (page:sail figure display [bundle (bundle-js bundle)] geo)
      =/  type  'text/html; charset=utf-8'
      (download eyre-id type (cat 3 name '.html') html)
    ?:  (lien pages |=(suffix=@t =(url (cat 3 base suffix))))
      =/  type=@t  'text/html; charset=utf-8'
      =/  path  /(scot %p our.bowl)/plot/(scot %da now.bowl)/settings/noun
      =/  now=settings:plot
        (fall (mole |.(.^(settings:plot %gx path))) *settings:plot)
      =/  page=@t  (page:web now)
      %+  give-simple-payload:app:server  eyre-id
      (respond:uhttp 200 type (as-octs:mimes:html page))
    ?:  =((cat 3 base '/doc.toc') url)
      =/  payload  (respond:uhttp 200 text (as-octs:mimes:html docs-toc))
      =/  hash  (mole |.(.^(@uvI %cz (en-beam byk.bowl /doc))))
      %+  give-simple-payload:app:server  eyre-id
      (docs-versioned:uhttp payload hash)
    =/  glyphs  (cat 3 base '/glyphs/')
    ?:  =(glyphs (end [3 (met 3 glyphs)] url))
      =/  body  (glyph-file bowl (rsh [3 (met 3 glyphs)] url))
      %+  give-simple-payload:app:server  eyre-id
      (respond:uhttp 200 'application/x-protobuf' body)
    ::  Cache misses (a query string, or before the cache is set) land here.
    =/  asset  (asset-route:uhttp base url assets)
    ?~  asset  (respond eyre-id 404 'not found')
    (give-simple-payload:app:server eyre-id (respond:uhttp 200 u.asset))
  ::
  ++  start-run
    ::  a newer run of the tab answers its open one stale
    ::
    |=  [eyre-id=@ta body=json]
    ^-  (quip card _this)
    =/  got  (parse-run:web body)
    ?~  got  [(refuse eyre-id 'bad run request') this]
    =/  [tab=@t =path text=@t =theme:plot]  u.got
    =/  uid=@ta  (scot %uv (sham eny.bowl))
    =/  same  |=(r=run-request:plot =(tab tab.r))
    =^  old  runs.bench  (close our.bowl runs.bench same stale:web)
    ::  downloads take the document's file name; a draft is a chart
    =/  name=@t
      ?.  &((gte (lent path) 3) =(%charts (snag 0 path)))  'chart'
      (snag (sub (lent path) 2) path)
    =.  runs.bench  (~(put by runs.bench) uid [eyre-id tab theme name])
    =.  active.bench  `tab
    =^  stale  bench  (settle bowl bench)
    :_  this
    %+  weld  (weld old stale)
    ^-  (list card)
    :~  [%pass /run/[uid] %agent [our.bowl %plot] %watch /result/[uid]]
        (plot-command /start/[uid] our.bowl [%run uid path text])
        [%pass /timeout/[uid] %arvo %b %wait (add now.bowl run-timeout)]
    ==
  ::
  ++  cancel-run
    |=  [eyre-id=@ta body=json]
    ^-  (quip card _this)
    =/  tab  (parse-tab:web body)
    ?~  tab  [(refuse eyre-id 'bad cancel request') this]
    =/  same  |=(r=run-request:plot =(u.tab tab.r))
    =/  body=json  (message:web 'cancelled' 'Cancelled')
    =^  cards  runs.bench  (close our.bowl runs.bench same body)
    [(weld cards (answer eyre-id 200 body)) this]
  ::
  ++  show-figure
    |=  [eyre-id=@ta body=json]
    ^-  (quip card _this)
    =/  got  (parse-figure:web body)
    ?~  got  [(refuse eyre-id 'bad figure request') this]
    =.  active.bench  `tab.u.got
    =^  stale  bench  (settle bowl bench)
    :_  this
    =/  net  (network bowl)
    =/  reply  (figure-reply:web shown.bench tab.u.got theme.u.got net)
    (weld stale (answer eyre-id 200 reply))
  ::
  ++  hold-named
    |=  [eyre-id=@ta body=json]
    ^-  (quip card _this)
    =/  since  (parse-named:web body)
    ?~  since  [(refuse eyre-id 'bad listing request') this]
    (open-hold eyre-id [%list u.since])
  ::
  ++  hold-chart
    ::  the chart now shown; a newer watch answers older ones stale
    ::
    |=  [eyre-id=@ta body=json]
    ^-  (quip card _this)
    =/  got  (parse-watch:web body)
    ?~  got  [(refuse eyre-id 'bad watch request') this]
    =/  [name=@ta rev=@ud =theme:plot]  u.got
    =^  stale  bench  (stale-charts bench)
    =.  active.bench  `(cat 3 'named:' name)
    =/  [cards=(list card) next=_this]
      (open-hold eyre-id [%chart name rev theme])
    [(weld stale cards) next]
  ::
  ++  open-hold
    |=  [eyre-id=@ta =hold:plot]
    ^-  (quip card _this)
    =/  now  (hold-reply bowl bench hold)
    ?^  now  [(answer eyre-id 200 u.now) this]
    =.  holds.bench  (~(put by holds.bench) eyre-id hold)
    :_  this
    ~[[%pass /hold/[eyre-id] %arvo %b %wait (add now.bowl hold-time)]]
  ::
  ++  save-settings
    |=  [eyre-id=@ta body=json]
    ^-  (quip card _this)
    =/  got  (parse-settings:web body)
    ?~  got
      =/  why  'the CPU limit is a whole number of seconds, 1 to 60'
      [(refuse eyre-id why) this]
    :_  this
    ~[(plot-command /settings/[eyre-id] our.bowl [%settings u.got])]
  --
::
++  on-watch
  |=  =path
  ^-  (quip card _this)
  ?:  ?=([%http-response *] path)  `this
  (on-watch:default path)
::
++  on-leave
  ::  a client gone before its run's result: cancel the run
  ::
  |=  =path
  ^-  (quip card _this)
  ?.  ?=([%http-response @ ~] path)  `this
  =/  gone  |=(r=run-request:plot =(i.t.path eyre-id.r))
  =/  body  stale:web
  =^  cards  runs.bench  (close our.bowl runs.bench gone body)
  =.  holds.bench  (~(del by holds.bench) i.t.path)
  [cards this]
::
++  on-agent
  |=  [=wire =sign:agent:gall]
  ^-  (quip card _this)
  ?+    wire  (on-agent:default wire sign)
      [%named ~]
    ?+    -.sign  `this
        %kick
      :_  this
      ~[[%pass /named %agent [our.bowl %plot] %watch /charts]]
    ::
        %watch-ack
      ?~  p.sign  `this
      ((slog leaf+"plot-web: cannot follow named charts" u.p.sign) `this)
    ::
        %fact
      ::  never crash here: a failed fact closes the subscription, and
      ::  its kick would subscribe again into the same failure
      =.  changes.bench  +(changes.bench)
      =/  got  (mule |.((settle bowl bench)))
      ?:  ?=(%| -.got)
        ((slog leaf+"plot-web: a named-chart update failed" ~) `this)
      =/  [cards=(list card) next=workbench:plot]  p.got
      [cards this(bench next)]
    ==
  ::
      [%run @ ~]
    =/  uid  i.t.wire
    =/  out=(unit (each output:plot (list located:plot)))
      ?+  -.sign  ~
          %watch-ack
        ?~  p.sign  ~
        `[%| ~[[/ 1 1 'Plot is not running']]]
      ::
          %fact
        ?.  ?=(%plot-update p.cage.sign)  ~
        =/  =update:plot  !<(update:plot q.cage.sign)
        ?.  ?=(%result -.update)  ~
        `result.update
      ==
    ?~  out  `this
    =^  cards  bench  (finish bench (network bowl) uid u.out)
    [cards this]
  ::
      [%start @ ~]
    ?.  ?=(%poke-ack -.sign)  `this
    ?~  p.sign  `this
    =/  out  [%| ~[[/ 1 1 'Plot refused the run']]]
    =^  cards  bench  (finish bench (network bowl) i.t.wire out)
    [cards this]
  ::
      [%stop @ ~]  `this
  ::
      [%settings @ ~]
    ?.  ?=(%poke-ack -.sign)  `this
    :_  this
    ?~  p.sign  (answer i.t.wire 200 (message:web 'ok' 'Saved'))
    (refuse i.t.wire 'Plot refused the settings')
  ==
::
++  on-arvo
  |=  [=wire =sign-arvo]
  ^-  (quip card _this)
  ?:  ?=([%hold @ ~] wire)
    =/  id  i.t.wire
    ?.  (~(has by holds.bench) id)  `this
    =.  holds.bench  (~(del by holds.bench) id)
    [(answer id 200 (message:web 'idle' '')) this]
  ?:  ?=([%timeout @ ~] wire)
    =/  uid  i.t.wire
    ?.  (~(has by runs.bench) uid)  `this
    =/  out  [%| ~[[/ 1 1 'no result: the run timed out']]]
    =^  cards  bench  (finish bench (network bowl) uid out)
    [[(plot-command /stop/[uid] our.bowl [%cancel uid]) cards] this]
  =/  taken=(unit outcome:ufiles)
    (take:ufiles file-policy:web bowl wire sign-arvo files)
  ?^  taken
    =.  files  next.u.taken
    [cards.u.taken this]
  ?.  ?=([%eyre *] wire)  (on-arvo:default wire sign-arvo)
  ?.  ?=([%eyre %bound %.n *] sign-arvo)  `this
  %-  (slog leaf+"plot-web: {(trip base)} is bound by another agent" ~)
  `this
::
++  on-peek   on-peek:default
++  on-fail   on-fail:default
--
